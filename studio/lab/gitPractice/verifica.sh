#!/usr/bin/env bash
# Correttore del lab gitPractice. Guarda i repository in palestra/l01/ dall'esterno:
# commit, genitori, contenuto dei file, oggetti rimasti. Non contiene soluzioni:
# solo controlli. Non modifica i tuoi repository.
#
#   ./verifica.sh 01            tutti i problemi (non i facoltativi)
#   ./verifica.sh 01 Bonus      solo il problema Bonus
#   ./verifica.sh 01 BonusS     facoltativo: un push, due server
#   ./verifica.sh 01 BonusA     facoltativo: allinea.sh, il mirroring automatico
#   ./verifica.sh stato         cosa è già preparato
set -u

RADICE=$(cd "$(dirname "$0")" && pwd)
PALESTRA=${PALESTRA:-$RADICE/palestra}
L=$PALESTRA/l01
PASSATE=0
FALLITE=0
export LC_ALL=C

passa() { PASSATE=$((PASSATE + 1)); printf '  ok    %s\n' "$1"; }
boccia() {
    FALLITE=$((FALLITE + 1))
    printf '  NO    %s\n' "$1"
    shift
    local r
    for r in "$@"; do printf '%s\n' "$r" | sed 's/^/        /'; done
}
controlla() { # controlla DESCRIZIONE SUGGERIMENTO COMANDO...
    local d=$1 s=$2
    shift 2
    if "$@" >/dev/null 2>&1; then passa "$d"; else boccia "$d" "$s"; fi
}
uguale() {
    if [[ $3 == "$2" ]]; then passa "$1"; else boccia "$1" "atteso:   ${2:-(niente)}" "ottenuto: ${3:-(niente)}"; fi
}

e_repo() { [[ -d $1/.git ]] && git -C "$1" rev-parse --git-dir >/dev/null 2>&1; }

# Nessun merge lasciato a metà e nessun file modificato o in conflitto.
pulito() { [[ ! -e $1/.git/MERGE_HEAD ]] && [[ -z $(git -C "$1" status --porcelain) ]]; }

senza_marcatori() { ! git -C "$1" grep -q -E '^(<<<<<<<|=======|>>>>>>>)( |$)' "$2" --; }

# Nella sessione registrata ci sono il conflitto e il messaggio di merge fallito?
# Git sulla VM parla italiano: si accettano entrambe le lingue.
sessione_con_conflitto() {
    local f=$1
    [[ -s $f ]] || return 1
    grep -a -q -E 'CONFLI(CT|TTO)' "$f" &&
        grep -a -q -i -E 'automatic merge failed|merge automatico (non riuscito|fallito)' "$f"
}

# ---- Problema 1 -------------------------------------------------------------
p1() {
    local r=$L/p1 m p1 p2 s=$L/sessione-p1.txt
    echo "Problema 1 — Il primo conflitto"
    if ! e_repo "$r"; then boccia "esiste il repository $r" "crealo tu, da zero: prepara.sh non lo fa"; return; fi
    m=$(git -C "$r" rev-list --merges -n1 HEAD 2>/dev/null)
    if [[ -z $m ]]; then
        boccia "nella storia di HEAD c'è un commit di merge" "un commit di merge ha due genitori: c'è stato davvero un merge concluso?"
        return
    fi
    passa "nella storia di HEAD c'è un commit di merge"
    read -r p1 p2 < <(git -C "$r" rev-list --parents -n1 "$m" | cut -d' ' -f2-)
    if git -C "$r" merge-tree --write-tree "$p1" "$p2" >/dev/null 2>&1; then
        boccia "i due rami del merge erano davvero in conflitto" "rifatto adesso, quel merge riesce da solo: i due rami devono cambiare le stesse righe dello stesso file"
    else
        passa "i due rami del merge erano davvero in conflitto"
    fi
    controlla "nessun marcatore di conflitto rimasto nei file" "cerca <<<<<<<, ======= e >>>>>>> nei file del commit" senza_marcatori "$r" HEAD
    controlla "nessun merge a metà, niente da aggiungere o committare" "guarda git status" pulito "$r"
    controlla "sessione-p1.txt contiene il conflitto e il messaggio di merge fallito" \
        "la prova dell'intera sessione va in $s, registrata mentre lavori" sessione_con_conflitto "$s"
    if [[ -s $s ]] && grep -a -q -E 'git (commit|merge --continue)' "$s"; then
        passa "sessione-p1.txt mostra anche la risoluzione"
    else
        boccia "sessione-p1.txt mostra anche la risoluzione" "dopo il conflitto devono comparire i comandi con cui l'hai chiuso"
    fi
}

