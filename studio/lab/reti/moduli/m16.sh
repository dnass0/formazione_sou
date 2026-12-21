# shellcheck shell=bash
# shellcheck disable=SC2034,SC2154,SC2153  # variabili condivise con prepara.sh e verifica.sh
# Modulo 16 — TLS e PKI. Lezione 1: la catena di fiducia. Lezione 2: la stretta di
# mano. Lezione 3: mTLS. cli (10.X.16.20) e srv (10.X.16.10) su un cavo; il nome
# web.lab si dà a curl con --resolve, senza DNS.

VIVE_16_2="2"
VIVE_16_3="2"

# ---- Comuni ------------------------------------------------------------------

_rete_16() {
    nodo cli srv
    cavo cli eth0 "10.$X.16.20/24" srv eth0 "10.$X.16.10/24"
}

# _curl [OPZIONI...]: una richiesta HTTPS da cli a web.lab (porta 443 di srv);
# stampa il corpo della risposta, o niente
_curl() {
    ip netns exec cli curl -s --noproxy '*' -m 5 --resolve "web.lab:443:10.$X.16.10" "$@" https://web.lab/ 2>/dev/null
}

# _ca DIR NOME [PADRE]: una CA (radice se non c'è il padre, intermedia se c'è)
_ca() {
    local d=$1 n=$2 p=${3:-}
    if [[ -z $p ]]; then
        openssl req -x509 -newkey ec -pkeyopt ec_paramgen_curve:P-256 -nodes -keyout "$d/$n.key" -out "$d/$n.crt" \
            -days 3650 -subj "/CN=$n del lab" -addext "basicConstraints=critical,CA:TRUE" \
            -addext "keyUsage=critical,keyCertSign,cRLSign" >/dev/null 2>&1
    else
        openssl req -new -newkey ec -pkeyopt ec_paramgen_curve:P-256 -nodes -keyout "$d/$n.key" -out "$d/$n.csr" \
            -subj "/CN=$n del lab" >/dev/null 2>&1
        printf '%s\n' "basicConstraints=critical,CA:TRUE,pathlen:0" "keyUsage=critical,keyCertSign,cRLSign" >"$d/$n.ext"
        openssl x509 -req -in "$d/$n.csr" -CA "$d/$p.crt" -CAkey "$d/$p.key" -CAcreateserial -out "$d/$n.crt" \
            -days 1825 -extfile "$d/$n.ext" >/dev/null 2>&1
    fi
}

# _foglia DIR NOME CA USO SAN [scaduto]: un certificato finale firmato dalla CA;
# USO è serverAuth o clientAuth; SAN per esempio «DNS:web.lab»
_foglia() {
    local d=$1 n=$2 ca=$3 uso=$4 san=$5
    openssl req -new -newkey ec -pkeyopt ec_paramgen_curve:P-256 -nodes -keyout "$d/$n.key" -out "$d/$n.csr" \
        -subj "/CN=${san#*:}" >/dev/null 2>&1
    printf '%s\n' "basicConstraints=critical,CA:FALSE" "keyUsage=critical,digitalSignature" \
        "extendedKeyUsage=$uso" "subjectAltName=$san" >"$d/$n.ext"
    if [[ ${6:-} == scaduto ]]; then
        # openssl x509 non sa scrivere una data di inizio nel passato: serve openssl ca
        local t
        t=$(mktemp -d)
        : >"$t/index.txt"; echo 01 >"$t/serial"
        printf '%s\n' "[ca]" "default_ca = c" "[c]" "dir = $t" "database = $t/index.txt" "new_certs_dir = $t" \
            "serial = $t/serial" "default_md = sha256" "policy = p" "[p]" "commonName = supplied" "[e]" \
            "basicConstraints=critical,CA:FALSE" "keyUsage=critical,digitalSignature" \
            "extendedKeyUsage=$uso" "subjectAltName=$san" >"$t/ca.cnf"
        openssl ca -batch -config "$t/ca.cnf" -cert "$d/$ca.crt" -keyfile "$d/$ca.key" -in "$d/$n.csr" \
            -out "$d/$n.crt" -startdate 20200101000000Z -enddate 20200201000000Z -extensions e >/dev/null 2>&1
        rm -rf "$t"
    else
        openssl x509 -req -in "$d/$n.csr" -CA "$d/$ca.crt" -CAkey "$d/$ca.key" -CAcreateserial -out "$d/$n.crt" \
            -days 90 -extfile "$d/$n.ext" >/dev/null 2>&1
    fi
}

