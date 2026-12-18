# shellcheck shell=bash
# shellcheck disable=SC2034,SC2154,SC2153  # variabili condivise con prepara.sh e verifica.sh
# Modulo 10 — VLAN, bonding e STP. Lezione 1: le VLAN. Lezione 2: bonding e
# LACP. Lezione 3: STP.

# Problemi che leggono la rete lasciata accesa da prepara.sh (verifica.sh li prova per primi)
VIVE_10_2="3"
VIVE_10_3="3"

# ---- Letture comuni ----------------------------------------------------------

# vlan_porta NS PORTA: le VLAN di una porta di un ponte, una per riga, nella forma
# «VID pvid untagged» (le ultime due parole solo se ci sono), in ordine di VID.
vlan_porta() {
    bridge -n "$1" -j vlan show dev "$2" 2>/dev/null | python3 -c '
import json, sys
try:
    d = json.load(sys.stdin)
except ValueError:
    sys.exit(0)
righe = []
for e in d:
    for v in e.get("vlans", []):
        fine = v.get("vlanEnd", v["vlan"])
        f = [x.lower() for x in v.get("flags", [])]
        for vid in range(v["vlan"], fine + 1):
            r = str(vid)
            if "pvid" in f: r += " pvid"
            if any("untagged" in x for x in f): r += " untagged"
            righe.append((vid, r))
for _, r in sorted(righe):
    print(r)'
}

# dati_link NS INTERFACCIA CAMPO: un campo di «ip -d -j link show» (info_data o
# info_slave_data), per esempio mode, active_slave, ad_aggregator_id.
dati_link() {
    ip -n "$1" -d -j link show dev "$2" 2>/dev/null | python3 -c '
import json, sys
try:
    d = json.load(sys.stdin)[0]
except (ValueError, IndexError):
    sys.exit(0)
li = d.get("linkinfo", {})
c = sys.argv[1]
for k in ("info_data", "info_slave_data"):
    v = li.get(k, {})
    if c in v:
        x = v[c]
        print(x if not isinstance(x, dict) else json.dumps(x))
        sys.exit(0)
    if "ad_info" in v and c in v["ad_info"]:
        print(v["ad_info"][c]); sys.exit(0)
if c in ("operstate", "address", "mtu"):
    print(d.get(c, ""))' "$3"
}

