# shellcheck shell=bash
# shellcheck disable=SC2034,SC2154,SC2153  # variabili condivise con prepara.sh e verifica.sh
# Modulo 08 — Servizi EX200, su macchine vere: reti (client) e reti-b (server).
# Ogni prova controlla la parte della macchina su cui gira: il correttore va
# lanciato su tutte e due.

RETI=192.168.56.10
RETI_B=192.168.56.11

macchina() { echo "${MACCHINA:-$(hostname -s 2>/dev/null)}"; }

# Su quale macchina siamo: «reti», «reti-b», oppure una prova che boccia.
dove() {
    case $(macchina) in
        reti | reti-b) return 0 ;;
        *) boccia "si lancia nelle VM del lab" "questa macchina si chiama $(macchina): lancia il correttore su reti e su reti-b"; return 1 ;;
    esac
}

# Come l'utente del lab (rocky), anche quando il correttore gira con sudo
come_utente() { if [[ $UTENTE != root ]]; then sudo -u "$UTENTE" -H "$@"; else "$@"; fi; }

# La scheda della rete solo-host (192.168.56.0/24)
scheda56() { ip -o -4 addr show | awk '$4 ~ /^192\.168\.56\./ {print $2; exit}'; }

# La zona permanente di un'interfaccia. Su RHEL 9 può stare in due posti: nella
# configurazione permanente di firewalld, oppure (interfacce gestite da
# NetworkManager) nell'impostazione connection.zone del profilo attivo.
zona_permanente() {
    local z c
    z=$(firewall-cmd --permanent --get-zone-of-interface="$1" 2>/dev/null)
    if [[ -z $z || $z == "no zone" ]]; then
        c=$(nmcli -g GENERAL.CONNECTION device show "$1" 2>/dev/null)
        [[ -n $c ]] && z=$(nmcli -g connection.zone connection show "$c" 2>/dev/null)
    fi
    echo "$z"
}

# Elenco ordinato di servizi o porte di una zona (permanente se $3 = permanente)
elenco_zona() {
    local per=
    [[ ${3:-} == permanente ]] && per=--permanent
    firewall-cmd $per --zone="$1" "--list-$2" 2>/dev/null | tr ' ' '\n' | grep -v '^$' | sort | paste -sd' ' -
}

attivo() { [[ $(systemctl is-active "$1" 2>/dev/null) == active ]]; }
abilitato() { [[ $(systemctl is-enabled "$1" 2>/dev/null) == enabled ]]; }
prova_servizio() { # UNITÀ: attivo adesso e all'avvio
    vero "$1 è attivo" attivo "$1"
    vero "$1 parte all'avvio" abilitato "$1"
}

# ---- Lezione 1: SSH ----------------------------------------------------------

# Nome, tipo, permessi, data di modifica, dimensione (non per le cartelle: dipende
# dal file system) e destinazione dei collegamenti di ogni elemento di un albero.
_elenco_albero() {
    find . -mindepth 1 \( -type d -printf '%P %y %m %TY-%Tm-%Td_%TH:%TM\n' \) -o \
        -printf '%P %y %m %TY-%Tm-%Td_%TH:%TM %s %l\n' | LC_ALL=C sort   # stesso ordine con ogni lingua
}

prepara_08_1() {
    if [[ $(macchina) == reti ]]; then
        mkdir -p /srv/da-copiare/sotto
        (
            cd /srv/da-copiare || exit
            printf 'prima versione\n' >note.txt
            printf '#!/bin/sh\necho ciao\n' >avvia.sh
            chmod 750 avvia.sh
            printf 'segreto\n' >.nascosto
            chmod 600 .nascosto
            printf 'dentro\n' >sotto/dato.csv
            ln -sf note.txt collegamento
            touch -h -d '2026-01-15 08:30' note.txt collegamento
            touch -d '2025-06-01 12:00' avvia.sh sotto/dato.csv
        )
        chown -R "$UTENTE": /srv/da-copiare
        (cd /srv/da-copiare && _elenco_albero) >dati/manifesto.txt
        leggimi "Su reti: /srv/da-copiare è pronta (problema 2)."
    else
        # La box di Vagrant spegne la password per tutti; un server installato da ISO la lascia
        # accesa. La si riaccende per gli altri utenti: così il blocco Match per ospite serve davvero.
        # Il file viene prima degli altri di sshd_config.d, e in sshd vince il primo valore letto.
        printf '# lab di reti (prepara.sh 08 1): password accesa per gli utenti senza un Match\nPasswordAuthentication yes\n' \
            >/etc/ssh/sshd_config.d/01-lab-reti.conf
        sshd -t && systemctl reload sshd
        leggimi "Su reti-b: la password di SSH ora è accesa per tutti, come su un server installato da ISO" \
            "  (file /etc/ssh/sshd_config.d/01-lab-reti.conf). Il resto del lavoro lo fai tu."
    fi
    variante "Problemi su due macchine: reti ($RETI) e reti-b ($RETI_B). Lancia il correttore su tutte e due."
}

