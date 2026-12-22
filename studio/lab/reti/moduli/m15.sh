# shellcheck shell=bash
# shellcheck disable=SC2034,SC2154,SC2153,SC2119,SC2120  # variabili condivise; argomenti dati dagli script in dati/
# Modulo 15 — DNS a fondo. Lezione 1: la gerarchia. Lezione 2: ricorsione e cache.
# Lezione 3: DNSSEC. I server autoritativi sono named (BIND), il risolutore è
# unbound; ognuno lavora in un namespace con i file in /run/lab-dns/NOME.

VIVE_15_2="2"
VIVE_15_3="2"

# ---- Comuni ------------------------------------------------------------------

_dir15() { echo "/run/lab-dns/$1"; }

# filo_dns15 FILE_PCAP NOME: le domande per NOME e le loro risposte, in ordine:
# «domanda DA A tipo nome» e «risposta DA A esito risposte=N aa=si|no»
filo_dns15() {
    local mappa
    mappa=$(mappa_nomi)
    tcpdump -nn -r "$1" udp port 53 2>/dev/null | python3 -c '
import re, sys
mappa = dict(r.split(" ", 1) for r in sys.argv[1].splitlines() if " " in r)
cerca = sys.argv[2].lower().rstrip(".")
chi = lambda ip: mappa.get(ip, "?")
aperte = {}
for riga in sys.stdin:
    m = re.search(r"IP (\d+\.\d+\.\d+\.\d+)\.(\d+) > (\d+\.\d+\.\d+\.\d+)\.(\d+): (\d+)\+?%? (?:\[\w+\] )?(\w+)\? (\S+?)\.? ", riga)
    if m:
        s, sp, d, dp, i, t, n = m.groups()
        if n.lower().rstrip(".") == cerca:
            aperte[(s, sp, d, dp, i)] = True
            print("domanda", chi(s), chi(d), t.lower(), n.lower().rstrip("."))
        continue
    m = re.search(r"IP (\d+\.\d+\.\d+\.\d+)\.(\d+) > (\d+\.\d+\.\d+\.\d+)\.(\d+): (\d+)((?: [A-Za-z]+)?)(\*?)-?\|? (\d+)/(\d+)/(\d+)", riga)
    if m:
        s, sp, d, dp, i, rc, aa, an = m.groups()[:8]
        if aperte.pop((d, dp, s, sp, i), None):
            print("risposta", chi(s), chi(d), (rc.strip() or "noerror").lower(), "risposte=" + an, "aa=" + ("si" if aa else "no"))
' "$mappa" "$2"
}

# _dig15 DA SERVER NOME TIPO [OPZIONI...]: la domanda, fatta dal namespace DA
_dig15() {
    local da=$1 srv=$2 n=$3 t=$4
    shift 4
    ip netns exec "$da" dig "@$srv" "$n" "$t" +time=2 +tries=1 "$@" 2>/dev/null
}
# Le parti di un'uscita di dig
dig_stato() { sed -n 's/.*status: \([A-Z]*\).*/\1/p' <<<"$1" | head -n 1 | tr '[:upper:]' '[:lower:]'; }
dig_flag() { if grep -q "^;; flags:[^;]* $2[ ;]" <<<"$1"; then echo si; else echo no; fi; }
# dig_risposte USCITA: le righe della sezione ANSWER, «nome tipo dato» (senza TTL)
dig_risposte() {
    awk '/^;; ANSWER SECTION:/ {s = 1; next} /^$/ {s = 0} s && !/^;/ {d = $5; for (i = 6; i <= NF; i++) d = d " " $i; print tolower($1), $4, tolower(d)}' <<<"$1"
}
dig_ttl() { awk '/^;; ANSWER SECTION:/ {s = 1; next} s && !/^;/ {print $2; exit}' <<<"$1"; }

