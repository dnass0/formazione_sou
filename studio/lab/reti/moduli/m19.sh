# shellcheck shell=bash
# shellcheck disable=SC2034,SC2154,SC2153  # variabili condivise con prepara.sh e verifica.sh
# Modulo 19 — Prestazioni. Lezione 1: latenza e finestra (la partenza lenta di TCP, il
# prodotto banda per ritardo). Lezione 2: congestione (CUBIC e BBR, il backup lento).
# Lezione 3: code e priorità (la videochiamata e il backup, con HTB e DSCP).
# La rete è sempre cli - r - srv; r fa da «collegamento» con tc.

VIVE_19_1=""
VIVE_19_2="2"
VIVE_19_3="2"

# ---- Comuni ------------------------------------------------------------------

# cli - r - srv, senza offload sulle schede (un segmento TCP è un pacchetto sul filo)
_rete19() {
    local n i
    nodo cli srv
    router r
    cavo cli eth0 "10.$X.19.10/24" r cli "10.$X.19.1/24"
    cavo r srv "10.$X.91.1/24" srv eth0 "10.$X.91.10/24"
    ip -n cli route add default via "10.$X.19.1"
    ip -n srv route add default via "10.$X.91.1"
    for n in cli:eth0 r:cli r:srv srv:eth0; do
        ip netns exec "${n%%:*}" ethtool -K "${n#*:}" tso off gso off gro off >/dev/null 2>&1
    done
    for n in cli srv; do
        # nessun ricordo delle connessioni di prima: ogni prova parte da zero
        in_ns "$n" sysctl -qw net.ipv4.tcp_no_metrics_save=1
    done
    return 0
}

# _lungo19 RITARDO [PERDITE] [BANDA]: r ritarda di RITARDO in tutti e due i sensi; verso
# cli perde PERDITE e limita a BANDA (netem: ritardo, perdite e banda di un collegamento)
_lungo19() {
    local verso=(delay "$1")
    [[ -n ${2:-} && ${2:-} != 0 ]] && verso+=(loss "$2")
    [[ -n ${3:-} ]] && verso+=(rate "$3")
    ip netns exec r tc qdisc replace dev cli root netem "${verso[@]}"
    ip netns exec r tc qdisc replace dev srv root netem delay "$1"
}

# _iperf19 SECONDI [OPZIONI...]: srv manda a cli per SECONDI secondi (iperf3 in senso
# inverso); stampa i Mbit/s ricevuti da cli, interi, o 0
_iperf19() {
    local t=$1 pid
    shift
    ip netns exec srv iperf3 -s -1 -p 5201 </dev/null >/dev/null 2>&1 &
    pid=$!
    sleep 0.5
    ip netns exec cli timeout $((t + 15)) iperf3 -c "10.$X.91.10" -p 5201 -R -t "$t" -J "$@" 2>/dev/null |
        python3 -c 'import json, sys
try:
    print(int(json.load(sys.stdin)["end"]["sum_received"]["bits_per_second"] / 1e6))
except Exception:
    print(0)'
    kill "$pid" 2>/dev/null
    wait "$pid" 2>/dev/null
    return 0
}

# I timer di una VM possono arrivare in ritardo di 10-20 ms, a tratti: una misura sola può
# uscire bassa anche con la configurazione giusta. Per questo ogni misura si ripete fino a
# tre volte, e conta la migliore (una configurazione sbagliata resta bassa tutte e tre).

# _backup19 SOGLIA: la migliore di tre misure del backup, in Mbit/s; si ferma alla prima
# che arriva a SOGLIA
_backup19() {
    local i v m=0
    for i in 1 2 3; do
        v=$(_iperf19 8)
        ((v > m)) && m=$v
        ((m >= $1)) && break
    done
    echo "$m"
}

# _confronto19: il backup come lo ha configurato lo studente e, sulla stessa linea e negli
# stessi secondi, lo stesso backup con CUBIC (iperf3 -C lo chiede solo per la sua
# connessione). I primi 3 secondi non contano (-O 3): finché non arriva la prima perdita
# anche CUBIC sale molto, e con lo 0,5% di perdite falsa la misura. Stampa «BACKUP CUBIC»,
# la migliore di tre misure per ciascuno; si ferma prima se il backup fa già 20 Mbit/s e il
# triplo di CUBIC
_confronto19() {
    local i v c mv=0 mc=0
    for i in 1 2 3; do
        c=$(_iperf19 6 -O 3 -C cubic)
        v=$(_iperf19 6 -O 3)
        ((c > mc)) && mc=$c
        ((v > mv)) && mv=$v
        ((mv >= 20 && mv >= 3 * mc)) && break
    done
    echo "$mv $mc"
}