# _pki_kit DIR: radice, intermedia e il certificato di web.lab, come quelli dello studente
_pki_kit() {
    mkdir -p "$1"
    _ca "$1" radice
    _ca "$1" intermedia radice
    _foglia "$1" web intermedia serverAuth DNS:web.lab
    cat "$1/web.crt" "$1/intermedia.crt" >"$1/catena.pem"
}

# _servizio_tls NS CONF: il servizio HTTPS del kit; CONF ha le righe «cert», «chiave»
# e «minima» (1.2 o 1.3); senza biglietti di sessione, così la stretta di mano è sempre intera
_servizio_tls() {
    ip netns exec "$1" setsid python3 -c '
import socket, ssl, sys, threading
c = dict(r.split("=", 1) for r in open(sys.argv[1]).read().split() if "=" in r)
ctx = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
ctx.load_cert_chain(c["cert"], c["chiave"])
ctx.minimum_version = {"1.2": ssl.TLSVersion.TLSv1_2, "1.3": ssl.TLSVersion.TLSv1_3}[c.get("minima", "1.2")]
ctx.options |= ssl.OP_NO_TICKET
s = socket.socket(); s.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
s.bind(("0.0.0.0", 443)); s.listen(20)
def servi(k):
    k.settimeout(5)
    try:
        t = ctx.wrap_socket(k, server_side=True)
        t.recv(4096)
        t.sendall(b"HTTP/1.1 200 OK\r\nContent-Length: 12\r\nConnection: close\r\n\r\nciao da web\n")
        t.close()
    except (OSError, ssl.SSLError):
        k.close()
while True:
    k, _ = s.accept()
    threading.Thread(target=servi, args=(k,), daemon=True).start()
' "$2" </dev/null >/dev/null 2>&1 &
    sleep 0.7
}

# _ferma_443 NS: ferma chi ascolta sulla porta 443 del namespace
_ferma_443() {
    local p
    for p in $(ip netns pids "$1" 2>/dev/null); do kill "$p" 2>/dev/null; done
    sleep 0.3
}

# filo_tls FILE_PCAP: i messaggi TLS leggibili sul filo, in ordine di tempo,
# «DA messaggio»; i record cifrati sono «DA cifrato»
filo_tls() {
    python3 -c '
import struct, sys
NOMI = {1: "client_hello", 2: "server_hello", 4: "new_session_ticket", 8: "encrypted_extensions",
        11: "certificate", 12: "server_key_exchange", 13: "certificate_request", 14: "server_hello_done",
        15: "certificate_verify", 16: "client_key_exchange", 20: "finished"}
f = open(sys.argv[1], "rb"); f.read(24)
pacchetti = []
while True:
    h = f.read(16)
    if len(h) < 16: break
    ts, tu, il, ol = struct.unpack("<IIII", h); d = f.read(il)
    if len(d) < 34 or d[12:14] != b"\x08\x00": continue
    ip = d[14:]; ihl = (ip[0] & 15) * 4
    if ip[9] != 6: continue
    src = ".".join(map(str, ip[12:16])); dst = ".".join(map(str, ip[16:20]))
    tcp = ip[ihl:]; sp, dp, seq = struct.unpack("!HHI", tcp[:8]); dati = tcp[(tcp[12] >> 4) * 4:]
    if dati: pacchetti.append((ts + tu / 1e6, src, sp, dst, dp, seq, dati))
flussi = {}
for t, s, sp, d, dp, seq, dati in pacchetti:
    flussi.setdefault((s, sp, d, dp), {}).setdefault(seq, (t, dati))
eventi = []
for (s, sp, d, dp), segs in flussi.items():
    buf, tempi, cifrato = b"", [], False
    for seq in sorted(segs):
        t, dati = segs[seq]; tempi.append((len(buf), t)); buf += dati
    def tempo(pos):
        r = tempi[0][1]
        for p, t in tempi:
            if p <= pos: r = t
        return r
    i = 0
    while i + 5 <= len(buf):
        tipo, lun = buf[i], struct.unpack("!H", buf[i+3:i+5])[0]
        corpo = buf[i+5:i+5+lun]; t = tempo(i)
        if tipo == 22 and not cifrato:
            j = 0
            while j + 4 <= len(corpo):
                ht = corpo[j]; hl = struct.unpack("!I", b"\0" + corpo[j+1:j+4])[0]
                eventi.append((t, s, NOMI.get(ht, "tipo%d" % ht))); j += 4 + hl
        elif tipo == 20:
            eventi.append((t, s, "change_cipher_spec")); cifrato = True
        elif tipo in (21, 22, 23):
            eventi.append((t, s, "alert" if tipo == 21 and not cifrato else "cifrato"))
        i += 5 + lun
for t, s, m in sorted(eventi, key=lambda e: e[0]):
    print(s, m)
' "$1"
}

