# shellcheck shell=bash
# shellcheck disable=SC2034,SC2154,SC2153  # variabili condivise con prepara.sh e verifica.sh
# Modulo 12 — OSPF con FRRouting. Lezione 1: i vicini. Lezione 2: la strada più
# corta. Lezione 3: aree e annunci. I router sono namespace con i demoni di
# FRRouting accesi da frr_avvia (lib/comune.sh); il correttore guarda soprattutto
# il kernel (rotte «proto ospf», strade a TTL crescente) e gli Hello sul filo.

# Problemi che leggono la rete lasciata accesa da prepara.sh (verifica.sh li prova per primi)
VIVE_12_1="3"
VIVE_12_2="3"
VIVE_12_3="3"

# I tempi delle lezioni, su ogni interfaccia OSPF: Hello ogni secondo, vicino morto dopo 4
OSPF_TEMPI=("ip ospf hello-interval 1" "ip ospf dead-interval 4")

# ---- Comuni ------------------------------------------------------------------

# ospf_hello FILE_PCAP: per ogni router che manda Hello, l'ultimo Hello visto, in una
# riga: «IP rid=ID area=A hello=N dead=N maschera=M prio=N dr=IP|- bdr=IP|- vicini=ID,ID|-»
ospf_hello() {
    tcpdump -nn -v -r "$1" 'ip proto 89' 2>/dev/null | python3 -c '
import re, sys
ultimo, cur = {}, None
def chiudi():
    if cur and cur.get("src"):
        ultimo[cur["src"]] = cur
for riga in sys.stdin:
    if re.match(r"^\d", riga):
        chiudi(); cur = {}
        continue
    if cur is None:
        continue
    m = re.search(r"^\s*(\d+\.\d+\.\d+\.\d+) > [\d.]+: OSPFv2, Hello", riga)
    if m:
        cur.update(src=m.group(1), dr="-", bdr="-", vicini=[], lista=False)
        continue
    if "src" not in cur:
        continue
    m = re.search(r"Router-ID ([\d.]+), (Backbone Area|Area ([\d.]+))", riga)
    if m:
        cur["rid"] = m.group(1); cur["area"] = m.group(3) or "0.0.0.0"
    m = re.search(r"Hello Timer (\d+)s, Dead Timer (\d+)s, Mask ([\d.]+), Priority (\d+)", riga)
    if m:
        cur["hello"], cur["dead"], cur["maschera"], cur["prio"] = m.groups()
    m = re.search(r"(?<!Backup )Designated Router ([\d.]+)", riga)
    if m:
        cur["dr"] = m.group(1)
    m = re.search(r"Backup Designated Router ([\d.]+)", riga)
    if m:
        cur["bdr"] = m.group(1)
    if "Neighbor List:" in riga:
        cur["lista"] = True
        continue
    if cur.get("lista") and re.match(r"^\s+\d+\.\d+\.\d+\.\d+\s*$", riga):
        cur["vicini"].append(riga.strip())
chiudi()
chiave = lambda ip: tuple(int(x) for x in ip.split("."))
for src in sorted(ultimo, key=chiave):
    c = ultimo[src]
    v = ",".join(sorted(c["vicini"], key=chiave)) or "-"
    print(src, "rid=%s area=%s hello=%s dead=%s maschera=%s prio=%s dr=%s bdr=%s vicini=%s" % (
        c.get("rid", "?"), c.get("area", "?"), c.get("hello", "?"), c.get("dead", "?"),
        c.get("maschera", "?"), c.get("prio", "?"), c["dr"], c["bdr"], v))
'
}

# ospf_cattura NS IF SECONDI FILE: i pacchetti OSPF passati su un'interfaccia
ospf_cattura() {
    cattura_avvia "$1" "$2" "$4" ip proto 89
    sleep "$3"
    cattura_ferma
}

# campo_hello RIGA CAMPO: il valore di «campo=...» in una riga di ospf_hello
campo_hello() { sed -n "s/.* $2=\([^ ]*\).*/\1/p" <<<"$1"; }

# rotta_ospf NS PREFISSO: «si» se NS ha una rotta per PREFISSO imparata da OSPF
rotta_ospf() { if [[ -n $(ip -n "$1" route show "$2" proto ospf 2>/dev/null) ]]; then echo si; else echo no; fi; }

# ospf_attendi SECONDI "NS PREFISSO"...: aspetta che ogni NS abbia la sua rotta OSPF
ospf_attendi() {
    local fine=$((SECONDS + $1)) c ns pref ok
    shift
    while ((SECONDS < fine)); do
        ok=si
        for c in "$@"; do
            read -r ns pref <<<"$c"
            if [[ $(rotta_ospf "$ns" "$pref") == no ]]; then ok=no; break; fi
        done
        [[ $ok == si ]] && return 0
        sleep 1
    done
    return 1
}