p_08_1_1() {
    dove || return
    if [[ $(macchina) == reti-b ]]; then
        local porte
        porte=$(sshd -T 2>/dev/null | awk '$1 == "port" {print $2}' | sort -n | paste -sd' ' -)
        uguale "sshd ascolta sulle porte 22 e 2222 (configurazione)" "22 2222" "$porte"
        vero "sshd è in ascolto sulla 2222 adesso" bash -c "ss -Htln '( sport = :2222 )' | grep -q ."
        prova_servizio sshd
        vero "SELinux permette a sshd la porta 2222" bash -c "semanage port -l | awk '\$1 == \"ssh_port_t\"' | grep -qw 2222"
        vero "firewalld lascia passare 2222/tcp, in modo permanente" bash -c \
            "firewall-cmd --permanent --zone=\$(firewall-cmd --get-zone-of-interface=$(scheda56)) --query-port=2222/tcp"
        vero "l'utente ospite esiste" id ospite
        uguale "per ospite, niente password" "passwordauthentication no" \
            "$(sshd -T -C user=ospite,host=reti,addr=$RETI 2>/dev/null | grep -i '^passwordauthentication')"
        uguale "~ospite/.ssh: permessi" "700 ospite" "$(stat -c '%a %U' ~ospite/.ssh 2>/dev/null)"
        uguale "~ospite/.ssh/authorized_keys: permessi" "600 ospite" "$(stat -c '%a %U' ~ospite/.ssh/authorized_keys 2>/dev/null)"
    else
        local e
        vero "da reti, $UTENTE entra come ospite su reti-b, porta 2222, con la chiave" \
            come_utente ssh -p 2222 -o BatchMode=yes -o ConnectTimeout=5 -o StrictHostKeyChecking=accept-new ospite@"$RETI_B" true
        e=$(come_utente ssh -p 2222 -o BatchMode=yes -o ConnectTimeout=5 -o PubkeyAuthentication=no \
            -o StrictHostKeyChecking=accept-new ospite@"$RETI_B" true 2>&1 | grep -o 'Permission denied ([^)]*)')
        vero "reti-b non offre a ospite la password (risposta: ${e:-nessuna})" \
            bash -c "[[ -n '$e' && '$e' != *password* && '$e' != *keyboard-interactive* ]]"
        vero "la porta 22 di reti-b risponde ancora" bash -c "timeout 3 bash -c '</dev/tcp/$RETI_B/22'"
    fi
}

p_08_1_2() {
    dove || return
    if [[ $(macchina) == reti-b ]]; then
        nota "il problema 2 si controlla da reti"
        return
    fi
    local remoto
    [[ -f $L/dati/manifesto.txt ]] || { boccia "la lezione è preparata su reti" "lancia sudo ./prepara.sh 08 1"; return; }
    remoto=$(come_utente ssh -p 2222 -o BatchMode=yes -o ConnectTimeout=5 ospite@"$RETI_B" \
        "cd /srv/copia 2>/dev/null && $(declare -f _elenco_albero); _elenco_albero")
    uguale "/srv/copia su reti-b è uguale a /srv/da-copiare: nomi, tipi, permessi, date, dimensioni, collegamenti" \
        "$(cat "$L/dati/manifesto.txt")" "$remoto"
}

# ---- Lezione 2: NFS e autofs ---------------------------------------------

prepara_08_2() {
    if [[ $(macchina) == reti-b ]]; then
        mkdir -p /srv/condivisa /srv/ospiti/anna /srv/ospiti/bruno /srv/documenti
        echo "Regolamento del laboratorio: si legge, non si cambia." >/srv/documenti/regolamento.txt
        echo "sono la cartella di anna" >/srv/ospiti/anna/LEGGIMI
        echo "sono la cartella di bruno" >/srv/ospiti/bruno/LEGGIMI
        chmod 1777 /srv/condivisa
        leggimi "Su reti-b: /srv/condivisa, /srv/ospiti/{anna,bruno} e /srv/documenti sono pronte."
    else
        leggimi "Su reti: niente da preparare."
    fi
}

_esporta() { # CARTELLA: è esportata in lettura e scrittura alla rete 192.168.56.0/24
    exportfs -v 2>/dev/null | tr -d '\n' | sed 's/)/)\n/g' | grep -E "^$1[[:space:]]+192\.168\.56\.0/24\(" | grep -q '[(,]rw[,)]'
}

