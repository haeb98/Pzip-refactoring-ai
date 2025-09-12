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
  --experiment taste_bert_test_v2 \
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
                    logits.to("cpu"),
                    targets.to("cpu"),
                    weight=(alpha.to("cpu") if alpha is not None else None),
                    reduction="none",
                )
                ce = ce_cpu.to(dev)  # 그래프 유지
            else:
                raise

        pt = torch.exp(-ce)
        fl = (1.0 - pt) ** self.gamma * ce
        return fl.mean() if self.reduction == "mean" else fl.sum()


# -----------------------------
# Custom Trainer (robust compute_loss)
# -----------------------------
class MyTrainer(Trainer):
    def __init__(
            self,
            *args,
            class_weights: torch.Tensor | None = None,
            use_focal: bool = True,
            focal_gamma: float = 2.0,
            weighted_sampler=None,
            **kwargs,
    ):
        super().__init__(*args, **kwargs)
        self.class_weights = class_weights
        self.use_focal = bool(use_focal)
        self.focal_gamma = float(focal_gamma)
        self.weighted_sampler = weighted_sampler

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

        cw = self.class_weights
        if isinstance(cw, torch.Tensor):
            cw = cw.to(logits.device, dtype=torch.float32)  # <-- 핵심: 가중치도 같은 디바이스로

        if self.use_focal:
            # FocalLoss 내부에서도 alpha를 dev로 옮기지만, 여기서 옮겨놔도 문제 없음(이중 이동 OK)
            loss = FocalLoss(gamma=self.focal_gamma, alpha=cw)(logits, labels)
        else:
            loss = F.cross_entropy(logits, labels, weight=cw)

        return (loss, outputs) if return_outputs else loss

    # Optional: honor a WeightedRandomSampler if provided via args
    def get_train_dataloader(self):
        if self.weighted_sampler is None:
            return super().get_train_dataloader()
        return DataLoader(
            self.train_dataset,
            batch_size=self.args.train_batch_size,
            sampler=self.weighted_sampler,
            collate_fn=self.data_collator,
            drop_last=self.args.dataloader_drop_last,
            num_workers=self.args.dataloader_num_workers,
        )


# -----------------------------
# Utilities
# -----------------------------

# --- Utilities: imbalance helpers ---
def compute_class_weights(train_labels: np.ndarray, num_classes: int = 3) -> np.ndarray:
    counts = np.bincount(train_labels, minlength=num_classes)
    weights = (1.0 / (counts + 1e-6))
    return weights / weights.mean()  # 평균 1로 정규화


