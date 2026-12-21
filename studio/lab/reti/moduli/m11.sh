# shellcheck shell=bash
# shellcheck disable=SC2034,SC2154,SC2153  # variabili condivise con prepara.sh e verifica.sh
# Modulo 11 — MTU e reti sovrapposte. Lezione 1: MTU e frammentazione.
# Lezione 2: i tunnel. Lezione 3: il buco nero.

# Problemi che leggono la rete lasciata accesa da prepara.sh (verifica.sh li prova per primi)
VIVE_11_1="3"
VIVE_11_3="2"

# ---- Comuni ----------------------------------------------------------------

# client - r1 - r2 - server, con il transito r1-r2 a MTU data (i due capi)
_catena_mtu() { # PREFISSO MTU_TRANSITO
    local x=$1
    nodo client server
    router r1 r2
    cavo client eth0 "$x.1.10/24" r1 lan1 "$x.1.1/24"
    cavo r1 tr "$x.12.1/30" r2 tr "$x.12.2/30"
    cavo r2 lan2 "$x.2.1/24" server eth0 "$x.2.10/24"
    ip -n r1 link set tr mtu "$2"; ip -n r2 link set tr mtu "$2"
    ip -n client route add default via "$x.1.1"
    ip -n server route add default via "$x.2.1"
    ip -n r1 route add "$x.2.0/24" via "$x.12.2"
    ip -n r2 route add "$x.1.0/24" via "$x.12.1"
}

# Un servizio che a ogni connessione manda BYTE byte e chiude. Ogni connessione
# ha il suo filo di esecuzione e al massimo 15 secondi: una connessione rimasta
# appesa in un buco nero non deve bloccare quelle che arrivano dopo la riparazione.
_servizio_download() { # NS PORTA BYTE
    ip netns exec "$1" setsid python3 -c "import socket, threading
s = socket.socket(); s.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
s.bind(('0.0.0.0', $2)); s.listen(50)
dati = (bytes(range(256)) * ($3 // 256 + 1))[:$3]
def servi(c):
    c.settimeout(15)
    try: c.sendall(dati)
    except OSError: pass
    c.close()
while True:
    c, _ = s.accept()
    threading.Thread(target=servi, args=(c,), daemon=True).start()" </dev/null >/dev/null 2>&1 &
    sleep 0.4
}
# _scarica NS IP PORTA: quanti byte arrivano (al massimo 8 secondi)
_scarica() {
    ip netns exec "$1" timeout 10 python3 -c "import socket, sys
n = 0
try:
    c = socket.create_connection(('$2', $3), timeout=8)
    while True:
        b = c.recv(65536)
        if not b: break
        n += len(b)
except OSError: pass
print(n)" 2>/dev/null
}
prova_download() { # NS IP PORTA BYTE DESCRIZIONE
    uguale "$5" "$4" "$(_scarica "$1" "$2" "$3")"
}

mtu_di() { ip -n "$1" -o link show dev "$2" 2>/dev/null | grep -o 'mtu [0-9]*' | cut -d' ' -f2; }

# filo_frammenti FILE_PCAP: una riga per ogni pacchetto IP con ICMP: «TIPO DA A
# lunghezza=L offset=O altri=si|no»; per gli errori «icmp-irraggiungibile DA A mtu=N».
filo_frammenti() {
    local mappa
    mappa=$(mappa_nomi)
    tcpdump -nn -v -r "$1" 2>/dev/null | awk -v mappa="$mappa" '
        BEGIN { n = split(mappa, r, "\n"); for (i = 1; i <= n; i++) { split(r[i], c, " "); nome[c[1]] = c[2] } }
        function chi(x) { sub(/:$/, "", x); return (x in nome) ? nome[x] : "?" }
        /^[0-9]/ {
            vuole = 0
            if ($0 !~ /proto ICMP/) next
            lun = $0; sub(/.*length /, "", lun); sub(/\).*/, "", lun)
            off = $0; sub(/.*offset /, "", off); sub(/,.*/, "", off)
            altri = ($0 ~ /flags \[\+/) ? "si" : "no"
            vuole = 1; next
        }
        vuole && /^    [0-9]/ {
            vuole = 0
            da = chi($1); a = chi($3)
            if ($0 ~ /need to frag/) { m = $0; sub(/.*mtu /, "", m); sub(/\).*/, "", m); print "icmp-irraggiungibile", da, a, "mtu=" m; next }
            t = "frammento"
            if ($0 ~ /echo request/) t = "icmp-richiesta"; else if ($0 ~ /echo reply/) t = "icmp-risposta"
            print t, da, a, "lunghezza=" lun, "offset=" off, "altri=" altri
        }'
}

# ---- Lezione 1: MTU e frammentazione ---------------------------------------

variante_11_1() {
    ottetto; X=$C
    local m=(600 800 1000 1200 1280)
    caso 5; MT=${m[$C]}
    # problema 1: dati del ping, più grande dell'MTU stretta ma dentro i 1500 byte di a
    local lim=$((1472 - MT - 50))
    ((lim > MT - 100)) && lim=$((MT - 100))
    caso "$lim"; PS=$((MT + 50 + C))
    caso 3; DUE=$C                                   # problema 3: due guasti fra tre
}

_due_guasti_11() { case $DUE in 0) echo "icmp-router icmp-server" ;; 1) echo "icmp-router mtu" ;; *) echo "icmp-server mtu" ;; esac; }