# ---- Problema Bonus ---------------------------------------------------------
# I riferimenti pubblicati da un repository nudo: rami ed etichette, con il commit.
riferimenti() { git -C "$1" for-each-ref --format='%(objectname) %(refname)' refs/heads refs/tags; }
altri_riferimenti() { git -C "$1" for-each-ref --format='%(refname)' | grep -v -E '^refs/(heads|tags)/'; }
# Un percorso relativo in un remote vale dalla cartella del repository: chi chiama fa prima cd lì.
percorso() { local u=${1#file://}; [[ -d $u ]] && (cd "$u" && pwd -P); }

pBonus() {
    local r=$L/pBonus o=$L/remoti/origine.git d=$L/remoti/secondo.git u
    echo "Problema Bonus — Due remote per lo stesso progetto"
    if ! e_repo "$r" || [[ ! -d $o ]]; then boccia "esistono $r e $o" "lancia ./prepara.sh 01 Bonus"; return; fi
    uguale "origin punta ancora al primo server" "$(percorso "$o")" "$(cd "$r" && percorso "$(git remote get-url origin 2>/dev/null)")"
    if [[ $(git -C "$d" rev-parse --is-bare-repository 2>/dev/null) == true ]]; then
        passa "remoti/secondo.git esiste ed è un repository nudo"
    else
        boccia "remoti/secondo.git esiste ed è un repository nudo" "un server non ha cartella di lavoro: com'è fatto origine.git?"
        return
    fi
    u=$(git -C "$r" remote get-url backup 2>/dev/null)
    if [[ -z $u ]]; then
        boccia "nel clone pBonus c'è un remote chiamato backup" "guarda git remote -v"
    else
        uguale "il remote backup punta a remoti/secondo.git" "$(percorso "$d")" "$(cd "$r" && percorso "$u")"
    fi
    uguale "secondo.git ha gli stessi rami ed etichette di origine.git, sugli stessi commit" \
        "$(riferimenti "$o")" "$(riferimenti "$d")"
    uguale "secondo.git non ha riferimenti estranei (solo rami ed etichette)" "" "$(altri_riferimenti "$d")"
}

pBonusS() {
    local r=$L/pBonus o=$L/remoti/origine.git d=$L/remoti/secondo.git tutti
    echo "Problema Bonus, facoltativo — Un push, due server"
    if ! e_repo "$r"; then boccia "esiste $r" "lancia ./prepara.sh 01 Bonus"; return; fi
    tutti=$(git -C "$r" remote get-url --push --all origin 2>/dev/null | while read -r u; do percorso "$u"; done | sort | xargs)
    uguale "un push verso origin scrive su entrambi i server" "$(printf '%s\n' "$(percorso "$o")" "$(percorso "$d")" | sort | xargs)" "$tutti"
    uguale "i fetch di origin leggono ancora dal primo server" "$(percorso "$o")" "$(percorso "$(git -C "$r" remote get-url origin 2>/dev/null)")"
}

# Collaudo di allinea.sh SORGENTE DESTINAZIONE su server di prova usa e getta.
pBonusA() {
    local s=$L/allinea.sh t rc lav
    echo "Problema Bonus, facoltativo — allinea.sh"
    if [[ ! -f $s ]]; then boccia "esiste $s" "lo script va in palestra/l01/allinea.sh"; return; fi
    if [[ -x $s ]]; then passa "allinea.sh è eseguibile"; else boccia "allinea.sh è eseguibile" "guarda i permessi con ls -l"; return; fi
    t=$(mktemp -d "${TMPDIR:-/tmp}/allinea.XXXXXX")
    lav=$t/lavoro
    export GIT_AUTHOR_NAME=Prova GIT_AUTHOR_EMAIL=prova@esempio.invalid GIT_COMMITTER_NAME=Prova GIT_COMMITTER_EMAIL=prova@esempio.invalid
    git init -q --bare -b master "$t/sorgente.git"
    git init -q --bare -b master "$t/dest.git"
    git init -q -b master "$lav"
    (cd "$lav" && echo 1 >f && git add f && git commit -qm uno && git switch -qc devel && echo 2 >g && git add g && git commit -qm due &&
        git tag -a t1 -m t1 && git push -q "$t/sorgente.git" --all && git push -q "$t/sorgente.git" --tags)

    (cd "$t" && "$s") >/dev/null 2>"$t/err"; rc=$?
    if ((rc == 2)) && [[ -s $t/err ]]; then passa "senza argomenti: messaggio su stderr e codice 2"; else boccia "senza argomenti: messaggio su stderr e codice 2" "codice ottenuto: $rc"; fi
    (cd "$t" && "$s" "$t/non-esiste.git" "$t/dest.git") >/dev/null 2>&1; rc=$?
    if ((rc == 1)); then passa "sorgente inesistente: codice 1"; else boccia "sorgente inesistente: codice 1" "codice ottenuto: $rc"; fi

    (cd "$t" && "$s" "$t/sorgente.git" "$t/dest.git") >/dev/null 2>&1; rc=$?
    uguale "primo allineamento: codice 0" 0 "$rc"
    uguale "primo allineamento: destinazione uguale alla sorgente" "$(riferimenti "$t/sorgente.git")" "$(riferimenti "$t/dest.git")"

    # La sorgente cambia: commit nuovo, ramo cancellato, ramo ed etichetta nuovi,
    # e master riscritto (non è più un discendente del vecchio).
    (cd "$lav" && git switch -q master && git commit -q --amend -m "uno riscritto" && echo 3 >h && git add h && git commit -qm tre &&
        git switch -qc nuovo && git tag t2 && git push -q -f "$t/sorgente.git" master nuovo t2 && git push -q "$t/sorgente.git" --delete devel)
    # Sulla destinazione qualcuno ha pubblicato un ramo che la sorgente non ha.
    (cd "$lav" && git push -q "$t/dest.git" nuovo:estraneo)
    (cd "$t" && "$s" "$t/sorgente.git" "$t/dest.git") >/dev/null 2>&1; rc=$?
    uguale "secondo allineamento (riscritture, cancellazioni, aggiunte): codice 0" 0 "$rc"
    uguale "secondo allineamento: destinazione uguale alla sorgente" "$(riferimenti "$t/sorgente.git")" "$(riferimenti "$t/dest.git")"
    (cd "$t" && "$s" "$t/sorgente.git" "$t/dest.git") >/dev/null 2>&1; rc=$?
    uguale "rilanciato senza cambiamenti: codice 0" 0 "$rc"
    uguale "nessun riferimento estraneo sulla destinazione" "" "$(altri_riferimenti "$t/dest.git")"
    rm -rf "$t"
}

# ---- Problema 2 -------------------------------------------------------------
P2_FILE=credenziali.env
p2_blob() { # gli identificativi delle tre versioni del file segreto
    printf 'DB_USER=magazzino\nDB_PASSWORD=Sup3rS3greta!\n' | git -C "$1" hash-object --stdin
    printf 'DB_USER=magazzino\nDB_PASSWORD=Sup3rS3greta!\nDB_HOST=db-sviluppo\n' | git -C "$1" hash-object --stdin
    printf 'DB_USER=magazzino\nDB_PASSWORD=Anc0raP1uS3greta?\n' | git -C "$1" hash-object --stdin
}
p2() {
    local r=$L/p2 rif b rimasti=0
    echo "Problema 2 — Un file da cancellare dalla storia"
    if ! e_repo "$r"; then boccia "esiste il repository $r" "lancia ./prepara.sh 01 2"; return; fi
    for rif in master devel v0.1; do
        if ! git -C "$r" rev-parse -q --verify "$rif^{commit}" >/dev/null; then
            boccia "$rif esiste ancora" "il ramo o l'etichetta $rif non c'è più: non andava cancellato"
            continue
        fi
        uguale "$rif: nessun commit raggiungibile contiene $P2_FILE" "" \
            "$(git -C "$r" log --format='%h %s' "$rif" -- "$P2_FILE")"
    done
    uguale "master: file nell'ultimo commit" "README.md app.conf avvia.sh" "$(git -C "$r" ls-tree --name-only master | xargs)"
    uguale "devel: file nell'ultimo commit" "README.md app.conf avvia.sh dev.conf" "$(git -C "$r" ls-tree --name-only devel | xargs)"
    uguale "v0.1: file del commit etichettato" "README.md app.conf avvia.sh" "$(git -C "$r" ls-tree --name-only 'v0.1^{commit}' | xargs)"
    uguale "master: i messaggi dei commit sono tutti al loro posto" \
        "Porta configurabile|Nuova password e note sull'avvio|Aggiunto script di avvio|Configurazione dell'applicazione|Primo commit: README" \
        "$(git -C "$r" log --format=%s master | paste -sd'|')"
    uguale "app.conf di master è intatto" "$(printf '[server]\nporta = 8081')" "$(git -C "$r" show master:app.conf 2>/dev/null)"
    uguale "nessun riferimento (rami, etichette, copie di sicurezza) raggiunge ancora $P2_FILE" "" \
        "$(git -C "$r" for-each-ref --format='%(refname)' | while read -r rif; do
            git -C "$r" log --format=%H -n1 "$rif" -- "$P2_FILE" | grep -q . && echo "$rif"; done)"
    while read -r b; do
        git -C "$r" cat-file -e "$b" 2>/dev/null && rimasti=$((rimasti + 1))
    done < <(p2_blob "$r")
    if ((rimasti == 0)); then
        passa "le password non sono più recuperabili dal database degli oggetti"
    else
        boccia "le password non sono più recuperabili dal database degli oggetti" \
            "$rimasti versioni di $P2_FILE sono ancora in .git/objects: chi tiene in vita un oggetto che nessun ramo raggiunge più?"
    fi
    controlla "niente modifiche lasciate a metà" "guarda git status" pulito "$r"
}

# ---- Problema 3 -------------------------------------------------------------
p3() {
    local r=$L/p3 m p1 p2 atteso
    echo "Problema 3 — Vince l'altro ramo"
    if ! e_repo "$r"; then boccia "esiste il repository $r" "lancia ./prepara.sh 01 3"; return; fi
    uguale "sei sul ramo master" "master" "$(git -C "$r" symbolic-ref --short HEAD 2>/dev/null)"
    if [[ -n $(git -C "$r" rev-list --merges -n1 master) ]] && [[ $(git -C "$r" rev-list --parents -n1 master | wc -w) == 3 ]]; then
        passa "l'ultimo commit di master è un merge"
    else
        boccia "l'ultimo commit di master è un merge" "il merge di feature in master va concluso con un commit di merge"
        return
    fi
    read -r p1 p2 < <(git -C "$r" rev-list --parents -n1 master | cut -d' ' -f2-)
    uguale "primo genitore: il vecchio master" "Log dedicato al magazzino" "$(git -C "$r" log -n1 --format=%s "$p1")"
    uguale "secondo genitore: feature" "$(git -C "$r" rev-parse feature)" "$p2"
    atteso=$(printf '[server]\nporta = 9090\nhost = 0.0.0.0\ntimeout = 30\n\n[database]\nnome = magazzino_v2\nutente = app\n\n[log]\nlivello = info\nfile = /var/log/magazzino.log')
    uguale "config.ini: nelle righe contese vince feature, il resto di master resta" "$atteso" "$(git -C "$r" show master:config.ini)"
    uguale "i file nuovi di feature ci sono" "NOTE-feature.txt README.md config.ini" "$(git -C "$r" ls-tree --name-only master | xargs)"
    controlla "nessun merge a metà, niente da aggiungere o committare" "guarda git status" pulito "$r"
}

# ---- Problema 4 -------------------------------------------------------------
p4() {
    local r=$L/p4 p1 p2 s=$L/sessione-p4.txt
    echo "Problema 4 — foo.yaml"
    if ! e_repo "$r"; then boccia "esiste il repository $r" "lancia ./prepara.sh 01 4"; return; fi
    controlla "sessione-p4.txt mostra il conflitto su foo.yaml" \
        "registra in $s il primo merge, quello che va in conflitto" sessione_con_conflitto "$s"
    uguale "sei sul ramo master" "master" "$(git -C "$r" symbolic-ref --short HEAD 2>/dev/null)"
    if [[ $(git -C "$r" rev-list --parents -n1 master | wc -w) != 3 ]]; then
        boccia "l'ultimo commit di master è il merge di devel" "il merge va concluso, con l'opzione che risolve da sola"
        return
    fi
    read -r p1 p2 < <(git -C "$r" rev-list --parents -n1 master | cut -d' ' -f2-)
    uguale "primo genitore: il vecchio master" "Indentazione a due spazi (master)" "$(git -C "$r" log -n1 --format=%s "$p1")"
    uguale "secondo genitore: devel" "$(git -C "$r" rev-parse devel)" "$p2"
    controlla "nessun marcatore di conflitto in foo.yaml" "il conflitto si risolve con un'opzione, non a mano" senza_marcatori "$r" master
    controlla "nessun merge a metà, niente da aggiungere o committare" "guarda git status" pulito "$r"
    if [[ -s $L/risposte-p4.md ]] && (($(wc -w <"$L/risposte-p4.md") >= 40)); then
        passa "risposte-p4.md contiene la tua risposta (la giudichiamo insieme)"
    else
        boccia "risposte-p4.md contiene la tua risposta (la giudichiamo insieme)" \
            "scrivi in $L/risposte-p4.md se conviene evitare questi conflitti, quando e perché (almeno qualche riga)"
    fi
}

stato() {
    local p
    for p in p1 p2 p3 p4 pBonus; do
        if e_repo "$L/$p"; then printf '%s  repository presente\n' "$p"; else printf '%s  —\n' "$p"; fi
    done
    for p in remoti/secondo.git sessione-p1.txt sessione-p4.txt risposte-p4.md allinea.sh; do
        [[ -e $L/$p ]] && printf '%s  presente\n' "$p"
    done
    return 0
}

case ${1:-} in
    stato) stato; exit 0 ;;
    01) ;;
    *) echo "Uso: $0 01 [1|2|3|4|Bonus|BonusS|BonusA] | stato" >&2; exit 2 ;;
esac
case ${2:-tutti} in
    1) p1 ;; 2) p2 ;; 3) p3 ;; 4) p4 ;; [Bb]onus) pBonus ;; [Bb]onus[Ss]) pBonusS ;; [Bb]onus[Aa]) pBonusA ;;
    tutti) p1; echo; p2; echo; p3; echo; p4; echo; pBonus ;;
    *) echo "Problema sconosciuto: $2" >&2; exit 2 ;;
esac
echo
echo "Passate: $PASSATE  Fallite: $FALLITE"
((FALLITE == 0))
