# shellcheck shell=bash
# shellcheck disable=SC2034,SC2154,SC2153  # variabili condivise con prepara.sh e verifica.sh
# Modulo 20 — Reti dei container e Kubernetes. Lezione 1: dai namespace a Docker (la
# rete di Docker rifatta a mano, poi quella vera). Lezione 2: Kubernetes con kind (pod,
# Service, kube-proxy, NodePort). Lezione 3: entrare da fuori (Gateway API) e chiudere
# tutto tranne il necessario (NetworkPolicy). Le lezioni 2 e 3, e il problema 2 della 1,
# girano nella VM «reti-docker»; il problema 1 della lezione 1 anche nella VM «reti».

VIVE_20_1=""
VIVE_20_2=""
VIVE_20_3="3"

AGNHOST=registry.k8s.io/e2e-test-images/agnhost:2.47
# kind e kubectl stanno in /usr/local/bin, che sudo su Rocky toglie dal PATH
[[ :$PATH: == *:/usr/local/bin:* ]] || PATH=$PATH:/usr/local/bin

# ---- Lezione 1: dai namespace a Docker ----------------------------------------------

variante_20_1() {
    ottetto; X=$C
    caso 900; PORTA=$((C + 8100))
}

# Il servizio del kit dentro un «container» fatto a mano: risponde con il suo nome
_servizio20() { # NS PORTA
    ip netns exec "$1" setsid python3 -c '
import http.server, socketserver, sys
class H(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        b = ("ciao da %s, mi parla %s\n" % (sys.argv[1], self.client_address[0])).encode()
        self.send_response(200); self.send_header("Content-Length", str(len(b))); self.end_headers(); self.wfile.write(b)
    def log_message(self, *a): pass
class S(socketserver.ThreadingMixIn, http.server.HTTPServer):
    allow_reuse_address = True
S(("0.0.0.0", int(sys.argv[2])), H).serve_forever()
' "$1" "$2" </dev/null >/dev/null 2>&1 &
    _attendi_porta "$1" "$2"
}

_script_servizio20() {
    cat >dati/servizio.sh <<EOF
#!/usr/bin/env bash
# Il servizio HTTP del kit, da accendere dentro un namespace: risponde con il nome del
# namespace e con l'indirizzo di chi gli parla.   bash dati/servizio.sh NAMESPACE PORTA
. "$RADICE/lib/comune.sh"
for f in "$RADICE"/moduli/m[0-9][0-9].sh; do . "\$f"; done
_servizio20 "\$1" "\$2"
EOF
    chmod +x dati/servizio.sh
}

# Docker c'è? (problema 2: serve la VM reti-docker)
_docker20() { command -v docker >/dev/null && docker info >/dev/null 2>&1; }

prepara_20_1() {
    pulisci_rete
    _script_servizio20
    variante "Problema 1: fuori è 10.$X.20.100, host è 10.$X.20.1; la porta pubblicata è la $PORTA." \
        "Problema 2: il container lab-web pubblica la sua porta 80 sulla porta $PORTA della VM."
    if _docker20; then
        docker rm -f lab-web >/dev/null 2>&1
        docker network rm lab-rete >/dev/null 2>&1
        docker network create --subnet "172.$((X % 12 + 20)).0.0/24" lab-rete >/dev/null
        docker run -d --name lab-web -p "$PORTA:80" docker.io/library/nginx:alpine >/dev/null
        docker network connect lab-rete lab-web
        leggimi "Docker: acceso il container lab-web (nginx), sulla rete bridge e sulla rete lab-rete."
    else
        leggimi "Docker non c'è: il problema 2 si fa nella VM reti-docker (vagrant up reti-docker)."
    fi
}

p_20_1_1() {
    lancia 1 || return
    local n x=10.$X.20 o
    for n in host c1 c2 fuori; do esiste_ns "$n" || { boccia "il namespace $n esiste" "non c'è"; return; }; done
    vero "in host c'è il ponte ponte0 con 172.17.0.1/16" bash -c "ip -n host -d link show dev ponte0 | grep -q bridge && ip -n host addr show dev ponte0 | grep -q 'inet 172\\.17\\.0\\.1/16'"
    prova_raggiunge c1 172.17.0.3 "c2, sul ponte"
    prova_raggiunge c1 "$x.100" "fuori, attraverso host"
    prova_non_raggiunge fuori 172.17.0.2 "c1 direttamente"
    _servizio20 fuori 8000
    o=$(ip netns exec c1 curl -s -m 3 --noproxy '*' "http://$x.100:8000/" 2>/dev/null)
    uguale "fuori vede c1 con l'indirizzo di host" "ciao da fuori, mi parla $x.1" "$o"
    o=$(ip netns exec fuori curl -s -m 3 --noproxy '*' "http://$x.1:$PORTA/" 2>/dev/null)
    vero "la porta $PORTA di host porta al servizio di c1 sulla 80 ($o)" grep -q '^ciao da c1, mi parla ' <<<"$o"
    pulisci_rete
}

# La porta dell'host (lato veth) di un container: il numero dell'interfaccia di fronte
_veth_di20() {
    local i
    i=$(docker exec "$1" cat /sys/class/net/eth0/iflink 2>/dev/null | tr -d '[:space:]')
    ip -o link 2>/dev/null | awk -F': ' -v i="$i" '$1 == i { sub("@.*", "", $2); print $2 }'
}

p_20_1_2() {
    if ! _docker20; then boccia "Docker risponde" "questo problema si fa nella VM reti-docker"; return; fi
    docker inspect lab-web >/dev/null 2>&1 || { boccia "c'è il container lab-web" "rilancia prepara.sh 20 1"; return; }
    risposta rete_dei_container "$(docker network inspect bridge -f '{{(index .IPAM.Config 0).Subnet}}')"
    risposta porta_del_ponte "$(docker network inspect bridge -f '{{(index .IPAM.Config 0).Gateway}}')"
    risposta indirizzo_di_lab_web "$(docker inspect lab-web -f '{{.NetworkSettings.Networks.bridge.IPAddress}}')"
    risposta interfaccia_di_lab_web_sull_host "$(_veth_di20 lab-web)"
    risposta destinazione_riscritta "$(docker inspect lab-web -f '{{.NetworkSettings.Networks.bridge.IPAddress}}'):80"
    risposta interfacce_di_lab_web "$(docker exec lab-web ls /sys/class/net | grep -cvx lo)"
    risposta_h chi_risponde_al_dns_su_lab_rete 20b201aab372f5c7
}

# ---- Kubernetes con kind (lezioni 2 e 3) ----------------------------------------------

# Il cluster «lab» del kit: un nodo di controllo e due nodi di lavoro. Lo crea se non
# c'è, e dà il kubeconfig anche a chi ha lanciato sudo (così kubectl va senza sudo).
_kind20() {
    local k
    for k in docker kind kubectl; do
        command -v "$k" >/dev/null || { echo "Manca $k: questa lezione si fa nella VM reti-docker." >&2; return 1; }
    done
    printf '%s\n' "kind: Cluster" "apiVersion: kind.x-k8s.io/v1alpha4" "nodes:" \
        "- role: control-plane" "- role: worker" "- role: worker" >"$BASE/kind.yaml"
    if ! kind get clusters 2>/dev/null | grep -qx lab; then
        echo "Creo il cluster kind «lab» (un paio di minuti)..." >&2
        kind create cluster --name lab --config "$BASE/kind.yaml" --wait 180s >&2 || return 1
    fi
    kubectl config use-context kind-lab >/dev/null 2>&1
    if [[ -n ${SUDO_USER:-} && $SUDO_USER != root ]]; then
        # con il percorso intero: il sudo di dentro rimette il suo PATH, senza /usr/local/bin
        sudo -u "$SUDO_USER" "$(command -v kind)" export kubeconfig --name lab >/dev/null 2>&1
    fi
    return 0
}

# L'indirizzo di un nodo di kind sulla rete «kind» di Docker; «host» è la VM
_ip_nodo20() { docker inspect -f '{{.NetworkSettings.Networks.kind.IPAddress}}' "$1" 2>/dev/null; }
_ip_host20() {
    docker network inspect kind -f '{{range .IPAM.Config}}{{.Gateway}} {{end}}' 2>/dev/null | tr ' ' '\n' | grep -m1 '\.'
}

# _pronti20 NAMESPACE: aspetta che tutti i pod del namespace siano pronti
_pronti20() { kubectl -n "$1" wait --for=condition=Ready pod --all --timeout=180s >/dev/null 2>&1; }

# _collega20 NAMESPACE POD DESTINAZIONE: il pod apre una connessione TCP (0 se riesce).
# --timeout vale solo per la connessione: se il DNS non risponde, il nome si cerca per quasi un minuto.
_collega20() { timeout 6 kubectl -n "$1" exec "$2" -- /agnhost connect "$3" --timeout=3s >/dev/null 2>&1; }

# _arriva20 NAMESPACE POD DESTINAZIONE...: come _collega20, ma riprova fino a 10 s ogni destinazione.
# Un pod «pronto» non basta: kube-proxy scrive le regole del Service uno o due secondi dopo,
# e fino ad allora l'indirizzo del Service rifiuta la connessione.
_arriva20() {
    local ns=$1 pod=$2 d fine
    shift 2
    for d in "$@"; do
        fine=$((SECONDS + 10))
        until _collega20 "$ns" "$pod" "$d"; do
            ((SECONDS < fine)) || return 1
            sleep 1
        done
    done
}

variante_20_2() {
    ottetto; X=$C
    caso 2
    if [[ $C == 0 ]]; then NODOWEB=lab-worker NODOCLI=lab-worker2; else NODOWEB=lab-worker2 NODOCLI=lab-worker; fi
    caso 2700; NP=$((C + 30000))
    caso 1500; NPAPI=$((C + 31000))
}

# I pod e i Service della lezione 2, nel namespace lab
_lab20() {
    cat <<EOF
apiVersion: v1
kind: Namespace
metadata:
  name: lab
---
apiVersion: v1
kind: Pod
metadata:
  name: client
  namespace: lab
  labels: {app: client}
spec:
  nodeName: $NODOCLI
  containers:
  - name: agnhost
    image: $AGNHOST
    args: ["pause"]
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: web
  namespace: lab
spec:
  replicas: 1
  selector:
    matchLabels: {app: web}
  template:
    metadata:
      labels: {app: web}
    spec:
      nodeName: $NODOWEB
      containers:
      - name: agnhost
        image: $AGNHOST
        args: ["netexec", "--http-port=8080"]
        ports:
        - containerPort: 8080
---
apiVersion: v1
kind: Service
metadata:
  name: web
  namespace: lab
spec:
  selector: {app: web}
  ports:
  - port: 80
    targetPort: 8080
---
apiVersion: v1
kind: Service
metadata:
  name: web-np
  namespace: lab
spec:
  type: NodePort
  selector: {app: web}
  ports:
  - port: 80
    targetPort: 8080
    nodePort: $NP
EOF
}

_casi20() {
    printf '%s\n' "uno: kubectl -n lab exec client -- /agnhost connect web:80 --timeout=3s" \
        "due: curl -s -m 3 http://IP_DI_$NODOCLI:$NP/hostname   (dalla VM, verso il nodo senza web)" \
        "tre: curl -s -m 3 http://IP_DI_$NODOWEB:$NP/hostname   (dalla VM, verso il nodo con web)"
}

prepara_20_2() {
    variante "web sta sul nodo $NODOWEB, client sul nodo $NODOCLI; il NodePort di web-np è $NP." \
        "Problema 2: il NodePort del Service api-np è $NPAPI."
    _casi20 >dati/casi.txt
    _kind20 || return 1
    _lab20 >dati/lab.yaml
    kubectl delete namespace lab --wait=true >/dev/null 2>&1
    kubectl apply -f dati/lab.yaml >/dev/null && _pronti20 lab && _arriva20 lab client web:80
    leggimi "Cluster kind «lab» acceso, con il namespace lab (client, web, i Service web e web-np: dati/lab.yaml)."
}

# filo_syn20 FILE_PCAP: «da=NOME a=NOME porta=P» per ogni SYN, con i nomi al posto degli indirizzi
filo_syn20() {
    local mappa=$1 pcap=$2
    tcpdump -nn -r "$pcap" 2>/dev/null | awk -v m="$mappa" '
        BEGIN { n = split(m, a, " "); for (i = 1; i <= n; i++) { split(a[i], b, "="); nome[b[2]] = b[1] } }
        $2 == "IP" {
            s = $3; d = $5; sub(/\.[0-9]+$/, "", s); p = d; sub(/:$/, "", p); sub(/^.*\./, "", p); sub(/\.[0-9]+:$/, "", d)
            printf "da=%s a=%s porta=%s\n", (s in nome ? nome[s] : s), (d in nome ? nome[d] : d), p
        }'
}

p_20_2_1() {
    local f=$L/previsione.txt pid ipc ipw m visto="" caso n t
    if [[ ! -f $f ]]; then boccia "c'è la previsione" "manca previsione.txt"; return; fi
    _kind20 || { boccia "il cluster kind risponde" "questo problema si fa nella VM reti-docker"; return; }
    _lab20 | kubectl apply -f - >/dev/null && _pronti20 lab
    ipc=$(kubectl -n lab get pod client -o jsonpath='{.status.podIP}')
    ipw=$(kubectl -n lab get pod -l app=web -o jsonpath='{.items[0].status.podIP}')
    m="client=$ipc web=$ipw host=$(_ip_host20)"
    for n in lab-control-plane lab-worker lab-worker2; do m+=" $n=$(_ip_nodo20 $n)"; done
    pid=$(docker inspect -f '{{.State.Pid}}' "$NODOWEB")
    for caso in uno due tre; do
        nsenter -t "$pid" -n tcpdump -Z root -i eth0 -nn -U -w "$BASE/$caso.pcap" \
            "tcp[tcpflags] & (tcp-syn|tcp-ack) == tcp-syn and (dst port 8080 or dst port $NP)" >/dev/null 2>&1 &
        t=$!
        sleep 1.5
        case $caso in
            uno) _collega20 lab client web:80 ;;
            due) curl -s -m 3 --noproxy '*' "http://$(_ip_nodo20 "$NODOCLI"):$NP/hostname" >/dev/null ;;
            tre) curl -s -m 3 --noproxy '*' "http://$(_ip_nodo20 "$NODOWEB"):$NP/hostname" >/dev/null ;;
        esac
        sleep 1
        kill "$t" 2>/dev/null; wait "$t" 2>/dev/null
        visto+=$(filo_syn20 "$m" "$BASE/$caso.pcap" | sed "s/^/$caso /")$'\n'
    done
    confronta_filo "i SYN che arrivano al nodo di web, nei tre casi" "$f" "${visto%$'\n'}"
}

