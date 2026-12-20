# shellcheck shell=bash
# shellcheck disable=SC2034,SC2154,SC2153  # variabili condivise con prepara.sh e verifica.sh
# Modulo 21 — Reti cloud. Lezione 1: un VPC fatto in casa con i namespace (il router del
# VPC con una tabella di instradamento per sottorete, internet gateway con il NAT uno a
# uno degli Elastic IP, NAT gateway). Lezione 2: security group e NACL con nftables.
# Lezione 3: lo stesso VPC su AWS vero, con Terraform.

VIVE_21_1="2"
VIVE_21_2="3"
VIVE_21_3=""

# ---- Il VPC fatto in casa ------------------------------------------------------

variante_21_1() {
    ottetto; X=$C
    caso 40; EIPW=198.51.100.$((C + 10))
    caso 40; EIPN=198.51.100.$((C + 60))
    local -a g=("eip nat" "eip rotte" "eip associazione" "nat rotte" "associazione nat" "associazione rotte")
    caso 6; GUASTI1=${g[$C]}
}

# _vpc21 [GUASTI]: il VPC documentato. Nomi: vpc è il router implicito del VPC (.1 di
# ogni sottorete, i ponti delle sottoreti stanno dentro di lui), igw l'internet gateway,
# natgw il NAT gateway (nella sottorete pubblica), web e db le due istanze, inet internet
# (il sito 203.0.113.80, l'utente 203.0.113.50).
_vpc21() {
    local gu=${1:-} x=10.$X tpub=101 tpriv=102
    nodo web db utente
    router vpc igw natgw inet
    # le sottoreti: un ponte per sottorete, nel router del VPC
    ip -n vpc link add pub type bridge; ip -n vpc link add priv type bridge
    ip -n vpc addr add "$x.1.1/24" dev pub; ip -n vpc addr add "$x.2.1/24" dev priv
    ip -n vpc link set dev pub up; ip -n vpc link set dev priv up
    cavo web eth0 "$x.1.10/24" vpc p-web -
    cavo natgw eth0 "$x.1.20/24" vpc p-natgw -
    cavo db eth0 "$x.2.10/24" vpc p-db -
    ip -n vpc link set dev p-web master pub; ip -n vpc link set dev p-natgw master pub
    ip -n vpc link set dev p-db master priv
    ip -n web route add default via "$x.1.1"
    ip -n natgw route add default via "$x.1.1"
    ip -n db route add default via "$x.2.1"
    # l'internet gateway, attaccato al VPC
    cavo vpc igw "$x.255.1/30" igw vpc "$x.255.2/30"
    cavo igw inet 100.64.0.2/30 inet igw 100.64.0.1/30
    ip -n igw route add "$x.0.0/16" via "$x.255.1"
    ip -n igw route add default via 100.64.0.1
    ip -n inet route add 198.51.100.0/24 via 100.64.0.2
    ip -n inet addr add 203.0.113.80/32 dev lo
    cavo inet utente 203.0.113.1/24 utente eth0 203.0.113.50/24
    ip -n utente route add default via 203.0.113.1
    # le tabelle di instradamento delle due sottoreti, scelte dalla sorgente
    [[ $gu == *associazione* ]] && tpub=102
    ip -n vpc rule add from "$x.1.0/24" table "$tpub" priority 100
    ip -n vpc rule add from "$x.2.0/24" table "$tpriv" priority 101
    ip -n vpc route add "$x.1.0/24" dev pub table 101; ip -n vpc route add "$x.2.0/24" dev priv table 101
    ip -n vpc route add default via "$x.255.2" table 101
    ip -n vpc route add "$x.1.0/24" dev pub table 102; ip -n vpc route add "$x.2.0/24" dev priv table 102
    if [[ $gu == *rotte* ]]; then ip -n vpc route add default via "$x.255.2" table 102
    else ip -n vpc route add default via "$x.1.20" table 102; fi
    # l'internet gateway traduce uno a uno gli Elastic IP; il NAT gateway fa masquerade
    local eipw=""
    [[ $gu == *eip* ]] || eipw="ip daddr $EIPW dnat to $x.1.10"
    ip netns exec igw nft -f - <<EOF
table ip nat {
    chain prima {
        type nat hook prerouting priority dstnat;
        $eipw
        ip daddr $EIPN dnat to $x.1.20
    }
    chain dopo {
        type nat hook postrouting priority srcnat;
        oifname "inet" ip saddr $x.1.10 snat to $EIPW
        oifname "inet" ip saddr $x.1.20 snat to $EIPN
    }
}
EOF
    [[ $gu == *nat* ]] || ip netns exec natgw nft -f - <<EOF
table ip nat {
    chain dopo {
        type nat hook postrouting priority srcnat;
        ip saddr $x.2.0/24 oifname "eth0" masquerade
    }
}
EOF
    return 0
}

