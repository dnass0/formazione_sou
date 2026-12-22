# shellcheck shell=bash
# shellcheck disable=SC2034,SC2154,SC2153  # variabili condivise con prepara.sh e verifica.sh
# Modulo 05 — TCP e UDP. Lezione 1: le connessioni. Lezione 2: servizi e intestazioni.

# Problemi che leggono la rete lasciata accesa da prepara.sh (verifica.sh li prova per primi)
VIVE_05_1="2 3"
VIVE_05_2="4"

# filo_tcp FILE_PCAP: una riga «da a flag» per ogni segmento TCP, con i nomi
# dei namespace e i flag scritti a parole (SYN, SYN-ACK, ACK, PSH-ACK, FIN-ACK...).
filo_tcp() {
    local mappa
    mappa=$(mappa_nomi)
    tcpdump -nn -r "$1" tcp 2>/dev/null | awk -v mappa="$mappa" '
        BEGIN { n = split(mappa, r, "\n"); for (i = 1; i <= n; i++) { split(r[i], c, " "); nome[c[1]] = c[2] } }
        function ip(x) { sub(/\.[0-9]+:?$/, "", x); return x }
        function chi(x) { x = ip(x); return (x in nome) ? nome[x] : "?" }
        {
            if (!match($0, /Flags \[[^]]*\]/)) next
            f = substr($0, RSTART + 7, RLENGTH - 8); a = ""
            if (f ~ /S/) a = a "SYN-"
            if (f ~ /F/) a = a "FIN-"
            if (f ~ /R/) a = a "RST-"
            if (f ~ /P/) a = a "PSH-"
            if (f ~ /\./) a = a "ACK-"
            sub(/-$/, "", a)
            print chi($3), chi($5), a
        }'
}

# Server e client in Python per il problema 1: pause fisse, così ogni segmento
# esce da solo e la sequenza è sempre la stessa.
_py_server='import socket, sys, time
s = socket.socket(); s.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
s.bind(("0.0.0.0", int(sys.argv[1]))); s.listen(1)
c, _ = s.accept()
while c.recv(100): pass
time.sleep(0.4); c.close()'
_py_client='import socket, sys, time
c = socket.create_connection((sys.argv[1], int(sys.argv[2])))
c.sendall(b"ciao\n"); time.sleep(0.4)
c.shutdown(socket.SHUT_WR)
while c.recv(100): pass
time.sleep(0.4); c.close()'

variante_05_1() {
    ottetto; V=$C
    caso 50000; PT=$((C + 10000))          # problema 1: porta aperta
    caso 50000; PC=$((C + 10000))          #             porta chiusa
    ((PC == PT)) && PC=$((PT + 1))
    # problema 2
    caso 900; PL=$((C + 8100)); caso 900; PU=$((C + 5100)); caso 900; PB=$((C + 6100)); caso 60; BL=$((C + 5))
    # problema 3: quattro porte e quattro comportamenti mescolati
    caso 24; ORDP=$C
    caso 800; P3B=$((C + 2000))
}

_comp_05() { local tt=(0123 0132 0213 0231 0312 0321 1023 1032 1203 1230 1302 1320
                       2013 2031 2103 2130 2301 2310 3012 3021 3102 3120 3201 3210); local t=${tt[$ORDP]}
             echo "${t:0:1} ${t:1:1} ${t:2:1} ${t:3:1}"; }

_coppia() { # client - server su un cavo, rete 10.V.5.0/24
    nodo client server
    cavo client eth0 "10.$1.5.10/24" server eth0 "10.$1.5.20/24"
}