# tipo_link NS INTERFACCIA: veth, bridge, bond, vlan...
tipo_link() { ip -n "$1" -d -j link show dev "$2" 2>/dev/null | python3 -c 'import json,sys
try: print(json.load(sys.stdin)[0].get("linkinfo", {}).get("info_kind", ""))
except (ValueError, IndexError): pass'; }

# interfacce NS [TIPO]: i nomi delle interfacce (senza lo), in ordine
interfacce() {
    if [[ -n ${2:-} ]]; then
        ip -n "$1" -o link show type "$2" 2>/dev/null
    else
        ip -n "$1" -o link show 2>/dev/null
    fi | awk -F': ' '{sub("@.*", "", $2); print $2}' | grep -vx lo | sort | paste -sd' ' -
}

# ---- Lezione 1: le VLAN ------------------------------------------------------

variante_10_1() {
    ottetto; X=$C
    caso 4000; VA=$((C + 2)); caso 4000; VB=$((C + 2))
    ((VB == VA)) && VB=$((VA + 1))
    caso 200; M=$((C + 16))
    # problema 3: un frame con etichetta
    caso 4000; VF=$((C + 2)); caso 8; PCP=$C; caso 2; DEI=$C
    caso 254; F1=$((C + 1)); caso 254; F2=$((C + 1))
}

# Un frame Ethernet con etichetta 802.1Q che porta un ping (scritto dal kit, byte
# per byte, con la checksum IPv4 giusta).
_frame_8021q() {
    local m1 m2 tci ip=() i s=0 w
    m1=$(mac_da 10 "$M" 1 | tr -d ':'); m2=$(mac_da 10 "$M" 2 | tr -d ':')
    tci=$(( (PCP << 13) | (DEI << 12) | VF ))
    # intestazione IPv4: 20 byte, protocollo 1 (ICMP), TTL 64, lunghezza 28
    ip=(0x45 0x00 0x00 0x1c 0x1a 0x2b 0x40 0x00 0x40 0x01 0x00 0x00
        10 "$X" 1 "$F1" 10 "$X" 1 "$F2")
    for ((i = 0; i < 20; i += 2)); do s=$((s + (ip[i] << 8) + ip[i + 1])); done
    while ((s >> 16)); do s=$(( (s & 0xffff) + (s >> 16) )); done
    w=$(( ~s & 0xffff ))
    ip[10]=$((w >> 8)); ip[11]=$((w & 255))
    {
        printf '%s%s8100%04x0800' "$m1" "$m2" "$tci"
        for i in "${ip[@]}"; do printf '%02x' "$i"; done
        # ICMP richiesta di eco: tipo 8, codice 0, checksum, identificativo, sequenza
        printf '0800f7fe00010000'
        # riempimento: un frame con etichetta non può essere più corto di 64 byte (FCS esclusa)
        printf '%036d' 0
    } | sed 's/../& /g' | fold -w 48 | sed 's/ *$//' | awk '{printf "%04x  %s\n", (NR - 1) * 16, $0}'
}

prepara_10_1() {
    serve bridge iproute
    serve python3 python3
    pulisci_rete
    {
        echo "# Un frame catturato su un collegamento fra due switch, senza preambolo e senza FCS."
        echo "# Ogni riga: la posizione del primo byte (in esadecimale), poi 16 byte."
        _frame_8021q
    } >dati/frame.txt
    variante "Problemi 1, 2 e 4: VLAN A = $VA, VLAN B = $VB." \
        "  Problema 1: tutte le macchine nella rete 192.168.$X.0/24: a1 .11, a2 .12, b1 .21, b2 .22." \
        "  Problema 2: a1 .11 e b1 .21 su sw1, a2 .12 e b2 .22 su sw2, rete 192.168.$X.0/24." \
        "  Problema 4: la VLAN A usa 10.$X.1.0/24 (a1 .10), la VLAN B 10.$X.2.0/24 (b1 .10); r ha .1 in tutte e due." \
        "Problema 3: il frame è in dati/frame.txt."
}

# porta di accesso: una sola VLAN, PVID e senza etichetta
prova_accesso() { # NS PORTA VID
    uguale "$1: $2 è una porta di accesso della VLAN $3" "$3 pvid untagged" "$(vlan_porta "$1" "$2" | paste -sd' ' -)"
}
# porta trunk: le VLAN date, tutte con etichetta, nessuna senza
prova_trunk() { # NS PORTA VID...
    local ns=$1 p=$2 v atteso=
    shift 2
    for v in $(printf '%s\n' "$@" | sort -n); do atteso+="$v "; done
    uguale "$ns: $p è un trunk con le VLAN $* etichettate, e nient'altro" "${atteso% }" "$(vlan_porta "$ns" "$p" | paste -sd' ' -)"
}
prova_filtro() { # NS: il ponte br0 filtra le VLAN
    vero "$1: br0 tiene separate le VLAN (filtro VLAN acceso)" bash -c "ip -n $1 -d link show br0 | grep -q 'vlan_filtering 1'"
}

p_10_1_1() {
    lancia 1 || return
    local p=192.168.$X n
    for n in sw a1 a2 b1 b2; do esiste_ns "$n" || { boccia "il namespace $n esiste" "non c'è"; return; }; done
    prova_filtro sw
    prova_accesso sw sw-a1 "$VA"; prova_accesso sw sw-a2 "$VA"
    prova_accesso sw sw-b1 "$VB"; prova_accesso sw sw-b2 "$VB"
    for n in a1 a2 b1 b2; do
        uguale "$n non sa niente di VLAN (nessuna interfaccia VLAN)" "" "$(interfacce "$n" vlan)"
    done
    prova_raggiunge a1 "$p.12" a2
    prova_raggiunge b1 "$p.22" b2
    prova_non_raggiunge a1 "$p.21" "b1 (altra VLAN, stessa rete IP)"
    prova_non_raggiunge a2 "$p.22" "b2 (altra VLAN, stessa rete IP)"
}

p_10_1_2() {
    lancia 2 || return
    local p=192.168.$X n v
    for n in sw1 sw2 a1 a2 b1 b2; do esiste_ns "$n" || { boccia "il namespace $n esiste" "non c'è"; return; }; done
    prova_filtro sw1; prova_filtro sw2
    prova_accesso sw1 sw-a1 "$VA"; prova_accesso sw1 sw-b1 "$VB"
    prova_accesso sw2 sw-a2 "$VA"; prova_accesso sw2 sw-b2 "$VB"
    prova_trunk sw1 tr "$VA" "$VB"; prova_trunk sw2 tr "$VA" "$VB"
    prova_raggiunge a1 "$p.12" "a2 (stessa VLAN, altro switch)"
    prova_raggiunge b2 "$p.21" "b1 (stessa VLAN, altro switch)"
    prova_non_raggiunge a1 "$p.22" "b2 (altra VLAN)"
    prova_non_raggiunge b1 "$p.12" "a2 (altra VLAN)"
    # sul trunk i frame di a1 viaggiano con l'etichetta della VLAN A
    cattura_avvia sw1 tr "$BASE/trunk.pcap" icmp or vlan
    in_ns a1 ping -c1 -W1 "$p.12" >/dev/null 2>&1
    cattura_ferma
    v=$(tcpdump -nn -e -r "$BASE/trunk.pcap" 2>/dev/null | grep -c "vlan $VA, ")
    vero "sul trunk il ping di a1 passa con l'etichetta della VLAN $VA" test "$v" -ge 1
}

p_10_1_3() {
    local m1 m2
    m1=$(mac_da 10 "$M" 1); m2=$(mac_da 10 "$M" 2)
    risposta mac_destinazione "$m1"
    risposta mac_sorgente "$m2"
    risposta tpid 0x8100 8100 33024
    risposta priorita "$PCP"
    risposta dei "$DEI"
    risposta vlan "$VF"
    risposta ethertype_interno 0x0800 0800 800 2048
    risposta ip_sorgente "10.$X.1.$F1"
    risposta ip_destinazione "10.$X.1.$F2"
    risposta byte_aggiunti_dal_tag 4
}

p_10_1_4() {
    lancia 4 || return
    local n v
    for n in sw a1 b1 r; do esiste_ns "$n" || { boccia "il namespace $n esiste" "non c'è"; return; }; done
    prova_filtro sw
    prova_accesso sw sw-a1 "$VA"; prova_accesso sw sw-b1 "$VB"
    prova_trunk sw sw-r "$VA" "$VB"
    v=$(for n in $(interfacce r); do [[ $(tipo_link r "$n") == veth ]] && echo "$n"; done | paste -sd' ' -)
    vero "r ha un solo cavo verso lo switch (una sola veth)" test "$(wc -w <<<"$v")" -eq 1
    vero "r ha due interfacce VLAN" test "$(wc -w <<<"$(interfacce r vlan)")" -eq 2
    prova_raggiunge a1 "10.$X.2.10" "b1 (altra VLAN, attraverso r)"
    prova_strada a1 "10.$X.2.10" "r b1"
    prova_strada b1 "10.$X.1.10" "r a1"
}

# ---- Lezione 2: bonding e LACP -----------------------------------------------

variante_10_2() {
    ottetto; X=$C
    caso 200; M=$((C + 16))
    caso 4000; VA=$((C + 2)); caso 4000; VB=$((C + 2))
    ((VB == VA)) && VB=$((VA + 1))
    # problema 3: due guasti fra quattro, più un cavo staccato
    caso 6; DUE=$C
    caso 2; CAVO=$C
}

# I due guasti del problema 3: trunk (manca la VLAN sul bond dello switch),
# accesso (la porta del client nella VLAN sbagliata), etichetta (l'interfaccia
# VLAN del server con il numero sbagliato), aggregato (il bond del server spento).
_due_guasti() {
    case $DUE in
        0) echo "trunk accesso" ;; 1) echo "trunk etichetta" ;; 2) echo "trunk aggregato" ;;
        3) echo "accesso etichetta" ;; 4) echo "accesso aggregato" ;; *) echo "etichetta aggregato" ;;
    esac
}