# ---- Lezione 1: latenza e finestra ----------------------------------------------------

variante_19_1() {
    ottetto; X=$C
    caso 2; INIZ=$([[ $C == 0 ]] && echo 4 || echo 10)
    # segmenti da mandare: abbastanza da riempire più giri, non tanti da toccare la
    # finestra di ricezione iniziale di cli
    if [[ $INIZ == 4 ]]; then caso 30; SEGM=$((C + 29)); else caso 38; SEGM=$((C + 33)); fi
    caso 1000; BYTE=$((SEGM * 1448 - C))
    local -a r=(20 40 80 160) b=(10 50 100 200 1000) w=(64 256 1024)
    caso 4; RTT=${r[$C]}
    caso 5; BANDA=${b[$C]}
    caso 3; FIN=${w[$C]}
}

prepara_19_1() {
    serve iperf3 iperf3
    serve tc iproute-tc
    pulisci_rete
    variante "Le reti cominciano con 10.$X: cli 10.$X.19.10, r 10.$X.19.1 e 10.$X.91.1, srv 10.$X.91.10." \
        "Problema 1: la finestra iniziale di congestione di srv è di $INIZ segmenti; srv manda $BYTE byte." \
        "Problema 2: un collegamento da $BANDA Mbit/s con $RTT ms di ritardo di andata e ritorno; una finestra di $FIN KB." \
        "Previsioni: la loro rete si accende con  sudo ./prepara.sh 19 1 --seme $VSEME --prova"
    if [[ ${PREPARA_OPZ:-} == --prova ]]; then
        _rete19
        _lungo19 50ms
        leggimi "Rete accesa: cli - r - srv, con r che ritarda di 50 ms in ogni senso (netem)."
    fi
}

# Il programma del problema 1: srv manda BYTE byte appena il client si collega
_manda19() {
    ip netns exec srv setsid python3 -c '
import socket, sys
s = socket.socket(); s.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
s.bind(("0.0.0.0", 9000)); s.listen(1)
k, _ = s.accept(); k.sendall(b"x" * int(sys.argv[1])); k.close()
' "$BYTE" </dev/null >/dev/null 2>&1 &
    _attendi_porta srv 9000
}

# filo_giri19 FILE_PCAP: i segmenti di dati da srv a cli, raggruppati in giri (un giro
# finisce quando passano più di 40 ms senza segmenti): «giro N segmenti=S»
filo_giri19() {
    tcpdump -nn -tt -r "$1" "tcp src port 9000 and (((ip[2:2] - ((ip[0]&0xf)<<2)) - ((tcp[12]&0xf0)>>2)) != 0)" 2>/dev/null |
        awk '{ t = $1; if (n == 0 || t - prima > 0.04) { n++ }; c[n]++; prima = t }
             END { for (i = 1; i <= n; i++) printf "giro %d segmenti=%d\n", i, c[i] }'
}

p_19_1_1() {
    local f=$L/previsione.txt
    if [[ ! -f $f ]]; then boccia "c'è la previsione" "manca previsione.txt"; return; fi
    pulisci_rete
    _rete19
    _lungo19 50ms
    ip -n srv route replace "10.$X.19.0/24" via "10.$X.91.1" dev eth0 initcwnd "$INIZ"
    _manda19
    cattura_avvia cli eth0 "$BASE/giri.pcap" tcp port 9000
    ip netns exec cli timeout 20 python3 -c '
import socket, sys
s = socket.create_connection((sys.argv[1], 9000))
while s.recv(65536): pass
' "10.$X.91.10" >/dev/null 2>&1
    cattura_ferma 0.3
    confronta_filo "i giri della partenza lenta di srv" "$f" "$(filo_giri19 "$BASE/giri.pcap")"
    pulisci_rete
}

p_19_1_2() {
    local bdp
    bdp=$((BANDA * RTT * 125))
    risposta byte_in_volo "$bdp"
    risposta finestra_minima_kb $(((bdp + 1023) / 1024))
    local v=$(((FIN * 8192 * 10 / (RTT * 1000) + 5) / 10))
    ((v > BANDA)) && v=$BANDA
    risposta mbit_con_la_finestra "$v"
    local s=0
    while ((65535 * (1 << s) < bdp)); do s=$((s + 1)); done
    risposta scala_minima "$s"
}