# prova_strada_entro SECONDI NS IP "ATTESA": come prova_strada, ma lascia a OSPF il
# tempo di ricalcolare le rotte (riprova finché la strada è quella attesa)
# ospf_stabile MAX NS...: aspetta (fino a MAX secondi) che le rotte OSPF dei router
# dati restino uguali per 7 secondi di fila. Quando la rete cambia spesso FRR
# rimanda i ricalcoli (SPF), fino a 5 s l'uno dall'altro: le prime rotte che
# compaiono non sono per forza quelle finali.
ospf_stabile() {
    local fine=$((SECONDS + $1)) ns ora prima='' fermo=0
    shift
    while ((SECONDS < fine)); do
        ora=''
        for ns in "$@"; do ora+="$ns $(ip -n "$ns" route show proto ospf 2>/dev/null)"$'\n'; done
        if [[ $ora == "$prima" ]]; then
            fermo=$((fermo + 1))
            ((fermo >= 7)) && return 0
        else
            fermo=0
        fi
        prima=$ora
        sleep 1
    done
    return 1
}

prova_strada_entro() {
    local fine=$((SECONDS + $1)) s
    while :; do
        s=$(salti "$2" "$3")
        [[ $s == "$4" ]] && break
        ((SECONDS < fine)) || break
        sleep 1
    done
    uguale "strada da $2 verso $3" "$4" "$s"
}

# _ospf NS RID "IF..." "RETE area A"...: OSPF del kit, con i tempi della lezione
# sulle interfacce date; le righe in più (dopo «--») vanno sotto «router ospf»
_ospf() {
    local ns=$1 rid=$2 ifs=$3 i r sotto=no
    shift 3
    local -a righe=()
    for i in $ifs; do righe+=("interface $i" "${OSPF_TEMPI[@]}" "exit"); done
    righe+=("router ospf" "ospf router-id $rid")
    for r in "$@"; do
        if [[ $r == -- ]]; then sotto=si; continue; fi
        if [[ $sotto == si ]]; then righe+=("$r"); else righe+=("network $r"); fi
    done
    frr_avvia "$ns" ospfd && frr_conf "$ns" "${righe[@]}"
}

# _alias_lab NS...: il segno del kit su ogni interfaccia (riparata sul posto?)
_alias_lab() {
    local n i
    for n in "$@"; do
        for i in $(ip -n "$n" -o link show | awk -F': ' '$2 != "lo" {sub("@.*", "", $2); print $2}'); do
            ip -n "$n" link set dev "$i" alias "lab-$VSEME"
        done
    done
}
_alias_intatti() {
    local n i
    for n in "$@"; do
        esiste_ns "$n" || { echo "manca $n"; return; }
        for i in $(ip -n "$n" -o link show | awk -F': ' '$2 != "lo" {sub("@.*", "", $2); print $2}'); do
            ip -n "$n" link show dev "$i" | grep -q "alias lab-$VSEME" || { echo "$n $i rifatta"; return; }
        done
    done
    echo si
}

# rid_di N: l'identificativo del router rN nella variante (RID è un array)
rid_di() { echo "${RID[$1]}"; }

# ---- Lezione 1: i vicini ------------------------------------------------------