prepara_21_1() {
    _script_servizio20
    pulisci_rete
    variante "Il VPC è 10.$X.0.0/16: sottorete pubblica 10.$X.1.0/24, privata 10.$X.2.0/24." \
        "Elastic IP: $EIPW per web, $EIPN per il NAT gateway." \
        "Problema 2: la rete del guasto si accende con  sudo ./prepara.sh 21 1 --seme $VSEME --guasto" \
        "Previsioni: la loro rete si accende con  sudo ./prepara.sh 21 1 --seme $VSEME --prova"
    case ${PREPARA_OPZ:-} in
        --prova)
            _vpc21
            _servizio20 web 80
            _servizio20 inet 80
            leggimi "Rete delle Previsioni accesa: il VPC con web e db, igw, natgw, internet (inet, utente)." ;;
        --guasto)
            _vpc21 "$GUASTI1"
            _servizio20 web 80
            _alias_lab vpc igw natgw web db
            leggimi "Rete del problema 2 accesa: il VPC del collega." ;;
    esac
}

# I controlli del VPC (problemi 1 e 2): chi esce, con quale indirizzo, chi entra
_controlli_vpc21() {
    local o
    _servizio20 inet 80 2>/dev/null
    o=$(ip netns exec web curl -s -m 3 --noproxy '*' http://203.0.113.80/ 2>/dev/null)
    uguale "web esce su internet con il suo Elastic IP" "ciao da inet, mi parla $EIPW" "$o"
    o=$(ip netns exec db curl -s -m 3 --noproxy '*' http://203.0.113.80/ 2>/dev/null)
    uguale "db esce su internet con l'Elastic IP del NAT gateway" "ciao da inet, mi parla $EIPN" "$o"
    o=$(ip netns exec utente curl -s -m 3 --noproxy '*' "http://$EIPW/" 2>/dev/null)
    vero "l'utente raggiunge web con il suo Elastic IP ($o)" grep -q '^ciao da web, mi parla 203\.0\.113\.50$' <<<"$o"
    prova_non_raggiunge utente "10.$X.2.10" "db, che è privato"
    vero "nessuna istanza ha l'Elastic IP sulle sue interfacce" bash -c "! { ip -n web addr; ip -n natgw addr; } | grep -qE '$EIPW|$EIPN'"
}

p_21_1_1() {
    lancia 1 || return
    local n
    for n in vpc igw natgw web db inet utente; do esiste_ns "$n" || { boccia "il namespace $n esiste" "non c'è"; return; }; done
    ip netns pids web | grep -q . || _servizio20 web 80
    vero "il router del VPC sceglie la tabella dalla sottorete di partenza" \
        bash -c "ip -n vpc rule | grep -q 'from 10\\.$X\\.1\\.0/24' && ip -n vpc rule | grep -q 'from 10\\.$X\\.2\\.0/24'"
    _controlli_vpc21
}

p_21_1_2() {
    local c
    c=$(leggi_risposta cause | tr ',' ' ' | tr -s ' ' '\n' | grep -v '^$' | sort | paste -sd' ' -)
    uguale "le due cause" "$(tr ' ' '\n' <<<"$GUASTI1" | sort | paste -sd' ' -)" "$c"
    uguale "riparata sul posto, non rifatta da capo" si "$(_alias_intatti vpc igw natgw web db)"
    esiste_ns vpc || return
    _controlli_vpc21
}

# ---- Lezione 2: security group e NACL -------------------------------------------------

variante_21_2() {
    variante_21_1
    caso 2; SSHN=$([[ $C == 0 ]] && echo 90 || echo 110)
    local -a g=("ritorno stato" "ritorno sorgente" "ritorno uscita" "sorgente stato" "stato uscita" "sorgente uscita")
    caso 6; GUASTI2=${g[$C]}
}

# Il VPC della lezione 1 con i servizi accesi: web sulle porte 80, 22 e 2222, db sulla
# 5432, il sito di internet sulle 80, 443 e 8080, e un secondo utente, altro
_vpc_servizi21() {
    _vpc21
    nodo altro
    cavo inet lan2 203.0.113.129/25 altro eth0 203.0.113.160/25
    ip -n altro route add default via 203.0.113.129
    local p
    for p in 80 22 2222; do _servizio20 web "$p"; done
    _servizio20 db 5432
    for p in 80 443 8080; do _servizio20 inet "$p"; done
}

_script_vpc21() {
    cat >dati/vpc.sh <<EOF
#!/usr/bin/env bash
# Il VPC della lezione 1, con i servizi accesi (web: 80, 22, 2222; db: 5432; il sito
# 203.0.113.80: 80, 443, 8080) e un secondo utente su internet, altro (203.0.113.160).
# Non è la tua parte: lancialo per primo dal tuo script, con  bash dati/vpc.sh
. "$RADICE/lib/comune.sh"
for f in "$RADICE"/moduli/m[0-9][0-9].sh; do . "\$f"; done
X=$X EIPW=$EIPW EIPN=$EIPN
_vpc_servizi21
EOF
    chmod +x dati/vpc.sh
}

# I security group e la NACL documentati (problemi 0 e 3), con i guasti dati. Un security
# group è una tabella nftables nell'istanza; la NACL della sottorete privata è una catena
# senza stato sul router del VPC.
_filtri21() { # [GUASTI]
    local gu=${1:-} x=10.$X
    local stato="ct state established,related accept" da=$x.1.10 rit="" usc=""
    [[ $gu == *stato* ]] && stato=""
    [[ $gu == *sorgente* ]] && da=$x.1.20
    [[ $gu == *ritorno* ]] || rit="oifname \"priv\" tcp dport 1024-65535 accept"
    [[ $gu == *uscita* ]] || usc="iifname \"priv\" ip daddr $x.1.0/24 tcp dport 1024-65535 accept"
    ip netns exec web nft -f - <<EOF
table inet sg {
    chain entrata {
        type filter hook input priority 0; policy drop;
        $stato
        iif "lo" accept
        tcp dport 80 accept
        ip saddr 203.0.113.50 tcp dport 22 accept
    }
}
EOF
    ip netns exec db nft -f - <<EOF
table inet sg {
    chain entrata {
        type filter hook input priority 0; policy drop;
        ct state established,related accept
        iif "lo" accept
        ip saddr $da tcp dport 5432 accept
    }
}
EOF
    ip netns exec vpc nft -f - <<EOF
table inet nacl {
    chain privata {
        type filter hook forward priority 0; policy accept;
        oifname "priv" ip saddr $x.1.0/24 tcp dport 5432 accept
        $rit
        oifname "priv" drop
        iifname "priv" tcp dport { 80, 443 } accept
        $usc
        iifname "priv" drop
    }
}
EOF
}

prepara_21_2() {
    pulisci_rete
    _script_servizio20
    _script_vpc21
    variante "Il VPC è 10.$X.0.0/16, come nella lezione 1. Elastic IP: $EIPW per web, $EIPN per il NAT gateway." \
        "Problema 2: la NACL da leggere è in dati/nacl.txt." \
        "Previsioni: la loro rete si accende con  sudo ./prepara.sh 21 2 --seme $VSEME --prova" \
        "Problema 3: la rete del guasto si accende con  sudo ./prepara.sh 21 2 --seme $VSEME --guasto"
    _nacl21 >dati/nacl.txt
    case ${PREPARA_OPZ:-} in
        --prova)
            _vpc_servizi21
            _filtri21
            leggimi "Rete delle Previsioni accesa: il VPC con i security group di web e db e la NACL della sottorete privata." ;;
        --guasto)
            _vpc_servizi21
            _filtri21 "$GUASTI2"
            _alias_lab vpc igw natgw web db
            leggimi "Rete del problema 3 accesa: il VPC con i filtri del collega." ;;
    esac
}

