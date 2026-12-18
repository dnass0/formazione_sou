# shellcheck shell=bash
# shellcheck disable=SC2034,SC2154,SC2153  # variabili condivise con prepara.sh e verifica.sh
# Modulo 07 — Nomi e traduzioni. Lezione 1: i nomi (DNS). Lezione 2: le traduzioni (NAT).

# Problemi che leggono la rete lasciata accesa da prepara.sh (verifica.sh li prova per primi)
VIVE_07_1="3"
VIVE_07_2="4"

# filo_dns FILE_PCAP: «domanda da a tipo nome» e «risposta da a esito numero»
filo_dns() {
    local mappa
    mappa=$(mappa_nomi)
    tcpdump -nn -r "$1" udp port 53 2>/dev/null | awk -v mappa="$mappa" '
        BEGIN { n = split(mappa, r, "\n"); for (i = 1; i <= n; i++) { split(r[i], c, " "); nome[c[1]] = c[2] } }
        function chi(x) { sub(/\.[0-9]+:?$/, "", x); return (x in nome) ? nome[x] : "?" }
        {
            da = chi($3); a = chi($5)
            for (i = 6; i <= NF; i++) if ($i ~ /^[A-Z]+\?$/) { t = $i; sub(/\?$/, "", t); q = $(i + 1); sub(/\.$/, "", q); print "domanda", da, a, tolower(t), tolower(q); next }
            esito = "noerror"
            if ($0 ~ /NXDomain/) esito = "nxdomain"; else if ($0 ~ /ServFail/) esito = "servfail"; else if ($0 ~ /Refused/) esito = "refused"
            for (i = 6; i <= NF; i++) if ($i ~ /^[0-9]+\/[0-9]+\/[0-9]+$/) { split($i, k, "/"); print "risposta", da, a, esito, k[1]; next }
        }'
}

# dnsmasq solo DNS, senza il file hosts e il resolv.conf della VM
_dns() {
    local ns=$1
    shift
    ip netns exec "$ns" dnsmasq --conf-file=/dev/null --no-hosts --no-resolv --bind-interfaces \
        --pid-file="/run/lab-reti-$ns-dns.pid" "$@" </dev/null >/dev/null 2>&1
}

_risolutore() { # NS SERVER [ricerca]: resolv.conf solo per quel namespace
    mkdir -p "/etc/netns/$1"
    { echo "nameserver $2"; [[ -n ${3:-} ]] && echo "search $3"; } >"/etc/netns/$1/resolv.conf"
}

_ptr() { local a b c d; IFS=. read -r a b c d <<<"$1"; echo "$d.$c.$b.$a.in-addr.arpa"; }

# ---- Lezione 1 -------------------------------------------------------------

variante_07_1() {
    ottetto; V=$C
    local nomi=(alfa orione vega lince falco)
    caso 5; N1=${nomi[$C]}; caso 200; I1=$((C + 20))
    caso 2; ORDINE=$C                 # problema 3: 0 files prima di dns, 1 dns prima di files
    caso 200; IA=$((C + 20)); caso 200; IB=$((C + 20))
    ((IB == IA)) && IB=$((IA + 1))
}

prepara_07_1() {
    serve dnsmasq dnsmasq
    serve dig bind-utils
    pulisci_rete
    local x=10.$V
    _rete_07_3 "$x"
    variante "Problema 1: cli ($x.7.10) chiede a dns ($x.7.53): prima il nome $N1.lab.interno (che esiste e vale $x.7.$I1)," \
        "  poi nessuno.lab.interno (che non esiste), poi il nome dell'indirizzo $x.7.$I1." \
        "Problema 2: rete $x.7.0/24: dns .53, cli .10; i record sono nel compito del problema." \
        "Problema 3: la rete accesa ora: pc ($x.8.10) e dns ($x.8.53)."
    leggimi "Il problema 3 lavora sulla rete accesa adesso; i problemi 1 e 2 la cancellano (rilancia prepara.sh con lo stesso seme)."
}

