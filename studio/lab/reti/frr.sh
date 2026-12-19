#!/usr/bin/env bash
# Accende o spegne FRRouting dentro un namespace del lab di reti (moduli 12 e 13).
#
#   sudo ./frr.sh avvia NOME [DEMONE...]   zebra più i demoni dati (di default ospfd)
#   sudo ./frr.sh ferma NOME
#
# Poi si configura il router con  sudo vtysh -N NOME  (la console di FRRouting,
# con i comandi simili a quelli di Cisco IOS).
set -uo pipefail

RADICE=$(cd "$(dirname "$0")" && pwd)
# shellcheck source=lib/comune.sh
. "$RADICE/lib/comune.sh"
serve_root

case ${1:-} in
    avvia) [[ $# -ge 2 ]] || { echo "Uso: sudo $0 avvia NOME [DEMONE...]" >&2; exit 2; }
           ns=$2; shift 2; frr_avvia "$ns" "$@" ;;
    ferma) [[ $# -eq 2 ]] || { echo "Uso: sudo $0 ferma NOME" >&2; exit 2; }
           frr_ferma "$2" ;;
    *) echo "Uso: sudo $0 avvia NOME [DEMONE...] | ferma NOME" >&2; exit 2 ;;
esac
