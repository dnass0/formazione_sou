# shellcheck shell=bash
# shellcheck disable=SC2034,SC2154,SC2153  # variabili condivise con prepara.sh e verifica.sh
# Modulo 25 — Prova finale, senza indizi e senza Claude. Parte 1 (compiti 1-4): p1.sh
# costruisce da zero le due sedi, il tunnel e il firewall. Parte 2 (compito 5): la rete
# del cliente, con tre guasti in strati diversi, a tempo. Usa _servizio20() e
# _attendi_porta() dei moduli 20 e 18, _alias_lab() e _alias_intatti() del modulo 12.

VIVE_25_1="5"

variante_25_1() {
    ottetto; X=$C
    caso 200; EIP="192.0.2.$((C + 20))"
    caso 9000; VNI=$((C + 1000))
    # la parte 2: tre guasti diversi, fra otto
    local -a pool=(vlan rotta icmp nat stato dns servizio dhcp)
    GUASTI25=()
    while ((${#GUASTI25[@]} < 3)); do
        caso 8
        [[ " ${GUASTI25[*]} " == *" ${pool[$C]} "* ]] || GUASTI25+=("${pool[$C]}")
    done
}

_c25() { [[ " ${GUASTI25[*]} " == *" $1 "* ]]; }

# ---- Parte 1: i servizi del kit e le prove -----------------------------------------

# Un pozzo TCP: legge tutto e, alla fine, risponde con quanti byte ha letto
_pozzo25() {
    ip netns exec "$1" setsid python3 -c '
import socket, sys, threading
s = socket.socket(); s.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
s.bind(("0.0.0.0", int(sys.argv[1]))); s.listen(16)
def servi(c):
    n = 0
    while True:
        d = c.recv(65536)
        if not d: break
        n += len(d)
    c.sendall(b"%d\n" % n); c.close()
while True:
    c, _ = s.accept(); threading.Thread(target=servi, args=(c,), daemon=True).start()' "$2" </dev/null >/dev/null 2>&1 &
    _attendi_porta "$1" "$2"
}

_servizi25() {
    local n
    for n in ext w db; do esiste_ns "$n" || return 1; done
    _servizio20 ext 80
    _servizio20 w 80
    _servizio20 w 22
    _pozzo25 w 9000
    _servizio20 db 5432
}

_script_servizi25() {
    cat >dati/servizi.sh <<EOF
#!/usr/bin/env bash
# I servizi del kit della prova, da accendere dopo il tuo p1.sh:   sudo bash dati/servizi.sh
# ext: HTTP sulla 80 (risponde con l'indirizzo da cui lo vede); w: HTTP sulla 80 e sulla 22,
# e sulla 9000 un pozzo che legge tutto e risponde con i byte letti; db: HTTP sulla 5432.
. "$RADICE/lib/comune.sh"
for f in "$RADICE"/moduli/m[0-9][0-9].sh; do . "\$f"; done
_servizi25 || { echo "mancano i namespace ext, w o db: lancia prima il tuo p1.sh" >&2; exit 1; }
EOF
    chmod +x dati/servizi.sh
}

_http25() { ip netns exec "$1" curl -s -m 3 --noproxy '*' "http://$2/" 2>/dev/null; }
_vede25() { _http25 "$1" 198.51.100.100:80 | sed -n 's/^ciao da ext, mi parla \([0-9.]*\)$/\1/p'; }
_entra25() { _http25 "$1" "$2" | grep -q "^ciao da $3,"; }

# _mega25 NS IP: un megabyte al pozzo; stampa i byte che il pozzo dice di aver letto
_mega25() {
    ip netns exec "$1" python3 -c '
import socket, sys
c = socket.create_connection((sys.argv[1], 9000), 5); c.settimeout(20)
c.sendall(b"m" * 1048576); c.shutdown(socket.SHUT_WR)
print(c.recv(100).decode().strip())' "$2" 2>/dev/null
}

_frammenti25() { ip netns exec "$1" nstat -az IpFragCreates 2>/dev/null | awk '$1 == "IpFragCreates" {print $2}'; }

# _vlan_ra25: «ID ID STESSO-GENITORE» delle sottointerfacce VLAN di ra (dall'uscita di
# testo di ip: il JSON di alcune versioni di iproute2 non è valido per tutti i tipi)
_vlan_ra25() {
    ip -n ra -d -o link show type vlan 2>/dev/null | awk '
        { split($2, n, "@"); sub(":$", "", n[2]); g[n[2]] = 1
          for (i = 1; i < NF; i++) if ($i == "802.1Q" && $(i + 1) == "id") ids = ids " " $(i + 2) }
        END { k = 0; for (x in g) k++; printf "%s %s\n", substr(ids, 2), (k == 1 ? "un-genitore" : "genitori-diversi") }' |
        awk '{ n = NF - 1; for (i = 1; i <= n; i++) v[i] = $i; for (i = 1; i <= n; i++) for (j = i + 1; j <= n; j++) if (v[j] < v[i]) { t = v[i]; v[i] = v[j]; v[j] = t }
               o = ""; for (i = 1; i <= n; i++) o = o v[i] " "; print o $NF }'
}

# _vxlan25 NS: «VNI MTU INDIRIZZI» della prima interfaccia VXLAN
_vxlan25() {
    local i
    i=$(ip -n "$1" -o link show type vxlan 2>/dev/null | awk -F': ' '{ sub("@.*", "", $2); print $2; exit }')
    [[ -n $i ]] || return 0
    echo "$(ip -n "$1" -d -o link show dev "$i" | grep -o 'vxlan id [0-9]*' | awk '{print $3}')" \
        "$(ip -n "$1" -o link show dev "$i" | grep -o 'mtu [0-9]*' | awk '{print $2}')" \
        "$(ip -n "$1" -4 -o addr show dev "$i" | awk '{print $4}' | paste -sd, -)"
}

_lancia25() {
    LIMITE=120 lancia 1 || return 1
    _servizi25 || { boccia "ci sono i namespace della prova" "mancano ext, w o db"; return 1; }
}

_resolv_salvo25() { cp /etc/resolv.conf "$BASE/resolv.conf" 2>/dev/null; }
_resolv_rimetti25() { [[ -s $BASE/resolv.conf ]] && ! cmp -s "$BASE/resolv.conf" /etc/resolv.conf && cat "$BASE/resolv.conf" >/etc/resolv.conf && nota "il resolv.conf della VM era stato riscritto (dhclient in un namespace senza il suo?): rimesso com'era"; return 0; }

_tempo25() {
    local i f=$L/.inizio$1 lim=$2
    [[ -f $f ]] || return
    i=$(cat "$f")
    nota "sono passati $(( ($(date +%s) - i) / 60 )) minuti dall'inizio della parte $1 (limite $lim)"
}

# Compito 1: la sede A
p_25_1_1() {
    _tempo25 1 180
    _resolv_salvo25
    _lancia25 || { _resolv_rimetti25; return; }
    local a r
    a=$(ip -n a1 -4 -o addr show dev eth0 2>/dev/null | awk '{print $4}' | head -n 1)
    vero "a1 ha preso con il DHCP un indirizzo fra 10.$X.10.100 e 10.$X.10.199 ($a)" \
        bash -c "[[ '$a' =~ ^10\\.$X\\.10\\.(1[0-9][0-9])/24\$ ]]"
    uguale "a1 esce da 10.$X.10.1" "10.$X.10.1" "$(ip -n a1 route show default 2>/dev/null | awk '{print $3}' | head -n 1)"
    uguale "a2 ha 10.$X.20.20/24 ed esce da 10.$X.20.1" "10.$X.20.20/24 10.$X.20.1" \
        "$(ip -n a2 -4 -o addr show dev eth0 2>/dev/null | awk '{print $4}' | head -n 1) $(ip -n a2 route show default 2>/dev/null | awk '{print $3}' | head -n 1)"
    uguale "ra ha le VLAN 10 e 20 sullo stesso cavo" "10 20 un-genitore" "$(_vlan_ra25)"
    falso "a1 non vede a2 allo strato 2 (nessuna risposta ARP diretta)" in_ns a1 arping -c1 -w2 -I eth0 "10.$X.20.20"
    uguale "da a1 ad a2 si passa da ra" "ra a2" "$(salti a1 "10.$X.20.20")"
    # una richiesta DHCP del correttore, da a1: uscita e DNS che ra annuncia. Lo script di
    # dhclient non fa niente (-sf /bin/true): quello vero, con -x, toglie l'indirizzo ad a1 (le concessioni
    # non in /tmp: SELinux non lascia scrivere dhclient lì, come nel modulo 06)
    [[ -e /etc/netns/a1/resolv.conf ]] || { mkdir -p /etc/netns/a1; : >/etc/netns/a1/resolv.conf; }
    : >/var/lib/dhclient/lab-reti-a1-25.leases
    ip netns exec a1 timeout 15 dhclient -1 -sf /bin/true -pf /run/lab-reti-a1-25.pid -lf /var/lib/dhclient/lab-reti-a1-25.leases eth0 >/dev/null 2>&1
    ip netns exec a1 dhclient -x -sf /bin/true -pf /run/lab-reti-a1-25.pid >/dev/null 2>&1
    uguale "il DHCP di ra annuncia l'uscita e il DNS 10.$X.10.1" "10.$X.10.1 10.$X.10.1" \
        "$(awk '/option routers/ { r = $3 } /option domain-name-servers/ { d = $3 } END { gsub(";", "", r); gsub(";", "", d); print r, d }' /var/lib/dhclient/lab-reti-a1-25.leases)"
    uguale "il DNS di ra, chiesto da a1: web.lab e db.lab" "10.$X.101.10 10.$X.102.20" \
        "$(for n in web db; do ip netns exec a1 dig +short +time=2 +tries=1 @"10.$X.10.1" "$n.lab" 2>/dev/null | head -n 1; done | paste -sd' ' -)"
    uguale "su internet, a1 e a2 si vedono come ra (203.0.113.2)" "203.0.113.2 203.0.113.2" "$(_vede25 a1) $(_vede25 a2)"
    _resolv_rimetti25
}

# Compito 2: la sede B, un VPC fatto in casa
p_25_1_2() {
    _tempo25 1 180
    _resolv_salvo25
    _lancia25 || { _resolv_rimetti25; return; }
    vero "ext raggiunge w sull'indirizzo pubblico $EIP, porta 80" _entra25 ext "$EIP:80" w
    uguale "e w vede ext con il suo indirizzo vero" "198.51.100.100" \
        "$(_http25 ext "$EIP:80" | sed -n 's/^ciao da w, mi parla \([0-9.]*\)$/\1/p')"
    falso "$EIP non è su un'interfaccia di w (come in AWS)" bash -c "ip -n w -4 -o addr | grep -q ' $EIP/'"
    uguale "su internet, w si vede come $EIP" "$EIP" "$(_vede25 w)"
    uguale "su internet, db si vede come rb (203.0.113.6)" 203.0.113.6 "$(_vede25 db)"
    falso "ext non raggiunge db" _entra25 ext "10.$X.102.20:5432" db
    _resolv_rimetti25
}

# Compito 3: il tunnel fra le sedi
p_25_1_3() {
    _tempo25 1 180
    _resolv_salvo25
    _lancia25 || { _resolv_rimetti25; return; }
    local f0 f1
    uguale "ra: VXLAN $VNI, MTU giusta, 10.$X.250.1/30" "$VNI 1450 10.$X.250.1/30" "$(_vxlan25 ra)"
    uguale "rb: VXLAN $VNI, MTU giusta, 10.$X.250.2/30" "$VNI 1450 10.$X.250.2/30" "$(_vxlan25 rb)"
    uguale "da a2 a w si passa da ra, dal tunnel e da rb" "ra rb w" "$(salti a2 "10.$X.101.10")"
    vero "a2 raggiunge w sulla 80, sull'indirizzo privato" _entra25 a2 "10.$X.101.10:80" w
    f0=$(_frammenti25 ra)
    uguale "un megabyte da a2 a w arriva intero, nel tunnel" 1048576 "$(_mega25 a2 "10.$X.101.10")"
    f1=$(_frammenti25 ra)
    uguale "e ra non ha dovuto frammentare niente" 0 "$((${f1:-0} - ${f0:-0}))"
    _resolv_rimetti25
}

# Compito 4: il firewall di rb
p_25_1_4() {
    _tempo25 1 180
    _resolv_salvo25
    _lancia25 || { _resolv_rimetti25; return; }
    vero "ext raggiunge w sulla 80 ($EIP)" _entra25 ext "$EIP:80" w
    falso "ext non raggiunge w sulla 22" _entra25 ext "$EIP:22" w
    vero "a1 raggiunge w sulla 80" _entra25 a1 "10.$X.101.10:80" w
    uguale "a1 manda un megabyte a w sulla 9000" 1048576 "$(_mega25 a1 "10.$X.101.10")"
    falso "a1 non raggiunge w sulla 22" _entra25 a1 "10.$X.101.10:22" w
    vero "a2 raggiunge db sulla 5432" _entra25 a2 "10.$X.102.20:5432" db
    falso "a1 non raggiunge db sulla 5432" _entra25 a1 "10.$X.102.20:5432" db
    vero "w esce su internet" _entra25 w 198.51.100.100:80 ext
    vero "db esce su internet" _entra25 db 198.51.100.100:80 ext
    vero "il firewall di rb è con stato" bash -c "ip netns exec rb nft list ruleset 2>/dev/null | grep -q 'ct state'"
    _resolv_rimetti25
}

# ---- Parte 2: la rete del cliente, con tre guasti ----------------------------------

IFS= read -r -d '' _PY_CLIENTE25 <<'PYEOF'
import http.server, socket, socketserver, sys, threading, itertools
ruolo = sys.argv[1]
class S(socketserver.ThreadingMixIn, http.server.HTTPServer):
    allow_reuse_address = True; daemon_threads = True
def risposta(h, codice, corpo):
    h.send_response(codice); h.send_header("Content-Length", str(len(corpo))); h.end_headers(); h.wfile.write(corpo)
if ruolo == "db":                        # a: il file di configurazione («ascolta=INDIRIZZO»)
    conf = dict(l.strip().split("=", 1) for l in open(sys.argv[2]) if "=" in l and not l.startswith("#"))
    s = socket.socket(); s.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
    s.bind((conf.get("ascolta", "0.0.0.0"), 5432)); s.listen(16)
    while True:
        c, _ = s.accept(); c.sendall(b"db-pronto\n"); c.close()
elif ruolo == "app":                     # a: nome, indirizzo del db
    nome, db = sys.argv[2], sys.argv[3]
    class H(http.server.BaseHTTPRequestHandler):
        def log_message(self, *a): pass
        def do_GET(self):
            if self.path == "/grande": return risposta(self, 200, b"g" * 100000)
            try:
                c = socket.create_connection((db, 5432), 2); ok = c.recv(100).startswith(b"db-pronto"); c.close()
            except OSError: ok = False
            risposta(self, 200, ("%s db: %s\n" % (nome, "ok" if ok else "non risponde")).encode())
    S(("0.0.0.0", 8080), H).serve_forever()
elif ruolo == "lb":                      # a: i nomi dei server, separati da virgole
    giro = itertools.cycle(sys.argv[2].split(","))
    chiave = threading.Lock()
    class H(http.server.BaseHTTPRequestHandler):
        def log_message(self, *a): pass
        def do_GET(self):
            for _ in range(2):
                with chiave: n = next(giro)
                try:
                    c = socket.create_connection((n, 8080), 2); c.settimeout(5)
                    c.sendall(("GET %s HTTP/1.0\r\nHost: %s\r\n\r\n" % (self.path, n)).encode())
                    b = b""
                    while True:
                        d = c.recv(65536)
                        if not d: break
                        b += d
                    c.close()
                    return risposta(self, 200, b.split(b"\r\n\r\n", 1)[1])
                except (OSError, IndexError): continue
            risposta(self, 502, b"nessun server risponde\n")
    S(("0.0.0.0", 80), H).serve_forever()
PYEOF

_cliente25() { ip netns exec "$1" setsid python3 -c "$_PY_CLIENTE25" "${@:2}" </dev/null >/dev/null 2>&1 & }

# _avvia25 dns|dhcp|db: accende (o riaccende) un servizio del cliente, dalla sua configurazione
_avvia25() {
    local f=/run/lab-reti-$1-25.pid
    if [[ -s $f ]] && kill "$(cat "$f")" 2>/dev/null; then sleep 0.3; fi
    case $1 in
        dns) ip netns exec dns dnsmasq --conf-file=/etc/lab-cliente/dns.conf --pid-file="$f" ;;
        dhcp) ip netns exec fw dnsmasq --conf-file=/etc/lab-cliente/dhcp.conf --pid-file="$f" ;;
        db)
            ip netns exec db setsid python3 -c "$_PY_CLIENTE25" db /etc/lab-cliente/db.conf </dev/null >/dev/null 2>&1 &
            echo $! >"$f"
            _attendi_porta db 5432
            ;;
    esac
}

