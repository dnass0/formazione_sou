# shellcheck shell=bash
# Strumenti comuni del kit di reti: li caricano prepara.sh e verifica.sh.
# Non contiene soluzioni: solo il generatore delle varianti, la pulizia dei
# namespace e le prove (chi raggiunge chi, per quale strada, cosa passa sul filo).

export LC_ALL=C
PASSATE=0
FALLITE=0
export UTENTE=${SUDO_USER:-$(id -un)}

# ---- Esiti -----------------------------------------------------------------

passa() { PASSATE=$((PASSATE + 1)); printf '  ok    %s\n' "$1"; }
boccia() {
    FALLITE=$((FALLITE + 1))
    printf '  NO    %s\n' "$1"
    shift
    local r
    for r in "$@"; do printf '        %s\n' "$r"; done
}
nota() { printf '  nota  %s\n' "$1"; }

# uguale DESCRIZIONE ATTESO OTTENUTO
uguale() {
    if [[ $3 == "$2" ]]; then
        passa "$1"
    elif [[ $2$3 == *$'\n'* ]]; then
        boccia "$1" "--- atteso ---" "${2:-(niente)}" "--- ottenuto ---" "${3:-(niente)}"
    else
        boccia "$1" "atteso:   ${2:-(niente)}" "ottenuto: ${3:-(niente)}"
    fi
}

# vero DESCRIZIONE COMANDO...: passa se il comando esce con 0
vero() {
    local d=$1
    shift
    if "$@" >/dev/null 2>&1; then passa "$d"; else boccia "$d" "non è così"; fi
}

# falso DESCRIZIONE COMANDO...: passa se il comando fallisce
falso() {
    local d=$1
    shift
    if "$@" >/dev/null 2>&1; then boccia "$d" "invece ci riesce"; else passa "$d"; fi
}

serve_root() {
    if ((EUID != 0)); then
        echo "Il kit di reti crea e distrugge namespace di rete: lancialo con sudo." >&2
        exit 2
    fi
}

# ---- Risposte --------------------------------------------------------------

# Forma normale di una risposta: minuscole, spazi in testa e in coda tolti,
# spazi interni ridotti a uno.
norm() { printf '%s' "$1" | tr '[:upper:]' '[:lower:]' | sed 's/^[[:space:]]*//; s/[[:space:]]*$//; s/[[:space:]][[:space:]]*/ /g'; }

impronta() { printf '%s' "$(norm "$1")" | sha256sum | cut -c1-16; }

# leggi_risposta CHIAVE [FILE]: il valore di «chiave: valore», in forma normale
leggi_risposta() {
    local f=${2:-$L/risposte.txt}
    norm "$(sed -n "s/^$1:[[:space:]]*//p" "$f" 2>/dev/null | head -n 1)"
}

# risposta CHIAVE VALORE...: confronta con i valori accettati, calcolati al
# momento dalla variante (nessuna risposta scritta nel kit).
risposta() {
    local k=$1 v a
    shift
    v=$(leggi_risposta "$k")
    if [[ -z $v ]]; then
        boccia "$k" "manca la riga «$k: ...» in risposte.txt"
        return 1
    fi
    for a in "$@"; do
        if [[ $v == "$(norm "$a")" ]]; then
            passa "$k"
            return 0
        fi
    done
    boccia "$k" "«$v» non è la risposta attesa"
    return 1
}

# risposta_h CHIAVE IMPRONTA...: per le risposte fisse, il kit conosce solo
# le impronte sha256 (prime 16 cifre) della forma normale.
risposta_h() {
    local k=$1 v h a
    shift
    v=$(leggi_risposta "$k")
    if [[ -z $v ]]; then
        boccia "$k" "manca la riga «$k: ...» in risposte.txt"
        return 1
    fi
    h=$(impronta "$v")
    for a in "$@"; do
        if [[ $h == "$a" ]]; then
            passa "$k"
            return 0
        fi
    done
    boccia "$k" "«$v» non è la risposta attesa"
    return 1
}

# ---- Varianti --------------------------------------------------------------

# Generatore pseudocasuale scritto qui (non $RANDOM), così la stessa variante
# esce uguale con ogni versione di bash. «caso N» mette in C un numero da 0 a N-1.
SEME=1
semina() { SEME=$(( ($1 % 2147483647) + 1 )); }
caso() {
    SEME=$(( (SEME * 48271) % 2147483647 ))
    C=$(( SEME % $1 ))
}

