# shellcheck shell=bash
# shellcheck disable=SC2034,SC2154,SC2153  # variabili condivise con prepara.sh e verifica.sh
# Modulo 23 — Automazione. Lezione 1: socket e Scapy (un server a righe in Python, una
# scansione ARP). Lezione 2: un'API REST (un controller finto del kit). Lezione 3:
# Ansible sulle due VM del lab. Il codice Python del kit gira con Python 3.9 (Rocky 9).

VIVE_23_1=""
VIVE_23_2=""
VIVE_23_3=""

# ---- Lezione 1: socket e Scapy ----------------------------------------------------

variante_23_1() {
    ottetto; X=$C
    caso 50000; PORTA=$((C + 10000))
    # la LAN del problema 2: da 4 a 6 macchine, con indirizzi sparsi
    caso 3; NH=$((C + 4))
    HOST=()
    local n
    while ((${#HOST[@]} < NH)); do
        caso 250; n=$((C + 2))
        [[ " ${HOST[*]} " == *" $n "* || $n == 1 ]] || HOST+=("$n")
    done
}

_rete23() {
    nodo cli srv
    cavo cli eth0 "10.$X.23.20/24" srv eth0 "10.$X.23.10/24"
}

# La LAN del problema 2: cli e le macchine della variante su uno switch
_lan23() {
    local n i=0
    nodo sw cli
    ip -n sw link add br0 type bridge
    ip -n sw link set dev br0 up
    cavo sw p-cli - cli lan "10.$X.24.1/24"
    ip -n sw link set dev p-cli master br0
    for n in "${HOST[@]}"; do
        i=$((i + 1))
        nodo "h$i"
        cavo sw "p-h$i" - "h$i" eth0 "10.$X.24.$n/24"
        ip -n sw link set dev "p-h$i" master br0
        ip -n "h$i" link set dev eth0 address "$(mac_da "$X" 24 "$n")"
    done
}

prepara_23_1() {
    serve python3 python3
    serve scapy python3-scapy
    pulisci_rete
    variante "Problema 1: il tuo server ascolta sulla porta $PORTA di srv (10.$X.23.10); cli è 10.$X.23.20." \
        "Problema 2: la LAN è 10.$X.24.0/24; cli ci sta con l'interfaccia lan (10.$X.24.1)." \
        "Previsioni: la loro rete si accende con  sudo ./prepara.sh 23 1 --seme $VSEME --prova"
    if [[ ${PREPARA_OPZ:-} == --prova ]]; then
        _rete23
        leggimi "Rete delle Previsioni accesa: cli (10.$X.23.20) e srv (10.$X.23.10)."
    fi
}

# _parla23 RIGHE...: si collega al server di srv da cli, manda le righe e stampa le
# risposte, una per riga; «(chiusa)» se il server chiude la connessione
_parla23() {
    ip netns exec cli python3 -c '
import socket, sys
s = socket.create_connection((sys.argv[1], int(sys.argv[2])), 3); s.settimeout(3)
f = s.makefile("rwb")
for r in sys.argv[3:]:
    f.write(r.encode() + b"\n"); f.flush()
    try:
        risposta = f.readline()
    except OSError:
        print("(nessuna risposta)"); break
    if not risposta:
        print("(chiusa)"); break
    print(risposta.decode().rstrip("\r\n"))
' "10.$X.23.10" "$PORTA" "$@" 2>/dev/null
}

p_23_1_1() {
    local f=$L/p1.py o pid
    [[ -f $f ]] || { boccia "p1.py esiste" "manca $f"; return; }
    pulisci_rete
    _rete23
    cp "$f" "$BASE/p1.py"
    ip netns exec srv setsid python3 "$BASE/p1.py" "$PORTA" </dev/null >"$BASE/p1.out" 2>&1 &
    pid=$!
    if ! _attendi_porta srv "$PORTA"; then
        boccia "il server ascolta sulla porta $PORTA" "non ascolta entro 5 secondi" "--- uscita ---" "$(tail -n 5 "$BASE/p1.out")"
        pulisci_rete; return
    fi
    passa "il server ascolta sulla porta $PORTA"
    uguale "PING, SOMMA, un comando sbagliato, una somma sbagliata, ESCI" \
        "PONG|42|ERRORE|ERRORE|(chiusa)" "$(_parla23 PING "SOMMA 2 40" BOH "SOMMA 2 x" ESCI | paste -sd'|' -)"
    o=$(_parla23 ORA)
    vero "ORA risponde con l'ora UTC, nella forma 2026-12-20T09:30:00Z ($o)" python3 -c '
import datetime, sys
t = datetime.datetime.strptime(sys.argv[1], "%Y-%m-%dT%H:%M:%SZ").replace(tzinfo=datetime.timezone.utc)
sys.exit(0 if abs((datetime.datetime.now(datetime.timezone.utc) - t).total_seconds()) < 5 else 1)' "$o"
    # un cliente fermo non deve bloccare gli altri
    ip netns exec cli python3 -c '
import socket, sys, time
s = socket.create_connection((sys.argv[1], int(sys.argv[2])), 3); time.sleep(6)' "10.$X.23.10" "$PORTA" 2>/dev/null &
    sleep 0.5
    uguale "mentre un altro cliente è collegato e non dice niente, PING risponde" PONG "$(_parla23 PING)"
    # un cliente che se ne va senza salutare non deve far cadere il server
    ip netns exec cli python3 -c '
import socket, sys
s = socket.create_connection((sys.argv[1], int(sys.argv[2])), 3); s.sendall(b"SOMM"); s.close()' "10.$X.23.10" "$PORTA" 2>/dev/null
    sleep 0.3
    uguale "dopo un cliente che chiude a metà riga, il server risponde ancora" "PONG|7" "$(_parla23 PING "SOMMA -3 10" | paste -sd'|' -)"
    vero "il processo del server è ancora vivo" kill -0 "$pid"
    pulisci_rete
}

p_23_1_2() {
    local f=$L/p2.py o atteso n i=0
    [[ -f $f ]] || { boccia "p2.py esiste" "manca $f"; return; }
    pulisci_rete
    _lan23
    atteso=$(for n in "${HOST[@]}"; do echo "10.$X.24.$n $(mac_da "$X" 24 "$n")"; done | sort -t. -k4,4n)
    o=$(cd "$L" && ip netns exec cli timeout 60 python3 "$f" "10.$X.24.0/24" 2>"$BASE/p2.err")
    o=$(tr '[:upper:]' '[:lower:]' <<<"$o" | sed 's/[[:space:]]\{1,\}/ /g; s/^ //; s/ $//' | grep -v '^$')
    uguale "le macchine vive della LAN, con il loro indirizzo fisico, in ordine di indirizzo" "$atteso" "$o"
    pulisci_rete
}

# ---- Lezione 2: un'API REST -----------------------------------------------------------

variante_23_2() {
    ottetto; X=$C
    local -a u=(automa rete ops) w=(pioppo quercia acero)
    caso 3; UTENTEAPI=${u[$C]}
    caso 3; PAROLA=${w[$C]}
    caso 90; PAROLA+=$((C + 10))
    caso 9; NI=$((C + 21))
    caso 200; DEST="172.$((C % 16 + 16)).$((C % 7 * 10)).0/24"
    caso 40; VIA="10.$X.26.$((C + 2))"
    caso 40; VIA2="10.$X.26.$((C + 50))"
    caso 100000; SEMEAPI=$C
}

# Il controller finto: un'API REST in Python, in ctrl (10.X.25.10, porta 8080). Le
# interfacce nascono dalla variante. Ogni richiesta finisce nel registro
# /run/lab-api/registro.log come «METODO PERCORSO CODICE», scritta prima della risposta.
# Più di 5 richieste al secondo con lo stesso token: 429 con Retry-After. Se esiste
# /run/lab-api/carico (durante le prove del correttore) il controller è «carico»:
# risponde 429 anche a ogni quarta richiesta di ogni token.
IFS= read -r -d '' _PY_API23 <<'PYEOF'
import http.server, socketserver, json, sys, random, ipaddress, os, secrets, threading, time, collections
utente, parola, ni, seme, x = sys.argv[1], sys.argv[2], int(sys.argv[3]), int(sys.argv[4]), sys.argv[5]
REG, CARICO = "/run/lab-api/registro.log", "/run/lab-api/carico"
r = random.Random(seme)
nomi = ["utente %d" % k for k in range(1, 31)] + ["server", "stampante"]
interfacce = [{"nome": "porta%d" % i, "descrizione": r.choice(nomi), "stato": "su", "velocita": 1000} for i in range(1, ni + 1)]
giu = r.sample(range(ni), 7)
for k in giu: interfacce[k]["stato"] = "giu"
for k in giu[:2]: interfacce[k]["descrizione"] = "riserva"
rotte = [{"id": 1, "destinazione": "0.0.0.0/0", "via": "10.%s.26.1" % x}, {"id": 2, "destinazione": "10.%s.30.0/24" % x, "via": "10.%s.26.200" % x}]
prossimo = [3]
token = set()
chiave = threading.Lock()
scrivi = threading.Lock()
recenti = collections.defaultdict(collections.deque)
quante = collections.Counter()
def registra(m, p, c):
    with scrivi, open(REG, "a") as f: f.write("%s %s %d\n" % (m, p, c))
class H(http.server.BaseHTTPRequestHandler):
    protocol_version = "HTTP/1.1"
    def version_string(self): return "controller-lab/1.0"
    def log_message(self, *a): pass
    def manda(self, codice, corpo=None, extra=()):
        b = b"" if corpo is None else (json.dumps(corpo, ensure_ascii=False) + "\n").encode()
        registra(self.command, self.path, codice)
        self.send_response(codice)
        for k, v in extra: self.send_header(k, v)
        if b: self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(b)))
        self.end_headers()
        if b: self.wfile.write(b)
    def corpo(self):
        n = int(self.headers.get("Content-Length", "0") or "0")
        d = self.rfile.read(n) if n else b""
        return json.loads(d) if d else {}
    def gestisci(self):
        p = self.path.split("?")[0].rstrip("/")
        q = dict(kv.split("=", 1) for kv in self.path.split("?", 1)[1].split("&") if "=" in kv) if "?" in self.path else {}
        try:
            corpo = self.corpo() if self.command in ("POST", "PATCH", "PUT") else {}
            if not isinstance(corpo, dict): raise ValueError
        except ValueError:
            return self.manda(400, {"errore": "il corpo non è un oggetto JSON"})
        if p == "/api/v1/sessione":
            if self.command != "POST": return self.manda(405, {"errore": "si usa POST"}, [("Allow", "POST")])
            if corpo.get("utente") == utente and corpo.get("parola") == parola:
                t = secrets.token_hex(16); token.add(t)
                return self.manda(200, {"token": t})
            return self.manda(401, {"errore": "utente o parola sbagliati"})
        if not p.startswith("/api/v1/"): return self.manda(404, {"errore": "non c'è"})
        a = self.headers.get("Authorization", "")
        t = a[7:] if a.startswith("Bearer ") else ""
        if t not in token: return self.manda(401, {"errore": "manca il token, o non vale"}, [("WWW-Authenticate", "Bearer")])
        with chiave:
            ora = time.monotonic(); v = recenti[t]
            while v and ora - v[0] >= 0.95: v.popleft()
            v.append(ora); quante[t] += 1
            troppe = len(v) > 5 or (os.path.exists(CARICO) and quante[t] % 4 == 0)
        if troppe: return self.manda(429, {"errore": "troppe richieste: aspetta e riprova"}, [("Retry-After", "1")])
        with chiave:
            if p == "/api/v1/interfacce":
                if self.command != "GET": return self.manda(405, {"errore": "si usa GET"}, [("Allow", "GET")])
                try: pag = int(q.get("pagina", "1"))
                except ValueError: return self.manda(422, {"errore": "pagina non valida"})
                tot = (len(interfacce) + 9) // 10
                if not 1 <= pag <= tot: return self.manda(404, {"errore": "la pagina non c'è"})
                return self.manda(200, {"elementi": interfacce[(pag - 1) * 10:pag * 10], "pagina": pag, "pagine": tot,
                                        "successiva": "/api/v1/interfacce?pagina=%d" % (pag + 1) if pag < tot else None})
            if p.startswith("/api/v1/interfacce/"):
                nome = p.rsplit("/", 1)[1]
                i = next((k for k in interfacce if k["nome"] == nome), None)
                if i is None: return self.manda(404, {"errore": "interfaccia sconosciuta"})
                if self.command == "GET": return self.manda(200, i)
                if self.command == "PATCH":
                    if set(corpo) - {"stato", "descrizione"}: return self.manda(422, {"errore": "si cambiano solo stato e descrizione"})
                    if "stato" in corpo and corpo["stato"] not in ("su", "giu"): return self.manda(422, {"errore": "stato: su oppure giu"})
                    i.update(corpo); return self.manda(200, i)
                return self.manda(405, {"errore": "metodo non ammesso"}, [("Allow", "GET, PATCH")])
            if p == "/api/v1/rotte":
                if self.command == "GET": return self.manda(200, rotte)
                if self.command == "POST":
                    try:
                        d = str(ipaddress.ip_network(str(corpo.get("destinazione", "")))); w = str(ipaddress.ip_address(str(corpo.get("via", ""))))
                    except ValueError:
                        return self.manda(422, {"errore": "destinazione o via non valide"})
                    if any(k["destinazione"] == d for k in rotte): return self.manda(409, {"errore": "c'è già una rotta per " + d})
                    nuova = {"id": prossimo[0], "destinazione": d, "via": w}; prossimo[0] += 1; rotte.append(nuova)
                    return self.manda(201, nuova, [("Location", "/api/v1/rotte/%d" % nuova["id"])])
                return self.manda(405, {"errore": "metodo non ammesso"}, [("Allow", "GET, POST")])
            if p.startswith("/api/v1/rotte/"):
                try: n = int(p.rsplit("/", 1)[1])
                except ValueError: return self.manda(404, {"errore": "rotta sconosciuta"})
                k = next((k for k in rotte if k["id"] == n), None)
                if k is None: return self.manda(404, {"errore": "rotta sconosciuta"})
                if self.command == "GET": return self.manda(200, k)
                if self.command == "DELETE": rotte.remove(k); return self.manda(204)
                return self.manda(405, {"errore": "metodo non ammesso"}, [("Allow", "GET, DELETE")])
        return self.manda(404, {"errore": "non c'è"})
    do_GET = do_POST = do_PATCH = do_PUT = do_DELETE = gestisci
class S(socketserver.ThreadingMixIn, http.server.HTTPServer):
    allow_reuse_address = True; daemon_threads = True
S(("0.0.0.0", 8080), H).serve_forever()
PYEOF

_rete23b() {
    nodo cli ctrl
    cavo cli eth0 "10.$X.25.20/24" ctrl eth0 "10.$X.25.10/24"
    mkdir -p /run/lab-api
    rm -f /run/lab-api/carico
    : >/run/lab-api/registro.log
    ip netns exec ctrl setsid python3 -c "$_PY_API23" "$UTENTEAPI" "$PAROLA" "$NI" "$SEMEAPI" "$X" </dev/null >/dev/null 2>&1 &
    _attendi_porta ctrl 8080
}

# _credenziali23 FILE [PAROLA]: il file delle credenziali, solo per il proprietario
_credenziali23() {
    printf '{"url": "http://10.%s.25.10:8080/api/v1", "utente": "%s", "parola": "%s"}\n' "$X" "$UTENTEAPI" "${2:-$PAROLA}" >"$1"
    chmod 600 "$1"
}

prepara_23_2() {
    serve python3 python3
    serve curl curl
    pulisci_rete
    _credenziali23 dati/credenziali.json
    variante "L'API è su http://10.$X.25.10:8080/api/v1 (il namespace ctrl); curl e i tuoi programmi girano in cli (10.$X.25.20)." \
        "L'indirizzo dell'API, l'utente e la parola d'ordine sono in dati/credenziali.json." \
        "Problema 2: la rotta che il dispositivo deve avere è $DEST via $VIA."
    _rete23b
    leggimi "Rete accesa: cli e ctrl, con l'API del controller finto sulla porta 8080 di ctrl." \
        "Il registro delle richieste che arrivano all'API: /run/lab-api/registro.log (sudo cat)."
}

# _api23 METODO PERCORSO [CORPO]: una richiesta del correttore all'API, con un token suo;
# stampa il corpo della risposta
_api23() {
    ip netns exec cli python3 -c '
import json, sys, urllib.request, urllib.error
b = "http://%s:8080" % sys.argv[1]
def chiedi(m, p, d=None, t=None):
    h = {"Content-Type": "application/json"}
    if t: h["Authorization"] = "Bearer " + t
    r = urllib.request.Request(b + p, method=m, data=None if d is None else json.dumps(d).encode(), headers=h)
    try:
        with urllib.request.urlopen(r, timeout=5) as k: return k.read().decode()
    except urllib.error.HTTPError as e: return e.read().decode()
t = json.loads(chiedi("POST", "/api/v1/sessione", {"utente": sys.argv[2], "parola": sys.argv[3]}))["token"]
print(chiedi(sys.argv[4], sys.argv[5], json.loads(sys.argv[6]) if len(sys.argv) > 6 else None, t))
' "10.$X.25.10" "$UTENTEAPI" "$PAROLA" "$@" 2>/dev/null
}

# Lo stato vero: «NOME STATO DESCRIZIONE» di tutte le interfacce
_interfacce23() {
    local p=1 o
    while :; do
        o=$(_api23 GET "/api/v1/interfacce?pagina=$p")
        python3 -c 'import json, sys; [print(i["nome"], i["stato"], i["descrizione"].replace(" ", "_")) for i in json.loads(sys.argv[1])["elementi"]]' "$o" 2>/dev/null
        python3 -c 'import json, sys; sys.exit(0 if json.loads(sys.argv[1]).get("successiva") else 1)' "$o" 2>/dev/null || break
        p=$((p + 1))
    done
}

# _rotta23 DEST VIA: c'è una rotta sola per DEST, e passa da VIA
_rotta23() {
    _api23 GET /api/v1/rotte | python3 -c '
import json, sys
r = [k for k in json.load(sys.stdin) if k["destinazione"] == sys.argv[1]]
sys.exit(0 if len(r) == 1 and r[0]["via"] == sys.argv[2] else 1)' "$1" "$2" 2>/dev/null
}

# Un collega cambia a mano la rotta di DEST: la toglie e la rimette via VIA2
_sposta_rotta23() {
    local id
    id=$(_api23 GET /api/v1/rotte | python3 -c '
import json, sys
print(next(k["id"] for k in json.load(sys.stdin) if k["destinazione"] == sys.argv[1]))' "$DEST" 2>/dev/null)
    [[ -n $id ]] && _api23 DELETE "/api/v1/rotte/$id" >/dev/null
    _api23 POST /api/v1/rotte "{\"destinazione\": \"$DEST\", \"via\": \"$VIA2\"}" >/dev/null
}

# _riassunto23 USCITA RIACCESE ROTTA: la riga JSON che p2.py stampa
_riassunto23() {
    python3 -c '
import json, sys
try: d = json.loads(sys.argv[1])
except ValueError: sys.exit(1)
if not isinstance(d, dict) or not isinstance(d.get("riaccese"), list): sys.exit(1)
a = sorted(sys.argv[2].split(",")) if sys.argv[2] else []
sys.exit(0 if sorted(d["riaccese"]) == a and d.get("rotta") == sys.argv[3] else 1)' "$1" "$2" "$3"
}

# Le richieste che cambiano qualcosa, nel registro (la sessione non conta)
_cambi23() { grep -E '^(PATCH|POST|PUT|DELETE) ' /run/lab-api/registro.log | grep -vc '^POST /api/v1/sessione '; }

# Dopo ogni 429 la stessa richiesta torna, e prima o poi passa
_riprova23() {
    python3 -c '
import sys
righe = [l.split() for l in open("/run/lab-api/registro.log") if l.strip()]
visti = 0
for i, (m, p, c) in enumerate(righe):
    if c == "429":
        visti += 1
        if not any(m2 == m and p2 == p and c2 != "429" for m2, p2, c2 in righe[i + 1:]): sys.exit(1)
sys.exit(0 if visti else 1)'
}

# _lancia_p2 ARGOMENTI...: p2.py in cli, dalla cartella della lezione, con il controller carico
_lancia_p2() {
    touch /run/lab-api/carico
    (cd "$L" && ip netns exec cli timeout 90 python3 p2.py "$@" 2>>"$BASE/p2.err")
}

p_23_2_1() {
    risposta_h codice_senza_token dcaadad1cfce4377
    risposta_h codice_rotta_doppia 480f5a496560ae42
    risposta_h codice_stato_non_valido 5658b88806a236b6
    risposta_h metodo_per_cambiare_lo_stato a4895eb44afc336f
    risposta_h intestazione_della_nuova_rotta e6eaea18e885e107
    risposta pagine_di_interfacce $(((NI + 9) / 10))
    risposta interfacce_giu 7
}

p_23_2_2() {
    local f=$L/p2.py o att rc
    [[ -f $f ]] || { boccia "p2.py esiste" "manca $f"; return; }
    falso "la parola d'ordine non è scritta in p2.py (la legge da dati/credenziali.json)" grep -qF "$PAROLA" "$f"
    pulisci_rete
    _rete23b
    _credenziali23 "$L/dati/credenziali.json"
    att=$(_interfacce23 | awk '$2 == "giu" && $3 != "riserva" { print $1 }' | paste -sd, -)
    # 1. la prima volta c'è da fare
    rc=0
    o=$(_lancia_p2 "$DEST" "$VIA") || rc=$?
    # uno script che riprova senza fermarsi mai costerebbe 90 secondi a ogni lancio: basta il primo
    if ((rc == 124)); then boccia "p2.py finisce entro 90 secondi" "il correttore lo ha fermato: nel registro, $(grep -c ' 429$' /run/lab-api/registro.log) risposte 429"; pulisci_rete; return; fi
    vero "la prima volta p2.py stampa le interfacce che ha riacceso e «aggiunta»" _riassunto23 "$o" "$att" aggiunta
    uguale "dopo, nessuna interfaccia è giù, tranne quelle di riserva" 0 "$(_interfacce23 | awk '$2 == "giu" && $3 != "riserva"' | wc -l)"
    uguale "le due interfacce di riserva sono ancora giù" 2 "$(_interfacce23 | awk '$2 == "giu" && $3 == "riserva"' | wc -l)"
    vero "il dispositivo ha la rotta $DEST via $VIA" _rotta23 "$DEST" "$VIA"
    vero "dopo ogni 429 p2.py ha aspettato e rifatto la stessa richiesta" _riprova23
    # 2. la seconda volta non c'è niente da fare
    : >/run/lab-api/registro.log
    o=$(_lancia_p2 "$DEST" "$VIA")
    vero "la seconda volta stampa nessuna interfaccia riaccesa e «presente»" _riassunto23 "$o" "" presente
    uguale "la seconda volta non manda richieste che cambiano qualcosa (PATCH, POST, PUT, DELETE; la sessione non conta)" 0 "$(_cambi23)"
    # 3. un collega ha cambiato la rotta a mano
    _sposta_rotta23
    o=$(_lancia_p2 "$DEST" "$VIA")
    vero "se la rotta passa da un'altra parte, p2.py la rimette e stampa «sostituita»" _riassunto23 "$o" "" sostituita
    vero "dopo, per $DEST c'è una rotta sola, via $VIA" _rotta23 "$DEST" "$VIA"
    # 4. credenziali sbagliate
    _credenziali23 "$L/dati/credenziali.json" "sbagliata$RANDOM"
    : >/run/lab-api/registro.log
    rc=0
    _lancia_p2 "$DEST" "$VIA" >/dev/null || rc=$?
    uguale "con una parola d'ordine sbagliata esce con 2" 2 "$rc"
    uguale "con una parola d'ordine sbagliata non chiede altro all'API, oltre alla sessione" 0 \
        "$(grep -vc '^POST /api/v1/sessione ' /run/lab-api/registro.log)"
    _credenziali23 "$L/dati/credenziali.json"
    if [[ -n ${SUDO_USER:-} ]]; then chown "$SUDO_USER": "$L/dati/credenziali.json"; fi
    pulisci_rete
}

# ---- Lezione 3: Ansible sulle due VM ------------------------------------------------
# Si prepara e si corregge su reti: Ansible e il correttore entrano in reti-b con ssh,
# come l'utente del lab, con la sua chiave. Usa macchina(), come_utente(),
# zona_permanente() del modulo 08 e scheda57() del modulo 09.

variante_23_3() {
    caso 4; GUASTO3=$C   # 0 variabile, 1 gruppo, 2 gestore, 3 condizione
}

_m23ssh() { come_utente ssh -o BatchMode=yes -o ConnectTimeout=5 "$UTENTE@$RETI_B" "$@"; }

# _su23 MACCHINA COMANDI: i comandi, come root, su reti (qui) o su reti-b (ssh e sudo)
_su23() {
    local m=$1 c
    shift
    c="$(declare -f scheda57 zona_permanente); $*"
    if [[ $m == reti ]]; then bash -c "$c"; else _m23ssh "sudo -n bash -c $(printf '%q' "$c")"; fi
}

_qui23() {
    [[ $(macchina) == reti ]] && return 0
    boccia "si lancia su reti" "la lezione 23.3 si corregge su reti: da lì il correttore controlla anche reti-b, con ssh"
    return 1
}

_accesso23() {
    if _m23ssh 'sudo -n true' >/dev/null 2>&1; then
        passa "da reti, $UTENTE entra in reti-b con la chiave e usa sudo senza parola d'ordine"
        return 0
    fi
    boccia "da reti, $UTENTE entra in reti-b con la chiave e usa sudo senza parola d'ordine" \
        "ssh $UTENTE@$RETI_B non entra senza parola d'ordine: rifai «Prima di cominciare» della lezione"
    return 1
}

# _gioca23 CARTELLA PLAYBOOK INVENTARIO: un giro di ansible-playbook, come l'utente
_gioca23() {
    # il correttore gira con LC_ALL=C, ma Ansible si ferma se la lingua non è UTF-8
    (cd "$1" && come_utente env LC_ALL=C.UTF-8 ANSIBLE_NOCOLOR=1 ANSIBLE_FORCE_COLOR=0 timeout 600 ansible-playbook -i "$3" "$2") >"$BASE/gioco.out" 2>&1
}

# _conta23 MACCHINA CAMPO: un numero del riepilogo (PLAY RECAP) dell'ultimo giro
_conta23() {
    awk -v h="$1" -v c="$2" '/^PLAY RECAP/ { r = 1; next }
        r && $1 == h { for (i = 2; i <= NF; i++) if ($i ~ "^" c "=") { sub(/.*=/, "", $i); print $i } }' "$BASE/gioco.out"
}

_giro_ok23() {
    local h ok=1
    for h in reti reti-b; do
        [[ $(_conta23 "$h" failed) == 0 && $(_conta23 "$h" unreachable) == 0 ]] || ok=0
    done
    if ((ok)); then passa "$1"; return 0; fi
    boccia "$1" "--- le ultime righe di ansible-playbook ---" "$(tail -n 15 "$BASE/gioco.out")"
    return 1
}

_campo23() { sed -n "s/^$2=//p" <<<"$1" | head -n 1; }

# Lo stato del profilo lab-vlan70 su una macchina, una riga «chiave=valore» per campo
_vlan23() {
    # shellcheck disable=SC2016  # il codice gira dall'altra parte, con le sue variabili
    _su23 "$1" '
n() { nmcli -g "$1" connection show lab-vlan70 2>/dev/null; }
d=$(n GENERAL.DEVICES)
echo "metodo=$(n ipv4.method)"
echo "indirizzi=$(n ipv4.addresses | tr -d " ")"
echo "gateway=$(n ipv4.gateway)"
echo "automatico=$(n connection.autoconnect)"
echo "stato=$(n GENERAL.STATE)"
echo "s57=$(scheda57)"
[ -n "$d" ] || exit 0
echo "sopra=$(ip -o link show dev "$d" | awk -F": " "{print \$2}" | sed "s/.*@//")"
echo "vid=$(ip -d -o link show dev "$d" | grep -o "802.1Q id [0-9]*" | awk "{print \$NF}")"
echo "vivo=$(ip -o -4 addr show dev "$d" | awk "{print \$4}" | paste -sd, -)"
echo "zona=$(firewall-cmd --get-zone-of-interface="$d" 2>/dev/null)"
echo "zonap=$(zona_permanente "$d")"
'
}

_controlli_vlan23() {
    local m=$1 s n
    [[ $m == reti ]] && n=20 || n=21
    s=$(_vlan23 "$m")
    uguale "$m: il profilo lab-vlan70 è attivo" activated "$(_campo23 "$s" stato)"
    uguale "$m: la VLAN è la 70, sopra la scheda della rete 192.168.57.0/24" "70 $(_campo23 "$s" s57)" \
        "$(_campo23 "$s" vid) $(_campo23 "$s" sopra)"
    uguale "$m: indirizzo statico nel profilo" "manual 192.168.70.$n/24" "$(_campo23 "$s" metodo) $(_campo23 "$s" indirizzi)"
    uguale "$m: nessun gateway" "" "$(_campo23 "$s" gateway)"
    uguale "$m: si attiva da sola all'avvio" yes "$(_campo23 "$s" automatico)"
    uguale "$m: l'indirizzo è applicato adesso" "192.168.70.$n/24" "$(_campo23 "$s" vivo)"
    uguale "$m: la VLAN è nella zona internal di firewalld, adesso e in modo permanente" "internal internal" \
        "$(_campo23 "$s" zona) $(_campo23 "$s" zonap)"
    # shellcheck disable=SC2016
    uguale "$m: reti-v70 e reti-b-v70 si risolvono negli indirizzi della VLAN" "192.168.70.20 192.168.70.21" \
        "$(_su23 "$m" 'for h in reti-v70 reti-b-v70; do getent hosts "$h" | awk "{print \$1}"; done' | paste -sd' ' -)"
}

# Ripartire da zero: via i profili e le righe di /etc/hosts di un progetto, su tutte e due
# (prima si rileggono i file, così si cancella anche un profilo scritto e non ancora letto)
_pulisci23() {
    local m
    for m in reti reti-b; do
        _su23 "$m" "nmcli connection reload; for c in $1; do nmcli connection delete \"\$c\" >/dev/null 2>&1; done
            sed -i '/[[:space:]]reti\(-b\)\{0,1\}-$2\([[:space:]]\|\$\)/d' /etc/hosts" >/dev/null 2>&1
    done
}

# Il playbook di prova delle Previsioni
_prova23() {
    printf '%s\n' "reti ansible_host=$RETI" "reti-b ansible_host=$RETI_B" >"$1/prova.ini"
    cat >"$1/prova.yml" <<'EOF'
---
- name: Una prova
  hosts: all
  tasks:
    - name: Un file con il nome della macchina
      ansible.builtin.copy:
        dest: /tmp/prova-ansible.txt
        content: "Questa è {{ inventory_hostname }}\n"
        mode: "0644"
EOF
}

# _progetto23 CARTELLA GUASTO: il progetto del collega (la VLAN 80 e la rete dei servizi),
# con un guasto: 0 variabile, 1 gruppo, 2 gestore, 3 condizione
_progetto23() {
    local p=$1 g=$2 servizi=server ricarica="ansible.builtin.shell: nmcli connection reload && nmcli connection up lab-servizi"
    local cond=client fb=reti-b
    mkdir -p "$p/group_vars" "$p/host_vars" "$p/templates"
    case $g in
        0) fb=reti_b ;;
        1) servizi=servers ;;
        2) ricarica="ansible.builtin.command: nmcli connection up lab-servizi" ;;
        3) cond=clienti ;;
    esac
    printf '%s\n' "[defaults]" "inventory = inventario.ini" >"$p/ansible.cfg"
    cat >"$p/inventario.ini" <<EOF