prepara_10_2() {
    serve bridge iproute
    serve python3 python3
    pulisci_rete
    variante "Problemi 1 e 2: rete 192.168.$X.0/24, srv .10, cli .20." \
        "Problema 3: la rete del guasto si accende con  sudo ./prepara.sh 10 2 --seme $VSEME --guasto" \
        "  srv: bond0 (LACP) con sopra la VLAN $VA, indirizzo 10.$X.1.10/24; cli: 10.$X.1.20/24, nella VLAN $VA."
    if [[ ${PREPARA_OPZ:-} == --guasto ]]; then
        _guasto_10_2
        leggimi "Rete del problema 3 accesa: srv (bond LACP, VLAN $VA) - sw (bond LACP, ponte con VLAN) - cli. cli non raggiunge srv."
    fi
}

# La rete del kit per il problema 3: srv e sw uniti da un aggregato LACP di due
# cavi, il server su una VLAN sopra il bond, il client su una porta di accesso.
_rete_10_lacp() {
    local n
    for n in srv sw cli; do ip netns add "$n"; ip -n "$n" link set lo up; done
    ip -n srv link add bond0 type bond mode 802.3ad lacp_rate fast miimon 100
    ip -n sw link add bond0 type bond mode 802.3ad lacp_rate fast miimon 100
    ip link add eth0 netns srv type veth peer name p0 netns sw
    ip link add eth1 netns srv type veth peer name p1 netns sw
    for n in eth0 eth1; do ip -n srv link set "$n" master bond0; done
    for n in p0 p1; do ip -n sw link set "$n" master bond0; done
    ip -n sw link add br0 type bridge vlan_filtering 1
    ip -n sw link set bond0 master br0
    ip link add eth0 netns cli type veth peer name sw-cli netns sw
    ip -n sw link set sw-cli master br0
    bridge -n sw vlan del dev bond0 vid 1
    bridge -n sw vlan add dev bond0 vid "$VA"
    bridge -n sw vlan del dev sw-cli vid 1
    bridge -n sw vlan add dev sw-cli vid "$VA" pvid untagged
    ip -n srv link add link bond0 name "bond0.$VA" type vlan id "$VA"
    ip -n srv addr add "10.$X.1.10/24" dev "bond0.$VA"
    ip -n cli addr add "10.$X.1.20/24" dev eth0
    for n in "srv eth0" "srv eth1" "srv bond0" "srv bond0.$VA" "sw p0" "sw p1" "sw bond0" "sw br0" "sw sw-cli" "cli eth0"; do
        # shellcheck disable=SC2086
        ip -n ${n%% *} link set ${n#* } up
    done
    sleep 3
}

_guasto_10_2() {
    local n i g
    _rete_10_lacp
    for n in srv sw cli; do
        for i in $(interfacce "$n"); do ip -n "$n" link set "$i" alias "lab-$VSEME"; done
    done
    for g in $(_due_guasti); do
        case $g in
            trunk) bridge -n sw vlan del dev bond0 vid "$VA" ;;
            accesso) bridge -n sw vlan del dev sw-cli vid "$VA"
                     bridge -n sw vlan add dev sw-cli vid "$VB" pvid untagged ;;
            etichetta) ip -n srv link del "bond0.$VA"
                       ip -n srv link add link bond0 name "bond0.$VA" type vlan id "$VB"
                       ip -n srv link set "bond0.$VA" alias "lab-$VSEME"
                       ip -n srv addr add "10.$X.1.10/24" dev "bond0.$VA"
                       ip -n srv link set "bond0.$VA" up ;;
            aggregato) ip -n srv link set bond0 down ;;
        esac
    done
    # e un cavo staccato dalla parte dello switch: il bond regge, ma la ridondanza è persa
    ip -n sw link set "p$CAVO" down
}

