# shellcheck shell=bash
# shellcheck disable=SC2034,SC2154,SC2153  # variabili condivise con prepara.sh e verifica.sh
# Modulo 18 — HTTP, proxy e bilanciatori. Lezione 1: HTTP a mano, con il sito del kit
# (www.lab e api.lab, un server HTTP/1.1 in Python). Lezione 2: un reverse proxy e i
# bilanciatori di strato 4 e 7 con HAProxy davanti a tre server del kit. Lezione 3:
# HTTPS e HTTP/2 sul bilanciatore, e HTTP/3.

VIVE_18_1=""
VIVE_18_2="3"
VIVE_18_3=""

# ---- Il server HTTP del kit -----------------------------------------------------

# Il programma dei server del kit. Argomenti: RUOLO NOME PORTA [CERTIFICATO CHIAVE].
# RUOLO «sito»: i siti www.lab e api.lab della lezione 1 (i dati della variante in
# /run/lab-web/sito.conf). RUOLO «dietro» o «api»: un server dietro il bilanciatore;
# «api» serve anche /api/. Ogni richiesta finisce in /run/lab-web/NOME.log.
IFS= read -r -d '' _PY_WEB18 <<'PYEOF'
import http.server, socketserver, sys, os, time, json, base64, ssl
ruolo, nome, porta = sys.argv[1], sys.argv[2], int(sys.argv[3])
cert = sys.argv[4] if len(sys.argv) > 4 else ""
chiave = sys.argv[5] if len(sys.argv) > 5 else ""
DIR = "/run/lab-web"
conf = {}
if os.path.exists(os.path.join(DIR, "sito.conf")):
    conf = dict(r.split("=", 1) for r in open(os.path.join(DIR, "sito.conf")).read().split() if "=" in r)

class H(http.server.BaseHTTPRequestHandler):
    protocol_version = "HTTP/1.1"
    timeout = 10
    def version_string(self):
        return "lab"
    def log_message(self, *a):
        pass
    def registra(self, codice):
        with open(os.path.join(DIR, nome + ".log"), "a") as f:
            f.write("%s %s %s %s host=%s xff=%s auth=%s accept=%s codice=%d\n" % (
                self.client_address[0], self.client_address[1], self.command, self.path,
                self.headers.get("Host", "-"), self.headers.get("X-Forwarded-For", "-"),
                "si" if self.headers.get("Authorization") else "no",
                self.headers.get("Accept", "-").replace(" ", ""), codice))
    def rispondi(self, codice, corpo=b"", tipo="text/plain; charset=utf-8", extra=()):
        if isinstance(corpo, str):
            corpo = corpo.encode()
        self.send_response(codice)
        for k, v in extra:
            self.send_header(k, v)
        if ruolo != "sito":
            self.send_header("X-Server", nome)
        if codice != 304:
            self.send_header("Content-Type", tipo)
            self.send_header("Content-Length", str(len(corpo)))
        if self.close_connection:
            self.send_header("Connection", "close")
        self.end_headers()
        if self.command != "HEAD" and codice not in (204, 304):
            self.wfile.write(corpo)
        self.registra(codice)
    def leggi_corpo(self):
        n = int(self.headers.get("Content-Length", "0") or "0")
        return self.rfile.read(n) if n > 0 else b""
    def autenticato(self):
        a = self.headers.get("Authorization", "")
        atteso = base64.b64encode(("%s:%s" % (conf.get("utente", ""), conf.get("parola", ""))).encode()).decode()
        return a == "Basic " + atteso
    def gestisci(self):
        self.leggi_corpo()
        if self.request_version == "HTTP/1.1" and "Host" not in self.headers:
            return self.rispondi(400, "manca Host\n")
        if ruolo == "sito":
            return self.sito()
        return self.dietro()
    def sito(self):
        host = self.headers.get("Host", "").split(":")[0].lower()
        p, m = self.path, self.command
        if host == "api.lab":
            j = "application/json"
            if not p.startswith("/rapporti/"):
                return self.rispondi(404, '{"errore": "non trovato"}\n', j)
            if not self.autenticato():
                return self.rispondi(401, '{"errore": "chi sei?"}\n', j, [("WWW-Authenticate", 'Basic realm="api"')])
            if p != "/rapporti/" + conf.get("rapporto", ""):
                return self.rispondi(404, '{"errore": "rapporto sconosciuto"}\n', j)
            if j not in self.headers.get("Accept", ""):
                return self.rispondi(406, "questo servizio parla solo JSON\n")
            return self.rispondi(200, json.dumps({"rapporto": int(conf.get("rapporto", "0")), "stato": "pronto"}) + "\n", j)
        if m not in ("GET", "HEAD", "POST"):
            return self.rispondi(405, "metodo non permesso\n", extra=[("Allow", "GET, HEAD, POST")])
        if p == "/":
            return self.rispondi(200, "pagina principale\n")
        if p == "/nuova":
            return self.rispondi(200, "pagina nuova\n")
        if p == "/vecchia":
            return self.rispondi(301, "spostata\n", extra=[("Location", "http://www.lab/nuova")])
        if p == "/listino":
            etag = '"%s"' % conf.get("etag", "v1")
            if self.headers.get("If-None-Match", "") == etag:
                return self.rispondi(304, extra=[("ETag", etag)])
            return self.rispondi(200, "listino dei prezzi\n", extra=[("ETag", etag), ("Cache-Control", "max-age=60")])
        if p == "/riservato":
            if self.autenticato():
                return self.rispondi(200, "area riservata\n")
            return self.rispondi(401, "chi sei?\n", extra=[("WWW-Authenticate", 'Basic realm="lab"')])
        if p == "/modulo" and m == "POST":
            return self.rispondi(303, "ricevuto\n", extra=[("Location", "/grazie")])
        if p == "/grazie":
            return self.rispondi(200, "grazie\n")
        return self.rispondi(404, "non trovata\n")
    def dietro(self):
        p = self.path
        if p == "/":
            return self.rispondi(200, nome + "\n")
        if p == "/eco":
            righe = ["server: " + nome, "da: " + self.client_address[0], "richiesta: %s %s %s" % (self.command, p, self.request_version)]
            righe += ["%s: %s" % (k, v) for k, v in self.headers.items()]
            return self.rispondi(200, "\n".join(righe) + "\n")
        if p == "/salute":
            if os.path.exists(os.path.join(DIR, nome + ".malato")):
                return self.rispondi(503, "malato\n")
            return self.rispondi(200, "ok\n")
        if p == "/rapporto":
            time.sleep(2)
            return self.rispondi(200, "rapporto pronto da " + nome + "\n")
        if p.startswith("/api/") and ruolo == "api":
            return self.rispondi(200, json.dumps({"server": nome, "percorso": p}) + "\n", "application/json")
        return self.rispondi(404, "non trovata su " + nome + "\n")
    do_GET = do_HEAD = do_POST = do_PUT = do_DELETE = do_PATCH = do_OPTIONS = gestisci

