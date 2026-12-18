# shellcheck shell=bash
# shellcheck disable=SC2034,SC2154,SC2153  # variabili condivise con prepara.sh e verifica.sh
# Modulo 03 — IPv4. Lezione 1: indirizzi e sottoreti. Lezione 2: instradare.
# Lezione 3: il primo guasto.

# Problemi che leggono la rete lasciata accesa da prepara.sh (verifica.sh li prova per primi)
VIVE_03_3="3"

ip2n() { local a b c d; IFS=. read -r a b c d <<<"$1"; echo $(( (a << 24) + (b << 16) + (c << 8) + d )); }
n2ip() { echo "$(( ($1 >> 24) & 255 )).$(( ($1 >> 16) & 255 )).$(( ($1 >> 8) & 255 )).$(( $1 & 255 ))"; }

# ---- Lezione 1 ---------------------------------------------------------------

variante_03_1() {
    # Problema 1: un indirizzo qualsiasi di 10.0.0.0/8 con prefisso da 19 a 29
    caso 256; local b=$C; caso 256; local c=$C; caso 254; local d=$((C + 1))
    IND="10.$b.$c.$d"
    caso 11; PREF=$((C + 19))
    # e una /24 da dividere in sottoreti di misura diversa
    ottetto; VA=$C; ottetto; VB=$C
    caso 30; H1=$((C + 33))   # serve una /26
    caso 14; H2=$((C + 17))   # una /27
    caso 8;  H3=$((C + 7))    # una /28
    H4=2                      # una /30
    # Problema 2: un'intestazione IPv4
    caso 3; local p=$C; PROTO=$(( p == 0 ? 1 : p == 1 ? 6 : 17 ))
    caso 200; TTLH=$((C + 20))
    caso 60000; IDH=$((C + 1000))
    caso 1000; LUNH=$((C + 40))
    caso 2; DFH=$C
    caso 2; CKOK=$C            # 1: checksum giusta, 0: sbagliata
    caso 254; SRC="192.168.$((VA % 250 + 1)).$((C + 1))"
    caso 254; DST="172.$((16 + VB % 16)).$((VA % 200)).$((C + 1))"
    # Problema 3: due LAN e un router
    ottetto; V3=$C
}

_maschera() { n2ip $(( (0xffffffff << (32 - $1)) & 0xffffffff )); }

_intestazione() { # stampa i 20 byte in esadecimale, checksum compresa
    local s d w=() i somma=0 ck
    s=$(ip2n "$SRC"); d=$(ip2n "$DST")
    w=( $(( 0x4500 )) "$LUNH" "$IDH" $(( DFH ? 0x4000 : 0 )) $(( (TTLH << 8) + PROTO )) 0
        $(( s >> 16 )) $(( s & 0xffff )) $(( d >> 16 )) $(( d & 0xffff )) )
    for i in "${w[@]}"; do somma=$((somma + i)); done
    while ((somma >> 16)); do somma=$(( (somma & 0xffff) + (somma >> 16) )); done
    ck=$(( ~somma & 0xffff ))
    CKGIUSTA=$(printf '0x%04x' "$ck")
    ((CKOK)) || ck=$(( (ck + 0x0101 + IDH % 7) & 0xffff ))
    w[5]=$ck
    for i in "${w[@]}"; do printf '%02x %02x ' $((i >> 8)) $((i & 255)); done
}

prepara_03_1() {
    serve ipcalc ipcalc
    variante "Problema 1: l'indirizzo è $IND/$PREF." \
        "  La rete da dividere è 10.$VA.$VB.0/24: servono quattro sottoreti, per $H1, $H2, $H3 e $H4 macchine." \
        "Problema 2: l'intestazione è in dati/intestazione.txt." \
        "Problema 3: LAN 1 = 10.$V3.1.0/24, LAN 2 = 10.$V3.2.0/24."
    {
        echo "# I 20 byte di un'intestazione IPv4, nell'ordine in cui viaggiano."
        _intestazione | sed 's/ $//' | fold -w 30 | sed 's/ $//' | awk '{printf "%04x  %s\n", (NR - 1) * 10, $0}'
    } >dati/intestazione.txt
    pulisci_rete
}

