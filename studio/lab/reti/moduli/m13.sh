# shellcheck shell=bash
# shellcheck disable=SC2034,SC2154,SC2153  # variabili condivise con prepara.sh e verifica.sh
# Modulo 13 — BGP con FRRouting. Lezione 1: la sessione. Lezione 2: le politiche.
# Lezione 3: quando va storto. Usa frr_avvia (lib/comune.sh) e alcune letture del
# modulo 12 (_alias_lab, _alias_intatti, prova_strada_entro).

VIVE_13_1="3"
VIVE_13_2="3"
VIVE_13_3="2"

# I tempi delle lezioni: keepalive 3 s, hold 9 s, nuovo tentativo di connessione dopo 1 s
BGP_TEMPI="timers bgp 3 9"

# ---- Comuni ------------------------------------------------------------------

# bgp_filo FILE_PCAP: i messaggi BGP catturati, uno per riga:
# «open IP as=N hold=N id=ID», «update IP prefisso=P aspath=A,B nexthop=IP», «ritiro IP prefisso=P»
bgp_filo() {
    tcpdump -nn -v -r "$1" 'tcp port 179' 2>/dev/null | python3 -c '
import re, sys
src, tipo, upd = None, None, {}
def chiudi():
    global upd
    if tipo == "update" and src:
        for p in upd.get("nuove", []):
            print("update %s prefisso=%s aspath=%s nexthop=%s" % (src, p, upd.get("aspath", "-"), upd.get("nh", "-")))
        for p in upd.get("ritiri", []):
            print("ritiro %s prefisso=%s" % (src, p))
    upd = {}
lista = None
for riga in sys.stdin:
    m = re.match(r"^\s+(\d+\.\d+\.\d+\.\d+)\.\d+ > \d+\.\d+\.\d+\.\d+\.\d+:", riga)
    if re.match(r"^\d", riga) or m:
        chiudi(); tipo = None; lista = None
        if m: src = m.group(1)
        continue
    if "Open Message" in riga:
        chiudi(); tipo = "open"; lista = None; continue
    if "Update Message" in riga:
        chiudi(); tipo = "update"; lista = None; continue
    if re.search(r"(Keepalive|Notification|Route Refresh) Message", riga):
        chiudi(); tipo = None; lista = None; continue
    if tipo == "open":
        m = re.search(r"my AS (\d+), Holdtime (\d+)s, ID ([\d.]+)", riga)
        if m:
            print("open %s as=%s hold=%s id=%s" % (src, m.group(1), m.group(2), m.group(3)))
    elif tipo == "update":
        m = re.search(r"AS Path \(2\).*?: ?([\d ]*)$", riga)
        if m:
            upd["aspath"] = ",".join(m.group(1).split()) or "-"
        m = re.search(r"Next Hop \(3\).*: ([\d.]+)", riga)
        if m:
            upd["nh"] = m.group(1)
        if "Updated routes:" in riga:
            lista = "nuove"; continue
        if "Withdrawn routes:" in riga:
            lista = "ritiri"; continue
        m = re.match(r"^\s+(\d+\.\d+\.\d+\.\d+/\d+)\s*$", riga)
        if m and lista:
            upd.setdefault(lista, []).append(m.group(1))
chiudi()
'
}

# rotta_proto NS PREFISSO PROTO: «si» se NS ha una rotta per PREFISSO scritta da PROTO
rotta_proto() { if [[ -n $(ip -n "$1" route show "$2" proto "$3" 2>/dev/null) ]]; then echo si; else echo no; fi; }

# bgp_attendi SECONDI "NS PREFISSO"...: aspetta che ogni NS abbia la sua rotta da BGP
bgp_attendi() {
    local fine=$((SECONDS + $1)) c ns pref ok
    shift
    while ((SECONDS < fine)); do
        ok=si
        for c in "$@"; do
            read -r ns pref <<<"$c"
            if [[ $(rotta_proto "$ns" "$pref" bgp) == no ]]; then ok=no; break; fi
        done
        [[ $ok == si ]] && return 0
        sleep 1
    done
    return 1
}

