# shellcheck shell=bash
# shellcheck disable=SC2034,SC2154,SC2153  # variabili condivise con prepara.sh e verifica.sh
# Modulo 09 — La rete su RHEL (NetworkManager, nmcli) e prova di tappa.
# Usa macchina(), dove(), prova_servizio() del modulo 08.

# Problemi che leggono la rete lasciata accesa da prepara.sh (verifica.sh li prova per primi)
VIVE_09_2="5"

# La scheda della rete interna 192.168.57.0/24: quella che non è né la NAT di
# Vagrant (10.0.2.x) né la solo-host (192.168.56.x).
scheda57() {
    local i
    for i in $(ip -o link show | awk -F': ' '$2 != "lo" {sub("@.*", "", $2); print $2}'); do
        [[ -e /sys/class/net/$i/device ]] || continue
        ip -o -4 addr show dev "$i" | grep -Eq ' (10\.0\.2\.|192\.168\.56\.)' && continue
        echo "$i"
        return
    done
}

_mio57() { [[ $(macchina) == reti ]] && echo 20 || echo 21; }
_altro57() { [[ $(macchina) == reti ]] && echo 21 || echo 20; }
# nmcli -g scrive i due punti come «\:» (per non confonderli con il separatore): qui si tolgono
_nm() { nmcli -g "$2" connection show "$1" 2>/dev/null | sed 's/\\:/:/g'; }

prepara_09_1() {
    leggimi "Lezione «Sistema»: niente da preparare. La scheda per questa lezione è $(scheda57) (rete 192.168.57.0/24)."
    variante "Su questa macchina ($(macchina)) la scheda da configurare è $(scheda57); il tuo numero è .$(_mio57), quello dell'altra macchina .$(_altro57)."
}

p_09_1_1() {
    dove || return
    local i n=lab-statico m o
    m=$(_mio57) o=$(_altro57)
    i=$(scheda57)
    vero "il profilo $n esiste" nmcli connection show "$n"
    uguale "$n: scheda" "$i" "$(_nm "$n" connection.interface-name)"
    uguale "$n: IPv4 manuale" manual "$(_nm "$n" ipv4.method)"
    uguale "$n: indirizzo IPv4" "192.168.57.$m/24" "$(_nm "$n" ipv4.addresses | tr -d ' ' | cut -d, -f1)"
    uguale "$n: gateway IPv4" 192.168.57.1 "$(_nm "$n" ipv4.gateway)"
    uguale "$n: DNS IPv4" 192.168.57.1 "$(_nm "$n" ipv4.dns)"
    uguale "$n: IPv6 manuale" manual "$(_nm "$n" ipv6.method)"
    uguale "$n: indirizzo IPv6" "2001:db8:57::$m/64" "$(_nm "$n" ipv6.addresses | tr -d ' ' | cut -d, -f1)"
    uguale "$n: si attiva da solo all'avvio" yes "$(_nm "$n" connection.autoconnect)"
    uguale "$n è attivo su $i" "$n" "$(nmcli -g GENERAL.CONNECTION device show "$i" 2>/dev/null)"
    vero "il profilo è salvato in un file (keyfile)" bash -c "grep -lqs '^id=$n\$' /etc/NetworkManager/system-connections/*"
    prova_raggiunge_vm "192.168.57.$o" "l'altra macchina in IPv4"
    prova_raggiunge_vm "2001:db8:57::$o" "l'altra macchina in IPv6"
}

prova_raggiunge_vm() {
    if ping -c1 -W2 "$1" >/dev/null 2>&1 || ping -c1 -W2 "$1" >/dev/null 2>&1; then passa "raggiunge $2 ($1)"; else boccia "raggiunge $2 ($1)" "nessuna risposta (il profilo dell'altra macchina è a posto?)"; fi
}