# _rete_15 [senza NOME...]: lo switch sw e i namespace della gerarchia, 10.X.53.0/24
# (radice .1, tld .2, auth .3, ris .4, cli .10); cli usa ris come risolutore.
_rete_15() {
    local x=10.$X n k
    nodo sw
    ip -n sw link add br0 type bridge
    ip -n sw link set br0 up
    for n in radice:1 tld:2 auth:3 ris:4 cli:10; do
        k=${n#*:}; n=${n%:*}
        nodo "$n"
        cavo "$n" eth0 "$x.53.$k/24" sw "p-$n" -
        ip -n sw link set dev "p-$n" master br0
    done
    _risolutore cli "$x.53.4"
}

# _named NS ZONA FILE [ZONA FILE...]: named autoritativo in NS (lavora come root, con
# i file nella sua cartella), senza ricorsione
_named() {
    local ns=$1 d ip
    d=$(_dir15 "$ns")
    ip=$(ip -n "$ns" -4 -o addr show dev eth0 | awk '{print $4}' | cut -d/ -f1)
    shift
    mkdir -p "$d"
    {
        echo "options {"
        echo "    directory \"$d\"; pid-file \"$d/named.pid\"; session-keyfile \"$d/session.key\";"
        echo "    managed-keys-directory \"$d\"; listen-on { $ip; }; listen-on-v6 { none; };"
        echo "    recursion no; allow-query { any; }; dnssec-validation no;"
        echo "};"
        while (($# >= 2)); do
            echo "zone \"$1\" { type master; file \"$d/$2\"; };"
            shift 2
        done
    } >"$d/named.conf"
    ip netns exec "$ns" named -4 -c "$d/named.conf" </dev/null >/dev/null 2>&1
}
# _ricarica NS: named rilegge le sue zone
_ricarica() { kill -HUP "$(cat "$(_dir15 "$1")/named.pid" 2>/dev/null)" 2>/dev/null; sleep 1; }

# _unbound NS [ANCORA]: il risolutore del kit, con i suggerimenti della radice finta;
# con un file di ancora (trust anchor) valida anche DNSSEC
_unbound() {
    local ns=$1 d x=10.$X
    d=$(_dir15 "$ns")
    mkdir -p "$d"
    printf '%s\n' ".  3600000  IN  NS  ns.radice." "ns.radice.  3600000  IN  A  $x.53.1" >"$d/root.hints"
    {
        echo "server:"
        echo "    interface: $x.53.4"
        echo "    access-control: $x.53.0/24 allow"
        echo "    do-ip6: no"
        echo "    username: \"\""
        echo "    chroot: \"\""
        echo "    directory: \"$d\""
        echo "    pidfile: \"$d/unbound.pid\""
        echo "    root-hints: \"$d/root.hints\""
        echo "    qname-minimisation: no"
        echo "    use-syslog: no"
        if [[ -n ${2:-} ]]; then
            echo "    module-config: \"validator iterator\""
            echo "    trust-anchor-file: \"$2\""
        else
            echo "    module-config: \"iterator\""
        fi
    } >"$d/unbound.conf"
    ip netns exec "$ns" unbound -c "$d/unbound.conf" </dev/null >/dev/null 2>&1
    sleep 0.5
}

# Le zone del kit
_zona_radice() {
    local x=10.$X
    printf '%s\n' "\$TTL 86400" \
        ". IN SOA ns.radice. admin.radice. 1 3600 600 86400 300" \
        ". IN NS ns.radice." "ns.radice. IN A $x.53.1" \
        "lab. IN NS ns.lab." "ns.lab. IN A $x.53.2"
}
_zona_lab() { # [COLLA [NS_DELEGATO]]
    local x=10.$X colla=${1:-10.$X.53.3} ns=${2:-ns1.azienda.lab.}
    printf '%s\n' "\$TTL 86400" \
        "lab. IN SOA ns.lab. admin.lab. 1 3600 600 86400 300" \
        "lab. IN NS ns.lab." "ns.lab. IN A $x.53.2" \
        "azienda.lab. IN NS $ns"
    [[ $ns == ns1.azienda.lab. ]] && echo "ns1.azienda.lab. IN A $colla"
    [[ $ns == ns2.azienda.lab. ]] && echo "ns2.azienda.lab. IN A $colla"
    return 0
}
# La zona documentata di azienda.lab: i valori vengono dalla variante (W, P, PRI)
_zona_azienda() {
    local x=10.$X
    printf '%s\n' "\$TTL 3600" \
        "@ IN SOA ns1.azienda.lab. admin.azienda.lab. 2026120101 3600 600 86400 300" \
        "@ IN NS ns1.azienda.lab." "ns1 IN A $x.53.3" \
        "www 300 IN A $x.80.$W" "posta IN A $x.80.$P" \
        "@ IN MX $PRI posta.azienda.lab." "intranet IN CNAME www.azienda.lab."
}

# _gerarchia SENZA: accende radice e tld del kit, più auth e ris del kit tranne quello
# dato («auth» o «ris»), che resta un namespace vuoto con il suo indirizzo
_gerarchia() {
    local x=10.$X d
    _pulisci_15
    _rete_15
    d=$(_dir15 radice); mkdir -p "$d"; _zona_radice >"$d/radice.zona"; _named radice . radice.zona
    d=$(_dir15 tld); mkdir -p "$d"; _zona_lab >"$d/lab.zona"; _named tld lab. lab.zona
    if [[ ${1:-} != auth ]]; then
        d=$(_dir15 auth); mkdir -p "$d"; _zona_azienda >"$d/azienda.zona"; _named auth azienda.lab. azienda.zona
    fi
    if [[ ${1:-} != ris ]]; then _unbound ris; fi
    sleep 1
}

# Lo script della gerarchia per lo studente (in dati/, lanciato dal suo pN.sh)
_script_gerarchia() { # SENZA
    cat >dati/gerarchia.sh <<EOF
#!/usr/bin/env bash
# Costruisce la gerarchia del kit (radice, lab., e $([[ $1 == auth ]] && echo "il risolutore ris" || echo "il server di azienda.lab.")),
# con il namespace $1 vuoto ma già collegato. Non è la tua parte: lancialo per primo
# dal tuo script, con  bash dati/gerarchia.sh
. "$RADICE/lib/comune.sh"
for f in "$RADICE"/moduli/m[0-9][0-9].sh; do . "\$f"; done
X=$X W=$W P=$P PRI=$PRI
_gerarchia $1
EOF
    chmod +x dati/gerarchia.sh
}

_pulisci_15() { rm -rf /run/lab-dns 2>/dev/null; return 0; }

variante_15_1() {
    ottetto; X=$C
    caso 200; W=$((C + 10))
    caso 200; P=$((C + 10)); ((P == W)) && P=$((P + 1))
    local -a pr=(5 10 20)
    caso 3; PRI=${pr[$C]}
}

# ---- Lezione 1: la gerarchia --------------------------------------------------

prepara_15_1() {
    serve named bind
    serve dig bind-utils
    pulisci_rete; _pulisci_15
    _script_gerarchia auth
    variante "Le reti cominciano con 10.$X (la gerarchia è in 10.$X.53.0/24)." \
        "Zona azienda.lab.: www 300 s -> 10.$X.80.$W, posta -> 10.$X.80.$P, MX $PRI posta, intranet alias di www, ns1 -> 10.$X.53.3." \
        "Previsioni: la loro rete si accende con  sudo ./prepara.sh 15 1 --seme $VSEME --prova"
    if [[ ${PREPARA_OPZ:-} == --prova ]]; then
        _gerarchia
        leggimi "Rete delle Previsioni accesa: radice 10.$X.53.1, lab. 10.$X.53.2, azienda.lab. 10.$X.53.3, risolutore 10.$X.53.4, cli 10.$X.53.10."
    fi
}

p_15_1_1() {
    local f=$L/previsione.txt
    if [[ ! -f $f ]]; then boccia "c'è la previsione" "manca previsione.txt"; return; fi
    pulisci_rete; _pulisci_15
    _gerarchia
    cattura_avvia ris eth0 "$BASE/dns.pcap" udp port 53
    _dig15 cli "10.$X.53.4" www.azienda.lab A >/dev/null
    sleep 1
    cattura_ferma
    confronta_filo "le domande e le risposte per www.azienda.lab" "$f" "$(filo_dns15 "$BASE/dns.pcap" www.azienda.lab)"
    pulisci_rete; _pulisci_15
}

# I controlli della zona di azienda.lab. sul server SERVER (problemi 1.2, 2.x, 3.x)
_controlli_zona() {
    local srv=$1 o x=10.$X
    o=$(_dig15 cli "$srv" www.azienda.lab A +norec)
    uguale "www: risposta con autorità" "noerror si" "$(dig_stato "$o") $(dig_flag "$o" aa)"
    uguale "www: l'indirizzo" "www.azienda.lab. A $x.80.$W" "$(dig_risposte "$o" | head -n 1)"
    uguale "www: il TTL" 300 "$(dig_ttl "$o")"
    o=$(_dig15 cli "$srv" posta.azienda.lab A +norec)
    uguale "posta: l'indirizzo" "posta.azienda.lab. A $x.80.$P" "$(dig_risposte "$o" | head -n 1)"
    o=$(_dig15 cli "$srv" azienda.lab MX +norec)
    uguale "lo scambiatore di posta" "azienda.lab. MX $PRI posta.azienda.lab." "$(dig_risposte "$o" | head -n 1)"
    o=$(_dig15 cli "$srv" intranet.azienda.lab A +norec)
    uguale "intranet è un alias di www" "intranet.azienda.lab. CNAME www.azienda.lab." "$(dig_risposte "$o" | head -n 1)"
    o=$(_dig15 cli "$srv" azienda.lab SOA +norec)
    uguale "la zona ha il suo SOA, con autorità" "noerror si" "$(dig_stato "$o") $(dig_flag "$o" aa)"
    o=$(_dig15 cli "$srv" nonce.azienda.lab A +norec)
    uguale "un nome che non c'è: NXDOMAIN con autorità" "nxdomain si" "$(dig_stato "$o") $(dig_flag "$o" aa)"
}

p_15_1_2() {
    lancia 2 || return
    local n o x=10.$X
    for n in sw radice tld auth ris cli; do esiste_ns "$n" || { boccia "il namespace $n esiste" "non c'è"; return; }; done
    sleep 1
    _controlli_zona "$x.53.3"
    o=$(_dig15 cli "$x.53.3" www.esempio.lab A)
    uguale "auth non fa ricorsione per i nomi degli altri" refused "$(dig_stato "$o")"
    o=$(_dig15 cli "$x.53.4" www.azienda.lab A)
    uguale "cli risolve www.azienda.lab attraverso il risolutore" "www.azienda.lab. A $x.80.$W" "$(dig_risposte "$o" | head -n 1)"
}

# ---- Lezione 2: ricorsione e cache ------------------------------------------------

variante_15_2() {
    variante_15_1
    local -a g=("accesso colla" "accesso suggerimenti" "accesso zoppo" "colla suggerimenti" "suggerimenti zoppo")
    caso 5; GUASTI2=${g[$C]}
}

prepara_15_2() {
    serve named bind
    serve unbound unbound
    serve dig bind-utils
    pulisci_rete; _pulisci_15
    _script_gerarchia ris
    variante "Le reti cominciano con 10.$X (la gerarchia è in 10.$X.53.0/24)." \
        "Problema 2: la rete del guasto si accende con  sudo ./prepara.sh 15 2 --seme $VSEME --guasto" \
        "Previsioni: la loro rete si accende con  sudo ./prepara.sh 15 2 --seme $VSEME --prova"
    case ${PREPARA_OPZ:-} in
        --prova)
            _gerarchia
            leggimi "Rete delle Previsioni accesa: radice 10.$X.53.1, lab. 10.$X.53.2, azienda.lab. 10.$X.53.3, risolutore 10.$X.53.4, cli 10.$X.53.10." \
                "La zona di azienda.lab. è nel file $(_dir15 auth)/azienda.zona." ;;
        --guasto)
            _gerarchia
            _guasto_15_2
            _alias_lab sw radice tld auth ris cli
            leggimi "Rete del problema 2 accesa: radice 10.$X.53.1, lab. 10.$X.53.2, azienda.lab. 10.$X.53.3, risolutore 10.$X.53.4, cli 10.$X.53.10." \
                "I file dei server sono in $(_dir15 NOME)/ (per esempio $(_dir15 ris)/unbound.conf)." ;;
    esac
}

p_15_2_1() {
    lancia 1 || return
    local n o x=10.$X
    for n in sw radice tld auth ris cli; do esiste_ns "$n" || { boccia "il namespace $n esiste" "non c'è"; return; }; done
    sleep 1
    o=$(_dig15 cli "$x.53.4" www.azienda.lab A)
    uguale "cli: www.azienda.lab attraverso il risolutore" "www.azienda.lab. A $x.80.$W" "$(dig_risposte "$o" | head -n 1)"
    uguale "il risolutore dice di fare ricorsione" si "$(dig_flag "$o" ra)"
    uguale "la risposta del risolutore non è autoritativa" no "$(dig_flag "$o" aa)"
    o=$(_dig15 cli "$x.53.4" azienda.lab MX)
    uguale "cli: lo scambiatore di posta" "azienda.lab. MX $PRI posta.azienda.lab." "$(dig_risposte "$o" | head -n 1)"
    o=$(_dig15 radice "$x.53.4" www.azienda.lab A)
    uguale "il risolutore non risponde a chi non è cli" refused "$(dig_stato "$o")"
    # la cache: la seconda domanda per lo stesso nome non arriva più ad auth
    _dig15 cli "$x.53.4" posta.azienda.lab A >/dev/null
    cattura_avvia ris eth0 "$BASE/cache.pcap" udp port 53 and host "$x.53.3"
    _dig15 cli "$x.53.4" posta.azienda.lab A >/dev/null
    sleep 1
    cattura_ferma
    uguale "la seconda domanda per posta.azienda.lab non arriva ad auth (cache)" 0 "$(tcpdump -nn -r "$BASE/cache.pcap" 2>/dev/null | wc -l)"
}

_guasto_15_2() {
    local x=10.$X g d
    for g in $GUASTI2; do
        case $g in
            colla) d=$(_dir15 tld); _zona_lab "$x.53.30" >"$d/lab.zona"; _ricarica tld ;;
            zoppo) d=$(_dir15 tld); _zona_lab "$x.53.1" ns2.azienda.lab. >"$d/lab.zona"; _ricarica tld ;;
            suggerimenti) d=$(_dir15 ris); sed -i "s/$x\.53\.1\$/$x.53.11/" "$d/root.hints"
                          kill "$(cat "$d/unbound.pid")" 2>/dev/null; sleep 0.5
                          ip netns exec ris unbound -c "$d/unbound.conf" </dev/null >/dev/null 2>&1 ;;
            accesso) d=$(_dir15 ris); sed -i "s|access-control: $x.53.0/24 allow|access-control: $x.53.0/29 allow|" "$d/unbound.conf"
                     kill "$(cat "$d/unbound.pid")" 2>/dev/null; sleep 0.5
                     ip netns exec ris unbound -c "$d/unbound.conf" </dev/null >/dev/null 2>&1 ;;
        esac
    done
    sleep 1
}