variante_12_1() {
    ottetto; X=$C
    local -a cifre=(1 2 3 4 5 6 7 8 9) c n
    RID=(-)
    for n in 1 2 3; do
        caso "${#cifre[@]}"; c=${cifre[$C]}
        RID+=("$c.$c.$c.$c")
        cifre=("${cifre[@]:0:$C}" "${cifre[@]:$((C + 1))}")
    done
    # problema 1: le priorità dei tre router, uno schema fra quattro
    local -a p
    caso 4
    case $C in
        0) p=(1 1 1) ;;
        1) p=(0 50 50) ;;
        2) p=(10 20 30) ;;
        *) p=(0 0 1) ;;
    esac
    # mescolate fra r1, r2, r3
    PRIO1=(-)
    while ((${#p[@]})); do caso "${#p[@]}"; PRIO1+=("${p[$C]}"); p=("${p[@]:0:$C}" "${p[@]:$((C + 1))}"); done
    # problema 2: chi deve essere DR, chi BDR, chi mai DR
    local -a t=(1 2 3)
    caso 3; DR2=${t[$C]}; t=("${t[@]:0:$C}" "${t[@]:$((C + 1))}")
    caso 2; BDR2=${t[$C]}; MAI2=${t[$((1 - C))]}
    # problema 3: due guasti fra cinque, su due router diversi
    local -a g=(tempi area mtu maschera passiva)
    caso 5; G1=${g[$C]}; g=("${g[@]:0:$C}" "${g[@]:$((C + 1))}")
    caso 4; G2=${g[$C]}
    caso 3; F1=$((C + 1)); caso 2; F2=$(( (F1 + C) % 3 + 1 ))
}

prepara_12_1() {
    serve vtysh frr
    serve python3 python3
    pulisci_rete
    variante "Router: r1 ${RID[1]}, r2 ${RID[2]}, r3 ${RID[3]} (identificativi OSPF); le reti cominciano con 10.$X." \
        "Problema 1: priorità sul segmento comune: r1 ${PRIO1[1]}, r2 ${PRIO1[2]}, r3 ${PRIO1[3]}." \
        "Problema 2: DR r$DR2, BDR r$BDR2, mai DR r$MAI2." \
        "Problema 3: la rete del guasto si accende con  sudo ./prepara.sh 12 1 --seme $VSEME --guasto"
    if [[ ${PREPARA_OPZ:-} == --guasto ]]; then
        _rete_12_1 1 1 1
        _guasto_12_1
        leggimi "Rete del problema 3 accesa: r1, r2, r3 sullo switch sw (10.$X.0.0/24), con le LAN 10.$X.1.0/24, 10.$X.2.0/24, 10.$X.3.0/24" \
            "e le macchine h1, h2, h3. Console dei router: sudo vtysh -N r1 (e r2, r3)."
    fi
}

# La rete della lezione: lo switch sw (un ponte), r1 r2 r3 con eth0 sullo switch,
# ognuno con la sua LAN e una macchina. Gli argomenti sono le priorità; le eth0 si
# accendono tutte insieme dopo la configurazione, così l'elezione del DR non dipende
# da chi parte prima.
_rete_12_1() {
    local x=10.$X n
    nodo sw
    ip -n sw link add br0 type bridge
    ip -n sw link set br0 up
    for n in 1 2 3; do
        router "r$n"
        nodo "h$n"
        cavo "r$n" eth0 "$x.0.$n/24" sw "p$n" -
        ip -n sw link set dev "p$n" master br0
        ip -n "r$n" link set dev eth0 down
        cavo "r$n" lan "$x.$n.1/24" "h$n" eth0 "$x.$n.10/24"
        ip -n "h$n" route add default via "$x.$n.1"
    done
    for n in 1 2 3; do
        _ospf "r$n" "$(rid_di "$n")" "eth0 lan" "$x.0.0/24 area 0" "$x.$n.0/24 area 0" || return 1
        frr_conf "r$n" "interface eth0" "ip ospf priority ${!n}" "interface lan" "ip ospf passive"
    done
    for n in 1 2 3; do ip -n "r$n" link set dev eth0 up; done
}

# _rifai_elezione: spegne e riaccende insieme le eth0 dei tre router (nuova elezione)
_rifai_elezione() {
    local n
    for n in 1 2 3; do ip -n "r$n" link set dev eth0 down 2>/dev/null; done
    sleep 1
    for n in 1 2 3; do ip -n "r$n" link set dev eth0 up 2>/dev/null; done
}

# Le rotte che ogni router deve avere quando OSPF ha finito: le LAN degli altri due
_attese_12_1() {
    local n m
    for n in 1 2 3; do
        for m in 1 2 3; do
            ((n == m)) || echo "r$n 10.$X.$m.0/24"
        done
    done
}

p_12_1_1() {
    local f=$L/previsione.txt riga ip nome visto=""
    if [[ ! -f $f ]]; then boccia "c'è la previsione" "manca previsione.txt"; return; fi
    pulisci_rete
    _rete_12_1 "${PRIO1[1]}" "${PRIO1[2]}" "${PRIO1[3]}" || { boccia "FRRouting parte" "vedi i messaggi qui sopra"; return; }
    local -a attese
    mapfile -t attese < <(_attese_12_1)
    if ! ospf_attendi 40 "${attese[@]}"; then
        boccia "OSPF ha finito di lavorare" "dopo 40 secondi mancano ancora delle rotte"
        pulisci_rete
        return
    fi
    sleep 2
    ospf_cattura sw br0 3 "$BASE/hello.pcap"
    while read -r ip riga; do
        nome=$(ns_di "$ip")
        visto+="hello $nome rid=$(campo_hello " $riga" rid) prio=$(campo_hello " $riga" prio) dr=$(campo_hello " $riga" dr) bdr=$(campo_hello " $riga" bdr) vicini=$(campo_hello " $riga" vicini)"$'\n'
    done < <(ospf_hello "$BASE/hello.pcap")
    confronta_filo "gli Hello sul segmento comune" "$f" "${visto%$'\n'}"
    pulisci_rete
}

p_12_1_2() {
    lancia 2 || return
    local x=10.$X n riga righe ip
    for n in sw r1 r2 r3 h1 h2 h3; do esiste_ns "$n" || { boccia "il namespace $n esiste" "non c'è"; return; }; done
    _rifai_elezione
    local -a attese
    mapfile -t attese < <(_attese_12_1)
    if ! ospf_attendi 40 "${attese[@]}"; then
        boccia "ogni router impara le LAN degli altri due da OSPF" "dopo 40 secondi mancano delle rotte «proto ospf»"
        return
    fi
    passa "ogni router impara le LAN degli altri due da OSPF"
    sleep 2
    ospf_cattura sw br0 3 "$BASE/hello.pcap"
    righe=$(ospf_hello "$BASE/hello.pcap")
    for n in 1 2 3; do
        riga=$(grep "^$x\.0\.$n " <<<"$righe")
        uguale "r$n: identificativo nei suoi Hello" "$(rid_di "$n")" "$(campo_hello " $riga" rid)"
        uguale "r$n: area, Hello e Dead" "0.0.0.0 1 4" "$(campo_hello " $riga" area) $(campo_hello " $riga" hello) $(campo_hello " $riga" dead)"
    done
    riga=$(grep "^$x\.0\.$DR2 " <<<"$righe")
    uguale "il DR scritto negli Hello è r$DR2" "$x.0.$DR2" "$(campo_hello " $riga" dr)"
    uguale "il BDR scritto negli Hello è r$BDR2" "$x.0.$BDR2" "$(campo_hello " $riga" bdr)"
    riga=$(grep "^$x\.0\.$MAI2 " <<<"$righe")
    uguale "r$MAI2 non può mai diventare DR (priorità 0)" 0 "$(campo_hello " $riga" prio)"
    # sulle LAN i tempi sono quelli di fabbrica (un Hello ogni 10 s): si ascoltano
    # le tre LAN insieme per 11 secondi, così un Hello, se c'è, si vede di sicuro
    local -a pid=()
    for n in 1 2 3; do
        cattura_avvia "r$n" lan "$BASE/lan$n.pcap" ip proto 89
        pid+=("$CATTURA_PID")
    done
    sleep 11
    kill "${pid[@]}" 2>/dev/null; wait "${pid[@]}" 2>/dev/null
    for n in 1 2 3; do
        uguale "nessun pacchetto OSPF verso la LAN di r$n" 0 "$(tcpdump -nn -r "$BASE/lan$n.pcap" 2>/dev/null | wc -l)"
    done
    prova_raggiunge h1 "$x.3.10" "h3"
    prova_strada h1 "$x.3.10" "r1 r3 h3"
    prova_raggiunge h2 "$x.1.10" "h1"
}

_guasto_12_1() {
    local x=10.$X g f
    for g in "$G1:$F1" "$G2:$F2"; do
        f=r${g#*:}
        case ${g%%:*} in
            tempi) frr_conf "$f" "interface eth0" "ip ospf hello-interval 3" ;;
            area) frr_conf "$f" "router ospf" "no network $x.0.0/24 area 0" "network $x.0.0/24 area 1" ;;
            mtu) ip -n "$f" link set dev eth0 mtu 1400 ;;
            maschera) ip -n "$f" addr del "$x.0.${f#r}/24" dev eth0
                      ip -n "$f" addr add "$x.0.${f#r}/25" dev eth0 ;;
            passiva) frr_conf "$f" "interface eth0" "ip ospf passive" ;;
        esac
    done
    _alias_lab sw r1 r2 r3 h1 h2 h3
}

