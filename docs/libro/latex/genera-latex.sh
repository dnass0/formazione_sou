#!/bin/sh
# Versione di prova in LaTeX del libro, del glossario e del manuale dei comandi (separata da ../pdf/).
# Uso: sh docs/libro/latex/genera-latex.sh [libro] [glossario] [comandi]
#      (da qualsiasi directory; senza nomi li genera tutti e tre)
# Serve: pandoc (>= 3.1) e tectonic (in ~/.local/bin o nel PATH).
set -e
DIR=$(cd "$(dirname "$0")" && pwd)
LIBRO=$(dirname "$DIR")
OGGI=$(date +%d/%m/%Y)
PATH="$HOME/.local/bin:$PATH"

# Che cosa generare: i nomi passati allo script, oppure tutto.
COSA=${*:-libro glossario comandi}
for nome in $COSA; do
  case $nome in
    libro|glossario|comandi) ;;
    *) echo "Nome sconosciuto: $nome (scegli fra libro, glossario, comandi)" >&2; exit 2 ;;
  esac
done
vuole() {
  case " $COSA " in
    *" $1 "*) return 0 ;;
    *) return 1 ;;
  esac
}

COMUNI="--from=gfm --syntax-highlighting=none
  --lua-filter=$LIBRO/pdf/link-come-testo.lua --lua-filter=$DIR/tabelle-grassetto.lua --lua-filter=$DIR/titoli-spezzabili.lua --lua-filter=$DIR/virgolette.lua --lua-filter=$DIR/senza-separatori.lua
  --wrap=preserve
  --include-in-header=$DIR/stile.tex
  -V papersize=a4 -V geometry=hmargin=2.2cm,vmargin=2.5cm -V fontsize=11pt
  -V colorlinks=true -V linkcolor=black -V urlcolor=black -V toccolor=black
  -V lang=it"
# Libro e glossario: un percorso lungo può andare a capo dopo una /.
SPEZZA="--lua-filter=$DIR/codice-spezzabile.lua"

cd "$DIR"

if vuole libro; then
  pandoc "$LIBRO"/[0-9][0-9]-*.md $COMUNI $SPEZZA --standalone \
    --top-level-division=chapter -V documentclass=report \
    --toc --toc-depth=1 \
    -M title="Libro di testo – DevOps Academy" \
    -M subtitle="Linux System Administration e preparazione all'esame EX200" \
    -M author="Domenico Nasso" \
    -M date="Aggiornato al $OGGI" \
    -o "$DIR/libro-devops-academy.tex"
  python3 "$DIR/bordi-verticali.py" "$DIR/libro-devops-academy.tex"
  tectonic libro-devops-academy.tex
  echo "Creato: $DIR/libro-devops-academy.pdf"
fi

if vuole glossario; then
  pandoc "$LIBRO/glossario.md" $COMUNI $SPEZZA --standalone \
    --top-level-division=chapter -V documentclass=report \
    -o "$DIR/glossario.tex"
  tectonic glossario.tex
  echo "Creato: $DIR/glossario.pdf"
fi

# Manuale dei comandi: comandi.lua va prima di link-come-testo.lua, perché i rimandi interni
# restino, con il numero di pagina. I comandi vanno a capo solo agli spazi.
if vuole comandi; then
  pandoc "$LIBRO/comandi.md" --lua-filter="$LIBRO/pdf/comandi.lua" $COMUNI --standalone \
    --include-in-header="$DIR/stile-comandi.tex" \
    --top-level-division=chapter -V documentclass=report \
    --toc --toc-depth=2 \
    -M title="Manuale dei comandi" \
    -M subtitle="A cosa servono, come si scrivono, esempi ed errori da non rifare" \
    -M author="Domenico Nasso" \
    -M date="Aggiornato al $OGGI" \
    -o "$DIR/comandi.tex"
  python3 "$DIR/bordi-verticali.py" "$DIR/comandi.tex"
  tectonic comandi.tex
  echo "Creato: $DIR/comandi.pdf"
fi