# La NACL del problema 2, come la mostra la console di AWS (regole in entrata)
_nacl21() {
    local a=$SSHN
    printf '%-7s %-10s %-11s %-18s %s\n' Regola Protocollo Porte Sorgente Azione
    if [[ $a == 90 ]]; then
        printf '%-7s %-10s %-11s %-18s %s\n' 90 TCP 22 203.0.113.0/26 ALLOW 100 TCP 22 0.0.0.0/0 DENY
    else
        printf '%-7s %-10s %-11s %-18s %s\n' 100 TCP 22 0.0.0.0/0 DENY 110 TCP 22 203.0.113.0/26 ALLOW
    fi
    printf '%-7s %-10s %-11s %-18s %s\n' 120 TCP 80 0.0.0.0/0 ALLOW 130 TCP 1024-65535 0.0.0.0/0 ALLOW \
        '*' Tutti Tutte 0.0.0.0/0 DENY
}

p_21_2_1() {
    lancia 1 || return
    local n
    for n in vpc igw natgw web db inet utente altro; do esiste_ns "$n" || { boccia "il namespace $n esiste" "non c'è"; return; }; done
    vero "la NACL non usa lo stato delle connessioni (nel router del VPC nessuna regola con ct)" \
        bash -c "! ip netns exec vpc nft list ruleset | grep -qw ct"
    _matrice21
}