class S(socketserver.ThreadingMixIn, http.server.HTTPServer):
    daemon_threads = True
    allow_reuse_address = True

s = S(("0.0.0.0", porta), H)
if cert:
    ctx = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
    ctx.load_cert_chain(cert, chiave)
    s.socket = ctx.wrap_socket(s.socket, server_side=True, do_handshake_on_connect=False)
s.serve_forever()
PYEOF

# _web18 NS RUOLO NOME PORTA [CERTIFICATO CHIAVE]: accende un server del kit
_web18() {
    mkdir -p /run/lab-web
    ip netns exec "$1" setsid python3 -c "$_PY_WEB18" "${@:2}" </dev/null >/dev/null 2>&1 &
}

# _attendi_porta NS PORTA: aspetta (al massimo 5 secondi) che qualcuno ascolti
_attendi_porta() {
    local k
    for k in $(seq 1 50); do
        ip netns exec "$1" ss -Htln "sport = :$2" 2>/dev/null | grep -q . && return 0
        sleep 0.1
    done
    return 1
}

# Le parole della variante: utente, parola d'ordine, numero del rapporto, ETag
_parole18() {
    local -a u=(ufficio contabile magazzino tecnico) p=(girasole tramonto scoglio lanterna)
    caso 4; UTENTEWEB=${u[$C]}
    caso 4; PAROLA=${p[$C]}
    caso 90; PAROLA+=$((C + 10))
    caso 900; RAPPORTO=$((C + 100))
    caso 90; ETAG=v$((C + 10))
}

# ---- Lezione 1: HTTP a mano ---------------------------------------------------------

variante_18_1() {
    ottetto; X=$C
    _parole18
    caso 3; GIRO=$C
}

_rete_18_1() {
    nodo cli web
    cavo cli eth0 "10.$X.18.20/24" web eth0 "10.$X.18.10/24"
    # cli conosce il nome www.lab (ip netns exec monta questo file su /etc/hosts); api.lab no
    mkdir -p /etc/netns/cli
    printf '127.0.0.1 localhost\n10.%s.18.10 www.lab\n' "$X" >/etc/netns/cli/hosts
}

_sito18() {
    mkdir -p /run/lab-web
    rm -f /run/lab-web/sito.log
    printf '%s\n' "utente=$UTENTEWEB" "parola=$PAROLA" "rapporto=$RAPPORTO" "etag=$ETAG" >/run/lab-web/sito.conf
    _web18 web sito sito 80
    _attendi_porta web 80
}

# I quattro comandi del giro della variante (problema 1)
_giro18() {
    case $GIRO in
        0) printf '%s\n' "curl -s http://www.lab/ http://www.lab/nuova" \
               "curl -s -L http://www.lab/vecchia" \
               "curl -s -I http://www.lab/riservato" \
               "curl -s --http1.0 http://www.lab/ http://www.lab/listino" ;;
        1) printf '%s\n' "curl -s -H 'Connection: close' http://www.lab/ http://www.lab/nuova" \
               "curl -s -H 'If-None-Match: \"$ETAG\"' http://www.lab/listino" \
               "curl -s -X DELETE http://www.lab/listino" \
               "curl -s -L -d 'nome=prova' http://www.lab/modulo" ;;
        *) printf '%s\n' "curl -s http://www.lab/vecchia" \
               "curl -s -u $UTENTEWEB:sbagliata http://www.lab/riservato" \
               "curl -s http://www.lab/nulla http://www.lab/" \
               "curl -s -I -u $UTENTEWEB:$PAROLA http://www.lab/riservato http://www.lab/listino" ;;
    esac
}