# _bgp NS ASN RID "IP:AS..." "RETE...": BGP del kit con i tempi della lezione
_bgp() {
    local ns=$1 asn=$2 rid=$3 vicini=$4 reti=$5 v r
    local -a righe=("router bgp $asn" "bgp router-id $rid" "no bgp ebgp-requires-policy" "$BGP_TEMPI")
    for v in $vicini; do righe+=("neighbor ${v%:*} remote-as ${v#*:}" "neighbor ${v%:*} timers connect 1"); done
    righe+=("address-family ipv4 unicast")
    for v in $vicini; do righe+=("neighbor ${v%:*} activate"); done
    for r in $reti; do righe+=("network $r"); done
    righe+=("exit-address-family")
    frr_avvia "$ns" bgpd && frr_conf "$ns" "${righe[@]}"
}

# ---- Lezione 1: la sessione ----------------------------------------------------

# La catena r1 (AS A) - r2 (AS B) - r3 (AS C): transiti 10.X.12.0/30 e 10.X.23.0/30
# (.1 al router con il numero più basso), LAN 10.X.N.0/24 con hN (.10), rN ha .1.
variante_13_1() {
    ottetto; X=$C
    # numeri di AS privati (RFC 6996: 64512-65534), in tre fasce che non si toccano
    caso 300; AS1=$((64512 + C))
    caso 300; AS2=$((64900 + C))
    caso 300; AS3=$((65200 + C))
    local -a g=(as indirizzo politica annuncio) a b
    caso 4; a=${g[$C]}; g=("${g[@]:0:$C}" "${g[@]:$((C + 1))}")
    caso 3; b=${g[$C]}
    GUASTI1=$(printf '%s\n' "$a" "$b" | sort | paste -sd' ' -)
}

prepara_13_1() {
    serve vtysh frr
    serve python3 python3
    pulisci_rete
    variante "Router: r1 AS $AS1 (1.1.1.1), r2 AS $AS2 (2.2.2.2), r3 AS $AS3 (3.3.3.3); le reti cominciano con 10.$X." \
        "Problema 3: la rete del guasto si accende con  sudo ./prepara.sh 13 1 --seme $VSEME --guasto"
    if [[ ${PREPARA_OPZ:-} == --guasto ]]; then
        _catena_13 || return 1
        _guasto_13_1
        leggimi "Rete del problema 3 accesa: h1 - r1 (AS $AS1) - r2 (AS $AS2) - r3 (AS $AS3) - h3." \
            "Console dei router: sudo vtysh -N r1 (e r2, r3)."
    fi
}

_rete_catena_13() {
    local x=10.$X n
    for n in 1 2 3; do
        router "r$n"
        nodo "h$n"
        cavo "r$n" lan "$x.$n.1/24" "h$n" eth0 "$x.$n.10/24"
        ip -n "h$n" route add default via "$x.$n.1"
    done
    cavo r1 r2 "$x.12.1/30" r2 r1 "$x.12.2/30"
    cavo r2 r3 "$x.23.1/30" r3 r2 "$x.23.2/30"
}
_bgp_catena_13() {
    local x=10.$X
    _bgp r1 "$AS1" 1.1.1.1 "$x.12.2:$AS2" "$x.1.0/24" &&
        _bgp r2 "$AS2" 2.2.2.2 "$x.12.1:$AS1 $x.23.2:$AS3" "$x.2.0/24" &&
        _bgp r3 "$AS3" 3.3.3.3 "$x.23.1:$AS2" "$x.3.0/24"
}
_catena_13() { _rete_catena_13 && _bgp_catena_13; }

p_13_1_1() {
    local x=10.$X f=$L/previsione.txt visto righe r ip nome
    if [[ ! -f $f ]]; then boccia "c'è la previsione" "manca previsione.txt"; return; fi
    pulisci_rete
    _rete_catena_13
    cattura_avvia r1 r2 "$BASE/bgp.pcap" tcp port 179
    _bgp_catena_13 || { cattura_ferma; boccia "FRRouting parte" "vedi i messaggi qui sopra"; return; }
    if ! bgp_attendi 40 "r1 $x.3.0/24" "r3 $x.1.0/24"; then
        cattura_ferma
        boccia "BGP ha finito di lavorare" "dopo 40 secondi mancano ancora delle rotte"
        pulisci_rete
        return
    fi
    sleep 3
    cattura_ferma
    righe=$(bgp_filo "$BASE/bgp.pcap" | sort -u)
    visto=""
    while read -r r ip resto; do
        [[ -n $r ]] || continue
        nome=$(ns_di "$ip")
        visto+="$r $nome $resto"$'\n'
    done <<<"$righe"
    # prima le open, poi gli update, ognuno in ordine di mittente e di prefisso
    visto=$(grep '^open ' <<<"$visto" | sort; grep '^update ' <<<"$visto" | sort -k2,2 -k3,3)
    confronta_filo "i messaggi BGP fra r1 e r2" "$f" "$visto"
    pulisci_rete
}

