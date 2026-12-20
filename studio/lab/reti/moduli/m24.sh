# shellcheck shell=bash
# shellcheck disable=SC2034,SC2154,SC2153  # variabili condivise con prepara.sh e verifica.sh
# Modulo 24 — Osservabilità. Lezione 1: flussi e contatori (un registro di flussi da
# leggere, un esportatore di metriche da scrivere). Lezione 2: primo sguardo a eBPF
# (bpftrace sulla VM). Il codice Python del kit gira con Python 3.9 (Rocky 9).

VIVE_24_1=""

# ---- Lezione 1: flussi e contatori -------------------------------------------------

variante_24_1() {
    ottetto; X=$C
    caso 100000; SEMEFL=$C
    caso 50000; PORTA=$((C + 10000))
}

# Una notte di flow log di una VPC (formato predefinito di AWS, versione 2), dalle 00:00
# alle 06:00 UTC del 19/12/2026. «dati FILE» lo scrive e stampa i due valori del
# contatore; «risposte» stampa le risposte del problema 1.
IFS= read -r -d '' _PY_FLUSSI24 <<'PYEOF'
import random, sys
seme, modo = int(sys.argv[1]), sys.argv[2]
r = random.Random(seme)
T0 = 1797638400                      # 2026-12-19T00:00:00Z
conto = str(r.randrange(10**11, 10**12))
interni = ["10.0.1.%d" % i for i in r.sample(range(10, 60), 7)]
col, righe, dentro, interno, fuori, backup, altro = interni
web = "10.0.0.25"
eni = {h: "eni-%017x" % r.getrandbits(68) for h in interni + [web]}
porta = r.choice([22, 873, 8443, 9000])
dest = "203.0.113.%d" % r.randrange(10, 250)
storage = "198.51.100.%d" % r.randrange(10, 250)
aggiorna = "203.0.113.%d" % r.randrange(10, 250)
scanner = "192.0.2.%d" % r.randrange(10, 250)
rec = []
def effimera(): return r.randrange(32768, 61000)
def flusso(h, m, src, dst, sp, dp, proto, byte, azione="ACCEPT"):
    pk = max(1, byte // r.choice([1300, 1400, 1448])) if byte > 200 else 1
    s = T0 + m * 60 + r.randrange(0, 5)
    rec.append((s, s + r.randrange(40, 55), eni[h], src, dst, sp, dp, proto, pk, byte, azione))
FIN0, FIN1 = 60, 300                 # la finestra: dalle 01:00 alle 04:59
dentro_finestra = lambda m: FIN0 <= m < FIN1
# il colpevole: una connessione lunga verso dest:porta, dalle 01:30 circa alle 05:20 circa
m0, m1 = 90 + r.randrange(0, 30), 310 + r.randrange(0, 30)
sp = effimera(); C = 0
for m in range(m0, m1):
    b = r.randrange(28, 42) * 10**6 + r.randrange(0, 10**6)
    flusso(col, m, col, dest, sp, porta, 6, b); flusso(col, m, dest, col, porta, sp, 6, b // 40)
    if dentro_finestra(m): C += b
# l'esca delle righe: tante connessioni piccole
for m in range(FIN0, FIN1):
    for _ in range(r.randrange(12, 20)):
        flusso(righe, m, righe, "198.51.100.%d" % r.randrange(1, 255), effimera(), 443, 6, r.randrange(1000, 9000))
# l'esca in entrata: un download continuo e un picco di un minuto
picco = r.randrange(120, 240)
quota = int(C * 1.25) // (FIN1 - FIN0)
sp = effimera()
for m in range(FIN0, FIN1):
    b = quota + r.randrange(0, 10**6)
    if m == picco: b += 3 * 10**9 + r.randrange(0, 10**8)
    flusso(dentro, m, aggiorna, dentro, 443, sp, 6, b); flusso(dentro, m, dentro, aggiorna, sp, 443, 6, b // 50)
# l'esca interna: verso il database, dentro la VPC
sp = effimera(); q = int(C * 1.3) // (FIN1 - FIN0)
for m in range(FIN0, FIN1):
    flusso(interno, m, interno, "10.0.2.15", sp, 5432, 6, q + r.randrange(0, 10**6))
# l'esca fuori finestra: molto, ma prima delle 01:00 e dalle 05:00
sp = effimera(); fuori_min = list(range(0, FIN0)) + list(range(FIN1, 360)); q = int(C * 1.6) // len(fuori_min)
for m in fuori_min:
    flusso(fuori, m, fuori, storage, sp, 443, 6, q + r.randrange(0, 10**6))
# il backup vero: venti minuti, verso lo storage
sp = effimera()
for m in range(120, 140):
    flusso(backup, m, backup, storage, sp, 443, 6, r.randrange(60, 90) * 10**6)
# DNS di tutti, ogni minuto
for m in range(0, 360):
    for h in interni:
        if r.random() < 0.5: flusso(h, m, h, "10.0.0.2", effimera(), 53, 17, r.randrange(60, 120))
# il sito: visite vere, e la scansione
for m in range(0, 360):
    for _ in range(r.randrange(0, 4)):
        c = "%d.%d.%d.%d" % (r.randrange(11, 220), r.randrange(0, 255), r.randrange(0, 255), r.randrange(1, 255))
        sp = effimera(); b = r.randrange(2000, 60000)
        flusso(web, m, c, web, sp, 443, 6, b // 10); flusso(web, m, web, c, 443, sp, 6, b)
porte = r.sample(range(1, 10000), r.randrange(150, 300))
inizio = r.randrange(180, 200)
for p in porte:
    for _ in range(r.choice([1, 1, 1, 2, 3])):
        flusso(web, inizio + r.randrange(0, 25), scanner, web, effimera(), p, 6, r.choice([40, 44]), "REJECT")
for _ in range(6):
    s = "%d.%d.%d.%d" % (r.randrange(11, 220), r.randrange(0, 255), r.randrange(0, 255), r.randrange(1, 255))
    for _ in range(r.randrange(2, 9)):
        flusso(web, r.randrange(0, 360), s, web, effimera(), r.choice([22, 23, 3389, 445]), 6, 44, "REJECT")
rec.sort()
A = r.randrange(4200000000, 4290000000); B = r.randrange(10**6, 9 * 10**8)
if modo == "dati":
    with open(sys.argv[3], "w") as f:
        f.write("version account-id interface-id srcaddr dstaddr srcport dstport protocol packets bytes start end action log-status\n")
        for s, e, i, a, d, x, y, p, k, b, z in rec:
            f.write("2 %s %s %s %s %d %d %d %d %d %d %d %s OK\n" % (conto, i, a, d, x, y, p, k, b, s, e, z))
    print("%d %d" % (A, B))
else:
    import time
    print("host_che_ha_mandato_di_piu=%s" % col)
    print("sua_porta_di_destinazione=%d" % porta)
    print("suoi_megabyte=%d" % round(C / 10**6))
    print("indirizzo_che_scansiona=%s" % scanner)
    print("porte_provate=%d" % len(porte))
    print("minuto_del_picco_in_entrata=%s" % time.strftime("%H:%M", time.gmtime(T0 + picco * 60)))
    print("byte_dopo_il_giro=%d" % (2**32 - A + B))
PYEOF

_rete24() {
    router r
    nodo cli srv mon
    cavo cli eth0 "10.$X.24.20/24" r lan "10.$X.24.1/24"
    cavo r dmz "10.$X.25.1/24" srv eth0 "10.$X.25.10/24"
    cavo r gest "10.$X.26.1/24" mon eth0 "10.$X.26.20/24"
    ip -n cli route add default via "10.$X.24.1"
    ip -n srv route add default via "10.$X.25.1"
    ip -n mon route add default via "10.$X.26.1"
}

prepara_24_1() {
    serve python3 python3
    serve nstat iproute
    pulisci_rete
    local ab
    ab=$(python3 -c "$_PY_FLUSSI24" "$SEMEFL" dati dati/flussi.log)
    variante "Problema 1: il registro dei flussi è dati/flussi.log." \
        "Problema 1: il contatore dei byte ricevuti, a 32 bit, valeva ${ab% *} alle 03:00:00 e ${ab#* } alle 03:05:00." \
        "Problema 2: il tuo esportatore ascolta sulla porta $PORTA di r; mon (10.$X.26.20) lo interroga su 10.$X.26.1." \
        "Previsioni: la loro rete si accende con  sudo ./prepara.sh 24 1 --seme $VSEME --prova"
    if [[ ${PREPARA_OPZ:-} == --prova ]]; then
        _rete24
        leggimi "Rete delle Previsioni accesa: cli (10.$X.24.20) - r - srv (10.$X.25.10), e mon (10.$X.26.20) attaccato a r."
    fi
}

p_24_1_1() {
    local o
    o=$(python3 -c "$_PY_FLUSSI24" "$SEMEFL" risposte)
    _k24() { sed -n "s/^$1=//p" <<<"$o"; }
    risposta host_che_ha_mandato_di_piu "$(_k24 host_che_ha_mandato_di_piu)"
    risposta sua_porta_di_destinazione "$(_k24 sua_porta_di_destinazione)"
    risposta suoi_megabyte "$(_k24 suoi_megabyte)" "$(($(_k24 suoi_megabyte) - 1))" "$(($(_k24 suoi_megabyte) + 1))"
    risposta indirizzo_che_scansiona "$(_k24 indirizzo_che_scansiona)"
    risposta porte_provate "$(_k24 porte_provate)"
    risposta minuto_del_picco_in_entrata "$(_k24 minuto_del_picco_in_entrata)"
    risposta byte_dopo_il_giro "$(_k24 byte_dopo_il_giro)"
}

# _raschia24 PERCORSO: mon chiede la pagina a r; stampa il codice, il Content-Type, poi il corpo
_raschia24() {
    ip netns exec mon python3 -c '
import sys, urllib.request, urllib.error
try:
    with urllib.request.urlopen("http://%s:%s%s" % tuple(sys.argv[1:4]), timeout=5) as k:
        print(k.status); print(k.headers.get("Content-Type", "")); print(k.read().decode())
except urllib.error.HTTPError as e:
    print(e.code); print(e.headers.get("Content-Type", ""))
except Exception as e:
    print(0); print(""); print(e)
' "10.$X.26.1" "$PORTA" "$1" 2>/dev/null
}

# _metrica24 FILE NOME [INTERFACCIA]: il valore di una riga della pagina (vuoto se non c'è)
_metrica24() {
    python3 -c '
import re, sys
nome, eti = sys.argv[2], (sys.argv[3] if len(sys.argv) > 3 else None)
for riga in open(sys.argv[1]).read().splitlines()[2:]:
    m = re.match(r"^([a-zA-Z_:][a-zA-Z0-9_:]*)(\{([^}]*)\})?\s+(\S+)", riga)
    if not m or m.group(1) != nome: continue
    e = dict(re.findall(r"(\w+)=\"([^\"]*)\"", m.group(3) or ""))
    if (eti is None and not e) or (eti is not None and e.get("interfaccia") == eti):
        v = float(m.group(4)); print(int(v) if v == int(v) else v); break
' "$@" 2>/dev/null
}

_tipo24() { sed -n "s/^# TYPE $2 \([a-z]*\)\$/\1/p" "$1" | head -n 1; }

# _vero24 INTERFACCIA rx|tx: il contatore vero dei byte, in r
_vero24() { ip netns exec r cat "/sys/class/net/$1/statistics/$2_bytes"; }

_vicino24() { # DESCRIZIONE LETTO VERO TOLLERANZA
    if [[ $2 =~ ^[0-9]+$ ]] && (($2 <= $3 && $3 - $2 <= $4)); then passa "$1"; else boccia "$1" "letto: ${2:-(niente)}" "vero:  $3"; fi
}

# _controlli_pagina24 FILE N: i contatori della pagina contro quelli veri
_controlli_pagina24() {
    local i v
    for i in lan dmz gest; do
        v=$(_metrica24 "$1" rete_byte_ricevuti_totale "$i")
        _vicino24 "pagina $2: byte ricevuti da $i" "$v" "$(_vero24 "$i" rx)" 20000
        v=$(_metrica24 "$1" rete_byte_trasmessi_totale "$i")
        _vicino24 "pagina $2: byte trasmessi da $i" "$v" "$(_vero24 "$i" tx)" 20000
    done
}

p_24_1_2() {
    local f=$L/p2.py t v e pid
    [[ -f $f ]] || { boccia "p2.py esiste" "manca $f"; return; }
    pulisci_rete
    _rete24
    cp "$f" "$BASE/p2.py"
    ip netns exec r setsid python3 "$BASE/p2.py" "$PORTA" </dev/null >"$BASE/p2.out" 2>&1 &
    if ! _attendi_porta r "$PORTA"; then
        boccia "l'esportatore ascolta sulla porta $PORTA di r" "non ascolta entro 5 secondi" "--- uscita ---" "$(tail -n 5 "$BASE/p2.out")"
        pulisci_rete; return
    fi
    passa "l'esportatore ascolta sulla porta $PORTA di r"
    # 1. la pagina, i tipi, i contatori di adesso
    _raschia24 /metrics >"$BASE/m1"
    uguale "GET /metrics risponde 200, in text/plain" "200 text/plain" "$(head -n 1 "$BASE/m1") $(sed -n 2p "$BASE/m1" | cut -d';' -f1)"
    for t in rete_byte_ricevuti_totale rete_byte_trasmessi_totale rete_tcp_segmenti_ritrasmessi_totale; do
        uguale "$t è dichiarata counter" counter "$(_tipo24 "$BASE/m1" "$t")"
    done
    uguale "rete_connessioni_tcp_aperte è dichiarata gauge" gauge "$(_tipo24 "$BASE/m1" rete_connessioni_tcp_aperte)"
    _controlli_pagina24 "$BASE/m1" 1
    # 2. traffico noto da cli a srv, poi di nuovo la pagina
    ip netns exec cli python3 -c '
import socket, sys, time
u = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
for i in range(1500):
    u.sendto(b"x" * 1200, (sys.argv[1], 9))
    if i % 100 == 99: time.sleep(0.01)' "10.$X.25.10" 2>/dev/null
    sleep 0.5
    _raschia24 /metrics >"$BASE/m2"
    _controlli_pagina24 "$BASE/m2" 2
    v=$(_metrica24 "$BASE/m2" rete_byte_ricevuti_totale lan)
    e=$(_metrica24 "$BASE/m1" rete_byte_ricevuti_totale lan)
    vero "fra le due pagine i byte ricevuti da lan crescono di almeno 1500 × 1200" test "$((${v:-0} - ${e:-0}))" -ge 1800000
    # 3. tre connessioni aperte e ferme, da mon a r
    ip netns exec r python3 -c '
import socket, sys, time
s = socket.socket(); s.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
s.bind(("0.0.0.0", int(sys.argv[1]))); s.listen()
c = [s.accept() for _ in range(3)]; time.sleep(8)' "$((PORTA + 1))" 2>/dev/null &
    pid=$!
    _attendi_porta r "$((PORTA + 1))"
    ip netns exec mon python3 -c '
import socket, sys, time
c = [socket.create_connection((sys.argv[1], int(sys.argv[2])), 3) for _ in range(3)]; time.sleep(6)' "10.$X.26.1" "$((PORTA + 1))" 2>/dev/null &
    sleep 1
    _raschia24 /metrics >"$BASE/m3"
    e=$(ip netns exec r ss -Htn state established | wc -l)
    v=$(_metrica24 "$BASE/m3" rete_connessioni_tcp_aperte)
    vero "con tre connessioni aperte verso r, rete_connessioni_tcp_aperte conta le connessioni stabilite di r ($v; vere $e, più quella della pagina)" \
        test "${v:-x}" = "$e" -o "${v:-x}" = "$((e + 1))"
    # shellcheck disable=SC2016
    uguale "rete_tcp_segmenti_ritrasmessi_totale è il contatore del kernel di r" \
        "$(ip netns exec r awk '/^Tcp:/ { if (!n) { for (i = 1; i <= NF; i++) if ($i == "RetransSegs") c = i; n = 1 } else print $c }' /proc/net/snmp)" \
        "$(_metrica24 "$BASE/m3" rete_tcp_segmenti_ritrasmessi_totale)"
    wait "$pid" 2>/dev/null
    # 4. un percorso sbagliato, e la pagina dopo
    uguale "GET /altro risponde 404" 404 "$(_raschia24 /altro | head -n 1)"
    uguale "dopo, GET /metrics risponde ancora" 200 "$(_raschia24 /metrics | head -n 1)"
    pulisci_rete
}

# ---- Lezione 2: primo sguardo a eBPF -----------------------------------------------
# bpftrace gira sulla VM, fuori dai namespace: le sonde del kernel vedono i processi di
# tutti i namespace. Il correttore guarda solo le risposte e la rete del guasto.

VIVE_24_2="2"

variante_24_2() {
    ottetto; X=$C
    local -a nomi=(kworker-net cron-helper dbus-agent systemd-netd) dst=(198.51.100.66 203.0.113.199 192.0.2.77)
    local -a px=(4444 6667 1337 8081) kb=(256 384 512 768) pm=(8125 8126 9125)
    caso 5; PER=$((C + 2))
    caso 4; SKB=${kb[$C]}
    caso 3; PORTAM=${pm[$C]}
    caso 900; PORTAS=$((C + 2000))
    caso 4; NOMEX=${nomi[$C]}
    caso 3; DESTX=${dst[$C]}
    caso 4; PORTAX=${px[$C]}
    # il guasto: il server verso cui si perdono pacchetti, dove, e il server lento (senza perdite)
    caso 3; SPERDE=$((C + 1))
    caso 2; DOVE2=$C
    caso 2; SLENTO=$(((SPERDE + C) % 3 + 1))
}

# I programmi del kit. Ognuno si dà un nome (quello che vedono ps e le sonde: «comm»).
IFS= read -r -d '' _PY_APP24 <<'PYEOF'
import ctypes, socket, sys, threading, time
ruolo, a = sys.argv[1], sys.argv[2:]
def nome(n): ctypes.CDLL(None).prctl(15, n.encode()[:15], 0, 0, 0)
def servi(c, lento):
    c.settimeout(30)
    try:
        while True:
            d = c.recv(65536)
            if not d: break
            if len(d) < 1000: c.sendall(b"ok\n")
        if lento: time.sleep(1.5)        # lento, ma per colpa sua: chiude tardi
    except OSError: pass
    c.close()
def tcp(p, lento=False):
    s = socket.socket(); s.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
    s.bind(("0.0.0.0", p)); s.listen(64)
    while True:
        c, _ = s.accept()
        threading.Thread(target=servi, args=(c, lento), daemon=True).start()
def manda(dst, p, dati, risposta):
    try:
        c = socket.create_connection((dst, p), 5); c.settimeout(30)
        c.sendall(dati)
        if risposta: c.recv(100)
        c.shutdown(socket.SHUT_WR)
        while c.recv(4096): pass
        c.close()
    except OSError: pass
if ruolo == "inet":                      # a: porte TCP separate da virgole, porta UDP
    nome("servizi-inet")
    for p in map(int, a[0].split(",")): threading.Thread(target=tcp, args=(p,), daemon=True).start()
    u = socket.socket(socket.AF_INET, socket.SOCK_DGRAM); u.bind(("0.0.0.0", int(a[1])))
    while True: u.recv(2048)
elif ruolo == "pozzo":                   # a: porta, 1 se lento
    nome("pozzo"); tcp(int(a[0]), a[1] == "1")
elif ruolo == "ciclo":                   # a: nome, destinazione, porta, secondi, byte, 1 se aspetta risposta
    nome(a[0])
    while True:
        manda(a[1], int(a[2]), b"x" * int(a[4]), a[5] == "1"); time.sleep(float(a[3]))
elif ruolo == "metriche":                # a: destinazione, porta
    nome("metriche")
    u = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
    while True:
        u.sendto(b"lab.richieste:1|c", (a[0], int(a[1]))); time.sleep(1)
elif ruolo == "copia":                   # a: le destinazioni; ogni cinque secondi mezzo megabyte a ognuna
    nome("copia")
    while True:
        t = [threading.Thread(target=manda, args=(d, 5001, b"y" * 524288, False)) for d in a]
        for x in t: x.start()
        for x in t: x.join()
        time.sleep(5)
PYEOF

_sotto24() { ip netns exec "$1" setsid python3 -c "$_PY_APP24" "${@:2}" </dev/null >/dev/null 2>&1 & }

# La rete delle Previsioni e del problema 1: app e «internet»
_rete24b() {
    local a
    nodo app inet
    cavo app eth0 "10.$X.27.10/24" inet eth0 "10.$X.27.1/24"
    ip -n app route add default via "10.$X.27.1"
    for a in 203.0.113.10 198.51.100.20 192.0.2.30 "$DESTX"; do ip -n inet addr add "$a/32" dev lo; done
    _sotto24 inet inet "443,$PORTAS,$PORTAX" "$PORTAM"
    _attendi_porta inet 443
    _attendi_porta inet "$PORTAX"
    _sotto24 app ciclo aggiorna 203.0.113.10 443 "$PER" 200 1
    _sotto24 app metriche 198.51.100.20 "$PORTAM"
    _sotto24 app ciclo sincro 192.0.2.30 "$PORTAS" 10 "$((SKB * 1024))" 0
    _sotto24 app ciclo "$NOMEX" "$DESTX" "$PORTAX" 15 100 1
}

# La rete del guasto: cli - r - s1, s2, s3; copia manda mezzo megabyte a tutti ogni cinque secondi
_rete24g() {
    local n
    router r
    nodo cli s1 s2 s3
    cavo cli eth0 "10.$X.30.20/24" r verso-cli "10.$X.30.1/24"
    ip -n cli route add default via "10.$X.30.1"
    for n in 1 2 3; do
        cavo r "verso-s$n" "10.$X.3$n.1/24" "s$n" eth0 "10.$X.3$n.10/24"
        ip -n "s$n" route add default via "10.$X.3$n.1"
    done
    for n in cli:eth0 r:verso-cli r:verso-s1 r:verso-s2 r:verso-s3 s1:eth0 s2:eth0 s3:eth0; do
        ip netns exec "${n%%:*}" ethtool -K "${n#*:}" tso off gso off gro off >/dev/null 2>&1
    done
    # il guasto: il 4% dei pacchetti verso s$SPERDE si perde, in r (in uscita) o in s$SPERDE (in entrata)
    if ((DOVE2 == 0)); then
        ip netns exec r nft -f - <<EOF
table inet lab-filtro {
    chain inoltro {
        type filter hook forward priority 0;
        oifname "verso-s$SPERDE" numgen random mod 100 < 4 drop
    }
}
EOF
    else
        ip netns exec "s$SPERDE" nft -f - <<EOF
table inet lab-filtro {
    chain entrata {
        type filter hook input priority 0;
        iifname "eth0" tcp dport 5001 numgen random mod 100 < 4 drop
    }
}
EOF
    fi
    for n in 1 2 3; do
        if ((n == SLENTO)); then _sotto24 "s$n" pozzo 5001 1; else _sotto24 "s$n" pozzo 5001 0; fi
    done
    for n in 1 2 3; do _attendi_porta "s$n" 5001; done
    _sotto24 cli copia "10.$X.31.10" "10.$X.32.10" "10.$X.33.10"
}

prepara_24_2() {
    serve bpftrace bpftrace
    serve ethtool ethtool
    pulisci_rete
    variante "Problema 1: in app (10.$X.27.10) girano i programmi dell'applicazione. Le destinazioni previste sono" \
        "  203.0.113.10, porta 443 (aggiornamenti); 198.51.100.20, in UDP (metriche); 192.0.2.30 (sincronizzazione)." \
        "Problema 2: la rete del guasto si accende con  sudo ./prepara.sh 24 2 --seme $VSEME --guasto"
    if [[ ${PREPARA_OPZ:-} == --guasto ]]; then
        _rete24g
        _alias_lab cli r s1 s2 s3
        leggimi "Guasto acceso: cli (10.$X.30.20) - r - s1 (10.$X.31.10), s2 (10.$X.32.10), s3 (10.$X.33.10)." \
            "In cli il programma copia manda mezzo megabyte a ogni server, ogni cinque secondi, sulla porta 5001."
    else
        _rete24b
        leggimi "Rete accesa: app (10.$X.27.10) e internet (inet), con i quattro programmi in app."
    fi
}

p_24_2_1() {
    local m=$((60 / PER))
    risposta processo_sconosciuto "$NOMEX"
    risposta sua_destinazione "$DESTX:$PORTAX"
    risposta connessioni_al_minuto_di_aggiorna "$m" "$((m - 1))" "$((m + 1))"
    risposta kilobyte_per_connessione_di_sincro "$SKB" "$((SKB - 2))" "$((SKB - 1))" "$((SKB + 1))" "$((SKB + 2))"
    risposta porta_di_metriche "$PORTAM"
}

# _ritrasmessi24 N: tre volte un megabyte da cli a sN, ognuna su una connessione nuova;
# stampa il minimo dei segmenti ritrasmessi (tcpi_total_retrans di TCP_INFO). Il minimo:
# una perdita vera c'è ogni volta, una coda piena per caso nel kernel della VM no.
_ritrasmessi24() {
    ip netns exec cli python3 -c '
import socket, struct, sys
v = []
for _ in range(3):
    c = socket.create_connection((sys.argv[1], 5001), 5); c.settimeout(60)
    c.sendall(b"z" * 1048576); c.shutdown(socket.SHUT_WR)
    while c.recv(4096): pass
    v.append(struct.unpack_from("I", c.getsockopt(socket.IPPROTO_TCP, socket.TCP_INFO, 104), 100)[0]); c.close()
print(min(v))' "10.$X.3$1.10" 2>/dev/null
}

# _copia24 STOP|CONT: ferma o fa ripartire il programma copia di cli, durante le misure
_copia24() {
    local p
    for p in $(ip netns pids cli 2>/dev/null); do
        [[ $(cat "/proc/$p/comm" 2>/dev/null) == copia ]] && kill "-$1" "$p"
    done
    return 0
}

p_24_2_2() {
    local n v
    risposta server_con_le_ritrasmissioni "s$SPERDE" "10.$X.3$SPERDE.10"
    if ((DOVE2 == 0)); then risposta macchina_del_guasto r; else risposta macchina_del_guasto "s$SPERDE"; fi
    risposta server_lento_senza_ritrasmissioni "s$SLENTO" "10.$X.3$SLENTO.10"
    if ! esiste_ns r; then
        boccia "la rete del guasto è accesa" "accendila con  sudo ./prepara.sh 24 2 --seme $VSEME --guasto  e riparala sul posto"
        return
    fi
    uguale "la rete è quella del kit, riparata sul posto" si "$(_alias_intatti cli r s1 s2 s3)"
    _copia24 STOP
    for n in 1 2 3; do
        v=$(_ritrasmessi24 "$n")
        uguale "un megabyte da cli a s$n, senza ritrasmissioni" 0 "${v:-nessuna risposta}"
    done
    _copia24 CONT
    vero "s$SLENTO è ancora il server del kit, lento" bash -c "ip netns exec s$SLENTO ss -Htlnp 'sport = :5001' | grep -q pozzo"
}