p_15_2_2() {
    local c o x=10.$X
    c=$(leggi_risposta cause | tr ',' ' ' | tr -s ' ' '\n' | grep -v '^$' | sort | paste -sd' ' -)
    uguale "le due cause" "$GUASTI2" "$c"
    uguale "riparata sul posto, non rifatta da capo" si "$(_alias_intatti sw radice tld auth ris cli)"
    esiste_ns ris || return
    o=$(_dig15 cli "$x.53.2" azienda.lab NS +norec)
    uguale "lab. delega azienda.lab. a ns1.azienda.lab." "ns1.azienda.lab." \
        "$(awk '/AUTHORITY SECTION/ {s = 1; next} s && /NS/ {print tolower($5); exit}' <<<"$o")"
    uguale "con la colla giusta" "$x.53.3" "$(awk '/ADDITIONAL SECTION/ {s = 1; next} s && /^ns1\.azienda\.lab\.[ \t].*[ \t]A[ \t]/ {print $5; exit}' <<<"$o")"
    o=$(_dig15 cli "$x.53.4" www.azienda.lab A)
    uguale "cli: www.azienda.lab attraverso il risolutore" "www.azienda.lab. A $x.80.$W" "$(dig_risposte "$o" | head -n 1)"
    o=$(_dig15 cli "$x.53.4" azienda.lab MX)
    uguale "cli: lo scambiatore di posta" "azienda.lab. MX $PRI posta.azienda.lab." "$(dig_risposte "$o" | head -n 1)"
}

