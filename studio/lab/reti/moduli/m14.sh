# shellcheck shell=bash
# shellcheck disable=SC2034,SC2154,SC2153  # variabili condivise con prepara.sh e verifica.sh
# Modulo 14 — nftables e conntrack. Lezione 1: tabelle, catene, regole. Lezione 2:
# lo stato delle connessioni. Lezione 3: chi scrive le regole.

# Problemi che leggono la rete lasciata accesa da prepara.sh (verifica.sh li prova per primi)
VIVE_14_1="2"
VIVE_14_2="3"
VIVE_14_3="2"

# ---- Comuni ------------------------------------------------------------------

# _ascolta NS PORTA PROTO NOME: un servizio che a ogni contatto risponde «NOME»
_ascolta() {
    ip netns exec "$1" setsid python3 -c "
import socket, threading
nome = b'$4\n'
if '$3' == 'udp':
    s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
    s.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
    s.bind(('0.0.0.0', $2))
    while True:
        d, a = s.recvfrom(2048)
        s.sendto(nome, a)
else:
    s = socket.socket(); s.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
    s.bind(('0.0.0.0', $2)); s.listen(20)
    def servi(c):
        c.settimeout(5)
        try: c.sendall(nome)
        except OSError: pass
        c.close()
    while True:
        c, _ = s.accept()
        threading.Thread(target=servi, args=(c,), daemon=True).start()
" </dev/null >/dev/null 2>&1 &
}

# _bussa NS IP PORTA PROTO: «risponde NOME», «rifiutata» o «muta»
_bussa() {
    ip netns exec "$1" timeout 6 python3 -c "
import socket
try:
    if '$4' == 'udp':
        s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM); s.settimeout(2)
        s.sendto(b'ciao', ('$2', $3)); d, _ = s.recvfrom(2048)
    else:
        s = socket.create_connection(('$2', $3), timeout=2); s.settimeout(2); d = s.recv(2048)
    print('risponde', d.decode().strip())
except ConnectionRefusedError:
    print('rifiutata')
except OSError:
    print('muta')
" 2>/dev/null || echo muta
}

# porta NS IP PORTA PROTO ATTESO DESCRIZIONE
porta() { uguale "$6" "$5" "$(_bussa "$1" "$2" "$3" "$4")"; }

# _politiche NS GANCIO: le politiche delle catene base su quel gancio («accept», «drop»)
_politiche() {
    ip netns exec "$1" nft -j list ruleset 2>/dev/null | python3 -c '
import json, sys
try:
    d = json.load(sys.stdin)
except ValueError:
    sys.exit(0)
c = [x["chain"] for x in d.get("nftables", []) if "chain" in x and x["chain"].get("hook") == sys.argv[1]]
print(" ".join(sorted({x.get("policy", "accept") for x in c})))' "$2"
}

# _maniglia NS FAMIGLIA TABELLA: il numero (handle) della tabella, o niente
_maniglia() {
    ip netns exec "$1" nft -j list table "$2" "$3" 2>/dev/null | python3 -c '
import json, sys
try:
    d = json.load(sys.stdin)
except ValueError:
    sys.exit(0)
for x in d.get("nftables", []):
    if "table" in x:
        print(x["table"]["handle"]); break'
}

# ---- Lezione 1: tabelle, catene, regole -------------------------------------------

variante_14_1() {
    ottetto; X=$C
    local -a p=(3306 5432 6379)
    caso 3; DB=${p[$C]}
    local -a g=(ordine politica lo porta) a b
    caso 4; a=${g[$C]}; g=("${g[@]:0:$C}" "${g[@]:$((C + 1))}")
    caso 3; b=${g[$C]}
    GUASTI1=$(printf '%s\n' "$a" "$b" | sort | paste -sd' ' -)
}

