#!/usr/bin/env bash
# Prepara la palestra di una lezione del lab AdminLinux: crea palestra/lNN/dati/
# con i file su cui lavorare. Non tocca utenti, dischi o servizi: quello lo fai tu,
# nei problemi «Sistema». Uniche eccezioni: la lezione 09 avvia qualche processo
# di prova e la 11 scrive alcuni messaggi nel journal.
#
#   ./prepara.sh 03       prepara la lezione 03
#   ./prepara.sh tutte    prepara tutte le lezioni
#
# Rilanciarlo rigenera dati/ da zero, ma non tocca mai i tuoi file pN.sh,
# p2.cron e risposte.txt, che stanno fuori da dati/.
set -euo pipefail

RADICE=$(cd "$(dirname "$0")" && pwd)
PALESTRA=${PALESTRA:-$RADICE/palestra}
LEZIONI=(01 02 03 04 05 06 07 08 09 10 11 12 13 14 15)

if ((EUID == 0)); then
    echo "Lancia prepara.sh senza sudo: la palestra è tua, non di root." >&2
    exit 2
fi

# Avvisa se manca un comando che la lezione usa.
serve() {
    command -v "$1" >/dev/null || echo "Attenzione: manca il comando $1 (pacchetto $2). Vedi «Preparare la macchina» in 00-percorso.md." >&2
}

leggimi() {
    printf '%s\n' "$@" >dati/LEGGIMI
}

l01() {
    leggimi "Le risposte del problema 1 vanno in risposte.txt, in questa cartella (non in dati/)." \
        "Il comando del problema 2 va in p2.sh."
}

l02() {
    # Problema 2: una scrivania in disordine
    mkdir -p dati/scrivania
    (
        cd dati/scrivania
        printf 'jpg\n' >foto1.jpg
        printf 'jpg\n' >foto2.JPG
        printf 'comprare il latte\n' >note.txt
        printf 'pane\nuova\n' >"lista spesa.txt"
        printf '%%PDF-1.4\n' >relazione.pdf
        touch -d '2026-01-15 12:00' relazione.pdf
        printf 'non si vede\n' >.nascosto.txt
        printf 'vecchia bozza\n' >bozza.txt~
        printf 'vecchia versione\n' >vecchia.txt~
    )
    # Problema 3: file misteriosi da indagare con ls, stat e file
    mkdir -p dati/misteri
    (
        cd dati/misteri
        printf 'ciao\n' >a.txt
        cp a.txt z-copia.txt
        ln a.txt k-link.txt
        ln -s a.txt s-link
        head -c 3000 /dev/zero >b.bin
        printf 'contenuto compresso\n' | gzip >c
        touch -d '3 days ago' a.txt
        touch -d '1 day ago' z-copia.txt
        touch -d '10 days ago' b.bin
        touch -d '5 hours ago' c
        touch -h -d '2 days ago' s-link
    )
}