# _tcp21 NS INDIRIZZO:PORTA: il servizio del kit risponde?
_tcp21() { ip netns exec "$1" curl -s -m 3 --noproxy '*' "http://$2/" 2>/dev/null | grep -q '^ciao da'; }

# Chi deve raggiungere chi (problemi 1 e 3)
_matrice21() {
    local x=10.$X
    vero "utente raggiunge web sulla 80" _tcp21 utente "$EIPW:80"
    vero "altro raggiunge web sulla 80" _tcp21 altro "$EIPW:80"
    vero "utente (l'ufficio) raggiunge web sulla 22" _tcp21 utente "$EIPW:22"
    falso "altro non raggiunge web sulla 22" _tcp21 altro "$EIPW:22"
    falso "nessuno raggiunge web sulla 2222" _tcp21 utente "$EIPW:2222"
    vero "web esce su internet (80)" _tcp21 web 203.0.113.80:80
    vero "web raggiunge db sulla 5432" _tcp21 web "$x.2.10:5432"
    falso "il NAT gateway non raggiunge db sulla 5432" _tcp21 natgw "$x.2.10:5432"
    vero "db esce su internet sulla 443" _tcp21 db 203.0.113.80:443
    falso "db non esce su internet sulla 8080" _tcp21 db 203.0.113.80:8080
}

p_21_2_2() {
    local a=$SSHN
    # l'ufficio (203.0.113.50) e un indirizzo fuori dalla /26 (203.0.113.160)
    if [[ $a == 90 ]]; then
        risposta regola_per_ssh_dall_ufficio 90
        risposta_h esito_ssh_dall_ufficio 410083735735a10e
    else
        risposta regola_per_ssh_dall_ufficio 100
        risposta_h esito_ssh_dall_ufficio 3026a0ca485e5831
    fi
    risposta regola_per_ssh_da_altro 100
    risposta regola_per_la_risposta_di_un_server_web_esterno 130
    risposta_h serve_una_regola_in_uscita_per_le_risposte 97a62ad21d79c01c
}

p_21_2_3() {
    local c
    c=$(leggi_risposta cause | tr ',' ' ' | tr -s ' ' '\n' | grep -v '^$' | sort | paste -sd' ' -)
    uguale "le due cause" "$(tr ' ' '\n' <<<"$GUASTI2" | sort | paste -sd' ' -)" "$c"
    uguale "riparata sul posto, non rifatta da capo" si "$(_alias_intatti vpc igw natgw web db)"
    esiste_ns vpc || return
    _matrice21
}

# ---- Lezione 3: AWS vero, con Terraform ----------------------------------------------

variante_21_3() { ottetto; X=$C; }

prepara_21_3() {
    serve terraform terraform
    serve aws awscli
    variante "Il VPC su AWS è 10.$X.0.0/16: sottorete pubblica 10.$X.1.0/24, privata 10.$X.2.0/24." \
        "Ogni risorsa ha l'etichetta (tag) lab = reti21. La regione è eu-central-1 (Francoforte)." \
        "Il progetto Terraform va nella cartella terraform/ di questa lezione."
    mkdir -p "$L/terraform"
}

# _come_te21 COMANDO...: lancia un comando come l'utente che ha chiamato sudo, con la sua
# cartella: le credenziali della CLI di AWS e il progetto Terraform sono suoi
_come_te21() {
    if [[ -n ${SUDO_USER:-} && $SUDO_USER != root ]]; then sudo -u "$SUDO_USER" -H "$@"; else "$@"; fi
}