p_13_1_2() {
    lancia 2 || return
    local x=10.$X n righe
    for n in r1 r2 r3 h1 h2 h3; do esiste_ns "$n" || { boccia "il namespace $n esiste" "non c'è"; return; }; done
    if ! bgp_attendi 40 "r1 $x.3.0/24" "r3 $x.1.0/24" "r1 $x.2.0/24" "r3 $x.2.0/24"; then
        boccia "ogni router impara da BGP le LAN degli altri" "dopo 40 secondi mancano delle rotte «proto bgp»"
        return
    fi
    passa "ogni router impara da BGP le LAN degli altri"
    # le sessioni ripartono, così sul filo si vedono le OPEN di tutti
    cattura_avvia r2 r1 "$BASE/a.pcap" tcp port 179
    local c1=$CATTURA_PID
    cattura_avvia r2 r3 "$BASE/b.pcap" tcp port 179
    vtysh -N r2 -c 'clear ip bgp *' >/dev/null 2>&1
    sleep 3
    bgp_attendi 30 "r1 $x.3.0/24" "r3 $x.1.0/24"
    sleep 2
    cattura_ferma
    kill "$c1" 2>/dev/null; wait "$c1" 2>/dev/null
    righe=$( (bgp_filo "$BASE/a.pcap"; bgp_filo "$BASE/b.pcap") | grep '^open ' | sort -u)
    uguale "r1 si presenta con AS $AS1 e hold 9" "as=$AS1 hold=9" "$(grep " $x\.12\.1 " <<<"$righe" | head -n 1 | grep -o 'as=[0-9]* hold=[0-9]*')"
    uguale "r2 si presenta con AS $AS2 e hold 9" "as=$AS2 hold=9" "$(grep " $x\.12\.2 " <<<"$righe" | head -n 1 | grep -o 'as=[0-9]* hold=[0-9]*')"
    uguale "r3 si presenta con AS $AS3 e hold 9" "as=$AS3 hold=9" "$(grep " $x\.23\.2 " <<<"$righe" | head -n 1 | grep -o 'as=[0-9]* hold=[0-9]*')"
    prova_raggiunge h1 "$x.3.10" "h3"
    # r3 risponde al TTL scaduto dall'indirizzo del transito r2-r3, che BGP non
    # annuncia: r1 non ha una rotta verso quell'indirizzo e lo scarta (rp_filter).
    # Basta vedere che dopo r1 c'è r2.
    local s
    s=$(salti h1 "$x.3.10")
    uguale "da h1 verso h3 si passa da r1 e poi da r2" "r1 r2" "$(cut -d' ' -f1-2 <<<"$s")"
    prova_raggiunge h3 "$x.1.10" "h1"
}

_guasto_13_1() {
    local x=10.$X g
    for g in $GUASTI1; do
        case $g in
            as) frr_conf r1 "router bgp $AS1" "neighbor $x.12.2 remote-as $((AS2 + 1))" ;;
            indirizzo) frr_conf r3 "router bgp $AS3" "no neighbor $x.23.1" "neighbor $x.23.5 remote-as $AS2" \
                           "neighbor $x.23.5 timers connect 1" "address-family ipv4 unicast" "neighbor $x.23.5 activate" ;;
            politica) frr_conf r2 "router bgp $AS2" "bgp ebgp-requires-policy" ;;
            annuncio) frr_conf r3 "router bgp $AS3" "address-family ipv4 unicast" "no network $x.3.0/24" "network $x.3.0/25" ;;
        esac
    done
    _alias_lab r1 r2 r3 h1 h2 h3
}

p_13_1_3() {
    local x=10.$X c
    c=$(leggi_risposta cause | tr ',' ' ' | tr -s ' ' '\n' | grep -v '^$' | sort | paste -sd' ' -)
    uguale "le due cause" "$GUASTI1" "$c"
    uguale "riparata sul posto, non rifatta da capo" si "$(_alias_intatti r1 r2 r3 h1 h2 h3)"
    esiste_ns r1 || return
    bgp_attendi 30 "r1 $x.3.0/24" "r3 $x.1.0/24"
    uguale "r1 impara la LAN di r3 da BGP" si "$(rotta_proto r1 "$x.3.0/24" bgp)"
    uguale "r3 impara la LAN di r1 da BGP" si "$(rotta_proto r3 "$x.1.0/24" bgp)"
    uguale "r1 impara la LAN di r2 da BGP" si "$(rotta_proto r1 "$x.2.0/24" bgp)"
    prova_raggiunge h1 "$x.3.10" "h3"
    prova_raggiunge h3 "$x.1.10" "h1"
}