[client]
reti ansible_host=$RETI

[server]
reti-b ansible_host=$RETI_B

[laboratorio:children]
client
server
EOF
    cat >"$p/group_vars/all.yml" <<'EOF'
---
# La rete dei servizi: la VLAN 80 sulla scheda della rete 192.168.57.0/24
vlan_id: 80
vlan_indirizzo: 192.168.80.20/24   # valore di riserva: ogni macchina ha il suo in host_vars
server_vlan: 192.168.80.21
servizi_rete: 10.80.0.0/16
servizi_indirizzo: 10.80.0.1/16
EOF
    printf '%s\n' "---" "vlan_indirizzo: 192.168.80.20/24" >"$p/host_vars/reti.yml"
    printf '%s\n' "---" "vlan_indirizzo: 192.168.80.21/24" >"$p/host_vars/$fb.yml"
    cat >"$p/templates/vlan80.nmconnection.j2" <<EOF
# Gestito da Ansible: le modifiche a mano spariscono al giro successivo
[connection]
id=lab-vlan80
type=vlan
interface-name={{ scheda }}.{{ vlan_id }}
autoconnect=true

[vlan]
id={{ vlan_id }}
parent={{ scheda }}

[ipv4]
method=manual
address1={{ vlan_indirizzo }}
{% if '$cond' in group_names %}
route1={{ servizi_rete }},{{ server_vlan }}
{% endif %}