p_12_1_3() {
    local x=10.$X n riga righe giusti c
    giusti=$(printf '%s\n' "$G1" "$G2" | sort | paste -sd' ' -)
    c=$(leggi_risposta cause | tr ',' ' ' | tr -s ' ' '\n' | grep -v '^$' | sort | paste -sd' ' -)
    uguale "le due cause" "$giusti" "$c"
    uguale "riparata sul posto, non rifatta da capo" si "$(_alias_intatti sw r1 r2 r3 h1 h2 h3)"
    for n in 1 2 3; do
        esiste_ns "r$n" || return
        uguale "r$n: eth0 con MTU 1500 e indirizzo /24" "1500 $x.0.$n/24" \
            "$(ip -n "r$n" -o link show dev eth0 | grep -o 'mtu [0-9]*' | cut -d' ' -f2) $(ip -n "r$n" -o -4 addr show dev eth0 | awk '{print $4}' | paste -sd' ' -)"
    done
    local -a attese
    mapfile -t attese < <(_attese_12_1)
    ospf_attendi 20 "${attese[@]}"
    ospf_cattura sw br0 3 "$BASE/hello.pcap"
    righe=$(ospf_hello "$BASE/hello.pcap")
    for n in 1 2 3; do
        riga=$(grep "^$x\.0\.$n " <<<"$righe")
        uguale "r$n: Hello con area 0, tempi 1 e 4, maschera /24" "0.0.0.0 1 4 255.255.255.0" \
            "$(campo_hello " $riga" area) $(campo_hello " $riga" hello) $(campo_hello " $riga" dead) $(campo_hello " $riga" maschera)"
    done
    for c in "${attese[@]}"; do
        uguale "${c% *} impara ${c#* } da OSPF" si "$(rotta_ospf "${c% *}" "${c#* }")"
    done
    prova_raggiunge h1 "$x.2.10" "h2"
    prova_raggiunge h1 "$x.3.10" "h3"
    prova_raggiunge h2 "$x.3.10" "h3"
}

# ---- Lezione 2: la strada più corta --------------------------------------------

# La rete del quadrato: r1 r2 r3 r4, i lati r1-r2, r2-r4, r1-r3, r3-r4 e la diagonale
# r1-r4. In rI l'interfaccia verso rJ si chiama rJ; il transito I-J (I < J) è
# 10.X.IJ.0/30, .1 da rI e .2 da rJ. h1 sulla LAN di r1, h4 su quella di r4.
LATI_12_2="1-2 2-4 1-3 3-4 1-4"

# _quadrato "COSTO_12 COSTO_24 COSTO_13 COSTO_34 COSTO_14": costruisce e accende OSPF
_quadrato() {
    local x=10.$X n l i j k=0 ifs
    local -a c righe reti
    read -ra c <<<"$1"
    for n in 1 2 3 4; do router "r$n"; done
    nodo h1 h4
    for l in $LATI_12_2; do
        i=${l%-*}; j=${l#*-}
        cavo "r$i" "r$j" "$x.$i$j.1/30" "r$j" "r$i" "$x.$i$j.2/30"
    done
    cavo r1 lan "$x.1.1/24" h1 eth0 "$x.1.10/24"
    cavo r4 lan "$x.4.1/24" h4 eth0 "$x.4.10/24"
    ip -n h1 route add default via "$x.1.1"
    ip -n h4 route add default via "$x.4.1"
    for n in 1 2 3 4; do
        ifs="" reti=()
        for l in $LATI_12_2; do
            i=${l%-*}; j=${l#*-}
            if ((i == n)); then ifs+=" r$j"; reti+=("$x.$i$j.0/30 area 0"); fi
            if ((j == n)); then ifs+=" r$i"; reti+=("$x.$i$j.0/30 area 0"); fi
        done
        if ((n == 1 || n == 4)); then reti+=("$x.$n.0/24 area 0"); fi
        _ospf "r$n" "$n.$n.$n.$n" "$ifs" "${reti[@]}" || return 1
        if ((n == 1 || n == 4)); then frr_conf "r$n" "interface lan" "ip ospf passive"; fi
        righe=()
        for i in $ifs; do righe+=("interface $i" "ip ospf network point-to-point"); done
        frr_conf "r$n" "${righe[@]}"
    done
    # i costi, uguali ai due capi di ogni lato; la LAN costa 10
    for l in $LATI_12_2; do
        i=${l%-*}; j=${l#*-}
        frr_conf "r$i" "interface r$j" "ip ospf cost ${c[$k]}"
        frr_conf "r$j" "interface r$i" "ip ospf cost ${c[$k]}"
        k=$((k + 1))
    done
    frr_conf r1 "interface lan" "ip ospf cost 10"
    frr_conf r4 "interface lan" "ip ospf cost 10"
}

# La rete del problema 1: cinque router, sette collegamenti, costi potenze di due
# (due strade diverse non costano mai uguale). rN ha l'indirizzo 10.X.255.N/32 su lo.
LATI_12_2_1="1-2 1-3 2-3 2-4 2-5 3-5 4-5"

variante_12_2() {
    ottetto; X=$C
    local -a p=(1 2 4 8 16 32 64)
    COSTI1=()
    while ((${#p[@]})); do caso "${#p[@]}"; COSTI1+=("${p[$C]}"); p=("${p[@]:0:$C}" "${p[@]:$((C + 1))}"); done
    # problema 3: due guasti fra tre
    caso 3
    case $C in 0) GUASTI2="costo passiva" ;; 1) GUASTI2="costo tempi" ;; *) GUASTI2="passiva tempi" ;; esac
}

_rete_12_2_1() {
    local x=10.$X n l i j k=0 ifs
    for n in 1 2 3 4 5; do
        router "r$n"
        ip -n "r$n" addr add "$x.255.$n/32" dev lo
    done
    for l in $LATI_12_2_1; do
        i=${l%-*}; j=${l#*-}
        cavo "r$i" "r$j" "$x.$i$j.1/30" "r$j" "r$i" "$x.$i$j.2/30"
    done
    for n in 1 2 3 4 5; do
        ifs=""
        for l in $LATI_12_2_1; do
            i=${l%-*}; j=${l#*-}
            ((i == n)) && ifs+=" r$j"
            ((j == n)) && ifs+=" r$i"
        done
        _ospf "r$n" "$n.$n.$n.$n" "$ifs" "$x.0.0/16 area 0" || return 1
        for i in $ifs; do frr_conf "r$n" "interface $i" "ip ospf network point-to-point"; done
    done
    for l in $LATI_12_2_1; do
        i=${l%-*}; j=${l#*-}
        frr_conf "r$i" "interface r$j" "ip ospf cost ${COSTI1[$k]}"
        frr_conf "r$j" "interface r$i" "ip ospf cost ${COSTI1[$k]}"
        k=$((k + 1))
    done
}

prepara_12_2() {
    serve vtysh frr
    serve python3 python3
    pulisci_rete
    local l k=0 tab=""
    for l in $LATI_12_2_1; do tab+=" r${l%-*}-r${l#*-} ${COSTI1[$k]};"; k=$((k + 1)); done
    variante "Le reti cominciano con 10.$X." \
        "Problema 1: costi dei collegamenti (uguali ai due capi):${tab%;}." \
        "Problema 3: la rete del guasto si accende con  sudo ./prepara.sh 12 2 --seme $VSEME --guasto" \
        "Previsioni: la loro rete si accende con  sudo ./prepara.sh 12 2 --seme $VSEME --prova"
    case ${PREPARA_OPZ:-} in
        --guasto)
            _quadrato "10 10 30 30 40" || return 1
            _guasto_12_2
            leggimi "Rete del problema 3 accesa: il quadrato r1 r2 r3 r4 con la diagonale r1-r4, h1 sulla LAN di r1, h4 su quella di r4." ;;
        --prova)
            _quadrato "10 10 10 10 50" || return 1
            leggimi "Rete delle Previsioni accesa: il quadrato r1 r2 r3 r4 con la diagonale r1-r4; costi r1-r2 10, r2-r4 10, r1-r3 10, r3-r4 10, r1-r4 50." ;;
    esac
}

p_12_2_1() {
    local x=10.$X n s v
    pulisci_rete
    _rete_12_2_1 || { boccia "FRRouting parte" "vedi i messaggi qui sopra"; return; }
    if ! ospf_attendi 40 "r1 $x.255.2/32" "r1 $x.255.3/32" "r1 $x.255.4/32" "r1 $x.255.5/32"; then
        boccia "OSPF ha finito di lavorare" "dopo 40 secondi r1 non ha ancora tutte le rotte"
        pulisci_rete
        return
    fi
    ospf_stabile 60 r1 r2 r3 r4 r5 || nota "le rotte OSPF cambiavano ancora dopo 60 secondi"
    for n in 2 3 4 5; do
        v=$(leggi_risposta "strada_r$n")
        if [[ -z $v ]]; then boccia "strada_r$n" "manca la riga «strada_r$n: ...» in risposte.txt"; continue; fi
        s=$(salti r1 "$x.255.$n")
        if [[ $v == "$(norm "$s")" ]]; then passa "strada_r$n"; else boccia "strada_r$n" "«$v» non è la strada che OSPF ha scelto"; fi
    done
    pulisci_rete
}

p_12_2_2() {
    lancia 2 || return
    local x=10.$X n
    for n in r1 r2 r3 r4 h1 h4; do esiste_ns "$n" || { boccia "il namespace $n esiste" "non c'è"; return; }; done
    if ! ospf_attendi 40 "r1 $x.4.0/24" "r4 $x.1.0/24"; then
        boccia "r1 e r4 imparano le LAN da OSPF" "dopo 40 secondi mancano le rotte «proto ospf»"
        return
    fi
    prova_strada_entro 10 h1 "$x.4.10" "r1 r2 r4 h4"
    prova_strada_entro 10 h4 "$x.1.10" "r4 r2 r1 h1"
    ip -n r1 link set dev r2 down
    prova_strada_entro 15 h1 "$x.4.10" "r1 r4 h4"
    prova_strada_entro 15 h4 "$x.1.10" "r4 r1 h1"
    ip -n r1 link set dev r4 down
    prova_strada_entro 15 h1 "$x.4.10" "r1 r3 r4 h4"
    prova_strada_entro 15 h4 "$x.1.10" "r4 r3 r1 h1"
    ip -n r1 link set dev r2 up
    ip -n r1 link set dev r4 up
}

# Il quadrato del guasto: documentato con i costi «10 10 30 30 40»
_guasto_12_2() {
    local g
    for g in $GUASTI2; do
        case $g in
            costo) frr_conf r2 "interface r4" "ip ospf cost 50" ;;
            passiva) frr_conf r4 "interface r1" "ip ospf passive" ;;
            tempi) frr_conf r1 "interface r4" "ip ospf dead-interval 10" ;;
        esac
    done
    _alias_lab r1 r2 r3 r4 h1 h4
}

p_12_2_3() {
    local x=10.$X c
    c=$(leggi_risposta cause | tr ',' ' ' | tr -s ' ' '\n' | grep -v '^$' | sort | paste -sd' ' -)
    uguale "le due cause" "$GUASTI2" "$c"
    uguale "riparata sul posto, non rifatta da capo" si "$(_alias_intatti r1 r2 r3 r4 h1 h4)"
    esiste_ns r1 || return
    ospf_attendi 20 "r1 $x.4.0/24" "r4 $x.1.0/24"
    prova_strada_entro 10 h1 "$x.4.10" "r1 r2 r4 h4"
    prova_strada_entro 10 h4 "$x.1.10" "r4 r2 r1 h1"
    ip -n r1 link set dev r2 down
    prova_strada_entro 15 h1 "$x.4.10" "r1 r4 h4"
    prova_strada_entro 15 h4 "$x.1.10" "r4 r1 h1"
    ip -n r1 link set dev r2 up
}

# ---- Lezione 3: aree e annunci -------------------------------------------------

# r3 (area 1, quattro LAN sulle interfacce dummy lan32...lan35) - r2 (ABR) - r1
# (area 0, LAN con h1, uscita verso isp) - isp (192.0.2.1 su lo, rotta statica
# verso 10.X.0.0/16).
variante_12_3() {
    ottetto; X=$C
    caso 4
    case $C in 0) GUASTI3="riassunto area" ;; 1) GUASTI3="default statica" ;; 2) GUASTI3="area default" ;; *) GUASTI3="riassunto statica" ;; esac
}