def build_weighted_sampler(train_labels: np.ndarray, class_weights: np.ndarray):
    sample_weights = class_weights[train_labels]
    return WeightedRandomSampler(weights=sample_weights,
                                 num_samples=len(sample_weights),
                                 replacement=True)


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
    p.add_argument("--text_col", type=str, default="clean_review")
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
    # p.add_argument("--tracking_uri", type=str, default=os.getenv("MLFLOW_TRACKING_URI", "file:./mlruns"))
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
    df = pd.read_csv(args.data_csv, usecols=[args.text_col, args.label_col])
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

    # 토크나이즈 하면서 문자열 컬럼을 제거(= collator/Trainer에 숫자 텐서만 전달)
    cols_to_keep = [args.label_col]
    remove_cols = [c for c in ds["train"].column_names if c not in cols_to_keep]

    encoded = ds.map(tok_fn, batched=True, remove_columns=remove_cols)
    if args.label_col != "label":
        encoded = encoded.rename_column(args.label_col, "label")

    collator = DataCollatorWithPadding(tokenizer=tokenizer)

    # 4) Class weights & optional sampler
    train_labels = np.array(encoded["train"]["label"])  # already int encoded 0..2
    class_counts = np.bincount(train_labels, minlength=3)
    class_weights_np = compute_class_weights(train_labels, num_classes=3)
    print("class_counts:", class_counts)
    print("class_weights:", class_weights_np)

    weighted_sampler = build_weighted_sampler(train_labels, class_weights_np) if args.use_sampler else None
    class_weights_t = torch.tensor(class_weights_np, dtype=torch.float32)  # 디바이스 이동은 로스 내부에서 처리

    if args.use_sampler:
        class_weights_t = None

    # 5) Model
    id2label = {0: "0", 1: "1", 2: "2"}
    label2id = {v: k for k, v in id2label.items()}
    model = AutoModelForSequenceClassification.from_pretrained(
        args.base_model,
        num_labels=3,
        id2label=id2label,
        label2id=label2id,
    )
    # device = torch.device("mps") if torch.backends.mps.is_available() else torch.device("cpu")
    # model.to(device)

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

    from transformers import __version__ as tr_ver
    from packaging import version

    if version.parse(tr_ver) >= version.parse("4.46.0"):
        eval_kwargs = {"eval_strategy": "steps"}  # 신식 키
    else:
        eval_kwargs = {"evaluation_strategy": "steps"}  # 구식 키

    training_args = TrainingArguments(
        output_dir=out_dir,
        learning_rate=args.lr,
        per_device_train_batch_size=args.batch_size,
        per_device_eval_batch_size=args.batch_size,
        num_train_epochs=args.epochs,
        **eval_kwargs,
        eval_steps=args.eval_steps,
        save_steps=args.save_steps,
        save_total_limit=2,
        load_best_model_at_end=True,
        metric_for_best_model="f1",
        greater_is_better=True,
        logging_steps=max(1, args.eval_steps // 4),
        report_to=["mlflow"],
        no_cuda=False,
        dataloader_num_workers=0,  # safer with tokenizers & macOS
        remove_unused_columns=True,
        seed=args.seed,
        dataloader_pin_memory=False,
    )

    trainer = MyTrainer(
        model=model,
        args=training_args,
        train_dataset=encoded["train"],
        eval_dataset=encoded["validation"],
        tokenizer=tokenizer,
        data_collator=collator,
        compute_metrics=compute_metrics,
        callbacks=[EarlyStoppingCallback(early_stopping_patience=3)],
        class_weights=class_weights_t,
        use_focal=args.use_focal,
        focal_gamma=args.focal_gamma,
        weighted_sampler=weighted_sampler,
    )

    print("trainer device =", trainer.args.device)
    print("model device   =", next(trainer.model.parameters()).device)

    # 8) MLflow setup
    mlflow.set_tracking_uri(os.getenv("MLFLOW_TRACKING_URI", "http://localhost:5001"))
    mlflow.set_experiment("taste_bert_test_v2")

    current_uri = mlflow.get_tracking_uri()
    print(f"Current Tracking URI: {current_uri}")

    experiment = mlflow.get_experiment_by_name("taste_bert_test_v2")
    print(f"Experiment ID: {experiment.experiment_id}")
    print(f"Experiment Name: {experiment.name}")
    print(f"Artifact Location: {experiment.artifact_location}")
    print(f"Lifecycle Stage: {experiment.lifecycle_stage}")

    from mlflow.entities import SpanType

    # 함수 단위 추적 (데코레이터)
    @mlflow.trace(span_type=SpanType.TOOL)  # TOOL/AGENT 등 스팬 타입 지정
    def run_validation_predict(trainer, encoded_val):
        return trainer.predict(encoded_val)

    @mlflow.trace(span_type=SpanType.TOOL)
    def compute_confmat_and_report(y_true, y_pred):
        from sklearn.metrics import confusion_matrix, classification_report
        cm = confusion_matrix(y_true, y_pred, labels=[0, 1, 2]).tolist()
        report = classification_report(y_true, y_pred, labels=[0, 1, 2], output_dict=True)
        return {"confusion_matrix": cm, "report": report}

    run_name = args.run_name or f"train_{timestamp}"
    with mlflow.start_run(run_name=run_name):  # Parent run so Trainer logs to this run
        print("Artifact URI:", mlflow.get_artifact_uri())
        # mlflow.log_params({
        #     "base_model": args.base_model,
        #     "max_length": args.max_length,
        #     "epochs": args.epochs,
        #     "batch_size": args.batch_size,
        #     "lr": args.lr,
        #     "eval_steps": args.eval_steps,
        #     "save_steps": args.save_steps,
        #     "use_focal": bool(args.use_focal),
        #     "focal_gamma": float(args.focal_gamma),
        #     "use_sampler": bool(args.use_sampler),
        #     "output_dir": str(args.output_dir),
        # })

        # 클래스 분포/가중치도 참고용으로 남기기(숫자는 param 제한으로 문자열 캐스팅)
        mlflow.log_param("class_counts", ",".join(map(str, class_counts.tolist())))
        mlflow.log_param("class_weights", ",".join(f"{w:.6f}" for w in class_weights_np.tolist()))

        print(f"Active MLflow run: {mlflow.active_run().info.run_id}")
        result = trainer.train()
        print("Training finished.")

        # Evaluate best model
        metrics = trainer.evaluate()
        print("Eval metrics:", metrics)
        for k, v in metrics.items():
            mlflow.log_metric(k, float(v) if isinstance(v, (int, float)) else float(v))

        from sklearn.metrics import confusion_matrix, classification_report
        import matplotlib.pyplot as plt
        import json

        # 1) 검증셋 예측
        pred_out = trainer.predict(encoded["validation"])
        y_true = pred_out.label_ids
        y_pred = np.argmax(pred_out.predictions, axis=1)

        # 2) 혼동행렬 계산/그림 저장 & 로깅
        cm = confusion_matrix(y_true, y_pred, labels=[0, 1, 2])
        fig, ax = plt.subplots(figsize=(4, 4), dpi=150)
        im = ax.imshow(cm, interpolation="nearest")
        ax.set_title("Confusion matrix")
        ax.set_xticks([0, 1, 2]);
        ax.set_yticks([0, 1, 2])
        ax.set_xlabel("Pred");
        ax.set_ylabel("True")
        for i in range(3):
            for j in range(3):
                ax.text(j, i, cm[i, j], ha="center", va="center")
        fig.tight_layout()

        mlflow.log_figure(fig, "plots/confusion_matrix.png")
        plt.close(fig)

        # 3) classification report (per-class F1 등) 저장 & 로깅
        report = classification_report(y_true, y_pred, labels=[0, 1, 2], output_dict=True)
        # per-class F1을 metric으로도 남기기
        for cls in ["0", "1", "2"]:
            mlflow.log_metric(f"f1_class_{cls}", float(report[cls]["f1-score"]))

        # 전체 리포트를 JSON으로 artifact로 남기기
        rep_path = os.path.join(out_dir, "classification_report.json")
        with open(rep_path, "w", encoding="utf-8") as f:
            json.dump(report, f, ensure_ascii=False, indent=2)
        mlflow.log_artifact(rep_path, artifact_path="reports")

        # 4) 예측 미리보기 CSV (원문 텍스트 포함)
        #   * 토크나이즈 전에 만든 raw Dataset 'ds'로 텍스트를 가져온다
        val_texts = ds["validation"][args.text_col]
        preview_rows = min(50, len(val_texts))
        preview_path = os.path.join(out_dir, "val_preds_preview.csv")
        pd.DataFrame({
            "text": val_texts[:preview_rows],
            "y_true": y_true[:preview_rows],
            "y_pred": y_pred[:preview_rows],
        }).to_csv(preview_path, index=False)
        mlflow.log_artifact(preview_path, artifact_path="predictions")

        with mlflow.start_span(name="validation_inference", span_type=SpanType.TOOL) as span:
            span.set_inputs({"num_samples": len(y_true)})
            span.set_outputs({"preview_preds": y_pred[:5].tolist()})

        with mlflow.start_span(name="validation_metrics", span_type=SpanType.TOOL) as span:
            out = compute_confmat_and_report(y_true, y_pred)
            span.set_outputs({"macro_f1": float(out["report"]["macro avg"]["f1-score"])})

        # Save local model artifacts
        save_dir = os.path.join(out_dir, "final_model")
        os.makedirs(save_dir, exist_ok=True)
        trainer.save_model(save_dir)
        tokenizer.save_pretrained(save_dir)
        print("Saved model to:", save_dir)

        # ① transformers.log_model 대신, 폴더 통째로 올리기
        mlflow.log_artifacts(save_dir, artifact_path="model_hf")
        print("Logged HF model folder as artifacts under 'model_hf/'")

        # ②(선택) 어디에 저장됐는지 바로 확인
        print("Artifact URI (model_hf):", mlflow.get_artifact_uri("model_hf"))

        # # Optionally log Transformers pipeline to (nested) run
        # if args.log_pipeline:
        #     from transformers import TextClassificationPipeline
        #     # from transformers import pipeline
        #     with mlflow.start_run(run_name="pipeline_log", nested=bool(args.nested_pipeline_run)):
        #         text_cls = TextClassificationPipeline(model=trainer.model, tokenizer=tokenizer)
        #         # pipe = pipeline(task="text-classification", model=trainer.model, tokenizer=tokenizer)
        #         mlflow.transformers.log_model(
        #             transformers_model=text_cls,
        #             artifact_path="model",
        #             task="text-classification",
        #             input_example={"text": ["예시 문장입니다."]},
        #         )
        #         print("Logged pipeline model")

    print("All done.")


if __name__ == "__main__":
    main()
