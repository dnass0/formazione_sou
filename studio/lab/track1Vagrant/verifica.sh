#!/usr/bin/env bash
# Correttore del lab track1Vagrant. Gira sul Mac, dove girano Vagrant e VirtualBox,
# e guarda le macchine dall'esterno, come chi riceve il progetto: stato, rete,
# pagine, servizi. Non contiene soluzioni: solo controlli.
#
#   ./verifica.sh 01        i problemi della lezione 01 (tranne quelli lunghi)
#   ./verifica.sh 01 4      solo il problema 4
#   ./verifica.sh stato     quali macchine del lab sono accese
#
# Il progetto si cerca in palestra/lNN. Per le lezioni 02 e 05 può stare altrove:
#   PROGETTO=~/percorso ./verifica.sh 05
# OSSERVA=300 allunga l'osservazione del ping pong (secondi, 200 di base).
#
# Scritto per il bash 3.2 di macOS: niente mapfile, niente array associativi.
set -u

RADICE=$(cd "$(dirname "$0")" && pwd)
PALESTRA=${PALESTRA:-$RADICE/palestra}
OSSERVA=${OSSERVA:-200}
# Problemi lunghi o che distruggono/riavviano macchine: solo se chiesti per nome.
A_RICHIESTA=" 01_4 02_2 03_3 05_2 "
PASSATE=0
FALLITE=0
N=
L=
M=
COPIA=

BASE=$(mktemp -d "${TMPDIR:-/tmp}/verifica.XXXXXX")

pulisci() {
    if [[ -n $COPIA && -d $COPIA ]]; then
        printf '  ...   distruggo la copia del collaudo\n'
        (cd "$COPIA" && vagrant destroy -f >/dev/null 2>&1)
        rm -rf "$COPIA"
    fi
    rm -f "$PALESTRA"/l01/.prova-condivisa
    rm -rf "$BASE"
}
trap pulisci EXIT
trap 'exit 130' INT TERM

# ---- Strumenti di prova ----------------------------------------------------

passa() { PASSATE=$((PASSATE + 1)); printf '  ok    %s\n' "$1"; }
boccia() {
    FALLITE=$((FALLITE + 1))
    printf '  NO    %s\n' "$1"
    shift
    local r
    for r in "$@"; do printf '%s\n' "$r" | sed 's/^/        /'; done
}
nota() { printf '  ...   %s\n' "$1"; }

# uguale DESCRIZIONE ATTESO OTTENUTO
uguale() {
    if [[ $3 == "$2" ]]; then
        passa "$1"
    else
        boccia "$1" "atteso:   ${2:-(niente)}" "ottenuto: ${3:-(niente)}"
    fi
}

# con_limite SECONDI COMANDO...: come timeout di Linux, che macOS non ha
con_limite() {
    local s=$1 pid guardia rc
    shift
    "$@" &
    pid=$!
    (sleep "$s" && kill "$pid" 2>/dev/null) &
    guardia=$!
    wait "$pid"
    rc=$?
    kill "$guardia" 2>/dev/null
    wait "$guardia" 2>/dev/null
    return $rc
}

# ---- Strumenti per Vagrant ----------------------------------------------------

# Nomi delle macchine descritte dal Vagrantfile della cartella corrente.
macchine() { vagrant status --machine-readable 2>/dev/null | awk -F, '$3 == "state" {print $2}'; }

# stato NOME: running, poweroff, not_created...
stato() { vagrant status "$1" --machine-readable 2>/dev/null | awk -F, '$3 == "state" {print $4; exit}'; }

# dentro NOME COMANDO: lancia un comando nella macchina, come utente vagrant.
dentro() {
    local m=$1 rc
    shift
    vagrant ssh "$m" -c "$*" </dev/null >"$BASE/ssh.out" 2>/dev/null
    rc=$?
    tr -d '\r' <"$BASE/ssh.out"
    return $rc
}

c_e_vagrantfile() {
    if [[ ! -f Vagrantfile ]]; then
        boccia "c'è il Vagrantfile" "manca $(pwd)/Vagrantfile"
        return 1
    fi
    if vagrant validate >"$BASE/val" 2>&1; then
        passa "vagrant validate"
    else
        boccia "vagrant validate" "$(tail -n 8 "$BASE/val")"
        return 1
    fi
}