prepara_12_3() {
    serve vtysh frr
    pulisci_rete
    variante "Le reti cominciano con 10.$X." \
        "Problema 3: la rete del guasto si accende con  sudo ./prepara.sh 12 3 --seme $VSEME --guasto" \
        "Previsioni: la loro rete si accende con  sudo ./prepara.sh 12 3 --seme $VSEME --prova"
    case ${PREPARA_OPZ:-} in
        --guasto)
            _aree tutto || return 1
            _guasto_12_3
            leggimi "Rete del problema 3 accesa: r3 (area 1) - r2 (ABR) - r1 (area 0) - isp; h1 sulla LAN di r1." ;;
        --prova)
            _aree base || return 1
            leggimi "Rete delle Previsioni accesa: r3 (area 1, quattro LAN) - r2 (ABR) - r1 (area 0, LAN con h1), senza riassunto." ;;
    esac
}

# _aree base|tutto: la rete della lezione; «tutto» aggiunge riassunto, isp e default
_aree() {
    local x=10.$X n
    router r1 r2 r3
    nodo h1
    cavo r1 r2 "$x.12.1/30" r2 r1 "$x.12.2/30"
    cavo r2 r3 "$x.23.1/30" r3 r2 "$x.23.2/30"
    cavo r1 lan "$x.1.1/24" h1 eth0 "$x.1.10/24"
    ip -n h1 route add default via "$x.1.1"
    for n in 32 33 34 35; do
        ip -n r3 link add "lan$n" type dummy
        ip -n r3 addr add "$x.$n.1/24" dev "lan$n"
        ip -n r3 link set dev "lan$n" up
    done
    _ospf r1 1.1.1.1 "r2" "$x.12.0/30 area 0" "$x.1.0/24 area 0" || return 1
    frr_conf r1 "interface lan" "ip ospf passive"
    _ospf r2 2.2.2.2 "r1 r3" "$x.12.0/30 area 0" "$x.23.0/30 area 1" || return 1
    _ospf r3 3.3.3.3 "r2" "$x.23.0/30 area 1" "$x.32.0/22 area 1" || return 1
    for n in "r1 r2" "r2 r1" "r2 r3" "r3 r2"; do
        frr_conf "${n% *}" "interface ${n#* }" "ip ospf network point-to-point"
    done
    if [[ $1 == tutto ]]; then
        nodo isp
        cavo r1 isp "198.51.100.2/30" isp r1 "198.51.100.1/30"
        ip -n isp addr add 192.0.2.1/32 dev lo
        ip -n isp route add "$x.0.0/16" via 198.51.100.2
        ip -n r1 route add default via 198.51.100.1
        frr_conf r2 "router ospf" "area 1 range $x.32.0/22"
        frr_conf r1 "router ospf" "default-information originate always"
    fi
}