p_07_1_1() {
    local f=$L/previsione.txt x=10.$V
    [[ -f $f ]] || { boccia "c'è previsione.txt" "manca $f"; return; }
    pulisci_rete
    nodo cli dns
    cavo cli eth0 "$x.7.10/24" dns eth0 "$x.7.53/24"
    _dns dns --interface=eth0 --local=/lab.interno/ --local="/7.$V.10.in-addr.arpa/" \
        --host-record="$N1.lab.interno,$x.7.$I1"
    _risolutore cli "$x.7.53"
    sleep 0.5
    cattura_avvia dns eth0 "$BASE/dns.pcap" udp port 53
    in_ns cli dig +tries=1 +time=2 "$N1.lab.interno" A >/dev/null 2>&1
    in_ns cli dig +tries=1 +time=2 nessuno.lab.interno A >/dev/null 2>&1
    in_ns cli dig +tries=1 +time=2 -x "$x.7.$I1" >/dev/null 2>&1
    cattura_ferma
    confronta_filo "domande e risposte DNS" "$f" "$(filo_dns "$BASE/dns.pcap")"
    pulisci_rete
}

_dig() { ip netns exec cli dig +short +tries=1 +time=2 "$@" 2>/dev/null | sed 's/\.$//' | paste -sd' ' -; }

p_07_1_2() {
    lancia 2 || return
    local x=10.$V n
    for n in cli dns; do esiste_ns "$n" || { boccia "il namespace $n esiste" "non c'è"; return; }; done
    uguale "web.lab.interno (A)" "$x.7.80" "$(_dig web.lab.interno A)"
    uguale "db.lab.interno (A)" "$x.7.81" "$(_dig db.lab.interno A)"
    uguale "www.lab.interno è un alias di web" "web.lab.interno $x.7.80" "$(_dig www.lab.interno A)"
    uguale "la posta di lab.interno va a posta.lab.interno, priorità 10" "10 posta.lab.interno" "$(_dig lab.interno MX)"
    uguale "il nome di $x.7.80 (PTR)" "web.lab.interno" "$(_dig -x "$x.7.80")"
    uguale "un nome che non c'è: NXDOMAIN" NXDOMAIN \
        "$(ip netns exec cli dig +tries=1 +time=2 nessuno.lab.interno 2>/dev/null | sed -n 's/.*status: \([A-Z]*\),.*/\1/p')"
    uguale "da cli il nome corto web si risolve (getent)" "$x.7.80" "$(ip netns exec cli getent hosts web 2>/dev/null | awk '{print $1}')"
    falso "il server non risponde con il file hosts della VM" bash -c "ip netns exec cli dig +short +tries=1 +time=2 localhost @$x.7.53 | grep -q ."
}

_rete_07_3() {
    local x=$1 f
    nodo pc dns
    cavo pc eth0 "$x.8.10/24" dns eth0 "$x.8.53/24"
    _dns dns --interface=eth0 --local=/lab.interno/ \
        --host-record="stampante.lab.interno,$x.8.$IA" --host-record="nas.lab.interno,$x.8.$IB" \
        --host-record="nas,$x.8.$IB" --host-record="stampante,$x.8.$IA"
    mkdir -p /etc/netns/pc
    f=/etc/netns/pc
    printf 'nameserver %s\nsearch lab.interno\n' "$x.8.53" >"$f/resolv.conf"
    printf '127.0.0.1 localhost\n%s nas.lab.interno nas\n%s archivio.lab.interno archivio\n' "$x.8.$IA" "$x.8.$((IA + 1))" >"$f/hosts"
    if ((ORDINE == 0)); then echo "hosts: files dns" >"$f/nsswitch.conf"; else echo "hosts: dns files" >"$f/nsswitch.conf"; fi
    sed -n '/^hosts:/!p' /etc/nsswitch.conf >>"$f/nsswitch.conf"
}

p_07_1_3() {
    local x=10.$V nas arch
    esiste_ns pc || { boccia "la rete è accesa" "rilancia prepara.sh 07 1 --seme $VSEME"; return; }
    if ((ORDINE == 0)); then nas=$x.8.$IA; else nas=$x.8.$IB; fi
    arch=$x.8.$((IA + 1))
    risposta getent_nas "$nas"
    risposta dig_nas "$x.8.$IB"
    risposta getent_archivio "$arch"
    risposta dig_archivio nessuno niente "-"
    risposta getent_stampante "$x.8.$IA"
    risposta prima_fonte "$( ((ORDINE == 0)) && echo files || echo dns)"
}

# ---- Lezione 2 -------------------------------------------------------------