prepara_05_1() {
    serve python3 python3
    serve ncat nmap-ncat
    serve nft nftables
    pulisci_rete
    local x=$V k c porte=()
    # Problemi 2 e 3 sulla stessa rete accesa: client e server
    _coppia "$x"
    # problema 2: servizi diversi sul server
    ip netns exec server setsid ncat -l -k 127.0.0.1 "$PL" </dev/null >/dev/null 2>&1 &
    # ncat 7.92 di Rocky non tiene aperto l'ascolto UDP con -k: un socket UDP fermo, in Python
    ip netns exec server setsid python3 -c "import socket, time
s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM); s.bind(('0.0.0.0', $PU)); time.sleep(100000)" </dev/null >/dev/null 2>&1 &
    ip netns exec server setsid python3 -c "import socket, time
s = socket.socket(); s.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1); s.bind(('0.0.0.0', $PB)); s.listen($BL)
c = []
while True:
    a, _ = s.accept(); c.append(a)" </dev/null >/dev/null 2>&1 &
    sleep 0.5
    ip netns exec client setsid python3 -c "import socket, time
c = socket.create_connection(('10.$x.5.20', $PB))
time.sleep(100000)" </dev/null >/dev/null 2>&1 &
    # problema 3: le quattro porte
    ip netns exec server nft -f - <<EOF
table inet lab05 {
    chain entrata {
        type filter hook input priority 0; policy accept;
$(k=0; for c in $(_comp_05); do k=$((k + 1)); p=$((P3B + k * 111))
    case $c in 2) echo "        tcp dport $p drop" ;; 3) echo "        tcp dport $p reject with icmpx admin-prohibited" ;; esac; done)
    }
}
EOF
    k=0
    for c in $(_comp_05); do
        k=$((k + 1)); porte+=($((P3B + k * 111)))
        if ((c == 0)); then ip netns exec server setsid ncat -l -k "$((P3B + k * 111))" </dev/null >/dev/null 2>&1 & fi
    done
    sleep 0.5
    variante "Problema 1: client (10.$x.5.10) e server (10.$x.5.20) su un cavo; il servizio è sulla porta $PT, la porta $PC è chiusa." \
        "Problemi 2 e 3: la rete accesa ora è la stessa coppia client - server." \
        "Problema 3: le porte da provare dal client sono ${porte[*]}."
    leggimi "I problemi 2 e 3 lavorano sulla rete accesa adesso. Il problema 1 la cancella: rilancia prepara.sh con lo stesso seme."
}

p_05_1_1() {
    local f=$L/previsione.txt x=10.$V
    [[ -f $f ]] || { boccia "c'è previsione.txt" "manca $f"; return; }
    pulisci_rete
    _coppia "$V"
    in_ns client ping -c1 -W1 "$x.5.20" >/dev/null 2>&1
    ip netns exec server python3 -c "$_py_server" "$PT" &
    sleep 0.5
    cattura_avvia server eth0 "$BASE/tcp.pcap" tcp
    in_ns client timeout 5 python3 -c "$_py_client" "$x.5.20" "$PT"
    sleep 0.6
    in_ns client timeout 3 python3 -c "import socket
try: socket.create_connection(('$x.5.20', $PC), timeout=2)
except OSError: pass" 2>/dev/null
    cattura_ferma
    confronta_filo "apertura, dati, chiusura e porta chiusa" "$f" "$(filo_tcp "$BASE/tcp.pcap")"
    pulisci_rete
}

p_05_1_2() {
    local eff
    esiste_ns server || { boccia "la rete è accesa" "rilancia prepara.sh 05 1 --seme $VSEME"; return; }
    risposta porta_solo_locale "$PL"
    risposta porta_udp "$PU"
    risposta "coda_di_ascolto_$PB" "$BL"
    eff=$(ip netns exec client ss -Htn state established "( dport = :$PB )" 2>/dev/null | awk '{print $3}' | sed 's/.*://' | head -n 1)
    risposta porta_effimera_client "$eff"
}