p_03_1_1() {
    local n m rete bc base
    n=$(ip2n "$IND"); m=$(( (0xffffffff << (32 - PREF)) & 0xffffffff ))
    rete=$((n & m)); bc=$(( rete | (~m & 0xffffffff) ))
    risposta rete "$(n2ip "$rete")/$PREF" "$(n2ip "$rete")"
    risposta broadcast "$(n2ip "$bc")"
    risposta maschera "$(_maschera "$PREF")"
    risposta primo_host "$(n2ip $((rete + 1)))"
    risposta ultimo_host "$(n2ip $((bc - 1)))"
    risposta numero_host $(( (1 << (32 - PREF)) - 2 ))
    base=$(ip2n "10.$VA.$VB.0")
    risposta "rete_per_$H1" "$(n2ip "$base")/26"
    risposta "rete_per_$H2" "$(n2ip $((base + 64)))/27"
    risposta "rete_per_$H3" "$(n2ip $((base + 96)))/28"
    risposta "rete_per_$H4" "$(n2ip $((base + 112)))/30"
}

p_03_1_2() {
    _intestazione >/dev/null
    local nome
    case $PROTO in 1) nome=icmp ;; 6) nome=tcp ;; *) nome=udp ;; esac
    risposta versione 4
    risposta lunghezza_intestazione 20
    risposta lunghezza_totale "$LUNH"
    risposta identificazione "$IDH" "$(printf '0x%04x' "$IDH")"
    risposta non_frammentare "$( ((DFH)) && echo si || echo no)" "$( ((DFH)) && echo sì || echo no)"
    risposta ttl "$TTLH"
    risposta protocollo "$PROTO" "$nome"
    risposta sorgente "$SRC"
    risposta destinazione "$DST"
    risposta checksum_valida "$( ((CKOK)) && echo si || echo no)" "$( ((CKOK)) && echo sì || echo no)"
    risposta checksum_giusta "$CKGIUSTA" "${CKGIUSTA#0x}"
}

p_03_1_3() {
    lancia 3 || return
    local x=10.$V3 n
    for n in a r1 b; do esiste_ns "$n" || { boccia "il namespace $n esiste" "non c'è"; return; }; done
    uguale "a: indirizzo" "$x.1.10/24" "$(ip -n a -4 -o addr show dev eth0 2>/dev/null | awk '{print $4}')"
    uguale "b: indirizzo" "$x.2.10/24" "$(ip -n b -4 -o addr show dev eth0 2>/dev/null | awk '{print $4}')"
    uguale "r1: indirizzi" "$x.1.1/24 $x.2.1/24" "$(ip -n r1 -4 -o addr show 2>/dev/null | awk '$2 != "lo" {print $4}' | sort -t. -k3,3n | paste -sd' ' -)"
    prova_raggiunge a "$x.2.10" b
    prova_raggiunge b "$x.1.10" a
    prova_strada a "$x.2.10" "r1 b"
    prova_strada b "$x.1.10" "r1 a"
}

# ---- Lezione 2 ---------------------------------------------------------------

variante_03_2() {
    ottetto; V=$C
    caso 2; TK=$((C + 1))      # problema 1: il TTL del primo ping
    ottetto; W=$C              # problemi 2 e 3
}

# a - r1 - r2 - b, con le rotte giuste (la rete del kit)
_catena() {
    local x=$1
    nodo a b
    router r1 r2
    cavo a eth0 "$x.1.10/24" r1 lan1 "$x.1.1/24"
    cavo r1 tr "$x.12.1/30" r2 tr "$x.12.2/30"
    cavo r2 lan2 "$x.2.1/24" b eth0 "$x.2.10/24"
    ip -n a route add default via "$x.1.1"
    ip -n b route add default via "$x.2.1"
    ip -n r1 route add "$x.2.0/24" via "$x.12.2"
    ip -n r2 route add "$x.1.0/24" via "$x.12.1"
}

prepara_03_2() {
    pulisci_rete
    variante "Problema 1: la rete del kit è a - r1 - r2 - b, con LAN 1 = 10.$V.1.0/24, transito 10.$V.12.0/30, LAN 2 = 10.$V.2.0/24." \
        "  Da a partono, uno dopo l'altro: un ping a b con TTL $TK, poi un ping a b con il TTL normale." \
        "  La cattura è sul cavo fra a e r1." \
        "Problemi 2 e 3: le reti cominciano con 10.$W."
}

p_03_2_1() {
    local f=$L/previsione.txt x=10.$V
    [[ -f $f ]] || { boccia "c'è previsione.txt" "manca $f"; return; }
    pulisci_rete
    _catena "$x"
    in_ns a ping -c1 -W1 "$x.2.10" >/dev/null 2>&1   # le cache ARP si riempiono prima
    cattura_avvia r1 lan1 "$BASE/l3.pcap" icmp
    in_ns a ping -c1 -W1 -t "$TK" "$x.2.10" >/dev/null 2>&1
    in_ns a ping -c1 -W1 "$x.2.10" >/dev/null 2>&1
    cattura_ferma
    confronta_filo "sul cavo fra a e r1" "$f" "$(filo_l3 "$BASE/l3.pcap")"
    pulisci_rete
}

