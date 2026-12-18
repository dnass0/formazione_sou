#!/usr/bin/env bash
# shellcheck disable=SC2317  # le funzioni qui sotto le chiamano i moduli
# Prepara la palestra di una lezione del lab di reti: crea palestra/mMM/lL/ con
# dati/ (i dati della tua variante, le catture, i file da leggere) e, nei problemi
# Guasto e in alcuni Risposte, costruisce la rete su cui lavorare.
#
#   sudo ./prepara.sh 03 2             modulo 03, lezione 2, variante nuova
#   sudo ./prepara.sh 03 2 --seme 41   rifà esattamente la variante 41
#   sudo ./prepara.sh 03 3 --seme 41 --guasto   accende la rete del Guasto
#
# Gira nella VM «reti» con sudo, perché crea namespace di rete. Rilanciarlo
# rigenera dati/ e la rete da zero, ma non tocca mai i tuoi file pN.sh,
# previsione*.txt e risposte.txt, che stanno fuori da dati/.
set -uo pipefail

RADICE=$(cd "$(dirname "$0")" && pwd)
PALESTRA=${PALESTRA:-$RADICE/palestra}
BASE=$(mktemp -d)
trap 'rm -rf "$BASE"' EXIT

# shellcheck source=lib/comune.sh
. "$RADICE/lib/comune.sh"
for f in "$RADICE"/moduli/m[0-9][0-9].sh; do
    # shellcheck source=/dev/null
    . "$f"
done

uso() {
    echo "Uso: sudo $0 MM L [--seme N]   (es. sudo $0 01 1)" >&2
    echo "Lezioni pronte: $(declare -F | awk '{print $3}' | sed -n 's/^prepara_\([0-9]*\)_\([0-9]*\)$/\1.\2/p' | sort | paste -sd' ' -)" >&2
    exit 2
}

# Avvisa se manca un comando che la lezione usa.
serve() {
    command -v "$1" >/dev/null || echo "Attenzione: manca il comando $1 (pacchetto $2). Rilancia il provisioning: vagrant provision reti" >&2
}

leggimi() { printf '%s\n' "$@" >>dati/LEGGIMI; }
variante() { printf '%s\n' "$@" >>dati/variante.txt; }

[[ $# -ge 2 ]] || uso
MM=$1 LL=$2
shift 2
SEME_DATO=
export PREPARA_OPZ=
while [[ $# -gt 0 ]]; do
    case $1 in
        --seme) [[ ${2:-} =~ ^[0-9]+$ ]] || uso; SEME_DATO=$2; shift 2 ;;
        --*) PREPARA_OPZ=$1; shift ;;   # per esempio --guasto: lo legge la lezione
        *) uso ;;
    esac
done
declare -F "prepara_${MM}_${LL}" >/dev/null || { echo "Lezione sconosciuta: $MM $LL" >&2; uso; }
serve_root

L=$PALESTRA/m$MM/l$LL
mkdir -p "$L"
rm -rf "$L/dati"
mkdir "$L/dati"
VSEME=${SEME_DATO:-$(( $(od -An -tu2 -N2 /dev/urandom | tr -d ' ') % 1000 + 1 ))}
echo "$VSEME" >"$L/.seme"
rm -f "$L/.esiti"
semina "$VSEME"
cd "$L" || exit 2
if declare -F "variante_${MM}_${LL}" >/dev/null; then "variante_${MM}_${LL}"; fi
"prepara_${MM}_${LL}"
rc=$?
# La palestra è tua, non di root: i file preparati con sudo tornano a te.
if [[ -n ${SUDO_USER:-} ]]; then chown -R "$SUDO_USER": "$PALESTRA"; fi
echo "Pronta: $L (variante $VSEME; per rifarla uguale: sudo ./prepara.sh $MM $LL --seme $VSEME)"
[[ -f dati/variante.txt ]] && { echo "--- la tua variante (dati/variante.txt) ---"; cat dati/variante.txt; }
exit "$rc"