variante_07_2() {
    ottetto; V=$C
    caso 200; E=$((C + 20))                 # l'indirizzo «esterno» in 203.0.113.0/24
    caso 800; PF=$((C + 8000))              # problema 3: porta inoltrata
    caso 4; GUASTO=$C
}

# pc - nat - esterno (la rete del kit per i problemi 1 e 4)
_rete_07_nat() {
    local x=$1
    nodo pc esterno
    router nat
    cavo pc eth0 "$x.1.10/24" nat dentro "$x.1.1/24"
    cavo nat fuori 203.0.113.1/24 esterno eth0 "203.0.113.$E/24"
    ip -n pc route add default via "$x.1.1"
    ip netns exec nat nft -f - <<EOF
table ip lab {
    chain post {
        type nat hook postrouting priority srcnat; policy accept;
        oifname "fuori" masquerade
    }
}
EOF
}

prepara_07_2() {
    serve nft nftables
    serve ncat nmap-ncat
    pulisci_rete
    local x=10.$V
    variante "Problema 1: pc ($x.1.10) - nat (dentro $x.1.1, fuori 203.0.113.1) - esterno (203.0.113.$E); nat fa masquerade verso fuori." \
        "  pc manda un ping a esterno. previsione-dentro.txt: il cavo pc-nat; previsione-fuori.txt: il cavo nat-esterno." \
        "Problemi 2 e 3: LAN $x.1.0/24, «internet» 203.0.113.0/24, esterno = 203.0.113.$E; porta inoltrata del problema 3: $PF." \
        "Problema 4: la rete del guasto si accende con  sudo ./prepara.sh 07 2 --seme $VSEME --guasto  (strato qualsiasi)."
    if [[ ${PREPARA_OPZ:-} == --guasto ]]; then
        _guasto_07 "$x"
        leggimi "Rete del problema 4 accesa: pc - nat - esterno, con dns (203.0.113.53). Da pc il servizio su sito.esempio, porta 80, non risponde."
    fi
}

p_07_2_1() {
    local f1=$L/previsione-dentro.txt f2=$L/previsione-fuori.txt x=10.$V c1
    if [[ ! -f $f1 || ! -f $f2 ]]; then boccia "ci sono le due previsioni" "servono previsione-dentro.txt e previsione-fuori.txt"; return; fi
    pulisci_rete
    _rete_07_nat "$x"
    in_ns pc ping -c1 -W1 "203.0.113.$E" >/dev/null 2>&1
    sleep 0.3
    cattura_avvia nat dentro "$BASE/dentro.pcap" icmp
    c1=$CATTURA_PID
    cattura_avvia nat fuori "$BASE/fuori.pcap" icmp
    in_ns pc ping -c1 -W1 "203.0.113.$E" >/dev/null 2>&1
    cattura_ferma
    kill "$c1" 2>/dev/null; wait "$c1" 2>/dev/null
    confronta_filo "sul cavo pc-nat" "$f1" "$(filo_l3 "$BASE/dentro.pcap")"
    confronta_filo "sul cavo nat-esterno" "$f2" "$(filo_l3 "$BASE/fuori.pcap")"
    pulisci_rete
}

# Il servizio che dice a chi si collega da quale indirizzo lo vede
_chi_sei() { # NS INDIRIZZO PORTA
    # shellcheck disable=SC2016  # $NCAT_REMOTE_ADDR lo espande la shell lanciata da ncat
    ip netns exec "$1" setsid ncat -l -k "$2" "$3" -c 'echo "ti vedo come $NCAT_REMOTE_ADDR"' </dev/null >/dev/null 2>&1 &
    sleep 0.3
}
_chiedi() { ip netns exec "$1" timeout 3 ncat --recv-only -w 2 "$2" "$3" 2>/dev/null </dev/null | head -n 1; }

p_07_2_2() {
    lancia 2 || return
    local x=10.$V n
    for n in pc1 pc2 sw nat esterno; do esiste_ns "$n" || { boccia "il namespace $n esiste" "non c'è"; return; }; done
    vero "esterno non ha rotte verso la LAN (internet non conosce gli indirizzi privati)" \
        test -z "$(ip -n esterno route | grep -v '^203\.0\.113\.0/24')"
    prova_raggiunge pc1 "203.0.113.$E" esterno
    prova_raggiunge pc2 "203.0.113.$E" esterno
    _chi_sei esterno "203.0.113.$E" 7070
    uguale "esterno vede pc1 come l'indirizzo esterno di nat" "ti vedo come 203.0.113.1" "$(_chiedi pc1 "203.0.113.$E" 7070)"
    uguale "esterno vede pc2 come l'indirizzo esterno di nat" "ti vedo come 203.0.113.1" "$(_chiedi pc2 "203.0.113.$E" 7070)"
    prova_non_raggiunge esterno "$x.1.10" "pc1 (dall'esterno non si entra)"
}