# ---- Lezione 2: congestione -----------------------------------------------------------

variante_19_2() {
    ottetto; X=$C
    local -a p=(0.5% 1% 2%) d=(30ms 40ms 50ms)
    caso 3; PERDITE=${p[$C]}
    caso 3; RIT=${d[$C]}
    local -a g=("scala buffer" "scala invio" "scala forma" "buffer invio" "buffer forma" "invio forma")
    caso 6; GUASTI2=${g[$C]}
}

prepara_19_2() {
    serve iperf3 iperf3
    pulisci_rete
    variante "Le reti cominciano con 10.$X, come nella lezione 1." \
        "Problema 1: r ritarda di $RIT in ogni senso, perde il $PERDITE dei pacchetti verso cli e li limita a 50 Mbit/s." \
        "Previsioni: la loro rete si accende con  sudo ./prepara.sh 19 2 --seme $VSEME --prova" \
        "Problema 2: la rete del guasto si accende con  sudo ./prepara.sh 19 2 --seme $VSEME --guasto"
    case ${PREPARA_OPZ:-} in
        --prova)
            _rete19
            _lungo19 50ms 0 50mbit
            leggimi "Rete accesa: cli - r - srv, con r che ritarda di 50 ms in ogni senso e limita a 50 Mbit/s verso cli." ;;
        --guasto)
            _rete19
            _lungo19 50ms 0 100mbit
            _guasto_19_2
            _alias_lab cli r srv
            leggimi "Rete del problema 2 accesa: cli - r - srv, con r che ritarda di 50 ms in ogni senso e limita a 100 Mbit/s verso cli." ;;
    esac
}

_guasto_19_2() {
    local g
    for g in $GUASTI2; do
        case $g in
            scala) in_ns cli sysctl -qw net.ipv4.tcp_window_scaling=0 ;;
            buffer) in_ns cli sysctl -qw net.ipv4.tcp_rmem="4096 65536 131072" ;;
            # 32 KB e non 128: il kernel supera di qualche volta il limite, e con 128 KB il backup
            # arriva comunque a 40 Mbit/s (10 con 32 KB)
            invio) in_ns srv sysctl -qw net.ipv4.tcp_wmem="4096 16384 32768" ;;
            forma) ip netns exec srv tc qdisc replace dev eth0 root tbf rate 8mbit burst 16kb latency 50ms ;;
        esac
    done
}

# Dopo lo script dello studente: niente offload, come nella rete del kit (una perdita di
# netem deve colpire un segmento, non un blocco di decine)
_senza_offload19() {
    local n
    for n in cli:eth0 r:cli r:srv srv:eth0; do
        ip netns exec "${n%%:*}" ethtool -K "${n#*:}" tso off gso off gro off >/dev/null 2>&1
    done
    return 0
}

p_19_2_1() {
    lancia 1 || return
    local n q v c
    for n in cli r srv; do esiste_ns "$n" || { boccia "il namespace $n esiste" "non c'è"; return; }; done
    _senza_offload19
    q=$(ip netns exec r tc qdisc show dev cli 2>/dev/null)
    vero "verso cli r ritarda di $RIT" grep -q "delay ${RIT%ms}ms" <<<"$q"
    vero "verso cli r perde il $PERDITE dei pacchetti" grep -q "loss ${PERDITE}" <<<"$q"
    vero "verso cli r limita a 50 Mbit/s" grep -qE "rate 50Mbit" <<<"$q"
    vero "srv distanzia i pacchetti con la coda fq su eth0" \
        bash -c "ip netns exec srv tc qdisc show dev eth0 | grep -qE '^qdisc fq [0-9a-f]+: root'"
    read -r v c <<<"$(_confronto19)"
    vero "nonostante le perdite il backup da srv a cli va almeno il triplo di CUBIC ($v Mbit/s contro $c)" \
        test "$v" -ge $((3 * c))
    vero "e fa almeno 10 Mbit/s ($v Mbit/s)" test "$v" -ge 10
}