prepara_18_1() {
    serve curl curl
    pulisci_rete
    _rete_18_1
    _sito18
    variante "Le reti cominciano con 10.$X: cli è 10.$X.18.20, web è 10.$X.18.10 (www.lab, e anche api.lab)." \
        "Utente e parola d'ordine dei due siti: $UTENTEWEB e $PAROLA; il rapporto del problema 2 è il numero $RAPPORTO." \
        "Il giro di comandi del problema 1 è in dati/giro.txt."
    _giro18 | nl -w1 -s'. ' >dati/giro.txt
    leggimi "Rete accesa: cli (10.$X.18.20) e web (10.$X.18.10), con il sito del kit sulla porta 80 di web." \
        "In cli il nome www.lab è in /etc/hosts (il file /etc/netns/cli/hosts); api.lab no."
}

# filo_http FILE_PCAP: una riga «cN METODO PERCORSO CODICE» per ogni richiesta HTTP,
# con le connessioni TCP numerate nell'ordine in cui si aprono
filo_http() {
    python3 -c '
import struct, sys
f = open(sys.argv[1], "rb"); f.read(24)
pacchetti = []
while True:
    h = f.read(16)
    if len(h) < 16: break
    ts, tu, il, ol = struct.unpack("<IIII", h); d = f.read(il)
    if len(d) < 34 or d[12:14] != b"\x08\x00": continue
    ip = d[14:]; ihl = (ip[0] & 15) * 4
    if ip[9] != 6: continue
    src = ".".join(map(str, ip[12:16])); dst = ".".join(map(str, ip[16:20]))
    tcp = ip[ihl:]; sp, dp, seq = struct.unpack("!HHI", tcp[:8]); fl = tcp[13]
    dati = tcp[(tcp[12] >> 4) * 4:]
    pacchetti.append((ts + tu / 1e6, src, sp, dst, dp, seq, fl, dati))
conn = {}
for t, s, sp, d, dp, seq, fl, dati in pacchetti:
    if fl & 0x02 and not fl & 0x10 and dp == 80:
        conn.setdefault((s, sp), t)
ordine = {k: i + 1 for i, k in enumerate(sorted(conn, key=conn.get))}
flussi = {}
for t, s, sp, d, dp, seq, fl, dati in pacchetti:
    if dati: flussi.setdefault((s, sp, d, dp), {}).setdefault(seq, (t, dati))
def flusso(chiave):
    buf, tempi = b"", []
    for seq in sorted(flussi.get(chiave, {})):
        t, dati = flussi[chiave][seq]; tempi.append((len(buf), t)); buf += dati
    return buf, tempi
def intestazioni(buf, i):
    j = buf.find(b"\r\n\r\n", i)
    if j < 0: return None
    righe = buf[i:j].decode("latin-1").split("\r\n")
    h = {}
    for r in righe[1:]:
        if ":" in r: k, v = r.split(":", 1); h[k.strip().lower()] = v.strip()
    return righe[0], h, j + 4
righe = []
for (s, sp), n in ordine.items():
    chiave = next((k for k in flussi if k[0] == s and k[1] == sp), None)
    if chiave is None: continue
    cbuf, ctempi = flusso(chiave)
    sbuf, _ = flusso((chiave[2], chiave[3], s, sp))
    richieste, i = [], 0
    while True:
        inizio = i
        r = intestazioni(cbuf, i)
        if r is None: break
        prima, h, i = r
        t = next((tt for p, tt in reversed(ctempi) if p <= inizio), ctempi[0][1])
        pezzi = prima.split(" ")
        richieste.append((t, pezzi[0], pezzi[1] if len(pezzi) > 1 else "?"))
        i += int(h.get("content-length", "0") or 0)
    i = 0
    codici = []
    for t, metodo, percorso in richieste:
        r = intestazioni(sbuf, i)
        if r is None: codici.append("-"); continue
        prima, h, i = r
        codice = prima.split(" ")[1] if len(prima.split(" ")) > 1 else "?"
        if metodo != "HEAD" and codice not in ("204", "304") and not codice.startswith("1"):
            i += int(h.get("content-length", "0") or 0)
        codici.append(codice)
    for (t, metodo, percorso), codice in zip(richieste, codici):
        righe.append((t, "c%d %s %s %s" % (n, metodo, percorso, codice)))
for t, r in sorted(righe):
    print(r)
' "$1"
}

p_18_1_1() {
    local f=$L/previsione.txt c
    if [[ ! -f $f ]]; then boccia "c'è la previsione" "manca previsione.txt"; return; fi
    pulisci_rete
    _rete_18_1
    _sito18
    cattura_avvia web eth0 "$BASE/http.pcap" tcp port 80
    while IFS= read -r c; do
        ip netns exec cli bash -c "$c" >/dev/null 2>&1
        sleep 0.3
    done < <(_giro18)
    cattura_ferma
    confronta_filo "le connessioni, le richieste e i codici del tuo giro" "$f" "$(filo_http "$BASE/http.pcap")"
    pulisci_rete
}

p_18_1_2() {
    local f=$L/p2.sh righe out
    if [[ ! -f $f ]]; then boccia "p2.sh esiste" "manca $f"; return; fi
    righe=$(grep -cvE '^[[:space:]]*(#|$)' "$f")
    if ((righe != 1)); then boccia "p2.sh contiene una sola riga di comando" "ne contiene $righe"; return; fi
    pulisci_rete
    _rete_18_1
    _sito18
    out=$(cd "$L" && timeout 20 bash "$f" 2>/dev/null </dev/null)
    uguale "p2.sh stampa solo il codice di stato" 200 "$(tr -d '[:space:]' <<<"$out")"
    vero "il sito api.lab ha ricevuto la richiesta del rapporto $RAPPORTO, autenticata e in JSON" \
        grep -Eq "^10\\.$X\\.18\\.20 [0-9]+ GET /rapporti/$RAPPORTO host=api\\.lab(:80)? xff=- auth=si accept=[^ ]*application/json[^ ]* codice=200$" /run/lab-web/sito.log
    pulisci_rete
}

