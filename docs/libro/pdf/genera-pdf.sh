#!/bin/sh
# Genera i tre PDF: il libro (tutti i capitoli NN-*.md in ordine), il glossario e il
# manuale dei comandi.
# Uso: sh docs/libro/pdf/genera-pdf.sh [libro] [glossario] [comandi]
#      (da qualsiasi directory; senza nomi li genera tutti e tre)
# Serve: pandoc (>= 3.1) e typst.
set -e
DIR=$(cd "$(dirname "$0")" && pwd)
LIBRO=$(dirname "$DIR")
OGGI=$(date +%d/%m/%Y)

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

if vuole libro; then
  pandoc "$LIBRO"/[0-9][0-9]-*.md \
    --from=gfm \
    --pdf-engine=typst \
    --lua-filter="$DIR/link-come-testo.lua" \
    --include-in-header="$DIR/stile.typ" \
    --toc --toc-depth=1 \
    -V papersize=a4 \
    -V margin.x=2.2cm -V margin.y=2.5cm \
    -M title="Libro di testo – DevOps Academy" \
    -M subtitle="Linux System Administration e preparazione all'esame EX200" \
    -M author="Domenico Nasso" \
    -M date="Aggiornato al $OGGI" \
    -M lang=it \
    -o "$DIR/libro-devops-academy.pdf"

  echo "Creato: $DIR/libro-devops-academy.pdf"
fi

# Glossario: PDF separato, stesso stile.
if vuole glossario; then
  pandoc "$LIBRO/glossario.md" \
    --from=gfm \
    --pdf-engine=typst \
    --lua-filter="$DIR/link-come-testo.lua" \
    --include-in-header="$DIR/stile.typ" \
    -V papersize=a4 \
    -V margin.x=2.2cm -V margin.y=2.5cm \
    -M lang=it \
    -o "$DIR/glossario.pdf"

  echo "Creato: $DIR/glossario.pdf"
fi

# Manuale dei comandi: PDF separato, con indice alfabetico, rimandi con il numero di pagina
# (comandi.lua) e testatina con le voci della pagina (stile-comandi.typ).
# Passa da un sorgente typst perché pandoc centra le tabelle: qui vanno a sinistra.
if vuole comandi; then
  SORGENTE=$(mktemp)
  trap 'rm -f "$SORGENTE"' EXIT
  pandoc "$LIBRO/comandi.md" \
    --from=gfm --to=typst --standalone \
    --lua-filter="$DIR/comandi.lua" \
    --include-in-header="$DIR/stile-comandi.typ" \
    --toc --toc-depth=2 \
    -V papersize=a4 -V fontsize=10pt \
    --variable-json=margin='{"x":"2.2cm","y":"2.5cm"}' \
    -M title="Manuale dei comandi" \
    -M subtitle="A cosa servono, come si scrivono, esempi ed errori da non rifare" \
    -M author="Domenico Nasso" \
    -M date="Aggiornato al $OGGI" \
    -M lang=it \
    | sed 's/align(center)\[#table(/align(left)[#table(/' > "$SORGENTE"
  typst compile - "$DIR/comandi.pdf" < "$SORGENTE"

  echo "Creato: $DIR/comandi.pdf"
fi