[ipv6]
method=disabled
EOF
    cat >"$p/templates/servizi.nmconnection.j2" <<'EOF'
# Gestito da Ansible: le modifiche a mano spariscono al giro successivo
[connection]
id=lab-servizi
type=dummy
interface-name=servizi0
autoconnect=true

[ipv4]
method=manual
address1={{ servizi_indirizzo }}

[ipv6]
method=disabled
EOF
    cat >"$p/sito.yml" <<EOF
---
# La VLAN 80 fra le due macchine e, su reti-b, la rete dei servizi 10.80.0.0/16
# (un'interfaccia finta, dummy), che reti raggiunge passando dalla VLAN.
- name: La VLAN 80 su tutte e due
  hosts: laboratorio
  become: true
  tasks:
    - name: Trova la scheda della rete 192.168.57.0/24
      ansible.builtin.command: ip -o -4 addr show to 192.168.57.0/24
      register: s57
      changed_when: false

    - name: Ricorda il suo nome
      ansible.builtin.set_fact:
        scheda: "{{ s57.stdout.split()[1] }}"

    - name: Il profilo della VLAN
      ansible.builtin.template:
        src: templates/vlan80.nmconnection.j2
        dest: /etc/NetworkManager/system-connections/lab-vlan80.nmconnection
        owner: root
        group: root
        mode: "0600"
      notify: Ricarica la VLAN

    - name: I nomi della VLAN in /etc/hosts
      ansible.builtin.lineinfile:
        path: /etc/hosts
        regexp: '^\S+\s+{{ item.nome }}$'
        line: "{{ item.ip }} {{ item.nome }}"
      loop:
        - { nome: reti-v80, ip: 192.168.80.20 }
        - { nome: reti-b-v80, ip: 192.168.80.21 }

  handlers:
    - name: Ricarica la VLAN
      ansible.builtin.shell: nmcli connection reload && nmcli connection up lab-vlan80