# ---- Lezione 2: proxy e bilanciatori -------------------------------------------------

variante_18_2() {
    ottetto; X=$C
    local -a g=("salute tempo" "percorso salute" "inoltro salute" "percorso tempo" "inoltro tempo" "inoltro percorso")
    caso 6; GUASTI2=${g[$C]}
}

# La rete del bilanciatore: cli - lb - sw (switch) - web1, web2, web3. cli non conosce
# la rete dei server e lb non inoltra pacchetti: si passa solo dal proxy.
_rete_18_2() {
    local n
    nodo cli lb sw web1 web2 web3
    cavo cli eth0 "10.$X.18.20/24" lb front "10.$X.18.1/24"
    ip -n sw link add br0 type bridge
    ip -n sw link set dev br0 up
    cavo sw plb - lb back "10.$X.80.1/24"
    ip -n sw link set dev plb master br0
    for n in 1 2 3; do
        cavo sw "p$n" - "web$n" eth0 "10.$X.80.1$n/24"
        ip -n sw link set dev "p$n" master br0
    done
    mkdir -p /etc/netns/cli /run/lab-lb
    printf '127.0.0.1 localhost\n10.%s.18.1 www.lab\n' "$X" >/etc/netns/cli/hosts
}

# _certificati18: la CA del kit e un certificato per www.lab per ogni server (con il
# nome del server nell'organizzazione) e per lb, in /run/lab-web/tls
_certificati18() {
    local d=/run/lab-web/tls n
    [[ -f $d/lb.pem ]] && return 0
    mkdir -p "$d"
    _ca "$d" radice
    for n in web1 web2 web3 lb; do
        openssl req -new -newkey ec -pkeyopt ec_paramgen_curve:P-256 -nodes -keyout "$d/$n.key" -out "$d/$n.csr" \
            -subj "/O=$n/CN=www.lab" >/dev/null 2>&1
        printf '%s\n' "basicConstraints=critical,CA:FALSE" "keyUsage=critical,digitalSignature" \
            "extendedKeyUsage=serverAuth" "subjectAltName=DNS:www.lab" >"$d/$n.ext"
        openssl x509 -req -in "$d/$n.csr" -CA "$d/radice.crt" -CAkey "$d/radice.key" -CAcreateserial \
            -out "$d/$n.crt" -days 90 -extfile "$d/$n.ext" >/dev/null 2>&1
    done
    cat "$d/lb.crt" "$d/lb.key" >"$d/lb.pem"
}

# _servizi18 accendi [NOME...] | ferma NOME | malato NOME | guarisci NOME
_servizi18() {
    local cosa=${1:-accendi} n
    shift
    case $cosa in
        accendi)
            local -a nomi=("$@")
            ((${#nomi[@]})) || nomi=(web1 web2 web3)
            _certificati18
            for n in "${nomi[@]}"; do
                _web18 "$n" "$([[ $n == web3 ]] && echo api || echo dietro)" "$n" 8080
                _web18 "$n" dietro "$n" 8443 "/run/lab-web/tls/$n.crt" "/run/lab-web/tls/$n.key"
            done
            for n in "${nomi[@]}"; do _attendi_porta "$n" 8080; _attendi_porta "$n" 8443; done ;;
        ferma) for n in $(ip netns pids "$1" 2>/dev/null); do kill "$n" 2>/dev/null; done ;;
        malato) touch "/run/lab-web/$1.malato" ;;
        guarisci) rm -f "/run/lab-web/$1.malato" ;;
    esac
    return 0
}

# Lo script dei server, per lo studente e per il suo pN.sh
_script_servizi18() {
    cat >dati/servizi.sh <<EOF
#!/usr/bin/env bash
# I tre server del kit dietro il bilanciatore (porte 8080 in chiaro e 8443 con TLS).
# Non sono la tua parte.   bash dati/servizi.sh accendi        li accende tutti e tre
#   bash dati/servizi.sh ferma web2      spegne web2       bash dati/servizi.sh accendi web2
#   bash dati/servizi.sh malato web1     /salute di web1 risponde 503 (il resto funziona)
#   bash dati/servizi.sh guarisci web1
. "$RADICE/lib/comune.sh"
for f in "$RADICE"/moduli/m[0-9][0-9].sh; do . "\$f"; done
X=$X
_servizi18 "\$@"
EOF
    chmod +x dati/servizi.sh
    cp /run/lab-web/tls/radice.crt dati/ca.crt
}

# Il bilanciatore delle Previsioni: strato 7, i tre server a turno, controllo TCP
_cfg18_prova() {
    local x=10.$X
    cat <<EOF
global
    stats socket /run/lab-lb/lb.sock mode 600 level admin

defaults
    mode http
    timeout connect 2s
    timeout client 10s
    timeout server 5s

frontend sito
    bind $x.18.1:80
    default_backend tutti

backend tutti
    balance roundrobin
    server web1 $x.80.11:8080 check inter 1s fall 2 rise 2
    server web2 $x.80.12:8080 check inter 1s fall 2 rise 2
    server web3 $x.80.13:8080 check inter 1s fall 2 rise 2
EOF
}