_bond_slaves() { interfacce "$1" | tr ' ' '\n' | while read -r i; do [[ $(ip -n "$1" -o link show dev "$i" | grep -o 'master [^ ]*' | cut -d' ' -f2) == "$2" ]] && echo "$i"; done | paste -sd' ' -; }

p_10_2_1() {
    lancia 1 || return
    local p=192.168.$X n
    for n in srv sw cli; do esiste_ns "$n" || { boccia "il namespace $n esiste" "non c'è"; return; }; done
    uguale "srv: bond0 è un bond" bond "$(tipo_link srv bond0)"
    uguale "srv: modo del bond" active-backup "$(dati_link srv bond0 mode)"
    uguale "srv: i membri di bond0" "eth0 eth1" "$(_bond_slaves srv bond0)"
    uguale "srv: il membro preferito è eth0" eth0 "$(dati_link srv bond0 primary)"
    uguale "srv: l'indirizzo sta su bond0" "$p.10/24" "$(ip -n srv -4 -o addr show dev bond0 2>/dev/null | awk '{print $4}')"
    uguale "srv: adesso lavora eth0" eth0 "$(dati_link srv bond0 active_slave)"
    prova_raggiunge cli "$p.10" srv
    # il correttore stacca il cavo di eth0 dalla parte dello switch
    ip -n sw link set sw-e0 down
    sleep 1
    uguale "cavo di eth0 staccato: lavora eth1" eth1 "$(dati_link srv bond0 active_slave)"
    prova_raggiunge cli "$p.10" "srv con un cavo solo"
    ip -n sw link set sw-e0 up
    sleep 1
    uguale "cavo riattaccato: torna eth0, il preferito" eth0 "$(dati_link srv bond0 active_slave)"
}

p_10_2_2() {
    lancia 2 || return
    local p=192.168.$X n agg
    for n in srv sw cli; do esiste_ns "$n" || { boccia "il namespace $n esiste" "non c'è"; return; }; done
    uguale "srv: bond0 in modo LACP" 802.3ad "$(dati_link srv bond0 mode)"
    uguale "sw: bond0 in modo LACP" 802.3ad "$(dati_link sw bond0 mode)"
    uguale "srv: LACP veloce" fast "$(dati_link srv bond0 ad_lacp_rate)"
    uguale "sw: LACP veloce" fast "$(dati_link sw bond0 ad_lacp_rate)"
    uguale "sw: bond0 è una porta di br0" br0 "$(ip -n sw -o link show dev bond0 2>/dev/null | grep -o 'master [^ ]*' | cut -d' ' -f2)"
    sleep 2
    uguale "srv vede dall'altra parte il bond dello switch (partner LACP)" \
        "$(ip -n sw -j link show dev bond0 2>/dev/null | python3 -c 'import json,sys; print(json.load(sys.stdin)[0]["address"])' 2>/dev/null)" \
        "$(dati_link srv bond0 partner_mac)"
    agg=$(dati_link srv bond0 aggregator)
    uguale "srv: i due membri stanno nello stesso aggregato attivo" "$agg $agg" "$(dati_link srv eth0 ad_aggregator_id) $(dati_link srv eth1 ad_aggregator_id)"
    prova_raggiunge cli "$p.10" srv
    ip -n srv link set eth0 down
    sleep 2
    prova_raggiunge cli "$p.10" "srv con un cavo solo"
    ip -n srv link set eth0 up
}