l03() {
    local seq=(a b a c a b d a b c a e a b c a b a d c b a) i=0 x ip
    declare -A ips=([a]=203.0.113.7 [b]=198.51.100.23 [c]=192.0.2.44 [d]=10.0.0.5 [e]=192.0.2.10)
    local -a url=(/ /login /api/stato /static/app.js /admin)
    for x in "${seq[@]}"; do
        ip=${ips[$x]}
        printf '%s - - [30/Nov/2026:10:%02d:%02d +0100] "GET %s HTTP/1.1" 200 %d\n' \
            "$ip" $((i / 2)) $((i * 7 % 60)) "${url[i % 5]}" $((200 + i * 37))
        i=$((i + 1))
    done >dati/accessi.log

    mkdir -p dati/var/log/app dati/var/log/web dati/var/cache/dir.log
    (
        cd dati/var
        head -c 20480 /dev/zero >log/app/app.log
        head -c 20480 /dev/zero >log/app/app.log.1
        head -c 1024 /dev/zero >log/app/piccolo.log
        head -c 20480 /dev/zero >log/app/recente.log
        head -c 51200 /dev/zero >"log/web/accessi vecchi.log"
        head -c 30720 /dev/zero >log/web/errori.LOG
        head -c 15360 /dev/zero >cache/vecchio.log
        head -c 100 /dev/zero >cache/dir.log/x
        ln -s app.log log/app/collegamento.log
        touch -d '60 days ago' log/app/app.log log/app/app.log.1 log/app/piccolo.log cache/dir.log/x cache/dir.log
        touch -d '2 days ago' log/app/recente.log
        touch -d '45 days ago' "log/web/accessi vecchi.log"
        touch -d '90 days ago' log/web/errori.LOG
        touch -d '40 days ago' cache/vecchio.log
    )

    mkdir -p dati/etc/web dati/etc/db dati/etc/.nascosta
    printf 'porta=80\n' >dati/etc/app.conf
    printf 'nome=sito uno\n' >"dati/etc/web/sito uno.conf"
    printf 'utente=db\n' >dati/etc/db/db.conf
    printf 'vecchio\n' >dati/etc/db/db.conf.bak
    printf 'password=segreta\n' >dati/etc/.nascosta/segreto.conf
    printf 'appunti\n' >dati/etc/note.txt

    cat >dati/messages <<'EOF'
Nov 30 10:00:01 lab sshd[812]: Failed password for root from 203.0.113.7 port 50122 ssh2
Nov 30 10:00:05 lab app[900]: FAIL: connessione al database
Nov 30 10:01:00 lab app[900]: avvio completato
Nov 30 10:02:13 lab kernel: usb 1-1: device descriptor read/64, error -71
Nov 30 10:03:00 lab app[900]: retry dopo failure temporanea
Nov 30 10:04:44 lab sshd[815]: Failed password for mario from 198.51.100.23 port 40100 ssh2
Nov 30 10:05:00 lab crond[700]: (root) CMD (run-parts /etc/cron.hourly)
Nov 30 10:06:30 lab app[901]: Failover completato
EOF
}

l04() {
    cat >dati/controllo.sh <<'EOF'
#!/bin/bash
# Controllo notturno: scrive i risultati su stdout e gli errori su stderr.
echo "ok: disco"
echo "ERRORE: servizio web fermo" >&2
echo "ok: memoria"
echo "ERRORE: certificato scaduto" >&2
EOF
    chmod 755 dati/controllo.sh
    printf 'ok: ieri\n' >dati/ok.log
    printf 'vecchio errore di ieri\n' >dati/errori.log
    printf '%s\n' zeno anna mario anna zeno bruno mario >dati/nomi.txt
}

l05() {
    cat >dati/lab-sshd.conf <<'EOF'
# Configurazione di prova per il lab
#Port 22
#AddressFamily any
ListenAddress 0.0.0.0
# --- blocco da togliere: inizio
UseDNS yes
GSSAPIAuthentication yes
# --- blocco da togliere: fine
PermitRootLogin yes
PasswordAuthentication yes
X11Forwarding yes
AllowTcpForwarding yes
PrintMotd yes
Banner none
EOF
    printf '%s\n' latte pane uova --- mele pere --- 'olio sale' pepe >dati/spesa.txt
    printf -- '-- firmato: il sistemista\n' >dati/firma.txt
}

l06() { leggimi "Lezione «Sistema»: lavori sulla VM con sudo. Qui non ci sono dati."; }
l07() { leggimi "Lezione «Sistema»: lavori in /srv/adminlab con sudo. Servono gli utenti della lezione 06."; }
l08() { leggimi "Lezione «Sistema»: serve un secondo disco nella VM (vedi la lezione)."; }

# I processi di prova della lezione 09 si ricordano in .processi, fuori da dati/,
# così una nuova preparazione chiude quelli vecchi.
l09() {
    local f=../.processi-l09 pid
    if [[ -f $f ]]; then
        while read -r pid; do kill -KILL "$pid" 2>/dev/null || true; done <"$f"
    fi
    : >"$f"
    cat >dati/macina.sh <<'EOF'
#!/bin/bash
# Un calcolo lungo: scrive un passo di avanzamento ogni 5 secondi, per sempre.
i=0
while :; do
    i=$((i + 1))
    echo "passo $i $(date +%T)"
    sleep 5
done
EOF
    cat >dati/ribelle.sh <<'EOF'
#!/bin/bash
# Un processo che lavora per sempre. «gentile» chiude bene quando riceve SIGTERM,
# «testardo» lo ignora.
modo=$1 n=$2
registro=$(dirname "$0")/chiusure.log
if [[ $modo == gentile ]]; then
    trap 'echo "chiuso bene $n" >>"$registro"; exit 0' TERM
else
    trap '' TERM
fi
while :; do sleep 1; done
EOF
    chmod 755 dati/macina.sh dati/ribelle.sh
    nohup "$PWD/dati/ribelle.sh" gentile 1 >/dev/null 2>&1 &
    echo $! >>"$f"
    nohup "$PWD/dati/ribelle.sh" gentile 2 >/dev/null 2>&1 &
    echo $! >>"$f"
    nohup "$PWD/dati/ribelle.sh" testardo 3 >/dev/null 2>&1 &
    echo $! >>"$f"
    # Un genitore distratto: il figlio muore e nessuno raccoglie il suo stato.
    nohup bash -c 'sleep 1 & exec -a lab-genitore sleep 3600' >/dev/null 2>&1 &
    echo $! >>"$f"
    echo "Avviati tre ribelle.sh e un lab-genitore (lezione 09)."
}

