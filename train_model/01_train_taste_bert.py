#!/usr/bin/env python
# -*- coding: utf-8 -*-
"""
01_train_taste_bert.py

Purpose
- Train a 3-class text classifier (labels: 0/1/2) on a CSV under ./data
- Uses Hugging Face Transformers Trainer with optional Focal Loss and WeightedRandomSampler
- Logs metrics & artifacts to MLflow; saves local model under ./models

Why these choices? (official docs)
- Trainer API standardizes train/eval loop and callbacks: https://huggingface.co/docs/transformers/en/trainer
- DataCollatorWithPadding for dynamic padding (efficient batches): https://huggingface.co/docs/transformers/en/main_classes/data_collator
- Datasets: map/cast/train_test_split (+ClassLabel for stratified split):
  - Features/ClassLabel: https://huggingface.co/docs/datasets/en/about_dataset_features#classlabel
  - cast_column/map:    https://huggingface.co/docs/datasets/en/process#cast
  - train_test_split:   https://huggingface.co/docs/datasets/en/package_reference/main_classes#datasets.Dataset.train_test_split
- CrossEntropy/Focal idea: CE with class weights; Focal focuses hard examples (Lin et al., 2017)
- MLflow Tracking & Transformers flavor:
  - Tracking quickstart:  https://mlflow.org/docs/latest/quickstart
  - Transformers flavor:  https://mlflow.org/docs/latest/ml/deep-learning/transformers/guide
- Apple Silicon MPS notes & fallback: https://pytorch.org/docs/stable/notes/mps.html

Run example
-----------
python train_model/01_train_taste_bert.py \
  --data_csv data/df_taste.csv \
  --text_col product_name \
  --label_col taste_score \
  --experiment taste_bert_test \
  --output_dir models/taste_bert_klue_base \
  --use_focal true --gamma 2.0 --use_sampler false

Set MLflow tracking store (optional):
export MLFLOW_TRACKING_URI="file:./mlruns"  # default if unset

Notes
- Each script run creates a new MLflow run under the given experiment (so re-running creates another experiment run for easy comparison).
- Tested with transformers==4.47.1 (supports TrainingArguments.evaluation_strategy).
"""

from __future__ import annotations

import argparse
import os
import random
from datetime import datetime

import evaluate
import mlflow
import numpy as np
import pandas as pd
import torch
import torch.nn.functional as F
from datasets import Dataset, DatasetDict, ClassLabel
from torch import nn
from torch.utils.data import WeightedRandomSampler, DataLoader
from transformers import (
    AutoTokenizer,
    AutoModelForSequenceClassification,
    DataCollatorWithPadding,
    TrainingArguments,
    EarlyStoppingCallback,
    Trainer,
)

# -----------------------------
# Env defaults & quality-of-life
# -----------------------------
# Why: tokenizers warns about forking in notebook/loader contexts; disable parallelism per README.
os.environ.setdefault("TOKENIZERS_PARALLELISM", "false")
# Why: let PyTorch fall back to CPU for any MPS-unsupported ops so training doesn't crash.
os.environ.setdefault("PYTORCH_ENABLE_MPS_FALLBACK", "1")


# -----------------------------
# Focal Loss (MPS-safe)
# -----------------------------
class FocalLoss(nn.Module):
    """Multi-class Focal Loss with class weights (alpha) and MPS-safe CPU fallback for CE.
    Why: CE expects logits float, targets long; ensure dtype/device alignment. Fallback for rare MPS kernel issues.
    """

    def __init__(self, gamma: float = 2.0, alpha: torch.Tensor | None = None, reduction: str = "mean"):
        super().__init__()
        self.gamma = float(gamma)
        self._alpha = alpha  # stored as passed; moved to device inside forward
        self.reduction = reduction

    def forward(self, logits: torch.Tensor, targets: torch.Tensor) -> torch.Tensor:
        dev = logits.device
        logits = logits.float()
        targets = targets.long()

        alpha = None
        if self._alpha is not None:
            alpha = self._alpha
            if not isinstance(alpha, torch.Tensor):
                alpha = torch.tensor(alpha, dtype=torch.float32)
            alpha = alpha.to(dev, dtype=torch.float32)

        try:
            ce = F.cross_entropy(logits, targets, weight=alpha, reduction="none")
        except RuntimeError as e:
            if "MPS" in str(e) or "Placeholder storage" in str(e):
                ce_cpu = F.cross_entropy(
                    logits.detach().cpu(),
                    targets.detach().cpu(),
                    weight=(alpha.detach().cpu() if alpha is not None else None),
                    reduction="none",
                )
                ce = ce_cpu.to(dev)
            else:
                raise

        pt = torch.exp(-ce)
        fl = (1.0 - pt) ** self.gamma * ce
        return fl.mean() if self.reduction == "mean" else fl.sum()


