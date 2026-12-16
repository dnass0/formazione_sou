#!/bin/sh
# Versione di prova in LaTeX del libro e del glossario (separata da ../pdf/).
# Uso: sh docs/libro/latex/genera-latex.sh   (da qualsiasi directory)
# Serve: pandoc (>= 3.1) e tectonic (in ~/.local/bin o nel PATH).
set -e
DIR=$(cd "$(dirname "$0")" && pwd)
LIBRO=$(dirname "$DIR")
OGGI=$(date +%d/%m/%Y)
PATH="$HOME/.local/bin:$PATH"

COMUNI="--from=gfm --syntax-highlighting=none
  --lua-filter=$LIBRO/pdf/link-come-testo.lua --lua-filter=$DIR/tabelle-grassetto.lua --lua-filter=$DIR/codice-spezzabile.lua --lua-filter=$DIR/titoli-spezzabili.lua --lua-filter=$DIR/virgolette.lua --lua-filter=$DIR/senza-separatori.lua
  --wrap=preserve
  --include-in-header=$DIR/stile.tex
  -V papersize=a4 -V geometry=hmargin=2.2cm,vmargin=2.5cm -V fontsize=11pt
  -V colorlinks=true -V linkcolor=black -V urlcolor=black -V toccolor=black
  -V lang=it"

# 1. Sorgenti .tex
pandoc "$LIBRO"/[0-9][0-9]-*.md $COMUNI --standalone \
  --top-level-division=chapter -V documentclass=report \
  --toc --toc-depth=1 \
  -M title="Libro di testo – DevOps Academy" \
  -M subtitle="Linux System Administration e preparazione all'esame EX200" \
  -M author="Domenico Nasso" \
  -M date="Aggiornato al $OGGI" \
  -o "$DIR/libro-devops-academy.tex"

pandoc "$LIBRO/glossario.md" $COMUNI --standalone \
  --top-level-division=chapter -V documentclass=report \
  -o "$DIR/glossario.tex"

python3 "$DIR/bordi-verticali.py" "$DIR/libro-devops-academy.tex"

# 2. PDF
cd "$DIR"
tectonic libro-devops-academy.tex
tectonic glossario.tex
echo "Creati: $DIR/libro-devops-academy.pdf e $DIR/glossario.pdf"
