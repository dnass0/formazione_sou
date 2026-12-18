# shellcheck shell=bash
# shellcheck disable=SC2034,SC2154,SC2153  # variabili condivise con prepara.sh e verifica.sh
# Modulo 02 — Ethernet e ARP. Lezione 1: lo switch. Lezione 2: la cache ARP.

# ---- La rete del kit: uno switch con N macchine ----------------------------

# _switch PREFISSO_IP NUM_MAC NOMI...: il namespace sw con il ponte br0 e una
# porta sw-NOME per ogni macchina NOME (interfaccia eth0, indirizzo PREFISSO.k).
_switch() {
    local pre=$1 m=$2 k=0 n
    shift 2
    ip netns add sw
    ip -n sw link set lo up
    ip -n sw link add br0 type bridge
    ip -n sw link set br0 up
    for n in "$@"; do
        k=$((k + 1))
        ip netns add "$n"
        ip -n "$n" link set lo up
        in_ns "$n" sysctl -qw net.ipv6.conf.all.disable_ipv6=1 net.ipv6.conf.default.disable_ipv6=1 2>/dev/null
        ip link add eth0 netns "$n" type veth peer name "sw-$n" netns sw
        ip -n "$n" link set eth0 address "$(mac_da 2 "$m" "$k")"
        ip -n "$n" addr add "$pre.$((10 + k))/24" dev eth0
        ip -n "$n" link set eth0 up
        ip -n sw link set "sw-$n" master br0
        ip -n sw link set "sw-$n" up
    done
    sleep 0.5
}

_cache_vuote() { local n; for n in "$@"; do ip -n "$n" neigh flush all 2>/dev/null; done; }

variante_02_1() {
    ottetto; R1=$C                 # rete 192.168.R1.0/24 per i problemi 1-3
    caso 200; M1=$((C + 16))       # gruppo dei MAC
    caso 3; CHI=$((C + 1))         # problema 2: chi manda il frame
    caso 2; DOVE=$(( (CHI + C) % 3 + 1 ))   # e a chi è diretto
    caso 2; RISP=$C                # 0: richiesta ARP, 1: risposta
    caso 6; ORD=$C                 # problema 3: ordine delle porte
    caso 400; ETA=$((C + 100))     # problema 3: tempo di invecchiamento in secondi
}

# Problema 3: le porte hanno nomi neutri, in un ordine che dipende dal seme.
_ordine_porte() {
    case $ORD in
        0) echo "1 2 3" ;; 1) echo "1 3 2" ;; 2) echo "2 1 3" ;;
        3) echo "2 3 1" ;; 4) echo "3 1 2" ;; *) echo "3 2 1" ;;
    esac
}

_rete_02_3() {
    local pre=192.168.$R1 k=0 n p
    ip netns add sw
    in_ns sw sysctl -qw net.ipv6.conf.all.disable_ipv6=1 net.ipv6.conf.default.disable_ipv6=1 2>/dev/null
    ip -n sw link add br0 type bridge ageing_time $((ETA * 100))
    ip -n sw link set br0 up
    ip netns add armadio
    in_ns armadio sysctl -qw net.ipv6.conf.all.disable_ipv6=1 net.ipv6.conf.default.disable_ipv6=1 2>/dev/null
    ip -n armadio link add br1 type bridge
    ip -n armadio link set br1 up
    # Le porte 1-3 di br0, in ordine mescolato: h1, h2 e l'armadio (un altro
    # switch, con dietro h3, h4 e h5).
    for p in $(_ordine_porte); do
        k=$((k + 1))
        if ((p == 3)); then
            ip link add uplink netns armadio type veth peer name "porta$k" netns sw
            ip -n armadio link set uplink master br1
            ip -n armadio link set uplink up
        else
            n=h$p
            ip netns add "$n"
            in_ns "$n" sysctl -qw net.ipv6.conf.all.disable_ipv6=1 net.ipv6.conf.default.disable_ipv6=1 2>/dev/null
            ip link add eth0 netns "$n" type veth peer name "porta$k" netns sw
            ip -n "$n" link set eth0 address "$(mac_da 3 "$M1" "$p")"
            ip -n "$n" addr add "$pre.$((10 + p))/24" dev eth0
            ip -n "$n" link set eth0 up
        fi
        ip -n sw link set "porta$k" master br0
        ip -n sw link set "porta$k" up
    done
    for p in 3 4 5; do
        n=h$p
        ip netns add "$n"
        in_ns "$n" sysctl -qw net.ipv6.conf.all.disable_ipv6=1 net.ipv6.conf.default.disable_ipv6=1 2>/dev/null
        ip link add eth0 netns "$n" type veth peer name "a-$p" netns armadio
        ip -n "$n" link set eth0 address "$(mac_da 3 "$M1" "$p")"
        ip -n "$n" addr add "$pre.$((10 + p))/24" dev eth0
        ip -n "$n" link set eth0 up
        ip -n armadio link set "a-$p" master br1
        ip -n armadio link set "a-$p" up
    done
    sleep 1
    # Si riparte da tabelle vuote, poi un ping ogni 20 secondi da ogni macchina
    # tiene fresche le voci (scadrebbero dopo il tempo di invecchiamento).
    ip -n sw link set br0 type bridge fdb_flush
    ip -n armadio link set br1 type bridge fdb_flush
    for n in h2 h3 h4 h5; do
        ip netns exec "$n" setsid ping -q -i 20 "$pre.11" >/dev/null 2>&1 </dev/null &
    done
    sleep 1
}