prepara_11_1() {
    serve python3 python3
    serve tracepath iputils
    serve ethtool ethtool
    pulisci_rete
    variante "Problema 1: a - r - b; LAN 1 10.$X.1.0/24 (a .10, r .1), LAN 2 10.$X.2.0/24 (r .1, b .10)." \
        "  Il collegamento r-b ha MTU $MT (tutti e due i capi). Da a partono, uno dopo l'altro:" \
        "  un ping a b con $PS byte di dati e il bit DF spento, poi lo stesso ping con il bit DF acceso." \
        "Problema 2: le reti cominciano con 10.$X." \
        "Problema 3: la rete del guasto si accende con  sudo ./prepara.sh 11 1 --seme $VSEME --guasto"
    if [[ ${PREPARA_OPZ:-} == --guasto ]]; then
        _guasto_11_1
        leggimi "Rete del problema 3 accesa: client - r1 - r2 - server; sul server, porta 5000, un servizio che manda 200000 byte."
    fi
}

p_11_1_1() {
    local x=10.$X f1=$L/previsione-lan1.txt f2=$L/previsione-lan2.txt c1
    if [[ ! -f $f1 || ! -f $f2 ]]; then boccia "ci sono le due previsioni" "servono previsione-lan1.txt e previsione-lan2.txt"; return; fi
    pulisci_rete
    nodo a b
    router r
    cavo a eth0 "$x.1.10/24" r lan1 "$x.1.1/24"
    cavo r lan2 "$x.2.1/24" b eth0 "$x.2.10/24"
    ip -n r link set lan2 mtu "$MT"; ip -n b link set eth0 mtu "$MT"
    ip -n a route add default via "$x.1.1"; ip -n b route add default via "$x.2.1"
    in_ns a ping -c1 -W1 "$x.2.10" >/dev/null 2>&1
    cattura_avvia r lan1 "$BASE/lan1.pcap" icmp or ip[6:2] '&' 0x1fff '!=' 0
    c1=$CATTURA_PID
    cattura_avvia r lan2 "$BASE/lan2.pcap" icmp or ip[6:2] '&' 0x1fff '!=' 0
    in_ns a ping -c1 -W1 -s "$PS" -M dont "$x.2.10" >/dev/null 2>&1
    in_ns a ping -c1 -W1 -s "$PS" -M "do" "$x.2.10" >/dev/null 2>&1
    cattura_ferma
    kill "$c1" 2>/dev/null; wait "$c1" 2>/dev/null
    confronta_filo "sul collegamento a-r (lan1)" "$f1" "$(filo_frammenti "$BASE/lan1.pcap")"
    confronta_filo "sul collegamento r-b (lan2)" "$f2" "$(filo_frammenti "$BASE/lan2.pcap")"
    pulisci_rete
}

