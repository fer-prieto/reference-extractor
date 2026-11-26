"""Markdown mínimo a HTML: encabezados, listas, párrafos, énfasis.

No pretende ser un parser completo; el corpus son libros y una tesis, y lo
único que aparece son esos cuatro elementos.
"""

from __future__ import annotations

import html
import re

HEADING = re.compile(r"^(#{1,6})\s+(.*)$")
BULLET = re.compile(r"^\s*[-*]\s+(.*)$")
NUMBERED = re.compile(r"^\s*\d+\.\s+(.*)$")
BOLD = re.compile(r"\*\*(.+?)\*\*")
ITALIC = re.compile(r"(?<!\*)\*([^*\n]+)\*(?!\*)")


def inline(text: str) -> str:
    out = html.escape(text, quote=False)
    out = BOLD.sub(r"<strong>\1</strong>", out)
    out = ITALIC.sub(r"<em>\1</em>", out)
    return out


def to_html(text: str, anchor_prefix: str = "") -> tuple[str, list[tuple[int, str, str]]]:
    """Devuelve (html, [(nivel, texto, id), ...]) con los encabezados encontrados."""
    blocks, headings = [], []
    items: list[str] = []
    kind = None

    def flush_list():
        nonlocal items, kind
        if items and kind:
            tag = "ol" if kind == "ol" else "ul"
            blocks.append(f"<{tag}>" + "".join(f"<li>{item}</li>" for item in items) + f"</{tag}>")
        items, kind = [], None

    for raw in text.split("\n"):
        line = raw.rstrip()
        if not line.strip():
            flush_list()
            continue

        heading = HEADING.match(line)
        if heading:
            flush_list()
            level = len(heading.group(1))
            title = heading.group(2).strip()
            anchor = f"{anchor_prefix}h{len(headings)}"
            headings.append((level, title, anchor))
            blocks.append(f"<h{level} id=\"{anchor}\">{inline(title)}</h{level}>")
            continue

        bullet = BULLET.match(line)
        if bullet:
            if kind != "ul":
                flush_list()
                kind = "ul"
            items.append(inline(bullet.group(1)))
            continue

        numbered = NUMBERED.match(line)
        if numbered:
            if kind != "ol":
                flush_list()
                kind = "ol"
            items.append(inline(numbered.group(1)))
            continue

        flush_list()
        blocks.append(f"<p>{inline(line.strip())}</p>")

    flush_list()
    return "\n".join(blocks), headings