prepara_02_1() {
    serve tcpdump tcpdump
    serve bridge iproute
    local pre=192.168.$R1
    pulisci_rete
    # Problema 2: un frame ARP registrato dal kit
    _switch "$pre" "$M1" h1 h2 h3
    cattura_avvia sw "sw-h$CHI" "$BASE/arp.pcap" arp
    if ((RISP == 0)); then
        in_ns "h$CHI" ping -c1 -W1 "$pre.$((10 + DOVE))" >/dev/null 2>&1
    else
        in_ns "h$DOVE" ping -c1 -W1 "$pre.$((10 + CHI))" >/dev/null 2>&1
    fi
    cattura_ferma
    tcpdump -nn -r "$BASE/arp.pcap" -w "$BASE/uno.pcap" -c 1 "arp[6:2] = $((RISP + 1)) and ether src $(mac_da 2 "$M1" "$CHI")" 2>/dev/null
    {
        echo "# Un frame catturato sulla porta dello switch che porta a una delle macchine."
        echo "# Ogni riga: la posizione del primo byte (in esadecimale), poi 16 byte."
        tcpdump -nn -r "$BASE/uno.pcap" -xx 2>/dev/null | awk 'NR > 1 {for (i = 2; i <= NF; i++) printf "%s", $i}' |
            sed 's/../& /g' | fold -w 48 | awk '{printf "%04x  %s\n", (NR - 1) * 16, $0}' | sed 's/ *$//'
    } >dati/frame.txt
    pulisci_rete
    # Problema 3: lo switch con l'armadio, lasciato acceso
    _rete_02_3
    variante "Problema 1: la rete è $pre.0/24; h1, h2 e h3 hanno gli indirizzi .11, .12, .13 e i MAC $(mac_da 2 "$M1" 1), $(mac_da 2 "$M1" 2), $(mac_da 2 "$M1" 3)." \
        "Problema 2: il frame è in dati/frame.txt." \
        "Problema 3: la rete è accesa ora: lo switch è il namespace sw, con il ponte br0." \
        "  MAC 1 = $(mac_da 3 "$M1" 1), MAC 2 = $(mac_da 3 "$M1" 2), MAC 5 = $(mac_da 3 "$M1" 5)."
    leggimi "Il problema 3 lavora sulla rete accesa adesso: se la rompi, rilancia prepara.sh con lo stesso seme."
}

# ---- Problema 1: lo switch ---------------------------------------------------