# Il seme della lezione preparata, salvato da prepara.sh accanto ai tuoi file.
leggi_seme() {
    if [[ ! -f $L/.seme ]]; then
        echo "Manca $L/.seme: lancia prima  sudo ./prepara.sh $MM $LL" >&2
        exit 2
    fi
    VSEME=$(cat "$L/.seme")
    semina "$VSEME"
}

# Due numeri da 1 a 254 diversi da quelli dati: per costruire reti 10.A.B.0/24.
ottetto() { caso 250; C=$((C + 2)); }

# Un indirizzo MAC amministrato localmente (secondo bit del primo byte a 1).
mac_da() { printf '02:00:5e:%02x:%02x:%02x' $(( $1 % 256 )) $(( $2 % 256 )) $(( $3 % 256 )); }

# ---- Namespace -------------------------------------------------------------

# Tutta la rete del lab vive nei namespace: la pulizia ferma i processi che ci
# girano dentro e cancella tutti i namespace con nome, e le loro interfacce.
# La VM «reti» è dedicata al lab: nel namespace principale non si tocca niente.
pulisci_rete() {
    local ns p
    for ns in $(ip netns list 2>/dev/null | awk '{print $1}'); do
        for p in $(ip netns pids "$ns" 2>/dev/null); do kill "$p" 2>/dev/null; done
    done
    sleep 0.2
    for ns in $(ip netns list 2>/dev/null | awk '{print $1}'); do
        for p in $(ip netns pids "$ns" 2>/dev/null); do kill -9 "$p" 2>/dev/null; done
        ip netns del "$ns" 2>/dev/null
        # le cartelle di FRRouting del namespace, se il kit le aveva create (moduli 12 e 13)
        if [[ -d /run/frr/$ns || -f /etc/frr/$ns/.lab ]]; then frr_ferma "$ns"; fi
    done
    # demoni del kit rimasti senza namespace (se il namespace è stato cancellato a mano)
    pkill -f -- '^(/usr/s?bin/)?(dnsmasq|dhclient) .*(-pf |--pid-file=)/run/lab-reti-' 2>/dev/null
    rm -rf /etc/netns
    # le concessioni DHCP: anche quelle di fabbrica. Ogni rete nuova ha indirizzi fisici nuovi: dhclient
    # chiederebbe per 10-15 s l'indirizzo del giro prima, e dnsmasq finirebbe quelli da dare
    rm -f /var/lib/dhclient/{lab-*,dhclient}.leases /var/lib/dnsmasq/{lab-*,dnsmasq}.leases /tmp/lab-reti-*.leases 2>/dev/null
    return 0
}

in_ns() { local ns=$1; shift; ip netns exec "$ns" "$@"; }
esiste_ns() { [[ -e /run/netns/$1 ]]; }

# Il namespace che possiede un indirizzo IP (v4 o v6), oppure «?».
ns_di() {
    local ip=$1 ns
    for ns in $(ip netns list 2>/dev/null | awk '{print $1}'); do
        if ip -n "$ns" -o addr show 2>/dev/null | awk '{print $4}' | sed 's,/.*,,' | grep -qixF -- "$ip"; then
            echo "$ns"
            return 0
        fi
    done
    echo "?"
}

# raggiunge NS IP: una risposta a un ping entro un secondo (due tentativi:
# il primo può perdersi mentre ARP o NDP cercano il vicino)
raggiunge() {
    in_ns "$1" ping -n -c1 -W1 "$2" >/dev/null 2>&1 || in_ns "$1" ping -n -c1 -W1 "$2" >/dev/null 2>&1
}

# prova_raggiunge NS IP NOME: prova con esito
prova_raggiunge() {
    if ! esiste_ns "$1"; then boccia "$1 raggiunge $3 ($2)" "il namespace $1 non esiste"; return; fi
    if raggiunge "$1" "$2"; then passa "$1 raggiunge $3 ($2)"; else boccia "$1 raggiunge $3 ($2)" "nessuna risposta al ping"; fi
}
prova_non_raggiunge() {
    if ! esiste_ns "$1"; then boccia "$1 non raggiunge $3 ($2)" "il namespace $1 non esiste"; return; fi
    if raggiunge "$1" "$2"; then boccia "$1 non raggiunge $3 ($2)" "invece risponde"; else passa "$1 non raggiunge $3 ($2)"; fi
}