# ---- Lezione 3: DNSSEC ------------------------------------------------------------

variante_15_3() {
    variante_15_1
    local -a g=("ancora ds" "ancora scaduta" "ds modificata" "modificata scaduta" "ancora modificata" "ds scaduta")
    caso 6; GUASTI3=${g[$C]}
}

# _firma ZONA CARTELLA FILE [INIZIO FINE]: firma la zona con le chiavi della cartella
# (le crea se mancano); lascia FILE.signed e dsset-ZONA.
_firma() {
    local z=$1 d=$2 f=$3
    # i file delle chiavi si chiamano K<zona>+<algoritmo>+<id>.key, e la zona
    # finisce già con il punto (Klab.+013+20895.key)
    if ! ls "$d"/K"$z"+*.key >/dev/null 2>&1; then
        dnssec-keygen -q -K "$d" -a ECDSAP256SHA256 -f KSK "$z" >/dev/null
        dnssec-keygen -q -K "$d" -a ECDSAP256SHA256 "$z" >/dev/null
    fi
    # con le date date (firme già scadute) serve -P: senza, dnssec-signzone
    # ricontrolla la zona firmata, la trova scaduta e non scrive niente
    (cd "$d" && dnssec-signzone -q -S ${4:+-P} -K "$d" -d "$d" -o "$z" ${4:+-s "$4"} ${5:+-e "$5"} -f "$f.signed" "$f" >/dev/null 2>&1)
}