p_07_2_3() {
    lancia 3 || return
    local x=10.$V n
    for n in web nat esterno; do esiste_ns "$n" || { boccia "il namespace $n esiste" "non c'è"; return; }; done
    vero "esterno non ha rotte verso la LAN" test -z "$(ip -n esterno route | grep -v '^203\.0\.113\.0/24')"
    _chi_sei web "$x.1.80" 80
    uguale "esterno raggiunge il servizio di web attraverso 203.0.113.1:$PF, e web vede il vero indirizzo di esterno" \
        "ti vedo come 203.0.113.$E" "$(_chiedi esterno 203.0.113.1 "$PF")"
    uguale "la porta 80 di nat non porta a web" "" "$(_chiedi esterno 203.0.113.1 80)"
    prova_non_raggiunge esterno "$x.1.80" "web direttamente"
}

_guasto_07() {
    local x=$1 n i
    _rete_07_nat "$x"
    nodo dns
    ip -n esterno link add br0 type bridge 2>/dev/null
    # dns sta sulla rete «internet», accanto a esterno: un ponte in esterno li unisce
    ip -n esterno addr del "203.0.113.$E/24" dev eth0
    ip -n esterno link set eth0 master br0
    ip -n esterno addr add "203.0.113.$E/24" dev br0
    ip -n esterno link set br0 up
    cavo esterno p-dns - dns eth0 203.0.113.53/24
    ip -n esterno link set p-dns master br0
    _dns dns --interface=eth0 --local=/esempio/ --host-record="sito.esempio,203.0.113.$E"
    _risolutore pc 203.0.113.53
    ip netns exec esterno setsid ncat -l -k "203.0.113.$E" 80 -c "echo sito $VSEME" </dev/null >/dev/null 2>&1 &
    sleep 0.3
    for n in pc nat esterno dns; do
        for i in $(ip -n "$n" -o link show | awk -F': ' '$2 != "lo" {sub("@.*", "", $2); print $2}'); do
            ip -n "$n" link set "$i" alias "lab-$VSEME"
        done
    done
    case $GUASTO in
        0) ip netns exec nat nft flush chain ip lab post ;;
        1) _risolutore pc 203.0.113.54 ;;
        2) for i in $(ip netns pids dns); do kill "$i"; done; sleep 0.3
           _dns dns --interface=eth0 --local=/esempio/ --host-record="sito.esempio,203.0.113.$((E + 1))" ;;
        3) in_ns nat sysctl -qw net.ipv4.ip_forward=0 ;;
    esac
}

p_07_2_4() {
    local n i ok=si dove cosa
    case $GUASTO in
        0) dove=nat cosa=nat ;;
        1) dove=pc cosa=risolutore ;;
        2) dove=dns cosa=record ;;
        3) dove=nat cosa=inoltro ;;
    esac
    risposta namespace "$dove"
    risposta causa "$cosa"
    for n in pc nat esterno dns; do
        esiste_ns "$n" || { boccia "la rete del guasto è accesa" "manca $n: rilancia prepara.sh 07 2 --seme $VSEME --guasto"; return; }
        for i in $(ip -n "$n" -o link show | awk -F': ' '$2 != "lo" {sub("@.*", "", $2); print $2}'); do
            ip -n "$n" link show "$i" | grep -q "alias lab-$VSEME" || ok=no
        done
    done
    uguale "riparata sul posto, non rifatta da capo" si "$ok"
    uguale "da pc, sito.esempio si risolve" "203.0.113.$E" "$(ip netns exec pc getent hosts sito.esempio 2>/dev/null | awk '{print $1}')"
    uguale "da pc il servizio su sito.esempio risponde" "sito $VSEME" "$(_chiedi pc sito.esempio 80)"
    vero "esterno non ha rotte verso la LAN" test -z "$(ip -n esterno route | grep -v '^203\.0\.113\.0/24')"
}
