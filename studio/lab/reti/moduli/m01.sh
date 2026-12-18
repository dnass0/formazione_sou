# shellcheck shell=bash
# shellcheck disable=SC2034,SC2154,SC2153  # variabili condivise con prepara.sh e verifica.sh
# Modulo 01 — Vedere i pacchetti. Lezione 1: il primo cavo.

variante_01_1() {
    ottetto; V1A=$C          # P1: rete 10.V1A.V1B.0/24
    ottetto; V1B=$C
    ottetto; V4A=$C          # P4: reti 10.V4A.1.0/24 e 10.V4A.2.0/24
    caso 200; VMAC=$((C + 16))  # P2: MAC di veth-a
    caso 5; VN=$((C + 3))    # P3: ping mandati da alfa
    caso 4; VM=$((C + 2))    #     ping mandati da beta
}

# La rete del kit per registrare le catture (non è quella che costruisci tu).
_rete_01() {
    ip netns add alfa
    ip netns add beta
    ip -n alfa link set lo up
    ip -n beta link set lo up
    ip link add veth-a netns alfa type veth peer name veth-b netns beta
    ip -n alfa link set veth-a address "$(mac_da 1 "$VMAC" 10)"
    ip -n beta link set veth-b address "$(mac_da 1 "$VMAC" 20)"
    ip -n alfa addr add "10.$V1A.$V1B.1/24" dev veth-a
    ip -n beta addr add "10.$V1A.$V1B.2/24" dev veth-b
    ip -n alfa link set veth-a up
    ip -n beta link set veth-b up
    sleep 1
}

prepara_01_1() {
    serve tcpdump tcpdump
    pulisci_rete
    _rete_01
    local a=10.$V1A.$V1B.1 b=10.$V1A.$V1B.2
    # Problema 2: un solo ping, visto dalla parte di beta
    in_ns alfa ping -c1 -W1 "$b" >/dev/null
    cattura_avvia beta veth-b dati/ping.pcap icmp
    in_ns alfa ping -c1 -W1 "$b" >/dev/null
    cattura_ferma
    # Problema 3: traffico misto
    cattura_avvia beta veth-b dati/misto.pcap
    in_ns alfa ping -c "$VN" -i 0.2 -W1 "$b" >/dev/null
    in_ns beta ping -c "$VM" -i 0.2 -W1 "$a" >/dev/null
    in_ns alfa bash -c "echo ciao >/dev/udp/$b/9; echo ciao >/dev/udp/$b/53" 2>/dev/null
    cattura_ferma
    pulisci_rete
    variante "Problema 1: la rete fra alfa e beta è 10.$V1A.$V1B.0/24 (alfa .1, beta .2)." \
        "Problema 2: dati/ping.pcap, un ping da alfa a beta catturato dalla parte di beta." \
        "Problema 3: dati/misto.pcap, traffico misto fra alfa ($a) e beta ($b)." \
        "Problema 4: la rete fra alfa e centro è 10.$V4A.1.0/24, quella fra beta e centro 10.$V4A.2.0/24."
    leggimi "I problemi 1 e 4 vogliono p1.sh e p4.sh, il 3 p3.sh, il 2 risposte.txt (in questa cartella, non in dati/)."
}

# ---- Problema 1: alfa e beta --------------------------------------------------

_un_solo_cavo() { # NS NOME: l'unica interfaccia oltre a lo si chiama NOME
    local altre
    altre=$(ip -n "$1" -o link show 2>/dev/null | awk -F': ' '{print $2}' | sed 's/@.*//' | grep -vx lo | sort | paste -sd' ' -)
    uguale "in $1 c'è solo lo e $2" "$2" "$altre"
}

_lo_su() {
    if ip -n "$1" link show lo 2>/dev/null | grep -q '[<,]UP[,>]'; then passa "in $1 lo è accesa"; else boccia "in $1 lo è accesa" "è spenta: chi parla con se stesso, in $1?"; fi
}