p_02_1_1() {
    lancia 1 || return
    local pre=192.168.$R1 n k a b porte
    for n in sw h1 h2 h3; do vero "il namespace $n esiste" esiste_ns "$n"; done
    for n in sw h1 h2 h3; do esiste_ns "$n" || return; done
    vero "in sw c'è il ponte br0" bash -c "ip -n sw -d link show br0 | grep -q 'bridge '"
    porte=$(ip -n sw -o link show master br0 2>/dev/null | awk -F': ' '{print $2}' | sed 's/@.*//' | sort | paste -sd' ' -)
    uguale "le porte di br0" "sw-h1 sw-h2 sw-h3" "$porte"
    for k in 1 2 3; do
        uguale "h$k: MAC di eth0" "$(mac_da 2 "$M1" "$k")" "$(ip -n "h$k" -o link show eth0 2>/dev/null | sed -n 's/.*link\/ether \([^ ]*\).*/\1/p')"
        uguale "h$k: indirizzo di eth0" "$pre.$((10 + k))/24" "$(ip -n "h$k" -4 -o addr show dev eth0 2>/dev/null | awk '{print $4}' | paste -sd' ' -)"
    done
    for a in 1 2 3; do
        for b in 1 2 3; do
            ((a == b)) && continue
            prova_raggiunge "h$a" "$pre.$((10 + b))" "h$b"
        done
    done
    vero "br0 non ha indirizzi IP (uno switch non ne ha bisogno)" test -z "$(ip -n sw -o addr show dev br0 2>/dev/null | grep -w inet)"
}

# ---- Problema 2: un frame byte a byte ----------------------------------------

p_02_1_2() {
    local pre=192.168.$R1 mc md op ipm ipc mcerc
    mc=$(mac_da 2 "$M1" "$CHI") md=$(mac_da 2 "$M1" "$DOVE")
    if ((RISP == 0)); then
        risposta mac_destinazione ff:ff:ff:ff:ff:ff
        risposta mac_sorgente "$mc"
        risposta ethertype 0x0806 0806 806 2054
        risposta operazione 1 richiesta request
        risposta ip_mittente "$pre.$((10 + CHI))"
        risposta ip_cercato "$pre.$((10 + DOVE))"
        risposta mac_cercato 00:00:00:00:00:00
    else
        risposta mac_destinazione "$md"
        risposta mac_sorgente "$mc"
        risposta ethertype 0x0806 0806 806 2054
        risposta operazione 2 risposta reply
        risposta ip_mittente "$pre.$((10 + CHI))"
        risposta ip_cercato "$pre.$((10 + DOVE))"
        risposta mac_cercato "$md"
    fi
}

# ---- Problema 3: cosa ha imparato lo switch ----------------------------------

p_02_1_3() {
    local k=0 p porta_h1 porta_h2 porta_arm
    for p in $(_ordine_porte); do
        k=$((k + 1))
        case $p in 1) porta_h1=porta$k ;; 2) porta_h2=porta$k ;; 3) porta_arm=porta$k ;; esac
    done
    risposta porta_verso_mac_1 "$porta_h1"
    risposta porta_verso_mac_2 "$porta_h2"
    risposta porta_verso_mac_5 "$porta_arm"
    risposta mac_imparati_porta_verso_mac_5 3
    risposta secondi_di_invecchiamento "$ETA"
}

# ---- Lezione 2 ---------------------------------------------------------------

variante_02_2() {
    ottetto; R2=$C
    caso 200; M2=$((C + 16))
    caso 3; DA=$((C + 1))
    caso 2; VERSO=$(( (DA + C) % 3 + 1 ))
    TERZO=$((6 - DA - VERSO))
    caso 3; DOP=$((C + 1))        # problema 3: l'indirizzo rubato
    caso 4; INTR=$C
}

_nome_intruso() { local n=(stampante telecamera termostato portatile); echo "${n[$INTR]}"; }

prepara_02_2() {
    serve tcpdump tcpdump
    local pre=192.168.$R2 x
    pulisci_rete
    # Problema 3: un intruso con l'indirizzo di un altro, lasciato acceso
    _switch "$pre" "$M2" h1 h2 h3
    x=$(_nome_intruso)
    ip netns add "$x"
    in_ns "$x" sysctl -qw net.ipv6.conf.all.disable_ipv6=1 net.ipv6.conf.default.disable_ipv6=1 2>/dev/null
    ip link add eth0 netns "$x" type veth peer name "sw-ospite" netns sw
    ip -n "$x" link set eth0 address "$(mac_da 2 "$((M2 + 1))" 77)"
    ip -n "$x" addr add "$pre.$((10 + DOP))/24" dev eth0
    ip -n "$x" link set eth0 up
    ip -n sw link set sw-ospite master br0
    ip -n sw link set sw-ospite up
    variante "Problema 1: la rete del kit è $pre.0/24; h$DA manda un solo ping a h$VERSO; il terzo è h$TERZO." \
        "  previsione-mittente.txt: cosa passa sulla porta di h$DA; previsione-terzo.txt: sulla porta di h$TERZO." \
        "Problema 2: la tua rete è $pre.0/24; h1, h2, h3 hanno gli indirizzi .11, .12, .13 e i MAC $(mac_da 2 "$M2" 1), $(mac_da 2 "$M2" 2), $(mac_da 2 "$M2" 3)." \
        "Problema 3: la rete accesa ora è $pre.0/24, con lo switch sw; h$DOP ha il MAC $(mac_da 2 "$M2" "$DOP")."
    leggimi "Il problema 3 lavora sulla rete accesa adesso. I problemi 1 e 2 la cancellano: fai prima il 3, o rilancia prepara.sh con lo stesso seme."
}