_guasto_12_3() {
    local x=10.$X g
    for g in $GUASTI3; do
        case $g in
            riassunto) frr_conf r2 "router ospf" "no area 1 range $x.32.0/22" "area 1 range $x.32.0/23" ;;
            area) frr_conf r3 "router ospf" "no network $x.23.0/30 area 1" "network $x.23.0/30 area 2" ;;
            default) frr_conf r1 "router ospf" "no default-information originate" ;;
            statica) ip -n r1 route del default via 198.51.100.1 ;;
        esac
    done
    _alias_lab r1 r2 r3 h1 isp
}

# I controlli comuni ai problemi 1 e 3: il riassunto visto da r1
_controlla_riassunto() {
    local x=10.$X n
    uguale "r1 impara il riassunto $x.32.0/22 da OSPF" si "$(rotta_ospf r1 "$x.32.0/22")"
    for n in 32 33 34 35; do
        uguale "r1 non vede la LAN $x.$n.0/24 una per una" no "$(rotta_ospf r1 "$x.$n.0/24")"
    done
    vero "r1 raggiunge una LAN dell'area 1 ($x.34.1)" raggiunge r1 "$x.34.1"
}

p_12_3_1() {
    lancia 1 || return
    local x=10.$X n
    for n in r1 r2 r3 h1; do esiste_ns "$n" || { boccia "il namespace $n esiste" "non c'è"; return; }; done
    if ! ospf_attendi 40 "r1 $x.32.0/22" "r3 $x.1.0/24"; then
        boccia "le due aree si scambiano le rotte" "dopo 40 secondi mancano le rotte «proto ospf» attese"
        return
    fi
    passa "le due aree si scambiano le rotte"
    _controlla_riassunto
    uguale "r3 impara la LAN di r1 da OSPF" si "$(rotta_ospf r3 "$x.1.0/24")"
    vero "h1 raggiunge una LAN dell'area 1 ($x.33.1)" raggiunge h1 "$x.33.1"
}

