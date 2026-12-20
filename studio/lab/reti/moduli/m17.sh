# shellcheck shell=bash
# shellcheck disable=SC2034,SC2154,SC2153  # variabili condivise con prepara.sh e verifica.sh
# Modulo 17 — VPN. Lezione 1: WireGuard. Lezione 2: IPsec con ip xfrm. Lezione 3:
# il dipendente da casa. La rete è quella del modulo 11 (a - gwA - inet - gwB - b),
# con le LAN 10.X.1.0/24 e 10.X.2.0/24 che inet non conosce.

VIVE_17_1="3"
VIVE_17_2="2"
VIVE_17_3="2"

# ---- Comuni ------------------------------------------------------------------

_rete_17() {
    nodo a b
    router gwA gwB
    _internet
    cavo a eth0 "10.$X.1.10/24" gwA lan "10.$X.1.1/24"
    cavo b eth0 "10.$X.2.10/24" gwB lan "10.$X.2.1/24"
    ip -n a route add default via "10.$X.1.1"
    ip -n b route add default via "10.$X.2.1"
}

# _sul_filo NS IF FILTRO...: le righe di tcpdump di due ping da a a b, catturati lì
_sul_filo() {
    local ns=$1 i=$2
    shift 2
    cattura_avvia "$ns" "$i" "$BASE/filo.pcap" "$@"
    in_ns a ping -c2 -W1 "10.$X.2.10" >/dev/null 2>&1
    cattura_ferma
    tcpdump -nn -r "$BASE/filo.pcap" 2>/dev/null
}

# I controlli comuni: le due LAN si parlano, attraverso il tunnel, e inet non vede niente
_controlli_vpn() { # DESCRIZIONE_DEL_FILO REGEX_ATTESA
    local x=10.$X f
    vero "inet non conosce le reti delle sedi" bash -c "! ip -n inet route | grep -q '^10\\.'"
    prova_raggiunge a "$x.2.10" "b, attraverso il tunnel"
    prova_raggiunge b "$x.1.10" "a, attraverso il tunnel"
    local s
    s=$(salti a "$x.2.10")
    uguale "da a verso b il primo salto è gwA" gwA "${s%% *}"
    f=$(_sul_filo inet sede-a)
    vero "su internet passa $1" grep -Eq "$2" <<<"$f"
    uguale "su internet il ping non si vede in chiaro" 0 "$(grep -c 'ICMP echo' <<<"$f")"
}

# ---- Lezione 1: WireGuard ---------------------------------------------------------

variante_17_1() {
    ottetto; X=$C
    caso 2; PRIMO=$([[ $C == 0 ]] && echo a || echo b)
    caso 2; TERZO=$([[ $C == 0 ]] && echo a || echo b)
    caso 3
    case $C in 0) GUASTI1="chiave consentiti" ;; 1) GUASTI1="chiave rotta" ;; *) GUASTI1="consentiti rotta" ;; esac
}

# _altro a|b: l'altra sede
_altro() { if [[ $1 == a ]]; then echo b; else echo a; fi; }

# _wg_chiavi DIR NOME: una coppia di chiavi WireGuard (NOME.priv, NOME.pub)
_wg_chiavi() { (umask 077; wg genkey >"$1/$2.priv"); wg pubkey <"$1/$2.priv" >"$1/$2.pub"; }

# _wg NS INDIRIZZO CHIAVE_PRIVATA CHIAVE_PUBBLICA_DEL_VICINO ENDPOINT CONSENTITI
_wg() {
    ip -n "$1" link add wg0 type wireguard
    ip netns exec "$1" wg set wg0 private-key "$3" listen-port 51820 \
        peer "$(cat "$4")" endpoint "$5" allowed-ips "$6"
    ip -n "$1" addr add "$2" dev wg0
    ip -n "$1" link set dev wg0 up
}

# Il tunnel documentato fra gwA e gwB, con i guasti dati
_tunnel_wg() { # [GUASTI]
    local x=10.$X d=$BASE/wg gu=${1:-}
    mkdir -p "$d"
    _wg_chiavi "$d" a; _wg_chiavi "$d" b; _wg_chiavi "$d" altra
    local cons_a="$x.99.2/32,$x.2.0/24" pub_a_per_b=$d/a.pub
    [[ $gu == *consentiti* ]] && cons_a="$x.99.2/32"
    [[ $gu == *chiave* ]] && pub_a_per_b=$d/altra.pub
    _wg gwA "$x.99.1/30" "$d/a.priv" "$d/b.pub" 203.0.113.2:51820 "$cons_a"
    _wg gwB "$x.99.2/30" "$d/b.priv" "$pub_a_per_b" 198.51.100.2:51820 "$x.99.1/32,$x.1.0/24"
    ip -n gwA route add "$x.2.0/24" dev wg0
    [[ $gu == *rotta* ]] || ip -n gwB route add "$x.1.0/24" dev wg0
    return 0
}

