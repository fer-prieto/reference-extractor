PY := .venv/bin/python
REFS := $(wildcard references/*.pdf)
STAMP := data/chroma/.indexed

all: index.html

# --- corpus ---------------------------------------------------------------
data/thesis.jsonl: tesis-avance.pdf bin/chunk lib/citas.py
	@mkdir -p data
	$(PY) bin/chunk --source "Tesis (avance)" $< > $@

data/refs.jsonl: $(REFS) sources.map bin/chunk lib/citas.py
	@mkdir -p data
	@: > $@
	@for pdf in $(REFS); do \
		name=$$(basename "$$pdf" .pdf); \
		label=$$(awk -F'\t' -v n="$$name" '$$1==n{print $$2}' sources.map); \
		$(PY) bin/chunk --source "$${label:-$$name}" "$$pdf" >> $@ \
			|| echo "AVISO: sin capa de texto, queda fuera: $$pdf" >&2; \
	done

# --- índice ---------------------------------------------------------------
$(STAMP): data/refs.jsonl bin/embed lib/citas.py
	@mkdir -p data/chroma
	$(PY) bin/embed --reset < data/refs.jsonl
	@touch $@

# --- ranking y visor ------------------------------------------------------
data/ranking.json: data/thesis.jsonl $(STAMP) bin/rank
	$(PY) bin/rank -o $@ < data/thesis.jsonl

index.html: data/ranking.json bin/render
	$(PY) bin/render $< -o $@

# --- opcional: markdown legible de cada PDF (skill pdfmd) -----------------
md: tesis-avance.pdf $(REFS)
	@command -v pdfmd >/dev/null || { echo "pdfmd no está en PATH (skill opencode-skill-pdf2md)"; exit 1; }
	@mkdir -p md
	@for pdf in tesis-avance.pdf $(REFS); do pdfmd "$$pdf" -o "md/$$(basename "$$pdf" .pdf).md"; done

clean:
	rm -rf data index.html

.PHONY: all md clean