# _fette20 SERVICE JSONPATH: le EndpointSlice di un Service del namespace lab
_fette20() { kubectl -n lab get endpointslices -l "kubernetes.io/service-name=$1" -o jsonpath="$2" 2>/dev/null; }

p_20_2_2() {
    _kind20 || { boccia "il cluster kind risponde" "questo problema si fa nella VM reti-docker"; return; }
    kubectl -n lab delete deployment api --ignore-not-found >/dev/null 2>&1
    kubectl -n lab delete service api api-np --ignore-not-found >/dev/null 2>&1
    lancia 2 || return
    vero "il Deployment api ha due repliche pronte" kubectl -n lab rollout status deployment/api --timeout=120s
    uguale "il Service api ha due indirizzi dietro, sulla porta 8080" "2 8080" \
        "$(_fette20 api '{range .items[*].endpoints[*]}x{"\n"}{end}' | grep -c x) $(_fette20 api '{.items[0].ports[0].port}')"
    vero "client raggiunge api per nome, sulla porta 80" _arriva20 lab client api:80
    vero "e con il nome completo del cluster" _arriva20 lab client api.lab.svc.cluster.local:80
    local i v="" ok=0
    # «pronto» il pod non vuol dire che kube-proxy abbia già scritto le regole del NodePort:
    # si aspetta (fino a 30 s) che risponda cinque volte di fila, poi si conta
    for i in $(seq 1 60); do
        if curl -s -m 2 --noproxy '*' "http://$(_ip_nodo20 lab-worker):$NPAPI/hostname" 2>/dev/null | grep -q '^api-'; then
            ok=$((ok + 1)); ((ok >= 5)) && break
        else
            ok=0; sleep 0.5
        fi
    done
    for i in 1 2 3 4 5 6 7 8 9 10; do
        v+="$(curl -s -m 3 --noproxy '*' "http://$(_ip_nodo20 lab-worker):$NPAPI/hostname" 2>/dev/null)"$'\n'
    done
    vero "dalla VM, il NodePort $NPAPI porta alle due repliche di api" \
        bash -c "[[ \$(grep -c '^api-' <<<\"\$1\") == 10 && \$(grep '^api-' <<<\"\$1\" | sort -u | wc -l) == 2 ]]" _ "$v"
}