_rete25g() {
    local x=10.$X n p
    router fw isp
    nodo utente lb sw app1 app2 db dns pc
    # internet: utente - isp - fw; il collegamento fra isp e fw ha la MTU di 1400
    cavo utente eth0 198.51.100.50/24 isp ut 198.51.100.1/24
    cavo isp fw 203.0.113.2/30 fw fuori 203.0.113.1/30
    ip -n isp link set dev fw mtu 1400
    ip -n fw link set dev fuori mtu 1400
    ip -n utente route add default via 198.51.100.1
    ip -n fw route add default via 203.0.113.2
    # la DMZ con il bilanciatore, gli uffici con il DHCP
    cavo fw dmz "$x.60.1/24" lb eth0 "$x.60.10/24"
    ip -n lb route add default via "$x.60.1"
    cavo fw uff "$x.62.1/24" pc eth0 -
    # i server: uno switch con le VLAN, tutti nella 61
    ip -n sw link add br0 type bridge vlan_filtering 1
    ip -n sw link set dev br0 up
    cavo fw srv "$x.61.1/24" sw p-fw -
    for n in app1:11 app2:12 db:20 dns:53; do
        cavo sw "p-${n%%:*}" - "${n%%:*}" eth0 "$x.61.${n#*:}/24"
        if [[ ${n%%:*} == app1 ]] && _c25 rotta; then
            ip -n app1 route add default via "$x.61.254"
        else
            ip -n "${n%%:*}" route add default via "$x.61.1"
        fi
    done
    for p in p-fw p-app1 p-app2 p-db p-dns; do
        ip -n sw link set dev "$p" master br0
        ip -n sw link set dev "$p" up
        bridge -n sw vlan del dev "$p" vid 1
        if [[ $p == p-app2 ]] && _c25 vlan; then
            bridge -n sw vlan add dev "$p" vid 62 pvid untagged
        else
            bridge -n sw vlan add dev "$p" vid 61 pvid untagged
        fi
    done
    # il firewall e il NAT di fw
    ip netns exec fw nft -f - <<EOF
table inet lab-fw {
    chain avanti {
        type filter hook forward priority 0; policy drop;
        $(_c25 stato || echo "ct state established,related accept")
        iifname "fuori" ip daddr $x.60.10 tcp dport 80 ct status dnat accept
        iifname "dmz" oifname "srv" tcp dport 8080 accept
        iifname "dmz" oifname "srv" udp dport 53 accept
        iifname "uff" oifname "fuori" accept
        icmp type { echo-request, destination-unreachable, time-exceeded } accept
    }
    chain uscita {
        type filter hook output priority 0; policy accept;
        $(_c25 icmp && echo "icmp type destination-unreachable drop")
    }
}
table ip lab-nat {
    chain prima {
        type nat hook prerouting priority -100;
        iifname "fuori" tcp dport 80 dnat to $x.60.10:$(_c25 nat && echo 8081 || echo 80)
    }
    chain dopo {
        type nat hook postrouting priority 100;
        oifname "fuori" ip saddr $x.62.0/24 masquerade
    }
}
EOF
    # le configurazioni dei servizi del cliente: il DNS dei server, il DHCP degli uffici, il database
    mkdir -p /etc/netns/lb /etc/netns/pc /etc/lab-cliente
    echo "nameserver $x.61.53" >/etc/netns/lb/resolv.conf
    echo "nameserver $x.61.53" >/etc/netns/pc/resolv.conf
    printf '%s\n' "# dnsmasq del namespace dns: solo DNS, per i nomi dei server" no-resolv no-hosts port=53 \
        "listen-address=$x.61.53" bind-interfaces "host-record=app1.lab,$x.61.$(_c25 dns && echo 111 || echo 11)" \
        "host-record=app2.lab,$x.61.12" "host-record=db.lab,$x.61.20" >/etc/lab-cliente/dns.conf
    printf '%s\n' "# dnsmasq del namespace fw: solo DHCP, per gli uffici" port=0 interface=uff bind-interfaces \
        "dhcp-range=$x.62.100,$x.62.150,12h" "dhcp-option=3,$x.62.$(_c25 dhcp && echo 254 || echo 1)" \
        "dhcp-option=6,$x.61.53" dhcp-leasefile=/run/lab-reti-fw25.leases >/etc/lab-cliente/dhcp.conf
    printf '%s\n' "# il database del cliente: l'indirizzo su cui ascolta, porta 5432" \
        "ascolta=$(_c25 servizio && echo 127.0.0.1 || echo 0.0.0.0)" >/etc/lab-cliente/db.conf
    _avvia25 dns
    _avvia25 dhcp
    _avvia25 db
    # i programmi del kit
    _cliente25 app1 app app1 "$x.61.20"
    _cliente25 app2 app app2 "$x.61.20"
    _cliente25 lb lb app1.lab,app2.lab
    _attendi_porta lb 80
    _attendi_porta app1 8080
    _attendi_porta app2 8080
    ip netns exec pc timeout 15 dhclient -1 -pf /run/lab-reti-pc25.pid -lf /var/lib/dhclient/lab-reti-pc25.leases eth0 >/dev/null 2>&1
}