p_09_1_2() {
    dove || return
    local me altro o
    me=$(macchina) o=$(_altro57)
    [[ $me == reti ]] && altro=reti-b || altro=reti
    uguale "nome host statico" "$me.lab.interno" "$(hostnamectl --static 2>/dev/null)"
    uguale "/etc/hostname" "$me.lab.interno" "$(cat /etc/hostname 2>/dev/null)"
    uguale "$altro.lab.interno si risolve" "192.168.57.$o" "$(getent hosts "$altro.lab.interno" | awk '{print $1}' | head -n 1)"
    uguale "e anche il nome corto $altro" "192.168.57.$o" "$(getent hosts "$altro" | awk '{print $1}' | grep '^192\.168\.57\.' | head -n 1)"
    uguale "il nome canonico di $altro è quello lungo" "$altro.lab.interno" "$(getent hosts "192.168.57.$o" | awk '{print $2}')"
}

p_09_1_3() {
    dove || return
    local n=lab-statico m o
    m=$(_mio57) o=$(_altro57)
    vero "$n ha un secondo indirizzo IPv4, 192.168.57.1$m/24" bash -c "nmcli -g ipv4.addresses connection show $n | tr -d ' ' | tr ',' '\n' | grep -qx 192.168.57.1$m/24"
    vero "$n ha una rotta per 10.99.0.0/16 verso l'altra macchina" bash -c \
        "nmcli -g ipv4.routes connection show $n | tr -d ' ' | grep -Eq '(^|,)10\.99\.0\.0/16192\.168\.57\.$o'"
    vero "la rotta è attiva adesso" bash -c "ip route show 10.99.0.0/16 | grep -q 'via 192.168.57.$o'"
    vero "il secondo indirizzo è attivo adesso" bash -c "ip -o -4 addr show | grep -q ' 192.168.57.1$m/24 '"
    vero "il profilo $n è ancora attivo" bash -c "nmcli -g GENERAL.STATE connection show $n | grep -q activated"
}

p_09_1_4() {
    risposta_h file_di_lab_statico 322240cd42175ac8
    risposta_h permessi_del_file 284b7e6d788f363f 33a243e5c5cb90b6 57a74db13a2bf4f8 799d8c39e9c38a8c
    risposta_h comando_che_rilegge_i_file ecf0ed2672336da6 e4f4220c6e1b542b a1196ba35e23b5ef
}

# ---- Lezione 2: prova di tappa -----------------------------------------------

variante_09_2() {
    # Il guasto a tempo riusa la rete del modulo 07 (nomi e NAT), con un seme suo.
    ottetto; V=$C
    caso 200; E=$((C + 20))
    caso 800; PF=$((C + 8000))
    caso 4; GUASTO=$C
}

prepara_09_2() {
    [[ ${PREPARA_OPZ:-} == --guasto && -f $L/.inizio ]] || date +%s >"$L/.inizio"
    if [[ $(macchina) == reti && ${PREPARA_OPZ:-} == --guasto ]]; then
        pulisci_rete
        _guasto_07 "10.$V"
        leggimi "Guasto a tempo acceso: pc - nat - esterno, con dns. Da pc, sito.esempio sulla porta 80 non risponde."
    fi
    variante "Prova di tappa: 90 minuti da adesso ($(date '+%H:%M')). Compiti nella lezione." \
        "Il guasto a tempo si accende su reti con  sudo ./prepara.sh 09 2 --seme $VSEME --guasto"
}

_tempo() {
    local i
    [[ -f $L/.inizio ]] || return
    i=$(cat "$L/.inizio")
    nota "sono passati $(( ($(date +%s) - i) / 60 )) minuti dall'inizio della prova (limite 90)"
}

# Compito 1 (reti-b): esportazione per la rete interna
p_09_2_1() {
    dove || return
    _tempo
    if [[ $(macchina) == reti-b ]]; then
        local c
        c=$(_clienti_export /srv/prova)   # del modulo 08: «client opzioni», una riga per client
        uguale "/srv/prova è esportata solo alla rete 192.168.57.0/24 e a reti (192.168.56.10)" "192.168.56.10 192.168.57.0/24" \
            "$(awk '{print $1}' <<<"$c" | LC_ALL=C sort | paste -sd' ' -)"
        vero "in sola lettura per tutti e due" bash -c "[[ -n '$c' ]] && ! grep -v '[ ,]ro\(,\|$\)' <<<'$c' | grep -q ."
        vero "c'è il file /srv/prova/esame.txt" test -f /srv/prova/esame.txt
        prova_servizio nfs-server
        vero "nfs passa nella zona della scheda $(scheda57), in modo permanente" bash -c \
            "firewall-cmd --permanent --zone=\$(firewall-cmd --get-zone-of-interface=$(scheda57)) --list-services | grep -qw nfs"
    else
        nota "il compito 1 si controlla su reti-b"
    fi
}