# La configurazione documentata del bilanciatore di strato 7 (problema 3, e la base
# della lezione 3), con i guasti dati
_cfg18() { # [GUASTI]
    local gu=${1:-} x=10.$X chk=/salute ts=5s acl="path_beg /api/" fwd="    option forwardfor"
    [[ $gu == *salute* ]] && chk=/health
    [[ $gu == *tempo* ]] && ts=1s
    [[ $gu == *percorso* ]] && acl="path /api/"
    [[ $gu == *inoltro* ]] && fwd=""
    cat <<EOF
global
    stats socket /run/lab-lb/lb.sock mode 600 level admin

defaults
    mode http
    timeout connect 2s
    timeout client 10s
    timeout server $ts
$fwd

frontend sito
    bind $x.18.1:80
    acl api $acl
    use_backend api if api
    default_backend web

backend web
    balance roundrobin
    cookie SERVER insert indirect nocache
    option httpchk GET $chk
    http-check expect status 200
    server web1 $x.80.11:8080 check inter 1s fall 2 rise 2 cookie w1
    server web2 $x.80.12:8080 check inter 1s fall 2 rise 2 cookie w2

backend api
    option httpchk GET $chk
    http-check expect status 200
    server web3 $x.80.13:8080 check inter 1s fall 2 rise 2
EOF
}

_haproxy_acceso18() {
    local p
    for p in $(ip netns pids lb 2>/dev/null); do
        [[ $(cat "/proc/$p/comm" 2>/dev/null) == haproxy ]] && return 0
    done
    return 1
}

# _haproxy18 FILE: accende HAProxy in lb con quella configurazione
_haproxy18() {
    mkdir -p /run/lab-lb
    ip netns exec lb haproxy -f "$1" -D -p /run/lab-lb/haproxy.pid </dev/null >/dev/null 2>&1
    sleep 2.5
}

prepara_18_2() {
    serve haproxy haproxy
    serve socat socat
    pulisci_rete
    _certificati18
    _script_servizi18
    variante "Le reti cominciano con 10.$X: cli 10.$X.18.20, lb 10.$X.18.1 (davanti) e 10.$X.80.1 (dietro)," \
        "web1, web2 e web3 10.$X.80.11, .12 e .13. In cli il nome www.lab porta a lb." \
        "Previsioni: la loro rete si accende con  sudo ./prepara.sh 18 2 --seme $VSEME --prova" \
        "Problema 3: la rete del guasto si accende con  sudo ./prepara.sh 18 2 --seme $VSEME --guasto"
    case ${PREPARA_OPZ:-} in
        --prova|--guasto)
            _rete_18_2
            _servizi18 accendi
            if [[ $PREPARA_OPZ == --prova ]]; then _cfg18_prova >/run/lab-lb/haproxy.cfg; else _cfg18 "$GUASTI2" >/run/lab-lb/haproxy.cfg; fi
            _haproxy18 /run/lab-lb/haproxy.cfg
            [[ $PREPARA_OPZ == --guasto ]] && _alias_lab cli lb sw web1 web2 web3
            leggimi "Rete accesa: cli - lb - sw - web1, web2, web3, con HAProxy in lb (configurazione in /run/lab-lb/haproxy.cfg)." ;;
    esac
}

# _chi18 [OPZIONI DI CURL...] URL: il server che ha risposto (la prima riga del corpo), o niente
_chi18() { ip netns exec cli curl -s -m 5 --noproxy '*' "$@" 2>/dev/null | head -n 1; }

# _tls_chi18: una richiesta HTTPS a www.lab sulla porta 443 di lb, fatta con openssl:
# «CERTIFICATO CORPO», cioè l'organizzazione del certificato ricevuto e chi ha risposto
_tls_chi18() {
    local o
    o=$(printf 'GET / HTTP/1.1\r\nHost: www.lab\r\nConnection: close\r\n\r\n' |
        ip netns exec cli timeout 5 openssl s_client -connect "10.$X.18.1:443" -servername www.lab \
            -CAfile /run/lab-web/tls/radice.crt -verify_return_error -brief -ign_eof 2>&1)
    # OpenSSL 3.0 stampa «O = web1, CN = …», dalla 3.2 «O=web1, CN=…»
    printf '%s %s\n' "$(sed -n 's/^Peer certificate: O *= *\([a-z0-9]*\),.*/\1/p' <<<"$o" | head -n 1)" \
        "$(grep -E '^web[123]$' <<<"$o" | tail -n 1)"
}

# _conta18 RISPOSTE...: «web1=N web2=N web3=N altro=N»
_conta18() {
    local r a=0 b=0 c=0 z=0
    for r in "$@"; do
        case $r in web1) a=$((a + 1)) ;; web2) b=$((b + 1)) ;; web3) c=$((c + 1)) ;; *) z=$((z + 1)) ;; esac
    done
    echo "web1=$a web2=$b web3=$c altro=$z"
}

# I controlli comuni: la rete è quella del disegno e si passa solo dal proxy
_solo_dal_proxy18() {
    local n
    for n in cli lb sw web1 web2 web3; do esiste_ns "$n" || { boccia "il namespace $n esiste" "non c'è"; return 1; }; done
    prova_non_raggiunge cli "10.$X.80.11" "web1 direttamente, senza il proxy"
    uguale "lb non inoltra pacchetti (è un proxy, non un router)" 0 "$(ip netns exec lb sysctl -n net.ipv4.ip_forward)"
    return 0
}