# -----------------------------
# Custom Trainer (robust compute_loss)
# -----------------------------
class MyTrainer(Trainer):
    def compute_loss(self, model, inputs, return_outputs=False, num_items_in_batch=None, **kwargs):
        labels = inputs.get("labels")
        if labels is None and "label" in inputs:
            labels = inputs["label"]
        if labels is None:
            raise ValueError(f"labels/label missing in batch. keys={list(inputs.keys())}")

        dev = model.device
        labels = labels.to(dev).long()
        model_inputs = {k: v for k, v in inputs.items() if k not in ("labels", "label")}
        model_inputs = {k: (v.to(dev) if hasattr(v, "to") else v) for k, v in model_inputs.items()}

        outputs = model(**model_inputs)
        logits = outputs.logits.float()

        if self.args.use_focal:
            loss = FocalLoss(gamma=self.args.focal_gamma, alpha=self.args.ce_class_weights)(logits, labels)
        else:
            loss = F.cross_entropy(logits, labels, weight=self.args.ce_class_weights)

        return (loss, outputs) if return_outputs else loss

    # Optional: honor a WeightedRandomSampler if provided via args
    def get_train_dataloader(self):
        if getattr(self.args, "weighted_sampler", None) is None:
            return super().get_train_dataloader()
        return DataLoader(
            self.train_dataset,
            batch_size=self.args.train_batch_size,
            sampler=self.args.weighted_sampler,
            collate_fn=self.data_collator,
            drop_last=self.args.dataloader_drop_last,
            num_workers=self.args.dataloader_num_workers,
        )


# -----------------------------
# Utilities
# -----------------------------

def set_seed_all(seed: int):
    random.seed(seed)
    np.random.seed(seed)
    torch.manual_seed(seed)
    if torch.backends.mps.is_available():
        # No separate MPS seed; torch.manual_seed covers CPU ops. Determinism on MPS is best-effort.
        pass


def build_argparser() -> argparse.ArgumentParser:
    p = argparse.ArgumentParser()
    # Data
    p.add_argument("--data_csv", type=str, default="data/df_taste.csv")
    p.add_argument("--text_col", type=str, default="product_name")
    p.add_argument("--label_col", type=str, default="taste_score")
    p.add_argument("--test_size", type=float, default=0.2)

    # Model/tokenizer
    p.add_argument("--base_model", type=str, default="klue/bert-base")
    p.add_argument("--max_length", type=int, default=512)

    # Training
    p.add_argument("--epochs", type=int, default=3)
    p.add_argument("--batch_size", type=int, default=16)
    p.add_argument("--lr", type=float, default=5e-5)
    p.add_argument("--seed", type=int, default=42)
    p.add_argument("--eval_steps", type=int, default=200)
    p.add_argument("--save_steps", type=int, default=200)

    # Imbalance & loss
    p.add_argument("--use_focal", type=lambda x: str(x).lower() in {"1", "true", "t", "yes", "y"}, default=True)
    p.add_argument("--gamma", dest="focal_gamma", type=float, default=2.0)
    p.add_argument("--use_sampler", type=lambda x: str(x).lower() in {"1", "true", "t", "yes", "y"}, default=False)

    # Paths & MLflow
    p.add_argument("--output_dir", type=str, default="models/taste_bert")
    p.add_argument("--experiment", type=str, default="taste_bert")
    p.add_argument("--tracking_uri", type=str, default=os.getenv("MLFLOW_TRACKING_URI", "file:./mlruns"))
    p.add_argument("--run_name", type=str, default=None)
    p.add_argument("--log_pipeline", type=lambda x: str(x).lower() in {"1", "true", "t", "yes", "y"}, default=True)
    p.add_argument("--nested_pipeline_run", type=lambda x: str(x).lower() in {"1", "true", "t", "yes", "y"},
                   default=True)

    return p