# unica: il Vagrantfile descrive una sola macchina; il nome finisce in M.
unica() {
    local tutte n
    tutte=$(macchine)
    n=$(printf '%s\n' "$tutte" | grep -c .)
    if ((n != 1)); then
        boccia "il Vagrantfile descrive una sola macchina" "ne descrive $n: $(echo $tutte)"
        return 1
    fi
    M=$tutte
}

accesa() {
    local s
    s=$(stato "$1")
    if [[ $s == running ]]; then
        passa "la macchina $1 è accesa"
    else
        boccia "la macchina $1 è accesa" "stato: ${s:-sconosciuto} (vagrant up $1)"
        return 1
    fi
}

ha_indirizzo() {
    if dentro "$1" 'ip -4 -o addr' | grep -q "inet $2/"; then
        passa "$1 ha l'indirizzo $2"
    else
        boccia "$1 ha l'indirizzo $2" "non compare in «ip -4 addr» della macchina"
    fi
}

# pagina URL PAROLA: l'indirizzo risponde e la pagina contiene la parola
pagina() {
    if curl -fsS --max-time 5 "$1" >"$BASE/pag" 2>"$BASE/pagerr"; then
        if grep -q -- "$2" "$BASE/pag"; then
            passa "$1 risponde e contiene «$2»"
        else
            boccia "$1 risponde e contiene «$2»" "risponde, ma la pagina non contiene «$2»"
        fi
    else
        boccia "$1 risponde e contiene «$2»" "$(cat "$BASE/pagerr")"
    fi
}

# risponde IP: c'è un server eco sulla porta 8080 di quell'indirizzo?
risponde() {
    curl -fsS --max-time 2 "http://$1:8080/" 2>/dev/null | grep -q '"host"'
}

# aspetta_eco IP SECONDI: aspetta che il server eco risponda
aspetta_eco() {
    local i=0
    while ((i < $2)); do
        risponde "$1" && return 0
        sleep 2
        i=$((i + 2))
    done
    return 1
}

eco_si() {
    if aspetta_eco "$1" "${2:-10}"; then
        passa "http://$1:8080/ risponde come un server eco"
    else
        boccia "http://$1:8080/ risponde come un server eco" "nessuna risposta, o non è un echo-server"
    fi
}

eco_no() {
    if risponde "$1"; then
        boccia "http://$1:8080/ non risponde" "invece risponde"
    else
        passa "http://$1:8080/ non risponde"
    fi
}

docker_pronto() {
    uguale "$1: vagrant usa docker senza sudo" si "$(dentro "$1" 'docker info >/dev/null 2>&1 && echo si || echo no')"
    uguale "$1: il servizio docker è attivo" active "$(dentro "$1" 'systemctl is-active docker')"
    uguale "$1: il servizio docker è abilitato" enabled "$(dentro "$1" 'systemctl is-enabled docker')"
}

# riga N: lancia pN.sh dal Mac (una sola riga di comando)
riga() {
    local f=p$1.sh righe
    if [[ ! -f $f ]]; then
        boccia "$f esiste" "manca $(pwd)/$f"
        return 1
    fi
    righe=$(grep -cvE '^[[:space:]]*(#|$)' "$f")
    if ((righe != 1)); then
        boccia "$f contiene una sola riga di comando" "ne contiene $righe"
        return 1
    fi
    con_limite 180 bash "$f" </dev/null >"$BASE/out" 2>"$BASE/err"
    RC=$?
    return 0
}

# ---- Collaudo: il progetto copiato in una cartella nuova e acceso da zero ----