p_18_2_1() {
    lancia 1 || return
    _solo_dal_proxy18 || return
    local -a r=() s=()
    local i t
    for i in 1 2 3 4 5 6 7 8 9; do r+=("$(_tls_chi18)"); done
    for t in "${r[@]}"; do s+=("${t#* }"); done
    vero "nove richieste HTTPS: certificato verificato e risposta di un server" \
        bash -c "[[ \$(printf '%s\n' \"\$@\" | grep -cE '^web[123] web[123]$') == 9 ]]" _ "${r[@]}"
    vero "il certificato è sempre quello del server che risponde: lb non apre il TLS" \
        bash -c "for t in \"\$@\"; do [[ \${t% *} == \"\${t#* }\" ]] || exit 1; done" _ "${r[@]}"
    t=$(_conta18 "${s[@]}")
    vero "le richieste vanno a tutti e tre i server, a turno ($t)" \
        bash -c "[[ '$t' =~ web1=([2-9]).*web2=([2-9]).*web3=([2-9]) ]]"
    _servizi18 ferma web2
    sleep 4
    s=()
    for i in 1 2 3 4 5 6; do t=$(_tls_chi18); s+=("${t#* }"); done
    t=$(_conta18 "${s[@]}")
    vero "con web2 spento rispondono solo web1 e web3, senza errori ($t)" \
        bash -c "[[ '$t' =~ web2=0\ web3=[1-9]\ altro=0 ]] && [[ '$t' =~ web1=[1-9] ]]"
    pulisci_rete
}

# I controlli del bilanciatore di strato 7 (problemi 2 e 3 di questa lezione, 2 della
# lezione 3): con «https» le richieste vanno in HTTPS, verificando il certificato
_controlli_l7_18() { # http|https
    local -a s=() o=()
    local i t base=http://www.lab
    if [[ $1 == https ]]; then
        base=https://www.lab
        o=(--cacert /run/lab-web/tls/radice.crt)
    fi
    for i in 1 2 3 4 5 6 7 8; do s+=("$(_chi18 "${o[@]}" "$base/")"); done
    t=$(_conta18 "${s[@]}")
    vero "la radice va a web1 e web2, a turno ($t)" bash -c "[[ '$t' =~ web1=[2-9]\ web2=[2-9]\ web3=0\ altro=0 ]]"
    s=()
    for i in 1 2 3; do s+=("$(ip netns exec cli curl -s -m 5 "${o[@]}" "$base/api/stato" 2>/dev/null)"); done
    vero "/api/ va solo a web3" bash -c "[[ \$(printf '%s\n' \"\$@\" | grep -c '\"server\": \"web3\"') == 3 ]]" _ "${s[@]}"
    vero "il server vede l'indirizzo vero del client" \
        bash -c "ip netns exec cli curl -s -m 5 ${o[*]} $base/eco | grep -qiE '^x-forwarded-for: 10\\.$X\\.18\\.20\$'"
    _servizi18 malato web1
    sleep 4
    s=()
    for i in 1 2 3 4 5 6; do s+=("$(_chi18 "${o[@]}" "$base/")"); done
    t=$(_conta18 "${s[@]}")
    vero "con /salute di web1 che risponde 503, la radice va solo a web2 ($t)" bash -c "[[ '$t' =~ web1=0\ web2=6 ]]"
    _servizi18 guarisci web1
}

p_18_2_2() {
    lancia 2 || return
    _solo_dal_proxy18 || return
    local -a s=()
    local i t
    ip netns exec cli rm -f /tmp/lab-biscotti
    for i in 1 2 3 4 5; do s+=("$(_chi18 -b /tmp/lab-biscotti -c /tmp/lab-biscotti http://www.lab/)"); done
    ip netns exec cli rm -f /tmp/lab-biscotti
    t=$(_conta18 "${s[@]}")
    vero "con il cookie, cinque richieste vanno allo stesso server ($t)" \
        bash -c "[[ '$t' =~ (web1=5|web2=5) ]]"
    _controlli_l7_18 http
    pulisci_rete
}

p_18_2_3() {
    local c
    c=$(leggi_risposta cause | tr ',' ' ' | tr -s ' ' '\n' | grep -v '^$' | sort | paste -sd' ' -)
    uguale "le due cause" "$(tr ' ' '\n' <<<"$GUASTI2" | sort | paste -sd' ' -)" "$c"
    uguale "riparata sul posto, non rifatta da capo" si "$(_alias_intatti cli lb sw web1 web2 web3)"
    esiste_ns lb || return
    vero "HAProxy è acceso in lb" _haproxy_acceso18
    _controlli_l7_18 http
    vero "/rapporto (due secondi di lavoro) arriva intero" \
        bash -c "ip netns exec cli curl -s -m 8 http://www.lab/rapporto | grep -q '^rapporto pronto da web[12]\$'"
}

# ---- Lezione 3: HTTPS, HTTP/2 e HTTP/3 ------------------------------------------------

variante_18_3() {
    ottetto; X=$C
    caso 2; ALT=$([[ $C == 0 ]] && echo 443 || echo 8443)
    local -a m=(600 3600 7200 86400)
    caso 4; MA=${m[$C]}
    caso 53; LUNGH=$((C + 1200))
    caso 2; FILO=$C
}