_indirizzo() { # NS INTERFACCIA INDIRIZZO/PREFISSO
    local v
    v=$(ip -n "$1" -4 -o addr show dev "$2" 2>/dev/null | awk '{print $4}' | paste -sd' ' -)
    uguale "$1: indirizzo di $2" "$3" "$v"
}

p_01_1_1() {
    lancia 1 || return
    local a=10.$V1A.$V1B.1 b=10.$V1A.$V1B.2 ns
    for ns in alfa beta; do vero "il namespace $ns esiste" esiste_ns "$ns"; done
    esiste_ns alfa && esiste_ns beta || return
    _un_solo_cavo alfa veth-a
    _un_solo_cavo beta veth-b
    _indirizzo alfa veth-a "$a/24"
    _indirizzo beta veth-b "$b/24"
    _lo_su alfa
    _lo_su beta
    prova_raggiunge alfa "$b" beta
    prova_raggiunge beta "$a" alfa
    prova_raggiunge alfa 127.0.0.1 "se stesso"
    vero "veth-a e veth-b sono le due estremità dello stesso cavo" \
        test "$(ip -n alfa -o link show veth-a | sed -n 's/.*link-netns \([^ ]*\).*/\1/p')" = beta
}

# ---- Problema 2: dentro la busta ---------------------------------------------

p_01_1_2() {
    risposta_h ethertype_ipv4 6ee35a47a033c129 0cf4b3fbdcb84810 1a1cf797fabe7f95 bfa0ec8bdf294654
    risposta_h protocollo_ip_icmp 6b86b273ff34fce1
    risposta_h tipo_icmp_richiesta 2c624232cdd22177
    risposta_h tipo_icmp_risposta 5feceb66ffc86f38
    risposta_h byte_intestazione_ethernet 8527a891e2241369
    risposta mac_sorgente_richiesta "$(mac_da 1 "$VMAC" 10)"
    risposta ttl_richiesta 64
}

# ---- Problema 3: contare in una cattura --------------------------------------

p_01_1_3() {
    local f=$L/p3.sh righe out
    if [[ ! -f $f ]]; then boccia "p3.sh esiste" "manca $f"; return; fi
    righe=$(grep -cvE '^[[:space:]]*(#|$)' "$f")
    if ((righe != 1)); then boccia "p3.sh contiene una sola riga di comando" "ne contiene $righe"; return; fi
    if ! grep -qw tcpdump "$f"; then boccia "p3.sh usa tcpdump" "il problema chiede di leggere la cattura con tcpdump"; return; fi
    mkdir -p "$BASE/l" && cp -a "$L/dati" "$BASE/l/"
    out=$(cd "$BASE/l" && timeout 20 bash "$f" 2>/dev/null </dev/null)
    uguale "p3.sh stampa quante richieste di eco ha mandato alfa" "$VN" "$(tr -d '[:space:]' <<<"$out")"
}

# ---- Problema 4: due cavi e un centro ----------------------------------------

p_01_1_4() {
    lancia 4 || return
    local r1=10.$V4A.1 r2=10.$V4A.2 ns
    for ns in alfa beta centro; do vero "il namespace $ns esiste" esiste_ns "$ns"; done
    esiste_ns alfa && esiste_ns beta && esiste_ns centro || return
    _un_solo_cavo alfa eth0
    _un_solo_cavo beta eth0
    _un_solo_cavo centro "ver-alfa ver-beta"
    _indirizzo alfa eth0 "$r1.2/24"
    _indirizzo beta eth0 "$r2.2/24"
    _indirizzo centro ver-alfa "$r1.1/24"
    _indirizzo centro ver-beta "$r2.1/24"
    prova_raggiunge alfa "$r1.1" centro
    prova_raggiunge beta "$r2.1" centro
    prova_raggiunge centro "$r1.2" alfa
    prova_raggiunge centro "$r2.2" beta
    prova_non_raggiunge alfa "$r2.2" beta
    prova_non_raggiunge beta "$r1.2" alfa
}
