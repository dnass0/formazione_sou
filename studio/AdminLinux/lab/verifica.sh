#!/usr/bin/env bash
# Correttore del lab AdminLinux. Controlla dall'esterno ciò che hai fatto, come
# all'esame EX200: l'uscita dei tuoi comandi o lo stato del sistema. Non contiene
# soluzioni: solo controlli e, per le risposte a parole, le loro impronte sha256.
#
#   ./verifica.sh 03          tutti i problemi della lezione 03
#   ./verifica.sh 03 2        solo il problema 2
#   sudo ./verifica.sh 06     i problemi «Sistema» vogliono root
#   ./verifica.sh stato       riepilogo di tutto ciò che hai già preparato
#
# Problemi «Riga»: il file pN.sh contiene UNA riga di comando (pipe, ; e && vanno
# bene). Il correttore la lancia con bash in una copia di dati/, così i tuoi dati
# veri non si toccano, e confronta l'uscita o i file prodotti.
set -u

RADICE=$(cd "$(dirname "$0")" && pwd)
PALESTRA=${PALESTRA:-$RADICE/palestra}
LIMITE=${LIMITE:-20}
DISCO=${DISCO:-/dev/sdb}
PASSATE=0
FALLITE=0
export LC_ALL=C
UTENTE=${SUDO_USER:-$(id -un)}
N=
P=

BASE=$(mktemp -d)
trap 'chmod -R u+rwx "$BASE" 2>/dev/null; rm -rf "$BASE"' EXIT

# ---- Strumenti di prova ----------------------------------------------------

passa() { PASSATE=$((PASSATE + 1)); printf '  ok    %s\n' "$1"; }
boccia() {
    FALLITE=$((FALLITE + 1))
    printf '  NO    %s\n' "$1"
    shift
    local r
    for r in "$@"; do printf '        %s\n' "$r"; done
}
nota() { printf '  nota  %s\n' "$1"; }

# uguale DESCRIZIONE ATTESO OTTENUTO
uguale() {
    if [[ $3 == "$2" ]]; then
        passa "$1"
    elif [[ $2$3 == *$'\n'* ]]; then
        boccia "$1" "--- atteso ---" "${2:-(niente)}" "--- ottenuto ---" "${3:-(niente)}"
    else
        boccia "$1" "atteso:   ${2:-(niente)}" "ottenuto: ${3:-(niente)}"
    fi
}

# vero DESCRIZIONE COMANDO...: passa se il comando esce con 0
vero() {
    local d=$1
    shift
    if "$@" >/dev/null 2>&1; then passa "$d"; else boccia "$d" "non è così"; fi
}

# falso DESCRIZIONE COMANDO...: passa se il comando fallisce
falso() {
    local d=$1
    shift
    if "$@" >/dev/null 2>&1; then boccia "$d" "invece ci riesce"; else passa "$d"; fi
}

# I problemi «Sistema» controllano file che solo root può leggere.
serve_root() {
    if ((EUID != 0)); then
        boccia "serve root" "questo problema controlla il sistema: lancia  sudo ../../verifica.sh $N $P"
        return 1
    fi
}

# Lancia un comando come l'utente del lab, anche quando il correttore gira con sudo.
come_utente() {
    if ((EUID == 0)) && [[ $UTENTE != root ]]; then
        sudo -u "$UTENTE" -H "$@"
    else
        "$@"
    fi
}

# riga N: lancia pN.sh in una copia di dati/ e riempie OUT, ERR, RC.
# T è la cartella della copia: dopo la prova contiene T/dati modificata.
riga() {
    local f=$L/p$1.sh righe
    T=
    if [[ ! -f $f ]]; then
        boccia "p$1.sh esiste" "manca $f"
        return 1
    fi
    righe=$(grep -cvE '^[[:space:]]*(#|$)' "$f")
    if ((righe != 1)); then
        boccia "p$1.sh contiene una sola riga di comando" "ne contiene $righe: qui si allenano i comandi, non gli script (pipe, ; e && vanno bene)"
        return 1
    fi
    T=$(mktemp -d "$BASE/XXXXXX")
    cp -a "$L/dati" "$T/"
    OUT=$(cd "$T" && umask 022 && timeout "$LIMITE" bash "$f" 2>"$BASE/err" </dev/null)
    RC=$?
    ERR=$(cat "$BASE/err")
    if ((RC == 124)); then ERR="$ERR (interrotto dopo ${LIMITE}s: aspetta qualcosa dalla tastiera?)"; fi
    return 0
}

# esce DESCRIZIONE ATTESO: confronta lo stdout dell'ultima riga
esce() {
    if [[ $OUT == "$2" ]]; then
        passa "$1"
    else
        boccia "$1" "--- atteso ---" "$2" "--- ottenuto (codice $RC) ---" "${OUT:-(niente)}" "--- stderr ---" "${ERR:-(vuoto)}"
    fi
}

# usa N PAROLA: il problema chiede uno strumento preciso
usa() {
    if grep -qw -- "$2" "$L/p$1.sh"; then return 0; fi
    boccia "p$1.sh usa $2" "il problema chiede di arrivarci con $2"
    return 1
}

impronta() { printf '%s' "$1" | sha256sum | cut -c1-16; }