# ---- Problema 1 (lezione 2): previsione del filo ARP -----------------------

p_02_2_1() {
    local pre=192.168.$R2 f1=$L/previsione-mittente.txt f2=$L/previsione-terzo.txt v1 v2
    if [[ ! -f $f1 || ! -f $f2 ]]; then
        boccia "ci sono le due previsioni" "servono previsione-mittente.txt e previsione-terzo.txt"
        return
    fi
    pulisci_rete
    _switch "$pre" "$M2" h1 h2 h3
    _cache_vuote h1 h2 h3
    ip -n sw link set br0 type bridge fdb_flush 2>/dev/null
    cattura_avvia sw "sw-h$DA" "$BASE/mitt.pcap" arp or icmp
    local c1=$CATTURA_PID
    cattura_avvia sw "sw-h$TERZO" "$BASE/terzo.pcap" arp or icmp
    in_ns "h$DA" ping -c1 -W1 "$pre.$((10 + VERSO))" >/dev/null 2>&1
    cattura_ferma 1
    kill "$c1" 2>/dev/null; wait "$c1" 2>/dev/null
    v1=$(filo_l2 "$BASE/mitt.pcap")
    v2=$(filo_l2 "$BASE/terzo.pcap")
    confronta_filo "sulla porta di h$DA (mittente)" "$f1" "$v1"
    confronta_filo "sulla porta di h$TERZO (il terzo)" "$f2" "$v2"
    pulisci_rete
}

# ---- Problema 2 (lezione 2): una macchina muta --------------------------------

_permanente() { # NS IP MAC: c'è una voce permanente IP -> MAC
    ip -n "$1" neigh show "$2" 2>/dev/null | grep -qi "lladdr $3 PERMANENT"
}

p_02_2_2() {
    lancia 2 || return
    local pre=192.168.$R2 n a b
    for n in sw h1 h2 h3; do esiste_ns "$n" || { boccia "il namespace $n esiste" "non c'è"; return; }; done
    vero "h3: eth0 non usa ARP" bash -c "ip -n h3 link show eth0 | grep -q NOARP"
    falso "h1 ed h2 usano ARP" bash -c "ip -n h1 link show eth0 | grep -q NOARP || ip -n h2 link show eth0 | grep -q NOARP"
    for n in 1 2; do
        vero "h$n: voce permanente per h3" _permanente "h$n" "$pre.13" "$(mac_da 2 "$M2" 3)"
        vero "h3: voce permanente per h$n" _permanente h3 "$pre.$((10 + n))" "$(mac_da 2 "$M2" "$n")"
    done
    falso "h1: nessuna voce permanente per h2 (lì ARP basta)" _permanente h1 "$pre.12" "$(mac_da 2 "$M2" 2)"
    for a in 1 2 3; do
        for b in 1 2 3; do
            ((a == b)) && continue
            prova_raggiunge "h$a" "$pre.$((10 + b))" "h$b"
        done
    done
    # h3 non deve rispondere alle richieste ARP
    _cache_vuote h1
    ip -n h1 neigh del "$pre.13" dev eth0 2>/dev/null
    prova_non_raggiunge h1 "$pre.13" "h3 senza la voce permanente"
}

# ---- Problema 3 (lezione 2): l'indirizzo doppio ------------------------------

p_02_2_3() {
    risposta indirizzo_conteso "192.168.$R2.$((10 + DOP))"
    risposta mac_intruso "$(mac_da 2 "$((M2 + 1))" 77)"
    risposta namespace_intruso "$(_nome_intruso)"
    risposta porta_intruso sw-ospite
}