p_11_1_2() {
    lancia 2 || return
    local x=10.$X n
    for n in client r1 r2 server; do esiste_ns "$n" || { boccia "il namespace $n esiste" "non c'è"; return; }; done
    uguale "MTU della LAN 1 (client, r1)" "1500 1500" "$(mtu_di client eth0) $(mtu_di r1 lan1)"
    uguale "MTU del transito (r1, r2)" "1400 1400" "$(mtu_di r1 tr) $(mtu_di r2 tr)"
    uguale "MTU della LAN 2 (r2, server): jumbo frame" "9000 9000" "$(mtu_di r2 lan2) $(mtu_di server eth0)"
    prova_strada client "$x.2.10" "r1 r2 server"
    vero "dal client passa un pacchetto da 1400 byte con DF" in_ns client ping -c1 -W1 -M "do" -s 1372 "$x.2.10"
    falso "dal client non passa un pacchetto da 1401 byte con DF" in_ns client ping -c1 -W1 -M "do" -s 1373 "$x.2.10"
    vero "dal server passa un pacchetto da 1400 byte con DF" in_ns server ping -c1 -W1 -M "do" -s 1372 "$x.1.10"
    falso "dal server non passa un pacchetto da 1401 byte con DF" in_ns server ping -c1 -W1 -M "do" -s 1373 "$x.1.10"
    vero "fra r2 e il server passa un pacchetto da 9000 byte" in_ns r2 ping -c1 -W1 -M "do" -s 8972 "$x.2.10"
}

_guasto_11_1() {
    local x=10.$X n i g
    _catena_mtu "$x" 1000
    # Schede senza «offload» (TSO, GSO, GRO), come schede che non le hanno: con le
    # offload accese una veth lascia passare blocchi più grandi della sua MTU, e il
    # guasto «mtu» si nasconderebbe.
    for n in client r1 r2 server; do
        for i in $(ip -n "$n" -o link show | awk -F': ' '$2 != "lo" {sub("@.*", "", $2); print $2}'); do
            ip -n "$n" link set "$i" alias "lab-$VSEME"
            ip netns exec "$n" ethtool -K "$i" tso off gso off gro off >/dev/null 2>&1
        done
    done
    _servizio_download server 5000 200000
    for g in $(_due_guasti_11); do
        case $g in
            icmp-router) ip netns exec r2 nft add table inet fornitore
                         ip netns exec r2 nft add chain inet fornitore uscita '{ type filter hook output priority 0; }'
                         ip netns exec r2 nft add rule inet fornitore uscita icmp type destination-unreachable icmp code frag-needed drop ;;
            icmp-server) ip netns exec server nft add table inet difesa
                         ip netns exec server nft add chain inet difesa entrata '{ type filter hook input priority 0; }'
                         ip netns exec server nft add rule inet difesa entrata icmp type destination-unreachable drop ;;
            mtu) ip -n r2 link set tr mtu 1500 ;;
        esac
    done
}

p_11_1_3() {
    local x=10.$X n i ok=si c giusti
    giusti=$(_due_guasti_11 | tr ' ' '\n' | sort | paste -sd' ' -)
    c=$(leggi_risposta cause | tr ',' ' ' | tr -s ' ' '\n' | grep -v '^$' | sort | paste -sd' ' -)
    uguale "le due cause" "$giusti" "$c"
    for n in client r1 r2 server; do
        esiste_ns "$n" || { boccia "la rete del guasto è accesa" "manca $n: rilancia prepara.sh 11 1 --seme $VSEME --guasto"; return; }
        for i in $(ip -n "$n" -o link show | awk -F': ' '$2 != "lo" {sub("@.*", "", $2); print $2}'); do
            ip -n "$n" link show "$i" | grep -q "alias lab-$VSEME" || ok=no
        done
    done
    uguale "riparata sul posto, non rifatta da capo" si "$ok"
    uguale "il transito ha MTU 1000 ai due capi" "1000 1000" "$(mtu_di r1 tr) $(mtu_di r2 tr)"
    uguale "client e server restano a 1500" "1500 1500" "$(mtu_di client eth0) $(mtu_di server eth0)"
    ip netns exec server ip route flush cache 2>/dev/null
    prova_download client "$x.2.10" 5000 200000 "il client scarica i 200000 byte dal server"
}

# ---- Lezione 2: i tunnel ----------------------------------------------------

variante_11_2() {
    ottetto; X=$C
    caso 16000000; VNI=$((C + 100))
    caso 200; M=$((C + 16))
}