p_05_1_3() {
    local k=0 c n
    esiste_ns server || { boccia "la rete è accesa" "rilancia prepara.sh 05 1 --seme $VSEME"; return; }
    for c in $(_comp_05); do
        k=$((k + 1))
        case $c in 0) n=aperta ;; 1) n=chiusa ;; 2) n=scartata ;; 3) n=rifiutata ;; esac
        risposta "porta_$((P3B + k * 111))" "$n"
    done
}

# ---- Lezione 2 ---------------------------------------------------------------

variante_05_2() {
    ottetto; V=$C
    caso 40000; SP=$((C + 20000)); caso 1000; DP=$((C + 1024))
    caso 40000; USP=$((C + 20000)); caso 1000; UDP=$((C + 2000))
    caso 5; local w=(primo secondo terzo quarto quinto); PAROLA=${w[$C]}
    caso 3; local q=(80 443 22); PX=${q[$C]}
    caso 4; NE=$((C + 2)); caso 3; NC=$((C + 1))
    caso 800; PS=$((C + 7000)); caso 800; PQ=$((C + 9000))
    caso 4; GUASTO=$C
}

prepara_05_2() {
    serve python3 python3
    serve ncat nmap-ncat
    pulisci_rete
    local x=$V
    # Problema 1: un SYN e un datagramma UDP veri, scritti in esadecimale
    _coppia "$x"
    ip netns exec server setsid ncat -l "$DP" </dev/null >/dev/null 2>&1 &
    sleep 0.3
    cattura_avvia server eth0 "$BASE/l4.pcap" tcp or udp
    in_ns client python3 -c "import socket
s = socket.socket(); s.bind(('10.$x.5.10', $SP)); s.connect(('10.$x.5.20', $DP)); s.close()
u = socket.socket(socket.AF_INET, socket.SOCK_DGRAM); u.bind(('10.$x.5.10', $USP)); u.sendto(b'$PAROLA\n', ('10.$x.5.20', $UDP))"
    cattura_ferma
    {
        echo "# Segmento 1: l'intestazione TCP del primo segmento di una connessione (dal primo byte di TCP)."
        tcpdump -nn -r "$BASE/l4.pcap" -c 1 -xx tcp 2>/dev/null | awk 'NR > 1 {for (i = 2; i <= NF; i++) printf "%s", $i}' |
            cut -c69- | sed 's/../& /g' | fold -w 48 | awk '{printf "%04x  %s\n", (NR - 1) * 16, $0}' | sed 's/ *$//'
    } >dati/tcp.txt
    {
        echo "# Datagramma 2: intestazione UDP e dati (dal primo byte di UDP)."
        tcpdump -nn -r "$BASE/l4.pcap" -c 1 -xx udp 2>/dev/null | awk 'NR > 1 {for (i = 2; i <= NF; i++) printf "%s", $i}' |
            cut -c69- | sed 's/../& /g' | fold -w 48 | awk '{printf "%04x  %s\n", (NR - 1) * 16, $0}' | sed 's/ *$//'
    } >dati/udp.txt
    pulisci_rete
    variante "Problema 1: dati/tcp.txt e dati/udp.txt." \
        "Problema 2: LAN 1 = 10.$x.1.0/24 (client .10, r .1), LAN 2 = 10.$x.2.0/24 (server .10, r .1); servizio TCP sulla porta $PS, eco UDP sulla porta $PQ." \
        "  Il servizio TCP risponde a ogni connessione con la riga: benvenuto $VSEME" \
        "Problema 3: il server di cui contare le connessioni è il namespace srv, la porta è $PX." \
        "Problema 4: la rete del guasto si accende con  sudo ./prepara.sh 05 2 --seme $VSEME --guasto  (strato qualsiasi)."
    if [[ ${PREPARA_OPZ:-} != --guasto ]]; then
        _rete_05_conta
        leggimi "Rete del problema 3 accesa: il namespace srv con i suoi client (cli)."
    else
        _rete_05_servizi "10.$x"
        _guasto_05 "10.$x"
        leggimi "Rete del problema 4 accesa: client - r - server; il client non riceve il benvenuto dal servizio TCP sulla porta $PS."
    fi
}