prepara_17_1() {
    serve wg wireguard-tools
    pulisci_rete
    variante "Le reti cominciano con 10.$X; il tunnel è 10.$X.99.0/30 (gwA .1, gwB .2)." \
        "Problema 1: nel caso «primo» il ping lo manda $PRIMO, nel caso «terzo» lo manda $TERZO." \
        "Problema 3: la rete del guasto si accende con  sudo ./prepara.sh 17 1 --seme $VSEME --guasto" \
        "Previsioni: la loro rete si accende con  sudo ./prepara.sh 17 1 --seme $VSEME --prova"
    case ${PREPARA_OPZ:-} in
        --prova)
            _rete_17; _tunnel_wg
            leggimi "Rete delle Previsioni accesa: a - gwA - inet - gwB - b, con il tunnel WireGuard fra gwA e gwB." ;;
        --guasto)
            _rete_17; _tunnel_wg "$GUASTI1"
            _alias_lab a b gwA gwB inet
            leggimi "Rete del problema 3 accesa: a - gwA - inet - gwB - b, con il tunnel WireGuard fra gwA e gwB." ;;
    esac
}

# filo_wg FILE_PCAP: una riga «DA > A TIPO» per ogni messaggio WireGuard (UDP 51820),
# con gwA e gwB al posto degli indirizzi pubblici. Il tipo è il primo byte del
# messaggio; un messaggio di dati di 32 byte non porta niente (è «vuoto»).
filo_wg() {
    python3 -c '
import struct, sys
NOMI = {"198.51.100.2": "gwA", "203.0.113.2": "gwB"}
TIPI = {1: "iniziazione", 2: "risposta", 3: "cookie"}
f = open(sys.argv[1], "rb"); f.read(24)
while True:
    h = f.read(16)
    if len(h) < 16: break
    il = struct.unpack("<IIII", h)[2]; d = f.read(il)
    if len(d) < 42 or d[12:14] != b"\x08\x00": continue
    ip = d[14:]; ihl = (ip[0] & 15) * 4
    if ip[9] != 17: continue
    src = ".".join(map(str, ip[12:16])); dst = ".".join(map(str, ip[16:20]))
    udp = ip[ihl:]; sp, dp, ul = struct.unpack("!HHH", udp[:6]); dati = udp[8:ul]
    if 51820 not in (sp, dp) or not dati: continue
    t = dati[0]
    if t == 4: tipo = "vuoto" if len(dati) == 32 else "dati"
    else: tipo = TIPI.get(t, "tipo%d" % t)
    print(NOMI.get(src, src), ">", NOMI.get(dst, dst), tipo)
' "$1"
}

# _ping_da a|b: un solo ping verso l'altra sede
_ping_da() {
    local ip=10.$X.2.10
    [[ $1 == b ]] && ip=10.$X.1.10
    in_ns "$1" ping -n -c1 -W1 "$ip" >/dev/null 2>&1
    return 0
}

# _filo_caso CASO SEDE SECONDI: cattura fra gwA e inet un ping mandato da SEDE
_filo_caso() {
    cattura_avvia inet sede-a "$BASE/wg-$1.pcap" udp port 51820
    _ping_da "$2"
    sleep "$3"
    cattura_ferma
    filo_wg "$BASE/wg-$1.pcap" | sed "s/^/$1 /"
}

p_17_1_1() {
    local f=$L/previsione.txt visto
    if [[ ! -f $f ]]; then boccia "c'è la previsione" "manca previsione.txt"; return; fi
    pulisci_rete
    _rete_17; _tunnel_wg
    visto=$(_filo_caso primo "$PRIMO" 0.5)
    sleep 1
    visto+=$'\n'$(_filo_caso secondo "$(_altro "$PRIMO")" 0.5)
    # il terzo caso: il tunnel rifatto da capo, con la chiave di gwA sbagliata in gwB.
    # La cattura finisce prima che chi ha cominciato riprovi (dopo cinque secondi).
    ip -n gwA link del wg0; ip -n gwB link del wg0
    _tunnel_wg chiave
    visto+=$'\n'$(_filo_caso terzo "$TERZO" 2)
    confronta_filo "i messaggi WireGuard fra gwA e gwB, nei tre casi" "$f" "$visto"
    pulisci_rete
}