p_19_2_2() {
    local c v
    c=$(leggi_risposta cause | tr ',' ' ' | tr -s ' ' '\n' | grep -v '^$' | sort | paste -sd' ' -)
    uguale "le due cause" "$(tr ' ' '\n' <<<"$GUASTI2" | sort | paste -sd' ' -)" "$c"
    uguale "riparata sul posto, non rifatta da capo" si "$(_alias_intatti cli r srv)"
    esiste_ns srv || return
    vero "il collegamento è ancora quello del kit (50 ms, 100 Mbit/s verso cli)" \
        bash -c "ip netns exec r tc qdisc show dev cli | grep -q 'delay 50ms.*rate 100Mbit'"
    v=$(_backup19 40)
    vero "il backup da srv a cli arriva a 40 Mbit/s ($v Mbit/s)" test "$v" -ge 40
}

# ---- Lezione 3: code e priorità ---------------------------------------------------------

variante_19_3() {
    ottetto; X=$C
    local -a g=("marcatura filtro" "garanzia marcatura" "marcatura predefinita" "filtro garanzia" "filtro predefinita" "garanzia predefinita")
    caso 6; GUASTI3=${g[$C]}
}

# Le classi HTB hanno burst e cburst di 32 KB. Con quelli predefiniti (1600 byte) una classe
# da 10 Mbit/s ha bisogno di un timer ogni 1,3 ms: in una VM i timer arrivano tardi anche di
# 20 ms, la classe non dà la sua banda e la coda si allunga (video fino a 1 s di ritardo).
# 10 Mbit/s per 20 ms sono 25 KB.
BU19="burst 32k cburst 32k"

# Il collegamento da 10 Mbit/s fra r e cli, senza priorità: una classe HTB e una coda
# lunga quanto quella della scheda (mille pacchetti)
_collegamento19() {
    ip netns exec r tc qdisc replace dev cli root handle 1: htb default 1
    # shellcheck disable=SC2086
    ip netns exec r tc class add dev cli parent 1: classid 1:1 htb rate 10mbit ceil 10mbit $BU19
}

# La QoS documentata (problemi 0 e 2), con i guasti dati: srv marca EF la videochiamata
# (UDP verso la porta 5004); r mette EF nella classe 1:10 (5 Mbit/s garantiti, priorità
# 0) e il resto nella 1:20 (5 garantiti, priorità 1), tutte e due fino a 10. La priorità
# di HTB decide solo chi prende la banda avanzata: la garanzia deve bastare da sola.
# Sotto la 1:20 c'è fq_codel: con la coda di mille pacchetti il collegamento è pieno, ma gli
# scarti in fondo alla coda lasciano buchi che TCP riempie dopo secondi (backup a 3-4 Mbit/s).
_qos19() { # [GUASTI]
    local gu=${1:-} dscp=ef tos=0xb8 rate=5mbit ceil=10mbit def=20
    [[ $gu == *marcatura* ]] && dscp=af41
    [[ $gu == *filtro* ]] && tos=0xb4
    [[ $gu == *garanzia* ]] && rate=500kbit ceil=500kbit
    [[ $gu == *predefinita* ]] && def=10
    ip netns exec srv nft -f - <<EOF
table inet qos {
    chain uscita {
        type filter hook output priority 0; policy accept;
        udp dport 5004 ip dscp set $dscp
    }
}
EOF
    ip netns exec r tc qdisc replace dev cli root handle 1: htb default "$def"
    # shellcheck disable=SC2086
    ip netns exec r tc class add dev cli parent 1: classid 1:1 htb rate 10mbit ceil 10mbit $BU19
    ip netns exec r tc class add dev cli parent 1:1 classid 1:10 htb rate "$rate" ceil "$ceil" prio 0 $BU19
    ip netns exec r tc class add dev cli parent 1:1 classid 1:20 htb rate 5mbit ceil 10mbit prio 1 $BU19
    ip netns exec r tc qdisc add dev cli parent 1:20 handle 20: fq_codel
    ip netns exec r tc filter add dev cli parent 1: protocol ip prio 1 u32 match ip tos "$tos" 0xfc flowid 1:10
}

prepara_19_3() {
    serve iperf3 iperf3
    pulisci_rete
    variante "Le reti cominciano con 10.$X, come nella lezione 1." \
        "Previsioni: la loro rete si accende con  sudo ./prepara.sh 19 3 --seme $VSEME --prova" \
        "Problema 2: la rete del guasto si accende con  sudo ./prepara.sh 19 3 --seme $VSEME --guasto"
    _script_video19
    case ${PREPARA_OPZ:-} in
        --prova)
            _rete19
            _collegamento19
            leggimi "Rete accesa: cli - r - srv, con il collegamento da 10 Mbit/s fra r e cli (HTB, una classe sola)." ;;
        --guasto)
            _rete19
            _qos19 "$GUASTI3"
            _alias_lab cli r srv
            leggimi "Rete del problema 2 accesa: cli - r - srv, con la QoS del collega su r e su srv." ;;
    esac
}

