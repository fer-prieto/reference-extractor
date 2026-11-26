# reference-extractor

Dado un párrafo de la tesis, devuelve los fragmentos de las referencias que más
se le parecen semánticamente, y los sirve en un `index.html` de un solo archivo.

No decide qué citar: ordena candidatos para que la decisión sea tuya.

## Instalación

El código vive en git; el corpus (los PDF) no.

```console
$ git clone git@github.com:fer-prieto/reference-extractor.git
$ cd reference-extractor
$ uv venv .venv
$ uv pip install --python .venv/bin/python torch sentence-transformers chromadb pymupdf
```

Después se copian a `references/` los PDF (por fuera de git) y:

```console
$ make
```

## Piezas

Cuatro filtros que se encadenan por stdin/stdout con JSONL en medio:

| Filtro | Entrada | Salida | Trabajo |
|---|---|---|---|
| `bin/chunk` | PDF | JSONL `{source, page, section, text}` | extrae párrafos con página y sección |
| `bin/embed` | JSONL | colección Chroma | vectoriza con `BAAI/bge-m3` |
| `bin/rank` | JSONL de la tesis | JSON | top-k chunks por similitud coseno |
| `bin/render` | JSON | HTML | visor autocontenido |

`lib/citas.py` guarda lo único que debe ser idéntico entre indexar y consultar:
la normalización de texto y el modelo.

## Uso

```console
$ make            # corpus -> índice -> ranking -> index.html
$ make clean      # borra data/ e index.html
$ make md         # opcional: .md legibles con la skill pdfmd (requiere pdfmd en PATH)
```

Cada paso también se corre solo:

```console
$ .venv/bin/python bin/chunk references/libro.pdf > data/libro.jsonl
$ .venv/bin/python bin/embed --reset < data/refs.jsonl
$ .venv/bin/python bin/rank --k 8 < data/thesis.jsonl -o data/ranking.json
$ .venv/bin/python bin/render data/ranking.json -o index.html
```

## Etiquetas de las fuentes

`sources.map` es un TSV `archivo-sin-pdf<TAB>etiqueta`. Lo que no esté ahí sale
con el nombre del archivo. Se edita a mano; no hay magia.

## Requisitos

- Python 3.12 con `torch`, `sentence-transformers`, `chromadb`, `pymupdf`
  (`uv venv && uv pip install torch sentence-transformers chromadb pymupdf`).
- GPU opcional: con CUDA va bastante más rápido; sin ella funciona igual.
- ~2.5 GB de descarga la primera vez (modelo `BAAI/bge-m3`).

## Decisiones

- **Página**: `bin/chunk` lee bloques de `pymupdf`, no markdown. El markdown de
  `pdfmd` mete `<mark>` en los resaltados y parte palabras (`aprendi z`); para
  citar hace falta la página y el texto íntegro.
- **Un chunk = un párrafo** del libro, partido a ~1400 caracteres por oración
  cuando el párrafo es enorme.
- **Idempotencia**: el id de cada chunk es `sha1(fuente|página|texto)`, así que
  `embed` sin `--reset` actualiza en vez de duplicar.
- **Verificación de modelo**: el nombre del modelo queda en la metadata de la
  colección; `embed` y `rank` fallan si no coincide con el que se está usando.
- **PDF sin capa de texto**: `chunk` sale con código 1 y dice qué archivo. No
  hay OCR.

## Fuera de git

`references/`, `tesis-avance.pdf`, `data/` e `index.html` están en `.gitignore`:
son corpus de terceros y artefactos generados. Viajan por fuera del repositorio.

## Licencia

GPL-3.0-only. Ver `LICENSE`.