_script_rete25() {
    cat >dati/servizi-cliente.sh <<FINE
#!/usr/bin/env bash
# Riaccende un servizio del cliente dopo che ne hai cambiato la configurazione:
#   sudo bash dati/servizi-cliente.sh riavvia dns|dhcp|db
# Le configurazioni: /etc/lab-cliente/dns.conf (dnsmasq in dns), /etc/lab-cliente/dhcp.conf
# (dnsmasq in fw), /etc/lab-cliente/db.conf (il database in db).
. "$RADICE/lib/comune.sh"
for f in "$RADICE"/moduli/m[0-9][0-9].sh; do . "\$f"; done
[[ \$1 == riavvia && \$2 =~ ^(dns|dhcp|db)\$ ]] || { echo "uso: sudo bash dati/servizi-cliente.sh riavvia dns|dhcp|db" >&2; exit 2; }
_avvia25 "\$2"
FINE
    chmod +x dati/servizi-cliente.sh
    cat >dati/LEGGIMI-PARTE2 <<EOF
La rete del cliente (parte 2):

  utente 198.51.100.50 -- isp -- (MTU 1400) -- fw 203.0.113.1, l'indirizzo pubblico del sito
  fw: dmz  10.$X.60.1/24 -- lb 10.$X.60.10   (il bilanciatore, porta 80, verso app1.lab e app2.lab:8080)
      srv  10.$X.61.1/24 -- sw (VLAN 61) -- app1 .11, app2 .12, db .20 (porta 5432), dns .53
      uff  10.$X.62.1/24 -- pc (DHCP da fw)
  fw inoltra la porta 80 del suo indirizzo pubblico a lb, e fa il NAT degli uffici.
  Funziona quando: utente legge http://203.0.113.1/ da app1 e da app2, con «db: ok», e anche
  http://203.0.113.1/grande (100000 byte); pc riceve dal DHCP l'uscita giusta e arriva su
  internet; lb risolve app1.lab e app2.lab negli indirizzi giusti.
I servizi del cliente (DNS in dns, DHCP in fw, il database in db) leggono la configurazione in
/etc/lab-cliente/; dopo un cambio si riaccendono con
  sudo bash dati/servizi-cliente.sh riavvia dns|dhcp|db
Il bilanciatore, app1 e app2 sono programmi del kit, già configurati bene.
EOF
}