# risposta CHIAVE IMPRONTA...: legge «chiave: valore» da risposte.txt
risposta() {
    local k=$1 v h a
    shift
    v=$(sed -n "s/^$k:[[:space:]]*//p" "$L/risposte.txt" 2>/dev/null | head -n 1 | sed 's/[[:space:]]*$//')
    if [[ -z $v ]]; then
        boccia "$k" "manca la riga «$k: ...» in risposte.txt"
        return
    fi
    h=$(impronta "$v")
    for a in "$@"; do
        if [[ $h == "$a" ]]; then
            passa "$k"
            return
        fi
    done
    boccia "$k" "«$v» non è la risposta attesa"
}

# Campo N (da 1) di una riga di testo separata da due punti
campo() { cut -d: -f"$2" <<<"$1"; }

# Giorni dal 1970 di una data AAAA-MM-GG, come in /etc/shadow
giorni() { echo $(($(date -u -d "$1" +%s) / 86400)); }

# Forma canonica di una riga di crontab: ogni campo diventa l'elenco dei valori
# che accetta, così «1-5», «mon-fri» e «1,2,3,4,5» risultano uguali.
cron_campo() {
    local campo min=$2 max=$3 parte passo da a v sel="" i=0 n
    campo=$(printf '%s' "$1" | tr 'A-Z' 'a-z')
    shift 3
    for n in "$@"; do campo=$(printf '%s' "$campo" | sed "s/$n/$((min + i))/g"); i=$((i + 1)); done
    set -f
    for parte in $(printf '%s' "$campo" | tr ',' ' '); do
        passo=1
        case $parte in */*) passo=${parte#*/}; parte=${parte%/*} ;; esac
        case $parte in
            '*') da=$min; a=$max ;;
            *-*) da=${parte%-*}; a=${parte#*-} ;;
            *) da=$parte; a=$parte; [ "$passo" != 1 ] && a=$max ;;
        esac
        case "$da$a$passo" in '' | *[!0-9]*) set +f; echo ERRORE; return 1 ;; esac
        if [ "$da" -lt "$min" ] || [ "$a" -gt "$max" ] || [ "$passo" -lt 1 ]; then set +f; echo ERRORE; return 1; fi
        v=$da
        while [ "$v" -le "$a" ]; do sel="$sel $v"; v=$((v + passo)); done
    done
    set +f
    [ -n "$sel" ] || { echo ERRORE; return 1; }
    if [ "$max" = 7 ]; then sel=$(printf '%s\n' $sel | sed 's/^7$/0/'); fi
    printf '%s\n' $sel | sort -n -u | paste -sd, -
}
cron_canonica() {
    local riga=$1 m h g M s resto
    case $riga in
        @yearly* | @annually*) riga="0 0 1 1 * ${riga#* }" ;;
        @monthly*) riga="0 0 1 * * ${riga#* }" ;;
        @weekly*) riga="0 0 * * 0 ${riga#* }" ;;
        @daily* | @midnight*) riga="0 0 * * * ${riga#* }" ;;
        @hourly*) riga="0 * * * * ${riga#* }" ;;
    esac
    read -r m h g M s resto <<<"$riga"
    [ -n "$resto" ] || { echo ERRORE; return 1; }
    printf 'm=%s|h=%s|g=%s|M=%s|s=%s\n' "$(cron_campo "$m" 0 59)" "$(cron_campo "$h" 0 23)" \
        "$(cron_campo "$g" 1 31)" "$(cron_campo "$M" 1 12 jan feb mar apr may jun jul aug sep oct nov dec)" \
        "$(cron_campo "$s" 0 7 sun mon tue wed thu fri sat)"
}

# Shell di login dell'utente del lab, per leggere le sue impostazioni permanenti
shell_utente() { come_utente bash -lic "$1" 2>/dev/null </dev/null | tail -n 1; }

# ---- Lezione 01: orientarsi e documentarsi ---------------------------------

p_01_1() {
    risposta sezione_formato_shadow ef2d127de37b942b
    risposta comando_scadenza_password 4abe5468f6d2cb04
    risposta opzione_ls_per_dimensione eab6b8b065131cab
    risposta variabile_righe_history 9a28288487fc1853
    risposta formato_date_secondi f684c73cba75b2ba cd6a47d5d8640e0d
    risposta sezione_comandi_amministrazione 2c624232cdd22177
}

p_01_2() {
    riga 2 || return
    usa 2 date || return
    esce "giorno dell'anno, nome del giorno e giorni dal 1970" $'187 Monday\n20760'
}

p_01_3() {
    local v
    v=$(shell_utente 'echo "$HISTSIZE"')
    if [[ $v =~ ^[0-9]+$ ]] && ((v >= 5000)); then passa "la memoria tiene almeno 5000 comandi"; else boccia "la memoria tiene almeno 5000 comandi" "HISTSIZE in una nuova shell di login vale «$v»"; fi
    v=$(shell_utente 'date +"$HISTTIMEFORMAT"')
    if [[ $v =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}\ [0-9]{2}:[0-9]{2}:[0-9]{2}\ $ ]]; then
        passa "history mostra data e ora come AAAA-MM-GG HH:MM:SS"
    else
        boccia "history mostra data e ora come AAAA-MM-GG HH:MM:SS" "in una nuova shell di login l'ora esce così: «$v»"
    fi
}

# ---- Lezione 02: l'albero dei file -----------------------------------------

p_02_1() {
    riga 1 || return
    local o
    o=$(cd "$T/dati" && find progetto -printf '%y %m %p\n' 2>/dev/null | sort)
    uguale "struttura di progetto (tipo, permessi, percorso)" "$(printf '%s\n' 'd 750 progetto/segreti' 'd 755 progetto' 'd 755 progetto/doc' 'd 755 progetto/doc/vecchi' 'd 755 progetto/src' 'd 755 progetto/test' 'f 644 progetto/LEGGIMI')" "$o"
}

p_02_2() {
    riga 2 || return
    local o
    o=$(cd "$T" && find dati/archivio dati/scrivania dati/testi 2>/dev/null | sort)
    uguale "contenuto di archivio, scrivania e testi" "$(printf '%s\n' dati/archivio dati/archivio/relazione.pdf dati/scrivania dati/scrivania/.nascosto.txt dati/scrivania/foto1.jpg dati/scrivania/foto2.JPG dati/scrivania/relazione.pdf dati/testi 'dati/testi/lista spesa.txt' dati/testi/note.txt)" "$o"
    uguale "la copia del pdf conserva la data di modifica" "$(stat -c %Y "$T/dati/scrivania/relazione.pdf" 2>/dev/null)" "$(stat -c %Y "$T/dati/archivio/relazione.pdf" 2>/dev/null)"
}

p_02_3() {
    risposta hard_link_di_a dcd403714b91c0c7
    risposta numero_link_di_a d4735e3a265e16ee
    risposta tipo_di_c c8d77bf4d8b1a10d
    risposta modificato_per_ultimo 2e7d2c03a9507ae2
    risposta byte_del_symlink ef2d127de37b942b
}

# ---- Lezione 03: leggere, cercare, filtrare --------------------------------

p_03_1() {
    riga 1 || return
    esce "i tre indirizzi più attivi" $'      9 203.0.113.7\n      6 198.51.100.23\n      4 192.0.2.44'
}

p_03_2() {
    riga 2 || return
    usa 2 find || return
    esce "log vecchi e grandi, in ordine" $'dati/var/cache/vecchio.log\ndati/var/log/app/app.log\ndati/var/log/web/accessi vecchi.log'
}

p_03_3() {
    riga 3 || return
    usa 3 find || return
    local o
    o=$(ls -A "$T/dati/salvati" 2>/dev/null)
    uguale "file copiati in salvati/" $'app.conf\ndb.conf\nsegreto.conf\nsito uno.conf' "$o"
    vero "il contenuto è quello degli originali" cmp -s "$T/dati/salvati/sito uno.conf" "$T/dati/etc/web/sito uno.conf"
}

p_03_4() {
    riga 4 || return
    usa 4 grep || return
    esce "righe con fail, senza sshd, col loro numero" $'2:Nov 30 10:00:05 lab app[900]: FAIL: connessione al database\n5:Nov 30 10:03:00 lab app[900]: retry dopo failure temporanea\n8:Nov 30 10:06:30 lab app[901]: Failover completato'
}

# ---- Lezione 04: redirezioni, pipe e alias ---------------------------------

p_04_1() {
    riga 1 || return
    uguale "a schermo non compare niente (stdout)" "" "$OUT"
    uguale "a schermo non compare niente (stderr)" "" "$ERR"
    uguale "ok.log: vecchie righe più le nuove" $'ok: ieri\nok: disco\nok: memoria' "$(cat "$T/dati/ok.log" 2>/dev/null)"
    uguale "errori.log: solo gli errori di oggi" $'ERRORE: servizio web fermo\nERRORE: certificato scaduto' "$(cat "$T/dati/errori.log" 2>/dev/null)"
}

p_04_2() {
    riga 2 || return
    esce "a schermo i nomi senza doppioni, in ordine" $'anna\nbruno\nmario\nzeno'
    uguale "unici.txt" $'anna\nbruno\nmario\nzeno' "$(cat "$T/dati/unici.txt" 2>/dev/null)"
    uguale "quanti.txt contiene solo il numero" 4 "$(cat "$T/dati/quanti.txt" 2>/dev/null)"
}

p_04_3() {
    local t
    t=$(mktemp -d /tmp/verifica-XXXXXX)
    chmod 777 "$t"
    uguale "cmount è un alias permanente" alias "$(shell_utente 'type -t cmount')"
    uguale "cmount stampa i mount in colonne" si "$(shell_utente 'cmount | head -n 1 | grep -q "  " && echo si')"
    uguale "mcd è una funzione permanente" function "$(shell_utente 'type -t mcd')"
    uguale "mcd crea la cartella e ci entra" "$t/a b/c" "$(shell_utente "mcd '$t/a b/c' && pwd")"
    rm -rf "$t"
}

# ---- Lezione 05: vi --------------------------------------------------------

ATTESO_05_1='# Configurazione di prova per il lab
Port 2222
#AddressFamily any
ListenAddress 0.0.0.0
PermitRootLogin no
PasswordAuthentication no
X11Forwarding no
AllowTcpForwarding no
PrintMotd yes
Banner none
MaxAuthTries 3'

p_05_1() {
    local f=$L/dati/lab-sshd.conf
    uguale "lab-sshd.conf modificato" "$ATTESO_05_1" "$(cat "$f" 2>/dev/null)"
    uguale "lab-sshd.copia salvata da vi, uguale" "$ATTESO_05_1" "$(cat "$L/dati/lab-sshd.copia" 2>/dev/null)"
    if compgen -G "$L/dati/.*.sw?" >/dev/null; then nota "c'è un file .swp in dati/: un vi è ancora aperto o si è chiuso male"; fi
}

p_05_2() {
    uguale "spesa.txt riordinata" $'mele\npere\nlatte\npane\nuova\nolio sale pepe\n-- firmato: il sistemista' "$(cat "$L/dati/spesa.txt" 2>/dev/null)"
}

# ---- Lezione 06: utenti e gruppi -------------------------------------------

p_06_1() {
    serve_root || return
    local p
    uguale "gruppo contabili con GID 3000" 3000 "$(getent group contabili | cut -d: -f3)"
    vero "il gruppo revisori esiste" getent group revisori
    vero "/etc/skel/LEGGIMI esiste" test -f /etc/skel/LEGGIMI
    p=$(getent passwd elena)
    uguale "elena: UID" 3001 "$(campo "$p" 3)"
    uguale "elena: gruppo primario" contabili "$(id -gn elena 2>/dev/null)"
    uguale "elena: tutti i gruppi" "contabili revisori" "$(id -Gn elena 2>/dev/null | tr ' ' '\n' | sort | paste -sd' ')"
    uguale "elena: commento" "Elena Neri" "$(campo "$p" 5)"
    uguale "elena: shell" /bin/bash "$(campo "$p" 7)"
    uguale "elena: proprietaria della sua home" elena "$(stat -c %U /home/elena 2>/dev/null)"
    vero "elena: ha ricevuto LEGGIMI nella home" test -f /home/elena/LEGGIMI
    vero "elena: ha una password" grep -q '^elena:\$' /etc/shadow
    p=$(getent passwd fabio)
    uguale "fabio: shell che non fa entrare" /sbin/nologin "$(campo "$p" 7)"
    vero "fabio: è nel gruppo contabili" bash -c 'id -Gn fabio | tr " " "\n" | grep -qx contabili'
    uguale "login.defs: durata massima predefinita" 90 "$(awk '$1 == "PASS_MAX_DAYS" {print $2}' /etc/login.defs)"
    uguale "fabio: durata massima della password" 90 "$(getent shadow fabio | cut -d: -f5)"
}

p_06_2() {
    serve_root || return
    local s
    s=$(getent shadow giada)
    vero "giada: ha una password" grep -q '^giada:\$' /etc/shadow
    uguale "giada: deve cambiarla al primo accesso" 0 "$(campo "$s" 3)"
    uguale "giada: durata massima" 60 "$(campo "$s" 5)"
    uguale "giada: giorni di preavviso" 10 "$(campo "$s" 6)"
    uguale "giada: scadenza dell'account (giorni dal 1970)" "$(giorni 2027-06-30)" "$(campo "$s" 8)"
    vero "giada: è nel gruppo revisori" bash -c 'id -Gn giada | tr " " "\n" | grep -qx revisori'
    vero "elena: amministra il gruppo revisori" bash -c 'getent gshadow revisori | cut -d: -f3 | tr , "\n" | grep -qx elena'
}

# ---- Lezione 07: permessi --------------------------------------------------

DIR07=/srv/adminlab/contabilita

p_07_1() {
    serve_root || return
    local f=$DIR07/.verifica-$$
    uguale "contabilita: proprietario, gruppo, permessi" "root contabili 3770" "$(stat -c '%U %G %a' "$DIR07" 2>/dev/null)"
    if sudo -u elena touch "$f" 2>/dev/null; then
        uguale "un file nuovo di elena prende il gruppo contabili" contabili "$(stat -c %G "$f")"
        falso "fabio non può cancellare un file di elena" sudo -u fabio rm -f "$f"
        rm -f "$f"
    else
        boccia "elena può creare file in contabilita" "non ci riesce"
    fi
}

p_07_2() {
    serve_root || return
    local f=$DIR07/bilancio.txt
    uguale "bilancio.txt: proprietario e gruppo" "elena contabili" "$(stat -c '%U %G' "$f" 2>/dev/null)"
    vero "elena può scriverci" sudo -u elena sh -c ": >> '$f'"
    vero "giada può leggerlo" sudo -u giada cat "$f"
    falso "giada non può scriverci" sudo -u giada sh -c ": >> '$f'"
    falso "fabio non può leggerlo" sudo -u fabio cat "$f"
    vero "i file nuovi in contabilita danno lettura a revisori (ACL predefinita)" bash -c "getfacl -cp '$DIR07' 2>/dev/null | grep -q '^default:group:revisori:r'"
}

p_07_3() {
    serve_root || return
    local r=/srv/adminlab/registro.log
    vero "registro.log esiste" test -f "$r"
    vero "registro.log ha l'attributo solo-aggiunta" bash -c "lsattr -d '$r' 2>/dev/null | cut -d' ' -f1 | grep -q a"
    falso "nemmeno root può svuotarlo" sh -c ": > '$r'"
    uguale "la umask di elena all'accesso" 0027 "$(su - elena -c umask 2>/dev/null | tail -n 1)"
    vero "contabili può usare dnf con sudo (elena)" bash -c "sudo -l -U elena 2>/dev/null | grep -q /usr/bin/dnf"
    falso "giada non può usare dnf con sudo" bash -c "sudo -l -U giada 2>/dev/null | grep -q /usr/bin/dnf"
    vero "la configurazione di sudo è valida" visudo -c
}

# ---- Lezione 08: dischi, LVM, file system ----------------------------------

parti() { lsblk -lnpo NAME,TYPE "$DISCO" 2>/dev/null | awk '$2 == "part" {print $1}'; }
mib() { echo $(($(lsblk -bdno SIZE "$1" 2>/dev/null || echo 0) / 1048576)); }
fra() { (($2 >= $3 && $2 <= $4)) && passa "$1" || boccia "$1" "atteso fra $3 e $4 MiB, ottenuto $2"; }
in_fstab() { awk -v d="$1" '$1 !~ /^#/ && $2 == d {print $1}' /etc/fstab; }

disco_c_e() {
    if [[ ! -b $DISCO ]]; then
        boccia "il disco $DISCO esiste" "aggiungilo alla VM come spiega la lezione, o indica quello giusto: sudo DISCO=/dev/vdb ../../verifica.sh 08"
        return 1
    fi
}

p_08_1() {
    serve_root || return
    disco_c_e || return
    local p1 p2
    p1=$(parti | sed -n 1p)
    p2=$(parti | sed -n 2p)
    uguale "$DISCO ha una tabella GPT" gpt "$(lsblk -dno PTTYPE "$DISCO")"
    [[ -n $p1 && -n $p2 ]] || { boccia "ci sono due partizioni" "trovate: $(parti | paste -sd' ')"; return; }
    fra "prima partizione di circa 1 GiB" "$(mib "$p1")" 1000 1100
    uguale "prima partizione di tipo Linux LVM" e6d6d379-f507-44c2-a23c-238f2a3df928 "$(lsblk -dno PARTTYPE "$p1")"
    fra "seconda partizione di circa 300 MiB" "$(mib "$p2")" 280 320
    uguale "seconda partizione formattata ext4" ext4 "$(lsblk -dno FSTYPE "$p2")"
    uguale "montata su /mnt/archivio" "$p2" "$(findmnt -no SOURCE /mnt/archivio)"
    uguale "in fstab per UUID" UUID="$(lsblk -dno UUID "$p2")" "$(in_fstab /mnt/archivio)"
}

p_08_2() {
    serve_root || return
    disco_c_e || return
    local d
    uguale "il gruppo vglab ha estensioni da 8 MiB" 8.00m "$(vgs --noheadings --units m -o vg_extent_size vglab 2>/dev/null | tr -d ' ')"
    uguale "la prima partizione è un PV di vglab" vglab "$(pvs --noheadings -o vg_name "$(parti | sed -n 1p)" 2>/dev/null | tr -d ' ')"
    d=$(lvs --noheadings --units m --nosuffix -o lv_size vglab/lvdati 2>/dev/null | tr -d ' ')
    if [[ -n $d ]] && ((${d%.*} >= 400)); then passa "lvdati esiste ed è almeno 400 MiB"; else boccia "lvdati esiste ed è almeno 400 MiB" "dimensione: ${d:-(non esiste)}"; fi
    uguale "lvdati formattato xfs" xfs "$(lsblk -dno FSTYPE /dev/vglab/lvdati 2>/dev/null)"
    uguale "lvdati montato su /srv/dati" /dev/mapper/vglab-lvdati "$(findmnt -no SOURCE /srv/dati)"
    vero "/srv/dati è in fstab" test -n "$(in_fstab /srv/dati)"
}

p_08_3() {
    serve_root || return
    local d f
    d=$(lvs --noheadings --units m --nosuffix -o lv_size vglab/lvdati 2>/dev/null | tr -d ' ')
    uguale "lvdati è di 600 MiB" 600.00 "$d"
    f=$(df -BM --output=size /srv/dati 2>/dev/null | tail -n 1 | tr -dc 0-9)
    if [[ -n $f ]] && ((f >= 580)); then passa "anche il file system è cresciuto"; else boccia "anche il file system è cresciuto" "df vede ${f:-?} MiB su /srv/dati"; fi
}

# ---- Lezione 09: processi --------------------------------------------------

p_09_1() {
    local pid ign
    pid=$(pgrep -n -u "$UTENTE" -f 'macina\.sh')
    if [[ -z $pid ]]; then
        boccia "macina.sh è in esecuzione" "non trovo nessun processo macina.sh di $UTENTE"
        return
    fi
    uguale "macina.sh gira con niceness 15" 15 "$(ps -o ni= -p "$pid" | tr -d ' ')"
    ign=$(awk '/^SigIgn:/ {print $2}' "/proc/$pid/status")
    if (((16#$ign) & 1)); then passa "macina.sh ignora SIGHUP: sopravvive alla chiusura del terminale"; else boccia "macina.sh ignora SIGHUP: sopravvive alla chiusura del terminale" "SIGHUP non è ignorato"; fi
    uguale "lo stdout di macina.sh va in dati/macina.out" "$(readlink -f "$L/dati/macina.out")" "$(come_utente readlink -f "/proc/$pid/fd/1")"
}

p_09_2() {
    local resto
    resto=$(pgrep -f 'ribelle\.sh' | paste -sd' ')
    uguale "nessun ribelle è ancora vivo" "" "$resto"
    uguale "i due gentili hanno chiuso bene (SIGTERM)" $'chiuso bene 1\nchiuso bene 2' "$(sort "$L/dati/chiusure.log" 2>/dev/null)"
}

# ---- Lezione 10: backup ----------------------------------------------------

p_10_1() {
    riga 1 || return
    local a=$T/dati/backup/sito.tar.gz
    vero "l'archivio esiste ed è compresso con gzip" bash -c "file -b '$a' | grep -q '^gzip'"
    uguale "contenuto dell'archivio (in ordine)" "$(printf '%s\n' sito/ sito/cache/ sito/conf/ sito/conf/app.conf sito/conf/db.conf sito/css/ sito/css/stile.css sito/img/ sito/img/logo.png sito/index.html)" "$(tar tzf "$a" 2>/dev/null | sort)"
}

p_10_2() {
    riga 2 || return
    uguale "estratto solo app.conf, col suo percorso" dati/ripristino/etc/app/app.conf "$(cd "$T" && find dati/ripristino -type f 2>/dev/null)"
    uguale "il contenuto è quello dell'archivio" versione=1 "$(cat "$T/dati/ripristino/etc/app/app.conf" 2>/dev/null)"
}

p_10_3() {
    riga 3 || return
    usa 3 cpio || return
    uguale "contenuto di conf.cpio" $'sito/conf/app.conf\nsito/conf/db.conf' "$(cpio -it --quiet <"$T/dati/backup/conf.cpio" 2>/dev/null | sort)"
}

# ---- Lezione 11: avvio, systemd, journal -----------------------------------

p_11_1() {
    serve_root || return
    local s=lab-orologio.service pid nuovo
    vero "/usr/local/bin/lab-orologio.sh è eseguibile" test -x /usr/local/bin/lab-orologio.sh
    uguale "è di root" root "$(stat -c %U /usr/local/bin/lab-orologio.sh 2>/dev/null)"
    uguale "$s parte all'avvio" enabled "$(systemctl is-enabled "$s" 2>/dev/null)"
    uguale "$s è attivo" active "$(systemctl is-active "$s" 2>/dev/null)"
    vero "parte con multi-user.target" test -e "/etc/systemd/system/multi-user.target.wants/$s"
    vero "si riavvia da solo se muore male" bash -c "systemctl show -p Restart --value $s | grep -Eqx 'on-failure|always'"
    vero "scrive i suoi tic nel journal" bash -c "journalctl -u $s -n 5 -o cat --no-pager | grep -q '^tic'"
    pid=$(systemctl show -p MainPID --value "$s")
    if [[ $pid =~ ^[1-9][0-9]*$ ]]; then
        kill -KILL "$pid"
        sleep 3
        nuovo=$(systemctl show -p MainPID --value "$s")
        if [[ $(systemctl is-active "$s") == active && $nuovo != "$pid" ]]; then passa "ucciso con SIGKILL, è ripartito"; else boccia "ucciso con SIGKILL, è ripartito" "dopo 3 secondi è $(systemctl is-active "$s")"; fi
    fi
}

p_11_2() {
    serve_root || return
    local id attese
    id=$(cat "$L/dati/id" 2>/dev/null)
    riga 2 || return
    attese=$(printf '[%s] backup fallito\n[%s] disco al 97%%' "$id" "$id")
    uguale "i messaggi gravi di lab-allarme di quest'ultima preparazione" "$attese" "$(grep -F "[$id]" <<<"$OUT")"
    falso "niente messaggi meno gravi né di altri programmi" grep -Eq 'avviato|ventola|non sono io' <<<"$OUT"
    falso "solo il testo del messaggio, senza data e nome" grep -q 'lab-allarme' <<<"$OUT"
}

# ---- Lezione 12: cron ------------------------------------------------------

crontab_utente() {
    if ((EUID == 0)); then crontab -l -u "$UTENTE" 2>/dev/null; else crontab -l 2>/dev/null; fi
}

p_12_1() {
    local f=$L/dati/battito.txt adesso
    vero "crond è attivo" bash -c '[[ $(systemctl is-active crond) == active ]]'
    vero "la tua crontab lancia battito.sh" bash -c "grep -v '^[[:space:]]*#' <<<\"\$1\" | grep -q '$L/dati/battito.sh'" _ "$(crontab_utente)"
    adesso=$(date +%s)
    if [[ -f $f ]] && ((adesso - $(cat "$f") < 200)); then passa "battito.txt è stato aggiornato negli ultimi 3 minuti"; else boccia "battito.txt è stato aggiornato negli ultimi 3 minuti" "aspetta qualche minuto dopo aver salvato la crontab, poi riprova"; fi
}

p_12_2() {
    local f=$L/p2.cron righe i r
    local -a attese=(115d956ce586400e 30012bdcb695d17f f6316b785bdbac33 268a0f8308c9f8e0 ad0d1d633c51d8f0)
    if [[ ! -f $f ]]; then boccia "p2.cron esiste" "manca $f"; return; fi
    mapfile -t righe < <(grep -vE '^[[:space:]]*(#|$)' "$f")
    uguale "p2.cron ha cinque righe" 5 "${#righe[@]}"
    for i in 0 1 2 3 4; do
        r=${righe[i]:-}
        if [[ $(impronta "$(cron_canonica "$r")") == "${attese[i]}" ]]; then passa "riga $((i + 1))"; else boccia "riga $((i + 1))" "«$r» non scatta nei momenti richiesti (o manca il comando)"; fi
    done
}

p_12_3() {
    serve_root || return
    vero "fabio non può usare crontab" bash -c 'sudo -u fabio crontab -l 2>&1 | grep -q "not allowed"'
    falso "elena può ancora usarlo" bash -c 'sudo -u elena crontab -l 2>&1 | grep -q "not allowed"'
}

# ---- Lezione 13: rete ------------------------------------------------------

p_13_1() {
    riga 1 || return
    usa 1 ipcalc || return
    OUT=$(sort <<<"$OUT")
    esce "rete e broadcast di 172.16.66.203/20" $'BROADCAST=172.16.79.255\nNETWORK=172.16.64.0'
}

p_13_2() {
    uguale "nome host statico" lab-rocky.academy.lan "$(cat /etc/hostname 2>/dev/null)"
    uguale "server-backup si risolve" 10.0.2.50 "$(getent hosts server-backup | awk '{print $1}')"
    uguale "anche col nome corto backup" 10.0.2.50 "$(getent hosts backup | awk '{print $1}')"
}

p_13_3() {
    local c=lab-statica
    if ! nmcli -g connection.id con show "$c" >/dev/null 2>&1; then boccia "il profilo $c esiste" "nmcli non lo trova"; return; fi
    uguale "indirizzi manuali" manual "$(nmcli -g ipv4.method con show "$c")"
    uguale "indirizzo e prefisso" 192.168.50.10/24 "$(nmcli -g ipv4.addresses con show "$c")"
    uguale "gateway" 192.168.50.1 "$(nmcli -g ipv4.gateway con show "$c")"
    uguale "DNS" 192.168.50.1 "$(nmcli -g ipv4.dns con show "$c")"
    uguale "non si attiva da solo" no "$(nmcli -g connection.autoconnect con show "$c")"
    vero "è legato a un'interfaccia" test -n "$(nmcli -g connection.interface-name con show "$c")"
    uguale "non è attivo (la tua connessione ssh è salva)" "" "$(nmcli -g GENERAL.STATE con show "$c" 2>/dev/null)"
}

p_13_4() {
    risposta processo_porta_22 8b51ac5ca03b0a59
    risposta porta_udp_chronyd 3949ac1596ec7710
    risposta primo_metodo_hosts 3d7db37d08f9140f
}

# ---- Lezione 14: software --------------------------------------------------

p_14_1() {
    risposta pacchetto_di_ss 946ad7b6251e28d6
    risposta pacchetto_di_semanage 2b90c77eadb96aca
    risposta config_di_chrony 836fd30248f5bbaa
    risposta pacchetto_di_etc_passwd 8fb6d5f37e8055ce
}

p_14_2() {
    vero "il pacchetto del comando createrepo è installato" rpm -q createrepo_c
    vero "il pacchetto di /usr/share/dict/words è installato" rpm -q words
}

p_14_3() {
    serve_root || return
    local f
    f=$(grep -l '^\[lab-locale\]' /etc/yum.repos.d/*.repo 2>/dev/null | head -n 1)
    if [[ -z $f ]]; then boccia "c'è un file .repo con [lab-locale]" "non lo trovo in /etc/yum.repos.d"; return; fi
    vero "baseurl punta a /srv/adminlab/repo" grep -Eq '^baseurl[[:space:]]*=[[:space:]]*file:///srv/adminlab/repo/?[[:space:]]*$' "$f"
    vero "gpgcheck=0" grep -Eq '^gpgcheck[[:space:]]*=[[:space:]]*0' "$f"
    vero "dnf lo vede abilitato" bash -c "dnf -q repolist --enabled 2>/dev/null | awk '{print \$1}' | grep -qx lab-locale"
    vero "contiene almeno un pacchetto" bash -c "[[ -n \$(dnf -q --disablerepo='*' --enablerepo=lab-locale repoquery 2>/dev/null) ]]"
}

# ---- Lezione 15: la prova finale -------------------------------------------

password_e() {
    python3 -c 'import crypt, sys; h = sys.argv[2]; sys.exit(0 if h.startswith("$") and crypt.crypt(sys.argv[1], h) == h else 1)' "$2" "$(getent shadow "$1" | cut -d: -f2)" 2>/dev/null
}

p_15_1() {
    serve_root || return
    local u
    uguale "gruppo progetto con GID 4000" 4000 "$(getent group progetto | cut -d: -f3)"
    for u in marco nadia; do
        vero "$u è nel gruppo progetto" bash -c "id -Gn $u | tr ' ' '\n' | grep -qx progetto"
    done
    uguale "oscar: shell che non fa entrare" /sbin/nologin "$(getent passwd oscar | cut -d: -f7)"
    falso "oscar non è nel gruppo progetto" bash -c "id -Gn oscar | tr ' ' '\n' | grep -qx progetto"
    for u in marco nadia oscar; do
        vero "$u ha la password lab2026" password_e "$u" lab2026
    done
    uguale "nadia: l'account scade il 2027-12-31" "$(giorni 2027-12-31)" "$(getent shadow nadia | cut -d: -f8)"
    uguale "nadia: umask 077 all'accesso" 0077 "$(su - nadia -c umask 2>/dev/null | tail -n 1)"
    vero "marco usa sudo senza password" bash -c "sudo -l -U marco | grep -q 'NOPASSWD: ALL'"
}

p_15_2() {
    serve_root || return
    uguale "/srv/progetto: gruppo e permessi" "progetto 2770" "$(stat -c '%G %a' /srv/progetto 2>/dev/null)"
    vero "oscar può leggere ed entrare (ACL)" bash -c "getfacl -cp /srv/progetto 2>/dev/null | grep -q '^user:oscar:r-x'"
    vero "un file nuovo di marco prende il gruppo progetto" bash -c "sudo -u marco touch /srv/progetto/.v$$ && [[ \$(stat -c %G /srv/progetto/.v$$) == progetto ]]; r=\$?; rm -f /srv/progetto/.v$$; exit \$r"
}

p_15_3() {
    serve_root || return
    uguale "/root/grandi.txt" "$(find /usr/share/doc -type f -size +100k | sort)" "$(sort /root/grandi.txt 2>/dev/null)"
    uguale "/root/servizi-ssh.txt" "$(grep ssh /etc/services)" "$(cat /root/servizi-ssh.txt 2>/dev/null)"
    vero "/root/sysconfig.tar.bz2 è compresso con bzip2" bash -c "file -b /root/sysconfig.tar.bz2 | grep -q '^bzip2'"
    vero "contiene etc/sysconfig" bash -c "tar tjf /root/sysconfig.tar.bz2 2>/dev/null | grep -q '^etc/sysconfig/'"
}

p_15_4() {
    serve_root || return
    local r ok=no
    while IFS= read -r r; do
        [[ $r =~ ^[[:space:]]*(#|$) ]] && continue
        if [[ $(impronta "$(cron_canonica "$r")") == 6ff115034b935894 && $r == *"/usr/bin/echo ciao"* ]]; then ok=si; fi
    done < <(crontab -l -u marco 2>/dev/null)
    uguale "marco: echo ciao ogni giorno alle 14:23" si "$ok"
    uguale "lvprova è di 200 MiB" 200.00 "$(lvs --noheadings --units m --nosuffix -o lv_size vglab/lvprova 2>/dev/null | tr -d ' ')"
    uguale "lvprova formattato ext4" ext4 "$(lsblk -dno FSTYPE /dev/vglab/lvprova 2>/dev/null)"
    uguale "montato su /mnt/prova" /dev/mapper/vglab-lvprova "$(findmnt -no SOURCE /mnt/prova)"
    vero "/mnt/prova è in fstab" test -n "$(in_fstab /mnt/prova)"
    uguale "si avvia in multi-user.target" multi-user.target "$(systemctl get-default)"
    uguale "lab-orologio non parte all'avvio" disabled "$(systemctl is-enabled lab-orologio 2>/dev/null)"
    falso "lab-orologio è fermo" bash -c '[[ $(systemctl is-active lab-orologio) == active ]]'
}

# ---- Avvio -----------------------------------------------------------------

n=${1:-}
if [[ -z $n ]]; then
    echo "Uso: $0 NN [PROBLEMA] | stato" >&2
    exit 2
fi

if [[ $n == stato ]]; then
    echo "Stato della palestra ($PALESTRA)."
    echo "✅ passa   ❌ non passa   · non iniziato   🔒 serve sudo"
    for c in $(declare -F | awk '{print $3}' | sed -n 's/^p_\([0-9]*\)_.*/\1/p' | sort -u); do
        L=$PALESTRA/l$c
        [[ -d $L/dati ]] || continue
        riga_stato=
        for p in $(declare -F | awk '{print $3}' | grep "^p_${c}_" | sort -t_ -k3,3n); do
            N=$c P=${p##*_}
            esito=$(cd "$L" && "$p" 2>&1)
            if grep -q 'serve root' <<<"$esito"; then
                segno="🔒"
            elif grep -Eq 'manca .*(p[0-9]+\.(sh|cron)|risposte\.txt)|manca la riga' <<<"$esito" && ! grep -q '^  ok' <<<"$esito"; then
                segno="·"
            elif grep -q '^  NO' <<<"$esito"; then
                segno="❌"
            else
                segno="✅"
            fi
            riga_stato+=" ${p##*_}$segno"
        done
        printf '%-4s%s\n' "$c" "$riga_stato"
    done
    exit 0
fi

N=$n
L=$PALESTRA/l$n
if [[ ! -d $L/dati ]]; then
    echo "Manca $L/dati: lancia prima ./prepara.sh $n" >&2
    exit 2
fi

mapfile -t PROVE < <(declare -F | awk '{print $3}' | grep "^p_${n}_" | sort -t_ -k3,3n)
if [[ -n ${2:-} ]]; then
    if ! declare -F "p_${n}_$2" >/dev/null; then
        echo "Il problema $2 della lezione $n si controlla a mano, con Claude: vedi la lezione." >&2
        exit 2
    fi
    PROVE=("p_${n}_$2")
fi

cd "$L" || exit 2
for p in "${PROVE[@]}"; do
    P=${p##*_}
    printf '\n== Lezione %s, problema %s ==\n' "$n" "$P"
    "$p"
done

printf '\nPassate: %d   Non passate: %d\n' "$PASSATE" "$FALLITE"
((FALLITE == 0))