collaudo() {
    local m accese= f t0
    for m in $(macchine); do
        [[ $(stato "$m") == running ]] && accese="$accese $m"
    done
    if [[ -n $accese ]]; then
        boccia "le tue macchine sono spente" "accese:$accese. Spegnile con vagrant halt: la copia userebbe gli stessi indirizzi e le stesse porte"
        return 1
    fi
    COPIA=$(mktemp -d "${TMPDIR:-/tmp}/collaudo.XXXXXX")
    if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
        git ls-files -co --exclude-standard >"$BASE/elenco"
        nota "il progetto è in git: copio solo i file che git conosce"
    else
        find . -type f | sed 's|^\./||' >"$BASE/elenco"
    fi
    # .vagrant/ mai: conterrebbe gli identificativi delle TUE macchine
    grep -Ev '(^|/)\.(vagrant|git)(/|$)' "$BASE/elenco" >"$BASE/elenco2"
    while IFS= read -r f; do
        mkdir -p "$COPIA/$(dirname "$f")"
        cp -p "$f" "$COPIA/$f"
    done <"$BASE/elenco2"
    nota "copiati $(grep -c . "$BASE/elenco2") file in $COPIA"
    cd "$COPIA" || return 1
    nota "vagrant up da zero: qualche minuto"
    t0=$(date +%s)
    if vagrant up </dev/null >"$BASE/up" 2>&1; then
        passa "vagrant up da zero, senza intervento ($(($(date +%s) - t0)) s)"
    else
        boccia "vagrant up da zero, senza intervento" "$(tail -n 15 "$BASE/up")"
        return 1
    fi
}

fine_collaudo() {
    cd "$L" || return
    if [[ -n $COPIA && -d $COPIA ]]; then
        nota "distruggo la copia"
        (cd "$COPIA" && vagrant destroy -f >/dev/null 2>&1)
        rm -rf "$COPIA"
    fi
    COPIA=
}

# ---- Lezione 01 -------------------------------------------------------------

p_01_1() {
    c_e_vagrantfile && unica && accesa "$M" || return
    uguale "hostname della macchina" palestra "$(dentro "$M" hostname)"
}

p_01_2() {
    local tok
    c_e_vagrantfile && unica && accesa "$M" || return
    ha_indirizzo "$M" 192.168.56.10
    if ping -c 1 -t 3 192.168.56.10 >/dev/null 2>&1; then
        passa "il Mac raggiunge 192.168.56.10 con ping"
    else
        boccia "il Mac raggiunge 192.168.56.10 con ping" "nessuna risposta"
    fi
    tok="prova-$RANDOM-$$"
    echo "$tok" >.prova-condivisa
    sleep 1
    uguale "un file creato adesso sul Mac si legge in /vagrant" "$tok" "$(dentro "$M" 'cat /vagrant/.prova-condivisa 2>/dev/null')"
    rm -f .prova-condivisa
}

pagine_01() {
    pagina http://192.168.56.10/ palestra
    pagina http://localhost:8080/ palestra
}

p_01_3() {
    local i
    c_e_vagrantfile && unica && accesa "$M" || return
    if grep -Eq '^[^#]*vm\.provision' Vagrantfile; then
        passa "il Vagrantfile ha un provisioner"
    else
        boccia "il Vagrantfile ha un provisioner" "non trovo config.vm.provision"
    fi
    pagine_01
    nota "rilancio il provisioner due volte"
    for i in 1 2; do
        if vagrant provision "$M" </dev/null >"$BASE/prov" 2>&1; then
            passa "vagrant provision, volta $i, senza errori"
        else
            boccia "vagrant provision, volta $i, senza errori" "$(tail -n 10 "$BASE/prov")"
        fi
    done
    pagine_01
}

p_01_4() {
    c_e_vagrantfile && unica || return
    nota "distruggo e ricreo la macchina $M: qualche minuto"
    vagrant destroy -f "$M" >/dev/null 2>&1
    if vagrant up "$M" </dev/null >"$BASE/up" 2>&1; then
        passa "vagrant up da zero"
    else
        boccia "vagrant up da zero" "$(tail -n 15 "$BASE/up")"
        return
    fi
    p_01_1
    p_01_2
    pagine_01
    nota "riavvio con vagrant reload"
    if vagrant reload "$M" </dev/null >"$BASE/up" 2>&1; then
        passa "vagrant reload"
    else
        boccia "vagrant reload" "$(tail -n 15 "$BASE/up")"
        return
    fi
    uguale "hostname dopo il riavvio" palestra "$(dentro "$M" hostname)"
    pagine_01
}