# La configurazione del bilanciatore del kit con HTTPS e HTTP/2 (problema 0 e problema 1)
_cfg18_tls() {
    _cfg18 | awk -v x="10.$X" -v alt="$ALT" -v ma="$MA" '
        { print }
        /^    bind .*:80$/ {
            print "    bind " x ".18.1:443 ssl crt /run/lab-web/tls/lb.pem alpn h2,http/1.1"
            print "    http-request redirect scheme https code 301 unless { ssl_fc }"
            print "    http-request set-header X-Forwarded-Proto https"
            printf "    http-response set-header Alt-Svc '\''h3=\":%s\"; ma=%s'\''\n", alt, ma
        }'
}

# I comandi del problema 1, uno per caso: «CASO COMANDO»
_casi18() {
    local c="--cacert dati/ca.crt"
    if [[ $FILO == 0 ]]; then
        printf '%s\n' "uno curl -s --http1.1 --parallel $c https://www.lab/ https://www.lab/eco https://www.lab/salute" \
            "due curl -s --http2 --parallel $c https://www.lab/ https://www.lab/eco https://www.lab/salute" \
            "tre curl -s -L $c http://www.lab/"
    else
        printf '%s\n' "uno curl -s --http2 --parallel $c https://www.lab/ https://www.lab/eco https://www.lab/salute https://www.lab/api/stato" \
            "due curl -s --http1.1 --parallel $c https://www.lab/ https://www.lab/eco" \
            "tre curl -s -L --http1.1 $c http://www.lab/eco"
    fi
}

# filo_conn18 FILE_PCAP: una riga «cN porta=P alpn=ELENCO» per ogni connessione TCP
# verso le porte 80 e 443, con i protocolli che il client offre nel ClientHello (ALPN)
filo_conn18() {
    python3 -c '
import struct, sys
f = open(sys.argv[1], "rb"); f.read(24)
pacchetti = []
while True:
    h = f.read(16)
    if len(h) < 16: break
    ts, tu, il, ol = struct.unpack("<IIII", h); d = f.read(il)
    if len(d) < 34 or d[12:14] != b"\x08\x00": continue
    ip = d[14:]; ihl = (ip[0] & 15) * 4
    if ip[9] != 6: continue
    src = ".".join(map(str, ip[12:16])); dst = ".".join(map(str, ip[16:20]))
    tcp = ip[ihl:]; sp, dp, seq = struct.unpack("!HHI", tcp[:8]); fl = tcp[13]
    pacchetti.append((ts + tu / 1e6, src, sp, dst, dp, seq, fl, tcp[(tcp[12] >> 4) * 4:]))
conn = {}
for t, s, sp, d, dp, seq, fl, dati in pacchetti:
    if fl & 0x02 and not fl & 0x10 and dp in (80, 443):
        conn.setdefault((s, sp, d, dp), t)
def alpn(chiave):
    segs = {}
    for t, s, sp, d, dp, seq, fl, dati in pacchetti:
        if (s, sp, d, dp) == chiave and dati: segs.setdefault(seq, dati)
    b = b"".join(segs[k] for k in sorted(segs))
    if len(b) < 9 or b[0] != 22 or b[5] != 1: return "?"
    i = 9 + 2 + 32
    i += 1 + b[i]
    i += 2 + struct.unpack("!H", b[i:i+2])[0]
    i += 1 + b[i]
    fine = i + 2 + struct.unpack("!H", b[i:i+2])[0]; i += 2
    while i + 4 <= fine and i + 4 <= len(b):
        tipo, lun = struct.unpack("!HH", b[i:i+4]); dato = b[i+4:i+4+lun]; i += 4 + lun
        if tipo == 16:
            nomi, j = [], 2
            while j < len(dato):
                n = dato[j]; nomi.append(dato[j+1:j+1+n].decode()); j += 1 + n
            return ",".join(nomi)
    return "nessuno"
for n, k in enumerate(sorted(conn, key=conn.get), 1):
    print("c%d porta=%d alpn=%s" % (n, k[3], alpn(k) if k[3] == 443 else "-"))
' "$1"
}