# ---- Lezione 3: entrare da fuori e chiudere --------------------------------------------

variante_20_3() {
    ottetto; X=$C
    local -a pe=(80 8080) w=(5 10 20 25)
    caso 2; PASCOLTO=${pe[$C]}
    caso 4; PESO=${w[$C]}
    local -a g=("dns etichetta" "dns porta" "dns uscita" "etichetta porta" "etichetta uscita" "porta uscita")
    caso 6; GUASTI3=${g[$C]}
}

# Le risorse della Gateway API del problema 1 (da leggere, non da applicare)
_gateway20() {
    cat <<EOF
apiVersion: gateway.networking.k8s.io/v1
kind: GatewayClass
metadata:
  name: lab
spec:
  controllerName: example.net/gateway-controller
---
apiVersion: gateway.networking.k8s.io/v1
kind: Gateway
metadata:
  name: ingresso
  namespace: negozio
spec:
  gatewayClassName: lab
  listeners:
  - name: http
    protocol: HTTP
    port: $PASCOLTO
    hostname: "*.lab"
    allowedRoutes:
      namespaces:
        from: Same
---
apiVersion: gateway.networking.k8s.io/v1
kind: HTTPRoute
metadata:
  name: vetrina
  namespace: negozio
spec:
  parentRefs:
  - name: ingresso
  hostnames: ["negozio.lab"]
  rules:
  - matches:
    - path: {type: PathPrefix, value: /api}
    backendRefs:
    - {name: api, port: 8080, weight: $((100 - PESO))}
    - {name: api-nuova, port: 8080, weight: $PESO}
  - matches:
    - path: {type: PathPrefix, value: /}
    backendRefs:
    - {name: front, port: 8080}
---
apiVersion: gateway.networking.k8s.io/v1
kind: HTTPRoute
metadata:
  name: retrobottega
  namespace: negozio
spec:
  parentRefs:
  - name: ingresso
  hostnames: ["admin.lab"]
  rules:
  - matches:
    - headers:
      - {name: X-Ruolo, value: amministratore}
    backendRefs:
    - {name: admin, port: 9000}
EOF
}