# ---- Lezione 02 ---------------------------------------------------------------

controlli_progetto() {
    local f
    if [[ -f README.md ]]; then passa "c'è README.md"; else boccia "c'è README.md" "manca $(pwd)/README.md"; fi
    PROVA=$(sed -n 's/^Prova:[[:space:]]*//p' README.md 2>/dev/null | head -n 1)
    if [[ -n $PROVA ]]; then
        passa "README.md ha la riga «Prova:»"
    else
        boccia "README.md ha la riga «Prova:»" "manca una riga che comincia con «Prova:»"
    fi
    f=$(grep -rIl --exclude-dir=.vagrant --exclude-dir=.git '/Users/' . 2>/dev/null)
    if [[ -z $f ]]; then
        passa "nessun percorso del tuo Mac (/Users/...) nei file"
    else
        boccia "nessun percorso del tuo Mac (/Users/...) nei file" "$f"
    fi
    if grep -nE '^[^#]*\.\./' Vagrantfile >"$BASE/fuori"; then
        boccia "il Vagrantfile non prende file da fuori della cartella" "$(cat "$BASE/fuori")"
    else
        passa "il Vagrantfile non prende file da fuori della cartella"
    fi
}

esegui_prova() {
    [[ -n ${PROVA:-} ]] || return
    nota "Prova: $PROVA"
    if con_limite 60 bash -c "$PROVA" </dev/null >"$BASE/prova" 2>&1; then
        passa "il comando di prova esce con 0"
    else
        boccia "il comando di prova esce con 0" "$(tail -n 10 "$BASE/prova")"
    fi
}

p_02_1() {
    local m
    c_e_vagrantfile || return
    controlli_progetto
    for m in $(macchine); do accesa "$m" || return; done
    esegui_prova
}

p_02_2() {
    c_e_vagrantfile || return
    controlli_progetto
    collaudo && esegui_prova
    fine_collaudo
}

# ---- Lezione 03 -----------------------------------------------------------------

p_03_1() {
    c_e_vagrantfile && unica && accesa "$M" || return
    uguale "hostname della macchina" docker1 "$(dentro "$M" hostname)"
    ha_indirizzo "$M" 192.168.56.20
    docker_pronto "$M"
}

eco_03() {
    local img
    img=$(dentro "$M" "docker inspect -f '{{.Config.Image}} {{.State.Running}}' eco 2>/dev/null")
    case $img in
        "ealen/echo-server true" | "ealen/echo-server:"*" true" | "docker.io/ealen/echo-server"*" true")
            passa "il container eco è acceso, dall'immagine ealen/echo-server" ;;
        *) boccia "il container eco è acceso, dall'immagine ealen/echo-server" "docker inspect dice: ${img:-(nessun container eco)}" ;;
    esac
    eco_si 192.168.56.20 "${1:-6}"
}

p_03_2() {
    c_e_vagrantfile && unica && accesa "$M" || return
    eco_03
}

p_03_3() {
    c_e_vagrantfile && unica && accesa "$M" || return
    nota "riavvio la macchina con vagrant reload"
    if vagrant reload "$M" </dev/null >"$BASE/up" 2>&1; then
        passa "vagrant reload"
    else
        boccia "vagrant reload" "$(tail -n 15 "$BASE/up")"
        return
    fi
    eco_03 30
}

# ---- Lezione 04 ---------------------------------------------------------------

due_nodi() {
    c_e_vagrantfile || return
    accesa node1 && accesa node2
}

togli_eco() {
    nota "rimuovo ogni container eco dai due nodi"
    dentro node1 'docker rm -f eco >/dev/null 2>&1; true' >/dev/null
    dentro node2 'docker rm -f eco >/dev/null 2>&1; true' >/dev/null
}

p_04_1() {
    local a b ip
    due_nodi || return
    for a in node1 node2; do
        uguale "hostname di $a" "$a" "$(dentro "$a" hostname)"
    done
    ha_indirizzo node1 192.168.56.11
    ha_indirizzo node2 192.168.56.12
    docker_pronto node1
    docker_pronto node2
    for a in node1 node2; do
        if [[ $a == node1 ]]; then b=node2 ip=192.168.56.12; else b=node1 ip=192.168.56.11; fi
        uguale "da $a, il nome $b vale $ip" "$ip" "$(dentro "$a" "getent hosts $b | awk '{print \$1; exit}'")"
        uguale "da $a, ping $b" si "$(dentro "$a" "ping -c 1 -W 2 $b >/dev/null 2>&1 && echo si || echo no")"
    done
}