# admin (10.X.1.10) e utente (10.X.3.10) dietro r, verso srv (10.X.2.10)
_rete_14_1() {
    local x=10.$X
    router r
    nodo admin utente srv
    cavo admin eth0 "$x.1.10/24" r uff "$x.1.1/24"
    cavo utente eth0 "$x.3.10/24" r ospiti "$x.3.1/24"
    cavo srv eth0 "$x.2.10/24" r srv "$x.2.1/24"
    ip -n admin route add default via "$x.1.1"
    ip -n utente route add default via "$x.3.1"
    ip -n srv route add default via "$x.2.1"
}
_servizi_14_1() {
    _ascolta srv 22 tcp ssh
    _ascolta srv 80 tcp web
    _ascolta srv "$DB" tcp db
    sleep 0.5
}
# I controlli della politica di srv (problemi 1 e 2, e lezione 3)
_controlli_14_1() {
    local s=10.$X.2.10
    porta admin "$s" 80 tcp "risponde web" "admin raggiunge il web"
    porta admin "$s" 22 tcp "risponde ssh" "admin raggiunge ssh"
    porta admin "$s" "$DB" tcp muta "admin non raggiunge il database (nessuna risposta)"
    vero "admin fa un ping a srv" raggiunge admin "$s"
    porta utente "$s" 80 tcp "risponde web" "utente raggiunge il web"
    porta utente "$s" 22 tcp muta "utente non raggiunge ssh (nessuna risposta)"
    porta utente "$s" "$DB" tcp muta "utente non raggiunge il database (nessuna risposta)"
    porta utente "$s" 23 tcp muta "una porta chiusa non risponde nemmeno con un rifiuto"
    vero "utente fa un ping a srv" raggiunge utente "$s"
    porta srv 127.0.0.1 "$DB" tcp "risponde db" "srv raggiunge il suo database su 127.0.0.1"
    porta srv "$s" "$DB" tcp "risponde db" "srv raggiunge il suo database sul suo indirizzo"
}

prepara_14_1() {
    serve nft nftables
    serve python3 python3
    pulisci_rete
    variante "Le reti cominciano con 10.$X; il database di srv ascolta sulla porta $DB." \
        "Problema 2: la rete del guasto si accende con  sudo ./prepara.sh 14 1 --seme $VSEME --guasto"
    if [[ ${PREPARA_OPZ:-} == --guasto ]]; then
        _rete_14_1
        _servizi_14_1
        _firewall_14_1 | ip netns exec srv nft -f - || return 1
        _maniglia srv inet filtro >dati/.tabella
        leggimi "Rete del problema 2 accesa: admin (10.$X.1.10) e utente (10.$X.3.10) dietro r, srv (10.$X.2.10) con il firewall del collega."
    fi
}

p_14_1_1() {
    lancia 1 || return
    local n
    for n in r admin utente srv; do esiste_ns "$n" || { boccia "il namespace $n esiste" "non c'è"; return; }; done
    _servizi_14_1
    uguale "srv: le catene sul gancio input hanno la politica drop" drop "$(_politiche srv input)"
    _controlli_14_1
}

# Il firewall documentato di srv, con i guasti della variante
_firewall_14_1() {
    local x=10.$X pol=drop web=80
    [[ $GUASTI1 == *politica* ]] && pol=accept
    [[ $GUASTI1 == *porta* ]] && web=8080
    echo "table inet filtro {"
    echo "    chain entrata {"
    echo "        type filter hook input priority 0; policy $pol;"
    [[ $GUASTI1 == *ordine* ]] && echo "        tcp dport 22 drop"
    [[ $GUASTI1 == *lo* ]] || echo "        iif lo accept"
    echo "        icmp type echo-request accept"
    echo "        tcp dport $web accept"
    echo "        ip saddr $x.1.0/24 tcp dport 22 accept"
    echo "    }"
    echo "}"
}

p_14_1_2() {
    local c
    c=$(leggi_risposta cause | tr ',' ' ' | tr -s ' ' '\n' | grep -v '^$' | sort | paste -sd' ' -)
    uguale "le due cause" "$GUASTI1" "$c"
    esiste_ns srv || { boccia "la rete del guasto è accesa" "rilancia prepara.sh 14 1 --seme $VSEME --guasto"; return; }
    uguale "riparata sul posto: la tabella è ancora quella del collega" "$(cat "$L/dati/.tabella" 2>/dev/null)" "$(_maniglia srv inet filtro)"
    uguale "srv: le catene sul gancio input hanno la politica drop" drop "$(_politiche srv input)"
    _controlli_14_1
}

# ---- Lezione 2: lo stato delle connessioni -----------------------------------------