# La gerarchia firmata: lab. firmata dal kit (il suo DS è l'ancora del risolutore);
# azienda.lab. firmata dal kit o lasciata allo studente (SENZA=auth)
_gerarchia_firmata() { # [auth]
    local x=10.$X d
    _pulisci_15
    _rete_15
    d=$(_dir15 radice); mkdir -p "$d"; _zona_radice >"$d/radice.zona"; _named radice . radice.zona
    d=$(_dir15 tld); mkdir -p "$d"
    if [[ ${1:-} != auth ]]; then
        local da; da=$(_dir15 auth); mkdir -p "$da"
        _zona_azienda >"$da/azienda.zona"
        _firma azienda.lab. "$da" azienda.zona
        _named auth azienda.lab. azienda.zona.signed
        cp "$da/dsset-azienda.lab." "$d/ds-azienda"
    fi
    _registro_lab
    _named tld lab. lab.zona.signed
    # l'ancora è del risolutore: una copia sua del DS di lab., che il registro
    # non riscrive quando rifirma lab.
    mkdir -p "$(_dir15 ris)"
    cp "$d/dsset-lab." "$(_dir15 ris)/ancora-lab"
    _unbound ris "$(_dir15 ris)/ancora-lab"
    sleep 1
}
# _registro_lab: rifà la zona lab. con i DS che ha ricevuto (file ds-azienda) e la rifirma
_registro_lab() {
    local d
    d=$(_dir15 tld)
    { _zona_lab; [[ -f $d/ds-azienda ]] && grep -E '[[:space:]]DS[[:space:]]' "$d/ds-azienda"; } >"$d/lab.zona"
    _firma lab. "$d" lab.zona
}