# _quic18 FILE: una cattura costruita dal kit, con l'inizio di una connessione QUIC
# fra cli e lb (le intestazioni sono quelle vere; il contenuto cifrato è casuale)
_quic18() {
    python3 -c '
import struct, sys, os
fn, x, porta, lungh = sys.argv[1], sys.argv[2], int(sys.argv[3]), int(sys.argv[4])
def cks(b):
    if len(b) % 2: b += b"\0"
    s = sum(struct.unpack("!%dH" % (len(b) // 2), b)); s = (s >> 16) + (s & 0xffff); s += s >> 16
    return (~s) & 0xffff
def pacchetto(src, dst, sp, dp, dati):
    udp = struct.pack("!HHHH", sp, dp, 8 + len(dati), 0) + dati
    ip = struct.pack("!BBHHHBBH4s4s", 0x45, 0, 20 + len(udp), 1, 0x4000, 64, 17, 0,
                     bytes(map(int, src.split("."))), bytes(map(int, dst.split("."))))
    ip = ip[:10] + struct.pack("!H", cks(ip)) + ip[12:]
    return b"\x02\x00\x5e\x00\x00\x14" + b"\x02\x00\x5e\x00\x00\x01" + b"\x08\x00" + ip + udp
def lungo(tipo, dcid, scid, totale):
    corpo = totale - (1 + 4 + 1 + len(dcid) + 1 + len(scid) + (1 if tipo == 0 else 0) + 2)
    h = bytes([0xc3 | (tipo << 4)]) + struct.pack("!I", 1) + bytes([len(dcid)]) + dcid + bytes([len(scid)]) + scid
    if tipo == 0: h += b"\x00"
    return h + struct.pack("!H", 0x4000 | corpo) + os.urandom(corpo)
c, s = "10.%s.18.20" % x, "10.%s.18.1" % x
dc, sc, ss = os.urandom(8), os.urandom(8), os.urandom(8)
pp = [(0.000, pacchetto(c, s, 50123, porta, lungo(0, dc, sc, lungh))),
      (0.004, pacchetto(s, c, porta, 50123, lungo(0, sc, ss, 1200))),
      (0.009, pacchetto(c, s, 50123, porta, bytes([0x43]) + ss + os.urandom(40))),
      (0.013, pacchetto(s, c, porta, 50123, bytes([0x41]) + sc + os.urandom(380)))]
f = open(fn, "wb"); f.write(struct.pack("<IHHiIII", 0xa1b2c3d4, 2, 4, 0, 0, 65535, 1))
for t, p in pp:
    f.write(struct.pack("<IIII", 1766300000, int(t * 1e6), len(p), len(p)) + p)
' "$1" "$X" "$ALT" "$LUNGH"
}

prepara_18_3() {
    serve haproxy haproxy
    pulisci_rete
    _certificati18
    _script_servizi18
    _quic18 dati/quic.pcap
    variante "Le reti cominciano con 10.$X, come nella lezione 2." \
        "Previsioni: la loro rete si accende con  sudo ./prepara.sh 18 3 --seme $VSEME --prova" \
        "I comandi del problema 1 sono in dati/casi.txt. Il certificato e la chiave di lb per il problema 2 sono in dati/lb.pem."
    _casi18 >dati/casi.txt
    cp /run/lab-web/tls/lb.pem dati/lb.pem
    chmod 600 dati/lb.pem
    if [[ ${PREPARA_OPZ:-} == --prova ]]; then
        _rete_18_2
        _servizi18 accendi
        _cfg18_tls >/run/lab-lb/haproxy.cfg
        _haproxy18 /run/lab-lb/haproxy.cfg
        leggimi "Rete accesa: cli - lb - sw - web1, web2, web3, con HAProxy in lb su HTTP e HTTPS (configurazione in /run/lab-lb/haproxy.cfg)."
    fi
}

p_18_3_1() {
    local f=$L/previsione.txt nome cmd visto=""
    if [[ ! -f $f ]]; then boccia "c'è la previsione" "manca previsione.txt"; return; fi
    pulisci_rete
    _rete_18_2
    _servizi18 accendi
    _cfg18_tls >/run/lab-lb/haproxy.cfg
    _haproxy18 /run/lab-lb/haproxy.cfg
    mkdir -p "$BASE/dati" && cp /run/lab-web/tls/radice.crt "$BASE/dati/ca.crt"
    while read -r nome cmd; do
        cattura_avvia lb front "$BASE/c-$nome.pcap" tcp port 80 or tcp port 443
        (cd "$BASE" && ip netns exec cli bash -c "$cmd" >/dev/null 2>&1)
        cattura_ferma
        visto+=$(filo_conn18 "$BASE/c-$nome.pcap" | sed "s/^/$nome /")$'\n'
    done < <(_casi18)
    confronta_filo "le connessioni dei tre casi, con i protocolli offerti" "$f" "${visto%$'\n'}"
    pulisci_rete
}

p_18_3_2() {
    lancia 2 || return
    _solo_dal_proxy18 || return
    local ca=/run/lab-web/tls/radice.crt t
    uguale "in HTTPS si parla HTTP/2, se il client lo offre" 2 \
        "$(ip netns exec cli curl -s -m 5 -o /dev/null -w '%{http_version}' --cacert "$ca" https://www.lab/ 2>/dev/null)"
    uguale "e HTTP/1.1 a chi offre solo quello" 1.1 \
        "$(ip netns exec cli curl -s -m 5 -o /dev/null -w '%{http_version}' --http1.1 --cacert "$ca" https://www.lab/ 2>/dev/null)"
    t=$(_tls_chi18)
    uguale "il certificato che il client riceve è quello di lb" lb "${t% *}"
    t=$(ip netns exec cli curl -s -m 5 -o /dev/null -w '%{http_code} %{redirect_url}' http://www.lab/eco 2>/dev/null)
    vero "http:// rimanda alla stessa pagina in https:// con un rinvio permanente ($t)" \
        bash -c "[[ '$t' =~ ^(301|308)\ https://www\.lab/eco$ ]]"
    vero "il server sa che il client ha usato HTTPS" \
        bash -c "ip netns exec cli curl -s -m 5 --cacert $ca https://www.lab/eco | grep -qiE '^x-forwarded-proto: https\$'"
    _controlli_l7_18 https
    pulisci_rete
}

p_18_3_3() {
    risposta_h trasporto 571e437548ffbac2
    risposta porta "$ALT"
    risposta secondi_di_validita "$MA"
    risposta byte_del_primo_datagramma "$LUNGH"
    risposta_h byte_minimi_del_primo_datagramma 15197cf7214b58e6
    risposta_h nome_alpn 97fb5f8538b89f6c
    risposta_h ripiego 00645195b9327227
}