# pc (LAN 10.X.1.0/24) e web (DMZ 10.X.2.0/24) dietro fw; fw ha 198.51.100.2 su
# wan, verso isp (198.51.100.1); isp porta a dc (192.0.2.0/30) e dietro dc c'è est
# (203.0.113.10), «internet». Il collegamento stretto, quando c'è, è isp-dc: fra
# due router, così est annuncia l'MSS di una rete normale e serve PMTUD.
variante_14_2() {
    ottetto; X=$C
    local -a g=("dmz errori" "dmz inoltro" "dmz risposte" "errori inoltro" "inoltro risposte")
    caso 5; GUASTI2=${g[$C]}
}

_rete_14_2() { # [stretto]: il collegamento isp-dc a MTU 1000
    local x=10.$X
    router fw isp dc
    nodo pc web est
    cavo pc eth0 "$x.1.10/24" fw lan "$x.1.1/24"
    cavo web eth0 "$x.2.10/24" fw dmz "$x.2.1/24"
    cavo fw wan 198.51.100.2/24 isp fw 198.51.100.1/24
    cavo isp dc 192.0.2.1/30 dc isp 192.0.2.2/30
    cavo dc est 203.0.113.1/24 est eth0 203.0.113.10/24
    ip -n pc route add default via "$x.1.1"
    ip -n web route add default via "$x.2.1"
    ip -n fw route add default via 198.51.100.1
    ip -n isp route add 203.0.113.0/24 via 192.0.2.2
    ip -n dc route add default via 192.0.2.1
    ip -n est route add default via 203.0.113.1
    if [[ ${1:-} == stretto ]]; then
        ip -n isp link set dev dc mtu 1000
        ip -n dc link set dev isp mtu 1000
    fi
}
_nat_14_2() {
    local x=10.$X
    ip netns exec fw nft -f - <<EOF
table ip nat {
    chain prima {
        type nat hook prerouting priority dstnat;
        iifname "wan" tcp dport 80 dnat to $x.2.10
    }
    chain dopo {
        type nat hook postrouting priority srcnat;
        oifname "wan" masquerade
    }
}
EOF
}
# Il filtro documentato di fw, con i guasti della variante
_filtro_14_2() {
    local gu=${1:-}
    echo "table inet filtro {"
    echo "    chain entrata {"
    echo "        type filter hook input priority 0; policy drop;"
    echo "        iif lo accept"
    echo "        ct state established,related accept"
    echo "        ct state invalid drop"
    echo "        iifname \"lan\" tcp dport 22 accept"
    echo "        iifname \"lan\" icmp type echo-request accept"
    echo "    }"
    echo "    chain inoltro {"
    echo "        type filter hook forward priority 0; policy drop;"
    if [[ $gu == *risposte* ]]; then :
    elif [[ $gu == *errori* ]]; then echo "        ct state established accept"
    else echo "        ct state established,related accept"; fi
    echo "        ct state invalid drop"
    echo "        iifname \"lan\" accept"
    echo "        iifname \"dmz\" oifname \"wan\" accept"
    [[ $gu == *dmz* ]] && echo "        iifname \"dmz\" oifname \"lan\" accept"
    [[ $gu == *inoltro* ]] || echo "        iifname \"wan\" oifname \"dmz\" ct status dnat tcp dport 80 accept"
    echo "    }"
    echo "}"
}

# Il servizio che conta i byte ricevuti: a ogni connessione legge fino alla fine e risponde il numero
_conta_byte() {
    ip netns exec "$1" setsid python3 -c "
import socket, threading
s = socket.socket(); s.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
s.bind(('0.0.0.0', $2)); s.listen(20)
def servi(c):
    c.settimeout(15); n = 0
    try:
        while True:
            b = c.recv(65536)
            if not b: break
            n += len(b)
        c.sendall(str(n).encode())
    except OSError: pass
    c.close()
while True:
    c, _ = s.accept()
    threading.Thread(target=servi, args=(c,), daemon=True).start()
" </dev/null >/dev/null 2>&1 &
}
# _carica NS IP PORTA BYTE: quanti byte l'altro dice di aver ricevuto (al massimo 10 secondi)
_carica() {
    ip netns exec "$1" timeout 12 python3 -c "
import socket
try:
    c = socket.create_connection(('$2', $3), timeout=10)
    c.sendall(bytes($4)); c.shutdown(socket.SHUT_WR)
    print(c.recv(100).decode() or 0)
except OSError:
    print(0)
" 2>/dev/null || echo 0
}