p_10_2_3() {
    local n i ok=si c g giusti
    giusti=$(_due_guasti | tr ' ' '\n' | sort | paste -sd' ' -)
    c=$(leggi_risposta cause | tr ',' ' ' | tr -s ' ' '\n' | grep -v '^$' | sort | paste -sd' ' -)
    uguale "le due cause che fermano il traffico" "$giusti" "$c"
    risposta ridondanza_persa "sw p$CAVO" "sw:p$CAVO" "p$CAVO"
    for n in srv sw cli; do
        esiste_ns "$n" || { boccia "la rete del guasto è accesa" "manca $n: rilancia prepara.sh 10 2 --seme $VSEME --guasto"; return; }
        for i in $(interfacce "$n"); do
            # il numero di un'interfaccia VLAN non si cambia: per correggerlo va ricreata
            [[ $(tipo_link "$n" "$i") == vlan ]] && continue
            ip -n "$n" link show "$i" | grep -q "alias lab-$VSEME" || ok=no
        done
    done
    uguale "riparata sul posto, non rifatta da capo" si "$ok"
    prova_raggiunge cli "10.$X.1.10" srv
    uguale "sw: tutti e due i cavi del bond sono di nuovo su" "up up" "$(dati_link sw p0 mii_status | tr '[:upper:]' '[:lower:]') $(dati_link sw p1 mii_status | tr '[:upper:]' '[:lower:]')"
    vero "srv: l'interfaccia VLAN porta l'etichetta $VA" test "$(dati_link srv "bond0.$VA" id)" = "$VA"
}

# ---- Lezione 3: STP ----------------------------------------------------------

# Tempi di STP usati in tutta la lezione: hello 1 s, max age 6 s, forward delay
# 4 s (in centesimi di secondo, come li vuole il kernel). Convergenza in ~8 s.
STP_TEMPI="hello_time 100 max_age 600 forward_delay 400"

# stato_porta NS PORTA: forwarding, blocking, listening, learning, disabled
stato_porta() { bridge -n "$1" link show dev "$2" 2>/dev/null | grep -o 'state [a-z]*' | cut -d' ' -f2; }
# id_ponte NS CAMPO: bridge_id (questo ponte) o root_id (la radice che vede) di
# br0, letti da /sys (alcune versioni di «ip -d link» stampano male la radice).
id_ponte() { ip netns exec "$1" cat "/sys/class/net/br0/bridge/$2" 2>/dev/null; }

# attendi_stp NS...: aspetta (fino a 40 s) che STP abbia finito di decidere:
# nessuna porta in ascolto o in apprendimento, tutti d'accordo sulla stessa
# radice, la radice che si riconosce tale, e niente che cambi per 2 secondi.
# (Un'informazione vecchia sulla radice resta valida fino a «max age»: dopo un
# cambio di priorità servono anche 14 s con i tempi della lezione.)
attendi_stp() {
    local k n ora='' prima='' stabile=0 radici=''
    for k in $(seq 1 80); do
        ora='' radici=''
        for n in "$@"; do
            ora+="$n $(id_ponte "$n" root_id) $(bridge -n "$n" link show 2>/dev/null | grep -o 'state [a-z]*' | tr '\n' ' ');"
            radici+="$(id_ponte "$n" root_id)"$'\n'
        done
        if ! grep -Eq 'listening|learning' <<<"$ora" && [[ $(sort -u <<<"${radici%$'\n'}" | wc -l) == 1 ]] &&
            for n in "$@"; do [[ $(id_ponte "$n" bridge_id) == "$(id_ponte "$n" root_id)" ]] && break; done && [[ $ora == "$prima" ]]; then
            stabile=$((stabile + 1))
            ((stabile >= 4)) && return 0
        else
            stabile=0
        fi
        prima=$ora
        sleep 0.5
    done
    return 1
}

# Dopo un cambio di topologia gli switch scordano i MAC imparati sulle porte di
# prima solo dopo qualche secondo: si riprova il ping fino a 15 secondi.
prova_raggiunge_stp() { # NS IP NOME
    local k
    for k in $(seq 1 15); do
        if raggiunge "$1" "$2"; then passa "$1 raggiunge $3 ($2)"; return; fi
        sleep 0.5
    done
    boccia "$1 raggiunge $3 ($2)" "nessuna risposta al ping per 15 secondi"
}

# sicurezza: se c'è un ponte con STP spento in un anello, il correttore taglia
# subito un cavo, perché una tempesta di broadcast bloccherebbe la VM.
_stp_acceso_o_taglia() { # NS... ; l'ultimo argomento è «NS:PORTA» da staccare
    local taglio=${*: -1} n spento=
    for n in "${@:1:$#-1}"; do
        [[ $(ip -n "$n" -d link show br0 2>/dev/null | grep -o 'stp_state [0-9]' | cut -d' ' -f2) == 1 ]] || spento+=" $n"
    done
    if [[ -n $spento ]]; then
        ip -n "${taglio%%:*}" link set "${taglio#*:}" down 2>/dev/null
        boccia "STP è acceso su tutti gli switch" "spento su:$spento; il correttore ha staccato ${taglio#*:} di ${taglio%%:*} per fermare la tempesta"
        return 1
    fi
    passa "STP è acceso su tutti gli switch"
}