esito_riga() {
    if ((RC == 0)); then
        passa "p$1.sh esce con 0"
    else
        boccia "p$1.sh esce con 0" "codice $RC" "--- stderr ---" "$(tail -n 8 "$BASE/err")"
    fi
}

p_04_2() {
    due_nodi || return
    togli_eco
    riga 2 || return
    esito_riga 2
    eco_si 192.168.56.12 10
    eco_no 192.168.56.11
}

p_04_3() {
    due_nodi || return
    togli_eco
    riga 2 || return
    if ! aspetta_eco 192.168.56.12 10; then
        boccia "p2.sh accende l'eco su node2" "serve un p2.sh che passa: ../../verifica.sh 04 2"
        return
    fi
    riga 3 || return
    esito_riga 3
    eco_si 192.168.56.11 10
    eco_no 192.168.56.12
    uguale "su node2 non resta nessun container eco" "" "$(dentro node2 'docker ps -aq --filter name=^eco$')"
}

# ---- Lezione 05 ---------------------------------------------------------------

# partita [ATTESA]: osserva i due nodi per OSSERVA secondi
partita() {
    local attesa=${1:-0} t0 t a b c d prec= ultimo=-1 cambi=0 doppi=0 buco=-1 buco_max=0 intervalli= x fuori= col=0 n1 n2
    if ((attesa > 0)); then
        nota "aspetto la prima risposta (al massimo $attesa s)"
        t0=$(date +%s)
        until risponde 192.168.56.11 || risponde 192.168.56.12; do
            if (($(date +%s) - t0 >= attesa)); then
                boccia "la partita comincia da sola entro $attesa s" "nessuno dei due nodi risponde sulla porta 8080"
                return 1
            fi
            sleep 3
        done
        passa "la partita comincia da sola ($(($(date +%s) - t0)) s dopo vagrant up)"
    fi
    nota "osservo per $OSSERVA s, un segno ogni 2 s: 1 = node1, 2 = node2, . = nessuno, X = tutti e due"
    t0=$(date +%s)
    printf '        %4s  ' 0
    while :; do
        t=$(($(date +%s) - t0))
        ((t >= OSSERVA)) && break
        a=0 b=0
        risponde 192.168.56.11 && a=1
        risponde 192.168.56.12 && b=1
        if ((a && b)); then
            c=X doppi=$((doppi + 1))
        elif ((a)); then
            c=1
        elif ((b)); then
            c=2
        else
            c=.
        fi
        if [[ $c == . ]]; then
            ((buco < 0)) && buco=$t
        elif ((buco >= 0)); then
            d=$((t - buco))
            ((d > buco_max)) && buco_max=$d
            buco=-1
        fi
        if [[ $c == 1 || $c == 2 ]]; then
            if [[ -n $prec && $c != "$prec" ]]; then
                cambi=$((cambi + 1))
                ((ultimo >= 0)) && intervalli="$intervalli $((t - ultimo))"
                ultimo=$t
            fi
            prec=$c
        fi
        printf '%s' "$c"
        col=$((col + 1))
        if ((col == 30)); then
            col=0
            printf '\n        %4s  ' "$(($(date +%s) - t0))"
        fi
        sleep 2
    done
    printf '\n'
    if ((buco >= 0)); then
        d=$((t - buco))
        ((d > buco_max)) && buco_max=$d
    fi

    if ((doppi == 0)); then
        passa "mai due container insieme"
    else
        boccia "mai due container insieme" "tutti e due i nodi hanno risposto in $doppi controlli (X)"
    fi
    if ((cambi >= 2)); then
        passa "il container cambia nodo ($cambi passaggi)"
    else
        boccia "il container cambia nodo almeno due volte in $OSSERVA s" "passaggi visti: $cambi"
    fi
    if [[ -n $intervalli ]]; then
        for x in $intervalli; do
            ((x < 50 || x > 70)) && fuori="$fuori $x"
        done
        if [[ -z $fuori ]]; then
            passa "ogni passaggio dopo circa 60 s (misurati:$intervalli)"
        else
            boccia "ogni passaggio dopo circa 60 s (50-70)" "misurati:$intervalli"
        fi
    fi
    if ((buco_max <= 10)); then
        passa "il buco più lungo senza risposta è di pochi secondi ($buco_max s)"
    else
        boccia "il buco più lungo senza risposta è di pochi secondi (al massimo 10)" "$buco_max s"
    fi

    # Controllo dall'interno, sui due nodi insieme, con docker ps
    (dentro node1 'docker ps -q --filter ancestor=ealen/echo-server | wc -l' | tr -dc '0-9' >"$BASE/n1") &
    (vagrant ssh node2 -c 'docker ps -q --filter ancestor=ealen/echo-server | wc -l' </dev/null 2>/dev/null | tr -dc '0-9' >"$BASE/n2") &
    wait
    n1=$(cat "$BASE/n1")
    n2=$(cat "$BASE/n2")
    if ((${n1:-0} + ${n2:-0} <= 1)); then
        passa "docker ps: al massimo un container echo-server acceso (node1: ${n1:-?}, node2: ${n2:-?})"
    else
        boccia "docker ps: al massimo un container echo-server acceso" "node1: $n1, node2: $n2"
    fi
}