p_17_1_2() {
    lancia 2 || return
    local n
    for n in a b gwA gwB inet; do esiste_ns "$n" || { boccia "il namespace $n esiste" "non c'è"; return; }; done
    vero "gwA ha un'interfaccia WireGuard" bash -c "ip -n gwA -d link show type wireguard | grep -q wireguard"
    _controlli_vpn "WireGuard (UDP 51820) fra gli indirizzi pubblici" "198\\.51\\.100\\.2\\.51820 > 203\\.0\\.113\\.2\\.51820: UDP"
}

p_17_1_3() {
    local c
    c=$(leggi_risposta cause | tr ',' ' ' | tr -s ' ' '\n' | grep -v '^$' | sort | paste -sd' ' -)
    uguale "le due cause" "$GUASTI1" "$c"
    uguale "riparata sul posto, non rifatta da capo" si "$(_alias_intatti a b gwA gwB inet)"
    esiste_ns gwA || return
    _controlli_vpn "WireGuard (UDP 51820) fra gli indirizzi pubblici" "198\\.51\\.100\\.2\\.51820 > 203\\.0\\.113\\.2\\.51820: UDP"
}

# ---- Lezione 2: IPsec con ip xfrm --------------------------------------------------

variante_17_2() {
    ottetto; X=$C
    caso 60000; SPI1=$((C + 4096)); caso 60000; SPI2=$((C + 4096)); ((SPI2 == SPI1)) && SPI2=$((SPI2 + 1))
    local -a g=("chiave fwd" "chiave selettore" "fwd selettore" "fwd spi" "selettore spi" "chiave spi")
    caso 6; GUASTI2=${g[$C]}
}

# Il tunnel ESP documentato fra gwA e gwB (chiavi scritte a mano), con i guasti dati
_tunnel_esp() { # [GUASTI]
    local x=10.$X gu=${1:-} k1 k2 kb spib=$SPI1
    local rete_b="$x.2.0/24"
    k1=0x$(od -An -tx1 -N20 /dev/urandom | tr -d ' \n')
    k2=0x$(od -An -tx1 -N20 /dev/urandom | tr -d ' \n')
    kb=$k1
    [[ $gu == *chiave* ]] && kb=0x$(od -An -tx1 -N20 /dev/urandom | tr -d ' \n')
    [[ $gu == *spi* ]] && spib=$((SPI1 + 1))
    [[ $gu == *selettore* ]] && rete_b="$x.3.0/24"
    # A -> B usa SPI1 e la chiave k1; B -> A usa SPI2 e la chiave k2
    ip -n gwA xfrm state add src 198.51.100.2 dst 203.0.113.2 proto esp spi "$SPI1" mode tunnel aead 'rfc4106(gcm(aes))' "$k1" 128
    ip -n gwA xfrm state add src 203.0.113.2 dst 198.51.100.2 proto esp spi "$SPI2" mode tunnel aead 'rfc4106(gcm(aes))' "$k2" 128
    ip -n gwB xfrm state add src 198.51.100.2 dst 203.0.113.2 proto esp spi "$spib" mode tunnel aead 'rfc4106(gcm(aes))' "$kb" 128
    ip -n gwB xfrm state add src 203.0.113.2 dst 198.51.100.2 proto esp spi "$SPI2" mode tunnel aead 'rfc4106(gcm(aes))' "$k2" 128
    ip -n gwA xfrm policy add src "$x.1.0/24" dst "$rete_b" dir out tmpl src 198.51.100.2 dst 203.0.113.2 proto esp mode tunnel
    ip -n gwA xfrm policy add src "$x.2.0/24" dst "$x.1.0/24" dir fwd tmpl src 203.0.113.2 dst 198.51.100.2 proto esp mode tunnel
    ip -n gwA xfrm policy add src "$x.2.0/24" dst "$x.1.0/24" dir in tmpl src 203.0.113.2 dst 198.51.100.2 proto esp mode tunnel
    ip -n gwB xfrm policy add src "$x.2.0/24" dst "$x.1.0/24" dir out tmpl src 203.0.113.2 dst 198.51.100.2 proto esp mode tunnel
    [[ $gu == *fwd* ]] || ip -n gwB xfrm policy add src "$x.1.0/24" dst "$x.2.0/24" dir fwd tmpl src 198.51.100.2 dst 203.0.113.2 proto esp mode tunnel
    ip -n gwB xfrm policy add src "$x.1.0/24" dst "$x.2.0/24" dir in tmpl src 198.51.100.2 dst 203.0.113.2 proto esp mode tunnel
    # gwA e gwB raggiungono le LAN dell'altra parte con la rotta di default verso inet: la
    # politica «out» trasforma il pacchetto prima che esca
    return 0
}

