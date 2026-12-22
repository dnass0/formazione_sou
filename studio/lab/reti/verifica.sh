#!/usr/bin/env bash
# shellcheck disable=SC2317  # le prove le chiama lezione() per nome
# Correttore del lab di reti. Prova la rete dall'esterno: chi raggiunge chi, per
# quale strada, cosa passa sul filo, com'è configurato il sistema. Non contiene
# soluzioni: solo controlli e, per le risposte fisse, le loro impronte sha256.
#
#   sudo ./verifica.sh 03 2 1    modulo 03, lezione 2, problema 1
#   sudo ./verifica.sh 03 2      tutta la lezione
#   sudo ./verifica.sh 03        tutte le lezioni preparate del modulo
#   ./verifica.sh stato          l'ultimo esito di ogni problema provato
#
# Attenzione: nei problemi Costruisci il correttore cancella TUTTI i namespace di
# rete e lancia il tuo pN.sh da zero (Infrastructure as Code). Una rete Guasto
# su cui stai lavorando va rifatta con prepara.sh.
set -u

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
    echo "Uso: sudo $0 MM [L [P]] | stato" >&2
    exit 2
}

stato() {
    local d m l riga p
    echo "Ultimo esito di ogni problema provato ($PALESTRA)."
    echo "ok passa   NO non passa   · mai provato"
    for d in "$PALESTRA"/m[0-9][0-9]/l[0-9]; do
        [[ -d $d ]] || continue
        m=${d%/*}; m=${m##*/m}; l=${d##*/l}
        riga=
        for p in $(declare -F | awk '{print $3}' | sed -n "s/^p_${m}_${l}_\([0-9]*\)$/\1/p" | sort -n); do
            if [[ -f $d/.esiti ]] && grep -q "^$p " "$d/.esiti"; then
                riga+=" $p:$(awk -v p="$p" '$1 == p {e = $2} END {print e}' "$d/.esiti")"
            else
                riga+=" $p:·"
            fi
        done
        printf 'm%s l%s  variante %-5s%s\n' "$m" "$l" "$(cat "$d/.seme" 2>/dev/null || echo -)" "$riga"
    done
}

# Una lezione: carica la variante e lancia i problemi chiesti.
lezione() {
    MM=$1 LL=$2
    local solo=${3:-} p prima
    L=$PALESTRA/m$MM/l$LL
    if [[ ! -d $L/dati ]]; then
        echo "Manca $L/dati: lancia prima  sudo ./prepara.sh $MM $LL" >&2
        return 2
    fi
    local -a prove
    mapfile -t prove < <(declare -F | awk '{print $3}' | grep "^p_${MM}_${LL}_" | sort -t_ -k4,4n)
    # I problemi che leggono la rete lasciata accesa da prepara.sh (elencati nel
    # modulo in VIVE_MM_L) vanno per primi: gli altri la cancellano.
    local vive_var="VIVE_${MM}_${LL}" v
    local -a vive=() altre=()
    for p in "${prove[@]}"; do
        v=" ${!vive_var:-} "
        if [[ $v == *" ${p##*_} "* ]]; then vive+=("$p"); else altre+=("$p"); fi
    done
    prove=("${vive[@]}" "${altre[@]}")
    if [[ -n $solo ]]; then
        if ! declare -F "p_${MM}_${LL}_$solo" >/dev/null; then
            echo "Il problema $solo della lezione $MM.$LL si controlla a mano, con Claude: vedi la lezione." >&2
            return 2
        fi
        prove=("p_${MM}_${LL}_$solo")
    fi
    cd "$L" || return 2
    for p in "${prove[@]}"; do
        P=${p##*_}
        leggi_seme
        if declare -F "variante_${MM}_${LL}" >/dev/null; then "variante_${MM}_${LL}"; fi
        printf '\n== Modulo %s, lezione %s, problema %s (variante %s) ==\n' "$MM" "$LL" "$P" "$VSEME"
        prima=$FALLITE
        "$p"
        touch .esiti
        sed -i "/^$P /d" .esiti
        if ((FALLITE == prima)); then echo "$P ok" >>.esiti; else echo "$P NO" >>.esiti; fi
        if [[ -n ${SUDO_USER:-} ]]; then chown "$SUDO_USER": .esiti; fi
    done
}

[[ $# -ge 1 ]] || uso
if [[ $1 == stato ]]; then
    stato
    exit 0
fi
[[ $1 =~ ^[0-9][0-9]$ ]] || uso
serve_root
if [[ $# -ge 2 ]]; then
    lezione "$1" "$2" "${3:-}" || exit $?
else
    trovata=
    for d in "$PALESTRA/m$1"/l[0-9]; do
        [[ -d $d/dati ]] || continue
        trovata=si
        lezione "$1" "${d##*/l}"
    done
    [[ -n $trovata ]] || { echo "Nessuna lezione del modulo $1 preparata." >&2; exit 2; }
fi
printf '\nPassate: %d   Non passate: %d\n' "$PASSATE" "$FALLITE"
((FALLITE == 0))