_script_registro() {
    cat >dati/registro.sh <<EOF
#!/usr/bin/env bash
# Il registro di lab.: riceve i DS di azienda.lab., li pubblica nella zona lab. e la
# rifirma. Uso:  sudo bash dati/registro.sh FILE_CON_I_DS   (per esempio un dsset-azienda.lab.)
. "$RADICE/lib/comune.sh"
for f in "$RADICE"/moduli/m[0-9][0-9].sh; do . "\$f"; done
X=$X W=$W P=$P PRI=$PRI
[[ -f \${1:-} ]] || { echo "Uso: sudo bash \$0 FILE_CON_I_DS" >&2; exit 2; }
cp "\$1" "\$(_dir15 tld)/ds-azienda"
_registro_lab
_ricarica tld
echo "Pubblicati in lab.:"; grep -E '[[:space:]]DS[[:space:]]' "\$1"
EOF
    chmod +x dati/registro.sh
    cat >dati/gerarchia.sh <<EOF
#!/usr/bin/env bash
# Costruisce la gerarchia del kit (radice, lab. firmata, il risolutore ris che valida),
# con il namespace auth vuoto ma già collegato. Lancialo per primo, con  bash dati/gerarchia.sh
. "$RADICE/lib/comune.sh"
for f in "$RADICE"/moduli/m[0-9][0-9].sh; do . "\$f"; done
X=$X W=$W P=$P PRI=$PRI
_gerarchia_firmata auth
EOF
    chmod +x dati/gerarchia.sh
}

