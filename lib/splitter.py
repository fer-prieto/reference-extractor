"""Divisor recursivo de texto.

Corta por el separador más grueso que exista (párrafo, línea, oración,
palabra) y vuelve a bajar sólo en las partes que siguen siendo grandes.
Después empaqueta las piezas en trozos que no pasen de `size`.
"""

from __future__ import annotations

SEPARATORS = ("\n\n", "\n", ". ", " ", "")


def _pieces(text: str, size: int, separators: tuple[str, ...]) -> list[str]:
    text = text.strip()
    if not text:
        return []
    if len(text) <= size:
        return [text]
    for index, separator in enumerate(separators):
        if separator and separator in text:
            parts = []
            for part in text.split(separator):
                parts.extend(_pieces(part, size, separators[index + 1 :]))
            return parts
    return [text[i : i + size] for i in range(0, len(text), size)]


def split(text: str, size: int = 1200, overlap: int = 0) -> list[str]:
    chunks, current = [], ""
    for piece in _pieces(text, size, SEPARATORS):
        candidate = f"{current}\n\n{piece}" if current else piece
        if len(candidate) <= size:
            current = candidate
            continue
        if current:
            chunks.append(current)
        current = piece
    if current:
        chunks.append(current)

    if overlap <= 0:
        return chunks

    # Solapamiento: cada trozo arrastra la cola del anterior.
    overlapped = []
    for index, chunk in enumerate(chunks):
        if index == 0:
            overlapped.append(chunk)
            continue
        tail = chunks[index - 1][-overlap:]
        cut = tail.find(" ")
        overlapped.append(f"{tail[cut + 1:] if cut > 0 else tail}\n\n{chunk}")
    return overlapped
