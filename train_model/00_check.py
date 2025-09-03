# train/00_check.py
import torch

print(f"Torch version: {torch.__version__}")
print(f"MPS available: {torch.backends.mps.is_available()}")

from transformers import AutoTokenizer, AutoModelForSequenceClassification, pipeline

name = "distilbert-base-uncased"
tok = AutoTokenizer.from_pretrained(name)
mdl = AutoModelForSequenceClassification.from_pretrained(name)

device = torch.device("mps") if torch.backends.mps.is_available() else torch.device("cpu")
mdl.to(device)

nlp = pipeline(
    "sentiment-analysis",
    model=mdl,
    tokenizer=tok,
    device=device  # transformers>=4.35는 torch.device 전달 지원
)

print(nlp("I love fast, simple setup on Apple Silicon!"))