_servizi_14_2() {
    _ascolta est 80 tcp est
    _ascolta est 53 udp dns
    _conta_byte est 9000
    _ascolta web 80 tcp web
    _ascolta web 22 tcp ssh-web
    _ascolta pc 22 tcp ssh-pc
    _ascolta fw 22 tcp ssh-fw
    sleep 0.5
}

# I controlli della documentazione di fw (problemi 1, 2 e 3)
_controlli_14_2() {
    local x=10.$X
    porta pc 203.0.113.10 80 tcp "risponde est" "pc apre una connessione verso internet"
    porta pc 203.0.113.10 53 udp "risponde dns" "pc manda una domanda UDP a internet e riceve la risposta"
    vero "pc fa un ping a internet" raggiunge pc 203.0.113.10
    porta est 198.51.100.2 80 tcp "risponde web" "da internet, la porta 80 di fw porta al web della DMZ"
    porta est 198.51.100.2 22 tcp muta "da internet, ssh di fw non risponde"
    porta pc "$x.1.1" 22 tcp "risponde ssh-fw" "dalla LAN, ssh di fw risponde"
    porta web 203.0.113.10 80 tcp "risponde est" "il web della DMZ apre connessioni verso internet"
    porta web "$x.1.10" 22 tcp muta "la DMZ non apre connessioni verso la LAN"
    # un attaccante sul collegamento del fornitore, che conosce le reti private
    ip -n isp route add "$x.0.0/16" via 198.51.100.2 2>/dev/null
    porta isp "$x.1.10" 22 tcp muta "dal fornitore, nessuna connessione nuova verso la LAN"
    porta isp "$x.2.10" 22 tcp muta "dal fornitore, verso la DMZ solo la porta 80 inoltrata"
    falso "dal fornitore, nessun ping verso la LAN" raggiunge isp "$x.1.10"
    ip -n isp route del "$x.0.0/16" via 198.51.100.2 2>/dev/null
    uguale "fw: le catene sui ganci input e forward hanno la politica drop" "drop drop" "$(_politiche fw input) $(_politiche fw forward)"
}
_carico_14_2() {
    uguale "pc manda 200000 byte a internet, attraverso il collegamento stretto" 200000 "$(_carica pc 203.0.113.10 9000 200000)"
}

prepara_14_2() {
    serve nft nftables
    serve conntrack conntrack-tools
    serve python3 python3
    pulisci_rete
    variante "Le reti cominciano con 10.$X." \
        "Problema 3: la rete del guasto si accende con  sudo ./prepara.sh 14 2 --seme $VSEME --guasto" \
        "Previsioni: la loro rete si accende con  sudo ./prepara.sh 14 2 --seme $VSEME --prova"
    case ${PREPARA_OPZ:-} in
        --guasto)
            _rete_14_2 stretto
            _nat_14_2
            _filtro_14_2 "$GUASTI2" | ip netns exec fw nft -f - || return 1
            _maniglia fw inet filtro >dati/.tabella
            _servizi_14_2
            leggimi "Rete del problema 3 accesa: pc (LAN) e web (DMZ) dietro fw, poi isp, dc ed est (internet); isp-dc a MTU 1000." ;;
        --prova)
            _rete_14_2
            _nat_14_2
            _servizi_14_2
            leggimi "Rete delle Previsioni accesa: pc (10.$X.1.10) e web (10.$X.2.10) dietro fw, con il NAT e senza filtri; est (203.0.113.10) è internet." \
                "Servizi: est risponde sulla porta 80 (TCP) e sulla 53 (UDP)." ;;
    esac
}

p_14_2_1() {
    lancia 1 || return
    local n
    for n in pc web fw isp dc est; do esiste_ns "$n" || { boccia "il namespace $n esiste" "non c'è"; return; }; done
    _servizi_14_2
    _controlli_14_2
}