_rete_05_servizi() {
    local x=$1
    nodo client server
    router r
    cavo client eth0 "$x.1.10/24" r lan1 "$x.1.1/24"
    cavo r lan2 "$x.2.1/24" server eth0 "$x.2.10/24"
    ip -n client route add default via "$x.1.1"
    ip -n server route add default via "$x.2.1"
    ip netns exec server setsid ncat -l -k "$x.2.10" "$PS" -c "echo benvenuto $VSEME" </dev/null >/dev/null 2>&1 &
    sleep 0.3
}

_guasto_05() {
    local x=$1 n i
    for n in client r server; do
        for i in $(ip -n "$n" -o link show | awk -F': ' '$2 != "lo" {sub("@.*", "", $2); print $2}'); do
            ip -n "$n" link set "$i" alias "lab-$VSEME"
        done
    done
    case $GUASTO in
        0) for i in $(ip netns pids server); do kill "$i"; done; sleep 0.2
           ip netns exec server setsid ncat -l -k 127.0.0.1 "$PS" -c "echo benvenuto $VSEME" </dev/null >/dev/null 2>&1 & ;;
        1) ip netns exec server nft add table inet lab
           ip netns exec server nft add chain inet lab entrata '{ type filter hook input priority 0; policy accept; }'
           ip netns exec server nft add rule inet lab entrata tcp dport "$PS" drop ;;
        2) ip -n server route del default ;;
        3) for i in $(ip netns pids server); do kill "$i"; done ;;
    esac
    sleep 0.3
}

_benvenuto() { # NS IP PORTA: la riga che risponde il servizio
    ip netns exec "$1" timeout 3 ncat --recv-only -w 2 "$2" "$3" 2>/dev/null </dev/null | head -n 1
}

# I campi di tcp.txt e udp.txt, letti come li leggerebbe chi studia.
_byte() { grep -v '^#' "$1" | cut -c7- | tr '\n' ' ' | tr -s ' '; }