- name: La rete dei servizi su reti-b
  hosts: $servizi
  become: true
  tasks:
    - name: Il profilo dell'interfaccia dei servizi
      ansible.builtin.template:
        src: templates/servizi.nmconnection.j2
        dest: /etc/NetworkManager/system-connections/lab-servizi.nmconnection
        owner: root
        group: root
        mode: "0600"
      notify: Ricarica i servizi

  handlers:
    - name: Ricarica i servizi
      $ricarica
EOF
}

prepara_23_3() {
    serve ansible-playbook ansible-core
    if [[ $(macchina) != reti ]]; then
        leggimi "La lezione 23.3 si prepara e si corregge su reti: da lì Ansible comanda anche reti-b."
        return
    fi
    _prova23 dati
    _progetto23 dati/progetto "$GUASTO3"
    variante "Problema 1: il progetto è in questa cartella; il correttore lancia da qui  ansible-playbook -i inventario.ini p1.yml" \
        "Problema 2: il progetto del collega è in dati/progetto e si lancia da lì con  ansible-playbook sito.yml"
    leggimi "Prima di cominciare: da reti, $UTENTE deve entrare con una chiave, senza parola d'ordine, in reti-b e in reti stessa (vedi la lezione)."
}

p_23_3_1() {
    _qui23 || return
    local m s
    [[ -f $L/p1.yml && -f $L/inventario.ini ]] || { boccia "p1.yml e inventario.ini esistono" "mancano in $L"; return; }
    _accesso23 || return
    _pulisci23 lab-vlan70 v70
    _gioca23 "$L" p1.yml inventario.ini
    _giro_ok23 "il primo giro finisce senza errori, su reti e su reti-b" || return
    for m in reti reti-b; do _controlli_vlan23 "$m"; done
    vero "da reti, reti-b-v70 risponde, sulla VLAN" _su23 reti 'ping -c1 -W2 reti-b-v70'
    vero "da reti-b, reti-v70 risponde, sulla VLAN" _su23 reti-b 'ping -c1 -W2 reti-v70'
    _gioca23 "$L" p1.yml inventario.ini
    uguale "il secondo giro non cambia niente (changed su reti e su reti-b)" "0 0" "$(_conta23 reti changed) $(_conta23 reti-b changed)"
    # un collega cambia a mano l'indirizzo, su reti-b
    _su23 reti-b 'nmcli connection modify lab-vlan70 ipv4.addresses 192.168.70.99/24 && nmcli connection up lab-vlan70' >/dev/null 2>&1
    _gioca23 "$L" p1.yml inventario.ini
    s=$(_vlan23 reti-b)
    uguale "dopo un cambio a mano su reti-b, il giro dopo rimette l'indirizzo nel profilo" 192.168.70.21/24 "$(_campo23 "$s" indirizzi)"
    uguale "e lo applica subito, senza riavvii" 192.168.70.21/24 "$(_campo23 "$s" vivo)"
}