p_03_2_2() {
    lancia 2 || return
    local x=10.$W n
    for n in a b c r1 r2; do esiste_ns "$n" || { boccia "il namespace $n esiste" "non c'è"; return; }; done
    prova_raggiunge a "$x.2.10" b
    prova_raggiunge a "$x.3.10" c
    prova_raggiunge b "$x.3.10" c
    prova_raggiunge c "$x.1.10" a
    prova_strada a "$x.2.10" "r1 r2 b"
    prova_strada a "$x.3.10" "r1 r2 c"
    prova_strada c "$x.1.10" "r2 r1 a"
    prova_strada b "$x.3.10" "r2 c"
    vero "r1 e r2 non hanno una rotta di default (solo rotte precise)" \
        test -z "$(ip -n r1 route show default; ip -n r2 route show default)"
}

p_03_2_3() {
    lancia 3 || return
    local x=10.$W n
    for n in a b r1 r2 r3; do esiste_ns "$n" || { boccia "il namespace $n esiste" "non c'è"; return; }; done
    prova_raggiunge a "$x.2.10" b
    prova_raggiunge b "$x.1.10" a
    prova_strada a "$x.2.10" "r1 r2 r3 b"
    prova_strada b "$x.1.10" "r3 r1 a"
    prova_raggiunge r1 "$x.13.2" "r3 sul cavo diretto"
}

# ---- Lezione 3 ---------------------------------------------------------------

variante_03_3() {
    ottetto; V=$C
    caso 24; ORDD=$C           # problema 1: quale comportamento per quale destinazione
    caso 4; GUASTO=$C          # problema 2: 0 inoltro, 1 rotta, 2 gateway, 3 indirizzo
}

# Le quattro destinazioni del problema 1, mescolate: ognuna ha un comportamento.
#   0 nessuna rotta, 1 vietata, 2 buco nero, 3 macchina inesistente sulla LAN
_comportamenti() {
    local tutte=(0123 0132 0213 0231 0312 0321 1023 1032 1203 1230 1302 1320
                 2013 2031 2103 2130 2301 2310 3012 3021 3102 3120 3201 3210)
    local t=${tutte[$ORDD]}
    echo "${t:0:1} ${t:1:1} ${t:2:1} ${t:3:1}"
}
_destinazione() { # K (1-4) e comportamento: l'indirizzo
    case $2 in
        0) echo "10.$((V % 200 + 50)).$1.1" ;;
        1) echo "10.$V.2$1.1" ;;
        2) echo "10.$V.3$1.1" ;;
        3) echo "10.$V.2.$((100 + $1))" ;;
    esac
}

prepara_03_3() {
    pulisci_rete
    local x=10.$V k=0 c
    nodo a b
    router r
    cavo a eth0 "$x.1.10/24" r lan1 "$x.1.1/24"
    cavo r lan2 "$x.2.1/24" b eth0 "$x.2.10/24"
    ip -n a route add default via "$x.1.1"
    ip -n b route add default via "$x.2.1"
    for c in $(_comportamenti); do
        k=$((k + 1))
        case $c in
            1) ip -n r route add prohibit "$(_destinazione $k 1 | sed 's/\.1$/.0/')/24" ;;
            2) ip -n r route add blackhole "$(_destinazione $k 2 | sed 's/\.1$/.0/')/24" ;;
        esac
    done
    local d=()
    for k in 1 2 3 4; do d+=("$(_destinazione "$k" "$(_comportamenti | cut -d' ' -f$k)")"); done
    variante "Problema 1: rete accesa ora: a ($x.1.10) - r - b ($x.2.10)." \
        "  Le quattro destinazioni, da provare da a: 1 = ${d[0]}, 2 = ${d[1]}, 3 = ${d[2]}, 4 = ${d[3]}." \
        "Problema 2: lo script del collega è in dati/rete-collega.sh." \
        "Problema 3: la rete del guasto si accende con  sudo ./prepara.sh 03 3 --seme $VSEME --guasto  (il guasto è nello strato 3)."
    _script_collega "$x" >dati/rete-collega.sh
    if [[ ${PREPARA_OPZ:-} == --guasto ]]; then
        pulisci_rete
        _guasto_03
        leggimi "Rete del problema 3 accesa: a - r1 - r2 - b, LAN 1 = $x.1.0/24, LAN 2 = $x.2.0/24. a non raggiunge b."
    fi
}

