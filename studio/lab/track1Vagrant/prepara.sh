#!/usr/bin/env bash
# Prepara la palestra di una lezione del lab track1Vagrant: crea palestra/lNN/.
# Gira sul Mac, dove girano Vagrant e VirtualBox. Non crea Vagrantfile né
# macchine: quelli sono il tuo lavoro.
#
#   ./prepara.sh 01       prepara la lezione 01
#   ./prepara.sh tutte    prepara tutte le lezioni
#
# Rilanciarlo non tocca mai i tuoi file né le tue macchine.
set -eu

RADICE=$(cd "$(dirname "$0")" && pwd)
PALESTRA=${PALESTRA:-$RADICE/palestra}
LEZIONI="01 02 03 04 05"

serve() {
    command -v "$1" >/dev/null || echo "Attenzione: manca il comando $1. Vedi «Preparare il Mac» in 00-percorso.md." >&2
}

prepara() {
    case " $LEZIONI " in
        *" $1 "*) ;;
        *)
            echo "Lezione sconosciuta: $1 (lezioni: $LEZIONI)" >&2
            exit 2
            ;;
    esac
    mkdir -p "$PALESTRA/l$1"
    echo "Pronta: $PALESTRA/l$1"
}

if [ $# -ne 1 ]; then
    echo "Uso: $0 NN | tutte" >&2
    exit 2
fi

serve vagrant
serve VBoxManage
serve curl

if [ "$1" = tutte ]; then
    for n in $LEZIONI; do prepara "$n"; done
else
    prepara "$1"
fi