p_05_1() {
    c_e_vagrantfile || return
    if [[ -f README.md ]]; then passa "c'è README.md"; else boccia "c'è README.md" "manca $(pwd)/README.md"; fi
    accesa node1 && accesa node2 || return
    partita
}

p_05_2() {
    c_e_vagrantfile || return
    collaudo && partita 120
    fine_collaudo
}

# ---- Programma principale ---------------------------------------------------------

uso() {
    echo "Uso: $0 NN [PROBLEMA] | stato" >&2
    exit 2
}

n=${1:-}
[[ -n $n ]] || uso

if ! command -v vagrant >/dev/null; then
    echo "Manca vagrant: vedi «Preparare il Mac» in 00-percorso.md" >&2
    exit 2
fi

if [[ $n == stato ]]; then
    for d in "$PALESTRA"/l* ${PROGETTO:+"$PROGETTO"}; do
        [[ -f $d/Vagrantfile ]] || continue
        printf '%s\n' "$d"
        (cd "$d" && vagrant status --machine-readable 2>/dev/null | awk -F, '$3 == "state" {printf "    %-12s %s\n", $2, $4}')
    done
    printf '\nVM accese in VirtualBox:\n'
    VBoxManage list runningvms | sed 's/^/    /'
    exit 0
fi

case $n in
    01 | 03 | 04) L=$PALESTRA/l$n ;;
    02 | 05) L=${PROGETTO:-$PALESTRA/l$n} ;;
    *) uso ;;
esac
N=$n
if [[ ! -d $L ]]; then
    echo "Manca $L: lancia prima ./prepara.sh $n" >&2
    exit 2
fi
L=$(cd "$L" && pwd)

PROVE=$(declare -F | awk '{print $3}' | grep "^p_${n}_" | sort -t_ -k3,3n)
if [[ -n ${2:-} ]]; then
    if ! declare -F "p_${n}_$2" >/dev/null; then
        echo "Il problema $2 della lezione $n si controlla a mano, con Claude: vedi la lezione." >&2
        exit 2
    fi
    PROVE=p_${n}_$2
fi

cd "$L" || exit 2
for p in $PROVE; do
    P=${p#p_}
    printf '\n== Lezione %s, problema %s ==\n' "$n" "${P#*_}"
    if [[ -z ${2:-} && $A_RICHIESTA == *" $P "* ]]; then
        nota "problema lungo (distrugge, ricrea o riavvia macchine): lancialo da solo con  ../../verifica.sh $n ${P#*_}"
        continue
    fi
    "$p"
    cd "$L" || exit 2
done

printf '\nPassate: %d   Non passate: %d\n' "$PASSATE" "$FALLITE"
((FALLITE == 0))