p_14_2_2() {
    lancia 2 || return
    local n
    for n in pc web fw isp dc est; do esiste_ns "$n" || { boccia "il namespace $n esiste" "non c'è"; return; }; done
    uguale "il collegamento fra isp e dc ha MTU 1000 ai due capi" "1000 1000" \
        "$(ip -n isp -o link show dev dc | grep -o 'mtu [0-9]*' | cut -d' ' -f2) $(ip -n dc -o link show dev isp | grep -o 'mtu [0-9]*' | cut -d' ' -f2)"
    _servizi_14_2
    _controlli_14_2
    _carico_14_2
}

p_14_2_3() {
    local c
    c=$(leggi_risposta cause | tr ',' ' ' | tr -s ' ' '\n' | grep -v '^$' | sort | paste -sd' ' -)
    uguale "le due cause" "$GUASTI2" "$c"
    esiste_ns fw || { boccia "la rete del guasto è accesa" "rilancia prepara.sh 14 2 --seme $VSEME --guasto"; return; }
    uguale "riparata sul posto: la tabella del filtro è ancora quella del kit" "$(cat "$L/dati/.tabella" 2>/dev/null)" "$(_maniglia fw inet filtro)"
    _controlli_14_2
    _carico_14_2
}

# ---- Lezione 3: chi scrive le regole ------------------------------------------------

variante_14_3() {
    variante_14_1
    caso 3
    case $C in 0) GUASTI3="muta vecchia" ;; 1) GUASTI3="uscita vecchia" ;; *) GUASTI3="muta uscita" ;; esac
}

# srv con la tabella documentata (inet sistema) e le tabelle in più dei guasti
_sistema_14_3() {
    local x=10.$X
    cat <<EOF
table inet sistema {
    chain entrata {
        type filter hook input priority 0; policy drop;
        iif lo accept
        icmp type echo-request accept
        tcp dport 80 accept
        ip saddr $x.1.0/24 tcp dport 22 accept
    }
}
EOF
}
_guasto_14_3() {
    local g
    for g in $GUASTI3; do
        case $g in
            vecchia) printf '%s\n' "table ip vecchia {" "    chain filtro {" \
                         "        type filter hook input priority -10; policy accept;" \
                         "        tcp dport 80 drop" "    }" "}" ;;
            muta) printf '%s\n' "table inet controllo {" "    chain guarda {" \
                      "        type filter hook input priority 10; policy drop;" "    }" "}" ;;
            uscita) printf '%s\n' "table inet registro {" "    chain fuori {" \
                        "        type filter hook output priority 0; policy accept;" \
                        "        tcp sport 22 drop" "    }" "}" ;;
        esac
    done
}

prepara_14_3() {
    serve nft nftables
    serve python3 python3
    pulisci_rete
    variante "Le reti cominciano con 10.$X; il database di srv ascolta sulla porta $DB." \
        "Problema 2: la rete del guasto si accende con  sudo ./prepara.sh 14 3 --seme $VSEME --guasto"
    if [[ ${PREPARA_OPZ:-} == --guasto ]]; then
        _rete_14_1
        _servizi_14_1
        _sistema_14_3 | ip netns exec srv nft -f - || return 1
        _maniglia srv inet sistema >dati/.tabella
        _guasto_14_3 | ip netns exec srv nft -f - || return 1
        leggimi "Rete del problema 2 accesa: admin (10.$X.1.10) e utente (10.$X.3.10) dietro r, srv (10.$X.2.10)."
    fi
}

p_14_3_1() {
    risposta_h tabella_di_firewalld 3130714e0d8a4d7c fbcb9209dded7df1
    risposta_h catena_docker_per_te 1ce28ce747085c65
    risposta_h chi_vince d90ee9ccf6bea1d2
    risposta_h chi_vede_prima c171d4ec282b23db
}

p_14_3_2() {
    local c
    c=$(leggi_risposta cause | tr ',' ' ' | tr -s ' ' '\n' | grep -v '^$' | sort | paste -sd' ' -)
    uguale "le due cause" "$GUASTI3" "$c"
    esiste_ns srv || { boccia "la rete del guasto è accesa" "rilancia prepara.sh 14 3 --seme $VSEME --guasto"; return; }
    uguale "la tabella documentata (inet sistema) è ancora quella" "$(cat "$L/dati/.tabella" 2>/dev/null)" "$(_maniglia srv inet sistema)"
    _controlli_14_1
}