# ---- Lezione 1: la catena di fiducia -----------------------------------------------

variante_16_1() {
    ottetto; X=$C
    # problema 2: un certificato da leggere
    local -a nomi=(posta vpn api cloud stampa) chiavi=(ec rsa)
    caso 5; N1=${nomi[$C]}
    caso 5; N2=${nomi[$C]}; [[ $N2 == "$N1" ]] && N2=${N1}2
    caso 2; CHIAVE=${chiavi[$C]}
    caso 300; GIORNI=$((30 + C))
    caso 2; ECA=$C
}

prepara_16_1() {
    serve openssl openssl
    serve curl curl
    pulisci_rete
    rm -rf dati/pki; _pki_kit dati/pki
    _misterioso dati
    variante "Le reti cominciano con 10.$X: srv è 10.$X.16.10, cli 10.$X.16.20; web.lab è srv." \
        "Problema 2: il certificato da leggere è dati/misterioso.crt." \
        "Previsioni: la loro rete si accende con  sudo ./prepara.sh 16 1 --seme $VSEME --prova"
    if [[ ${PREPARA_OPZ:-} == --prova ]]; then
        _rete_16
        printf '%s\n' "cert=$PWD/dati/pki/catena.pem" "chiave=$PWD/dati/pki/web.key" "minima=1.2" >dati/servizio.conf
        _servizio_tls srv dati/servizio.conf
        leggimi "Rete delle Previsioni accesa: srv (10.$X.16.10) serve https://web.lab con i certificati di dati/pki/."
    fi
}

# Il certificato del problema 2, scritto dal kit con i valori della variante
_misterioso() {
    local d=$1 t
    t=$(mktemp -d)
    _ca "$t" radice
    if [[ $CHIAVE == rsa ]]; then
        openssl req -new -newkey rsa:3072 -nodes -keyout "$t/m.key" -out "$t/m.csr" -subj "/CN=$N1.azienda.lab" >/dev/null 2>&1
    else
        openssl req -new -newkey ec -pkeyopt ec_paramgen_curve:P-384 -nodes -keyout "$t/m.key" -out "$t/m.csr" -subj "/CN=$N1.azienda.lab" >/dev/null 2>&1
    fi
    if ((ECA)); then
        printf '%s\n' "basicConstraints=critical,CA:TRUE,pathlen:0" "keyUsage=critical,keyCertSign,cRLSign" \
            "subjectAltName=DNS:$N1.azienda.lab,DNS:$N2.azienda.lab" >"$t/m.ext"
    else
        printf '%s\n' "basicConstraints=critical,CA:FALSE" "keyUsage=critical,digitalSignature" "extendedKeyUsage=serverAuth" \
            "subjectAltName=DNS:$N1.azienda.lab,DNS:$N2.azienda.lab" >"$t/m.ext"
    fi
    openssl x509 -req -in "$t/m.csr" -CA "$t/radice.crt" -CAkey "$t/radice.key" -CAcreateserial -out "$d/misterioso.crt" \
        -days "$GIORNI" -extfile "$t/m.ext" >/dev/null 2>&1
    rm -rf "$t"
}