# ---- Lezione 2: le politiche ------------------------------------------------------

# web (192.0.2.10) - inet (AS 64530, LAN 192.0.2.0/24) - isp-a (AS 64500) e isp-b (AS 64520) - azienda
# (AS 64510, LAN 198.51.100.0/24 con uff). Transiti: isp-a/azienda 10.X.1.0/30,
# isp-b/azienda 10.X.2.0/30 (.1 al fornitore, .2 ad azienda), isp-a/inet 10.X.31.0/30,
# isp-b/inet 10.X.32.0/30 (.1 al fornitore, .2 a inet). Le interfacce hanno il nome
# del vicino.
variante_13_2() {
    ottetto; X=$C
    local -a g=(preferenza allungamento perdita entrata) a b
    caso 4; a=${g[$C]}; g=("${g[@]:0:$C}" "${g[@]:$((C + 1))}")
    caso 3; b=${g[$C]}
    GUASTI2=$(printf '%s\n' "$a" "$b" | sort | paste -sd' ' -)
}

# I fornitori e internet, con azienda vuota ma già collegata (lo usa anche lo studente)
_fornitori() {
    local x=10.$X
    router inet isp-a isp-b azienda
    nodo web
    cavo inet lan 192.0.2.1/24 web eth0 192.0.2.10/24
    ip -n web route add default via 192.0.2.1
    cavo isp-a inet "$x.31.1/30" inet isp-a "$x.31.2/30"
    cavo isp-b inet "$x.32.1/30" inet isp-b "$x.32.2/30"
    cavo isp-a azienda "$x.1.1/30" azienda isp-a -
    cavo isp-b azienda "$x.2.1/30" azienda isp-b -
    _bgp inet 64530 9.9.9.9 "$x.31.1:64500 $x.32.1:64520" "192.0.2.0/24" &&
        _bgp isp-a 64500 1.0.0.1 "$x.31.2:64530 $x.1.2:64510" "" &&
        _bgp isp-b 64520 2.0.0.2 "$x.32.2:64530 $x.2.2:64510" ""
}

# azienda come da documentazione: preferisce isp-a in uscita, allunga la strada verso
# isp-b in entrata, annuncia solo la sua rete
_azienda_doc() {
    local x=10.$X
    nodo uff
    ip -n azienda addr add "$x.1.2/30" dev isp-a
    ip -n azienda addr add "$x.2.2/30" dev isp-b
    cavo azienda lan 198.51.100.1/24 uff eth0 198.51.100.10/24
    ip -n uff route add default via 198.51.100.1
    _bgp azienda 64510 10.10.10.10 "$x.1.1:64500 $x.2.1:64520" "198.51.100.0/24" || return 1
    frr_conf azienda "ip prefix-list NOSTRE seq 5 permit 198.51.100.0/24" \
        "route-map DA-ISP-A permit 10" "set local-preference 200" "exit" \
        "route-map DA-ISP-B permit 10" "exit" \
        "route-map VERSO-ISP-A permit 10" "match ip address prefix-list NOSTRE" "exit" \
        "route-map VERSO-ISP-B permit 10" "match ip address prefix-list NOSTRE" "set as-path prepend 64510 64510" "exit" \
        "router bgp 64510" "address-family ipv4 unicast" \
        "neighbor $x.1.1 route-map DA-ISP-A in" "neighbor $x.2.1 route-map DA-ISP-B in" \
        "neighbor $x.1.1 route-map VERSO-ISP-A out" "neighbor $x.2.1 route-map VERSO-ISP-B out"
}