# Il programma dei flussi della prova: «ricevi PROVA DURATA FILE PORTA...» in cli, «manda
# PROVA IP PORTA TOS PACCHETTI_AL_SECONDO BYTE DURATA» in srv. Ogni pacchetto porta il
# numero della prova (i pacchetti rimasti in coda da una prova di prima non contano), il
# suo numero e l'ora di partenza; i namespace hanno lo stesso orologio.
IFS= read -r -d '' _PY_VIDEO19 <<'PYEOF'
import socket, struct, sys, time, select
prova = int(sys.argv[2])
if sys.argv[1] == "manda":
    ip, porta, tos, pps, lun, durata = sys.argv[3], int(sys.argv[4]), int(sys.argv[5], 0), int(sys.argv[6]), int(sys.argv[7]), float(sys.argv[8])
    s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
    if tos: s.setsockopt(socket.IPPROTO_IP, socket.IP_TOS, tos)
    n, t0 = 0, time.time()
    while time.time() - t0 < durata:
        s.sendto(struct.pack("!IId", prova, n, time.time()) + b"v" * (lun - 16), (ip, porta))
        n += 1
        time.sleep(max(0, t0 + n / pps - time.time()))
    print(n)
else:
    durata, fn, porte = float(sys.argv[3]), sys.argv[4], [int(p) for p in sys.argv[5:]]
    ss = {}
    for p in porte:
        s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM); s.bind(("0.0.0.0", p)); ss[s] = p
    rit = {p: [] for p in porte}
    t0 = time.time()
    while time.time() - t0 < durata:
        r, _, _ = select.select(list(ss), [], [], 0.2)
        for s in r:
            d = s.recv(2048)
            if len(d) < 16: continue
            q, n, t = struct.unpack("!IId", d[:16])
            if q == prova: rit[ss[s]].append((time.time() - t) * 1000)
    with open(fn, "w") as f:
        for p in porte:
            v = sorted(rit[p])
            p95 = v[int(len(v) * 0.95) - 1] if v else 0
            f.write("%d %d %.1f\n" % (p, len(v), p95))
PYEOF

