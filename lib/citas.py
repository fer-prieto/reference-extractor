"""Modelo de embeddings compartido por indexar y consultar."""

from __future__ import annotations

import sys

MODEL = "BAAI/bge-m3"


def load_model(name: str = MODEL, device: str | None = None):
    from sentence_transformers import SentenceTransformer

    model = SentenceTransformer(name, device=device)
    model.eval()
    return model


def encode(model, texts, batch_size: int = 16):
    import numpy as np

    return np.asarray(
        model.encode(
            texts,
            batch_size=batch_size,
            normalize_embeddings=True,
            show_progress_bar=False,
        ),
        dtype="float32",
    )


def die(message: str, code: int = 1) -> "None":
    print(f"\033[31m{message}\033[0m", file=sys.stderr)
    raise SystemExit(code)
