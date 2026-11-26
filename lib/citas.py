"""Piezas compartidas por los filtros de `bin/`.

Solo tres cosas: leer/escribir JSONL, normalizar texto y cargar el modelo.
El modelo se carga aquí para que el índice y la consulta usen lo mismo.
"""

from __future__ import annotations

import json
import re
import sys

WS = re.compile(r"\s+")

MODEL = "BAAI/bge-m3"


def clean(text: str) -> str:
    return WS.sub(" ", text).strip()


def iter_jsonl(stream) -> "iter[dict]":
    for line in stream:
        line = line.strip()
        if line:
            yield json.loads(line)


def write_jsonl(records, stream) -> None:
    for record in records:
        stream.write(json.dumps(record, ensure_ascii=False) + "\n")


def load_model(name: str, device: str | None = None):
    from sentence_transformers import SentenceTransformer

    model = SentenceTransformer(name, device=device)
    model.eval()
    return model


def encode(model, texts, batch_size: int = 16, progress: bool = False):
    import numpy as np

    return np.asarray(
        model.encode(
            texts,
            batch_size=batch_size,
            normalize_embeddings=True,
            show_progress_bar=progress,
        ),
        dtype="float32",
    )


def die(message: str, code: int = 1) -> "None":
    print(f"\033[31m{message}\033[0m", file=sys.stderr)
    raise SystemExit(code)