p_08_2_1() {
    dove || return
    if [[ $(macchina) == reti-b ]]; then
        vero "/srv/condivisa è esportata a 192.168.56.0/24, in scrittura" _esporta /srv/condivisa
        vero "l'esportazione è scritta in /etc/exports o /etc/exports.d" bash -c "grep -hqs '^/srv/condivisa' /etc/exports /etc/exports.d/*.exports"
        prova_servizio nfs-server
        vero "firewalld lascia passare nfs, in modo permanente" bash -c \
            "firewall-cmd --permanent --zone=\$(firewall-cmd --get-zone-of-interface=$(scheda56)) --list-services | grep -qw nfs"
    else
        uguale "/mnt/condivisa è montata da reti-b" "$RETI_B:/srv/condivisa" \
            "$(findmnt -no SOURCE /mnt/condivisa 2>/dev/null | sed "s/^reti-b:/$RETI_B:/")"
        uguale "con NFS versione 4" nfs4 "$(findmnt -no FSTYPE /mnt/condivisa 2>/dev/null)"
        vero "il montaggio è in /etc/fstab, e aspetta la rete" bash -c "awk '\$2 == \"/mnt/condivisa\" && \$3 ~ /^nfs/ && \$4 ~ /_netdev/' /etc/fstab | grep -q ."
        vero "root su reti non è root sul server (root_squash)" bash -c \
            "f=/mnt/condivisa/.prova-\$\$; touch \$f && [[ \$(stat -c %U \$f) == nobody ]]; r=\$?; rm -f \$f; exit \$r"
    fi
}

p_08_2_2() {
    dove || return
    if [[ $(macchina) == reti-b ]]; then
        vero "/srv/ospiti è esportata a 192.168.56.0/24" _esporta /srv/ospiti
    else
        prova_servizio autofs
        vero "la mappa principale nomina /rete/ospiti" bash -c "grep -hqs '^/rete/ospiti[[:space:]]' /etc/auto.master /etc/auto.master.d/*.autofs"
        local u
        for u in anna bruno; do
            uguale "/rete/ospiti/$u si monta da sé quando serve" "sono la cartella di $u" "$(cat "/rete/ospiti/$u/LEGGIMI" 2>/dev/null)"
            uguale "e viene da reti-b:/srv/ospiti/$u" "$RETI_B:/srv/ospiti/$u" \
                "$(findmnt -no SOURCE "/rete/ospiti/$u" 2>/dev/null | tail -n 1 | sed "s/^reti-b:/$RETI_B:/")"
        done
        vero "la mappa usa un solo carattere jolly, non una riga per utente" bash -c \
            "m=\$(awk '\$1 == \"/rete/ospiti\" {print \$2}' /etc/auto.master /etc/auto.master.d/*.autofs 2>/dev/null | head -n 1); grep -q '^\*[[:space:]].*&' \"\$m\""
    fi
}

# I client e le opzioni di un'esportazione, una riga per client: «client opzioni»
_clienti_export() {
    # le righe di exportfs -v hanno «cartella client(opzioni)», o la cartella su una riga
    # e i client sulle righe seguenti
    exportfs -v 2>/dev/null | tr -d '\n' | sed 's/)/)\n/g' | sed 's/^[[:space:]]*//' |
        awk -v d="$1" '{ if ($1 ~ /^\//) { cur = $1; c = $2 } else { c = $1 } } cur == d { sub(/\(/, " ", c); sub(/\)$/, "", c); print c }'
}

p_08_2_3() {
    dove || return
    if [[ $(macchina) == reti-b ]]; then
        local c
        c=$(_clienti_export /srv/documenti)
        uguale "/srv/documenti è esportata solo a reti (192.168.56.10)" "192.168.56.10" "$(awk '{print $1}' <<<"$c" | paste -sd' ' -)"
        vero "in sola lettura" bash -c "grep -q '[ ,]ro\(,\|$\)' <<<'$c'"
        vero "con tutti gli utenti trasformati nell'utente anonimo (all_squash)" bash -c "grep -qw all_squash <<<'$c'"
        vero "l'esportazione è scritta in /etc/exports o /etc/exports.d" bash -c "grep -hqs '^/srv/documenti' /etc/exports /etc/exports.d/*.exports"
    else
        uguale "/mnt/documenti è montata da reti-b" "$RETI_B:/srv/documenti" \
            "$(findmnt -no SOURCE /mnt/documenti 2>/dev/null | sed "s/^reti-b:/$RETI_B:/")"
        vero "montata in sola lettura" bash -c "findmnt -no OPTIONS /mnt/documenti | grep -q '^ro,'"
        vero "il montaggio è in /etc/fstab, in sola lettura e con l'attesa della rete" bash -c \
            "awk '\$2 == \"/mnt/documenti\" && \$4 ~ /(^|,)ro(,|$)/ && \$4 ~ /_netdev/' /etc/fstab | grep -q ."
        uguale "il regolamento si legge" "Regolamento del laboratorio: si legge, non si cambia." "$(cat /mnt/documenti/regolamento.txt 2>/dev/null)"
        falso "e non si cambia, nemmeno da root" bash -c "echo prova >>/mnt/documenti/regolamento.txt"
    fi
}

