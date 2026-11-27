EMACS ?= emacs
BATCH := $(EMACS) -Q --batch

SOURCES := everforest-themes.el everforest.el \
           $(wildcard everforest-*-theme.el)

TEST := test/everforest-theme-test.el
PYTHON ?= python3

.PHONY: all compile test preview clean

all: compile test

compile:
	$(BATCH) -L . -f batch-byte-compile $(SOURCES)

test:
	$(BATCH) -L . -L test -l $(TEST) -f ert-run-tests-batch-and-exit

preview-palette.json: everforest-themes.el tools/export-palette.el
	$(BATCH) -L . -l tools/export-palette.el > $@

preview.png: tools/render-preview.py preview-palette.json
	$(PYTHON) tools/render-preview.py preview-palette.json preview.png

preview: preview.png

clean:
	rm -f *.elc test/*.elc preview-palette.json