prepara_17_2() {
    pulisci_rete
    variante "Le reti cominciano con 10.$X; SPI da gwA a gwB: $SPI1; SPI da gwB a gwA: $SPI2." \
        "Problema 2: la rete del guasto si accende con  sudo ./prepara.sh 17 2 --seme $VSEME --guasto" \
        "Previsioni: la loro rete si accende con  sudo ./prepara.sh 17 2 --seme $VSEME --prova"
    case ${PREPARA_OPZ:-} in
        --prova)
            _rete_17; _tunnel_esp
            leggimi "Rete delle Previsioni accesa: a - gwA - inet - gwB - b, con il tunnel ESP fra gwA e gwB." ;;
        --guasto)
            _rete_17; _tunnel_esp "$GUASTI2"
            _alias_lab a b gwA gwB inet
            leggimi "Rete del problema 2 accesa: a - gwA - inet - gwB - b, con il tunnel ESP fra gwA e gwB." ;;
    esac
}

_spi_esadecimale() { printf '0x%08x' "$1"; }

p_17_2_1() {
    lancia 1 || return
    local n
    for n in a b gwA gwB inet; do esiste_ns "$n" || { boccia "il namespace $n esiste" "non c'è"; return; }; done
    _controlli_vpn "ESP con lo SPI $SPI1, da gwA a gwB" "198\\.51\\.100\\.2 > 203\\.0\\.113\\.2: ESP\\(spi=$(_spi_esadecimale "$SPI1")"
    local f
    f=$(_sul_filo inet sede-a)
    vero "le risposte tornano in ESP con lo SPI $SPI2" grep -Eq "203\\.0\\.113\\.2 > 198\\.51\\.100\\.2: ESP\\(spi=$(_spi_esadecimale "$SPI2")" <<<"$f"
}

p_17_2_2() {
    local c
    c=$(leggi_risposta cause | tr ',' ' ' | tr -s ' ' '\n' | grep -v '^$' | sort | paste -sd' ' -)
    uguale "le due cause" "$GUASTI2" "$c"
    uguale "riparata sul posto, non rifatta da capo" si "$(_alias_intatti a b gwA gwB inet)"
    esiste_ns gwA || return
    _controlli_vpn "ESP con lo SPI $SPI1, da gwA a gwB" "198\\.51\\.100\\.2 > 203\\.0\\.113\\.2: ESP\\(spi=$(_spi_esadecimale "$SPI1")"
}

# ---- Lezione 3: il dipendente da casa -------------------------------------------------

# casa (192.168.1.10) dietro il router di casa modem, che fa masquerade su inet
# (192.0.2.2/24 verso inet 192.0.2.1); gwA è il server WireGuard dell'ufficio.
variante_17_3() {
    ottetto; X=$C
    caso 3
    case $C in 0) GUASTI3="keepalive tutto" ;; 1) GUASTI3="consentiti keepalive" ;; *) GUASTI3="consentiti tutto" ;; esac
}

_rete_casa() {
    _rete_17
    nodo casa
    router modem
    cavo modem inet 192.0.2.2/24 inet casa 192.0.2.1/24
    cavo casa eth0 192.168.1.10/24 modem lan 192.168.1.1/24
    ip -n casa route add default via 192.168.1.1
    ip -n modem route add default via 192.0.2.1
    ip netns exec modem nft -f - <<'EOF'
table ip nat {
    chain dopo { type nat hook postrouting priority srcnat; oifname "inet" masquerade; }
}
EOF
    # il router di casa dimentica presto i flussi UDP (come molti router veri)
    ip netns exec modem sysctl -qw net.netfilter.nf_conntrack_udp_timeout=10 net.netfilter.nf_conntrack_udp_timeout_stream=10 2>/dev/null || true
    # un sito qualsiasi di internet, su inet
    ip -n inet addr add 203.0.113.80/32 dev lo
}