prepara_15_3() {
    serve named bind
    serve unbound unbound
    serve dnssec-signzone bind-dnssec-utils
    serve dig bind-utils
    pulisci_rete; _pulisci_15
    _script_registro
    variante "Le reti cominciano con 10.$X (la gerarchia è in 10.$X.53.0/24)." \
        "Zona azienda.lab.: www 300 s -> 10.$X.80.$W, posta -> 10.$X.80.$P, MX $PRI posta, intranet alias di www, ns1 -> 10.$X.53.3." \
        "Problema 2: la rete del guasto si accende con  sudo ./prepara.sh 15 3 --seme $VSEME --guasto" \
        "Previsioni: la loro rete si accende con  sudo ./prepara.sh 15 3 --seme $VSEME --prova"
    case ${PREPARA_OPZ:-} in
        --prova)
            _gerarchia_firmata
            leggimi "Rete delle Previsioni accesa: lab. e azienda.lab. firmate, il risolutore 10.$X.53.4 che valida." \
                "La zona firmata di azienda.lab. è nel file $(_dir15 auth)/azienda.zona.signed." ;;
        --guasto)
            _gerarchia_firmata
            _guasto_15_3
            _alias_lab sw radice tld auth ris cli
            leggimi "Rete del problema 2 accesa: lab. e azienda.lab. firmate, il risolutore 10.$X.53.4 che valida." \
                "I file dei server sono in $(_dir15 NOME)/; il registro di lab. è dati/registro.sh." ;;
    esac
}

_controlli_firma() {
    local o x=10.$X
    o=$(_dig15 cli "$x.53.4" www.azienda.lab A +dnssec)
    uguale "cli: www.azienda.lab attraverso il risolutore che valida" "www.azienda.lab. A $x.80.$W" "$(dig_risposte "$o" | grep ' A ' | head -n 1)"
    uguale "la risposta è verificata (flag ad)" si "$(dig_flag "$o" ad)"
    o=$(_dig15 cli "$x.53.2" azienda.lab DS +norec)
    uguale "lab. pubblica il DS di azienda.lab." si "$(dig_risposte "$o" | grep -q ' DS ' && echo si || echo no)"
    o=$(_dig15 cli "$x.53.3" www.azienda.lab A +norec +dnssec)
    uguale "auth risponde con la firma (RRSIG)" si "$(dig_risposte "$o" | grep -q ' RRSIG ' && echo si || echo no)"
}

p_15_3_1() {
    lancia 1 || return
    local n
    for n in sw radice tld auth ris cli; do esiste_ns "$n" || { boccia "il namespace $n esiste" "non c'è"; return; }; done
    sleep 1
    _controlli_zona "10.$X.53.3"
    _controlli_firma
}

_guasto_15_3() {
    local x=10.$X g da dt
    da=$(_dir15 auth); dt=$(_dir15 tld)
    # in quest'ordine: rifirmare (scaduta) cancellerebbe una modifica fatta prima
    for g in scaduta modificata ds ancora; do
        [[ " $GUASTI3 " == *" $g "* ]] || continue
        case $g in
            scaduta) _firma azienda.lab. "$da" azienda.zona 20200101000000 20200201000000; _ricarica auth ;;
            modificata) sed -i "s/$x\.80\.$W\$/$x.80.$((W + 1))/" "$da/azienda.zona.signed"; _ricarica auth ;;
            ds) local tmp; tmp=$(mktemp -d)
                dnssec-keygen -q -K "$tmp" -a ECDSAP256SHA256 -f KSK azienda.lab. >/dev/null
                dnssec-dsfromkey "$tmp"/Kazienda.lab.+*.key >"$dt/ds-azienda" 2>/dev/null
                rm -rf "$tmp"; _registro_lab; _ricarica tld ;;
            ancora) sed -i -E 's/([0-9A-F]{8})$/00000000/' "$(_dir15 ris)/ancora-lab"
                    kill "$(cat "$(_dir15 ris)/unbound.pid")" 2>/dev/null; sleep 0.5
                    ip netns exec ris unbound -c "$(_dir15 ris)/unbound.conf" </dev/null >/dev/null 2>&1 ;;
        esac
    done
    sleep 1
}

p_15_3_2() {
    local c
    c=$(leggi_risposta cause | tr ',' ' ' | tr -s ' ' '\n' | grep -v '^$' | sort | paste -sd' ' -)
    uguale "le due cause" "$GUASTI3" "$c"
    uguale "riparata sul posto, non rifatta da capo" si "$(_alias_intatti sw radice tld auth ris cli)"
    esiste_ns ris || return
    _controlli_firma
}