# Due sedi unite da «internet»: gwA e gwB hanno un indirizzo pubblico ciascuno,
# il router inet li collega e non conosce le reti delle sedi.
_internet() {
    router inet
    cavo gwA wan 198.51.100.2/24 inet sede-a 198.51.100.1/24
    cavo gwB wan 203.0.113.2/24 inet sede-b 203.0.113.1/24
    ip -n gwA route add default via 198.51.100.1
    ip -n gwB route add default via 203.0.113.1
}

# La rete VXLAN del kit (problema 3 e lezione 3): due sedi, un ponte per sede
# con dentro il VXLAN, gli host nella stessa rete 192.168.X.0/24.
_rete_vxlan() { # HOST_A... -- HOST_B...
    local lato=A n k=0
    nodo gwA gwB
    _internet
    for n in A B; do
        ip -n "gw$n" link add br0 type bridge
        if [[ $n == A ]]; then
            ip -n gwA link add vx0 type vxlan id "$VNI" local 198.51.100.2 remote 203.0.113.2 dstport 4789 dev wan
        else
            ip -n gwB link add vx0 type vxlan id "$VNI" local 203.0.113.2 remote 198.51.100.2 dstport 4789 dev wan
        fi
        ip -n "gw$n" link set vx0 master br0
        ip -n "gw$n" link set vx0 up
        ip -n "gw$n" link set br0 up
    done
    for n in "$@"; do
        if [[ $n == -- ]]; then lato=B; continue; fi
        k=$((k + 1))
        nodo "$n"
        cavo "$n" eth0 "192.168.$X.$((10 + k))/24" "gw$lato" "p-$n" -
        ip -n "gw$lato" link set "p-$n" master br0
        ip -n "$n" link set eth0 address "$(mac_da 11 "$M" "$k")"
        ip -n "$n" link set eth0 mtu 1450
    done
    sleep 0.5
}

_overhead_hex() { # il frame VXLAN catturato, in esadecimale
    # solo le righe dei byte («0x0000:  ...»): per VXLAN tcpdump stampa due righe di riassunto
    tcpdump -nn -r "$1" -c 1 -xx 'udp port 4789' 2>/dev/null | awk '$1 ~ /^0x[0-9a-f]+:$/ {for (i = 2; i <= NF; i++) printf "%s", $i}' |
        sed 's/../& /g' | fold -w 48 | sed 's/ *$//' | awk '{printf "%04x  %s\n", (NR - 1) * 16, $0}'
}

prepara_11_2() {
    serve python3 python3
    pulisci_rete
    _rete_vxlan a1 -- b1
    cattura_avvia inet sede-a "$BASE/vx.pcap" udp port 4789
    in_ns a1 ping -c1 -W1 "192.168.$X.12" >/dev/null 2>&1
    in_ns a1 ping -c1 -W1 "192.168.$X.12" >/dev/null 2>&1
    cattura_ferma
    tcpdump -nn -r "$BASE/vx.pcap" -w "$BASE/eco.pcap" 'udp port 4789 and udp[8+8+12:2] = 0x0800 and udp[8+8+14+9] = 1 and udp[8+8+14+20] = 8' 2>/dev/null
    {
        echo "# Un frame catturato sul cavo fra gwA e il router inet, dal primo byte dell'intestazione Ethernet esterna."
        echo "# Ogni riga: la posizione del primo byte (in esadecimale), poi 16 byte."
        _overhead_hex "$BASE/eco.pcap"
    } >dati/vxlan.txt
    pulisci_rete
    variante "Problemi 1 e 2: sede A 192.168.$X.0/24 (gwA, «internet» 198.51.100.2/24), sede B (gwB, 203.0.113.2/24); il router inet è .1 in tutte e due." \
        "  Problema 1 (GRE): sede A 10.$X.1.0/24 (a .10, gwA .1), sede B 10.$X.2.0/24 (b .10, gwB .1), tunnel 10.$X.99.0/30 (gwA .1, gwB .2)." \
        "  Problema 2 (VXLAN): a1 192.168.$X.11, b1 192.168.$X.12, VNI $VNI." \
        "Problema 3: il frame è in dati/vxlan.txt."
}