# Compito 2 (reti): mappa diretta di autofs
p_09_2_2() {
    dove || return
    _tempo
    if [[ $(macchina) == reti ]]; then
        prova_servizio autofs
        vero "/prova/dati mostra il file della prova" test -f /prova/dati/esame.txt
        uguale "/prova/dati viene da 192.168.57.21:/srv/prova" "192.168.57.21:/srv/prova" \
            "$(findmnt -no SOURCE /prova/dati 2>/dev/null | tail -n 1 | sed 's/^reti-b\(\.lab\.interno\)\?:/192.168.57.21:/')"
        vero "è una mappa diretta (/- nella mappa principale)" bash -c "grep -hqs '^/-[[:space:]]' /etc/auto.master /etc/auto.master.d/*.autofs"
        falso "/prova/dati è in sola lettura" bash -c "touch /prova/dati/.x 2>/dev/null"
    else
        nota "il compito 2 si controlla su reti"
    fi
}

# Compito 3 (reti-b): un utente che entra solo con la chiave di rocky@reti
p_09_2_3() {
    dove || return
    _tempo
    if [[ $(macchina) == reti-b ]]; then
        vero "l'utente esame esiste" id esame
        uguale "per esame, niente password" "passwordauthentication no" \
            "$(sshd -T -C user=esame,host=reti,addr=192.168.57.20 2>/dev/null | grep -i '^passwordauthentication')"
    else
        vero "da reti, $UTENTE entra come esame su 192.168.57.21 con la chiave" \
            come_utente ssh -o BatchMode=yes -o ConnectTimeout=5 -o StrictHostKeyChecking=accept-new esame@192.168.57.21 true
    fi
}

# Compito 4 (reti): una zona per una sola sorgente
p_09_2_4() {
    dove || return
    _tempo
    if [[ $(macchina) == reti ]]; then
        vero "la zona prova esiste in modo permanente" bash -c "firewall-cmd --permanent --get-zones | grep -qw prova"
        uguale "la zona prova vale per la sorgente 192.168.57.21 (permanente)" "192.168.57.21" \
            "$(firewall-cmd --permanent --zone=prova --list-sources 2>/dev/null | sed 's,/32$,,')"
        uguale "e lascia passare solo ssh" ssh "$(firewall-cmd --permanent --zone=prova --list-services 2>/dev/null)"
        vero "è attiva adesso" bash -c "firewall-cmd --get-active-zones | grep -qx prova"
    else
        nota "il compito 4 si controlla su reti"
    fi
}

# Compito 5 (reti): il guasto a tempo, nei namespace (prima del riavvio)
p_09_2_5() {
    dove || return
    _tempo
    if [[ $(macchina) != reti ]]; then nota "il compito 5 si controlla su reti"; return; fi
    if ! esiste_ns pc && grep -qs '^5 ok' "$L/.esiti"; then
        nota "il guasto a tempo è già stato controllato (e passato) prima del riavvio"
        return
    fi
    p_07_2_4
}

# Compito 6: dopo il riavvio, tutto è ancora lì
p_09_2_6() {
    dove || return
    local avvio
    avvio=$(date -d "$(uptime -s)" +%s 2>/dev/null)
    vero "la macchina è stata riavviata dopo l'inizio della prova" test "${avvio:-0}" -gt "$(cat "$L/.inizio" 2>/dev/null || echo 9999999999)"
    if [[ $(macchina) == reti ]]; then
        p_09_2_2
        p_09_2_4
        p_09_2_3
    else
        p_09_2_1
        p_09_2_3
    fi
}