# _aws21 COMANDO...: la CLI di AWS nella regione della lezione, in JSON
_aws21() { _come_te21 env AWS_PAGER= "$(command -v aws)" --region eu-central-1 --output json "$@" 2>/dev/null; }

_conto21() { _aws21 sts get-caller-identity --query Account --output text; }

p_21_3_1() {
    command -v aws >/dev/null || { boccia "c'è la CLI di AWS" "rilancia il provisioning: vagrant provision reti --provision-with cloud"; return; }
    local conto b
    conto=$(_conto21)
    [[ -n $conto ]] || { boccia "la CLI di AWS ha delle credenziali" "aws sts get-caller-identity non risponde: configura la CLI (problema 0)"; return; }
    passa "la CLI di AWS risponde, con il conto ${conto:0:4}…"
    b=$(_aws21 budgets describe-budgets --account-id "$conto")
    vero "c'è un budget mensile di al massimo 5 USD" python3 -c '
import json, sys
d = json.loads(sys.argv[1] or "{}")
sys.exit(0 if any(x.get("TimeUnit") == "MONTHLY" and float(x["BudgetLimit"]["Amount"]) <= 5 for x in d.get("Budgets", [])) else 1)' "$b"
    local n no email=no
    while IFS= read -r n; do
        [[ -n $n ]] || continue
        while IFS= read -r no; do
            [[ -n $no ]] || continue
            _aws21 budgets describe-subscribers-for-notification --account-id "$conto" --budget-name "$n" \
                --notification "$no" | grep -q '"SubscriptionType": "EMAIL"' && email=si
        done < <(_aws21 budgets describe-notifications-for-budget --account-id "$conto" --budget-name "$n" |
            python3 -c 'import json, sys; [print(json.dumps(x)) for x in json.load(sys.stdin).get("Notifications", [])]' 2>/dev/null)
    done < <(python3 -c 'import json, sys; [print(x["BudgetName"]) for x in json.loads(sys.argv[1] or "{}").get("Budgets", [])]' "$b" 2>/dev/null)
    uguale "il budget avvisa per email" si "$email"
}

# _stato21: lo stato di Terraform del progetto della lezione, in JSON
_stato21() { _come_te21 terraform -chdir="$L/terraform" show -json 2>/dev/null; }