_copione_tempesta() {
    cat <<'EOF'
#!/bin/bash
# Dimostrazione: tre switch ad anello SENZA STP. Si lancia con sudo, dura pochi
# secondi e alla fine cancella tutto ciò che ha creato (anche se lo interrompi).
set -u
N="tempesta1 tempesta2 tempesta3 tempesta-h"
pulisci() { for n in $N; do ip netns del "$n" 2>/dev/null; done; }
trap pulisci EXIT
pulisci
for n in $N; do
    ip netns add "$n"
    ip netns exec "$n" sysctl -qw net.ipv6.conf.all.disable_ipv6=1 net.ipv6.conf.default.disable_ipv6=1 2>/dev/null
done
for i in 1 2 3; do ip -n "tempesta$i" link add br0 type bridge; ip -n "tempesta$i" link set br0 up; done
cavo() { ip link add "$2" netns "$1" type veth peer name "$4" netns "$3"
         ip -n "$1" link set "$2" master br0; ip -n "$3" link set "$4" master br0
         ip -n "$1" link set "$2" up; ip -n "$3" link set "$4" up; }
cavo tempesta1 p2 tempesta2 p1
cavo tempesta2 p3 tempesta3 p2
cavo tempesta3 p1 tempesta1 p3
ip -n tempesta1 link set p3 down          # l'anello per ora è aperto
ip link add eth0 netns tempesta-h type veth peer name ph netns tempesta1
ip -n tempesta1 link set ph master br0; ip -n tempesta1 link set ph up
ip -n tempesta-h addr add 192.0.2.1/24 dev eth0; ip -n tempesta-h link set eth0 up
contatore() { ip -n tempesta2 -s link show p1 | awk '/RX:/ {getline; print $2; exit}'; }
misura() { local a b; a=$(contatore); sleep 1; b=$(contatore); echo "   frame ricevuti in un secondo dalla porta p1 di tempesta2: $((b - a))"; }
sleep 1
echo "1. Chiudo l'anello. Nessuno parla."
ip -n tempesta1 link set p3 up; sleep 1; misura
echo "2. La macchina tempesta-h manda UNA sola richiesta ARP (in broadcast)."
timeout 2 ip netns exec tempesta-h arping -c1 -w1 -I eth0 192.0.2.99 >/dev/null 2>&1
misura
echo "3. Stacco un cavo dell'anello."
ip -n tempesta1 link set p3 down; sleep 0.5; misura
EOF
}

variante_10_3() {
    ottetto; X=$C
    caso 200; M=$((C + 16))
    # problema 2: quattro switch ad anello, una radice, costi diversi
    caso 4; RADICE=$((C + 1))
    local costi=(2 4 10 19) i
    C12=; C23=; C34=; C41=
    caso 4; C12=${costi[$C]}; caso 4; C23=${costi[$C]}; caso 4; C34=${costi[$C]}; caso 4; C41=${costi[$C]}
    PRIO=()
    for i in 1 2 3 4; do caso 8; PRIO[i]=$(( (C + 4) * 4096 )); done
    PRIO[RADICE]=4096
    caso 2; LATI=$C
    # problema 3: due guasti fra tre
    caso 3; DUE3=$C
}

_mac_ponte() { mac_da 10 "$((M + 100))" "$1"; }

# swN con br0, STP acceso, i tempi della lezione e un MAC fisso
_ponte_stp() { # NS PRIORITÀ MAC
    nodo "$1"
    ip -n "$1" link add br0 type bridge
    ip -n "$1" link set br0 address "$3"
    # shellcheck disable=SC2086
    ip -n "$1" link set br0 type bridge stp_state 1 priority "$2" $STP_TEMPI
    ip -n "$1" link set br0 up
}
_cavo_stp() { # NS1 PORTA1 NS2 PORTA2 COSTO
    ip link add "$2" netns "$1" type veth peer name "$4" netns "$3"
    ip -n "$1" link set "$2" master br0; ip -n "$3" link set "$4" master br0
    bridge -n "$1" link set dev "$2" cost "$5"; bridge -n "$3" link set dev "$4" cost "$5"
    ip -n "$1" link set "$2" up; ip -n "$3" link set "$4" up
}

# L'anello di quattro switch del problema 2 (e, con altri valori, del 3)
_anello4() { # PRIO1 PRIO2 PRIO3 PRIO4 C12 C23 C34 C41
    local i pr=("$1" "$2" "$3" "$4")
    for i in 1 2 3 4; do _ponte_stp "sw$i" "${pr[i-1]}" "$(_mac_ponte "$i")"; done
    _cavo_stp sw1 p2 sw2 p1 "$5"
    _cavo_stp sw2 p3 sw3 p2 "$6"
    _cavo_stp sw3 p4 sw4 p3 "$7"
    _cavo_stp sw4 p1 sw1 p4 "$8"
}