prepara_13_2() {
    serve vtysh frr
    pulisci_rete
    variante "Le reti di transito cominciano con 10.$X." \
        "Problema 3: la rete del guasto si accende con  sudo ./prepara.sh 13 2 --seme $VSEME --guasto"
    # lo script che costruisce i fornitori: lo lancia il tuo pN.sh, per primo
    cat >dati/fornitori.sh <<EOF
#!/usr/bin/env bash
# Costruisce inet, isp-a, isp-b e il namespace azienda, vuoto ma già collegato ai due
# fornitori. Non è la tua parte: lancialo per primo dal tuo script, con  bash dati/fornitori.sh
. "$RADICE/lib/comune.sh"
for f in "$RADICE"/moduli/m[0-9][0-9].sh; do . "\$f"; done
X=$X
_fornitori
EOF
    chmod +x dati/fornitori.sh
    if [[ ${PREPARA_OPZ:-} == --guasto ]]; then
        _fornitori && _azienda_doc || return 1
        _guasto_13_2
        leggimi "Rete del problema 3 accesa: inet - isp-a e isp-b - azienda - uff (198.51.100.10)."
    fi
}

# I controlli della documentazione di azienda (problemi 1, 2 e 3)
_uscita_13() {
    prova_strada_entro 15 uff 192.0.2.1 "azienda isp-a inet"
    ip -n azienda link set dev isp-a down
    prova_strada_entro 20 uff 192.0.2.1 "azienda isp-b inet"
    ip -n azienda link set dev isp-a up
}
# _strada_inizio_entro SECONDI NS IP "ATTESA": i primi salti della strada sono
# quelli attesi, entro i secondi dati. Da internet verso uff il salto di azienda
# risponde dal suo indirizzo sul transito (10.X.1.2 o 10.X.2.2), che BGP non
# annuncia: inet non sa dove sia e lo scarta (rp_filter). Da dove si entra lo
# dicono già i primi due salti.
_strada_inizio_entro() {
    local fine=$((SECONDS + $1)) s n
    n=$(wc -w <<<"$4")
    while :; do
        s=$(salti "$2" "$3" | cut -d' ' -f1-"$n")
        [[ $s == "$4" ]] && break
        ((SECONDS < fine)) || break
        sleep 1
    done
    uguale "da $2 verso $3 si passa da: $4" "$4" "$s"
}
_entrata_13() {
    _strada_inizio_entro 15 web 198.51.100.10 "inet isp-a"
    ip -n azienda link set dev isp-a down
    _strada_inizio_entro 20 web 198.51.100.10 "inet isp-b"
    ip -n azienda link set dev isp-a up
}
_niente_transito_13() {
    local f
    local k visto
    for f in isp-a isp-b; do
        ip -n inet link set dev "$f" down
        # appena il cavo cade la rotta sparisce; quella attraverso azienda, se
        # azienda fa da transito, arriva un secondo dopo: si guarda per 10 secondi
        visto=no
        for k in $(seq 1 10); do
            sleep 1
            if [[ $(rotta_proto "$f" 192.0.2.0/24 bgp) == si ]]; then visto=si; break; fi
        done
        if [[ $visto == no ]]; then
            passa "senza il collegamento con inet, $f non trova internet attraverso azienda"
        else
            boccia "senza il collegamento con inet, $f non trova internet attraverso azienda" "azienda gli annuncia 192.0.2.0/24: fa da transito"
        fi
        ip -n inet link set dev "$f" up
        bgp_attendi 30 "$f 192.0.2.0/24" >/dev/null
    done
}

p_13_2_1() {
    lancia 1 || return
    local n x=10.$X
    for n in web inet isp-a isp-b azienda uff; do esiste_ns "$n" || { boccia "il namespace $n esiste" "non c'è"; return; }; done
    if ! bgp_attendi 40 "azienda 192.0.2.0/24" "inet 198.51.100.0/24"; then
        boccia "azienda e internet si scambiano le rotte" "dopo 40 secondi mancano le rotte «proto bgp»"
        return
    fi
    passa "azienda e internet si scambiano le rotte"
    _uscita_13
    bgp_attendi 30 "azienda 192.0.2.0/24" >/dev/null
    _niente_transito_13
}

p_13_2_2() {
    lancia 2 || return
    local n
    for n in web inet isp-a isp-b azienda uff; do esiste_ns "$n" || { boccia "il namespace $n esiste" "non c'è"; return; }; done
    if ! bgp_attendi 40 "azienda 192.0.2.0/24" "inet 198.51.100.0/24"; then
        boccia "azienda e internet si scambiano le rotte" "dopo 40 secondi mancano le rotte «proto bgp»"
        return
    fi
    passa "azienda e internet si scambiano le rotte"
    _entrata_13
    bgp_attendi 30 "inet 198.51.100.0/24" "azienda 192.0.2.0/24" >/dev/null
    _uscita_13
}