p_05_2_1() {
    local -a t u
    read -ra t <<<"$(_byte "$L/dati/tcp.txt")"
    read -ra u <<<"$(_byte "$L/dati/udp.txt")"
    if ((${#t[@]} < 20 || ${#u[@]} < 8)); then boccia "i file di dati ci sono" "rilancia prepara.sh 05 2 --seme $VSEME"; return; fi
    risposta tcp_porta_sorgente $((16#${t[0]}${t[1]}))
    risposta tcp_porta_destinazione $((16#${t[2]}${t[3]}))
    risposta tcp_numero_sequenza $((16#${t[4]}${t[5]}${t[6]}${t[7]}))
    risposta tcp_lunghezza_intestazione $(( (16#${t[12]} >> 4) * 4 ))
    risposta tcp_flag SYN syn
    risposta tcp_finestra $((16#${t[14]}${t[15]}))
    risposta udp_porta_sorgente $((16#${u[0]}${u[1]}))
    risposta udp_porta_destinazione $((16#${u[2]}${u[3]}))
    risposta udp_lunghezza $((16#${u[4]}${u[5]}))
    risposta udp_dati "$PAROLA"
}

p_05_2_2() {
    lancia 2 || return
    local x=10.$V n got l
    for n in client r server; do esiste_ns "$n" || { boccia "il namespace $n esiste" "non c'è"; return; }; done
    prova_strada client "$x.2.10" "r server"
    got=$(_benvenuto client "$x.2.10" "$PS")
    uguale "il servizio TCP risponde al client" "benvenuto $VSEME" "$got"
    got=$(_benvenuto client "$x.2.10" "$PS")
    uguale "e risponde anche alla seconda connessione" "benvenuto $VSEME" "$got"
    l=$(ip netns exec server ss -Htln "( sport = :$PS )" 2>/dev/null | awk '{print $4}' | sort -u | paste -sd' ' -)
    uguale "il servizio TCP ascolta solo sull'indirizzo del server" "$x.2.10:$PS" "$l"
    # lo standard input resta aperto un secondo, perché il client UDP aspetti la risposta
    got=$( (printf 'eco-%s\n' "$VSEME"; sleep 1) | ip netns exec client timeout 3 ncat -u "$x.2.10" "$PQ" 2>/dev/null | head -n 1)
    uguale "l'eco UDP rimanda ciò che riceve" "eco-$VSEME" "$got"
}

_rete_05_conta() {
    local x=10.$V i
    nodo srv cli
    cavo srv eth0 "$x.7.1/24" cli eth0 "$x.7.2/24"
    ip netns exec srv setsid python3 -c "import socket, threading, time
def serve(p):
    s = socket.socket(); s.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1); s.bind(('0.0.0.0', p)); s.listen(50)
    c = []
    while True:
        a, _ = s.accept(); c.append(a)
for p in ($PX, ${PX}80, 1$PX):
    threading.Thread(target=serve, args=(p,), daemon=True).start()
time.sleep(100000)" </dev/null >/dev/null 2>&1 &
    sleep 0.5
    # NE connessioni stabilite su PX, NC chiuse dal client (CLOSE-WAIT sul server), rumore sulle altre porte
    ip netns exec cli setsid python3 -c "import socket, time
k = [socket.create_connection(('$x.7.1', $PX)) for _ in range($NE)]
for _ in range($NC):
    socket.create_connection(('$x.7.1', $PX)).close()
k += [socket.create_connection(('$x.7.1', p)) for p in (${PX}80, ${PX}80, 1$PX)]
time.sleep(100000)" </dev/null >/dev/null 2>&1 &
    sleep 1
}

p_05_2_3() {
    local f=$L/p3.sh righe out
    [[ -f $f ]] || { boccia "p3.sh esiste" "manca $f"; return; }
    righe=$(grep -cvE '^[[:space:]]*(#|$)' "$f")
    ((righe == 1)) || { boccia "p3.sh contiene una sola riga di comando" "ne contiene $righe"; return; }
    grep -qw ss "$f" || { boccia "p3.sh usa ss" "il problema chiede di contare con ss"; return; }
    pulisci_rete
    _rete_05_conta
    out=$(cd "$L" && timeout 20 bash "$f" 2>/dev/null </dev/null)
    uguale "p3.sh conta le connessioni stabilite verso la porta $PX di srv" "$NE" "$(tr -d '[:space:]' <<<"$out")"
    pulisci_rete
}

p_05_2_4() {
    local x=10.$V n i ok=si dove cosa
    case $GUASTO in
        0) dove=server cosa=ascolto ;;
        1) dove=server cosa=filtro ;;
        2) dove=server cosa=rotta ;;
        3) dove=server cosa=servizio ;;
    esac
    risposta namespace "$dove"
    risposta causa "$cosa"
    for n in client r server; do
        esiste_ns "$n" || { boccia "la rete del guasto è accesa" "manca $n: rilancia prepara.sh 05 2 --seme $VSEME --guasto"; return; }
        for i in $(ip -n "$n" -o link show | awk -F': ' '$2 != "lo" {sub("@.*", "", $2); print $2}'); do
            ip -n "$n" link show "$i" | grep -q "alias lab-$VSEME" || ok=no
        done
    done
    uguale "riparata sul posto, non rifatta da capo" si "$ok"
    uguale "il client riceve il benvenuto" "benvenuto $VSEME" "$(_benvenuto client "$x.2.10" "$PS")"
    vero "il servizio non ascolta solo su 127.0.0.1" \
        bash -c "ip netns exec server ss -Htln '( sport = :$PS )' | awk '{print \$4}' | grep -qv '^127\.'"
}