# Il server di gwA e il client di casa, come da documentazione, con i guasti dati
_casa_wg() { # [GUASTI]
    local x=10.$X d=$BASE/casa gu=${1:-} ka=persistent-keepalive
    local cons_casa="$x.1.0/24,$x.99.0/24"
    mkdir -p "$d"
    _wg_chiavi "$d" srv; _wg_chiavi "$d" casa
    [[ $gu == *tutto* ]] && cons_casa="0.0.0.0/0"
    ip -n gwA link add wg0 type wireguard
    ip netns exec gwA wg set wg0 private-key "$d/srv.priv" listen-port 51820 \
        peer "$(cat "$d/casa.pub")" allowed-ips "$([[ $gu == *consentiti* ]] && echo "$x.99.11/32" || echo "$x.99.10/32")"
    ip -n gwA addr add "$x.99.1/24" dev wg0
    ip -n gwA link set dev wg0 up
    ip -n casa link add wg0 type wireguard
    if [[ $gu == *keepalive* ]]; then
        ip netns exec casa wg set wg0 private-key "$d/casa.priv" peer "$(cat "$d/srv.pub")" \
            endpoint 198.51.100.2:51820 allowed-ips "$cons_casa"
    else
        ip netns exec casa wg set wg0 private-key "$d/casa.priv" peer "$(cat "$d/srv.pub")" \
            endpoint 198.51.100.2:51820 allowed-ips "$cons_casa" "$ka" 5
    fi
    ip -n casa addr add "$x.99.10/24" dev wg0
    ip -n casa link set dev wg0 up
    if [[ $gu == *tutto* ]]; then
        # tutto il traffico nel tunnel, tranne la strada verso il server stesso
        ip -n casa route add 198.51.100.2/32 via 192.168.1.1
        ip -n casa route replace default dev wg0
    else
        ip -n casa route add "$x.1.0/24" dev wg0
    fi
    return 0
}

prepara_17_3() {
    serve wg wireguard-tools
    pulisci_rete
    variante "Le reti cominciano con 10.$X; gwA ha 10.$X.99.1/24 sul tunnel, casa 10.$X.99.10." \
        "Problema 2: la rete del guasto si accende con  sudo ./prepara.sh 17 3 --seme $VSEME --guasto" \
        "Previsioni: la loro rete si accende con  sudo ./prepara.sh 17 3 --seme $VSEME --prova"
    case ${PREPARA_OPZ:-} in
        --prova)
            _rete_casa; _casa_wg
            leggimi "Rete delle Previsioni accesa: casa (192.168.1.10) dietro modem, collegata con WireGuard a gwA." ;;
        --guasto)
            _rete_casa; _casa_wg "$GUASTI3"
            _alias_lab a gwA inet modem casa
            leggimi "Rete del problema 2 accesa: casa (192.168.1.10) dietro modem, collegata con WireGuard a gwA." ;;
    esac
}

# I controlli del dipendente da casa (problemi 1 e 2)
_controlli_casa() {
    local x=10.$X
    vero "casa raggiunge a, in ufficio" raggiunge casa "$x.1.10"
    vero "casa raggiunge internet senza passare dall'ufficio" raggiunge casa 203.0.113.80
    local s
    s=$(salti casa 203.0.113.80)
    uguale "da casa verso internet il primo salto è modem" modem "${s%% *}"
    # 25 secondi: dieci dopo l'ultimo pacchetto ricevuto WireGuard manda da solo un
    # pacchetto vuoto, che rinfresca il NAT per altri dieci
    sleep 25
    vero "dopo 25 secondi di silenzio, a raggiunge ancora casa" raggiunge a "$x.99.10"
}

p_17_3_1() {
    lancia 1 || return
    local n
    for n in a gwA inet modem casa; do esiste_ns "$n" || { boccia "il namespace $n esiste" "non c'è"; return; }; done
    local t
    for t in nf_conntrack_udp_timeout nf_conntrack_udp_timeout_stream; do
        uguale "il router di casa: $t a 10 secondi" 10 "$(ip netns exec modem sysctl -n "net.netfilter.$t" 2>/dev/null)"
    done
    _controlli_casa
}

p_17_3_2() {
    local c
    c=$(leggi_risposta cause | tr ',' ' ' | tr -s ' ' '\n' | grep -v '^$' | sort | paste -sd' ' -)
    uguale "le due cause" "$GUASTI3" "$c"
    uguale "riparata sul posto, non rifatta da capo" si "$(_alias_intatti a gwA inet modem casa)"
    esiste_ns casa || return
    _controlli_casa
}