_guasto_13_2() {
    local x=10.$X g
    for g in $GUASTI2; do
        case $g in
            preferenza) frr_conf azienda "route-map DA-ISP-A permit 10" "no set local-preference 200" "exit" \
                            "route-map DA-ISP-B permit 10" "set local-preference 200" ;;
            allungamento) frr_conf azienda "route-map VERSO-ISP-B permit 10" "no set as-path prepend" "exit" \
                              "route-map VERSO-ISP-A permit 10" "set as-path prepend 64510 64510" ;;
            perdita) frr_conf azienda "route-map VERSO-ISP-B permit 10" "no match ip address prefix-list NOSTRE" ;;
            entrata) frr_conf azienda "router bgp 64510" "address-family ipv4 unicast" "neighbor $x.2.1 route-map VERSO-ISP-B in" ;;
        esac
    done
    _alias_lab web inet isp-a isp-b azienda uff
}

p_13_2_3() {
    local c
    c=$(leggi_risposta cause | tr ',' ' ' | tr -s ' ' '\n' | grep -v '^$' | sort | paste -sd' ' -)
    uguale "le due cause" "$GUASTI2" "$c"
    uguale "riparata sul posto, non rifatta da capo" si "$(_alias_intatti web inet isp-a isp-b azienda uff)"
    esiste_ns azienda || return
    bgp_attendi 30 "azienda 192.0.2.0/24" "inet 198.51.100.0/24"
    _uscita_13
    bgp_attendi 30 "azienda 192.0.2.0/24" "inet 198.51.100.0/24" >/dev/null
    _entrata_13
    bgp_attendi 30 "azienda 192.0.2.0/24" >/dev/null
    _niente_transito_13
}

# ---- Lezione 3: quando va storto ------------------------------------------------

# La rete della lezione 2, come da documentazione, più intruso (AS 64666, la sua rete
# 203.0.113.0/24) cliente di isp-b sul transito 10.X.4.0/30 (.1 a isp-b). isp-b filtra
# i clienti: da azienda accetta solo 198.51.100.0/24, da intruso solo 203.0.113.0/24.
variante_13_3() {
    ottetto; X=$C
    caso 3
    case $C in 0) GUASTI3="dirottamento perdita" ;; 1) GUASTI3="dirottamento sessione" ;; *) GUASTI3="perdita sessione" ;; esac
    # problema 1: tre strade verso la stessa rete, con attributi a caso
    local i lp lun med
    PERCORSI=()
    for i in 1 2 3; do
        caso 3; lp=$((100 + C * 50))
        caso 4; lun=$((C + 1))
        caso 3; med=$((C * 10))
        PERCORSI+=("$lp $lun $med")
    done
}

_intruso() {
    local x=10.$X
    router intruso
    ip -n intruso addr add 203.0.113.1/24 dev lo
    cavo isp-b intruso "$x.4.1/30" intruso isp-b "$x.4.2/30"
    _bgp intruso 64666 6.6.6.6 "$x.4.1:64520" "203.0.113.0/24" || return 1
    frr_conf isp-b "router bgp 64520" "neighbor $x.4.2 remote-as 64666" "neighbor $x.4.2 timers connect 1" \
        "address-family ipv4 unicast" "neighbor $x.4.2 activate"
}

# isp-b filtra i clienti, come da documentazione
_filtri_isp_b() {
    local x=10.$X
    frr_conf isp-b "ip prefix-list DI-AZIENDA seq 5 permit 198.51.100.0/24" \
        "ip prefix-list DI-INTRUSO seq 5 permit 203.0.113.0/24" \
        "route-map DA-AZIENDA permit 10" "match ip address prefix-list DI-AZIENDA" "exit" \
        "route-map DA-INTRUSO permit 10" "match ip address prefix-list DI-INTRUSO" "exit" \
        "router bgp 64520" "address-family ipv4 unicast" \
        "neighbor $x.2.2 route-map DA-AZIENDA in" "neighbor $x.4.2 route-map DA-INTRUSO in"
}