# salti NS IP: la strada verso IP, come elenco di namespace, scoperta con ping
# a TTL crescente: chi manda «tempo scaduto» al salto k è il k-esimo router.
salti() {
    local ns=$1 ip=$2 t out h r=()
    for t in 1 2 3 4 5 6 7 8; do
        out=$(in_ns "$ns" ping -n -c1 -W1 -t "$t" "$ip" 2>/dev/null)
        if grep -q 'bytes from' <<<"$out"; then
            r+=("$(ns_di "$ip")")
            break
        fi
        h=$(sed -nE 's/^From ([0-9a-fA-F.:]+)(%[^ ]*)?( \([^)]*\))?:? icmp_seq=[0-9]+ Time (to live exceeded|exceeded).*/\1/p' <<<"$out" | head -n 1)
        if [[ -z $h ]]; then
            r+=("?")
            break
        fi
        r+=("$(ns_di "$h")")
    done
    echo "${r[*]}"
}

# prova_strada NS IP "ATTESA": la strada è quella attesa (namespace attraversati)
prova_strada() {
    local s
    s=$(salti "$1" "$2")
    uguale "strada da $1 verso $2" "$3" "$s"
}

# ---- Lo script dello studente ----------------------------------------------

# lancia N: ripulisce i namespace e lancia pN.sh da zero, come root, con un tempo
# massimo. L'uscita va su file: un servizio lasciato in sottofondo terrebbe
# aperta una pipe e bloccherebbe il correttore.
LIMITE=${LIMITE:-60}
lancia() {
    local f=$L/p$1.sh t0
    if [[ ! -f $f ]]; then
        boccia "p$1.sh esiste" "manca $f"
        return 1
    fi
    pulisci_rete
    t0=$SECONDS
    (cd "$L" && timeout "$LIMITE" bash "$f" >"$BASE/uscita" 2>"$BASE/errori" </dev/null)
    RC=$?
    # 124 è il codice di timeout, ma può venire anche da un timeout dentro lo script: conta il tempo
    if ((RC == 124 && SECONDS - t0 >= LIMITE)); then
        boccia "p$1.sh finisce entro ${LIMITE}s" "è rimasto appeso: un servizio va lanciato in sottofondo?"
        return 1
    fi
    if ((RC != 0)); then
        ((RC == 124)) && RC="124 (un comando lanciato con timeout, dentro lo script, è scaduto)"
        boccia "p$1.sh esce con 0" "codice $RC" "--- stderr ---" "$(tail -n 5 "$BASE/errori")"
        return 1
    fi
    passa "p$1.sh costruisce la rete da zero (codice 0)"
    sleep "${ATTESA:-0.5}"
    return 0
}

# ---- Catture ---------------------------------------------------------------

# cattura_avvia NS INTERFACCIA FILE FILTRO...: tcpdump in sottofondo su un file
# pcap; torna solo quando tcpdump dice «listening on», cioè ascolta davvero
# (l'intestazione del file la scrive prima di essere pronto).
cattura_avvia() {
    local ns=$1 i=$2 k log
    CATTURA=$3
    shift 3
    rm -f "$CATTURA"
    log=$(mktemp)
    ip netns exec "$ns" tcpdump -Z root --immediate-mode -i "$i" -nn -U -s 0 -w "$CATTURA" "$@" >/dev/null 2>"$log" &
    CATTURA_PID=$!
    for k in $(seq 1 50); do
        grep -q 'listening on' "$log" && break
        sleep 0.1
    done
    rm -f "$log"
    sleep 0.3
}
cattura_ferma() {
    sleep "${1:-0.5}"
    kill "$CATTURA_PID" 2>/dev/null
    wait "$CATTURA_PID" 2>/dev/null
    return 0
}
# cattura_leggi OPZIONI...: le righe della cattura, lette da tcpdump
cattura_leggi() { tcpdump -nn -r "$CATTURA" "$@" 2>/dev/null; }