p_16_1_1() {
    lancia 1 || return
    local p=$L/pki f o
    for f in radice.crt intermedia.crt web.crt web.key catena.pem; do
        [[ -f $p/$f ]] || { boccia "pki/$f esiste" "manca"; return; }
    done
    o=$(openssl x509 -in "$p/radice.crt" -noout -subject -issuer -ext basicConstraints,keyUsage 2>/dev/null)
    uguale "la radice è firmata da sé stessa" si "$( [[ $(sed -n 's/^subject=//p' <<<"$o") == "$(sed -n 's/^issuer=//p' <<<"$o")" ]] && echo si || echo no)"
    uguale "la radice è una CA che firma certificati" si "$(grep -q 'CA:TRUE' <<<"$o" && grep -q 'Certificate Sign' <<<"$o" && echo si || echo no)"
    o=$(openssl x509 -in "$p/intermedia.crt" -noout -ext basicConstraints 2>/dev/null)
    uguale "l'intermedia è una CA che non può creare altre CA (pathlen 0)" si "$(grep -q 'CA:TRUE, pathlen:0' <<<"$o" && echo si || echo no)"
    vero "l'intermedia è firmata dalla radice" openssl verify -CAfile "$p/radice.crt" "$p/intermedia.crt"
    vero "web.crt è valido con la catena intermedia e radice" openssl verify -CAfile "$p/radice.crt" -untrusted "$p/intermedia.crt" "$p/web.crt"
    falso "web.crt non è valido con la sola radice (lo firma l'intermedia)" openssl verify -CAfile "$p/radice.crt" "$p/web.crt"
    o=$(openssl x509 -in "$p/web.crt" -noout -ext subjectAltName,basicConstraints,extendedKeyUsage 2>/dev/null)
    uguale "web.crt è per il nome web.lab" si "$(grep -q 'DNS:web.lab' <<<"$o" && echo si || echo no)"
    uguale "web.crt non è una CA ed è per un server" si "$(grep -q 'CA:FALSE' <<<"$o" && grep -q 'TLS Web Server Authentication' <<<"$o" && echo si || echo no)"
    local giorni
    giorni=$(( ( $(date -d "$(openssl x509 -in "$p/web.crt" -noout -enddate | cut -d= -f2)" +%s) - $(date -d "$(openssl x509 -in "$p/web.crt" -noout -startdate | cut -d= -f2)" +%s) ) / 86400 ))
    uguale "la durata di web.crt non supera 398 giorni" si "$( ((giorni <= 398)) && echo si || echo no)"
    uguale "web.key è la chiave di web.crt" "$(openssl x509 -in "$p/web.crt" -noout -pubkey 2>/dev/null | sha256sum)" "$(openssl pkey -in "$p/web.key" -pubout 2>/dev/null | sha256sum)"
    uguale "catena.pem contiene web.crt e poi intermedia.crt" "$(cat "$p/web.crt" "$p/intermedia.crt" | grep -v '^$' | sha256sum)" "$(grep -v '^$' "$p/catena.pem" | sha256sum)"
    # la prova vera: il servizio del kit con i tuoi file
    pulisci_rete
    _rete_16
    printf '%s\n' "cert=$p/catena.pem" "chiave=$p/web.key" "minima=1.2" >"$BASE/servizio.conf"
    _servizio_tls srv "$BASE/servizio.conf"
    uguale "curl si fida di https://web.lab con la tua radice" "ciao da web" "$(_curl --cacert "$p/radice.crt")"
    pulisci_rete
}

p_16_1_2() {
    local f=$L/dati/misterioso.crt o
    [[ -f $f ]] || { boccia "il certificato c'è" "rilancia prepara.sh 16 1 --seme $VSEME"; return; }
    risposta soggetto "$N1.azienda.lab"
    risposta emittente "radice del lab"
    risposta nomi "$N1.azienda.lab,$N2.azienda.lab" "$N1.azienda.lab, $N2.azienda.lab"
    risposta scadenza "$(date -u -d "$(openssl x509 -in "$f" -noout -enddate | cut -d= -f2)" +%Y-%m-%d)"
    if [[ $CHIAVE == rsa ]]; then risposta chiave rsa-3072 "rsa 3072"; else risposta chiave ec-384 "ec 384"; fi
    if ((ECA)); then risposta e_una_ca si; else risposta e_una_ca no; fi
}