prepara_13_3() {
    serve vtysh frr
    pulisci_rete
    local i t="" lp lun med
    for i in 0 1 2; do
        read -r lp lun med <<<"${PERCORSI[$i]}"
        t+=" strada $((i + 1)): local preference $lp, AS path di $lun AS, MED $med;"
    done
    variante "Le reti di transito cominciano con 10.$X." \
        "Problema 1: tre strade verso 192.0.2.0/24, da tre collegamenti verso lo stesso AS vicino (eBGP), origine IGP:${t%;}." \
        "Problema 2: la rete del guasto si accende con  sudo ./prepara.sh 13 3 --seme $VSEME --guasto" \
        "Previsioni: la loro rete si accende con  sudo ./prepara.sh 13 3 --seme $VSEME --prova"
    case ${PREPARA_OPZ:-} in
        --guasto)
            _fornitori && _azienda_doc && _intruso && _filtri_isp_b || return 1
            _guasto_13_3
            leggimi "Rete del problema 2 accesa: inet - isp-a e isp-b - azienda - uff; intruso (AS 64666) cliente di isp-b." ;;
        --prova)
            _fornitori && _azienda_doc && _intruso || return 1
            leggimi "Rete delle Previsioni accesa: la rete della lezione 2, più intruso (AS 64666) cliente di isp-b, senza filtri." ;;
    esac
}

# La strada che vince fra le tre: local preference più alta, poi AS path più corto,
# poi MED più basso (tutte eBGP, stessa origine). Le tre hanno attributi a caso: dove
# restano pari anche sul MED, la risposta è «pari».
_vince_13() {
    local i lp lun med bi=0 blp=-1 blun=99 bmed=999 pari=no
    for i in 0 1 2; do
        read -r lp lun med <<<"${PERCORSI[$i]}"
        if ((lp > blp || (lp == blp && lun < blun) || (lp == blp && lun == blun && med < bmed))); then
            bi=$((i + 1)); blp=$lp; blun=$lun; bmed=$med; pari=no
        elif ((lp == blp && lun == blun && med == bmed)); then
            pari=si
        fi
    done
    if [[ $pari == si ]]; then echo pari; else echo "$bi"; fi
}

p_13_3_1() {
    risposta strada_vincente "$(_vince_13)"
    risposta_h attributo_piu_forte 0dc77c47c93446ba e1ae5a89067e2f16 2a1997d60cc760e1 9dbd49ab9c1e236e c7a70d631e801bb9
    risposta_h prefisso_piu_specifico_vince b3be4035c6002c25
}

_guasto_13_3() {
    local x=10.$X g
    for g in $GUASTI3; do
        case $g in
            dirottamento) frr_conf isp-b "router bgp 64520" "address-family ipv4 unicast" "no neighbor $x.4.2 route-map DA-INTRUSO in"
                          frr_conf intruso "router bgp 64666" "address-family ipv4 unicast" "network 198.51.100.0/25"
                          ip -n intruso addr add 198.51.100.1/25 dev lo ;;
            perdita) frr_conf azienda "route-map VERSO-ISP-A permit 10" "no match ip address prefix-list NOSTRE" ;;
            sessione) frr_conf isp-b "router bgp 64520" "neighbor $x.4.2 remote-as 64667" ;;
        esac
    done
    _alias_lab web inet isp-a isp-b azienda uff intruso
}

p_13_3_2() {
    local c
    c=$(leggi_risposta cause | tr ',' ' ' | tr -s ' ' '\n' | grep -v '^$' | sort | paste -sd' ' -)
    uguale "le due cause" "$GUASTI3" "$c"
    uguale "riparata sul posto, non rifatta da capo" si "$(_alias_intatti web inet isp-a isp-b azienda uff intruso)"
    esiste_ns azienda || return
    # intruso annuncia (di nuovo) un pezzo della rete di azienda: la difesa deve essere il filtro di isp-b
    ip -n intruso addr add 198.51.100.1/25 dev lo 2>/dev/null
    frr_conf intruso "router bgp 64666" "address-family ipv4 unicast" "network 198.51.100.0/25"
    sleep 5
    bgp_attendi 30 "inet 198.51.100.0/24" "inet 203.0.113.0/24"
    uguale "inet impara la rete di intruso da BGP" si "$(rotta_proto inet 203.0.113.0/24 bgp)"
    uguale "nessuno annuncia un pezzo della rete di azienda" no "$(rotta_proto inet 198.51.100.0/25 bgp)"
    _strada_inizio_entro 15 web 198.51.100.10 "inet isp-a"
    vero "web raggiunge la rete di intruso" raggiunge web 203.0.113.1
    _niente_transito_13
}
