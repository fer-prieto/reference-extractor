PY := .venv/bin/python
MD := $(wildcard data/references/*.md)
STAMP := data/chroma/.indexed

all: index.html

data/chroma/.indexed: $(MD) bin/index lib/splitter.py lib/citas.py
	@mkdir -p data/chroma
	$(PY) bin/index --reset $(MD)
	@touch $@

data/scores.csv: data/tesis/tesis-avance.md $(STAMP) bin/score
	$(PY) bin/score -o $@

index.html: data/scores.csv data/tesis/tesis-avance.md bin/render lib/markdown.py lib/splitter.py
	$(PY) bin/render -o $@

clean:
	rm -rf data/chroma data/scores.csv index.html

.PHONY: all clean