# _prova19: il backup (otto connessioni TCP da srv a cli) e intanto due flussi da 2
# Mbit/s verso cli: la videochiamata (porta 5004, senza marcatura: la mette srv) e un
# flusso già marcato EF da chi lo manda (porta 5006). Stampa «MBIT PERSI5004 P95_5004
# PERSI5006 P95_5006», con le perdite in pacchetti per mille e i ritardi in ms.
_prova19() {
    local pr ps pc pv m n1 n2 r q=$((RANDOM * 32768 + RANDOM))
    ip netns exec cli python3 -c "$_PY_VIDEO19" ricevi "$q" 8.5 "$BASE/video.txt" 5004 5006 </dev/null >/dev/null 2>&1 &
    pr=$!
    ip netns exec srv iperf3 -s -1 -p 5201 </dev/null >/dev/null 2>&1 &
    ps=$!
    sleep 0.5
    ip netns exec cli timeout 25 iperf3 -c "10.$X.91.10" -p 5201 -R -P 8 -t 9 -J </dev/null >"$BASE/backup.json" 2>/dev/null &
    pc=$!
    sleep 2
    ip netns exec srv python3 -c "$_PY_VIDEO19" manda "$q" "10.$X.19.10" 5004 0 208 1200 5 </dev/null >"$BASE/n1" 2>/dev/null &
    pv=$!
    n2=$(ip netns exec srv python3 -c "$_PY_VIDEO19" manda "$q" "10.$X.19.10" 5006 0xb8 208 1200 5 </dev/null 2>/dev/null)
    wait "$pv" "$pr" "$pc" 2>/dev/null
    kill "$ps" 2>/dev/null
    wait "$ps" 2>/dev/null
    n1=$(cat "$BASE/n1" 2>/dev/null)
    m=$(python3 -c 'import json, sys
try: print(int(json.load(open(sys.argv[1]))["end"]["sum_received"]["bits_per_second"] / 1e6))
except Exception: print(0)' "$BASE/backup.json")
    r=$(awk -v a="${n1:-0}" -v b="${n2:-0}" '$1 == 5004 { p1 = (a > 0 ? int((a - $2) * 1000 / a) : 1000); r1 = $3; if (p1 < 0) p1 = 0 }
        $1 == 5006 { p2 = (b > 0 ? int((b - $2) * 1000 / b) : 1000); r2 = $3; if (p2 < 0) p2 = 0 }
        END { printf "%d %s %d %s", p1, r1, p2, r2 }' "$BASE/video.txt" 2>/dev/null)
    echo "$m ${r:-1000 9999 1000 9999}"
}

# Lo script dei flussi, per provare a mano (Previsioni e controlli)
_script_video19() {
    cat >dati/prova.sh <<EOF
#!/usr/bin/env bash
# La prova del correttore: il backup (otto connessioni TCP da srv a cli, per 9 secondi)
# e intanto, per 5 secondi, due flussi da 2 Mbit/s verso cli: la videochiamata (UDP
# 5004, senza marcatura) e un flusso UDP 5006 già marcato EF da chi lo manda.
# Stampa: Mbit/s del backup, perdite (per mille) e ritardo (ms, 95 per cento dei
# pacchetti sotto) della porta 5004, perdite e ritardo della porta 5006.
. "$RADICE/lib/comune.sh"
for f in "$RADICE"/moduli/m[0-9][0-9].sh; do . "\$f"; done
X=$X
BASE=\$(mktemp -d)
_prova19
rm -rf "\$BASE"
EOF
    chmod +x dati/prova.sh
}

# _voto19 «MBIT PERSI5004 P95_5004 PERSI5006 P95_5006»: quante soglie rispetta una prova,
# da 0 a 4 (le stesse di _controlli_video19)
_voto19() {
    awk '{ print ($1 >= 5) + ($2 <= 10) + ($3 <= 30) + ($4 <= 10 && $5 <= 30) }' <<<"$1"
}

# I controlli della videochiamata (problemi 1 e 2): fino a tre prove, conta la migliore
_controlli_video19() {
    local i o m p1 r1 p2 r2 voto meglio="" max=-1
    for i in 1 2 3; do
        o=$(_prova19)
        voto=$(_voto19 "$o")
        ((voto > max)) && { max=$voto; meglio=$o; }
        ((max == 4)) && break
    done
    read -r m p1 r1 p2 r2 <<<"$meglio"
    vero "il backup usa ancora il collegamento ($m Mbit/s, almeno 5)" test "${m:-0}" -ge 5
    vero "la videochiamata non perde pacchetti (${p1:-?} per mille, al massimo 10)" test "${p1:-1000}" -le 10
    vero "la videochiamata arriva in fretta (${r1:-?} ms per il 95 per cento, al massimo 30)" \
        awk -v r="${r1:-9999}" 'BEGIN { exit !(r <= 30) }'
    vero "anche un flusso marcato EF da chi lo manda passa davanti (${p2:-?} per mille, ${r2:-?} ms)" \
        awk -v p="${p2:-1000}" -v r="${r2:-9999}" 'BEGIN { exit !(p <= 10 && r <= 30) }'
}

p_19_3_1() {
    lancia 1 || return
    local n
    for n in cli r srv; do esiste_ns "$n" || { boccia "il namespace $n esiste" "non c'è"; return; }; done
    vero "fra r e cli il collegamento è da 10 Mbit/s" \
        bash -c "ip netns exec r tc class show dev cli | grep -q 'ceil 10Mbit'"
    uguale "ogni classe ha burst e cburst di 32 KB" "" \
        "$(ip netns exec r tc class show dev cli | grep '^class htb' | grep -v 'burst 32Kb cburst 32Kb' | awk '{ print $3 }' | paste -sd' ' -)"
    _controlli_video19
}

p_19_3_2() {
    local c
    c=$(leggi_risposta cause | tr ',' ' ' | tr -s ' ' '\n' | grep -v '^$' | sort | paste -sd' ' -)
    uguale "le due cause" "$(tr ' ' '\n' <<<"$GUASTI3" | sort | paste -sd' ' -)" "$c"
    uguale "riparata sul posto, non rifatta da capo" si "$(_alias_intatti cli r srv)"
    esiste_ns r || return
    _controlli_video19
}