l10() {
    serve bzip2 bzip2
    serve cpio cpio
    mkdir -p dati/sito/css dati/sito/img dati/sito/cache dati/sito/conf dati/backup
    printf '<h1>Benvenuti</h1>\n' >dati/sito/index.html
    printf 'body { margin: 0 }\n' >dati/sito/css/stile.css
    printf '\x89PNG\r\n\x1a\n' >dati/sito/img/logo.png
    printf 'temporaneo\n' >dati/sito/cache/pagina.tmp
    printf 'appunto\n' >dati/sito/note.tmp
    printf 'porta=8080\n' >dati/sito/conf/app.conf
    printf 'host=localhost\n' >dati/sito/conf/db.conf
    local t
    t=$(mktemp -d)
    mkdir -p "$t/etc/app" "$t/etc/db" "$t/var/log"
    printf 'versione=1\n' >"$t/etc/app/app.conf"
    printf 'altro=1\n' >"$t/etc/app/altro.conf"
    printf 'db=1\n' >"$t/etc/db/db.conf"
    printf 'log\n' >"$t/var/log/x.log"
    tar cjf dati/vecchio.tar.bz2 -C "$t" etc var
    rm -rf "$t"
}

l11() {
    serve logger util-linux
    cat >dati/lab-orologio.sh <<'EOF'
#!/bin/bash
# Un servizio minimo: ogni 10 secondi scrive l'ora su stdout.
while :; do
    echo "tic $(date +%T)"
    sleep 10
done
EOF
    chmod 755 dati/lab-orologio.sh
    # Messaggi di prova nel journal, marcati con un numero di preparazione.
    local id=$RANDOM$RANDOM
    echo "$id" >dati/id
    logger -t lab-allarme -p user.info "[$id] backup avviato"
    logger -t lab-allarme -p user.err "[$id] backup fallito"
    logger -t lab-allarme -p user.warning "[$id] ventola lenta"
    logger -t lab-allarme -p user.crit "[$id] disco al 97%"
    logger -t lab-altro -p user.err "[$id] non sono io"
    echo "Scritti 5 messaggi nel journal (preparazione $id)."
}

l12() {
    serve crontab cronie
    cat >dati/battito.sh <<'EOF'
#!/bin/bash
# Lascia un segno del passaggio: l'ora corrente, in secondi dal 1970.
date +%s >"$(dirname "$0")/battito.txt"
EOF
    chmod 755 dati/battito.sh
}

l13() {
    serve ipcalc ipcalc
    leggimi "Lezione di rete: attento a non toccare la connessione che usi per entrare nella VM."
}
l14() { leggimi "Lezione «Sistema»: installi e configuri pacchetti con sudo."; }
l15() { leggimi "La prova finale: tutto sulla VM, con sudo. Leggi la lezione e fai partire il cronometro."; }

prepara() {
    local n=$1 cartella=$PALESTRA/l$1
    if ! declare -F "l$n" >/dev/null; then
        echo "Lezione sconosciuta: $n (valide: ${LEZIONI[*]})" >&2
        return 2
    fi
    mkdir -p "$cartella"
    if [[ -d $cartella/dati ]]; then
        chmod -R u+rwx "$cartella/dati"
        rm -rf "$cartella/dati"
    fi
    mkdir "$cartella/dati"
    (cd "$cartella" && "l$n")
    echo "Pronta: $cartella"
}

case ${1:-} in
    "" | -h | --help)
        echo "Uso: $0 NN|tutte   (lezioni: ${LEZIONI[*]})" >&2
        [[ -n ${1:-} ]]
        ;;
    tutte)
        for n in "${LEZIONI[@]}"; do prepara "$n"; done
        ;;
    *)
        prepara "$1"
        ;;
esac
