# shellcheck shell=bash
# shellcheck disable=SC2034,SC2154,SC2153  # variabili condivise con prepara.sh e verifica.sh
# Modulo 04 — IPv6 di base. Lezione 1: indirizzi che si costruiscono da soli.

# Problemi che leggono la rete lasciata accesa da prepara.sh (verifica.sh li prova per primi)
VIVE_04_1="4"

# ---- Conti sugli indirizzi IPv6 (per il problema 1) --------------------------

# espandi6 INDIRIZZO: le otto parole, ognuna di quattro cifre esadecimali
espandi6() {
    local a=${1,,} i n
    local -a l=() r=() o=()
    if [[ $a == *::* ]]; then
        [[ -n ${a%%::*} ]] && IFS=: read -ra l <<<"${a%%::*}"
        [[ -n ${a#*::} ]] && IFS=: read -ra r <<<"${a#*::}"
        n=$((8 - ${#l[@]} - ${#r[@]}))
        o=("${l[@]}")
        for ((i = 0; i < n; i++)); do o+=(0); done
        o+=("${r[@]}")
    else
        IFS=: read -ra o <<<"$a"
    fi
    for ((i = 0; i < 8; i++)); do printf '%04x' "$((16#${o[i]:-0}))"; ((i < 7)) && printf ':'; done
    echo
}

# comprimi6 INDIRIZZO: la forma canonica della RFC 5952 (minuscole, niente zeri
# in testa, «::» sulla corsa di zeri più lunga, almeno due parole, la prima se pari)
comprimi6() {
    local -a w
    local i best=-1 blen=0 cur=-1 clen=0 out=
    IFS=: read -ra w <<<"$(espandi6 "$1")"
    for ((i = 0; i < 8; i++)); do
        w[i]=$(printf '%x' "$((16#${w[i]}))")
        if [[ ${w[i]} == 0 ]]; then
            ((cur < 0)) && cur=$i clen=0
            clen=$((clen + 1))
            if ((clen > blen)); then best=$cur blen=$clen; fi
        else
            cur=-1
        fi
    done
    ((blen < 2)) && best=-1
    for ((i = 0; i < 8; i++)); do
        if ((i == best)); then
            out+="::"
            i=$((i + blen - 1))
            continue
        fi
        [[ -n $out && $out != *:: ]] && out+=":"
        out+=${w[i]}
    done
    echo "$out"
}

# eui64 MAC: l'identificativo di interfaccia EUI-64 modificato, come quattro parole
eui64() {
    local -a b
    IFS=: read -ra b <<<"${1,,}"
    printf '%x:%x:%x:%x\n' $(( ((16#${b[0]} ^ 2) << 8) | 16#${b[1]} )) $(( (16#${b[2]} << 8) | 0xff )) \
        $(( (0xfe << 8) | 16#${b[3]} )) $(( (16#${b[4]} << 8) | 16#${b[5]} ))
}

variante_04_1() {
    local i z0 zl
    caso 65536; G=$C                       # prefisso 2001:db8:G::/48 delle reti
    # Problema 1: un indirizzo con una corsa di zeri e qualche zero in testa
    caso 4; z0=$((C + 2)); caso 2; zl=$((C + 2))
    PAR=()
    for ((i = 0; i < 8; i++)); do
        if ((i == 0)); then PAR+=(2001)
        elif ((i == 1)); then PAR+=(0db8)
        elif ((i >= z0 && i < z0 + zl)); then PAR+=(0000)
        else caso 4096; PAR+=("$(printf '%04x' "$C")"); fi
    done
    LUNGO=$(IFS=:; echo "${PAR[*]}")
    caso 65536; local p=$C; caso 65536
    CORTO="2001:db8:$(printf '%x' "$p")::$(printf '%x' "$C"):0:1"
    caso 64; local m0=$((C * 4)); caso 256; local m1=$C; caso 256; local m2=$C; caso 256; local m3=$C
    caso 256; local m4=$C; caso 256
    MACV=$(printf '%02x:%02x:%02x:%02x:%02x:%02x' "$m0" "$m1" "$m2" "$m3" "$m4" "$C")
    caso 4; GUASTO=$C                      # problema 4
}

_g() { printf '%x' "$G"; }

prepara_04_1() {
    serve dnsmasq dnsmasq
    pulisci_rete
    local g
    g=$(_g)
    variante "Problema 1: indirizzo lungo = $LUNGO" \
        "  indirizzo corto = $CORTO" \
        "  MAC = $MACV" \
        "Problemi 2 e 3: LAN 1 = 2001:db8:$g:1::/64, LAN 2 = 2001:db8:$g:2::/64." \
        "Problema 4: la rete del guasto si accende con  sudo ./prepara.sh 04 1 --seme $VSEME --guasto  (il guasto è in uno strato qualsiasi)."
    if [[ ${PREPARA_OPZ:-} == --guasto ]]; then
        _guasto_04
        leggimi "Rete del problema 4 accesa: h1 (SLAAC) - rt - h2. h1 non raggiunge h2."
    fi
}

# La rete del kit: h1 con SLAAC, rt che annuncia il prefisso, h2 statico.
_rete_04() {
    local g n
    g=$(_g)
    for n in h1 h2 rt; do ip netns add "$n"; ip -n "$n" link set lo up; done
    in_ns rt sysctl -qw net.ipv6.conf.all.forwarding=1
    ip -n h1 link add eth0 type veth peer name lan1 netns rt
    ip -n h2 link add eth0 type veth peer name lan2 netns rt
    ip -n rt addr add "2001:db8:$g:1::1/64" dev lan1
    ip -n rt addr add "2001:db8:$g:2::1/64" dev lan2
    ip -n h2 addr add "2001:db8:$g:2::10/64" dev eth0
    for n in "h1 eth0" "h2 eth0" "rt lan1" "rt lan2"; do
        # shellcheck disable=SC2086
        ip -n ${n% *} link set ${n#* } up
    done
    ip -n h2 route add default via "2001:db8:$g:2::1"
    ip netns exec rt dnsmasq --conf-file=/dev/null --port=0 --interface=lan1 --bind-interfaces \
        --enable-ra --dhcp-range="2001:db8:$g:1::,ra-only,64" --ra-param=lan1,10 \
        --pid-file=/run/lab-reti-dnsmasq-rt.pid
    sleep 4
}

_guasto_04() {
    local n i
    _rete_04
    for n in h1 h2 rt; do
        for i in $(ip -n "$n" -o link show | awk -F': ' '$2 != "lo" {sub("@.*", "", $2); print $2}'); do
            ip -n "$n" link set "$i" alias "lab-$VSEME"
        done
    done
    case $GUASTO in
        0) in_ns rt sysctl -qw net.ipv6.conf.all.forwarding=0 ;;
        1) in_ns h2 sysctl -qw net.ipv6.conf.eth0.disable_ipv6=1 ;;
        2) ip -n h2 addr del "2001:db8:$(_g):2::10/64" dev eth0
           ip -n h2 addr add "2001:db8:$(_g):2::10/48" dev eth0
           ip -n h2 route replace default via "2001:db8:$(_g):2::1" 2>/dev/null ;;
        3) # senza keep_addr_on_down il kernel toglierebbe gli indirizzi IPv6 insieme alla scheda
           in_ns rt sysctl -qw net.ipv6.conf.lan2.keep_addr_on_down=1
           ip -n rt link set lan2 down ;;
    esac
}

# ---- Problema 1 ------------------------------------------------------------

p_04_1_1() {
    local b
    risposta abbreviato "$(comprimi6 "$LUNGO")"
    risposta esteso "$(espandi6 "$CORTO")"
    risposta link_local "$(comprimi6 "fe80::$(eui64 "$MACV")")"
    b=$(espandi6 "$LUNGO")
    risposta multicast_sollecitato "$(comprimi6 "ff02::1:ff${b:32:2}:${b:35:4}")"
}

# ---- Problema 2: indirizzi statici ---------------------------------------------

_ha6() { ip -n "$1" -6 -o addr show dev "$2" 2>/dev/null | awk '{print $4}' | grep -qix "$3"; }

p_04_1_2() {
    ATTESA=3 lancia 2 || return
    local g n
    g=$(_g)
    for n in h1 h2 rt; do esiste_ns "$n" || { boccia "il namespace $n esiste" "non c'è"; return; }; done
    vero "h1: 2001:db8:$g:1::10/64" _ha6 h1 eth0 "2001:db8:$g:1::10/64"
    vero "h2: 2001:db8:$g:2::10/64" _ha6 h2 eth0 "2001:db8:$g:2::10/64"
    vero "rt: 2001:db8:$g:1::1/64 su lan1" _ha6 rt lan1 "2001:db8:$g:1::1/64"
    vero "rt: 2001:db8:$g:2::1/64 su lan2" _ha6 rt lan2 "2001:db8:$g:2::1/64"
    vero "h1 ha anche un indirizzo link-local" bash -c "ip -n h1 -6 addr show dev eth0 scope link | grep -q fe80::"
    prova_raggiunge h1 "2001:db8:$g:2::10" h2
    prova_raggiunge h2 "2001:db8:$g:1::10" h1
    prova_strada h1 "2001:db8:$g:2::10" "rt h2"
    falso "nessun indirizzo IPv4 (questa rete è solo IPv6)" bash -c "ip -n h1 -4 -o addr show dev eth0 | grep -q inet"
}

# ---- Problema 3: SLAAC -----------------------------------------------------------

p_04_1_3() {
    ATTESA=6 lancia 3 || return
    local g n a
    g=$(_g)
    for n in h1 h2 rt; do esiste_ns "$n" || { boccia "il namespace $n esiste" "non c'è"; return; }; done
    a=$(ip -n h1 -6 -o addr show dev eth0 scope global 2>/dev/null | awk '{print $4}')
    vero "h1 ha un indirizzo in 2001:db8:$g:1::/64" bash -c "grep -qi '^2001:db8:$g:1:' <<<'$a'"
    vero "l'indirizzo di h1 se l'è costruito h1 (dinamico, non scritto a mano)" \
        bash -c "ip -n h1 -6 addr show dev eth0 scope global | grep -q dynamic"
    vero "la rotta di default di h1 l'ha imparata dagli annunci (proto ra)" \
        bash -c "ip -n h1 -6 route show default | grep -q 'proto ra'"
    vero "h2: 2001:db8:$g:2::10/64" _ha6 h2 eth0 "2001:db8:$g:2::10/64"
    a=${a%%/*}
    prova_raggiunge h1 "2001:db8:$g:2::10" h2
    [[ -n $a ]] && prova_raggiunge h2 "$a" h1
    prova_strada h1 "2001:db8:$g:2::10" "rt h2"
}

# ---- Problema 4: guasto ------------------------------------------------------

p_04_1_4() {
    local g n i ok=si dove cosa a
    g=$(_g)
    case $GUASTO in
        0) dove=rt cosa=inoltro ;;
        1) dove=h2 cosa=disattivato ;;
        2) dove=h2 cosa=prefisso ;;
        3) dove=rt cosa=collegamento ;;
    esac
    risposta namespace "$dove"
    risposta causa "$cosa"
    for n in h1 h2 rt; do
        esiste_ns "$n" || { boccia "la rete del guasto è accesa" "manca $n: rilancia prepara.sh 04 1 --seme $VSEME --guasto"; return; }
        for i in $(ip -n "$n" -o link show | awk -F': ' '$2 != "lo" {sub("@.*", "", $2); print $2}'); do
            ip -n "$n" link show "$i" | grep -q "alias lab-$VSEME" || ok=no
        done
    done
    uguale "riparata sul posto, non rifatta da capo" si "$ok"
    # dopo una riparazione appena fatta, h1 aspetta il prossimo annuncio di rt (ogni 10 s)
    # (e il suo indirizzo nuovo finisce il controllo dei doppioni, DAD, prima di servire)
    for i in $(seq 1 30); do
        [[ -n $(ip -n h1 -6 route show default 2>/dev/null) && -n $(ip -n h1 -6 addr show dev eth0 scope global -tentative 2>/dev/null) ]] && break
        sleep 0.5
    done
    prova_raggiunge h1 "2001:db8:$g:2::10" h2
    a=$(ip -n h1 -6 -o addr show dev eth0 scope global 2>/dev/null | awk '{print $4}' | head -n 1)
    [[ -n $a ]] && prova_raggiunge h2 "${a%%/*}" h1
    vero "h2 ha ancora 2001:db8:$g:2::10/64" _ha6 h2 eth0 "2001:db8:$g:2::10/64"
}