# ---- Lezione 2: la stretta di mano --------------------------------------------------

variante_16_2() {
    ottetto; X=$C
    local -a g=("catena nome" "catena scaduto" "catena versione" "nome versione" "scaduto versione")
    caso 5; GUASTI2=${g[$C]}
}

_script_servizio() {
    cat >dati/servizio.sh <<EOF
#!/usr/bin/env bash
# Riavvia il servizio HTTPS di srv con la configurazione di $(_dir16)/servizio.conf.
# Uso:  sudo bash dati/servizio.sh
. "$RADICE/lib/comune.sh"
for f in "$RADICE"/moduli/m[0-9][0-9].sh; do . "\$f"; done
X=$X
_ferma_443 srv
_servizio_tls srv "$(_dir16)/servizio.conf"
echo "Servizio riavviato."
EOF
    chmod +x dati/servizio.sh
}
_dir16() { echo /run/lab-tls; }

prepara_16_2() {
    serve openssl openssl
    serve curl curl
    pulisci_rete
    rm -rf dati/pki; _pki_kit dati/pki
    _script_servizio
    variante "Le reti cominciano con 10.$X: srv è 10.$X.16.10, cli 10.$X.16.20; web.lab è srv." \
        "Problema 2: la rete del guasto si accende con  sudo ./prepara.sh 16 2 --seme $VSEME --guasto" \
        "Previsioni: la loro rete si accende con  sudo ./prepara.sh 16 2 --seme $VSEME --prova"
    local d
    d=$(_dir16)
    case ${PREPARA_OPZ:-} in
        --prova)
            _rete_16
            rm -rf "$d"; mkdir -p "$d"; cp dati/pki/* "$d/"
            printf '%s\n' "cert=$d/catena.pem" "chiave=$d/web.key" "minima=1.2" >"$d/servizio.conf"
            _servizio_tls srv "$d/servizio.conf"
            leggimi "Rete delle Previsioni accesa: srv (10.$X.16.10) serve https://web.lab, TLS 1.2 e 1.3." ;;
        --guasto)
            _rete_16
            rm -rf "$d"; mkdir -p "$d"; cp dati/pki/* "$d/"
            _guasto_16_2 "$d"
            _servizio_tls srv "$d/servizio.conf"
            leggimi "Rete del problema 2 accesa: srv (10.$X.16.10) serve https://web.lab; la configurazione è $d/servizio.conf," \
                "i file del servizio sono in $d/; per riavviarlo: sudo bash dati/servizio.sh" ;;
    esac
}

p_16_2_1() {
    local f=$L/previsione.txt d=$BASE/pki v visto=""
    if [[ ! -f $f ]]; then boccia "c'è la previsione" "manca previsione.txt"; return; fi
    pulisci_rete
    _rete_16
    _pki_kit "$d"
    printf '%s\n' "cert=$d/catena.pem" "chiave=$d/web.key" "minima=1.2" >"$BASE/servizio.conf"
    _servizio_tls srv "$BASE/servizio.conf"
    for v in 1.2 1.3; do
        cattura_avvia srv eth0 "$BASE/tls$v.pcap" tcp port 443
        _curl --cacert "$d/radice.crt" "--tlsv$v" --tls-max "$v" >/dev/null
        sleep 1
        cattura_ferma
        visto+=$(filo_tls "$BASE/tls$v.pcap" | grep -v ' cifrato$' | sed "s/^10\.$X\.16\.20 /cli /; s/^10\.$X\.16\.10 /srv /; s/^/tls$v /")$'\n'
    done
    confronta_filo "i messaggi in chiaro di TLS 1.2 e di TLS 1.3" "$f" "${visto%$'\n'}"
    pulisci_rete
}

_guasto_16_2() {
    local d=$1 cert=$1/catena.pem minima=1.2 g
    for g in $GUASTI2; do
        case $g in
            scaduto) _foglia "$d" web intermedia serverAuth DNS:web.lab scaduto
                     cat "$d/web.crt" "$d/intermedia.crt" >"$d/catena.pem" ;;
            nome) _foglia "$d" web intermedia serverAuth DNS:www.lab
                  cat "$d/web.crt" "$d/intermedia.crt" >"$d/catena.pem" ;;
        esac
    done
    [[ $GUASTI2 == *catena* ]] && cert=$d/web.crt
    [[ $GUASTI2 == *versione* ]] && minima=1.3
    printf '%s\n' "cert=$cert" "chiave=$d/web.key" "minima=$minima" >"$d/servizio.conf"
}

p_16_2_2() {
    local c
    c=$(leggi_risposta cause | tr ',' ' ' | tr -s ' ' '\n' | grep -v '^$' | sort | paste -sd' ' -)
    uguale "le due cause" "$GUASTI2" "$c"
    esiste_ns srv || { boccia "la rete del guasto è accesa" "rilancia prepara.sh 16 2 --seme $VSEME --guasto"; return; }
    uguale "un client TLS 1.2 si fida di https://web.lab" "ciao da web" "$(_curl --cacert "$L/dati/pki/radice.crt" --tlsv1.2 --tls-max 1.2)"
    uguale "un client TLS 1.3 si fida di https://web.lab" "ciao da web" "$(_curl --cacert "$L/dati/pki/radice.crt" --tlsv1.3)"
    vero "il certificato servito scade fra più di un giorno" bash -c \
        "ip netns exec cli openssl s_client -connect 10.$X.16.10:443 -servername web.lab </dev/null 2>/dev/null | openssl x509 -noout -checkend 86400"
}

# ---- Lezione 3: mTLS ---------------------------------------------------------------

variante_16_3() {
    ottetto; X=$C
    local -a g=("ca catena" "ca eku" "ca scaduto" "catena eku" "catena scaduto" "eku scaduto")
    caso 6; GUASTI3=${g[$C]}
}

# _mtls NS CERT CHIAVE CATENA CA: openssl s_server con mTLS (vuole un certificato del
# client valido per CA) sulla porta 443; risponde con una pagina di stato
_mtls() {
    ip netns exec "$1" setsid openssl s_server -accept 443 -cert "$2" -key "$3" -cert_chain "$4" \
        -CAfile "$5" -Verify 2 -verify_return_error -www -quiet </dev/null >/dev/null 2>&1 &
    sleep 0.7
}
# _con_cert RADICE CERT CHIAVE: il codice HTTP della risposta («200»), o «000» se la
# stretta di mano non riesce
_con_cert() { _curl --cacert "$1" --cert "$2" --key "$3" -o /dev/null -w '%{http_code}'; }
_senza_cert() { _curl --cacert "$1" -o /dev/null -w '%{http_code}'; }

_script_mtls() {
    cat >dati/servizio.sh <<EOF
#!/usr/bin/env bash
# Riavvia il servizio mTLS di srv con i file di $(_dir16): web.crt, web.key,
# intermedia.crt (la catena) e fiducia.pem (le CA di cui si fida per i client).
# Uso:  sudo bash dati/servizio.sh
. "$RADICE/lib/comune.sh"
for f in "$RADICE"/moduli/m[0-9][0-9].sh; do . "\$f"; done
X=$X
d=$(_dir16)
_ferma_443 srv
_mtls srv "\$d/web.crt" "\$d/web.key" "\$d/intermedia.crt" "\$d/fiducia.pem"
echo "Servizio riavviato."
EOF
    chmod +x dati/servizio.sh
}

prepara_16_3() {
    serve openssl openssl
    serve curl curl
    pulisci_rete
    rm -rf dati/pki; _pki_kit dati/pki
    _foglia dati/pki client intermedia clientAuth DNS:client.lab
    cat dati/pki/client.crt dati/pki/intermedia.crt >dati/pki/client.pem
    _script_mtls
    variante "Le reti cominciano con 10.$X: srv è 10.$X.16.10, cli 10.$X.16.20; web.lab è srv." \
        "Problema 2: la rete del guasto si accende con  sudo ./prepara.sh 16 3 --seme $VSEME --guasto" \
        "Previsioni: la loro rete si accende con  sudo ./prepara.sh 16 3 --seme $VSEME --prova"
    local d
    d=$(_dir16)
    case ${PREPARA_OPZ:-} in
        --prova|--guasto)
            _rete_16
            rm -rf "$d"; mkdir -p "$d"; cp dati/pki/* "$d/"
            cp "$d/radice.crt" "$d/fiducia.pem"
            [[ ${PREPARA_OPZ:-} == --guasto ]] && _guasto_16_3 "$d"
            _mtls srv "$d/web.crt" "$d/web.key" "$d/intermedia.crt" "$d/fiducia.pem"
            leggimi "Rete accesa: srv (10.$X.16.10) serve https://web.lab con mTLS; i file del servizio sono in $d/." \
                "Il certificato del client è dati/pki/client.crt; per riavviare il servizio: sudo bash dati/servizio.sh" ;;
    esac
}

p_16_3_1() {
    lancia 1 || return
    local p=$L/pki o t
    for o in client.crt client.pem client.key; do [[ -f $p/$o ]] || { boccia "pki/$o esiste" "manca"; return; }; done
    esiste_ns srv || { boccia "il namespace srv esiste" "non c'è"; return; }
    o=$(openssl x509 -in "$p/client.crt" -noout -ext extendedKeyUsage 2>/dev/null)
    uguale "client.crt è per un client" si "$(grep -q 'TLS Web Client Authentication' <<<"$o" && echo si || echo no)"
    uguale "con il certificato del client (pki/client.pem) si entra" 200 "$(_con_cert "$L/dati/pki/radice.crt" "$p/client.pem" "$p/client.key")"
    uguale "senza certificato non si entra" 000 "$(_senza_cert "$L/dati/pki/radice.crt")"
    # un certificato di un'altra CA, e uno per server: tutti e due fuori
    t=$BASE/altra; mkdir -p "$t"
    _ca "$t" radice; _ca "$t" intermedia radice; _foglia "$t" c intermedia clientAuth DNS:client.lab
    cat "$t/c.crt" "$t/intermedia.crt" >"$t/c.pem"
    uguale "con un certificato di un'altra CA non si entra" 000 "$(_con_cert "$L/dati/pki/radice.crt" "$t/c.pem" "$t/c.key")"
    uguale "con un certificato per server non si entra" 000 "$(_con_cert "$L/dati/pki/radice.crt" "$L/dati/pki/catena.pem" "$L/dati/pki/web.key")"
}

_guasto_16_3() {
    local d=$1 g t p=$L/dati/pki
    if [[ " $GUASTI3 " == *" ca "* ]]; then
        t=$(mktemp -d); _ca "$t" radice; cp "$t/radice.crt" "$d/fiducia.pem"; rm -rf "$t"
    fi
    # eku e scaduto cambiano lo stesso certificato: un solo certificato con
    # tutte e due, altrimenti il secondo cancellerebbe il primo
    local uso=clientAuth scad=""
    [[ " $GUASTI3 " == *" eku "* ]] && uso=serverAuth
    [[ " $GUASTI3 " == *" scaduto "* ]] && scad=scaduto
    if [[ $uso == serverAuth || -n $scad ]]; then
        _foglia "$p" client intermedia "$uso" DNS:client.lab $scad
    fi
    # catena: il file del client ha solo il suo certificato, senza l'intermedia
    if [[ $GUASTI3 == *catena* ]]; then cp "$p/client.crt" "$p/client.pem"
    else cat "$p/client.crt" "$p/intermedia.crt" >"$p/client.pem"; fi
}

p_16_3_2() {
    local c
    c=$(leggi_risposta cause | tr ',' ' ' | tr -s ' ' '\n' | grep -v '^$' | sort | paste -sd' ' -)
    uguale "le due cause" "$GUASTI3" "$c"
    esiste_ns srv || { boccia "la rete del guasto è accesa" "rilancia prepara.sh 16 3 --seme $VSEME --guasto"; return; }
    uguale "con dati/pki/client.pem e client.key si entra" 200 \
        "$(_con_cert "$L/dati/pki/radice.crt" "$L/dati/pki/client.pem" "$L/dati/pki/client.key")"
    uguale "senza certificato non si entra" 000 "$(_senza_cert "$L/dati/pki/radice.crt")"
}
