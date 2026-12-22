#!/usr/bin/env bash
# Prepara la palestra del lab gitPractice: crea in palestra/l01/ i repository
# dei problemi 2, 3, 4 e Bonus, con una storia già scritta. Il repository del problema 1
# lo crei tu da zero, in palestra/l01/p1: prepara.sh non lo tocca mai.
#
#   ./prepara.sh 01       prepara (o rigenera) i problemi 2, 3, 4 e Bonus
#   ./prepara.sh 01 3     rigenera solo il problema 3
#
# Rilanciarlo cancella e ricrea il repository del problema (per il Bonus anche la
# cartella remoti/): i tuoi file sessione-pN.txt, risposte-p4.md e allinea.sh
# stanno fuori dai repository e restano.
set -euo pipefail

RADICE=$(cd "$(dirname "$0")" && pwd)
PALESTRA=${PALESTRA:-$RADICE/palestra}

if (($# < 1)) || [[ $1 != 01 ]]; then
    echo "Uso: $0 01 [2|3|4|Bonus]" >&2
    exit 2
fi
if ((EUID == 0)); then
    echo "Lancia prepara.sh senza sudo: la palestra è tua, non di root." >&2
    exit 2
fi
command -v git >/dev/null || { echo "Manca git: sudo dnf install -y git" >&2; exit 2; }

L=$PALESTRA/l01
mkdir -p "$L"

# Autore e date fissi: la storia preparata è identica a ogni rilancio.
export GIT_AUTHOR_NAME="Lab gitPractice" GIT_AUTHOR_EMAIL="lab@esempio.invalid"
export GIT_COMMITTER_NAME="Lab gitPractice" GIT_COMMITTER_EMAIL="lab@esempio.invalid"
GIORNO=1

registra() {
    local d
    d=$(printf '2026-12-%02d 10:00:00 +0100' "$GIORNO")
    GIORNO=$((GIORNO + 1))
    git add -A
    GIT_AUTHOR_DATE=$d GIT_COMMITTER_DATE=$d git commit -q -m "$1"
}

nuovo_repo() {
    rm -rf "$L/$1"
    mkdir "$L/$1"
    cd "$L/$1"
    git init -q -b master
    git config advice.detachedHead false
    GIORNO=1
}

pBonus() {
    rm -rf "$L/pBonus" "$L/remoti"
    mkdir -p "$L/remoti"
    # Il primo server: un repository nudo con tre rami e due etichette.
    git init -q --bare -b master "$L/remoti/origine.git"
    nuovo_repo .lavoro-pBonus
    printf '# Rubrica\n' >README.md
    registra "Primo commit"
    printf 'mario;3331234567\n' >rubrica.csv
    registra "Prima voce della rubrica"
    git tag -a v1.0 -m "Prima versione"
    git switch -q -c devel
    printf 'mario;3331234567\nlucia;3207654321\n' >rubrica.csv
    registra "Seconda voce (in prova)"
    git switch -q master
    git switch -q -c feature/ricerca
    printf '#!/bin/sh\ngrep -i "$1" rubrica.csv\n' >cerca.sh
    registra "Ricerca per nome"
    git switch -q master
    printf '# Rubrica\n\nUna voce per riga: nome;telefono\n' >README.md
    registra "Formato della rubrica"
    git tag v1.1
    git push -q "$L/remoti/origine.git" --all
    git push -q "$L/remoti/origine.git" --tags
    cd "$L"
    rm -rf "$L/.lavoro-pBonus"
    # Il tuo clone di lavoro, collegato al primo server.
    git clone -q "$L/remoti/origine.git" "$L/pBonus"
    echo "Problema Bonus pronto: $L/pBonus (server in $L/remoti)"
}

p2() {
    nuovo_repo p2
    printf '# Magazzino\n\nApplicazione di gestione del magazzino.\n' >README.md
    registra "Primo commit: README"

    printf '[server]\nporta = 8080\n' >app.conf
    printf 'DB_USER=magazzino\nDB_PASSWORD=Sup3rS3greta!\n' >credenziali.env
    registra "Configurazione dell'applicazione"

    printf '#!/bin/sh\nexec ./magazzino --config app.conf\n' >avvia.sh
    chmod +x avvia.sh
    registra "Aggiunto script di avvio"
    git tag v0.1

    git switch -q -c devel
    printf 'DB_USER=magazzino\nDB_PASSWORD=Sup3rS3greta!\nDB_HOST=db-sviluppo\n' >credenziali.env
    printf '[sviluppo]\nlog = debug\n' >dev.conf
    registra "Ambiente di sviluppo"

    git switch -q master
    printf 'DB_USER=magazzino\nDB_PASSWORD=Anc0raP1uS3greta?\n' >credenziali.env
    printf '# Magazzino\n\nApplicazione di gestione del magazzino.\nAvvio: ./avvia.sh\n' >README.md
    registra "Nuova password e note sull'avvio"

    printf '[server]\nporta = 8081\n' >app.conf
    registra "Porta configurabile"
    echo "Problema 2 pronto: $L/p2"
}

p3() {
    nuovo_repo p3
    printf '[server]\nporta = 8080\nhost = 127.0.0.1\ntimeout = 30\n\n[database]\nnome = magazzino\nutente = app\n\n[log]\nlivello = info\nfile = /var/log/app.log\n' >config.ini
    printf '# Servizio magazzino\n' >README.md
    registra "Configurazione iniziale"

    git switch -q -c feature
    sed -i -e 's/^porta = 8080/porta = 9090/' -e 's/^host = 127.0.0.1/host = 0.0.0.0/' \
        -e 's/^nome = magazzino$/nome = magazzino_v2/' config.ini
    printf 'Nuovo schema del database: magazzino_v2\n' >NOTE-feature.txt
    registra "Nuovo database e ascolto su tutte le interfacce"

    git switch -q master
    sed -i 's/^porta = 8080/porta = 8081/' config.ini
    registra "Porta 8081 in produzione"
    sed -i 's|^file = /var/log/app.log|file = /var/log/magazzino.log|' config.ini
    registra "Log dedicato al magazzino"
    echo "Problema 3 pronto: $L/p3"
}

p4() {
    nuovo_repo p4
    printf 'fruit:\n apple:\n  macintosh:\n pear:\n' >foo.yaml
    registra "Primo foo.yaml"

    git switch -q -c devel
    printf 'fruit:\n    apple:\n  macintosh:\n  pear:\n' >foo.yaml
    registra "Indentazione rivista (devel)"

    git switch -q master
    printf 'fruit:\n  apple:\n    macintosh:\n  pear:\n' >foo.yaml
    registra "Indentazione a due spazi (master)"
    echo "Problema 4 pronto: $L/p4"
}

case ${2:-tutti} in
    2) p2 ;;
    3) p3 ;;
    4) p4 ;;
    [Bb]onus) pBonus ;;
    tutti) p2; p3; p4; pBonus ;;
    *) echo "Problema sconosciuto: $2 (si preparano solo 2, 3, 4 e Bonus)" >&2; exit 2 ;;
esac
