# shellcheck shell=bash
# shellcheck disable=SC2034,SC2154,SC2153  # variabili condivise con prepara.sh e verifica.sh
# Modulo 06 — DHCP. Lezione 1: un indirizzo a chi lo chiede.

# Problemi che leggono la rete lasciata accesa da prepara.sh (verifica.sh li prova per primi)
VIVE_06_1="4"

# filo_dhcp FILE_PCAP: una riga «tipo da a» per ogni messaggio DHCP
filo_dhcp() {
    local mappa
    mappa=$(mappa_nomi; echo "0.0.0.0 0.0.0.0")
    tcpdump -nn -v -r "$1" 2>/dev/null | awk -v mappa="$mappa" '
        BEGIN { n = split(mappa, r, "\n"); for (i = 1; i <= n; i++) { split(r[i], c, " "); nome[c[1]] = c[2] } }
        function chi(x) { sub(/\.[0-9]+:?$/, "", x); return (x in nome) ? nome[x] : "?" }
        /BOOTP\/DHCP/ { da = chi($1); a = chi($3); next }
        /DHCP-Message/ { t = $NF; print tolower(t), da, a }'
}

# dhcp_client NS: chiede un indirizzo con dhclient, senza toccare il resolv.conf della VM
dhcp_client() {
    # le concessioni in /var/lib/dhclient: SELinux non lascia rileggere a dhclient un file in /tmp
    # (nega «map»), e al riavvio il client ripartirebbe da zero invece di chiedere il suo vecchio indirizzo
    mkdir -p "/etc/netns/$1"
    [[ -f /etc/netns/$1/resolv.conf ]] || echo "# resolv.conf del namespace $1 (lab di reti)" >"/etc/netns/$1/resolv.conf"
    ip netns exec "$1" timeout "${2:-20}" dhclient -1 -pf "/run/lab-reti-$1.pid" -lf "/var/lib/dhclient/lab-reti-$1.leases" eth0 >/dev/null 2>&1
}

variante_06_1() {
    ottetto; V=$C
    caso 2; RIAVVIO=$C                  # problema 1: 0 client nuovo, 1 client che ricorda
    caso 60; INI=$((C + 100)); FIN=$((INI + 40))
    caso 30; RIS=$((C + 20))            # indirizzo prenotato per cli2
    caso 200; MC=$((C + 16))
    caso 4; GUASTO=$C
}

_dnsmasq() { # NS INTERFACCIA ALTRO...: dnsmasq solo DHCP, una sola interfaccia
    local ns=$1 i=$2
    shift 2
    ip netns exec "$ns" dnsmasq --conf-file=/dev/null --port=0 --interface="$i" --bind-interfaces \
        --dhcp-leasefile="/tmp/lab-reti-$ns-dnsmasq.leases" --pid-file="/run/lab-reti-$ns-dnsmasq.pid" "$@" </dev/null >/dev/null 2>&1
}

prepara_06_1() {
    serve dnsmasq dnsmasq
    serve dhclient dhcp-client
    pulisci_rete
    local x=10.$V
    variante "Problema 1: srv ($x.6.1) e cli su un cavo; $( ((RIAVVIO)) && echo "cli ha già avuto un indirizzo da srv, si è spento senza restituirlo e ora si riaccende" || echo "cli è nuovo: non ha mai parlato con srv")." \
        "Problema 2: rete $x.6.0/24, srv .1; intervallo .$INI-.$FIN, durata 10 minuti; cli2 ha il MAC $(mac_da 6 "$MC" 2) e la prenotazione .$RIS." \
        "Problema 3: LAN 1 = $x.1.0/24 (cli, r .1), LAN 2 = $x.2.0/24 (srv .10, r .1); intervallo per la LAN 1: .$INI-.$FIN." \
        "Problema 4: la rete del guasto si accende con  sudo ./prepara.sh 06 1 --seme $VSEME --guasto  (strato qualsiasi)."
    leggimi "Prima di lanciare dhclient in un namespace NOME, crea /etc/netns/NOME/resolv.conf: altrimenti dhclient riscrive il resolv.conf della VM." \
        "Se dai a dhclient un file delle concessioni (-lf), mettilo in /var/lib/dhclient/: da /tmp SELinux non glielo lascia rileggere."
    if [[ ${PREPARA_OPZ:-} == --guasto ]]; then
        _rete_06_relay "$x"
        _guasto_06 "$x"
        leggimi "Rete del problema 4 accesa: cli - r (relay) - srv. Prova con dhclient da cli: non riceve un indirizzo."
    fi
}

p_06_1_1() {
    local f=$L/previsione.txt x=10.$V
    [[ -f $f ]] || { boccia "c'è previsione.txt" "manca $f"; return; }
    pulisci_rete
    nodo srv cli
    cavo srv eth0 "$x.6.1/24" cli eth0 -
    _dnsmasq srv eth0 --dhcp-range="$x.6.100,$x.6.150,10m"
    if ((RIAVVIO)); then
        dhcp_client cli
        ip netns exec cli dhclient -x -pf "/run/lab-reti-cli.pid" >/dev/null 2>&1
        ip -n cli addr flush dev eth0
    fi
    cattura_avvia srv eth0 "$BASE/dhcp.pcap" udp port 67 or udp port 68
    dhcp_client cli
    cattura_ferma 1
    confronta_filo "i messaggi DHCP" "$f" "$(filo_dhcp "$BASE/dhcp.pcap")"
    pulisci_rete
}