prepara_25_1() {
    serve dnsmasq dnsmasq
    serve dhclient dhcp-client
    serve arping iputils
    if [[ ${PREPARA_OPZ:-} == --guasto ]]; then
        [[ -f $L/.inizio2 ]] || date +%s >"$L/.inizio2"
        pulisci_rete
        _rete25g
        _alias_lab utente isp fw lb sw app1 app2 db dns pc
        _script_rete25
        leggimi "Parte 2 accesa: la rete del cliente, con tre guasti (dati/LEGGIMI-PARTE2). 90 minuti da adesso ($(date '+%H:%M'))."
    else
        [[ -f $L/.inizio1 ]] || date +%s >"$L/.inizio1"
        _script_servizi25
        variante "Parte 1: X = $X; l'indirizzo pubblico di w è $EIP; il tunnel è la VXLAN $VNI." \
            "Parte 2: la rete del cliente si accende con  sudo ./prepara.sh 25 1 --seme $VSEME --guasto"
        leggimi "Parte 1: tre ore da adesso ($(date '+%H:%M')). I servizi del kit, dopo il tuo p1.sh: sudo bash dati/servizi.sh"
    fi
}

p_25_1_5() {
    _tempo25 2 90
    local v atteso n
    v=$(leggi_risposta guasti | tr ',;' '  ' | tr -s ' ' '\n' | grep -v '^$' | sort -u | paste -sd' ' -)
    atteso=$(printf '%s\n' "${GUASTI25[@]}" | sort | paste -sd' ' -)
    uguale "i tre guasti (risposte.txt, guasti: ...)" "$atteso" "$v"
    if ! esiste_ns fw; then
        boccia "la rete del cliente è accesa" "accendila con  sudo ./prepara.sh 25 1 --seme $VSEME --guasto  e riparala sul posto"
        return
    fi
    uguale "la rete è quella del kit, riparata sul posto" si "$(_alias_intatti utente isp fw lb sw app1 app2 db dns pc)"
    local tutte=""
    for n in 1 2 3 4; do tutte+=$(_http25 utente 203.0.113.1)$'\n'; done
    vero "utente legge il sito da app1, con il database" grep -q '^app1 db: ok$' <<<"$tutte"
    vero "utente legge il sito da app2, con il database" grep -q '^app2 db: ok$' <<<"$tutte"
    uguale "utente legge /grande, tutta (100000 byte)" 100000 \
        "$(ip netns exec utente curl -s -m 8 --noproxy '*' http://203.0.113.1/grande 2>/dev/null | wc -c)"
    uguale "lb risolve app1.lab e app2.lab negli indirizzi giusti" "10.$X.61.11 10.$X.61.12" \
        "$(for n in app1 app2; do ip netns exec lb getent hosts "$n.lab" 2>/dev/null | awk '{print $1}'; done | paste -sd' ' -)"
    # il DHCP, interrogato da pc senza cambiare niente di pc (lo script di dhclient non fa niente)
    : >/var/lib/dhclient/lab-reti-pc25b.leases
    ip netns exec pc timeout 15 dhclient -1 -sf /bin/true -pf /run/lab-reti-pc25b.pid -lf /var/lib/dhclient/lab-reti-pc25b.leases eth0 >/dev/null 2>&1
    ip netns exec pc dhclient -x -sf /bin/true -pf /run/lab-reti-pc25b.pid >/dev/null 2>&1
    uguale "il DHCP di fw annuncia agli uffici l'uscita 10.$X.62.1" "10.$X.62.1" \
        "$(awk '/option routers/ { r = $3 } END { gsub(";", "", r); print r }' /var/lib/dhclient/lab-reti-pc25b.leases)"
    uguale "pc ha davvero l'uscita 10.$X.62.1" "10.$X.62.1" "$(ip -n pc route show default 2>/dev/null | awk '{print $3}' | head -n 1)"
    vero "pc arriva su internet (utente, 198.51.100.50)" raggiunge pc 198.51.100.50
}