# L'applicazione a tre strati della lezione 3: front, api e db nel namespace lab3,
# e un client nel namespace fuori
_app20() {
    local n p
    printf '%s\n' "apiVersion: v1" "kind: Namespace" "metadata:" "  name: lab3" "---" \
        "apiVersion: v1" "kind: Namespace" "metadata:" "  name: fuori" "---" \
        "apiVersion: v1" "kind: Pod" "metadata:" "  name: client" "  namespace: fuori" \
        "spec:" "  containers:" "  - name: agnhost" "    image: $AGNHOST" "    args: [\"pause\"]"
    for n in front:8080 api:8080 db:5432; do
        p=${n#*:} n=${n%%:*}
        cat <<EOF
---
apiVersion: v1
kind: Pod
metadata:
  name: $n
  namespace: lab3
  labels: {app: $n}
spec:
  containers:
  - name: agnhost
    image: $AGNHOST
    args: ["netexec", "--http-port=$p"]
---
apiVersion: v1
kind: Service
metadata:
  name: $n
  namespace: lab3
spec:
  selector: {app: $n}
  ports:
  - port: $p
EOF
    done
}

# Le NetworkPolicy documentate (problemi 0 e 3), con i guasti dati
_politiche20() { # [GUASTI]
    local gu=${1:-} et=front pdb=5432
    [[ $gu == *etichetta* ]] && et=frontend
    [[ $gu == *porta* ]] && pdb=5433
    cat <<EOF
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: {name: niente, namespace: lab3}
spec:
  podSelector: {}
  policyTypes: [Ingress, Egress]
EOF
    [[ $gu == *dns* ]] || cat <<EOF
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: {name: dns, namespace: lab3}
spec:
  podSelector: {}
  policyTypes: [Egress]
  egress:
  - to:
    - namespaceSelector: {matchLabels: {kubernetes.io/metadata.name: kube-system}}
      podSelector: {matchLabels: {k8s-app: kube-dns}}
    ports:
    - {protocol: UDP, port: 53}
    - {protocol: TCP, port: 53}
EOF
    cat <<EOF
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: {name: front, namespace: lab3}
spec:
  podSelector: {matchLabels: {app: front}}
  policyTypes: [Ingress, Egress]
  ingress:
  - from:
    - namespaceSelector: {}
    ports:
    - {protocol: TCP, port: 8080}
  egress:
  - to:
    - podSelector: {matchLabels: {app: api}}
    ports:
    - {protocol: TCP, port: 8080}
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: {name: api, namespace: lab3}
spec:
  podSelector: {matchLabels: {app: api}}
  policyTypes: [Ingress, Egress]
  ingress:
  - from:
    - podSelector: {matchLabels: {app: $et}}
    ports:
    - {protocol: TCP, port: 8080}
EOF
    [[ $gu == *uscita* ]] || cat <<EOF
  egress:
  - to:
    - podSelector: {matchLabels: {app: db}}
    ports:
    - {protocol: TCP, port: 5432}
EOF
    cat <<EOF
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: {name: db, namespace: lab3}
spec:
  podSelector: {matchLabels: {app: db}}
  policyTypes: [Ingress]
  ingress:
  - from:
    - podSelector: {matchLabels: {app: api}}
    ports:
    - {protocol: TCP, port: $pdb}
EOF
}

prepara_20_3() {
    variante "Problema 1: le risorse della Gateway API sono in dati/gateway.yaml." \
        "Problema 0: le politiche documentate si applicano con  kubectl apply -f dati/politiche.yaml" \
        "Problema 3: la rete del guasto si accende con  sudo ./prepara.sh 20 3 --seme $VSEME --guasto"
    _gateway20 >dati/gateway.yaml
    _kind20 || return 1
    _app20 >dati/app.yaml
    _politiche20 >dati/politiche.yaml
    kubectl delete namespace lab3 fuori --wait=true >/dev/null 2>&1
    kubectl apply -f dati/app.yaml >/dev/null && _pronti20 lab3 && _pronti20 fuori && _aperta20
    if [[ ${PREPARA_OPZ:-} == --guasto ]]; then
        _politiche20 "$GUASTI3" | kubectl apply -f - >/dev/null
        kubectl -n lab3 annotate networkpolicy --all "lab-seme=$VSEME" --overwrite >/dev/null
        leggimi "Namespace lab3 con front, api, db e le NetworkPolicy del collega; il client è nel namespace fuori."
    else
        leggimi "Namespace lab3 con front, api e db, senza NetworkPolicy; il client è nel namespace fuori (dati/app.yaml)."
    fi
}

p_20_3_1() {
    risposta porta_di_ascolto "$PASCOLTO"
    risposta_h servizio_per_api_ordini 14c2529eb4498c5d
    risposta percentuale_ad_api_nuova "$PESO"
    risposta_h servizio_per_la_radice 2d8d693177ac4489
    risposta_h servizio_per_admin_con_l_intestazione 8c6976e5b5410415
    risposta_h servizio_per_admin_senza_l_intestazione b8ce01f96d7a3abb
    risposta_h chi_dice_quale_programma_fa_il_gateway 80f7439426666f45
}

# L'applicazione senza politiche risponde tutta: solo da qui un «non raggiunge» vuol dire «bloccato»
_aperta20() { _arriva20 fuori client front.lab3:8080 api.lab3:8080 db.lab3:5432; }

# La matrice dei collegamenti: chi deve raggiungere chi, e chi no (problemi 2 e 3)
_matrice20() {
    vero "client (fuori) raggiunge front sulla 8080" _arriva20 fuori client front.lab3:8080
    falso "client (fuori) non raggiunge api" _collega20 fuori client api.lab3:8080
    falso "client (fuori) non raggiunge db" _collega20 fuori client db.lab3:5432
    vero "front raggiunge api sulla 8080 (con il nome: serve il DNS)" _arriva20 lab3 front api:8080
    falso "front non raggiunge db" _collega20 lab3 front db:5432
    vero "api raggiunge db sulla 5432" _arriva20 lab3 api db:5432
    falso "db non raggiunge api" _collega20 lab3 db api:8080
    falso "api non raggiunge front" _collega20 lab3 api front:8080
    # front accetta da tutti: se db ci arriva, è la sua uscita a essere aperta
    falso "db non raggiunge front" _collega20 lab3 db front:8080
}

p_20_3_2() {
    _kind20 || { boccia "il cluster kind risponde" "questo problema si fa nella VM reti-docker"; return; }
    _app20 | kubectl apply -f - >/dev/null && _pronti20 lab3 && _pronti20 fuori
    kubectl -n lab3 delete networkpolicy --all >/dev/null 2>&1
    if ! _aperta20; then boccia "senza politiche, client raggiunge front, api e db" "l'applicazione di lab3 non risponde: rilancia prepara.sh 20 3"; return; fi
    lancia 2 || return
    sleep 3
    _matrice20
}

p_20_3_3() {
    local c
    c=$(leggi_risposta cause | tr ',' ' ' | tr -s ' ' '\n' | grep -v '^$' | sort | paste -sd' ' -)
    uguale "le due cause" "$GUASTI3" "$c"
    _kind20 || return
    vero "riparata sul posto: le politiche sono quelle del kit, corrette" \
        bash -c "[[ \$(kubectl -n lab3 get networkpolicy -o jsonpath='{range .items[*]}{.metadata.annotations.lab-seme}{\"\\n\"}{end}' | grep -c '^$VSEME\$') -ge 4 ]]"
    _matrice20
}