def main():
    args = build_argparser().parse_args()

    print("Torch:", torch.__version__)
    print("MPS available:", torch.backends.mps.is_available())

    set_seed_all(args.seed)

    # 1) Load data
    df = pd.read_csv(args.data_csv)
    assert args.text_col in df.columns, f"TEXT_COL '{args.text_col}' not in columns: {list(df.columns)}"
    assert args.label_col in df.columns, f"LABEL_COL '{args.label_col}' not in columns: {list(df.columns)}"

    # Keep only needed columns (safest for collator)
    df = df[[args.text_col, args.label_col]].copy()

    # Ensure labels are integers among {0,1,2}
    df[args.label_col] = df[args.label_col].astype(int)
    uniq = sorted(df[args.label_col].unique().tolist())
    assert set(uniq).issubset({0, 1, 2}), f"Expected label set within {0, 1, 2}, got {uniq}"

    # 2) Dataset + stratified split using ClassLabel
    ds_all = Dataset.from_pandas(df)
    ds_all = ds_all.cast_column(args.label_col, ClassLabel(num_classes=3))
    split = ds_all.train_test_split(test_size=args.test_size, seed=args.seed, stratify_by_column=args.label_col)
    ds = DatasetDict(train=split["train"], validation=split["test"])

    # 3) Tokenizer & encode (dynamic padding via collator)
    tokenizer = AutoTokenizer.from_pretrained(args.base_model, use_fast=True)

    def tok_fn(batch):
        return tokenizer(batch[args.text_col], truncation=True, max_length=args.max_length)

    keep_cols = [args.text_col, args.label_col]
    to_remove = [c for c in ds["train"].column_names if c not in keep_cols]
    encoded = ds.map(tok_fn, batched=True, remove_columns=to_remove)
    if args.label_col != "label":
        encoded = encoded.rename_column(args.label_col, "label")

    collator = DataCollatorWithPadding(tokenizer=tokenizer)

    # 4) Class weights & optional sampler
    train_labels = np.array(encoded["train"]["label"])  # already int encoded 0..2
    class_counts = np.bincount(train_labels, minlength=3)
    class_weights = (1.0 / (class_counts + 1e-6))
    class_weights = class_weights / class_weights.sum() * 3.0
    print("class_counts:", class_counts)
    print("class_weights:", class_weights)

    weighted_sampler = None
    if args.use_sampler:
        sample_weights = class_weights[train_labels]
        weighted_sampler = WeightedRandomSampler(
            weights=sample_weights,
            num_samples=len(sample_weights),
            replacement=True,
        )

    # 5) Model
    id2label = {0: "0", 1: "1", 2: "2"}
    label2id = {v: k for k, v in id2label.items()}
    model = AutoModelForSequenceClassification.from_pretrained(
        args.base_model,
        num_labels=3,
        id2label=id2label,
        label2id=label2id,
    )
    device = torch.device("mps") if torch.backends.mps.is_available() else torch.device("cpu")
    model.to(device)

    # 6) Metrics
    acc_metric = evaluate.load("accuracy")
    f1_metric = evaluate.load("f1")

    def compute_metrics(eval_pred):
        preds = np.argmax(eval_pred.predictions, axis=1)
        acc = acc_metric.compute(predictions=preds, references=eval_pred.label_ids)["accuracy"]
        f1 = f1_metric.compute(predictions=preds, references=eval_pred.label_ids, average="macro")["f1"]
        return {"accuracy": acc, "f1": f1}

    # 7) TrainingArguments (transformers==4.47.1 supports evaluation_strategy)
    timestamp = datetime.now().strftime("%Y%m%d_%H%M%S")
    out_dir = os.path.join(args.output_dir, f"run_{timestamp}")
    os.makedirs(out_dir, exist_ok=True)

    training_args = TrainingArguments(
        output_dir=out_dir,
        learning_rate=args.lr,
        per_device_train_batch_size=args.batch_size,
        per_device_eval_batch_size=args.batch_size,
        num_train_epochs=args.epochs,
        evaluation_strategy="steps",
        eval_steps=args.eval_steps,
        save_steps=args.save_steps,
        save_total_limit=2,
        load_best_model_at_end=True,
        metric_for_best_model="f1",
        greater_is_better=True,
        logging_steps=max(1, args.eval_steps // 4),
        report_to=["mlflow"],
        no_cuda=True,  # Mac: no CUDA; we move model to MPS manually
        dataloader_num_workers=0,  # safer with tokenizers & macOS
        remove_unused_columns=True,
        seed=args.seed,
    )

    # attach custom knobs for trainer use
    training_args.use_focal = bool(args.use_focal)
    training_args.focal_gamma = float(args.focal_gamma)
    training_args.ce_class_weights = torch.tensor(class_weights, dtype=torch.float32, device=device)
    training_args.weighted_sampler = weighted_sampler

    trainer = MyTrainer(
        model=model,
        args=training_args,
        train_dataset=encoded["train"],
        eval_dataset=encoded["validation"],
        tokenizer=tokenizer,
        data_collator=collator,
        compute_metrics=compute_metrics,
        callbacks=[EarlyStoppingCallback(early_stopping_patience=3)],
    )

    # 8) MLflow setup
    mlflow.set_tracking_uri(args.tracking_uri)
    mlflow.set_experiment(args.experiment)

    run_name = args.run_name or f"train_{timestamp}"
    with mlflow.start_run(run_name=run_name):  # Parent run so Trainer logs to this run
        print(f"Active MLflow run: {mlflow.active_run().info.run_id}")
        result = trainer.train()
        print("Training finished.")

        # Evaluate best model
        metrics = trainer.evaluate()
        print("Eval metrics:", metrics)
        for k, v in metrics.items():
            mlflow.log_metric(k, float(v) if isinstance(v, (int, float)) else float(v))

        # Save local model artifacts
        save_dir = os.path.join(out_dir, "final_model")
        os.makedirs(save_dir, exist_ok=True)
        trainer.save_model(save_dir)
        tokenizer.save_pretrained(save_dir)
        print("Saved model to:", save_dir)

        # Optionally log Transformers pipeline to (nested) run
        if args.log_pipeline:
            from transformers import TextClassificationPipeline
            with mlflow.start_run(run_name="pipeline_log", nested=bool(args.nested_pipeline_run)):
                text_cls = TextClassificationPipeline(model=trainer.model, tokenizer=tokenizer, device=-1)
                mlflow.transformers.log_model(
                    transformers_model=text_cls,
                    artifact_path="model",
                    input_example=["예시 문장입니다."],
                )
                print("Logged pipeline model to MLflow (nested=", args.nested_pipeline_run, ")")

    print("All done. View runs with: mlflow ui --port 5000")


if __name__ == "__main__":
    main()