# I due collegamenti da guardare nel problema 2
_lati() { if ((LATI == 0)); then echo "sw1-sw2 sw3-sw4"; else echo "sw2-sw3 sw4-sw1"; fi; }

# filo_stp FILE_PCAP: «bpdu MITTENTE radice=NOME costo=N», una riga per ogni
# BPDU di configurazione diversa (le ripetizioni ogni secondo contano una volta).
filo_stp() {
    local mappa
    mappa=$(mappa_nomi)
    tcpdump -nn -v -r "$1" stp 2>/dev/null | awk -v mappa="$mappa" '
        BEGIN { n = split(mappa, r, "\n"); for (i = 1; i <= n; i++) { split(r[i], c, " "); nome[c[1]] = c[2] } }
        function chi(m) { m = tolower(m); return (m in nome) ? nome[m] : "?" }
        /STP 802.1d, Config/ { if (match($0, /bridge-id [0-9a-f]+\.[0-9a-f:]+/)) { s = substr($0, RSTART + 10, RLENGTH - 10); sub(/^[0-9a-f]+\./, "", s); da = chi(s); ok = 1 } else ok = 0; next }
        ok && /root-id/ {
            s = $0; sub(/.*root-id [0-9a-f]+\./, "", s); sub(/,.*/, "", s)
            costo = $0; sub(/.*root-pathcost /, "", costo); sub(/[^0-9].*/, "", costo)
            print "bpdu " da " radice=" chi(s) " costo=" costo; ok = 0
        }' | sort -u
}

prepara_10_3() {
    serve bridge iproute
    serve arping iputils
    pulisci_rete
    _copione_tempesta >dati/tempesta.sh
    chmod 755 dati/tempesta.sh
    local l
    variante "Problema 1: rete 192.168.$X.0/24, h1 .1 (su sw2), h2 .2 (su sw3)." \
        "Problema 2: quattro switch ad anello sw1 - sw2 - sw3 - sw4 - sw1, tempi della lezione." \
        "  Priorità: sw1 ${PRIO[1]}, sw2 ${PRIO[2]}, sw3 ${PRIO[3]}, sw4 ${PRIO[4]}." \
        "  Costi (uguali alle due estremità): sw1-sw2 $C12, sw2-sw3 $C23, sw3-sw4 $C34, sw4-sw1 $C41." \
        "  I MAC dei ponti: sw1 $(_mac_ponte 1), sw2 $(_mac_ponte 2), sw3 $(_mac_ponte 3), sw4 $(_mac_ponte 4)."
    for l in $(_lati); do variante "  previsione-$l.txt: le BPDU sul collegamento $l."; done
    variante "Problema 3: la rete del guasto si accende con  sudo ./prepara.sh 10 3 --seme $VSEME --guasto"
    if [[ ${PREPARA_OPZ:-} == --guasto ]]; then
        _guasto_10_3
        leggimi "Rete del problema 3 accesa (aspetta 10 secondi che STP decida): h1 su sw2, h2 su sw4."
    fi
}