p_11_2_1() {
    lancia 1 || return
    local x=10.$X n
    for n in a b gwA gwB inet; do esiste_ns "$n" || { boccia "il namespace $n esiste" "non c'è"; return; }; done
    vero "inet non conosce le reti delle sedi" bash -c "! ip -n inet route | grep -q '^10\\.'"
    vero "gwA ha un tunnel GRE" bash -c "ip -n gwA -d link show type gre | grep -q gre"
    prova_raggiunge a "$x.2.10" "b, attraverso il tunnel"
    local s
    s=$(salti a "$x.2.10")
    uguale "da a verso b il primo salto è gwA" gwA "${s%% *}"
    cattura_avvia inet sede-a "$BASE/gre.pcap" proto gre
    in_ns a ping -c1 -W1 "$x.2.10" >/dev/null 2>&1
    cattura_ferma
    vero "su internet il ping viaggia dentro GRE, fra gli indirizzi pubblici" bash -c \
        "tcpdump -nn -r $BASE/gre.pcap 2>/dev/null | grep -q '198.51.100.2 > 203.0.113.2: GREv0'"
}

p_11_2_2() {
    lancia 2 || return
    local n
    for n in a1 b1 gwA gwB inet; do esiste_ns "$n" || { boccia "il namespace $n esiste" "non c'è"; return; }; done
    vero "inet non conosce la rete delle sedi" bash -c "! ip -n inet route | grep -q '^192\\.168\\.'"
    uguale "gwA: VNI del VXLAN" "$VNI" "$(ip -n gwA -d -o link show type vxlan 2>/dev/null | grep -o 'vxlan id [0-9]*' | head -n 1 | cut -d' ' -f3)"
    prova_raggiunge a1 "192.168.$X.12" "b1, nella stessa rete, dall'altra sede"
    vero "a1 e b1 sono sullo stesso strato 2 (b1 risponde ad ARP)" in_ns a1 arping -c1 -w2 -I eth0 "192.168.$X.12"
    cattura_avvia inet sede-a "$BASE/vx2.pcap" udp port 4789
    in_ns a1 ping -c1 -W1 "192.168.$X.12" >/dev/null 2>&1
    cattura_ferma
    vero "su internet il ping viaggia dentro VXLAN (UDP 4789) con il VNI $VNI" bash -c \
        "tcpdump -nn -r $BASE/vx2.pcap 2>/dev/null | grep -q 'VXLAN, flags \\[I\\] (0x08), vni $VNI'"
    # Pacchetti grandi quanto l'MTU degli host, con DF: devono arrivare, e su internet senza frammenti
    local ma mb
    ma=$(mtu_di a1 eth0); mb=$(mtu_di b1 eth0)
    cattura_avvia inet sede-a "$BASE/vx3.pcap" 'ip[6:2] & 0x3fff != 0'
    vero "da a1 a b1 passa un ping grande quanto l'MTU di a1 ($ma byte), con DF" in_ns a1 ping -c1 -W2 -M "do" -s $((ma - 28)) "192.168.$X.12"
    vero "da b1 a a1 passa un ping grande quanto l'MTU di b1 ($mb byte), con DF" in_ns b1 ping -c1 -W2 -M "do" -s $((mb - 28)) "192.168.$X.11"
    cattura_ferma
    uguale "frammenti passati su internet" 0 "$(tcpdump -nn -r "$BASE/vx3.pcap" 2>/dev/null | wc -l)"
}

_campi_vxlan() { grep -v '^#' "$L/dati/vxlan.txt" | cut -c7- | tr '\n' ' ' | tr -s ' '; }