# Lo script del collega (problema 2): costruisce la catena a - r1 - r2 - b, ma
# contiene tre sbagli; due fanno uscire un errore, uno no.
_script_collega() {
    local x=$1
    cat <<EOF
#!/bin/bash
# Rete di prova a - r1 - r2 - b, scritta da un collega che è in ferie.
# «Funziona quasi»: a non arriva a b.
# LAN 1 $x.1.0/24, transito $x.12.0/30, LAN 2 $x.2.0/24

for n in a r1 r2 b; do
    ip netns add \$n
    ip -n \$n link set lo up
done

# i tre cavi
ip link add eth0 netns a type veth peer name lan1 netns r1
ip link add tr netns r1 type veth peer name tr netns r2
ip link add lan2 netns r2 type veth peer name eth0 netns b

# LAN 1
ip -n a addr add $x.1.10/24 dev eth0
ip -n r1 addr add $x.1.1/24 dev lan1
# transito
ip -n r1 addr add $x.12.1/30 dev tr
ip -n r2 addr add $x.12.5/30 dev tr
# LAN 2
ip -n r2 addr add $x.2.1/24 dev lan2
ip -n b route add default via $x.2.1
ip -n b addr add $x.2.10/24 dev eth0

for i in "a eth0" "r1 lan1" "r1 tr" "r2 tr" "r2 lan2" "b eth0"; do
    set -- \$i
    ip -n \$1 link set \$2 up
done

ip -n a route add default via $x.1.1
ip -n r1 route add $x.2.0/24 via $x.12.2
ip -n r2 route add $x.1.0/24 via $x.12.1

ip netns exec r1 sysctl -qw net.ipv4.ip_forward=1
EOF
}

p_03_3_2() {
    lancia 2 || return
    local x=10.$V n
    for n in a r1 r2 b; do esiste_ns "$n" || { boccia "il namespace $n esiste" "non c'è"; return; }; done
    if [[ -s $BASE/errori ]]; then
        boccia "p2.sh non stampa errori" "$(head -n 3 "$BASE/errori")"
    else
        passa "p2.sh non stampa errori"
    fi
    uguale "r1 e r2 sono sulla stessa rete di transito" "$x.12.1/30 $x.12.2/30" \
        "$(ip -n r1 -4 -o addr show dev tr 2>/dev/null | awk '{print $4}') $(ip -n r2 -4 -o addr show dev tr 2>/dev/null | awk '{print $4}')"
    prova_raggiunge a "$x.2.10" b
    prova_raggiunge b "$x.1.10" a
    prova_strada a "$x.2.10" "r1 r2 b"
    prova_strada b "$x.1.10" "r2 r1 a"
}

_guasto_03() {
    local x=10.$V n
    _catena "$x"
    # Un segno su ogni interfaccia: se rifai la rete da capo, il correttore se ne accorge.
    for n in a r1 r2 b; do
        ip -n "$n" -o link show | awk -F': ' '$2 != "lo" {sub("@.*", "", $2); print $2}' |
            while read -r i; do ip -n "$n" link set "$i" alias "lab-$VSEME"; done
    done
    case $GUASTO in
        0) in_ns r1 sysctl -qw net.ipv4.ip_forward=0 ;;
        1) ip -n r2 route del "$x.1.0/24" ;;
        2) ip -n a route replace default via "$x.1.2" ;;
        3) ip -n r2 addr del "$x.2.1/24" dev lan2
           ip -n r2 addr add "$x.20.1/24" dev lan2 ;;
    esac
}

p_03_3_1() {
    local k=0 c
    for c in $(_comportamenti); do
        k=$((k + 1))
        case $c in
            0) risposta "destinazione_$k" "3/0" ;;
            1) risposta "destinazione_$k" "3/13" ;;
            2) risposta "destinazione_$k" "nessuna" "nessuna risposta" "-" ;;
            3) risposta "destinazione_$k" "3/1" ;;
        esac
    done
}

p_03_3_3() {
    local x=10.$V n i ok=si dove cosa
    case $GUASTO in
        0) dove=r1 cosa=inoltro ;;
        1) dove=r2 cosa=rotta ;;
        2) dove=a cosa=gateway ;;
        3) dove=r2 cosa=indirizzo ;;
    esac
    risposta namespace "$dove"
    risposta causa "$cosa"
    for n in a r1 r2 b; do
        esiste_ns "$n" || { boccia "la rete del guasto è accesa" "manca $n: rilancia prepara.sh 03 3 --seme $VSEME --guasto"; return; }
        for i in $(ip -n "$n" -o link show | awk -F': ' '$2 != "lo" {sub("@.*", "", $2); print $2}'); do
            ip -n "$n" link show "$i" | grep -q "alias lab-$VSEME" || ok=no
        done
    done
    uguale "riparata sul posto, non rifatta da capo" si "$ok"
    prova_raggiunge a "$x.2.10" b
    prova_strada a "$x.2.10" "r1 r2 b"
    prova_strada b "$x.1.10" "r2 r1 a"
}