p_10_3_1() {
    lancia 1 || return
    local p=192.168.$X n st atteso visto
    for n in sw1 sw2 sw3 h1 h2; do esiste_ns "$n" || { boccia "il namespace $n esiste" "non c'è"; return; }; done
    _stp_acceso_o_taglia sw1 sw2 sw3 sw1:p3 || return
    for n in sw1 sw2 sw3; do
        uguale "$n: tempi di STP (hello, max age, forward delay in centesimi)" "100 600 400" \
            "$(ip -n "$n" -d link show br0 | grep -o 'hello_time [0-9]*\|max_age [0-9]*\|forward_delay [0-9]*' | sort | awk '{v[$1] = $2} END {print v["hello_time"], v["max_age"], v["forward_delay"]}')"
    done
    attendi_stp sw1 sw2 sw3 || nota "STP non aveva ancora finito dopo 40 secondi"
    for n in sw2 sw3; do
        uguale "$n riconosce sw1 come radice" "$(id_ponte sw1 bridge_id)" "$(id_ponte "$n" root_id)"
    done
    atteso="sw1:p2=forwarding sw1:p3=forwarding sw2:p1=forwarding sw2:p3=forwarding sw2:ph=forwarding sw3:p1=forwarding sw3:p2=blocking sw3:ph=forwarding"
    visto=
    for st in $atteso; do st=${st%%=*}; visto+="$st=$(stato_porta "${st%%:*}" "${st#*:}") "; done
    uguale "stati delle porte (bloccata solo p2 di sw3)" "$atteso" "${visto% }"
    prova_raggiunge_stp h1 "$p.2" h2
    vero "il traffico fra h1 e h2 passa da sw1 (sw1 ha imparato i loro MAC)" bash -c \
        "f=\$(bridge -n sw1 fdb show br br0 | grep -v permanent); grep -qi '$(ip -n h1 -o link show eth0 | grep -o 'ether [^ ]*' | cut -d' ' -f2)' <<<\"\$f\" && grep -qi '$(ip -n h2 -o link show eth0 | grep -o 'ether [^ ]*' | cut -d' ' -f2)' <<<\"\$f\""
}

p_10_3_2() {
    local l a b f
    for l in $(_lati); do
        [[ -f $L/previsione-$l.txt ]] || { boccia "c'è previsione-$l.txt" "manca"; return; }
    done
    pulisci_rete
    _anello4 "${PRIO[1]}" "${PRIO[2]}" "${PRIO[3]}" "${PRIO[4]}" "$C12" "$C23" "$C34" "$C41"
    sleep 2
    attendi_stp sw1 sw2 sw3 sw4 || nota "STP non aveva ancora finito dopo 40 secondi"
    sleep 2
    for l in $(_lati); do
        a=${l%-*} b=${l#*-}
        # la porta di a verso b si chiama p<numero di b>
        cattura_avvia "$a" "p${b#sw}" "$BASE/stp-$l.pcap" stp
        sleep 3
        cattura_ferma 0.2
        f=$L/previsione-$l.txt
        uguale "BPDU sul collegamento $l" "$(righe_previsione "$f" | sort -u)" "$(filo_stp "$BASE/stp-$l.pcap" | tr '[:upper:]' '[:lower:]')"
    done
    pulisci_rete
}

# Problema 3: la rete prevista (radice sw1, bloccata solo p4 di sw3) e due guasti.
PRIO3=(0 4096 8192 32768 16384)
_due_guasti_10_3() { case $DUE3 in 0) echo "radice costo" ;; 1) echo "radice guardia" ;; *) echo "costo guardia" ;; esac; }

_guasto_10_3() {
    local n i g
    _anello4 "${PRIO3[1]}" "${PRIO3[2]}" "${PRIO3[3]}" "${PRIO3[4]}" 10 10 10 10
    nodo h1 h2
    cavo h1 eth0 "192.168.$X.1/24" sw2 ph -
    cavo h2 eth0 "192.168.$X.2/24" sw4 ph -
    ip -n sw2 link set ph master br0; ip -n sw4 link set ph master br0
    for g in $(_due_guasti_10_3); do
        case $g in
            radice) ip -n sw4 link set br0 type bridge priority 0 ;;
            costo) bridge -n sw3 link set dev p2 cost 100 ;;
            guardia) bridge -n sw2 link set dev p1 guard on ;;
        esac
    done
    for n in sw1 sw2 sw3 sw4 h1 h2; do
        for i in $(interfacce "$n"); do ip -n "$n" link set "$i" alias "lab-$VSEME"; done
    done
    sleep 1
}

p_10_3_3() {
    local n i ok=si c giusti atteso visto st
    giusti=$(_due_guasti_10_3 | tr ' ' '\n' | sort | paste -sd' ' -)
    c=$(leggi_risposta cause | tr ',' ' ' | tr -s ' ' '\n' | grep -v '^$' | sort | paste -sd' ' -)
    uguale "le due cause" "$giusti" "$c"
    for n in sw1 sw2 sw3 sw4 h1 h2; do
        esiste_ns "$n" || { boccia "la rete del guasto è accesa" "manca $n: rilancia prepara.sh 10 3 --seme $VSEME --guasto"; return; }
        for i in $(interfacce "$n"); do
            ip -n "$n" link show "$i" | grep -q "alias lab-$VSEME" || ok=no
        done
    done
    uguale "riparata sul posto, non rifatta da capo" si "$ok"
    attendi_stp sw1 sw2 sw3 sw4 || nota "STP non aveva ancora finito dopo 40 secondi"
    for n in sw2 sw3 sw4; do uguale "$n riconosce sw1 come radice" "$(id_ponte sw1 bridge_id)" "$(id_ponte "$n" root_id)"; done
    atteso="sw1:p2=forwarding sw1:p4=forwarding sw2:p1=forwarding sw2:p3=forwarding sw3:p2=forwarding sw3:p4=blocking sw4:p1=forwarding sw4:p3=forwarding"
    visto=
    for st in $atteso; do st=${st%%=*}; visto+="$st=$(stato_porta "${st%%:*}" "${st#*:}") "; done
    uguale "stati delle porte (bloccata solo p4 di sw3)" "$atteso" "${visto% }"
    # Con 802.1D un MAC imparato sulla strada di prima può restare fino a 5 minuti
    # (RSTP svuota le tabelle a ogni cambio): il correttore le svuota prima del ping.
    for n in sw1 sw2 sw3 sw4; do ip -n "$n" link set br0 type bridge fdb_flush; done
    prova_raggiunge_stp h1 "192.168.$X.2" h2
}