p_12_3_2() {
    lancia 2 || return
    local x=10.$X n
    for n in r1 r2 r3 h1 isp; do esiste_ns "$n" || { boccia "il namespace $n esiste" "non c'è"; return; }; done
    if ! ospf_attendi 40 "r3 default" "r2 default"; then
        boccia "r2 e r3 imparano la rotta di default da OSPF" "dopo 40 secondi non c'è una rotta di default «proto ospf»"
        return
    fi
    passa "r2 e r3 imparano la rotta di default da OSPF"
    uguale "r1 non impara la sua stessa uscita da OSPF" no "$(rotta_ospf r1 default)"
    vero "r3 raggiunge internet (192.0.2.1)" raggiunge r3 192.0.2.1
    vero "h1 raggiunge internet (192.0.2.1)" raggiunge h1 192.0.2.1
    # verso isp i tempi sarebbero quelli di fabbrica (un Hello ogni 10 s): 11 secondi
    ospf_cattura r1 isp 11 "$BASE/isp.pcap"
    uguale "nessun pacchetto OSPF verso isp" 0 "$(tcpdump -nn -r "$BASE/isp.pcap" 2>/dev/null | wc -l)"
    _controlla_riassunto
}

p_12_3_3() {
    local x=10.$X c
    c=$(leggi_risposta cause | tr ',' ' ' | tr -s ' ' '\n' | grep -v '^$' | sort | paste -sd' ' -)
    uguale "le due cause" "$(tr ' ' '\n' <<<"$GUASTI3" | sort | paste -sd' ' -)" "$c"
    uguale "riparata sul posto, non rifatta da capo" si "$(_alias_intatti r1 r2 r3 h1 isp)"
    esiste_ns r1 || return
    ospf_attendi 20 "r1 $x.32.0/22" "r3 default"
    _controlla_riassunto
    uguale "r3 impara la rotta di default da OSPF" si "$(rotta_ospf r3 default)"
    vero "r3 raggiunge internet (192.0.2.1)" raggiunge r3 192.0.2.1
    vero "h1 raggiunge internet (192.0.2.1)" raggiunge h1 192.0.2.1
}