# righe_previsione FILE: le righe utili di un file di previsione, in forma normale
righe_previsione() {
    [[ -f $1 ]] || return 1
    local r
    while IFS= read -r r || [[ -n $r ]]; do
        r=${r%%#*}
        r=$(norm "$r")
        [[ -n $r ]] && printf '%s\n' "$r"
    done <"$1"
}

# confronta_filo DESCRIZIONE FILE_PREVISIONE ATTESO: confronta la sequenza
# prevista con quella vista sul filo. Se sbaglia, dice solo da quale riga.
confronta_filo() {
    local d=$1 f=$2 visto=$3 previsto i
    if [[ ! -f $f ]]; then
        boccia "$d" "manca $(basename "$f")"
        return 1
    fi
    previsto=$(righe_previsione "$f")
    visto=$(tr "[:upper:]" "[:lower:]" <<<"$visto")
    if [[ $previsto == "$visto" ]]; then
        passa "$d"
        return 0
    fi
    local -a a b
    mapfile -t a <<<"$previsto"
    mapfile -t b <<<"$visto"
    for ((i = 0; i < ${#a[@]} || i < ${#b[@]}; i++)); do
        [[ ${a[i]:-} == "${b[i]:-}" ]] || break
    done
    boccia "$d" "le prime $i righe coincidono con ciò che passa sul filo; dalla riga $((i + 1)) no" \
        "il filo ha ${#b[@]} righe, la tua previsione ${#a[@]}"
    return 1
}

# ---- Byte a byte -----------------------------------------------------------

# esadecimale: stampa i byte (in un file binario o da stdin) come le righe di
# un analizzatore: posizione, 16 byte in esadecimale.
esadecimale() { od -An -tx1 -v -w16 "$@" | awk '{printf "%04x  %s\n", (NR-1)*16, substr($0,2)}'; }

# ---- Lettura del filo ------------------------------------------------------

# mappa_nomi: «indirizzo nome» per ogni MAC e ogni IP di ogni namespace, così
# una cattura si può riscrivere con i nomi delle macchine.
mappa_nomi() {
    local ns
    for ns in $(ip netns list 2>/dev/null | awk '{print $1}'); do
        ip -n "$ns" -o link show 2>/dev/null | awk -v n="$ns" '/link\/ether/ {for (i = 1; i <= NF; i++) if ($i == "link/ether") print $(i + 1), n}'
        ip -n "$ns" -o addr show 2>/dev/null | awk -v n="$ns" '$3 == "inet" || $3 == "inet6" {sub("/.*", "", $4); print $4, n}'
    done
    echo "ff:ff:ff:ff:ff:ff tutti"
    echo "255.255.255.255 tutti"
}

# filo_l2 FILE_PCAP: una riga «tipo da a» per ogni frame ARP e ICMP (eco),
# con i nomi delle macchine al posto dei MAC. Il resto (IPv6, LLDP...) è rumore.
filo_l2() {
    local mappa
    mappa=$(mappa_nomi)
    tcpdump -nn -e -r "$1" 2>/dev/null | awk -v mappa="$mappa" '
        BEGIN { n = split(mappa, r, "\n"); for (i = 1; i <= n; i++) { split(r[i], c, " "); nome[c[1]] = c[2] } }
        function chi(m) { return (m in nome) ? nome[m] : "?" }
        {
            da = chi($2); a = $4; sub(",$", "", a); a = chi(a)
            if ($0 ~ /Request who-has/) print "arp-richiesta", da, a
            else if ($0 ~ /Reply [^ ]* is-at/) print "arp-risposta", da, a
            else if ($0 ~ /ICMP echo request/) print "icmp-richiesta", da, a
            else if ($0 ~ /ICMP echo reply/) print "icmp-risposta", da, a
        }'
}

# filo_l3 FILE_PCAP: una riga «tipo da a ttl=N» per ogni pacchetto ICMP, con i
# nomi dei namespace al posto degli IP. Le copie del pacchetto originale che
# ICMP riporta dentro i messaggi d'errore non contano.
filo_l3() {
    local mappa
    mappa=$(mappa_nomi)
    tcpdump -nn -v -r "$1" icmp 2>/dev/null | awk -v mappa="$mappa" '
        BEGIN { n = split(mappa, r, "\n"); for (i = 1; i <= n; i++) { split(r[i], c, " "); nome[c[1]] = c[2] } }
        function chi(x) { return (x in nome) ? nome[x] : "?" }
        /^[0-9]/ { ttl = ""; if (match($0, /ttl [0-9]+/)) ttl = substr($0, RSTART + 4, RLENGTH - 4); vuole = 1; next }
        vuole && /^    [0-9]/ {
            vuole = 0
            da = chi($1); a = $3; sub(":$", "", a); a = chi(a)
            if ($0 ~ /echo request/) t = "icmp-richiesta"
            else if ($0 ~ /echo reply/) t = "icmp-risposta"
            else if ($0 ~ /time exceeded/) t = "icmp-tempo-scaduto"
            else if ($0 ~ /unreachable/) t = "icmp-irraggiungibile"
            else t = "icmp-altro"
            print t, da, a, "ttl=" ttl
        }'
}

# ---- Costruire le reti del kit ---------------------------------------------

# nodo NOME...: namespace con lo accesa e IPv6 spento (catture senza rumore)
nodo() {
    local n
    for n in "$@"; do
        ip netns add "$n"
        ip -n "$n" link set lo up
        in_ns "$n" sysctl -qw net.ipv6.conf.all.disable_ipv6=1 net.ipv6.conf.default.disable_ipv6=1 2>/dev/null || true
    done
}
# router NOME...: come nodo, con l'inoltro IPv4 acceso
router() {
    local n
    for n in "$@"; do
        nodo "$n"
        in_ns "$n" sysctl -qw net.ipv4.ip_forward=1
    done
}
# cavo NS1 IF1 IP1/P NS2 IF2 IP2/P: un cavo veth acceso, con gli indirizzi
# (un indirizzo «-» lascia l'interfaccia senza IP)
cavo() {
    ip -n "$1" link add "$2" type veth peer name "$5" netns "$4"
    if [[ $3 != - ]]; then ip -n "$1" addr add "$3" dev "$2"; fi
    if [[ $6 != - ]]; then ip -n "$4" addr add "$6" dev "$5"; fi
    # «dev» davanti al nome: un'interfaccia chiamata per esempio «a» non va letta come «address»
    ip -n "$1" link set dev "$2" up
    ip -n "$4" link set dev "$5" up
}

# ---- FRRouting nei namespace (moduli 12 e 13) ---------------------------------
# Ogni namespace ha i suoi demoni di FRRouting: file e socket stanno in
# /etc/frr/NS e /run/frr/NS (il «pathspace» di FRR), e vtysh -N NS parla con loro.

# La cartella dei demoni: /usr/libexec/frr su Rocky, /usr/lib/frr su Debian
frr_dir() {
    local d
    for d in /usr/libexec/frr /usr/lib/frr; do
        if [[ -x $d/zebra ]]; then
            echo "$d"
            return 0
        fi
    done
    return 1
}

# frr_avvia NS [DEMONE...]: zebra più i demoni dati (di default ospfd), dentro NS
frr_avvia() {
    local ns=$1 dir d i
    shift
    [[ $ns =~ ^[A-Za-z0-9_-]+$ ]] || { echo "Nome di namespace non valido: $ns" >&2; return 1; }
    dir=$(frr_dir) || { echo "Manca FRRouting (pacchetto frr): rilancia il provisioning" >&2; return 1; }
    esiste_ns "$ns" || { echo "Il namespace $ns non esiste" >&2; return 1; }
    install -d -o frr -g frr -m 0755 "/run/frr/$ns" "/etc/frr/$ns"
    : >"/etc/frr/$ns/.lab"
    [[ -f /etc/frr/$ns/vtysh.conf ]] || install -o frr -g frr -m 0640 /dev/null "/etc/frr/$ns/vtysh.conf"
    for d in zebra "${@:-ospfd}"; do
        [[ -x $dir/$d ]] || { echo "Manca il demone $d" >&2; return 1; }
        [[ -f /run/frr/$ns/$d.pid ]] && kill -0 "$(cat "/run/frr/$ns/$d.pid")" 2>/dev/null && continue
        # -d: in sottofondo; -N: il pathspace; -P 0: niente porta TCP per la console
        ip netns exec "$ns" "$dir/$d" -d -N "$ns" -P 0 </dev/null >/dev/null 2>&1 || { echo "$d non parte in $ns" >&2; return 1; }
        if [[ $d == zebra ]]; then
            for i in $(seq 1 50); do
                [[ -S /run/frr/$ns/zserv.api ]] && break
                sleep 0.1
            done
        fi
    done
    for i in $(seq 1 50); do
        vtysh -N "$ns" -c 'show version' >/dev/null 2>&1 && return 0
        sleep 0.1
    done
    echo "vtysh non risponde in $ns" >&2
    return 1
}

# frr_ferma NS: spegne i demoni di NS e cancella le sue cartelle
frr_ferma() {
    local ns=$1 f
    [[ $ns =~ ^[A-Za-z0-9_-]+$ ]] || return 1
    for f in /run/frr/"$ns"/*.pid; do
        [[ -f $f ]] && kill "$(cat "$f")" 2>/dev/null
    done
    sleep 0.3
    [[ -f /etc/frr/$ns/.lab ]] && rm -rf "/etc/frr/$ns"
    rm -rf "/run/frr/$ns"
    return 0
}

# frr_conf NS RIGA...: righe di configurazione, come scritte dopo «configure terminal»
frr_conf() {
    local ns=$1 r
    local -a a=(-c 'configure terminal')
    shift
    for r in "$@"; do a+=(-c "$r"); done
    vtysh -N "$ns" "${a[@]}" >/dev/null
}