p_21_3_2() {
    command -v terraform >/dev/null || { boccia "c'è Terraform" "rilancia il provisioning: vagrant provision reti --provision-with cloud"; return; }
    local s x=10.$X
    vero "il progetto Terraform è valido" _come_te21 terraform -chdir="$L/terraform" validate -no-color
    s=$(_stato21)
    [[ -n $s ]] || { boccia "c'è lo stato di Terraform" "lancia terraform apply nella cartella terraform/"; return; }
    python3 - "$s" "$x" <<'PYEOF' | while IFS='|' read -r esito d; do if [[ $esito == ok ]]; then passa "$d"; else boccia "$d" "nello stato di Terraform non è così"; fi; done
import json, sys
s, x = json.loads(sys.argv[1]), sys.argv[2]
risorse = []
def giro(m):
    risorse.extend(m.get("resources", []))
    for c in m.get("child_modules", []): giro(c)
giro(s.get("values", {}).get("root_module", {}))
def di(t): return [r["values"] for r in risorse if r["type"] == t]
def tag(v): return (v.get("tags") or {}).get("lab") == "reti21"
vpc = [v for v in di("aws_vpc") if v.get("cidr_block") == x + ".0.0/16"]
print(("ok" if vpc and tag(vpc[0]) else "no") + "|un VPC " + x + ".0.0/16 con l'etichetta lab = reti21")
sub = {v.get("cidr_block"): v for v in di("aws_subnet")}
pub, priv = sub.get(x + ".1.0/24"), sub.get(x + ".2.0/24")
print(("ok" if pub and priv and tag(pub) and tag(priv) else "no") + "|le due sottoreti " + x + ".1.0/24 e " + x + ".2.0/24")
print(("ok" if pub and not priv.get("map_public_ip_on_launch") else "no") + "|la sottorete privata non dà indirizzi pubblici")
igw = di("aws_internet_gateway")
print(("ok" if igw and vpc and igw[0].get("vpc_id") == vpc[0].get("id") else "no") + "|un internet gateway attaccato al VPC")
rt = di("aws_route_table")
ass = di("aws_route_table_association")
def tabella_di(sn):
    for a in ass:
        if sn and a.get("subnet_id") == sn.get("id"):
            return next((t for t in rt if t.get("id") == a.get("route_table_id")), None)
# le rotte: scritte dentro la tabella, oppure come risorse aws_route a parte
def rotte(t):
    if t is None: return []
    rr = [(r.get("cidr_block"), r.get("gateway_id")) for r in t.get("route", []) or []]
    rr += [(r.get("destination_cidr_block"), r.get("gateway_id")) for r in di("aws_route") if r.get("route_table_id") == t.get("id")]
    return rr
def verso_igw(t):
    return t is not None and ("0.0.0.0/0", igw[0]["id"] if igw else "") in rotte(t)
print(("ok" if verso_igw(tabella_di(pub)) else "no") + "|la sottorete pubblica esce verso l'internet gateway")
tp = tabella_di(priv)
print(("ok" if tp is not None and not any(c == "0.0.0.0/0" for c, g in rotte(tp)) else "no") + "|la sottorete privata ha una sua tabella, senza uscita verso internet")
sg = {v.get("name"): v for v in di("aws_security_group")}
web, db = sg.get("lab-web"), sg.get("lab-db")
# le regole in entrata: dentro il gruppo, oppure come aws_security_group_rule o
# aws_vpc_security_group_ingress_rule a parte. Ogni regola: (da, a, indirizzi, gruppi)
def entrate(v):
    if not v: return []
    e = [(i.get("from_port"), i.get("to_port"), i.get("cidr_blocks") or [], i.get("security_groups") or []) for i in v.get("ingress", []) or []]
    e += [(i.get("from_port"), i.get("to_port"), i.get("cidr_blocks") or [], [i["source_security_group_id"]] if i.get("source_security_group_id") else [])
          for i in di("aws_security_group_rule") if i.get("type") == "ingress" and i.get("security_group_id") == v.get("id")]
    e += [(i.get("from_port"), i.get("to_port"), [i["cidr_ipv4"]] if i.get("cidr_ipv4") else [], [i["referenced_security_group_id"]] if i.get("referenced_security_group_id") else [])
          for i in di("aws_vpc_security_group_ingress_rule") if i.get("security_group_id") == v.get("id")]
    return e
def copre(da, a, porta): return da is not None and a is not None and (da <= porta <= a or (da == -1 and a == -1))
ok_web = web and any(da == 80 and a == 80 and "0.0.0.0/0" in c for da, a, c, g in entrate(web)) \
    and not any(copre(da, a, 22) and "0.0.0.0/0" in c for da, a, c, g in entrate(web))
print(("ok" if ok_web else "no") + "|il security group lab-web apre la 80 a tutti, e la 22 non a tutti")
ok_db = db and web and entrate(db) and all(da == 5432 and a == 5432 and web.get("id") in g and not c for da, a, c, g in entrate(db))
print(("ok" if ok_db else "no") + "|il security group lab-db apre solo la 5432, e solo a chi ha lab-web")
PYEOF
    local id
    id=$(_aws21 ec2 describe-vpcs --filters "Name=tag:lab,Values=reti21" --query 'Vpcs[0].VpcId' --output text)
    vero "su AWS il VPC c'è davvero ($id)" bash -c "[[ '$id' == vpc-* ]]"
}

p_21_3_3() {
    command -v aws >/dev/null || { boccia "c'è la CLI di AWS" "rilancia il provisioning: vagrant provision reti --provision-with cloud"; return; }
    local t n
    for t in "vpcs Vpcs" "subnets Subnets" "internet-gateways InternetGateways" "security-groups SecurityGroups" "route-tables RouteTables"; do
        n=$(_aws21 ec2 "describe-${t%% *}" --filters "Name=tag:lab,Values=reti21" --query "length(${t#* })" --output text)
        uguale "su AWS non resta nessuna risorsa ${t%% *} con lab = reti21" 0 "${n:-?}"
    done
    n=$(_stato21 | python3 -c 'import json, sys
try: print(len(json.load(sys.stdin).get("values", {}).get("root_module", {}).get("resources", [])))
except Exception: print(0)')
    uguale "lo stato di Terraform è vuoto" 0 "$n"
}