p_11_2_3() {
    local -a b
    read -ra b <<<"$(_campi_vxlan)"
    if ((${#b[@]} < 98)); then boccia "il frame c'è" "rilancia prepara.sh 11 2 --seme $VSEME"; return; fi
    # posizioni: Ethernet esterna 0, IPv4 esterno 14, UDP 34, VXLAN 42, Ethernet interna 50, IPv4 interno 64
    _ip() { printf '%d.%d.%d.%d' "0x${b[$1]}" "0x${b[$1+1]}" "0x${b[$1+2]}" "0x${b[$1+3]}"; }
    _mac() { echo "${b[$1]}:${b[$1+1]}:${b[$1+2]}:${b[$1+3]}:${b[$1+4]}:${b[$1+5]}"; }
    risposta ip_esterno_sorgente "$(_ip 26)"
    risposta ip_esterno_destinazione "$(_ip 30)"
    risposta porta_udp_destinazione "$((16#${b[36]}${b[37]}))"
    risposta vni "$((16#${b[46]}${b[47]}${b[48]}))"
    risposta mac_interno_sorgente "$(_mac 56)"
    risposta mac_interno_destinazione "$(_mac 50)"
    risposta ip_interno_sorgente "$(_ip 76)"
    risposta ip_interno_destinazione "$(_ip 80)"
    risposta_h byte_aggiunti 1a6562590ef19d10
}

p_11_2_4() {
    risposta_h overhead_gre_ipv4 c2356069e9d1e79c
    risposta_h mtu_interna_gre 826958d9ae5a8605
    risposta_h overhead_vxlan_ipv6 ff5a1ae012afa5d4
    risposta_h mtu_interna_vxlan_ipv6 74bbcf773c82f8b9
    risposta_h mtu_trasporto_vxlan c27484c7087191b2
}

# ---- Lezione 3: il buco nero --------------------------------------------------

variante_11_3() {
    ottetto; X=$C
    caso 16000000; VNI=$((C + 100))
    caso 200; M=$((C + 16))
    caso 2; HA=$((C + 1)); caso 2; HB=$((C + 1))       # problema 2: un host per sede con l'MTU sbagliata
    local m=(1500 1400 9000 1280)
    caso 4; MTUC=${m[$C]}                               # problema 3
}

prepara_11_3() {
    serve python3 python3
    serve nft nftables
    serve ethtool ethtool
    pulisci_rete
    variante "Problema 1: client - r1 - r2 - server come nel problema 2 della lezione 1 (reti 10.$X), transito a MTU 1000;" \
        "  sul server, porta 5000, il correttore accende un servizio che manda 200000 byte." \
        "Problema 2: la rete del guasto si accende con  sudo ./prepara.sh 11 3 --seme $VSEME --guasto" \
        "Problema 3: l'MTU del collegamento è $MTUC." \
        "Previsioni: la loro rete si accende con  sudo ./prepara.sh 11 3 --seme $VSEME --prova"
    if [[ ${PREPARA_OPZ:-} == --guasto ]]; then
        _guasto_11_3
        leggimi "Rete del problema 2 accesa: sede A (a1, a2) e sede B (b1, b2) unite da VXLAN, tutte in 192.168.$X.0/24." \
            "Su ogni macchina, porta 5000, un servizio che manda 200000 byte."
    elif [[ ${PREPARA_OPZ:-} == --prova ]]; then
        _catena_mtu "10.$X" 1000
        _servizio_download server 5000 200000
        leggimi "Rete delle Previsioni accesa: client 10.$X.1.10 - r1 - r2 - server 10.$X.2.10, transito a MTU 1000;" \
            "sul server, porta 5000, un servizio che manda 200000 byte."
    fi
}

# Il fornitore: il router r2 scarta i messaggi ICMP «serve frammentare»
_fornitore() {
    ip netns exec r2 nft add table inet fornitore
    ip netns exec r2 nft add chain inet fornitore uscita '{ type filter hook output priority 0; }'
    ip netns exec r2 nft add rule inet fornitore uscita icmp type destination-unreachable icmp code frag-needed drop
}

p_11_3_1() {
    lancia 1 || return
    local x=10.$X n
    for n in client r1 r2 server; do esiste_ns "$n" || { boccia "il namespace $n esiste" "non c'è"; return; }; done
    uguale "MTU del transito (r1, r2)" "1000 1000" "$(mtu_di r1 tr) $(mtu_di r2 tr)"
    uguale "client e server restano a 1500" "1500 1500" "$(mtu_di client eth0) $(mtu_di server eth0)"
    vero "client e server senza MTU né MSS scritti nelle rotte" bash -c \
        "! ip -n client route | grep -Eq 'mtu|advmss' && ! ip -n server route | grep -Eq 'mtu|advmss'"
    uguale "su r2, del fornitore, nessuna regola tua" "" "$(ip netns exec r2 nft list tables 2>/dev/null)"
    _fornitore
    _servizio_download server 5000 200000
    falso "PMTUD non può funzionare: un ping da 1400 byte con DF non torna" in_ns server ping -c1 -W1 -M "do" -s 1372 "$x.1.10"
    prova_download client "$x.2.10" 5000 200000 "il client scarica i 200000 byte, anche senza gli ICMP"
}

_guasto_11_3() {
    local n i
    _rete_vxlan a1 a2 -- b1 b2
    # Le schede degli host senza «offload» (TSO, GSO, GRO), come schede che non le hanno:
    # con le offload accese il ponte lascerebbe passare i segmenti grandi e il guasto si nasconderebbe.
    for n in a1 a2 b1 b2; do ip netns exec "$n" ethtool -K eth0 tso off gso off gro off >/dev/null 2>&1; done
    ip -n "a$HA" link set eth0 mtu 1500
    ip -n "b$HB" link set eth0 mtu 1500
    for n in a1 a2 b1 b2; do _servizio_download "$n" 5000 200000; done
    for n in a1 a2 b1 b2 gwA gwB inet; do
        for i in $(ip -n "$n" -o link show | awk -F': ' '$2 != "lo" {sub("@.*", "", $2); print $2}'); do
            ip -n "$n" link set "$i" alias "lab-$VSEME"
        done
    done
}

p_11_3_2() {
    local n i ok=si c a b ka kb
    c=$(leggi_risposta macchine | tr ',' ' ' | tr -s ' ' '\n' | grep -v '^$' | sort | paste -sd' ' -)
    uguale "le due macchine con l'MTU sbagliata" "a$HA b$HB" "$c"
    for n in a1 a2 b1 b2 gwA gwB inet; do
        esiste_ns "$n" || { boccia "la rete del guasto è accesa" "manca $n: rilancia prepara.sh 11 3 --seme $VSEME --guasto"; return; }
        for i in $(ip -n "$n" -o link show | awk -F': ' '$2 != "lo" {sub("@.*", "", $2); print $2}'); do
            ip -n "$n" link show "$i" | grep -q "alias lab-$VSEME" || ok=no
        done
    done
    uguale "riparata sul posto, non rifatta da capo" si "$ok"
    uguale "il VXLAN resta a MTU 1450" "1450 1450" "$(mtu_di gwA vx0) $(mtu_di gwB vx0)"
    # i download da soli non bastano: TCP usa l'MSS più piccolo dei due capi, quindi
    # basta riparare una macchina della coppia perché passino; un ping con DF no
    local m d
    for a in a1 a2 b1 b2; do
        case $a in a*) d=13 ;; *) d=11 ;; esac
        m=$(mtu_di "$a" eth0)
        vero "da $a passa verso l'altra sede un ping grande quanto la sua MTU ($m byte), con DF" \
            in_ns "$a" ping -c1 -W2 -M "do" -s $((m - 28)) "192.168.$X.$d"
    done
    ka=0
    for a in a1 a2; do
        ka=$((ka + 1)); kb=2
        for b in b1 b2; do
            kb=$((kb + 1))
            prova_download "$a" "192.168.$X.$((10 + kb))" 5000 200000 "$a scarica da $b"
        done
    done
}

# Le impronte delle quattro risposte, per ogni MTU della variante
declare -A _MSS_11=(
    [1500]="63d942da157a1ee4 4103f0a4e707b1c7 40dd2b010d461c24 a4ff3ad278c7b057"
    [1400]="d034a904e224b629 28995a2c0d04b66d 3c4ee858b268931a 9e0bc0a9aa374eab"
    [9000]="ca60f87ce4bb68ea 90363681060467ce 198827a292ed0076 74361bf1b85b688e"
    [1280]="1c00e16c0db1f129 58eb0dd988df36c5 2b36364b92fdfed9 f79b8977720743f5"
)
p_11_3_3() {
    local -a h
    read -ra h <<<"${_MSS_11[$MTUC]}"
    risposta_h mss_ethernet "${h[0]}"
    risposta_h mss_dentro_vxlan "${h[1]}"
    risposta_h mss_dentro_gre "${h[2]}"
    risposta_h mss_ipv6 "${h[3]}"
}