_in_intervallo() { # NS IP-PREFISSO INIZIO FINE: l'indirizzo dinamico di eth0 è nell'intervallo
    local a
    a=$(ip -n "$1" -4 -o addr show dev eth0 2>/dev/null | awk '/dynamic/ {print $4}' | head -n 1)
    a=${a%/*}
    [[ ${a%.*} == "$2" ]] && ((${a##*.} >= $3 && ${a##*.} <= $4))
}

p_06_1_2() {
    lancia 2 || return
    local x=10.$V n lft
    for n in srv cli1 cli2; do esiste_ns "$n" || { boccia "il namespace $n esiste" "non c'è"; return; }; done
    vero "srv ha $x.6.1/24" bash -c "ip -n srv -4 -o addr | grep -q ' $x.6.1/24 '"
    vero "cli1 ha un indirizzo dinamico nell'intervallo" _in_intervallo cli1 "$x.6" "$INI" "$FIN"
    uguale "cli2 ha il MAC della variante" "$(mac_da 6 "$MC" 2)" "$(ip -n cli2 -o link show eth0 2>/dev/null | sed -n 's/.*link\/ether \([^ ]*\).*/\1/p')"
    uguale "cli2 ha l'indirizzo prenotato" "$x.6.$RIS/24" "$(ip -n cli2 -4 -o addr show dev eth0 2>/dev/null | awk '/dynamic/ {print $4}' | head -n 1)"
    for n in cli1 cli2; do
        uguale "$n: rotta di default ricevuta dal server" "$x.6.1" "$(ip -n "$n" route show default 2>/dev/null | awk '{print $3}' | head -n 1)"
    done
    lft=$(ip -n cli1 -4 -o addr show dev eth0 2>/dev/null | sed -n 's/.*valid_lft \([0-9]*\)sec.*/\1/p' | head -n 1)
    vero "la concessione dura 10 minuti (validità fra 500 e 660 secondi: dhclient-script di Rocky aggiunge 60 s)" test "${lft:-0}" -gt 500 -a "${lft:-0}" -le 660
    prova_raggiunge cli1 "$x.6.1" srv
}

_rete_06_relay() {
    local x=$1
    nodo cli srv
    router r
    cavo cli eth0 - r lan1 "$x.1.1/24"
    cavo r lan2 "$x.2.1/24" srv eth0 "$x.2.10/24"
    ip -n srv route add "$x.1.0/24" via "$x.2.1"
    _dnsmasq srv eth0 --dhcp-range="$x.1.$INI,$x.1.$FIN,255.255.255.0,10m" --dhcp-option=option:router,"$x.1.1"
    _dnsmasq r lan1 --dhcp-relay="$x.1.1,$x.2.10"
    sleep 0.3
}

_guasto_06() {
    local x=$1 n i
    for n in cli r srv; do
        for i in $(ip -n "$n" -o link show | awk -F': ' '$2 != "lo" {sub("@.*", "", $2); print $2}'); do
            ip -n "$n" link set "$i" alias "lab-$VSEME"
        done
    done
    case $GUASTO in
        0) for i in $(ip netns pids srv); do kill "$i"; done; sleep 0.3
           _dnsmasq srv eth0 --dhcp-range="$x.9.$INI,$x.9.$FIN,255.255.255.0,10m" --dhcp-option=option:router,"$x.1.1" ;;
        1) ip netns exec srv nft add table inet lab
           ip netns exec srv nft add chain inet lab entrata '{ type filter hook input priority 0; policy accept; }'
           ip netns exec srv nft add rule inet lab entrata udp dport 67 drop ;;
        2) for i in $(ip netns pids r); do kill "$i"; done; sleep 0.3
           _dnsmasq r lan1 --dhcp-relay="$x.1.1,$x.2.11" ;;
        3) ip -n srv route del "$x.1.0/24" ;;
    esac
}

p_06_1_3() {
    lancia 3 || return
    local x=10.$V n
    for n in cli r srv; do esiste_ns "$n" || { boccia "il namespace $n esiste" "non c'è"; return; }; done
    vero "cli ha un indirizzo dinamico nell'intervallo della LAN 1" _in_intervallo cli "$x.1" "$INI" "$FIN"
    uguale "cli: rotta di default verso r" "$x.1.1" "$(ip -n cli route show default 2>/dev/null | awk '{print $3}' | head -n 1)"
    prova_raggiunge cli "$x.2.10" srv
    prova_strada cli "$x.2.10" "r srv"
    falso "srv non ha indirizzi nella LAN 1 (il server è lontano)" bash -c "ip -n srv -4 -o addr | grep -q ' $x.1\.'"
}

p_06_1_4() {
    local x=10.$V n i ok=si dove cosa
    case $GUASTO in
        0) dove=srv cosa=intervallo ;;
        1) dove=srv cosa=filtro ;;
        2) dove=r cosa=relay ;;
        3) dove=srv cosa=rotta ;;
    esac
    risposta namespace "$dove"
    risposta causa "$cosa"
    for n in cli r srv; do
        esiste_ns "$n" || { boccia "la rete del guasto è accesa" "manca $n: rilancia prepara.sh 06 1 --seme $VSEME --guasto"; return; }
        for i in $(ip -n "$n" -o link show | awk -F': ' '$2 != "lo" {sub("@.*", "", $2); print $2}'); do
            ip -n "$n" link show "$i" | grep -q "alias lab-$VSEME" || ok=no
        done
    done
    uguale "riparata sul posto, non rifatta da capo" si "$ok"
    # il correttore chiede un indirizzo da zero
    ip netns exec cli dhclient -x -pf /run/lab-reti-cli.pid >/dev/null 2>&1
    ip -n cli addr flush dev eth0 2>/dev/null
    rm -f /var/lib/dhclient/lab-reti-cli.leases
    dhcp_client cli 15
    vero "cli riceve un indirizzo nell'intervallo della LAN 1" _in_intervallo cli "$x.1" "$INI" "$FIN"
    prova_raggiunge cli "$x.2.10" srv
}