p_23_3_2() {
    _qui23 || return
    local -a nomi=(variabile gruppo gestore condizione)
    local P=$L/dati/progetto
    [[ -f $P/sito.yml ]] || { boccia "dati/progetto esiste" "rilancia  sudo ./prepara.sh 23 3  con lo stesso seme"; return; }
    risposta guasto "${nomi[$GUASTO3]}"
    case $GUASTO3 in
        0) risposta file host_vars/reti_b.yml host_vars/reti-b.yml ;;
        1) risposta file sito.yml inventario.ini ;;
        2) risposta file sito.yml ;;
        3) risposta file templates/vlan80.nmconnection.j2 ;;
    esac
    _accesso23 || return
    _pulisci23 "lab-vlan80 lab-servizi" v80
    _gioca23 "$P" sito.yml inventario.ini
    _giro_ok23 "il progetto riparato gira senza errori, su reti e su reti-b" || return
    # shellcheck disable=SC2016
    uguale "reti-b ha 192.168.80.21 sulla VLAN 80" 192.168.80.21/24 \
        "$(_su23 reti-b 'ip -o -4 addr show to 192.168.80.0/24 | awk "{print \$4}"')"
    vero "da reti, 10.80.0.1 risponde" _su23 reti 'ping -c1 -W2 10.80.0.1'
    vero "e la strada passa dalla VLAN 80, via 192.168.80.21" _su23 reti 'ip route get 10.80.0.1 | grep -q "via 192.168.80.21 "'
    _gioca23 "$P" sito.yml inventario.ini
    uguale "il secondo giro non cambia niente (changed su reti e su reti-b)" "0 0" "$(_conta23 reti changed) $(_conta23 reti-b changed)"
}