# ---- Lezione 3: chrony e zone di firewalld -------------------------------

prepara_08_3() { leggimi "Lezione «Sistema»: niente da preparare."; }

# Il testo che chronyd legge davvero: chrony.conf e i file nominati da confdir e include.
# Su Rocky 9 chrony.conf non nomina /etc/chrony.d: un file lì dentro non conta.
# shellcheck disable=SC2013  # le cartelle di confdir e i modelli di include vanno spezzati in parole
_conf_chrony() {
    local d f
    cat /etc/chrony.conf 2>/dev/null
    for d in $(awk '$1 == "confdir" {for (i = 2; i <= NF; i++) print $i}' /etc/chrony.conf 2>/dev/null); do
        for f in "$d"/*.conf; do [[ -f $f ]] && cat "$f"; done
    done
    for f in $(awk '$1 == "include" {print $2}' /etc/chrony.conf 2>/dev/null); do [[ -f $f ]] && cat "$f"; done
}
_chrony_dice() { _conf_chrony | grep -Eq "$1"; }
_fonti_chrony() { _conf_chrony | awk '$1 == "server" || $1 == "pool" {print $2}' | sort -u | paste -sd' ' -; }

p_08_3_1() {
    dove || return
    if [[ $(macchina) == reti-b ]]; then
        prova_servizio chronyd
        vero "chrony serve l'ora alla rete 192.168.56.0/24" _chrony_dice '^allow[[:space:]]+192\.168\.56\.0/24'
        vero "e la serve anche senza internet (strato locale)" _chrony_dice '^local([[:space:]]|$)'
        vero "chronyd ascolta sulla porta UDP 123" bash -c "ss -Hulnp '( sport = :123 )' | grep -q chronyd"
        vero "firewalld lascia passare ntp, in modo permanente" bash -c \
            "firewall-cmd --permanent --zone=\$(firewall-cmd --get-zone-of-interface=$(scheda56)) --list-services | grep -qw ntp"
    else
        prova_servizio chronyd
        vero "reti usa come fonte solo reti-b" bash -c "[[ '$(_fonti_chrony)' =~ ^($RETI_B|reti-b)\$ ]]"
        vero "reti-b è la fonte scelta (^* in chronyc sources)" bash -c "chronyc -n sources | grep -Eq '^\^\*[[:space:]]+$RETI_B'"
    fi
}

p_08_3_2() {
    dove || return
    if [[ $(macchina) == reti-b ]]; then
        local i
        i=$(scheda56)
        vero "la zona laboratorio esiste in modo permanente" bash -c "firewall-cmd --permanent --get-zones | grep -qw laboratorio"
        uguale "la scheda $i è nella zona laboratorio (adesso)" laboratorio "$(firewall-cmd --get-zone-of-interface="$i" 2>/dev/null)"
        uguale "e lo resta dopo il riavvio (firewalld o profilo di NetworkManager)" laboratorio "$(zona_permanente "$i")"
        uguale "servizi permanenti della zona" "nfs ntp ssh" "$(elenco_zona laboratorio services permanente)"
        uguale "porte permanenti della zona" "2222/tcp" "$(elenco_zona laboratorio ports permanente)"
        uguale "servizi attivi adesso, uguali ai permanenti" "nfs ntp ssh" "$(elenco_zona laboratorio services)"
        uguale "porte attive adesso, uguali alle permanenti" "2222/tcp" "$(elenco_zona laboratorio ports)"
    else
        vero "da reti, ssh sulla 2222 funziona ancora" \
            come_utente ssh -p 2222 -o BatchMode=yes -o ConnectTimeout=5 ospite@"$RETI_B" true
        vero "da reti, /mnt/condivisa risponde ancora" timeout 5 ls /mnt/condivisa
        vero "da reti, reti-b dà ancora l'ora" bash -c "chronyc -n sources | grep -Eq '^\^[*+][[:space:]]+$RETI_B'"
    fi
}

p_08_3_3() {
    risposta_h vince_fra_sorgente_e_interfaccia fe9dbb2ce7fe049d
    risposta_h zona_predefinita efa1f375d76194fa
    risposta_h bersaglio_che_rifiuta_con_icmp 084e990a49ba65e6 aa82b3ee5b23915f
    risposta_h file_delle_zone_scritte_da_te bc0c629276c5fc03 debbf3be95daf631
}
