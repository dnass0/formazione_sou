# Manuale dei comandi

Tutti i comandi incontrati dall'inizio del corso (15/10/2026) a oggi: a cosa servono, come si scrivono, le opzioni usate, esempi eseguiti davvero e gli errori già fatti, da non rifare.
Si aggiorna a ogni sessione, come il glossario.

| Se… | Vai a |
|---|---|
| sai cosa vuoi ottenere, ma non con quale comando | [Cosa voglio fare](#cosa-voglio-fare) |
| ricordi il nome del comando | [Indice alfabetico](#indice-alfabetico) |
| vuoi ripassare un argomento intero | le sezioni per tema, da [Documentazione](#documentazione) in poi |
| vuoi capire come funziona sotto | il [libro](README.md): ogni voce rimanda al capitolo giusto |
| vuoi sapere da dove viene una parola | il [glossario](glossario.md) |

## Come si legge una voce

Comandi e opzioni sono **in ordine di utilità**: in cima ciò che serve più spesso.

- **Forma:** come si scrive il comando. `[ ]` racchiude le parti facoltative, `…` segna quelle che si possono ripetere: non si scrivono.
- **Opzioni:** «Per esteso» è il nome lungo da cui viene la lettera; — vuol dire che il manuale non lo indica.
- **Esempi:** le righe che iniziano con `$` sono comandi (il `$` è il prompt, non si scrive); le altre sono l'output. `…` sta per output tagliato: una o più righe, o il resto della riga. Ciò che segue `#` è un commento: la shell lo ignora.
- **Attenzione:** errori fatti davvero, o a cui l'esempio porta facilmente.
- **Manuale:** dove leggerlo nella documentazione della VM. Le righe valgono con la pagina larga 80 colonne: `MANWIDTH=80 man ls`. Dentro `man`, `174g` salta alla riga 174 e `/parola` cerca.
- **°** accanto a un nome o all'inizio di una voce: visto in una spiegazione, mai lanciato finora.

Gli esempi sono stati eseguiti il 28/12/2026 su Rocky Linux 9.8 con i messaggi in italiano; quelli di Git sono in inglese, come sul Mac. Date, PID, inode e indirizzi da te saranno diversi.

## Cosa voglio fare

Righe pronte da adattare: cambia nomi, percorsi e numeri. La terza colonna porta alla spiegazione.

**Orientarsi e trovare aiuto**

| Voglio… | Riga | Voce |
|---|---|---|
| sapere su quale macchina sono, e con quale utente | `hostname; whoami` | [hostname](#hostname), [whoami](#whoami) |
| trovare un comando di cui non ricordo il nome | `apropos parola` | [apropos](#apropos) |
| capire se un nome è un programma o un comando interno | `type nome` | [type](#type) |
| leggere la spiegazione di un'opzione (qui `-t`) | dentro `man`: `/^ *-t` | [man](#man) |
| conoscere il formato di un file di configurazione | `man 5 nome` | [man](#man) |
| sapere la versione del kernel | `uname -r` | [uname](#uname) |
| sapere quanta memoria è disponibile | `free -m` | [free](#free) |

**File e cartelle**

| Voglio… | Riga | Voce |
|---|---|---|
| vedere i file modificati per ultimi | `ls -lt \| head` | [ls](#ls) |
| trovare un file per nome, senza messaggi d'errore | `find / -name '*.log' 2> /dev/null` | [find](#find) |
| trovare i file più grandi di 100 MiB | `find / -type f -size +100M 2> /dev/null` | [find](#find) |
| vedere i dieci file più grandi | `find / -ls 2> /dev/null \| awk '{ print $7 " " $NF }' \| sort -nr \| head` | [find](#find), [awk](#awk) |
| trovare i file non modificati da oltre 30 giorni | `find . -type f -mtime +30` | [find](#find) |
| lanciare un comando su tutti i file trovati | `find . -name '*.tmp' -exec ls -l {} +` | [find](#find) |
| copiare una cartella conservando permessi e date | `cp -a origine copia` | [cp](#cp) |
| creare più cartelle una dentro l'altra | `mkdir -p a/b/c` | [mkdir](#mkdir) |
| leggere i permessi in lettere e in ottale | `stat -c '%A %a %n' file` | [stat](#stat) |
| arrivare al file vero dietro uno o più link | `readlink -f percorso` | [readlink](#readlink) |
| sapere quanto spazio resta | `df -h` | [df](#df) |
| scoprire quale cartella occupa più spazio ° | `sudo du -h -d 1 /var \| sort -h` | [du](#du) |

**Testo**

| Voglio… | Riga | Voce |
|---|---|---|
| cercare una parola in tutti i file di una cartella | `grep -Rni parola cartella` | [grep](#grep) |
| vedere solo le righe che **non** contengono qualcosa | `grep -v parola file` | [grep](#grep) |
| contare le righe che contengono qualcosa | `grep -c parola file` | [grep](#grep) |
| stampare la riga 5, o quelle da 10 a 20 | `sed -n '5p' file`, `sed -n '10,20p' file` | [sed](#sed) |
| estrarre una colonna separata da `:` | `cut -d : -f 1 file` | [cut](#cut) |
| estrarre una colonna allineata con spazi | `awk '{ print $2 }' file` | [awk](#awk) |
| filtrare per il valore di una colonna | `awk -F : '$3 == "fermo" { print $1 }' file` | [awk](#awk) |
| ordinare per la quarta colonna, i più grandi in alto | `sort -t : -k 4 -n -r file` | [sort](#sort) |
| prendere la versione più recente di un elenco | `sort -V file \| tail -n 1` | [sort](#sort) |
| sostituire un testo dentro un file | `sed -i 's/vecchio/nuovo/g' file` | [sed](#sed) |
| togliere il commento a una riga di configurazione | `sudo sed -i 's/^#Nome/Nome/' file` | [sed](#sed) |
| scoprire caratteri invisibili | `od -c file` | [od](#od) |

**Shell e script**

| Voglio… | Riga | Voce |
|---|---|---|
| salvare il risultato in un file, o aggiungerlo in fondo | `comando > file`, `comando >> file` | [Redirezioni](#redirezioni) |
| buttare via gli errori | `comando 2> /dev/null` | [Redirezioni](#redirezioni) |
| salvare risultato ed errori insieme | `comando > file 2>&1` | [Redirezioni](#redirezioni) |
| eseguire B solo se A riesce | `A && B` | [Collegare i comandi](#collegare-i-comandi) |
| mettere l'output di un comando in una variabile | `righe=$(wc -l < file)` | [Variabili](#variabili) |
| ripetere qualcosa dieci volte | `for i in $(seq 1 10); do echo "$i"; done` | [for](#for) |
| aggiungere una riga a un file solo se manca | `if ! grep -q 'testo' file; then echo 'riga' >> file; fi` | [if](#if) |
| fermare lo script al primo errore | `set -e` | [set](#set) |
| vedere cosa esegue uno script, passo per passo | `bash -x script.sh` | [bash](#bash) |
| trovare gli errori di uno script senza lanciarlo | `shellcheck script.sh` | [shellcheck](#shellcheck) |
| usare la data in un nome | `date +%Y%m%d` | [date](#date) |

**Utenti e permessi**

| Voglio… | Riga | Voce |
|---|---|---|
| rendere uno script eseguibile solo per me | `chmod u+x script.sh` | [chmod](#chmod) |
| impostare permessi esatti | `chmod 750 file` | [chmod](#chmod) |
| creare un utente e dargli una password | `sudo useradd anna`, `sudo passwd anna` | [useradd](#useradd) |
| aggiungere un utente a un gruppo | `sudo usermod -aG docker anna` | [usermod](#usermod) |
| vedere a quali gruppi appartiene | `id anna` | [id](#id) |
| far scadere la password ogni 90 giorni | `sudo chage -M 90 anna` | [chage](#chage) |

**Pacchetti e servizi**

| Voglio… | Riga | Voce |
|---|---|---|
| installare senza domande | `sudo dnf -y install httpd` | [dnf](#dnf) |
| sapere quale pacchetto installare per avere un file | `dnf provides /usr/bin/crontab` | [dnf](#dnf) |
| sapere di quale pacchetto è un file che ho | `rpm -qf /usr/bin/passwd` | [rpm](#rpm) |
| trovare i file di configurazione di un pacchetto | `rpm -qc sudo` | [rpm](#rpm) |
| avviare un servizio adesso e a ogni accensione | `sudo systemctl enable --now httpd` | [systemctl](#systemctl) |
| capire perché un servizio non parte | `systemctl status httpd` | [systemctl](#systemctl) |
| cercare un processo | `ps -ef \| grep nome` | [ps](#ps) |
| eseguire un comando a orari fissi | `crontab -e` | [crontab](#crontab) |

**Dischi**

| Voglio… | Riga | Voce |
|---|---|---|
| vedere dischi, partizioni e volumi | `lsblk` | [lsblk](#lsblk) |
| sapere se una cartella è un punto di montaggio | `findmnt /cartella` | [findmnt](#findmnt) |
| dare più spazio a un volume LVM | `sudo lvextend -r -L +5G /dev/gruppo/volume` | [la ricetta](#ingrandire-un-volume-con-lvm) |

**Rete e accesso remoto**

| Voglio… | Riga | Voce |
|---|---|---|
| conoscere il mio indirizzo | `ip -br addr` | [ip](#ip) |
| vedere quali porte sono in ascolto, e di quale programma | `sudo ss -tlnp` | [ss](#ss) |
| provare se una porta risponde | `nc HOST PORTA < /dev/null && echo aperta` | [nc](#nc) |
| provare se un sito risponde, e come | `curl -v http://HOST/` | [curl](#curl) |
| aprire l'HTTP nel firewall, per sempre | `sudo firewall-cmd --permanent --add-service=http`, poi `sudo firewall-cmd --reload` | [firewall-cmd](#firewall-cmd) |
| entrare in un server senza password | `ssh-keygen -t ed25519`, poi `ssh-copy-id utente@host` | [ssh-keygen](#ssh-keygen), [ssh-copy-id](#ssh-copy-id) |
| copiare un file su un server | `scp file utente@host:` | [scp](#scp) |
| far leggere a `httpd` un file che dà `403` per l'etichetta | `sudo restorecon -R /var/www/html` | [restorecon](#restorecon) |

**Git, Vagrant e Docker**

| Voglio… | Riga | Voce |
|---|---|---|
| sapere cosa è cambiato | `git status`, `git diff` | [git status](#git-status), [git diff](#git-diff) |
| mandare un ramo nuovo al remoto | `git push -u origin main` | [git push](#git-push) |
| vedere la storia con i rami | `git log --oneline --graph --all` | [git log](#git-log) |
| rivedere un file com'era un commit fa | `git show HEAD~1:file` | [git show](#git-show) |
| tirarmi indietro da un merge in conflitto | `git merge --abort` | [git merge](#git-merge) |
| ritrovare un commit perso | `git reflog` | [git reflog](#git-reflog) |
| smettere di seguire un file, tenendolo sul disco | `git rm --cached file` | [git rm](#git-rm) |
| applicare una modifica al `Vagrantfile` | `vagrant reload` | [vagrant](#vagrant) |
| rilanciare lo script di configurazione | `vagrant provision` | [vagrant](#vagrant) |
| lanciare un comando in una macchina senza entrarci | `vagrant ssh web -c 'docker ps'` | [vagrant](#vagrant) |
| vedere le macchine di tutte le cartelle | `vagrant global-status --prune` | [vagrant](#vagrant) |
| tenere acceso un servizio in un container | `docker run -d --name web -p 8081:80 httpd` | [docker run](#docker-run) |
| aprire una shell in un container usa e getta | `docker run --rm -it ubuntu bash` | [docker run](#docker-run) |
| vedere anche i container fermi | `docker ps -a` | [docker](#docker) |
| fermare e cancellare un container | `docker stop web`, poi `docker rm web` | [docker](#docker) |

## Indice alfabetico

Il segno ° indica i comandi visti in una spiegazione ma mai lanciati.

**A** [alias](#alias) ° · [apropos](#apropos) · [awk](#awk)

**B** [basename](#basename) · [bash](#bash)

**C** [cat](#cat) · [cd](#cd) · [chage](#chage) · [chgrp](#chgrp) · [chmod](#chmod) · [chown](#chown) ° · [chpasswd](#chpasswd) · [clear](#clear) · [cp](#cp) · [crontab](#crontab) · [curl](#curl) · [cut](#cut)

**D** [date](#date) · [declare](#declare) · [df](#df) · [dnf](#dnf) · [docker](#docker) · [docker run](#docker-run) · [dpkg](#dpkg) · [du](#du) °

**E** [echo](#echo) · [egrep](#grep) · [env](#env) · [exec](#exec) · [exit](#exit) · [export](#export)

**F** [false](#true-false) · [fdisk](#fdisk) · [find](#find) · [findmnt](#findmnt) · [firewall-cmd](#firewall-cmd) · [for](#for) · [free](#free)

**G** [getent](#getent) ° · [git add](#git-add) · [git branch](#git-branch) · [git clone](#git-clone) · [git commit](#git-commit) · [git config](#git-config) · [git diff](#git-diff) · [git fetch](#git-fetch) · [git filter-branch](#git-filter-branch) · [git for-each-ref](#riferimenti-per-gli-script) · [git gc](#riferimenti-per-gli-script) · [git help](#git) · [git init](#git-init) · [git log](#git-log) · [git ls-remote](#git-ls-remote) · [git merge](#git-merge) · [git pull](#git-pull) · [git push](#git-push) · [git reflog](#git-reflog) · [git remote](#git-remote) · [git reset](#git-reset) · [git rm](#git-rm) · [git show](#git-show) · [git show-ref](#riferimenti-per-gli-script) · [git status](#git-status) · [git switch](#git-switch) · [git update-ref](#riferimenti-per-gli-script) · [grep](#grep) · [groupadd](#groupadd)

**H** [hash](#hash) ° · [head](#head) · [help](#help) · [hostname](#hostname) · [hostnamectl](#hostnamectl) °

**I** [id](#id) · [if](#if) · [ifconfig](#ifconfig-route-mac) · [info](#info) · [ip](#ip)

**J** [journalctl](#journalctl) °

**K** [kill](#kill)

**L** [less](#less) · [let](#let) · [ln](#ln) · [ls](#ls) · [lsblk](#lsblk) · [lscpu](#lscpu) · [lsmod](#lsmod) · [lsof](#lsof) ° · [lvextend](#lvextend) · [LVM (ricetta)](#ingrandire-un-volume-con-lvm)

**M** [man](#man) · [matchpathcon](#matchpathcon) · [mkdir](#mkdir) · [mkfs](#mkfs) · [mkfs.ext4](#mkfs) · [mkfs.xfs](#mkfs) · [mkswap](#mkswap) · [modinfo](#modinfo) · [mount](#mount) · [mv](#mv)

**N** [nc](#nc) · [ncat](#nc) · [newusers](#useradd) · [nproc](#nproc)

**O** [od](#od)

**P** [parted](#parted) · [passwd](#passwd) · [ping](#ping) · [printenv](#printenv) · [printf](#printf) · [ps](#ps) · [pvcreate](#pvcreate) · [pwd](#pwd)

**R** [read](#read) · [readlink](#readlink) · [resize2fs](#resize2fs) · [restorecon](#restorecon) · [rm](#rm) · [route](#ifconfig-route-mac) · [rpm](#rpm)

**S** [scp](#scp) · [script](#script) · [sed](#sed) · [seq](#seq) · [set](#set) · [shellcheck](#shellcheck) · [sleep](#sleep) · [sort](#sort) · [source](#source) ° · [ss](#ss) · [ssh](#ssh) · [ssh-add](#ssh-add) · [ssh-agent](#ssh-agent) · [ssh-copy-id](#ssh-copy-id) · [ssh-keygen](#ssh-keygen) · [stat](#stat) · [su](#su) · [sudo](#sudo) · [systemctl](#systemctl)

**T** [tac](#tac) · [tail](#tail) · [test](#test) · [touch](#touch) · [tr](#tr) ° · [trap](#trap) · [true](#true-false) · [type](#type)

**U** [umask](#umask) · [umount](#umount) · [uname](#uname) · [unset](#unset) · [update-alternatives](#update-alternatives) ° · [useradd](#useradd) · [usermod](#usermod)

**V** [vagrant](#vagrant) · [VBoxManage](#vboxmanage) · [vgextend](#vgextend) · [vim](#vim) · [vimtutor](#vim) · [vipw](#vipw) ° · [visudo](#visudo) °

**W** [wait](#wait) · [wc](#wc) · [whatis](#whatis) · [whoami](#whoami)

**X** [xargs](#xargs) · [xfs_growfs](#xfs_growfs)

**Simboli** `>` `>>` `2>` `<`: [Redirezioni](#redirezioni) · `|` `&&` `||` `;` `&` `{ }`: [Collegare i comandi](#collegare-i-comandi) · `$x` `$( )` `$?`: [Variabili](#variabili) · `[ ]` `[[ ]]`: [test](#test)

## I file degli esempi

Quasi tutti gli esempi usano una cartella di prova. Per rifarli, creala sulla VM incollando queste righe (`>` crea il file, `>>` aggiunge in fondo):

```
mkdir -p ~/prova/progetto/bozze
cd ~/prova
echo 'web:80:attivo:512'     > servizi.txt
echo 'db:5432:attivo:2048'  >> servizi.txt
echo 'cache:6379:fermo:256' >> servizi.txt
echo 'posta:25:attivo:128'  >> servizi.txt
echo '09:00:01 INFO avvio completato'     > diario.log
echo '09:00:07 ERRORE disco quasi pieno' >> diario.log
echo '09:01:12 INFO accesso di anna'     >> diario.log
echo '09:02:40 errore rete assente'      >> diario.log
echo '09:03:05 AVVISO memoria al 91%'    >> diario.log
touch -t 202601011200 vecchio.txt
```

- `servizi.txt` è una tabella finta con quattro campi separati da `:`: nome, porta, stato, memoria in MB.
- `diario.log` è un log finto: ora, livello, messaggio.
- `vecchio.txt` è vuoto, con la data del 1° gennaio 2026.

## Leggere una riga di comando

Quando premi Invio lavorano due programmi, uno dopo l'altro:

1. **bash** divide la riga in parole (dove trova spazi), sostituisce ciò che riconosce (`*.txt`, `$HOME`, `$(date)`), prepara le redirezioni (`>`, `<`, `2>`) e cerca il comando;
2. il **comando** parte e riceve le parole già pronte. Non sa se c'erano virgolette, un asterisco o un `> file`. (I comandi interni, come `cd`, li esegue bash stessa.)

```
grep   -n -i   errore   diario.log
│      │       │        │
│      │       │        └─ argomento: dove cercare
│      │       └─ argomento: cosa cercare
│      └─ opzioni: come farlo (numero di riga, maiuscole indifferenti)
└─ comando: quale programma lanciare
```

| Pezzo | Esempio | Significato |
|---|---|---|
| opzione corta | `-n` | un trattino e una lettera; più lettere si possono unire: `-n -i` = `-ni` |
| opzione lunga | `--line-number` | due trattini e una parola: è il nome intero di un'opzione, spesso di una corta |
| opzione con un valore | `-n 5`, `-n5`, `--lines=5` | il valore viene subito dopo l'opzione che lo vuole |
| sottocomando | `git commit`, `dnf install` | il programma ne contiene tanti, ognuno con le sue opzioni e il suo aiuto |
| fine delle opzioni | `--` | ciò che segue è un argomento, anche se comincia con un trattino |

**La riga SYNOPSIS del `man`** (*SINTASSI*, *SINOSSI*) dice la stessa cosa in forma compatta. Per `cp`: `cp [OPTION]... SOURCE... DIRECTORY`.

| Scrittura | Vuol dire |
|---|---|
| `[OPTION]` | facoltativo: si può omettere |
| `SOURCE...` | si può ripetere: uno o più |
| `a \| b` | uno dei due, non entrambi |
| `NOME`, `<nome>` | un segnaposto: al suo posto scrivi un valore tuo, senza `<` e `>` |

**Com'è andata.** Ogni comando finisce lasciando un numero, il *codice di uscita*, che si legge subito dopo con `echo $?`: `0` è riuscito, qualunque altro numero no. Il significato dei numeri diversi da 0 cambia da comando a comando ed è nel suo `man` (*EXIT STATUS*). Due li dà bash: `126` se il file c'è ma non è eseguibile, `127` se il comando non esiste.

**Teoria:** [come bash legge una riga](09-scripting-bash.md#1-come-bash-legge-una-riga), [come trova un comando](09-scripting-bash.md#7-come-bash-trova-ed-esegue-un-comando).

## Documentazione

**EX200:** *Locate, read, and use system documentation including man, info, and files in /usr/share/doc*. All'esame non c'è internet: ci sono solo questi comandi.

```
Conosci il nome del comando?
├─ sì → type nome
│       ├─ comando interno di bash   → help nome
│       └─ programma                 → nome --help (in breve), man nome (tutto)
└─ no → apropos parola               cerca fra le pagine man, in inglese
        help -d '*' | grep parola    cerca fra i comandi interni
```

### man

*Manual*: apre la pagina di manuale di un comando, di un file di configurazione o di una funzione.

**Forma:** `man [opzioni] [sezione] pagina`

In `man 5 passwd`, `5` è la sezione e `passwd` la pagina. Le sezioni che servono di più: **1** comandi, **5** file di configurazione, **7** panoramiche, **8** comandi di amministrazione.

| Opzione | Per esteso | Cosa fa |
|---|---|---|
| `N pagina` | sezione | apre la pagina di quella sezione |
| `-k parola` | *apropos* | cerca la parola nei nomi e nelle descrizioni: è [apropos](#apropos) |
| `-f nome` | *whatis* | mostra la descrizione breve: è [whatis](#whatis) |
| `-K parola` ° | *global-apropos* | cerca nel testo di tutte le pagine: lento |
| `-S lista` ° | *sections* | cerca solo nelle sezioni della lista, in quell'ordine |

Tasti dentro la pagina (sono quelli di [less](#less)):

| Tasto | Cosa fa |
|---|---|
| `/parola` | cerca in avanti; `n` va alla prossima, `N` alla precedente |
| `?parola` | cerca all'indietro |
| `174g` | salta alla riga 174; `g` da solo all'inizio, `G` alla fine |
| `q` | esce |

**Trovare un'opzione al primo colpo.** Cercare `/-t` si ferma ovunque `-t` sia nominata. `/^ *-t` cerca invece una riga che *comincia* con spazi e poi `-t`: è il punto in cui l'opzione è spiegata.

**Attenzione**
- Senza numero si apre la prima pagina trovata: `man passwd` è il comando, `man 5 passwd` il file `/etc/passwd`.
- `man cd` apre la pagina di tutti i comandi interni di bash insieme. Per uno solo: `help cd`.
- Un programma ha quasi sempre anche `--help`: più breve del `man`, spesso basta. Se scorre via: `docker run --help | less`.

**Manuale:** `man man` › *DESCRIZIONE*, riga 29 per le sezioni; `man man` › *OPZIONI*, riga 400. `-K` è solo in `man --help` e nella pagina inglese (`LANG=C man man`): quella italiana è più vecchia

**Teoria:** [la documentazione locale](03-shell-strumenti-essenziali.md#7-la-documentazione-locale)

### apropos

Dal francese *à propos*, «a proposito di»: cerca una parola nei nomi e nelle descrizioni brevi delle pagine di manuale. È `man -k`.

**Forma:** `apropos [opzioni] parola…`

| Opzione | Per esteso | Cosa fa |
|---|---|---|
| `-a` | *and* | vuole **tutte** le parole; senza, ne basta una |

```
$ apropos -a password expiry
chage (1)            - change user password expiry information
```

**Attenzione**
- Le descrizioni sono quasi tutte in inglese: cerca parole inglesi.
- Non conosce i comandi interni di bash: per quelli `help -d '*' | grep parola`.

**Manuale:** `man apropos` › *DESCRIZIONE*, riga 10; `-a` è solo in `apropos --help`

### whatis

*What is*, «che cos'è»: la descrizione di una riga e le sezioni in cui esiste una pagina con quel nome. È `man -f`.

```
$ whatis printf
printf (1)           - format and print data
printf (3)           - formatted output conversion
```

Il numero fra parentesi è la sezione da scrivere dopo `man`: `man 1 printf` è il comando, `man 3 printf` la funzione del linguaggio C.

**Manuale:** `man whatis` › *DESCRIZIONE*, riga 9

### help

L'aiuto dei comandi **interni** di bash (`cd`, `export`, `read`…), che non hanno una pagina `man` propria.

**Forma:** `help [opzioni] [nome]`

| Opzione | Per esteso | Cosa fa |
|---|---|---|
| `-d` | *description* | solo la descrizione breve |

```
$ help -d trap
trap - Trap signals and other events.
$ help -d '*' | grep signal
kill - Send a signal to a job.
trap - Trap signals and other events.
```

`'*'` fra apici arriva a `help`, che lo legge come «tutti i nomi»; senza apici bash lo sostituirebbe con i file della cartella.

**Manuale:** `man bash` › *SHELL BUILTIN COMMANDS*, riga 4976

### type

Dice che cosa lancerebbe bash se scrivessi quel nome. È il primo passo per sapere dove cercare l'aiuto.

**Forma:** `type [opzioni] nome…`

| Opzione | Per esteso | Cosa fa |
|---|---|---|
| `-a` | *all* | tutte le possibilità, non solo la prima |

```
$ type cd stat if
cd è un comando interno di shell
stat è /usr/bin/stat
if è una parola chiave di shell
$ type -a echo
echo è un comando interno di shell
echo è /usr/bin/echo
```

Comando interno o parola chiave: `help nome`. Percorso di un file: `man nome`.

**Manuale:** `man bash` › *SHELL BUILTIN COMMANDS*, riga 6013

**Teoria:** [l'ordine di ricerca](09-scripting-bash.md#71-lordine-di-ricerca)

### less

Mostra un testo una schermata alla volta. È il programma con cui `man` fa vedere le pagine: i tasti sono gli stessi ([man](#man)).

**Forma:** `less file` oppure `comando | less`

```
docker run --help | less
```

**Manuale:** `man less` › *COMMANDS*, riga 197 (cerca `/pattern`)

### info

I manuali del progetto GNU, più lunghi e discorsivi delle pagine `man`: utili quando il `man` è troppo secco. `q` esce.

```
info sed
info coreutils "test invocation"
```

La seconda riga ° apre un nodo preciso (*test invocation*) del manuale di un pacchetto (*coreutils*).

**Manuale:** `man info` › *DESCRIPTION*, riga 9

## File e cartelle

**EX200:** *Create, delete, copy, and move files and directories*; *Create hard and soft links*.

### ls

*List*: elenca il contenuto di una cartella, o le informazioni di un file.

**Forma:** `ls [opzioni] [file o cartella]…` (senza argomenti: la cartella corrente)

| Opzione | Per esteso | Cosa fa |
|---|---|---|
| `-l` | *long* | una riga per elemento, con permessi, proprietario, dimensione e data |
| `-a` | *all* | anche gli elementi nascosti (il nome comincia con `.`) |
| `-t` | *time* | in ordine di data di modifica, il più recente in alto |
| `-d` | *directory* | la cartella stessa, non il suo contenuto |
| `-i` | *inode* | il numero di inode prima di ogni nome |
| `-u` | — | usa la data di ultimo **accesso** al posto di quella di modifica: `-ltu` la mostra e ordina |
| `-Z` | *context* | l'etichetta SELinux |
| `-U` | — | nessun ordine: come i nomi stanno scritti nella cartella |

Come si legge una riga di `ls -l`:

```
-rw-r--r--. 1 dnasso dnasso 79 28 dic 16.39 servizi.txt
│└───┬───┘  │ │      │      │  └────┬─────┘ └─ nome
│    │      │ │      │      │       └─ ultima modifica del contenuto
│    │      │ │      │      └─ dimensione in byte
│    │      │ │      └─ gruppo
│    │      │ └─ proprietario
│    │      └─ quanti nomi (hard link) ha il file
│    └─ permessi di proprietario, gruppo, altri
└─ tipo: - file, d cartella, l link simbolico, b disco, c dispositivo a caratteri
```

```
$ ls -lt
totale 8
-rw-r--r--. 1 dnasso dnasso 155 28 dic 16.39 diario.log
drwxr-xr-x. 3 dnasso dnasso  19 28 dic 16.39 progetto
-rw-r--r--. 1 dnasso dnasso  79 28 dic 16.39 servizi.txt
-rw-r--r--. 1 dnasso dnasso   0  1 gen  2026 vecchio.txt
$ ls -ld progetto
drwxr-xr-x. 3 dnasso dnasso 19 28 dic 16.39 progetto
$ ls -t | head -n 1
diario.log
```

**Attenzione**
- `-t` ordina per ultima **modifica**, non per data di creazione.
- Con `-l` la prima riga è `totale …`: `ls -lt | head -n 3` mostra due elementi, non tre. Senza `-l` quella riga non c'è.
- `ls -l progetto` elenca ciò che sta **dentro**; per i permessi della cartella serve `-d`.

**Manuale:** `man ls` › *DESCRIPTION*, riga 113 (cerca `^ *-l`) · `man ls` › *DESCRIPTION*, riga 174 (cerca `sort by time`)

**Teoria:** [leggere `ls -l`](05-permessi.md#2-leggere-ls--l), [le date di un file](04-file-system-inode-link.md#7-le-date-di-un-file)

### cd

*Change directory*: cambia la cartella corrente della shell. È un comando interno.

| Scrittura | Dove porta |
|---|---|
| `cd cartella` | in quella cartella |
| `cd` | nella tua home |
| `cd ..` | nella cartella che contiene quella corrente |
| `cd -` | dove eri prima (e ne stampa il percorso) |

**Manuale:** `help cd`; `man bash` › *SHELL BUILTIN COMMANDS*, riga 4421

### pwd

*Print working directory*: stampa il percorso completo della cartella corrente.

**Manuale:** `help pwd`; `man bash` › *SHELL BUILTIN COMMANDS*, riga 5239

### find

Cerca file visitando una cartella e tutte quelle che contiene.

**Forma:** `find [percorso…] [espressione]`

```
find   /var/log   -type f  -name '*.log'  -mtime +30   -ls
│      │          └─────────────────┬──────────────┘   │
│      │                            │                  └─ azione
│      │                            └─ test: devono essere tutti veri
│      └─ da dove partire
└─ comando
```

Per **ogni** file incontrato `find` valuta l'espressione da sinistra a destra e si ferma al primo test falso. Se arriva in fondo esegue l'azione; senza un'azione stampa il percorso.

| Test | Vero se il file… |
|---|---|
| `-name 'modello'` | ha quel nome; `*` vale qualunque testo |
| `-iname 'modello'` | come sopra, maiuscole e minuscole indifferenti |
| `-type f` | è un file normale; `d` cartella, `l` link simbolico |
| `-mtime +30` | è stato modificato più di 30 giorni fa; `-30` meno, `30` esattamente |
| `-size +10M` | è più grande di 10 MiB; `-` più piccolo. Unità: `c` byte, `k` KiB, `M` MiB, `G` GiB |
| `A -o B` | soddisfa A **oppure** B; due test affiancati valgono «e» |

| Azione | Cosa fa |
|---|---|
| `-print` | stampa il percorso: è l'azione usata se non ne scrivi altre |
| `-exec comando {} +` | lancia il comando mettendo i file trovati al posto di `{}`, tutti insieme |
| `-exec comando {} \;` | lancia il comando una volta per ogni file |
| `-delete` | cancella il file |
| `-ls` | stampa inode, permessi, dimensione e data, come `ls` |

| Dove cercare | Cosa fa |
|---|---|
| `-maxdepth N` ° | scende al massimo di N livelli |
| `-xdev` ° | non entra in altri file system |

```
$ find . -name '*.txt'
./servizi.txt
./vecchio.txt
$ find . -type f -mtime +30
./vecchio.txt
$ find . -name '*.log' -o -type d
.
./progetto
./progetto/bozze
./diario.log
$ touch 'a b.tmp' c.tmp
$ find . -name '*.tmp' -exec echo trovato {} \;
trovato ./a b.tmp
trovato ./c.tmp
$ find . -name '*.tmp' -exec echo trovato {} +
trovato ./a b.tmp ./c.tmp
$ find . -name '*.tmp' -delete
$ find / -type f -size +100M 2> /dev/null
/proc/kcore
/usr/bin/dockerd
…
```

`2> /dev/null` butta via i messaggi `Permesso negato` delle cartelle che non puoi aprire.

**Attenzione**
- Il modello va **fra apici**: senza, bash sostituisce `*.txt` con i file della cartella prima che `find` parta (`find: paths must precede expression`).
- Prima il percorso, poi i test: `find -name '*.txt' .` è un errore.
- Il modello usa i jolly della shell (`*`, `?`), non le regex, e deve corrispondere al nome **intero**: `-name log` non trova `diario.log`.
- `-o` vuole un test completo da ogni parte, e un'azione scritta in fondo vale solo per il ramo di destra.
- `-size` arrotonda per eccesso all'unità scelta: con `M`, un file di 1 byte conta 1.
- `-mtime +30` sono i file **vecchi**, non quelli degli ultimi 30 giorni. I giorni incompleti non contano: in pratica da 31 giorni in su.
- Prima di `-delete` lancia la stessa riga senza, e guarda l'elenco.

**Manuale:** `man find` › *EXPRESSION* › *TESTS*, riga 487 · `man find` › *EXPRESSION* › *TESTS*, riga 614 (cerca `-size n`) · `man find` › *EXPRESSION* › *ACTIONS*, riga 728 (cerca `-exec command`)

**Teoria:** [cercare file: `find`](03-shell-strumenti-essenziali.md#10-cercare-file-find)

### cp

*Copy*: copia file e cartelle.

**Forma:** `cp [opzioni] origine… destinazione`

Se la destinazione è una cartella che esiste, la copia va **dentro** con lo stesso nome; altrimenti la destinazione è il nome nuovo.

| Opzione | Per esteso | Cosa fa |
|---|---|---|
| `-r` | *recursive* | copia una cartella con tutto il contenuto |
| `-a` | *archive* | come `-r`, e conserva permessi, proprietario, date, link e contesto (è `-dR --preserve=all`) |
| `-d` | *no-dereference* | copia un link simbolico come link, non il file a cui punta |
| `--preserve=all` | «conserva tutto» | mantiene tutti gli attributi |
| `-i` ° | *interactive* | chiede prima di sovrascrivere |
| `--no-clobber` ° | «non distruggere» | non sovrascrive mai |
| `--backup` ° | «copia di riserva» | se il file c'è già, prima ne conserva una copia |

```
$ cp servizi.txt copia.txt
$ cp servizi.txt progetto/
$ cp progetto altro
cp: -r not specified; omitting directory 'progetto'
$ cp -r progetto altro
$ cp servizi.txt nuova/b.txt
cp: impossibile creare il file regolare 'nuova/b.txt': File o directory non esistente
$ cp -a vecchio.txt gemello.txt
$ ls -l vecchio.txt gemello.txt
-rw-r--r--. 1 dnasso dnasso 0  1 gen  2026 gemello.txt
-rw-r--r--. 1 dnasso dnasso 0  1 gen  2026 vecchio.txt
$ rm -r copia.txt altro gemello.txt progetto/servizi.txt
```

**Attenzione**
- `cp` non crea le cartelle mancanti della destinazione: prima `mkdir -p`.
- Senza opzioni sovrascrive in silenzio un file già esistente.

**Manuale:** `man cp` › *DESCRIPTION*, riga 17 (cerca `-a, --archive`)

**Teoria:** [copiare e creare cartelle](09-scripting-bash.md#11-copiare-e-creare-cartelle-cosa-succede-sotto)

### mv

*Move*: sposta o rinomina. È lo stesso lavoro: cambia il nome con cui si raggiunge il file.

**Forma:** `mv [opzioni] origine… destinazione`

```
$ echo prova > a.txt
$ mv a.txt b.txt
$ mv b.txt progetto/
$ ls progetto
bozze
b.txt
$ rm progetto/b.txt
```

La prima riga rinomina (`b.txt` non esiste), la seconda sposta (`progetto/` è una cartella).

**Attenzione:** se la destinazione è un file che esiste, viene sostituito senza avvisare.

**Manuale:** `man mv` › *DESCRIPTION*, riga 11

### rm

*Remove*: toglie un nome dalla cartella. Il contenuto sparisce quando non resta nessun nome e nessun processo tiene aperto il file. Non c'è un cestino.

**Forma:** `rm [opzioni] file…`

| Opzione | Per esteso | Cosa fa |
|---|---|---|
| `-r` | *recursive* | cancella una cartella con tutto il contenuto |
| `-f` | *force* | non chiede conferme e non si lamenta dei file che non esistono |

```
$ rm nessuno
rm: impossibile rimuovere 'nessuno': File o directory non esistente
$ rm -f nessuno
$ rm progetto
rm: impossibile rimuovere 'progetto': È una directory
```

**Attenzione**
- Per cancellare conta il permesso di scrittura sulla **cartella**, non sul file.
- `rm "$(find …)"` non funziona: con le virgolette è un nome solo, senza si spezza sugli spazi. Usa `find … -delete` o `-exec`.
- Prima di un `rm` con `*`, prova lo stesso modello con `ls`.

**Manuale:** `man rm` › *OPTIONS*, riga 51 (cerca `-r, -R`)

**Teoria:** [cosa succede quando cancelli](04-file-system-inode-link.md#6-cosa-succede-quando-cancelli-un-file)

### mkdir

*Make directory*: crea cartelle.

| Opzione | Per esteso | Cosa fa |
|---|---|---|
| `-p` | *parents* | crea anche le cartelle intermedie; se esiste già non dà errore |

```
$ mkdir a/b/c
mkdir: impossibile creare la directory "a/b/c": File o directory non esistente
$ mkdir -p a/b/c
$ mkdir a
mkdir: impossibile creare la directory "a": File già esistente
$ mkdir -p a
$ rm -r a
```

**Attenzione:** è `-p`, non `-r`: `mkdir -r` non esiste.

**Manuale:** `man mkdir` › *DESCRIPTION*, riga 18 (cerca `--parents`)

### touch

«Toccare»: porta ad adesso le date di un file; se il file non c'è, lo crea vuoto.

**Forma:** `touch [opzioni] file…`

| Opzione | Per esteso | Cosa fa |
|---|---|---|
| `-t AAAAMMGGhhmm` | — | usa quella data invece di adesso |

```
$ touch -t 197001010000 nullo
$ ls -l nullo
-rw-r--r--. 1 dnasso dnasso 0  1 gen  1970 nullo
$ rm nullo
```

`197001010000`: anno 1970, mese 01, giorno 01, ore 00, minuti 00.

**Manuale:** `man touch` › *DESCRIPTION*, riga 41 (cerca `-t STAMP`)

### ln

*Link*: dà un altro nome a un file.

**Forma:** `ln [-s] file nome-nuovo`

| Opzione | Per esteso | Cosa fa |
|---|---|---|
| (nessuna) | *hard link* | un secondo nome per lo **stesso inode**: i due nomi sono alla pari |
| `-s` | *symbolic* | un file nuovo che contiene un **percorso** |

```
$ ln servizi.txt secondo.txt
$ ls -li servizi.txt secondo.txt
109054433 -rw-r--r--. 2 dnasso dnasso 79 28 dic 16.39 secondo.txt
109054433 -rw-r--r--. 2 dnasso dnasso 79 28 dic 16.39 servizi.txt
$ ln -s servizi.txt scorciatoia
$ ls -l scorciatoia
lrwxrwxrwx. 1 dnasso dnasso 11 28 dic 16.39 scorciatoia -> servizi.txt
$ ln servizi.txt /boot/prova
ln: creazione del collegamento fisico '/boot/prova' a 'servizi.txt' non riuscita: …
$ rm secondo.txt scorciatoia
```

Stesso inode e conteggio `2` nell'hard link; il link simbolico è lungo 11 byte, le lettere di `servizi.txt`.

**Attenzione**
- Un hard link non può attraversare i file system: qui `/boot` è un'altra partizione.
- Un percorso relativo dentro un link simbolico si legge partendo dalla cartella **del link**, non da quella in cui sei: `ln -s servizi.txt progetto/link` crea un link rotto.

**Manuale:** `man ln` › *DESCRIPTION*, riga 54 (cerca `-s, --symbolic`)

**Teoria:** [hard link e link simbolici](04-file-system-inode-link.md#5-hard-link-e-link-simbolici)

### stat

Dal latino *status*: stampa tutta la scheda (inode) di un file.

**Forma:** `stat [opzioni] file…`

| Opzione | Per esteso | Cosa fa |
|---|---|---|
| `-c formato` | *format* | solo i dati richiesti: `%A` permessi in lettere, `%a` in ottale, `%n` nome |

```
$ stat servizi.txt
  File: servizi.txt
  Dim.: 79        	Blocchi: 8          Blocco di IO: 4096   file regolare
Device: 802h/2050d	Inode: 109054433   Coll.: 1
Accesso: (0644/-rw-r--r--)  Uid: ( 1000/  dnasso)   Gid: ( 1000/  dnasso)
Contesto: unconfined_u:object_r:user_home_t:s0
Accesso  : 2026-12-28 16:39:40.686891017 +0100
Modifica : 2026-12-28 16:39:40.686891017 +0100
Cambio   : 2026-12-28 16:39:42.069890938 +0100
Creazione: 2026-12-28 16:39:40.686891017 +0100
$ stat -c '%A %a %n' servizi.txt progetto
-rw-r--r-- 644 servizi.txt
drwxr-xr-x 755 progetto
```

Le quattro date: ultima lettura, ultima modifica del **contenuto**, ultima modifica della **scheda** (permessi, proprietario, nomi), nascita del file. Qui il *cambio* è di due secondi dopo: nel frattempo il file aveva ricevuto un hard link. `Device` è il dispositivo su cui sta il file, `Coll.` il numero di hard link.

**Manuale:** `man stat` › *DESCRIPTION*, riga 25 (cerca `--format=FORMAT`)

**Teoria:** [l'inode](04-file-system-inode-link.md#3-linode-la-scheda-del-file)

### readlink

*Read link*: legge dove porta un link simbolico.

| Opzione | Per esteso | Cosa fa |
|---|---|---|
| `-f` | *canonicalize* | segue tutti i link, uno dopo l'altro, e stampa il percorso completo del file vero |
| `-m` | *canonicalize-missing* | come `-f`, ma accetta anche percorsi che non esistono |

```
$ readlink -f /usr/bin/nc
/usr/bin/ncat
$ readlink -m nessuno/x
/home/dnasso/prova/nessuno/x
```

**Manuale:** `man readlink` › *DESCRIPTION*, riga 15 (cerca `--canonicalize`)

### basename

*Base name*: toglie da un percorso tutto ciò che precede l'ultimo nome. Lavora sul testo: il file può anche non esistere.

```
$ basename /etc/httpd/conf/httpd.conf
httpd.conf
$ f='dati/nome con spazi.log'
$ basename "$f"
nome con spazi.log
$ basename $f
basename: operando "spazi.log" in più
Try 'basename --help' for more information.
```

**Attenzione:** la variabile va fra virgolette: senza, un nome con spazi arriva spezzato in più argomenti.

**Manuale:** `man basename` › *EXAMPLES*, riga 31

### df

*Disk free*: quanto spazio resta in ogni file system montato. Lo chiede al file system, non conta i file.

**Forma:** `df [opzioni] [file o cartella]…` (con un percorso: solo il file system che lo contiene)

| Opzione | Per esteso | Cosa fa |
|---|---|---|
| `-h` | *human-readable* | dimensioni leggibili: `K`, `M`, `G` |
| `--output=avail` | colonne in uscita | solo le colonne elencate: qui lo spazio disponibile |
| `-T` ° | *print-type* | anche il tipo di file system |
| `-i` ° | *inodes* | gli inode usati e liberi invece dello spazio |

```
$ df -h /
File system     Dim. Usati Dispon. Uso% Montato su
/dev/sda2        29G  2,8G     26G  10% /
$ df -h --output=avail / | tail -n 1 | xargs
26G
```

Nella seconda riga `tail` toglie l'intestazione e [xargs](#xargs) gli spazi davanti.

**Attenzione:** se `df` dice pieno e `du` no, può esserci un file cancellato ma ancora aperto da un processo: lo trova [lsof](#lsof).

**Manuale:** `man df` › *OPTIONS*, riga 58 (cerca `--output`)

### du

° *Disk usage*: quanto spazio occupano i file dentro una cartella, contandoli uno per uno.

| Opzione | Per esteso | Cosa fa |
|---|---|---|
| `-h` | *human-readable* | dimensioni leggibili |
| `-s` | *summarize* | solo il totale |
| `-d 1` | *max-depth* | un totale per ogni sottocartella di primo livello |

```
$ sudo du -h -d 1 /var/log | sort -h
…
8,0K	/var/log/httpd
8,0K	/var/log/tuned
2,4M	/var/log/audit
3,3M	/var/log
```

`sort -h` capisce `K`, `M` e `G`: la cartella più pesante finisce in fondo.

**Attenzione:** `du` misura i file, non un disco: per la dimensione di un dispositivo serve [lsblk](#lsblk).

**Manuale:** `man du` › *DESCRIPTION*, riga 41 (cerca `--max-depth`)

### lsof

° *List open files*: quali file sono aperti e da quale processo.

```
sudo lsof +L1
```

`+L1` mostra solo i file con meno di un nome (*link*), cioè cancellati ma ancora aperti: occupano spazio finché il processo non li chiude. Se il comando manca: `sudo dnf install lsof`.

**Manuale:** `man lsof` › *OPTIONS*, riga 655 (cerca `\+L1`)

**Teoria:** [l'eccezione dei file aperti](04-file-system-inode-link.md#63-leccezione-dei-file-aperti)

## Testo

**EX200:** *Use grep and regular expressions to analyze text*.

Questi programmi lavorano tutti allo stesso modo: leggono righe da un file (o dalla pipe, se non dai un file), ne fanno qualcosa e stampano il risultato. Il file di partenza non cambia, tranne con `sed -i`.

| Mi serve… | Comando |
|---|---|
| scegliere **righe** per contenuto | [grep](#grep) |
| scegliere **righe** per posizione | [head](#head), [tail](#tail), [sed](#sed) |
| scegliere **colonne** | [cut](#cut) (separatore fisso), [awk](#awk) (spazi, calcoli, condizioni) |
| **modificare** il testo | [sed](#sed) |
| **ordinare** | [sort](#sort) |
| **contare** | [wc](#wc), `grep -c` |

### grep

*Global regular expression print*: stampa le righe che contengono un modello.

**Forma:** `grep [opzioni] 'modello' [file…]`

| Opzione | Per esteso | Cosa fa |
|---|---|---|
| `-i` | *ignore-case* | maiuscole e minuscole indifferenti |
| `-n` | *line-number* | mette davanti il numero di riga |
| `-v` | *invert-match* | le righe che **non** contengono il modello |
| `-c` | *count* | quante righe corrispondono, invece delle righe |
| `-R` | *dereference-recursive* | cerca in tutti i file di una cartella |
| `-E` | *extended-regexp* | regex estese: `+ ? \| ( ) { }` hanno un significato senza `\` |
| `-w` | *word-regexp* | il modello deve essere una parola intera |
| `-x` | *line-regexp* | il modello deve essere la riga intera |
| `-q` | *quiet* | non stampa nulla: conta solo il codice di uscita |
| `-H` | *with-filename* | scrive sempre il nome del file |
| `-h` | *no-filename* | non lo scrive mai |

```
$ grep fermo servizi.txt
cache:6379:fermo:256
$ grep -n -i errore diario.log
2:09:00:07 ERRORE disco quasi pieno
4:09:02:40 errore rete assente
$ grep -v INFO diario.log
09:00:07 ERRORE disco quasi pieno
09:02:40 errore rete assente
09:03:05 AVVISO memoria al 91%
$ grep -c attivo servizi.txt
3
$ grep -E 'ERRORE|AVVISO' diario.log
09:00:07 ERRORE disco quasi pieno
09:03:05 AVVISO memoria al 91%
$ grep -R fermo .
./servizi.txt:cache:6379:fermo:256
$ grep -q fermo servizi.txt && echo 'qualcosa è fermo'
qualcosa è fermo
```

**Codice di uscita:** `0` ha trovato, `1` non ha trovato, `2` errore (per esempio il file non c'è). Per questo funziona con `&&` e `||`.

**Le regex usate finora** (valgono anche in `sed`, `awk` e a destra di `=~`):

| Simbolo | Corrisponde a | Serve `-E` |
|---|---|---|
| `^` | inizio della riga | no |
| `$` | fine della riga | no |
| `.` | un carattere qualsiasi | no |
| `[a-z]` | un carattere dell'insieme | no |
| `*` | l'elemento prima, zero o più volte | no |
| `\b` | il confine di una parola | no |
| `+` | l'elemento prima, una o più volte | sì |
| `{3,6}` | l'elemento prima, da 3 a 6 volte | sì |
| `(a\|b)` | a oppure b | sì |

**`egrep`** è il vecchio nome di `grep -E`: fa la stessa cosa, oggi si preferisce `grep -E`.

**Attenzione**
- Il modello va fra apici singoli: `$`, `*` e `|` li leggerebbe bash.
- `grep` cerca **dentro** la riga: `80` trova anche `8080`. Per la parola intera `-w`, per la riga intera `-x`.
- `free -m | grep mem` non trova niente: la riga comincia con `Mem:`. Serve `-i`.
- `*` nelle regex non è il jolly della shell: ripete l'elemento **prima**. «Qualunque testo» si scrive `.*`.

**Manuale:** `man grep` › *OPTIONS* › *Matching Control*, riga 73 (cerca `--invert-match`) · `man grep` › *REGULAR EXPRESSIONS*, riga 343 · `man grep` › *EXIT STATUS*, riga 448

**Teoria:** [`grep` e le prime espressioni regolari](03-shell-strumenti-essenziali.md#5-grep-e-le-prime-espressioni-regolari)

### cat

*Concatenate*: stampa uno o più file, uno di seguito all'altro.

```
$ cat servizi.txt
web:80:attivo:512
db:5432:attivo:2048
cache:6379:fermo:256
posta:25:attivo:128
$ cat servizi.txt diario.log | wc -l
9
```

**Attenzione:** `cat file | grep x` funziona, ma `grep x file` fa lo stesso con un processo in meno.

**Manuale:** `man cat` › *DESCRIPTION*, riga 9

### sed

*Stream editor*, «editor di flusso»: modifica il testo mentre scorre, una riga alla volta.

**Forma:** `sed [opzioni] '[indirizzo]comando' [file…]`

```
sed   -n   '2,3p'   servizi.txt
│     │     │  │    │
│     │     │  │    └─ file
│     │     │  └─ comando: p, stampa
│     │     └─ indirizzo: su quali righe (dalla 2 alla 3)
│     └─ opzione: non stampare da solo
└─ comando
```

Il ciclo, per ogni riga: la legge, esegue lo script, **la stampa**, passa alla successiva. `-n` toglie la stampa automatica.

| Opzione | Per esteso | Cosa fa |
|---|---|---|
| `-n` | *quiet* | stampa solo dove c'è un comando `p` |
| `-i` | *in-place* | scrive il risultato nel file, invece di stamparlo |

| Comando | Nome | Cosa fa |
|---|---|---|
| `s/cerca/metti/` | *substitute* | sostituisce la **prima** occorrenza di ogni riga |
| `s/cerca/metti/g` | *global* | sostituisce tutte le occorrenze della riga |
| `p` | *print* | stampa la riga |
| `d` | *delete* | scarta la riga e passa subito alla prossima |
| `q` | *quit* | si ferma lì |

| Indirizzo | Righe |
|---|---|
| (nessuno) | tutte |
| `3` | la terza; `$` l'ultima |
| `2,3` | dalla 2 alla 3 |
| `/modello/` | quelle che corrispondono alla regex |

```
$ sed -n '2,3p' servizi.txt
db:5432:attivo:2048
cache:6379:fermo:256
$ sed '/fermo/d' servizi.txt
web:80:attivo:512
db:5432:attivo:2048
posta:25:attivo:128
$ sed 's/:/ /' servizi.txt | head -n 1
web 80:attivo:512
$ sed 's/:/ /g' servizi.txt | head -n 1
web 80 attivo 512
$ sed 's/^[a-z]*/\U&/' servizi.txt | head -n 1
WEB:80:attivo:512
$ cp servizi.txt copia.txt
$ sed -i 's/fermo/attivo/' copia.txt
$ grep -c attivo copia.txt
4
$ rm copia.txt
```

Nella parte «metti», `&` è il testo trovato e `\U` lo trasforma in maiuscolo.

**Attenzione**
- Senza `-n`, `sed '2p'` stampa la riga 2 **due volte**: una per `p`, una per la stampa automatica.
- `s` vuole tre separatori: `s/a/b` dà *comando `s' non terminato*.
- `s/fermo/d/` scrive la lettera `d` al posto di `fermo`. Per cancellare la riga: `/fermo/d`.
- `d` interrompe lo script per quella riga: i comandi scritti dopo non la vedono più.
- Se il testo contiene `/`, il separatore può essere un altro: `s%/bin/bash%/bin/zsh%`.
- `-i` cambia il file sul serio: prima prova senza e guarda l'output.

**Manuale:** `man sed` › *COMMAND SYNOPSIS*, riga 88 · `man sed` › *DESCRIPTION*, riga 18 (cerca `--quiet`)

**Teoria:** [`sed`](03-shell-strumenti-essenziali.md#9-modificare-testo-mentre-scorre-sed)

### awk

Dalle iniziali degli autori (Aho, Weinberger, Kernighan): lavora sulle colonne di un testo.

**Forma:** `awk [-F separatore] 'condizione { azione }' [file…]`

```
awk   -F :   'NR == 2   { print $1, $4 }'   servizi.txt
│     │       │         │                   │
│     │       │         │                   └─ file
│     │       │         └─ azione: cosa fare
│     │       └─ condizione: su quali righe
│     └─ separatore dei campi (senza, gli spazi)
└─ comando
```

Per ogni riga: la divide in campi, controlla la condizione, esegue l'azione. Senza condizione l'azione vale per tutte le righe; senza azione stampa la riga intera.

| Scrittura | Vale |
|---|---|
| `$1`, `$2`… | il primo campo, il secondo… |
| `$0` | la riga intera |
| `NR` | *number of records*: il numero della riga |
| `NF` | *number of fields*: quanti campi ha la riga |
| `$NF` | l'**ultimo** campo |

```
$ awk -F : '{ print $1, $4 }' servizi.txt
web 512
db 2048
cache 256
posta 128
$ awk -F : 'NR == 2 { print $4 }' servizi.txt
2048
$ awk -F : '$3 == "fermo" { print $1 }' servizi.txt
cache
$ awk -F : '{ print $1 " usa la porta " $2 }' servizi.txt | head -n 1
web usa la porta 80
$ awk '/ERRORE/ { print $1 }' diario.log
09:00:07
$ free -m | awk 'NR == 2 { print $2 }'
1203
```

**Attenzione**
- `$1` è un **campo**, non una riga: per la riga 1 serve `NR == 1`.
- `NF` è un numero, `$NF` il contenuto dell'ultimo campo. Lo stesso per `NR` e `$NR`.
- Senza `print` non esce niente: `{ $1 }` è un'azione vuota.
- Lo script va fra apici **singoli**: fra doppi, bash sostituirebbe `$1` prima.
- Se manca il file (o la pipe) `awk` resta in attesa della tastiera: Ctrl+C.
- Fra `print $1, $4` e `print $1 $4` cambia lo spazio: la virgola lo mette, senza i campi si attaccano.

**Manuale:** `man awk` › *OPTIONS*, riga 62 (cerca `-F fs`) · `man awk` › *PATTERNS AND ACTIONS*, riga 930

**Teoria:** [`awk`](03-shell-strumenti-essenziali.md#8-elaborare-testo-a-colonne-awk)

### cut

«Tagliare»: ritaglia colonne quando il separatore è **un** carattere preciso.

**Forma:** `cut -d separatore -f campi [file…]`

| Opzione | Per esteso | Cosa fa |
|---|---|---|
| `-d :` | *delimiter* | il separatore; se manca è il tabulatore |
| `-f 1,3` | *fields* | i campi: `1,3` il primo e il terzo, `2-4` dal 2 al 4, `2-` dal 2 in poi |
| `-s` | *only-delimited* | scarta le righe che non contengono il separatore |

```
$ cut -d : -f 1,3 servizi.txt
web:attivo
db:attivo
cache:fermo
posta:attivo
$ cut -d : -f 2- servizi.txt | head -n 1
80:attivo:512
```

**Attenzione**
- Senza `-d` cerca tabulatori: non ne trova e stampa la riga intera.
- Le righe **senza** separatore passano intere: per toglierle c'è `-s`.
- Due spazi di fila sono due separatori: per colonne allineate con spazi usa [awk](#awk).

**Manuale:** `man cut` › *DESCRIPTION*, riga 23 (cerca `--delimiter`)

### sort

«Ordinare»: mette in ordine le righe.

**Forma:** `sort [opzioni] [file…]`

| Opzione | Per esteso | Cosa fa |
|---|---|---|
| `-n` | *numeric-sort* | confronta numeri, non testo |
| `-r` | *reverse* | dal più grande al più piccolo |
| `-k 4` | *key* | ordina guardando dal campo 4 in poi |
| `-t :` | *field-separator* | il separatore dei campi |
| `-V` | *version-sort* | numeri di versione: `5.14.0-70` prima di `5.14.0-611` |
| `-g` | *general-numeric-sort* | numeri anche con esponente (`1e3`) |
| `-h` ° | *human-numeric-sort* | dimensioni con unità: `20K`, `1,5G` |
| `-o file` ° | *output* | scrive nel file, anche nello stesso che legge |

```
$ sort -t : -k 4 -n -r servizi.txt
db:5432:attivo:2048
web:80:attivo:512
cache:6379:fermo:256
posta:25:attivo:128
$ printf '%s\n' 5.14.0-9 5.14.0-70 5.14.0-611 | sort -V | tail -n 1
5.14.0-611
```

**Attenzione**
- Senza `-n` l'ordine è alfabetico: `2048` viene prima di `512`, perché `2` viene prima di `5`.
- Ordina dal più piccolo: per i più grandi in alto serve `-r`.
- `sort file > file` svuota il file prima di leggerlo: usa `-o`.

**Manuale:** `man sort` › *DESCRIPTION*, riga 80 (cerca `--key`) · `man sort` › *DESCRIPTION*, riga 55 (cerca `--version-sort`)

### head

«Testa»: le prime righe.

| Opzione | Per esteso | Cosa fa |
|---|---|---|
| `-n 5` | *lines* | le prime 5 righe (senza, 10) |
| `-c 20` | *bytes* | i primi 20 byte |

```
$ head -n 2 servizi.txt
web:80:attivo:512
db:5432:attivo:2048
```

**Manuale:** `man head` › *DESCRIPTION*, riga 22 (cerca `--lines`)

### tail

«Coda»: le ultime righe.

| Opzione | Per esteso | Cosa fa |
|---|---|---|
| `-n 5` | *lines* | le ultime 5 righe (senza, 10) |

```
$ tail -n 1 servizi.txt
posta:25:attivo:128
$ head -n 3 servizi.txt | tail -n 2
db:5432:attivo:2048
cache:6379:fermo:256
```

Insieme prendono un pezzo in mezzo: le prime 3 righe, e di quelle le ultime 2.

**Manuale:** `man tail` › *DESCRIPTION*, riga 29 (cerca `--lines`)

### wc

*Word count*, «conta parole»: conta righe, parole e byte.

| Opzione | Per esteso | Cosa fa |
|---|---|---|
| `-l` | *lines* | gli a capo |
| `-w` | *words* | le parole |
| `-c` | — | i byte (*bytes*) |

```
$ wc servizi.txt
 4  4 79 servizi.txt
$ wc -l < servizi.txt
4
$ printf ciao | wc -l
0
$ echo ciao | wc -c
5
```

Con `<` il nome del file non compare: `wc` riceve solo il contenuto.

**Attenzione:** `-l` conta gli **a capo**, non le righe che vedi: `printf ciao` non ne ha, quindi 0. `echo` ne aggiunge uno: 5 byte per 4 lettere.

**Manuale:** `man wc` › *DESCRIPTION*, riga 27 (cerca `--lines`)

### xargs

*Execute with arguments*: trasforma le parole che legge in **argomenti** di un comando. Serve per i comandi che non leggono dalla pipe.

**Forma:** `… | xargs [opzioni] [comando]` (senza comando usa `echo`)

| Opzione | Per esteso | Cosa fa |
|---|---|---|
| `-n 1` | *max-args* | lancia il comando una volta per ogni argomento |

```
$ printf 'servizi.txt\ndiario.log\n' | xargs wc -l
  4 servizi.txt
  5 diario.log
  9 totale
$ echo 'uno due tre' | xargs -n 1 echo voce:
voce: uno
voce: due
voce: tre
$ echo '   26G ' | xargs
26G
```

L'ultima riga toglie gli spazi in più: `xargs` divide in parole ed `echo` le ristampa con uno spazio solo.

**Attenzione:** divide sugli spazi, quindi spezza i nomi di file che ne contengono: per i file usa `find … -exec`.

**Manuale:** `man xargs` › *OPTIONS*, riga 100 (cerca `--max-args`)

### od

*Octal dump*: mostra i byte di un file uno per uno. Serve quando due testi sembrano uguali ma non lo sono.

| Opzione | Per esteso | Cosa fa |
|---|---|---|
| `-c` | *character* | ogni byte come carattere: `\n` a capo, spazio vuoto lo spazio |
| `-t u1` | *type* | ogni byte come numero decimale (`u` senza segno, `1` byte) |
| `--address-radix=d` | base degli indirizzi | la colonna di sinistra in decimale invece che in ottale |
| `-i` | — | gruppi di 4 byte letti come numeri interi |

```
$ printf 'ram: 512 \n' | od -c
0000000   r   a   m   :       5   1   2      \n
0000012
$ echo -n A | od -t u1
0000000  65
0000001
```

La prima mostra uno spazio nascosto prima dell'a capo.

**Attenzione:** la colonna di sinistra è la posizione in **ottale**: `0000012` sono 10 byte.

**Manuale:** `man od` › *DESCRIPTION*, riga 28 (cerca `--address-radix`) · `man od` › *DESCRIPTION*, riga 45 (cerca `--format`)

### tac

`cat` al contrario: stampa le righe dall'ultima alla prima.

```
$ tac servizi.txt | head -n 1
posta:25:attivo:128
```

**Manuale:** `man tac` › *DESCRIPTION*, riga 9

### seq

*Sequence*: stampa una serie di numeri, uno per riga.

**Forma:** `seq fine`, `seq inizio fine`, `seq inizio passo fine`

```
$ seq 0 5 15
0
5
10
15
```

Si usa soprattutto nei cicli: `for i in $(seq 1 5)` ([for](#for)).

**Manuale:** `man seq` › *DESCRIPTION*, riga 11

### tr

° *Translate*: sostituisce un carattere con un altro. Legge solo dall'input, non accetta un file come argomento.

```
$ tr a-z A-Z < servizi.txt | head -n 1
WEB:80:ATTIVO:512
```

**Manuale:** `man tr` › *DESCRIPTION*, riga 9

## Shell e script

**EX200:** *Use input-output redirection (>, >>, |, 2>, etc.)*; *Create simple shell scripts*.

### Redirezioni

Ogni programma parte con tre canali già aperti:

```
            ┌───────────┐
0 stdin  →  │ programma │  →  1 stdout   il risultato
(tastiera)  │           │  →  2 stderr   gli errori
            └───────────┘
```

Una redirezione collega uno di questi canali a un file. La prepara bash **prima** di lanciare il comando.

| Scrittura | Cosa fa |
|---|---|
| `> file` | il risultato nel file; se c'era qualcosa, lo **cancella** |
| `>> file` | il risultato in fondo al file |
| `2> file` | gli errori nel file |
| `2> /dev/null` | gli errori buttati via |
| `> file 2>&1` | risultato ed errori nello stesso file |
| `< file` | il programma legge dal file invece che dalla tastiera |

```
$ ls servizi.txt nessuno > esito.txt
ls: impossibile accedere a 'nessuno': File o directory non esistente
$ cat esito.txt
servizi.txt
$ ls servizi.txt nessuno 2> /dev/null
servizi.txt
$ ls servizi.txt nessuno > esito.txt 2>&1
$ wc -l < esito.txt
2
$ rm esito.txt
```

**Attenzione**
- **L'ordine conta**, da sinistra a destra: `2>&1` copia il canale 1 com'è in quel momento. Prima `> file`, poi `2>&1`.
- `comando file > file` svuota il file prima che il comando lo legga.
- `2>` è attaccato: in `echo ciao 2 > f` il `2` è un argomento qualsiasi, e finisce nel file.
- La redirezione prende **una sola** parola: `echo uno > a.txt due` scrive `uno due` in `a.txt`.
- `sudo echo x > /etc/file` dà `Permesso negato`: il file lo apre la tua shell, che non è root.

**Manuale:** `man bash` › *REDIRECTION*, riga 2096 · `man bash` › *REDIRECTION* › *Redirecting Output*, riga 2181 (cerca `Redirecting Output`)

**Teoria:** [le redirezioni](03-shell-strumenti-essenziali.md#3-le-redirezioni)

### Collegare i comandi

| Scrittura | Cosa fa |
|---|---|
| `A \| B` | il risultato di A diventa l'input di B (*pipe*); lavorano insieme |
| `A && B` | B solo se A è riuscito |
| `A \|\| B` | B solo se A è fallito |
| `A ; B` | A, poi B in ogni caso |
| `A &` | A in sottofondo: il prompt torna subito, dopo il numero del lavoro (`[1]`) e il PID |
| `{ A; B; }` | un gruppo: una redirezione dopo la `}` vale per tutti e due |

```
$ ls nessuno 2> /dev/null && echo riuscito || echo fallito
fallito
$ { echo uno; echo due; } > elenco.txt
$ cat elenco.txt
uno
due
$ rm elenco.txt
```

**Attenzione**
- Nella pipe passa solo lo stdout: gli errori di A arrivano comunque sullo schermo.
- Nel gruppo servono lo spazio dopo `{` e il `;` prima di `}`.

**Manuale:** `man bash` › *SHELL GRAMMAR* › *Pipelines*, riga 256 (cerca `Pipelines`) · `man bash` › *SHELL GRAMMAR* › *Lists*, riga 300 (cerca `Lists`)

**Teoria:** [la pipe](03-shell-strumenti-essenziali.md#4-la-pipe-), [collegare i comandi](09-scripting-bash.md#10-collegare-i-comandi----e-i-test)

### Variabili

| Scrittura | Cosa fa |
|---|---|
| `nome=valore` | assegna, **senza spazi** intorno a `=` |
| `"$nome"` | il valore; le virgolette lo tengono intero anche se contiene spazi |
| `"${nome}X"` | il valore seguito da altro testo: le graffe dicono dove finisce il nome |
| `nome=$(comando)` | il valore è l'output del comando |
| `nome=valore comando` | la variabile vale solo per quel comando |

| Parametro | Vale |
|---|---|
| `$1`, `$2`… | gli argomenti dello script |
| `$#` | quanti sono |
| `"$@"` | tutti, ognuno intero |
| `$0` | il nome con cui è stato lanciato lo script |
| `$?` | il codice di uscita dell'ultimo comando |
| `$$` | il PID della shell |
| `$!` | il PID dell'ultimo comando lanciato con `&` |

```
$ file=servizi.txt
$ righe=$(wc -l < "$file")
$ echo "$file ha $righe righe"
servizi.txt ha 4 righe
$ echo '$file' "$file"
$file servizi.txt
```

Gli apici singoli bloccano tutto; i doppi lasciano passare `$`.

**Attenzione**
- `nome = valore` è un errore (`nome: comando non trovato`): con gli spazi, `nome` è un comando.
- `x=5 echo "$x"` non stampa 5: bash sostituisce `$x` prima di lanciare `echo`.

**Manuale:** `man bash` › *PARAMETERS*, riga 661 · `man bash` › *PARAMETERS* › *Special Parameters*, riga 742 (cerca `Special Parameters`)

**Teoria:** [le variabili](09-scripting-bash.md#3-le-variabili), [i parametri speciali](09-scripting-bash.md#5-i-parametri-speciali)

### echo

«Eco»: stampa i suoi argomenti separati da uno spazio, e va a capo.

| Opzione | Cosa fa |
|---|---|
| `-n` | non va a capo alla fine |

```
$ echo uno    due
uno due
$ echo "uno    due"
uno    due
```

**Attenzione:** in bash `echo 'a\nb'` stampa `\n` così com'è (in zsh, sul Mac, va a capo). Per andare a capo usa [printf](#printf).

**Manuale:** `help echo`; `man bash` › *SHELL BUILTIN COMMANDS*, riga 4769

### printf

*Print formatted*: stampa seguendo un modello. Negli script è più prevedibile di `echo`.

**Forma:** `printf 'formato' [valore…]`

Nel formato `%s` è il posto di un valore e `\n` l'a capo; il resto esce tale e quale. Se i valori sono di più, il formato si ripete.

```
$ printf '%s\n' uno 'due tre'
uno
due tre
$ printf '%s: %s\n' porta 80
porta: 80
```

**Attenzione**
- L'a capo non è automatico: senza `\n` il prompt resta attaccato.
- Uno spazio nel formato viene stampato: `'%s \n'` lascia uno spazio invisibile in fondo alla riga.

**Manuale:** `help printf`; `man bash` › *SHELL BUILTIN COMMANDS*, riga 5168

**Teoria:** [`echo` e `printf`](09-scripting-bash.md#9-stampare-echo-e-printf)

### test

Controlla una condizione e risponde solo con il codice di uscita: `0` vera, `1` falsa. Si scrive quasi sempre `[ … ]`, o `[[ … ]]` che è di bash e sa fare di più.

**Forma:** `[ condizione ]`

| Condizione | Vera se |
|---|---|
| `-f percorso` | esiste ed è un file normale |
| `-d percorso` | esiste ed è una cartella |
| `-e percorso` | esiste, di qualunque tipo |
| `-n "$x"` | il testo non è vuoto |
| `"$a" = "$b"` | i due testi sono uguali |
| `"$a" -eq "$b"` | i due **numeri** sono uguali (*equal*) |
| `"$a" -lt "$b"` | il primo numero è minore (*less than*) |
| `! condizione` | la condizione è falsa |
| `[[ $x =~ regex ]]` | il testo corrisponde alla regex (solo con `[[ ]]`) |

```
$ [ -f servizi.txt ] && echo "c'è"
c'è
$ [ ! -d nuova ] && echo 'nuova non esiste'
nuova non esiste
$ url=https://example.com
$ [[ $url =~ ^https ]] && echo cifrato
cifrato
$ [ servizi.txt -eq 4 ]
bash: [: servizi.txt: attesa espressione intera
```

**Attenzione**
- Gli spazi dopo `[` e prima di `]` sono obbligatori: `[-f x ]` dà `comando non trovato`.
- Stesso errore anche se lo spazio sembra esserci: è uno spazio *unificatore*, che sul Mac scappa con Option + spazio. Cancellalo e riscrivilo.
- `=` confronta testo, `-eq` numeri.
- A destra di `=~` la regex va **senza** virgolette: fra virgolette è testo normale.
- Per negare c'è `!`: `-a` non vuol dire «non».

**Manuale:** `help test`; `man test` › *DESCRIPTION*, riga 89 (cerca `-f FILE`) · `man bash` › *CONDITIONAL EXPRESSIONS*, riga 2521

### if

Esegue un blocco di comandi solo se la condizione è vera. La condizione è un comando: è vera se il comando riesce, cioè esce con `0`. Di solito è [test](#test).

```
if [[ $# -eq 3 ]]; then
    echo "Controllo $1, porte da $2 a $3"
else
    echo "Errore: servono tre argomenti"
    exit 2
fi
```

La parte `else` è facoltativa. Al posto di `[[ ]]` va bene qualunque comando; `!` ne rovescia l'esito. Qui la riga si aggiunge solo se manca, così lo script si può rilanciare senza doppioni:

```
if ! grep -q 'testo' file; then
    echo 'riga' >> file
fi
```

**Attenzione:** `then` va su una riga nuova o dopo un `;`. Il blocco si chiude con `fi` (`if` al contrario).

**Manuale:** `help if`; `man bash` › *SHELL GRAMMAR* › *Compound Commands*, riga 336 (cerca `Compound Commands`)

### for

Ripete un blocco una volta per ogni parola di un elenco.

**Forma:** `for nome in parola…; do comandi; done`

A ogni giro la variabile `nome` vale la parola successiva.

```
$ for i in $(seq 1 3); do echo "giro $i"; done
giro 1
giro 2
giro 3
```

**Manuale:** `help for`; `man bash` › *SHELL GRAMMAR* › *Compound Commands*, riga 336 (cerca `Compound Commands`)

### read

Legge una riga dalla tastiera (o dall'input) e la mette in una variabile. È un comando interno.

| Opzione | Per esteso | Cosa fa |
|---|---|---|
| `-p 'testo'` | *prompt* | stampa la domanda prima di leggere |

```
read -p 'Indirizzo del server: ' ip
```

**Manuale:** `help read`; `man bash` › *SHELL BUILTIN COMMANDS*, riga 5248

### bash

Lancia una nuova shell: interattiva, per uno script o per una riga sola.

**Forma:** `bash [opzioni] [script [argomenti…]]`

| Opzione | Per esteso | Cosa fa |
|---|---|---|
| `-x` | — | stampa ogni comando, con un `+` davanti, prima di eseguirlo |
| `-c 'riga'` | *command* | esegue la riga; la parola dopo diventa `$0`, le altre `$1`, `$2`… |

```
$ printf '%s\n' 'oggi=$(date +%F)' 'echo "$oggi: ciao $1"' > saluta.sh
$ bash saluta.sh anna
2026-12-28: ciao anna
$ bash -x saluta.sh anna
++ date +%F
+ oggi=2026-12-28
+ echo '2026-12-28: ciao anna'
2026-12-28: ciao anna
$ bash -c 'echo "sono $0, ho $# argomenti"' prova uno due
sono prova, ho 2 argomenti
$ rm saluta.sh
```

**Tre modi di lanciare uno script**

| Riga | Serve il permesso `x`? | Chi lo esegue |
|---|---|---|
| `./script.sh` | sì | il programma scritto nella prima riga (`#!/usr/bin/env bash`) |
| `bash script.sh` | no | bash; la prima riga è solo un commento |
| `source script.sh` ° | no | la shell in cui sei: le variabili dello script restano |

**Attenzione:** la prima riga è `#!`, non `!#`, e deve essere proprio la prima.

**Manuale:** `man bash` › *OPTIONS*, riga 27 (cerca `If the -c option`)

**Teoria:** [lo script](09-scripting-bash.md#8-lo-script), [`bash -x`](09-scripting-bash.md#12-trovare-gli-errori-bash--x-e-shellcheck)

### shellcheck

Legge uno script **senza eseguirlo** e segnala errori e punti deboli, con un codice (`SC…`) da cercare e spesso la correzione.

```
$ printf '%s\n' '#!/usr/bin/env bash' 'echo ciao $1' > saluta.sh
$ shellcheck saluta.sh

In saluta.sh line 2:
echo ciao $1
          ^-- SC2086 (info): Double quote to prevent globbing and word splitting.

Did you mean: 
echo ciao "$1"
…
$ rm saluta.sh
```

**Manuale:** `man shellcheck` › *SYNOPSIS*, riga 6

### export

Mette una variabile nell'**ambiente**: la ricevono anche i programmi lanciati dopo da quella shell.

| Scrittura | Cosa fa |
|---|---|
| `export nome=valore` | assegna ed esporta |
| `export -n nome` | la toglie dall'ambiente; nella shell resta |

```
$ citta=roma
$ bash -c 'echo "[$citta]"'
[]
$ export citta
$ bash -c 'echo "[$citta]"'
[roma]
$ export -n citta
```

**Manuale:** `help export`; `man bash` › *SHELL BUILTIN COMMANDS*, riga 4850

**Teoria:** [variabili di shell e d'ambiente](09-scripting-bash.md#4-variabili-di-shell-e-variabili-dambiente)

### printenv

*Print environment*: stampa l'ambiente, o una sola variabile. Chiede il nome **senza** `$`.

```
$ printenv HOME
/home/dnasso
```

**Attenzione:** non vede le variabili non esportate.

**Manuale:** `man printenv` › *DESCRIPTION*, riga 9

### env

*Environment*: da solo stampa l'ambiente; con un comando, lo lancia cercandolo nel `PATH`. Per questo gli script cominciano con `#!/usr/bin/env bash`: funziona ovunque sia installato bash.

**Manuale:** `man env` › *DESCRIPTION*, riga 9

### unset

Cancella una variabile: `unset nome` (senza `$`).

**Manuale:** `help unset`; `man bash` › *SHELL BUILTIN COMMANDS*, riga 6108

### set

Cambia il comportamento della shell, o i suoi argomenti.

| Scrittura | Per esteso | Cosa fa |
|---|---|---|
| `set -e` | *errexit* | lo script si ferma al primo comando che fallisce |
| `set -x` | *xtrace* | stampa ogni comando prima di eseguirlo (come `bash -x`); `set +x` smette |
| `set -- a b` | — | `$1` diventa `a`, `$2` diventa `b` |

```
$ bash -c 'set -e; false; echo mai stampato'
$ set -- uno 'due tre'
$ echo $#
2
```

**Manuale:** `help set`; `man bash` › *SHELL BUILTIN COMMANDS*, riga 5368

### exit

Termina la shell o lo script con il codice indicato: `exit 0` riuscito, `exit 1` (o altro) fallito. Senza numero usa il codice dell'ultimo comando.

**Manuale:** `help exit`; `man bash` › *SHELL BUILTIN COMMANDS*, riga 4845

### trap

«Trappola»: prepara un comando da eseguire quando arriva un segnale, o quando la shell finisce.

**Forma:** `trap 'comando' segnale…`

| Scrittura | Quando scatta |
|---|---|
| `trap 'comando' EXIT` | alla fine dello script, comunque finisca |
| `trap 'comando' SIGUSR1` | quando arriva quel segnale (vedi [kill](#kill)) |
| `trap EXIT` | mai più: toglie la trappola |

```
$ bash -c 'trap "echo pulizia" EXIT; echo lavoro; exit 4'
lavoro
pulizia
```

**Manuale:** `help trap`; `man bash` › *SHELL BUILTIN COMMANDS*, riga 5968

### wait

Aspetta la fine di un comando lanciato con `&` e ne restituisce il codice di uscita. Senza argomenti li aspetta tutti.

```
$ sleep 1 &
[1] 62572
$ wait $!
[1]+  Completato              sleep 1
$ echo $?
0
```

**Attenzione:** funziona solo con i processi figli di quella shell.

**Manuale:** `help wait`; `man bash` › *SHELL BUILTIN COMMANDS*, riga 6128

### sleep

«Dormire»: aspetta il numero di secondi indicato. `sleep 5`.

**Manuale:** `man sleep` › *DESCRIPTION*, riga 10

### exec

Sostituisce la shell con il comando: non crea un processo nuovo, e quando il comando finisce non c'è più niente a cui tornare.

```
$ bash -c 'exec ls servizi.txt; echo mai stampato'
servizi.txt
```

**Attenzione:** scritto nel terminale, `exec ls` lo chiude.

**Manuale:** `help exec`; `man bash` › *SHELL BUILTIN COMMANDS*, riga 4829

**Teoria:** [`exec`](09-scripting-bash.md#73-exec-execve-senza-fork)

### let

Fa un calcolo con numeri interi. Senza `let`, `=` assegna testo.

```
$ somma=16+5; echo "$somma"
16+5
$ let somma=16+5; echo "$somma"
21
```

**Manuale:** `help let`; `man bash` › *SHELL BUILTIN COMMANDS*, riga 5083

### declare

Dichiara una variabile con un tipo particolare. Con `-A` crea un array **associativo**: una tabella da nome a valore.

```
$ declare -A porta
$ porta[web]=80; porta[db]=5432
$ echo "${porta[db]}"
5432
```

**Manuale:** `help declare`; `man bash` › *SHELL BUILTIN COMMANDS*, riga 4661

### clear

Pulisce lo schermo del terminale. Ctrl+L fa la stessa cosa.

**Manuale:** `man clear` › *DESCRIPTION*, riga 9

### true, false

Non fanno niente: escono con `0` e con `1`. Servono per provare `&&`, `||` e `if`.

### source

° Esegue uno script **nella shell in cui sei**, senza crearne un'altra: le variabili che assegna restano. Si scrive anche `.` (punto).

```
$ source /etc/os-release
$ echo "$PRETTY_NAME"
Rocky Linux 9.8 (Blue Onyx)
```

**Manuale:** `help source`; `man bash` › *SHELL BUILTIN COMMANDS*, riga 4296 (cerca `filename .arguments`)

### alias

° Un nome breve per un comando più lungo: `alias ll='ls -l'`. Da solo elenca quelli attivi.

**Manuale:** `help alias`; `man bash` › *ALIASES*, riga 2332

### hash

° Bash ricorda dove ha trovato i programmi già lanciati. `hash` mostra l'elenco, `hash -r` lo svuota (serve se un programma è stato spostato).

**Manuale:** `help hash`; `man bash` › *SHELL BUILTIN COMMANDS*, riga 4959

## Permessi e utenti

**EX200:** *List, set, and change standard ugo/rwx permissions*; *Create, delete, and modify local user accounts*; *Change passwords and adjust password aging for local user accounts*.

### chmod

*Change mode*: cambia i permessi di un file. Può farlo solo il proprietario, o root.

**Forma:** `chmod [opzioni] permessi file…`

I permessi si scrivono in due modi.

**A lettere:** chi, operazione, quali.

| Chi | Operazione | Quali |
|---|---|---|
| `u` *user*, il proprietario | `+` aggiunge | `r` leggere |
| `g` *group*, il gruppo | `-` toglie | `w` scrivere |
| `o` *others*, gli altri | `=` imposta esattamente | `x` eseguire (cartella: attraversare) |
| `a` *all*, tutti e tre | | |

**In ottale:** una cifra per il proprietario, una per il gruppo, una per gli altri. Ogni cifra è la somma di `r`=4, `w`=2, `x`=1.

```
 rwx   r-x   r--
4+2+1 4+0+1 4+0+0
  7     5     4      →  chmod 754 file
```

| Ottale | Permessi | Uso tipico |
|---|---|---|
| `644` | `rw-r--r--` | un file normale |
| `755` | `rwxr-xr-x` | un programma o una cartella |
| `600` | `rw-------` | un segreto: una chiave privata SSH |
| `700` | `rwx------` | una cartella privata: `~/.ssh` |

```
$ touch prova.sh
$ stat -c '%A %a' prova.sh
-rw-r--r-- 644
$ chmod u+x prova.sh
$ stat -c '%A %a' prova.sh
-rwxr--r-- 744
$ chmod 750 prova.sh
$ stat -c '%A %a' prova.sh
-rwxr-x--- 750
$ rm prova.sh
```

**Attenzione:** `chmod +x`, senza «chi», dà l'esecuzione a **tutti**. Solo al proprietario: `u+x`.

**Manuale:** `man chmod` › *DESCRIPTION*, riga 11

**Teoria:** [`chmod`](05-permessi.md#6-chmod-cambiare-i-permessi), [`rwx` su file e cartelle](05-permessi.md#4-r-w-e-x-sui-file-e-sulle-directory)

### umask

*User file-creation mode mask*, la maschera dei file nuovi: i permessi da **togliere** quando un file nasce. Un file parte da `666`, una cartella da `777`.

| Scrittura | Cosa fa |
|---|---|
| `umask` | mostra la maschera in ottale |
| `umask -S` | mostra i permessi che **restano**, a lettere (*symbolic*) |
| `umask 027` | la cambia, solo per quella shell |

```
$ umask
0022
$ umask -S
u=rwx,g=rx,o=rx
```

Con `0022` un file nuovo nasce `644` e una cartella `755`.

**Manuale:** `help umask`; `man bash` › *SHELL BUILTIN COMMANDS*, riga 6091

**Teoria:** [la umask](05-permessi.md#7-la-umask-i-permessi-dei-file-nuovi)

### sudo

*Substitute user do*: esegue **un** comando come root. Chiede la **tua** password e funziona se le regole di `/etc/sudoers` te lo permettono: su Rocky, se sei nel gruppo `wheel`.

```
$ cat /etc/shadow
cat: /etc/shadow: Permesso negato
$ whoami
dnasso
$ sudo whoami
root
```

**Attenzione**
- `sudo` vale per il comando, non per la redirezione: `sudo echo x > /etc/file` fallisce ([Redirezioni](#redirezioni)).
- In uno script lanciato già da root, come un provisioner di Vagrant, `$USER` è `root`: il nome dell'utente va scritto.

**Manuale:** `man 8 sudo` › *DESCRIPTION*, riga 18

### su

*Substitute user*: apre una shell come un altro utente. Chiede la password **dell'altro** (a root non la chiede).

| Scrittura | Cosa fa |
|---|---|
| `su - anna` | shell di login: home, ambiente e `PATH` di anna |
| `su anna` | cambia utente ma resta nella cartella e nell'ambiente di prima |

`exit` torna indietro.

**Manuale:** `man su` › *OPTIONS*, riga 56 (cerca `-, -l, --login`)

### useradd

Crea un utente. Serve `sudo`.

**Forma:** `useradd [opzioni] nome`

```
$ sudo useradd anna
$ id anna
uid=1002(anna) gid=1002(anna) gruppi=1002(anna)
$ sudo useradd anna
useradd: user 'anna' already exists
```

Su Rocky crea anche la home e un gruppo con lo stesso nome. L'utente nasce **senza password utilizzabile**: finché non la imposti con [passwd](#passwd) non può entrare con la password.

**Attenzione:** `newusers` è un altro comando: vuole un **file** con l'elenco degli utenti, non un nome.

**Manuale:** `man 8 useradd` › *DESCRIZIONE*, riga 14

### usermod

*User modify*: modifica un utente che esiste. Serve `sudo`.

| Opzione | Per esteso | Cosa fa |
|---|---|---|
| `-aG gruppo` | *append*, *groups* | **aggiunge** l'utente al gruppo |

```
$ sudo groupadd docenti
$ sudo usermod -aG docenti anna
$ id anna
uid=1002(anna) gid=1002(anna) gruppi=1002(anna),1003(docenti)
```

**Attenzione**
- `-G` senza `-a` **sostituisce** l'elenco: l'utente esce da tutti gli altri gruppi, `wheel` compreso.
- Il gruppo nuovo vale dal prossimo login: chi è già dentro deve uscire e rientrare.

**Manuale:** `man 8 usermod` › *OPZIONI*, riga 16 (cerca `--append`) · `man 8 usermod` › *OPZIONI*, riga 71 (cerca `--groups`)

**Teoria:** [proprietario e gruppo](05-permessi.md#8-proprietario-e-gruppo)

### groupadd

Crea un gruppo: `sudo groupadd docenti`. L'elenco dei gruppi è in `/etc/group`.

**Manuale:** `man 8 groupadd` › *DESCRIZIONE*, riga 9

### id

*Identity*: chi sei, o chi è un altro utente: numero (UID), gruppo principale (GID) e tutti i gruppi.

| Opzione | Per esteso | Cosa fa |
|---|---|---|
| `-u` | *user* | solo il numero dell'utente |
| `-nu` | *name* | il nome al posto del numero |

```
$ id -u
1000
$ id -nu
dnasso
$ sudo id -u
0
```

UID 0 è root: è il modo con cui uno script controlla di essere stato lanciato con `sudo`.

**Manuale:** `man id` › *DESCRIPTION*, riga 30 (cerca `--user`)

### whoami

*Who am I*: stampa il nome dell'utente corrente. È `id -un`.

**Manuale:** `man whoami` › *DESCRIPTION*, riga 9

### passwd

*Password*: cambia la password. Da solo la tua; con `sudo passwd anna` quella di un altro utente.

**Attenzione:** aggiorna `/etc/shadow`, non `/etc/passwd`, che nonostante il nome non contiene password.

**Manuale:** `man 1 passwd` › *DESCRIPTION*, riga 10

**Teoria:** [cambiare una password](08-utenti-gruppi-password.md#1-cambiare-una-password-passwd-e-chpasswd)

### chpasswd

*Change password*: come `passwd`, ma legge righe `utente:password` dall'input. Serve negli script, dove nessuno può rispondere alle domande.

```
$ echo 'anna:Prova-2026' | sudo chpasswd
```

**Attenzione:** la password scritta sulla riga resta nella cronologia della shell.

**Manuale:** `man 8 chpasswd` › *DESCRIZIONE*, riga 9

### chage

*Change age*: legge e cambia le scadenze della password di un utente.

**Forma:** `chage [opzioni] utente`

| Opzione | Per esteso | Cosa fa |
|---|---|---|
| `-l` | *list* | mostra le scadenze |
| `-M giorni` | *maxdays* | dopo quanti giorni la password scade |
| `-W giorni` | *warndays* | quanti giorni prima comincia l'avviso |
| `-d data` | *lastday* | la data dell'ultimo cambio: `AAAA-MM-GG`, o giorni dal 1° gennaio 1970 |
| `-I giorni` ° | *inactive* | quanti giorni dopo la scadenza l'account si blocca |

```
$ sudo chage -M 90 anna
$ sudo chage -W 5 anna
$ sudo chage -l anna
Ultimo cambio della password				: dic 28, 2026
Scadenza della password					: mar 28, 2027
Inattività della password				: mai
Scadenza dell'account					: mai
Numero minimo di giorni tra i cambi di password		: 0
Numero massimo di giorni tra i cambi di password	: 90
Giorni di preavviso prima della scadenza della password	: 5
```

**Attenzione**
- Per l'avviso è `-W`, non `-d`: `chage -d 5 anna` dice che la password è stata cambiata il 6 gennaio 1970, quindi è già scaduta.
- Per gli utenti che creerai **dopo** le scadenze sono in `/etc/login.defs`: cambiarlo non tocca quelli esistenti.

**Manuale:** `man chage` › *OPZIONI*, riga 77 (cerca `--warndays`) · `man chage` › *OPZIONI*, riga 63 (cerca `--maxdays`)

**Teoria:** [cambiare le scadenze](08-utenti-gruppi-password.md#5-cambiare-le-scadenze-di-un-utente-esistente-chage)

### chgrp

*Change group*: cambia il gruppo di un file: `chgrp docenti servizi.txt`.

```
$ chgrp docenti servizi.txt
chgrp: cambiamento del gruppo di 'servizi.txt': Operazione non permessa
$ sudo chgrp docenti servizi.txt
$ ls -l servizi.txt
-rw-r--r--. 1 dnasso docenti 79 28 dic 16.39 servizi.txt
$ sudo chgrp dnasso servizi.txt
```

Senza `sudo` il proprietario può dare al file solo un gruppo di cui fa parte.

**Manuale:** `man chgrp` › *DESCRIPTION*, riga 10

### chown

° *Change owner*: cambia il proprietario di un file, e volendo il gruppo: `sudo chown anna:docenti file`. Può farlo solo root.

**Manuale:** `man chown` › *DESCRIPTION*, riga 10

### visudo

° Apre `/etc/sudoers` nell'editor e, prima di salvarlo, controlla che la sintassi sia giusta: un errore in quel file può lasciarti senza `sudo`.

**Manuale:** `man 8 visudo` › *DESCRIPTION*, riga 9

### vipw

° Apre `/etc/passwd` nell'editor bloccandolo, così nessun altro programma lo modifica nel frattempo. Con `-s` (*shadow*) apre `/etc/shadow`.

**Manuale:** `man 8 vipw` › *OPZIONI*, riga 40 (cerca `--shadow`)

## Pacchetti

**EX200:** *Install and update software packages from Red Hat Network, a remote repository, or from the local file system*.

`dnf` lavora con i **repository** in rete: cerca, scarica, risolve le dipendenze. `rpm` interroga ciò che è **già installato**.

| Domanda | Comando |
|---|---|
| quale pacchetto devo installare per avere questo file? | `dnf provides` |
| di quale pacchetto installato è questo file? | `rpm -qf` |
| cosa c'è dentro un pacchetto installato? | `rpm -ql` |

### dnf

*Dandified YUM*, il successore di `yum`: installa, aggiorna e cerca pacchetti.

**Forma:** `dnf [opzioni] sottocomando [pacchetto…]`

| Sottocomando | Cosa fa | `sudo` |
|---|---|---|
| `install nome…` | installa, con le dipendenze | sì |
| `provides file` | quale pacchetto contiene quel file | no |
| `info nome` | versione, dimensione, repository, descrizione | no |
| `list installed` | i pacchetti installati | no |
| `check-update` | gli aggiornamenti disponibili, senza installarli | no |
| `repolist` | i repository attivi; con `--all` anche quelli spenti | no |
| `repoquery nome` | interroga i repository, con risposte adatte a uno script | no |
| `config-manager --add-repo URL` | aggiunge un repository | sì |

| Opzione | Per esteso | Cosa fa |
|---|---|---|
| `-y` | *assumeyes* | risponde sì a tutte le domande |
| `--latest-limit=1` | «solo l'ultima» | con `repoquery`: solo la versione più recente |
| `--assumeno` ° | «rispondi no» | mostra cosa farebbe, senza farlo |
| `--setopt=install_weak_deps=False` ° | *set option* | non installa i pacchetti solo consigliati |

```
$ dnf -q provides /usr/bin/crontab
cronie-1.5.7-16.el9.x86_64 : Cron daemon for executing programs at set times
Repo         : @System
Corrispondenza trovata in:
Nome file   : /usr/bin/crontab
…
$ dnf install zsh
Errore: Questo comando deve essere eseguito con privilegi di superuser …
$ sudo dnf -y install zsh
…
Installati:
  zsh-5.8-9.el9.x86_64
…
```

**Attenzione**
- In uno script `install` senza `-y` si ferma ad aspettare una risposta che nessuno darà.
- Il nome del pacchetto non è sempre quello del comando: il comando `nc` è nel pacchetto `nmap-ncat`. Se `install` non trova, usa `provides`.
- `config-manager` fa parte del pacchetto `dnf-plugins-core`: se manca, installa prima quello.

**Manuale:** `man 8 dnf` › *OPTIONS*, riga 119 · `man 8 dnf` › *COMMANDS*, riga 474 · `man 8 dnf` › *OPTIONS*, riga 468 (cerca `--assumeyes`) · `man 8 dnf-config-manager` › *OPTIONS*, riga 27 (cerca `--add-repo`)

**Teoria:** [gestione dei pacchetti](07-gestione-pacchetti.md)

### rpm

*RPM Package Manager*: interroga i pacchetti installati.

**Forma:** `rpm -q [opzioni] pacchetto` (`-q`, *query*, «interroga»)

| Opzione | Per esteso | Cosa fa |
|---|---|---|
| `-q nome` | *query* | è installato? in quale versione? |
| `-qf file` | *file* | di quale pacchetto è questo file |
| `-ql nome` | *list* | tutti i file del pacchetto |
| `-qc nome` | *configfiles* | solo i file di configurazione |
| `-q --scripts nome` | «script» | i comandi eseguiti all'installazione e alla rimozione |

```
$ rpm -q httpd
httpd-2.4.62-18.el9_9.1.x86_64
$ rpm -q nonesiste
il pacchetto nonesiste non è stato installato
$ rpm -qf /usr/bin/passwd
passwd-0.80-12.el9.x86_64
$ rpm -qc sudo
/etc/dnf/protected.d/sudo.conf
/etc/pam.d/sudo
/etc/pam.d/sudo-i
/etc/sudo-ldap.conf
/etc/sudo.conf
/etc/sudoers
```

**Attenzione**
- `-qc httpd` non mostra `httpd.conf`: il file è nel pacchetto `httpd-core`. Se non trovi un file, chiedi di chi è con `-qf`.
- `rpm -q` conosce solo i pacchetti installati: per gli altri c'è `dnf info`.

**Manuale:** `man 8 rpm` › *DESCRIPTION* › *FILE SELECTION OPTIONS:*, riga 635 (cerca `-c, --configfiles`) · `man 8 rpm` › *DESCRIPTION* › *PACKAGE SELECTION OPTIONS:*, riga 473 (cerca `-f, --file FILE`)

### dpkg

*Debian package*: il corrispondente di `rpm` su Debian. `dpkg -S /usr/bin/ssh` (*search*) dice di quale pacchetto è un file, come `rpm -qf`.

**Attenzione:** su un link creato dal sistema delle alternative (come `/usr/bin/nc`) non trova nessun pacchetto: prima arriva al file vero con [readlink](#readlink) `-f`.

**Manuale:** sulla Debian, `man dpkg`; su Rocky non c'è

### update-alternatives

° Sceglie quale programma risponde a un nome quando più pacchetti lo offrono. `update-alternatives --display nc` mostra la scelta attuale.

**Manuale:** `man 8 update-alternatives` › *OPTIONS* › *ACTIONS*, riga 259 (cerca `^ *--display name`)

## Servizi e processi

**EX200:** *Start, stop, and check the status of network services*; *Configure systems to boot into a specific target automatically*.

### systemctl

*System control*: comanda systemd, il programma che avvia e tiene d'occhio i servizi.

**Forma:** `systemctl [opzioni] sottocomando servizio…`

Un servizio ha due stati **indipendenti**: se gira adesso e se partirà al prossimo avvio.

| | Adesso | Al prossimo avvio |
|---|---|---|
| accendere | `start` | `enable` |
| controllare | `is-active` | `is-enabled` |
| tutti e due insieme | `enable --now` | `enable --now` |

| Sottocomando | Cosa fa | `sudo` |
|---|---|---|
| `status` | stato, processo principale, ultime righe di log | no |
| `start` | avvia adesso | sì |
| `enable` | avvia a ogni accensione | sì |
| `enable --now` | le due cose insieme | sì |
| `is-active` | una parola: `active`, `inactive`… | no |
| `is-enabled` | una parola: `enabled`, `disabled`… | no |
| `reload` | rilegge la configurazione senza fermare il servizio | sì |

```
$ systemctl is-active httpd
inactive
$ sudo systemctl start httpd
$ systemctl is-active httpd
active
$ systemctl is-enabled httpd
disabled
$ sudo systemctl enable httpd
Created symlink /etc/systemd/system/multi-user.target.wants/httpd.service → …
$ systemctl status httpd
● httpd.service - The Apache HTTP Server
     Loaded: loaded (/usr/lib/systemd/system/httpd.service; enabled; preset: disabled)
     Active: active (running) since Mon 2026-12-28 16:18:55 CET; 473ms ago
       Docs: man:httpd.service(8)
   Main PID: 55926 (httpd)
…
```

In `status` contano due righe: `Loaded` (la parola dopo il percorso dice se è abilitato) e `Active` (se gira, e da quando). Si esce con `q`.

**Attenzione**
- `enable` da solo **non avvia** il servizio, `start` da solo non lo riaccende dopo un riavvio.
- `is-active` e `is-enabled` hanno anche il codice di uscita giusto: si possono usare in un `if`.
- Se il servizio non parte, le ultime righe di `status` di solito dicono perché.

**Manuale:** `man systemctl` › *COMMANDS* › *Unit Commands (Introspection and Modification)*, riga 287 (cerca `start PATTERN`) · `man systemctl` › *COMMANDS* › *Unit File Commands*, riga 553 (cerca `enable UNIT`) · `man systemctl` › *OPTIONS*, riga 1592 (cerca `^ *--now`)

**Teoria:** [prima del firewall: il servizio deve girare](25-firewalld.md#1-prima-del-firewall-il-servizio-deve-girare)

### ps

*Process status*: fotografa i processi in esecuzione.

**Forma:** `ps [opzioni]` (senza opzioni: solo quelli del tuo terminale)

| Opzione | Per esteso | Cosa fa |
|---|---|---|
| `-e` | — | tutti i processi |
| `-f` | *full-format* | anche utente, PID del padre e riga di comando completa |
| `-o colonne` | *format* | solo le colonne scelte: `-o pid,ppid,args` |
| `-H` | *hierarchy* | rientra i figli sotto il padre |
| `-j` | *jobs format* | aggiunge gruppo di processi e sessione |

```
$ ps -ef | head -n 2
UID          PID    PPID  C STIME TTY          TIME CMD
root           1       0  0 16:07 ?        00:00:05 /usr/lib/systemd/systemd …
$ ps -ef | grep crond
root       30885       1  0 16:12 ?        00:00:00 /usr/sbin/crond -n
dnasso     55910   55879  0 16:18 ?        00:00:00 grep crond
```

`PID` è il numero del processo, `PPID` (*parent*) quello di chi l'ha creato, `TTY` il terminale (`?` = nessuno).

**Attenzione:** cercando con `ps -ef | grep nome` compare anche il `grep` stesso.

**Manuale:** `man ps` › *SIMPLE PROCESS SELECTION*, riga 116 (cerca `^ *-e`) · `man ps` › *OUTPUT FORMAT CONTROL*, riga 313 (cerca `-o format`)

### kill

Manda un **segnale** a un processo. Nonostante il nome non lo uccide per forza: dipende dal segnale e da come il processo reagisce.

**Forma:** `kill [-segnale] PID…` (senza segnale: `TERM`, la richiesta di terminare)

| Segnale | Cosa chiede |
|---|---|
| `TERM` | di terminare, con il tempo di fare pulizia |
| `USR1` | niente di prestabilito: il significato lo dà il programma, con [trap](#trap) |

```
$ bash -c 'trap "echo ricevuto" USR1; sleep 3; echo fine' &
[1] 62576
$ sleep 1; kill -USR1 $!
$ wait
ricevuto
fine
[1]+  Completato              bash -c 'trap "echo ricevuto" USR1; sleep 3; echo fine'
```

`$!` è il PID del comando lanciato con `&`; `sleep 1` gli dà il tempo di preparare la trappola. Il segnale arriva subito, ma bash esegue la trappola solo quando il comando in corso (`sleep 3`) è finito. Senza `trap`, `USR1` avrebbe terminato il processo.

**Manuale:** `help kill`; `man kill` › *OPTIONS*, riga 61 (cerca `--signal`)

### crontab

*Cron table*: la tabella dei comandi da eseguire a orari fissi. Ogni utente ha la sua; con `sudo` è quella di root.

| Opzione | Per esteso | Cosa fa |
|---|---|---|
| `-e` | *edit* | apre la tabella nell'editor |
| `-l` | *list* | la mostra |

Ogni riga ha cinque campi per il quando, poi il comando:

```
30  4  *  *  1   /usr/local/bin/pulizia
│   │  │  │  │   └─ comando, con il percorso completo
│   │  │  │  └─ giorno della settimana (0-7: 0 e 7 domenica, 1 lunedì)
│   │  │  └─ mese (1-12)
│   │  └─ giorno del mese (1-31)
│   └─ ora (0-23)
└─ minuto (0-59)
```

`*` vuol dire «ogni»: questa riga gira ogni lunedì alle 4:30.

**Attenzione:** cron parte con un ambiente ridotto, senza il tuo `PATH`: scrivi i percorsi completi.

**Manuale:** `man 1 crontab` › *OPTIONS*, riga 63 (cerca `^ *-e`) · `man 5 crontab` › *DESCRIPTION*, riga 119 (cerca `day of week`)

### journalctl

° *Journal control*: legge il log di systemd. `sudo journalctl -u httpd` mostra solo le righe di un servizio (`-u`, *unit*).

**Manuale:** `man journalctl` › *FILTERING OPTIONS*, riga 205 (cerca `-u, --unit`)

## Dischi e file system

**EX200:** *List, create, delete partitions on MBR and GPT disks*; *Create and remove physical volumes*; *Assign physical volumes to volume groups*; *Create and delete logical volumes*.

Gli strati, dal disco alla cartella, e chi lavora su ognuno:

| Strato | Che cos'è | Comandi |
|---|---|---|
| disco e partizione | `sdb` e una sua parte, `sdb1` | [lsblk](#lsblk), [fdisk](#fdisk), [parted](#parted) |
| PV, *physical volume* | un disco o una partizione affidati a LVM | [pvcreate](#pvcreate) |
| VG, *volume group* | lo spazio di più PV messo insieme | [vgextend](#vgextend) |
| LV, *logical volume* | una fetta del VG, che si usa come una partizione | [lvextend](#lvextend) |
| file system | l'organizzazione dei file: `xfs`, `ext4` | [mkfs](#mkfs), [xfs_growfs](#xfs_growfs), [resize2fs](#resize2fs) |
| punto di montaggio | la cartella in cui si vede, per esempio `/home` | [mount](#mount), [umount](#umount), [findmnt](#findmnt) |

Senza LVM i tre strati in mezzo non ci sono: il file system sta direttamente sulla partizione.

I comandi di partizioni e LVM li hai usati il 09/11 e installando Arch (30/10 – 02/11), ma di quei giorni non è rimasta la traccia delle opzioni: qui ci sono quelle del capitolo 14.

### lsblk

*List block devices*: dischi, partizioni e volumi logici, ad albero. È il primo comando da lanciare: legge soltanto.

```
$ lsblk
NAME         MAJ:MIN RM  SIZE RO TYPE MOUNTPOINTS
sda            8:0    0   30G  0 disk
├─sda1         8:1    0    1G  0 part /boot
├─sda2         8:2    0 28,5G  0 part /
…
sdb            8:16   0    2G  0 disk
└─sdb1         8:17   0  600M  0 part
  └─vg0-dati 253:0    0  300M  0 lvm  /mnt/dati
sdc            8:32   0    1G  0 disk
```

`TYPE` è lo strato (`disk`, `part`, `lvm`), `MOUNTPOINTS` la cartella su cui è montato, `MAJ:MIN` il numero del dispositivo per il kernel. Qui `dati` è un volume del gruppo `vg0` e sta sulla partizione `sdb1`; `sdc` non ha righe sotto: è un disco vuoto.

**Manuale:** `man 8 lsblk` › *DESCRIPTION*, riga 9

**Teoria:** [leggere `lsblk`](14-storage-dischi-partizioni-lvm.md#3-leggere-lsblk)

### findmnt

*Find mount*: i file system montati, con tipo e opzioni. Con un percorso dice se quel percorso **è** un punto di montaggio.

```
$ findmnt /boot
TARGET SOURCE    FSTYPE OPTIONS
/boot  /dev/sda1 xfs    rw,relatime,seclabel,attr2,inode64,…
$ findmnt /etc
$ echo $?
1
```

`/etc` non stampa niente: è una cartella normale di `/`, non un montaggio.

**Manuale:** `man 8 findmnt` › *DESCRIPTION*, riga 14

### mount

«Montare»: attacca un file system a una cartella, che da quel momento ne mostra il contenuto.

**Forma:** `mount [-t tipo] [-o opzioni] dispositivo cartella`

| Opzione | Per esteso | Cosa fa |
|---|---|---|
| `-o a,b` | *options* | opzioni di montaggio separate da virgole, senza spazi: `ro` sola lettura, `uid=1000` proprietario |
| `-t tipo` | *types* | il tipo di file system; di solito lo riconosce da solo |

```
sudo mount /dev/vg0/dati /mnt/dati
```

**Attenzione:** dura fino allo spegnimento. Ciò che la cartella conteneva prima non è perso: è solo coperto.

**Manuale:** `man 8 mount` › *COMMAND-LINE OPTIONS*, riga 494 (cerca `-o, --options opts`) · `man 8 mount` › *COMMAND-LINE OPTIONS*, riga 579 (cerca `--types`)

### umount

*Unmount* (senza la prima `n`): stacca un file system dalla sua cartella: `sudo umount /mnt/dati`.

**Attenzione:** `target is busy` vuol dire che qualcuno lo sta usando. Spesso sei tu: basta che una shell abbia quella cartella come cartella corrente. `cd` altrove e riprova.

**Manuale:** `man 8 umount` › *DESCRIPTION*, riga 13

### fdisk

*Fixed disk*: crea e cancella partizioni, con un menu a lettere. Con `-l` (*list*) mostra la tabella senza toccare niente.

| Tasto | Cosa fa |
|---|---|
| `p` | *print*: mostra la tabella |
| `n` | *new*: crea una partizione |
| `d` | *delete*: ne cancella una |
| `t` | *type*: cambia il tipo |
| `w` | *write*: scrive sul disco ed esce |
| `q` | *quit*: esce **senza** scrivere |

**Attenzione:** fino a `w` non è cambiato niente. Dopo, sì: controlla prima con `lsblk` di avere il disco giusto.

**Manuale:** `man 8 fdisk` › *OPTIONS*, riga 67 (cerca `--list`); i tasti sono in `m` (*menu*), dentro `fdisk`

**Teoria:** [la tabella delle partizioni](14-storage-dischi-partizioni-lvm.md#5-la-tabella-delle-partizioni)

### parted

*Partition editor*: come `fdisk`, ma scrive **subito** ogni modifica, senza una conferma finale.

**Manuale:** `man 8 parted` › *DESCRIPTION*, riga 9

### mkfs

*Make file system*: crea un file system vuoto su una partizione o su un volume logico. `mkfs.xfs` e `mkfs.ext4` sono i comandi per i due tipi più comuni.

```
sudo mkfs.xfs /dev/vg0/dati
```

**Attenzione:** cancella ciò che c'era. `mkfs.xfs` si ferma se trova già un file system; non insistere senza aver ricontrollato il nome.

**Manuale:** `man 8 mkfs` › *OPTIONS*, riga 27 (cerca `--type`) · `man 8 mkfs.xfs` › *DESCRIPTION*, riga 14

### mkswap

*Make swap*: prepara una partizione o un volume come area di *swap*, la memoria di riserva su disco.

**Manuale:** `man 8 mkswap` › *DESCRIPTION*, riga 9

### Ingrandire un volume con LVM

La ricetta del capitolo 14, con l'output di una VM di prova. Contesto: il gruppo `vg0` sta su `sdb1` e contiene il volume `dati`, montato su `/mnt/dati`; `sdc` è un disco vuoto da aggiungere.

| Passo | Strato | Comando |
|---|---|---|
| 1 | il disco diventa un PV | `sudo pvcreate /dev/sdc` |
| 2 | il PV entra nel gruppo | `sudo vgextend vg0 /dev/sdc` |
| 3 | il volume cresce | `sudo lvextend -L +200M /dev/vg0/dati` |
| 4 | il file system occupa lo spazio nuovo | `sudo xfs_growfs /mnt/dati` (ext4: `sudo resize2fs /dev/vg0/dati`) |

I passi 3 e 4 insieme: `sudo lvextend -r -L +200M /dev/vg0/dati`.

```
$ df -h --output=size /mnt/dati | tail -n 1
 236M
$ sudo lvextend -L +200M /dev/vg0/dati
  Size of logical volume vg0/dati changed from 300,00 MiB … to 500,00 MiB ….
  Logical volume vg0/dati successfully resized.
$ df -h --output=size /mnt/dati | tail -n 1
 236M
$ sudo xfs_growfs /mnt/dati | tail -n 1
data blocks changed from 76800 to 128000
$ df -h --output=size /mnt/dati | tail -n 1
 436M
```

Dopo il passo 3 `df` non si è mosso: il file system non sa che il volume è cresciuto finché non lo ingrandisci.

### pvcreate

*Physical volume create*: prepara un disco o una partizione per LVM: `sudo pvcreate /dev/sdc`.

**Manuale:** `man 8 pvcreate` › *DESCRIPTION*, riga 10

### vgextend

*Volume group extend*: aggiunge un PV a un gruppo che esiste: `sudo vgextend vg0 /dev/sdc`.

**Manuale:** `man 8 vgextend` › *DESCRIPTION*, riga 10

### lvextend

*Logical volume extend*: ingrandisce un volume logico.

| Opzione | Per esteso | Cosa fa |
|---|---|---|
| `-L +10G` | *size* | aggiunge 10 GiB; senza `+`, porta la dimensione **a** 10 GiB |
| `-r` | *resizefs* | ingrandisce anche il file system |

**Attenzione:** senza `-r` il file system resta com'era: serve ancora `xfs_growfs` o `resize2fs`.

**Manuale:** `man 8 lvextend` › *OPTIONS*, riga 338 per `-L`; `man 8 lvextend` › *OPTIONS*, riga 332 per `-r`

**Teoria:** [perché esiste LVM](14-storage-dischi-partizioni-lvm.md#8-perché-esiste-lvm-anteprima)

### xfs_growfs

*XFS grow file system*: fa occupare a un XFS tutto lo spazio del suo volume. Vuole la **cartella** su cui è montato: `sudo xfs_growfs /mnt/dati`.

**Manuale:** `man 8 xfs_growfs` › *DESCRIPTION*, riga 13

### resize2fs

*Resize ext2 file system* (vale anche per ext3 ed ext4): come `xfs_growfs`, ma vuole il **dispositivo**: `sudo resize2fs /dev/vg0/dati`.

**Manuale:** `man 8 resize2fs` › *DESCRIPTION*, riga 10

### modinfo

*Module information*: descrive un modulo del kernel che sta sul disco, caricato o no. Se risponde `Module … not found`, il modulo non è installato.

**Manuale:** `man 8 modinfo` › *DESCRIPTION*, riga 13

### lsmod

*List modules*: i moduli **caricati** adesso.

```
$ lsmod | grep '^xfs'
xfs                  3092480  2
```

**Manuale:** `man 8 lsmod` › *DESCRIPTION*, riga 9

## Rete

**EX200:** *Configure networking and hostname resolution statically or dynamically*; *Restrict network access using firewall-cmd/firewall*.

Quando un servizio non risponde, si controlla dal basso verso l'alto. Ogni riga ha senso solo se quella prima va bene:

| Domanda | Comando | Dove si lancia |
|---|---|---|
| la macchina ha un indirizzo? | `ip -br addr` | server |
| la raggiungo? | `ping -c 2 INDIRIZZO` | client |
| il servizio gira? | `systemctl is-active httpd` | server |
| ascolta su quella porta, e su quale indirizzo? | `sudo ss -tlnp` | server |
| il firewall la lascia passare? | `sudo firewall-cmd --list-all` | server |
| risponde? | `curl -v http://INDIRIZZO/` | client |

Il messaggio d'errore dice già a che punto ti sei fermato:

| Messaggio | Chi ha risposto | Dove guardare |
|---|---|---|
| `Connessione rifiutata` (*Connection refused*) | il kernel del server: su quella porta non ascolta nessuno | servizio spento, porta sbagliata |
| `Nessun instradamento per l'host` (*No route to host*) | il firewall del server, che rifiuta, oppure la macchina non c'è | `firewall-cmd`, indirizzo |
| nessuna risposta, poi tempo scaduto (*timed out*) | nessuno | firewall che scarta, macchina spenta |
| `403`, `404` | il server web: rete, servizio e firewall vanno bene | permessi, SELinux, percorso della pagina |

### curl

*Client URL*: chiede una pagina a un server e la stampa. È il modo più rapido per provare un servizio web.

**Forma:** `curl [opzioni] URL`

| Opzione | Per esteso | Cosa fa |
|---|---|---|
| `-v` | *verbose* | mostra tutta la conversazione: `*` note di curl, `>` inviato, `<` ricevuto |
| `-I` | *head* | solo le intestazioni della risposta |
| `-f` | *fail* | se il server risponde con un errore (4xx, 5xx) non stampa la pagina e fallisce |
| `-i` ° | *include* | intestazioni **e** pagina |
| `-o file` ° | *output* | salva nel file |
| `-O` ° | *remote-name* | salva con il nome che il file ha sul server |
| `-L` ° | *location* | segue i reindirizzamenti |
| `-s` ° | *silent* | niente barra di avanzamento né messaggi d'errore |
| `-S` ° | *show-error* | insieme a `-s`, rimette i messaggi d'errore |
| `-w formato` ° | *write-out* | alla fine stampa i dati richiesti sul trasferimento |
| `-H 'Nome: valore'` ° | *header* | aggiunge un'intestazione alla richiesta |
| `-X METODO` ° | *request* | cambia il metodo della richiesta |
| `-d dati` ° | *data* | invia dati al server (con il metodo POST) |

```
$ curl http://127.0.0.1/
pagina di prova
$ curl -v http://127.0.0.1/manca
*   Trying 127.0.0.1:80...
* Connected to 127.0.0.1 (127.0.0.1) port 80 (#0)
> GET /manca HTTP/1.1
> Host: 127.0.0.1
> User-Agent: curl/7.76.1
> Accept: */*
> 
* Mark bundle as not supporting multiuse
< HTTP/1.1 404 Not Found
…
$ curl http://127.0.0.1:81/
curl: (7) Failed to connect to 127.0.0.1 port 81: Connessione rifiutata
```

**Attenzione:** senza `-f`, `curl` è «riuscito» anche se la pagina è un errore 404: il server ha risposto. In uno script usa `-f`.

**Manuale:** `man curl` › *OPTIONS*, riga 3470 (cerca `^ *-v, --verbose`) · `man curl` › *OPTIONS*, riga 985 (cerca `^ *-f, --fail`) · `man curl` › *EXIT CODES*, riga 3884

**Teoria:** [HTTP e `curl`](16-fondamenti-networking.md#6-http-e-curl), [leggere gli errori di connessione](16-fondamenti-networking.md#5-leggere-gli-errori-di-connessione-chi-ha-risposto)

### ip

Mostra e configura interfacce, indirizzi e percorsi. Ha preso il posto di `ifconfig`.

**Forma:** `ip [opzioni] oggetto [comando]` (oggetti e comandi si possono abbreviare: `ip a` = `ip address show`)

| Scrittura | Cosa fa |
|---|---|
| `ip -br addr` | una riga per interfaccia (*brief*): nome, stato, indirizzi |
| `ip address show` | tutti i dettagli |

```
$ ip -br addr
lo               UNKNOWN        127.0.0.1/8
eth0             UP             10.0.2.15/24 …
…
$ ip address show eth0
2: eth0: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1500 …
    link/ether 08:00:27:c2:33:d8 brd ff:ff:ff:ff:ff:ff
    altname enp0s3
    inet 10.0.2.15/24 brd 10.0.2.255 scope global dynamic noprefixroute eth0
…
```

`link/ether` è l'indirizzo MAC della scheda, `inet` l'indirizzo IPv4 con la maschera (`/24`), `lo` la macchina che parla con sé stessa.

**Attenzione:** `ipconfig` è di Windows. Sul Mac si usa `ifconfig`.

**Manuale:** `man 8 ip` › *OPTIONS*, riga 120 (cerca `-brief`) · `man 8 ip-address` › *DESCRIPTION* › *ip address show - look at protocol addresses*, riga 192 (cerca `ip address show`)

**Teoria:** [interfacce e indirizzi](16-fondamenti-networking.md#2-interfacce-e-indirizzi-ip-address-show)

### ss

*Socket statistics*: quali porte sono in ascolto e quali connessioni sono aperte.

| Opzione | Per esteso | Cosa fa |
|---|---|---|
| `-t` | *tcp* | solo TCP |
| `-l` | *listening* | solo le porte in **ascolto** |
| `-n` | *numeric* | i numeri di porta, non i nomi dei servizi |
| `-p` | *processes* | quale programma la usa (serve `sudo`) |

```
$ sudo ss -tlnp
State  Recv-Q Send-Q Local Address:Port Peer Address:PortProcess
LISTEN 0      128          0.0.0.0:22        0.0.0.0:*    users:(("sshd",…
LISTEN 0      511                *:80              *:*    users:(("httpd",…
```

La colonna che conta è `Local Address:Port`. `0.0.0.0` e `*` vogliono dire «da qualunque indirizzo»; `127.0.0.1` solo dalla macchina stessa.

**Attenzione:** in ascolto non vuol dire raggiungibile: in mezzo può esserci il firewall.

**Manuale:** `man 8 ss` › *OPTIONS*, riga 44 (cerca `--listening`) · `man 8 ss` › *OPTIONS*, riga 306 (cerca `--tcp`)

**Teoria:** [socket e ascolto](16-fondamenti-networking.md#9-socket-ascolto-e-indirizzo-di-ascolto)

### firewall-cmd

*Firewall command*: comanda firewalld, il firewall di Rocky. Serve `sudo`.

**Forma:** `firewall-cmd [--permanent] --azione[=valore]`

Le regole vivono in due posti: quelle **attive** adesso (*runtime*) e quelle **scritte su disco** (*permanent*).

```
sudo firewall-cmd --add-service=http              # attiva subito, sparisce al riavvio
sudo firewall-cmd --permanent --add-service=http  # scritta su disco, non ancora attiva
sudo firewall-cmd --reload                        # le regole su disco diventano attive
```

| Opzione | Cosa fa |
|---|---|
| `--add-service=http` | permette un servizio per nome |
| `--permanent` | scrive su disco invece di agire adesso |
| `--reload` | rilegge le regole dal disco |
| `--list-all` | tutto ciò che è permesso nella zona predefinita |
| `--add-port=2223/tcp` | permette una porta: numero **e** protocollo |
| `--list-services` | solo i servizi permessi |
| `--get-services` | i nomi di servizio che conosce |
| `--add-forward-port=…` ° | inoltra una porta verso un'altra: non apre un servizio |

```
$ sudo firewall-cmd --permanent --add-service=http
success
$ sudo firewall-cmd --list-services
cockpit dhcpv6-client ssh
$ sudo firewall-cmd --reload
success
$ sudo firewall-cmd --list-services
cockpit dhcpv6-client http ssh
```

**Attenzione**
- Dopo `--permanent` serve `--reload`: senza, la regola parte solo al prossimo avvio.
- `--reload` cancella le regole solo runtime.
- `--list-services` non mostra le porte aperte con `--add-port`: usa `--list-all`.
- Il servizio si chiama `http`, non `httpd`: `httpd` è il programma.

**Manuale:** `man firewall-cmd` › *OPTIONS* › *Permanent Options*, riga 102 (cerca `--permanent`) · `man firewall-cmd` › *OPTIONS* › *Options to Adapt and Query Zones and Policies*, riga 284 (cerca `--add-service=service`) · `man firewall-cmd` › *OPTIONS* › *Status Options*, riga 49 (cerca `--reload`)

**Teoria:** [firewalld](25-firewalld.md)

### ping

Chiede a una macchina «ci sei?» e misura quanto ci mette a rispondere. Si ferma con Ctrl+C, o da solo con `-c 2` (*count*).

```
$ ping -c 2 10.0.2.2
PING 10.0.2.2 (10.0.2.2) 56(84) bytes of data.
64 bytes from 10.0.2.2: icmp_seq=1 ttl=64 time=0.241 ms
64 bytes from 10.0.2.2: icmp_seq=2 ttl=64 time=0.605 ms

--- 10.0.2.2 ping statistics ---
2 packets transmitted, 2 received, 0% packet loss, time 1013ms
rtt min/avg/max/mdev = 0.241/0.423/0.605/0.182 ms
```

`10.0.2.2` è il router che VirtualBox mette davanti alla VM nella rete NAT. `time` è il tempo di andata e ritorno, `0% packet loss` vuol dire che sono arrivate tutte le risposte.

**Attenzione:** nessuna risposta non prova che la macchina sia spenta: alcuni firewall scartano il ping. E una risposta non dice niente sui servizi.

**Manuale:** `man 8 ping` › *OPTIONS*, riga 50 (cerca `^ *-c count`)

### nc

*Netcat*: apre una connessione TCP a mano, o ascolta su una porta. Su Rocky il comando `nc` è `ncat` (pacchetto `nmap-ncat`).

| Scrittura | Cosa fa |
|---|---|
| `nc HOST PORTA` | si collega: ciò che scrivi parte, ciò che arriva si vede |
| `nc -l PORTA` | ascolta (*listen*) e aspetta una connessione |
| `nc HOST PORTA < /dev/null` | si collega, non manda niente e chiude: prova se la porta è aperta |

```
$ nc 127.0.0.1 80 < /dev/null && echo aperta
aperta
$ nc 127.0.0.1 81 < /dev/null && echo aperta
Ncat: Connection refused.
```

**Attenzione:** su Debian `nc` è un altro programma, con opzioni diverse (`nc -l -p PORTA`). Prima di usarlo guarda `nc -h`.

**Manuale:** `man ncat` › *LISTEN MODE OPTIONS*, riga 149 (cerca `--listen .Listen`) · `man ncat` › *CONNECT MODE AND LISTEN MODE*, riga 85

**Teoria:** [`nc`](16-fondamenti-networking.md#12-nc-netcat)

### getent

° *Get entries*: chiede un nome al sistema nello stesso modo in cui lo chiedono i programmi, quindi anche a `/etc/hosts` e al DNS.

**Forma:** `getent hosts nome`

**Manuale:** `man getent` › *DESCRIPTION*, riga 55 (cerca `^ *hosts`)

**Teoria:** [nomi e indirizzi](16-fondamenti-networking.md#11-nomi-e-indirizzi)

### ifconfig, route (Mac)

Sul Mac `ip` non c'è:

| Mac | Rocky | Cosa fa |
|---|---|---|
| `ifconfig` | `ip address show` | interfacce e indirizzi |
| `route -n get INDIRIZZO` | `ip route get INDIRIZZO` ° | da quale interfaccia esce un pacchetto per quell'indirizzo |

## SSH e SELinux

**EX200:** *Access remote systems using SSH*; *Configure key-based authentication for SSH*; *Securely transfer files between systems*.

### ssh

*Secure shell*: apre una shell su un'altra macchina, o ci esegue un solo comando, attraverso una connessione cifrata.

**Forma:** `ssh [opzioni] utente@host [comando]`

| Opzione | Per esteso | Cosa fa |
|---|---|---|
| `-p 2222` | *port* | la porta del server, se non è la 22 |
| `-i file` | *identity* | la chiave **privata** da usare |
| `-v` | *verbose* | racconta ogni passo: serve quando non entra |

```
$ ssh anna@127.0.0.1 whoami
anna
$ ssh -p 2299 anna@127.0.0.1
ssh: connect to host 127.0.0.1 port 2299: Connection refused
$ ssh -v -i ~/chiavi/id_prova anna@127.0.0.1 true
…
debug1: Offering public key: /home/dnasso/chiavi/id_prova ED25519 SHA256:…
debug1: Server accepts key: /home/dnasso/chiavi/id_prova ED25519 SHA256:…
Authenticated to 127.0.0.1 ([127.0.0.1]:22) using "publickey".
…
```

Nel racconto di `-v` si cercano tre righe: la chiave offerta, la chiave accettata, il metodo con cui sei entrato.

**Attenzione**
- `Permission denied (publickey…)`: il server ha risposto, ma nessuna delle tue chiavi va bene.
- `Connection refused`: su quella porta non ascolta nessuno. Non è un problema di chiavi.
- Per tornare indietro: `exit`. Se non sei più sicuro di quale macchina hai davanti: `hostname`.

**Manuale:** `man ssh` › *DESCRIPTION*, riga 142 (cerca `^ *-i identity_file`) · `man ssh` › *DESCRIPTION*, riga 355 (cerca `-p port$`) · `man ssh` › *DESCRIPTION*, riga 433 (cerca `Verbose mode`)

**Teoria:** [SSH](26-ssh.md)

### ssh-keygen

*SSH key generator*: crea una coppia di chiavi. La **privata** resta tua; la **pubblica** (`.pub`) si copia sui server.

| Opzione | Per esteso | Cosa fa |
|---|---|---|
| `-t ed25519` | *type* | il tipo di chiave: `ed25519`, `rsa` |
| `-b 4096` | *bits* | la lunghezza; serve con `rsa` |
| `-R host` ° | — | toglie da `known_hosts` la chiave di quel server |

```
$ ssh-keygen -t ed25519
Generating public/private ed25519 key pair.
Enter file in which to save the key (/home/dnasso/.ssh/id_ed25519):
…
```

La *passphrase* che chiede protegge il file della chiave privata: non è la password del server.

**Attenzione**
- Non rispondere `y` a `Overwrite`: la vecchia chiave sarebbe persa, e con lei l'accesso ai server che la conoscono.
- `REMOTE HOST IDENTIFICATION HAS CHANGED`: il server ha un'altra identità. Normale se hai ricreato la VM (e allora `-R`), sospetto in ogni altro caso.

**Manuale:** `man ssh-keygen` › *DESCRIPTION*, riga 318 (cerca `^ *-t ecdsa`) · `man ssh-keygen` › *DESCRIPTION*, riga 301 (cerca `^ *-R hostname`)

**Teoria:** [la coppia di chiavi](26-ssh.md#2-la-coppia-di-chiavi), [`known_hosts`](26-ssh.md#6-il-server-si-presenta-known_hosts)

### ssh-copy-id

Installa la tua chiave **pubblica** su un server: la aggiunge a `~/.ssh/authorized_keys` dell'utente, con i permessi giusti. Per l'ultima volta chiede la password.

**Forma:** `ssh-copy-id [-i chiave.pub] utente@host`

| Opzione | Per esteso | Cosa fa |
|---|---|---|
| `-i chiave.pub` | *identity* | quale chiave installare |

```
$ ssh-copy-id -i ~/chiavi/id_prova.pub anna@127.0.0.1
…
Number of key(s) added: 1
…
```

**Attenzione:** non è `scp`: `scp` copierebbe il file della chiave senza aggiungerlo a `authorized_keys`.

**Manuale:** `man ssh-copy-id` › *DESCRIPTION*, riga 30 (cerca `^ *-i .identity_file`)

**Teoria:** [installare la chiave pubblica](26-ssh.md#3-installare-la-chiave-pubblica-sul-server)

### ssh-agent

«Agente»: un programma che tiene in memoria le chiavi già sbloccate, così la passphrase si scrive una volta sola.

```
$ eval "$(ssh-agent)"
Agent pid 57380
```

`ssh-agent` stampa dei comandi che impostano due variabili d'ambiente; `eval` li esegue nella tua shell. Sul Mac un agente gira già.

**Manuale:** `man ssh-agent` › *DESCRIPTION*, riga 13

**Teoria:** [passphrase e `ssh-agent`](26-ssh.md#5-passphrase-e-ssh-agent)

### ssh-add

Consegna una chiave all'agente. Con `-l` (*list*) mostra quelle che ha già.

```
$ ssh-add ~/chiavi/id_prova
Identity added: /home/dnasso/chiavi/id_prova (prova)
$ ssh-add -l
256 SHA256:msv9U2AxzB4q8znATApd25fjAEcaNFqmKhuUARRpybg prova (ED25519)
```

**Attenzione:** `Could not open a connection to your authentication agent` vuol dire che in quella shell non c'è un agente.

**Manuale:** `man ssh-add` › *DESCRIPTION*, riga 119 (cerca `-l`)

### scp

*Secure copy*: copia file fra macchine attraverso SSH.

**Forma:** `scp [opzioni] origine destinazione`

Uno dei due è sul server e si scrive `utente@host:percorso`. I **due punti** sono obbligatori; dopo, un percorso senza `/` iniziale parte dalla home dell'utente.

```
scp servizi.txt anna@127.0.0.1:         # da qui alla home di anna
scp servizi.txt anna@127.0.0.1:/tmp/    # da qui a /tmp del server
scp anna@127.0.0.1:/etc/hostname .      # dal server alla cartella corrente
```

**Attenzione:** senza i due punti `scp` fa una copia locale, in un file che si chiama `anna@127.0.0.1`.

**Manuale:** `man scp` › *DESCRIPTION*, riga 11

### restorecon

*Restore context*: rimette ai file l'etichetta SELinux che spetta a quel percorso.

| Opzione | Per esteso | Cosa fa |
|---|---|---|
| `-R` | *recursively* | anche tutto il contenuto della cartella |

```
$ cp servizi.txt /tmp/pagina.html
$ sudo mv /tmp/pagina.html /var/www/html/
$ ls -Z /var/www/html/pagina.html
unconfined_u:object_r:user_tmp_t:s0 /var/www/html/pagina.html
$ sudo restorecon -R /var/www/html
$ ls -Z /var/www/html/pagina.html
unconfined_u:object_r:httpd_sys_content_t:s0 /var/www/html/pagina.html
```

Il file arrivato da `/tmp` si era portato dietro la sua etichetta (`user_tmp_t`), che `httpd` non può leggere: il browser riceveva `403`. La parte che conta è la terza, il *tipo*.

**Manuale:** `man 8 restorecon` › *OPTIONS*, riga 79 (cerca `-R, -r`)

**Teoria:** [l'etichetta SELinux](34-vagrant-docker.md#letichetta-selinux)

### matchpathcon

*Match path context*: dice quale etichetta **dovrebbe** avere un percorso, senza cambiare niente. `ls -Z` dice quella che ha: se sono diverse, serve `restorecon`.

```
$ matchpathcon /var/www/html/pagina.html
/var/www/html/pagina.html	system_u:object_r:httpd_sys_content_t:s0
```

**Manuale:** `man 8 matchpathcon` › *DESCRIPTION*, riga 11

## Informazioni sul sistema

### hostname

Stampa il nome della macchina. È il controllo più rapido per sapere **dove** sei quando hai più terminali aperti.

**Manuale:** `man 1 hostname` › *DESCRIPTION*, riga 22

### hostnamectl

° *Hostname control*: mostra il nome e i dati della macchina (sistema, kernel, virtualizzazione). Con `sudo` può anche cambiare il nome, in modo permanente.

**Manuale:** `man hostnamectl` › *DESCRIPTION*, riga 9

### uname

*Unix name*: informazioni sul kernel in esecuzione.

| Opzione | Per esteso | Cosa fa |
|---|---|---|
| `-r` | *kernel-release* | la versione del kernel |
| `-m` | *machine* | l'architettura: `x86_64`, `aarch64` |
| `-s` | *kernel-name* | il nome: `Linux`, `Darwin` sul Mac |
| `-v` | *kernel-version* | numero e data di compilazione |

```
$ uname -r
5.14.0-687.39.1.el9_8.x86_64
$ uname -s -m
Linux x86_64
```

**Attenzione:** dice il kernel **in uso**. Dopo un aggiornamento quello nuovo è installato (`rpm -q kernel`) ma parte solo al riavvio.

**Manuale:** `man uname` › *DESCRIPTION*, riga 22 (cerca `--kernel-release`)

### date

Stampa data e ora, nel formato che vuoi.

**Forma:** `date [+formato]`

| Codice | Stampa |
|---|---|
| `%F` | *full date*: `2026-12-28` |
| `%Y` `%m` `%d` | anno, mese, giorno: `%Y%m%d` dà `20261228` |
| `%H` `%M` `%S` | ore, minuti, secondi |

```
$ date +%F
2026-12-28
$ date '+%Y%m%d %H%M%S'
20261228 162228
```

**Attenzione**
- Se il formato contiene uno spazio va fra apici, `+` compreso.
- `%m` è il mese, `%M` i minuti.

**Manuale:** `man date` › *DESCRIPTION*, riga 77 (cerca `full date`)

### free

Memoria totale, usata e libera. `-m` (*mebi*) in MiB.

```
$ free -m
               total        used        free      shared  buff/cache   available
Mem:            1203         535         115           9         716         667
Swap:              0           0           0
```

La colonna che conta è `available`: quanta memoria può ancora ricevere un programma. `free` è bassa perché Linux usa quella inutilizzata come cache.

**Manuale:** `man free` › *DESCRIPTION*, riga 9

### lscpu

*List CPU*: modello, numero e caratteristiche dei processori.

**Manuale:** `man lscpu` › *DESCRIPTION*, riga 9

### nproc

*Number of processing units*: quanti processori può usare un programma, in un numero solo. Comodo negli script.

**Manuale:** `man nproc` › *DESCRIPTION*, riga 9

### script

Registra in un file tutto ciò che passa nel terminale. È il registro del lab, `~/lab.log`.

**Forma:** `script [opzioni] [file]` (senza nome: `typescript`)

| Opzione | Per esteso | Cosa fa |
|---|---|---|
| `-a` | *append* | aggiunge in fondo, invece di ricominciare da zero |
| `-f` | *flush* | scrive subito, così il file si può leggere mentre registra |
| `-q` | *quiet* | senza i messaggi di inizio e fine |

```
script -f -q -a ~/lab.log
```

`exit` ferma la registrazione. Sul Mac l'opzione per scrivere subito è `-F`, non `-f`.

**Attenzione**
- Il trattino è obbligatorio: `script faq` registra in un file che si chiama `faq`.
- Non lanciarlo due volte di fila: il secondo `script` parte dentro il primo.
- Non aprire `~/lab.log` mentre registri: ciò che leggi viene registrato di nuovo, e il file cresce senza fine.

**Manuale:** `man script` › *OPTIONS*, riga 38 (cerca `--append`) · `man script` › *OPTIONS*, riga 69 (cerca `--flush`)

## Git

Git tiene la storia di una cartella come una serie di fotografie, i *commit*. Il lavoro passa per quattro posti, e ogni comando lo porta da uno all'altro:

```
cartella           staging              repository             repository
di lavoro ──add──► area ──────commit──► locale ────────push──► remoto
    ▲                                                             │
    └──────────────────────────────pull───────────────────────────┘
```

**Il ciclo quotidiano**

```
git status                 # cosa è cambiato?
git add FILE               # scelgo cosa entra nel prossimo commit
git commit -m 'Messaggio'  # lo registro nella storia, in locale
git push                   # lo mando al remoto
```

L'aiuto: `git help add` apre il manuale di `git add` (è `man git-add`), `git help -a` elenca tutti i sottocomandi.

Negli esempi i messaggi sono in inglese, come sul Mac; su Rocky in italiano sono tradotti (`On branch main` diventa `Sul branch main`).

### git status

Che cosa è cambiato, che cosa entrerà nel prossimo commit, a che punto sei rispetto al remoto. Non modifica niente: nel dubbio, lancialo.

```
$ git status
On branch main
Untracked files:
  (use "git add <file>..." to include in what will be committed)
	pane.txt
…
```

| Titolo | Vuol dire |
|---|---|
| `Untracked files` | file nuovi, che Git non segue ancora |
| `Changes not staged for commit` | modificati, ma non ancora aggiunti con `git add` |
| `Changes to be committed` | pronti: entreranno nel prossimo commit |
| `nothing to commit, working tree clean` | tutto registrato |

**Manuale:** `man git-status` › *DESCRIPTION*, riga 9

### git add

Mette le modifiche nella *staging area*: contiene ciò che entrerà nel prossimo commit.

| Scrittura | Cosa aggiunge |
|---|---|
| `git add FILE…` | quei file |
| `git add .` | tutto ciò che è cambiato da questa cartella in giù |

**Attenzione:** aggiunge il file **com'è adesso**. Se lo modifichi ancora, serve un altro `git add`.

**Manuale:** `man git-add` › *DESCRIPTION*, riga 13

### git commit

Registra nella storia, in locale, ciò che è nella staging area.

| Opzione | Per esteso | Cosa fa |
|---|---|---|
| `-m 'testo'` | *message* | il messaggio; senza, si apre l'editor |

```
$ git add pane.txt
$ git commit -m 'Prima ricetta'
[main (root-commit) f37cc2d] Prima ricetta
 1 file changed, 1 insertion(+)
 create mode 100644 pane.txt
```

**Attenzione:** `nothing added to commit` vuol dire che manca il `git add`.

**Manuale:** `man git-commit` › *OPTIONS*, riga 172 (cerca `-m <msg>, --message`)

### git push

Manda al remoto i commit che non ha ancora.

| Opzione | Per esteso | Cosa fa |
|---|---|---|
| `-u origin main` | *set-upstream* | la prima volta: collega il ramo a quello del remoto; dopo basta `git push` |
| `--mirror` | «specchio» | manda **tutto** e cancella dal remoto ciò che qui non c'è |

```
$ git push -u origin main
To ../origine.git
 * [new branch]      main -> main
branch 'main' set up to track 'origin/main'.
```

**Attenzione**
- `rejected … fetch first`: sul remoto ci sono commit che non hai. Prima `git pull`, poi di nuovo `git push`.
- `Everything up-to-date` dopo una modifica: manca il commit.
- `--mirror` da un clone normale è pericoloso: cancella dal remoto i rami che in locale non hai. Va usato solo da un clone fatto con `--mirror`.

**Manuale:** `man git-push` › *OPTIONS*, riga 334 (cerca `-u, --set-upstream`) · `man git-push` › *OPTIONS*, riga 138 (cerca `^ *--mirror`)

### git pull

Prende i commit nuovi dal remoto e li unisce al tuo ramo: è `git fetch` seguito da `git merge`.

**Manuale:** `man git-pull` › *DESCRIPTION*, riga 10

### git fetch

Scarica i commit nuovi **senza** toccare i tuoi file. Dopo, `git status` dice di quanto sei indietro.

```
$ git fetch
From ../origine
   4fb17fc..ae9b022  main       -> origin/main
$ git status
On branch main
Your branch is behind 'origin/main' by 1 commit, and can be fast-forwarded.
…
```

**Manuale:** `man git-fetch` › *DESCRIPTION*, riga 12

### git clone

Copia un repository, con tutta la storia, in una cartella nuova: `git clone URL [cartella]`.

| Opzione | Cosa fa |
|---|---|
| `--mirror` | copia esatta di tutti i riferimenti (rami, tag…), senza i file da modificare: serve a spostare un repository altrove |

**Manuale:** `man git-clone` › *OPTIONS*, riga 181 (cerca `^ *--mirror`)

### git init

Trasforma la cartella corrente in un repository vuoto. Con `--bare` («nudo») crea solo l'archivio, senza file da modificare: è la forma dei repository remoti.

**Manuale:** `man git-init` › *OPTIONS*, riga 38 (cerca `^ *--bare`)

### git config

Legge e cambia le impostazioni. Con `--global` valgono per tutti i tuoi repository.

```
git config --global user.name 'Nome Cognome'
git config --global user.email nome@example.com
```

Nome ed email finiscono in ogni commit: vanno impostati prima del primo.

**Manuale:** `man git-config` › *DESCRIPTION*, riga 16

### git log

La storia, dal commit più recente.

| Opzione | Cosa fa |
|---|---|
| `--oneline` | un commit per riga |
| `--graph` | disegna i rami |
| `--all` | tutti i rami, non solo quello corrente |
| `-- FILE` | solo i commit che hanno toccato quel file |

```
$ git log --oneline --graph --all
*   4fb17fc Unisce dolce
|\  
| * 4cbea0f Pane dolce
* | fabed9d Più farina
|/  
* bf54e9b Ricetta pizza
* 0649d13 Aggiunge acqua
* f37cc2d Prima ricetta
```

Ogni `*` è un commit; dove le linee si dividono è nato un ramo, dove si riuniscono c'è stato un merge. Si esce con `q`.

**Manuale:** `man git-log` › *OPTIONS* › *Commit Formatting*, riga 936 (cerca `^ *--oneline`) · `man git-log` › *OPTIONS* › *Commit Formatting*, riga 1102 (cerca `^ *--graph`)

### git diff

Mostra le differenze, riga per riga.

| Scrittura | Che cosa confronta |
|---|---|
| `git diff` | la cartella di lavoro con la staging area: ciò che **non** hai ancora aggiunto |
| `git diff A B` | due commit o due rami |

```
$ git diff main dolce
diff --git a/pane.txt b/pane.txt
index 46aac3f..d27e0b5 100644
--- a/pane.txt
+++ b/pane.txt
@@ -1 +1 @@
-farina 600 g
+farina 250 g
```

`-` è la riga nel primo, `+` nel secondo.

**Manuale:** `man git-diff` › *DESCRIPTION*, riga 14

### git show

Mostra un commit. Con `COMMIT:FILE` stampa il file com'era in quel commit: `git show HEAD~1:pane.txt`.

`HEAD` è il commit su cui sei, `HEAD~1` quello prima.

**Manuale:** `man git-show` › *DESCRIPTION*, riga 9

### git branch

Elenca, crea e cancella rami.

| Scrittura | Cosa fa |
|---|---|
| `git branch` | i rami locali; `*` è quello corrente |
| `git branch -a` | anche quelli del remoto (*all*) |
| `git branch NOME` | crea un ramo |
| `git branch -d NOME` | lo cancella, solo se è già stato unito (*delete*) |

**Attenzione:** `git branch NOME` crea il ramo ma **non ci si sposta**: per quello c'è `git switch`.

**Manuale:** `man git-branch` › *OPTIONS*, riga 88 (cerca `--delete`)

### git switch

«Cambiare»: passa a un altro ramo. I file della cartella diventano quelli di quel ramo.

```
$ git switch pizza
Switched to branch 'pizza'
```

**Manuale:** `man git-switch` › *DESCRIPTION*, riga 12

### git merge

Unisce un altro ramo a quello **corrente**: prima vai sul ramo che deve ricevere, poi `git merge ALTRO`.

| Opzione | Per esteso | Cosa fa |
|---|---|---|
| `--abort` | «interrompi» | annulla un merge fermo su un conflitto e torna a prima |
| `--strategy-option=theirs` | «la loro» | nei punti in conflitto tiene la versione del ramo che arriva |

```
$ git merge pizza
Updating 0649d13..bf54e9b
Fast-forward
 pizza.txt | 1 +
…
$ git merge dolce
Auto-merging pane.txt
CONFLICT (content): Merge conflict in pane.txt
Automatic merge failed; fix conflicts and then commit the result.
$ cat pane.txt
<<<<<<< HEAD
farina 600 g
=======
farina 250 g
>>>>>>> dolce
```

*Fast-forward*: il tuo ramo non aveva commit nuovi, quindi Git lo sposta in avanti senza creare un commit di merge.

**Risolvere un conflitto:** apri il file, lascia solo il testo giusto (senza le righe `<<<`, `===`, `>>>`), poi `git add FILE` e `git commit`.

**Attenzione:** per uscire da un merge in corso usa `git merge --abort`, non `git reset`.

**Manuale:** `man git-merge` › *OPTIONS*, riga 247 (cerca `^ *--abort`) · `man git-merge` › *HOW TO RESOLVE CONFLICTS*, riga 449

### git reset

Sposta il ramo corrente su un altro commit. Con `--hard` riporta a quel commit anche i file.

```
$ git reset --hard HEAD~1
HEAD is now at ae9b022 Aggiunge sale
```

**Attenzione:** `--hard` butta via le modifiche non registrate, senza chiedere e senza rimedio. I commit tolti invece si ritrovano per un po' con [git reflog](#git-reflog).

**Manuale:** `man git-reset` › *DESCRIPTION*, riga 66 (cerca `^ *--hard`)

### git rm

Toglie un file dal repository e dalla cartella.

| Opzione | Cosa fa |
|---|---|
| `--cached` | lo toglie solo dal repository: il file resta sul disco |
| `--ignore-unmatch` | non dà errore se il file non c'è |

**Attenzione:** toglie il file dai commit **futuri**. In quelli vecchi c'è ancora: per una password serve [git filter-branch](#git-filter-branch).

**Manuale:** `man git-rm` › *OPTIONS*, riga 56 (cerca `--cached$`)

### git remote

Gestisce gli indirizzi dei repository remoti. `origin` è il nome che si dà per abitudine al principale.

| Scrittura | Cosa fa |
|---|---|
| `git remote -v` | elenca nomi e indirizzi (*verbose*) |
| `git remote add origin URL` | ne aggiunge uno |
| `git remote get-url origin` | stampa solo l'indirizzo: comodo negli script |

**Manuale:** `man git-remote` › *COMMANDS*, riga 31

### git ls-remote

*List remote*: elenca rami e tag di un remoto **senza** scaricare niente. Prova anche che l'indirizzo sia giusto e che tu possa accedere.

```
$ git ls-remote origin
4fb17fc4105d4c4c47b2fcf060ceec232385c9f1	HEAD
4fb17fc4105d4c4c47b2fcf060ceec232385c9f1	refs/heads/main
```

**Manuale:** `man git-ls-remote` › *DESCRIPTION*, riga 11

### git reflog

*Reference log*: il diario degli spostamenti di `HEAD`. Permette di ritrovare un commit che non è più in nessun ramo.

```
$ git reflog
ae9b022 HEAD@{0}: reset: moving to HEAD~1
acaf5f4 HEAD@{1}: commit: Carica per errore il segreto
…
```

`git reflog expire --expire=now --all` svuota questo diario: fa parte della pulizia qui sotto.

**Manuale:** `man git-reflog` › *DESCRIPTION*, riga 18

### git filter-branch

Riscrive **tutta** la storia applicando un comando a ogni commit. Serve quando è finito nel repository qualcosa che non doveva esserci, come una password.

```
git filter-branch --index-filter 'git rm --cached --ignore-unmatch segreto.txt' \
    --tag-name-filter cat -- --all
```

| Pezzo | Cosa fa |
|---|---|
| `--index-filter 'comando'` | il comando da eseguire su ogni commit, qui la rimozione del file |
| `--tag-name-filter cat` | aggiorna anche i tag, lasciando i nomi uguali |
| `-- --all` | `--` chiude le opzioni di `filter-branch`; `--all`: tutti i rami |

Dopo, il file esiste ancora in tre posti locali, da pulire in ordine:

| Passo | Cosa si pulisce | Comando |
|---|---|---|
| 1 | la copia di sicurezza che `filter-branch` fa di ogni ramo riscritto (le elenca `git show-ref`) | `git update-ref -d refs/original/refs/heads/main` |
| 2 | il diario | `git reflog expire --expire=now --all` |
| 3 | gli oggetti non più usati | `git gc --prune=now` |

**Attenzione**
- Tutti i commit cambiano codice: chi ha già un clone deve rifarlo.
- Una password pubblicata va **cambiata** comunque: qualcuno può averla già copiata.

**Manuale:** `man git-filter-branch` › *OPTIONS*, riga 112 (cerca `^ *--index-filter`) · `man git-filter-branch` › *CHECKLIST FOR SHRINKING A REPOSITORY*, riga 368

### Riferimenti, per gli script

Un *riferimento* (*ref*) è un nome che indica un commit: `refs/heads/main` è il ramo `main`, `refs/tags/…` un tag.

| Comando | Cosa fa |
|---|---|
| `git show-ref` | elenca i riferimenti locali con il loro commit |
| `git for-each-ref --format='%(refname)'` | li elenca nel formato che scegli |
| `git update-ref -d REF` | ne cancella uno (*delete*) |
| `git gc --prune=now` | *garbage collection*: elimina subito gli oggetti che nessun riferimento raggiunge |

**Manuale:** `man git-for-each-ref` › *OPTIONS*, riga 43 (cerca `^ *--format`) · `man git-update-ref` › *DESCRIPTION*, riga 11 · `man git-gc` › *OPTIONS*, riga 69 (cerca `^ *--prune`)

## Macchine virtuali e container

### vagrant

Crea e governa macchine virtuali a partire da un file di testo, il `Vagrantfile`. Si lancia sul **Mac**, dalla cartella che lo contiene.

**Forma:** `vagrant sottocomando [opzioni] [macchina]`

| Sottocomando | Cosa fa |
|---|---|
| `up` | crea la macchina se non c'è, la accende se è spenta |
| `ssh` | apre una shell dentro la macchina; `ssh MACCHINA -c 'comando'` (*command*) esegue solo quel comando |
| `status` | lo stato della macchina di **questa** cartella |
| `halt` | la spegne |
| `reload` | la riavvia rileggendo il `Vagrantfile` |
| `provision` | rilancia lo script di configurazione su una macchina accesa |
| `destroy` | la cancella, disco compreso (chiede conferma) |
| `validate` | controlla che il `Vagrantfile` sia scritto bene |
| `global-status` | le macchine di **tutte** le cartelle; `--prune` toglie dall'elenco quelle sparite |
| `suspend`, `resume` | la congela salvando la memoria su disco, la riprende |
| `init BOX` | scrive un `Vagrantfile` di partenza |
| `box list` | le box già scaricate |
| `upload FILE DEST` | copia un file dal Mac alla macchina |
| `cloud search`, `cloud box show` | cerca una box, ne mostra versioni e architetture |
| `package` | trasforma una macchina in una box |
| `--version` | la versione di Vagrant |

| Opzione | Con | Cosa fa |
|---|---|---|
| `--provision` | `up`, `reload` | esegue anche lo script di configurazione |

Cosa rilanciare dopo una modifica:

| Ho cambiato… | Serve |
|---|---|
| il `Vagrantfile` (rete, porte, memoria) | `vagrant reload` |
| lo script di configurazione | `vagrant provision` |
| tutti e due | `vagrant reload --provision` |
| voglio la prova che tutto funzioni da zero | `vagrant destroy`, poi `vagrant up` |

**Attenzione**
- Lo script di configurazione parte da solo solo alla **creazione**: né `up` su una macchina esistente né `reload` lo ripetono.
- Per fermarti usa `halt`, non `suspend`: sul Mac del lab la ripresa da uno stato salvato può fallire.
- Modifiche fatte a mano dentro la macchina spariscono con `destroy`: ciò che deve restare va nel `Vagrantfile` o nello script.
- Con più macchine nel `Vagrantfile`, `up` e `halt` senza nome valgono per tutte; con il nome per una sola: `vagrant halt web`.
- `-c` prende una parola sola: il comando va subito dopo, tutto fra virgolette. In `vagrant ssh web -c docker ps` la parola `ps` viene presa per il nome di una macchina.

**Aiuto:** non ha pagine `man`: `vagrant help`, `vagrant up -h`

**Teoria:** [Vagrant](34-vagrant-docker.md), [più macchine in un `Vagrantfile`](34-vagrant-docker.md#16-più-macchine-in-un-vagrantfile)

### VBoxManage

Il comando di VirtualBox: vede le macchine per quello che sono, senza passare da Vagrant.

| Scrittura | Cosa fa |
|---|---|
| `VBoxManage list vms` | tutte le macchine, con il loro codice (UUID) |
| `VBoxManage discardstate UUID` | butta lo stato salvato di una macchina sospesa che non riparte |

**Attenzione:** `discardstate` è come staccare la spina: si perde ciò che era solo in memoria, il disco resta.

**Aiuto:** `VBoxManage help discardstate`

**Teoria:** [due difetti incontrati](34-vagrant-docker.md#8-due-difetti-incontrati-sul-mac-del-lab-17122026)

### docker

Esegue programmi dentro *container*: processi isolati, con il loro file system, che usano il kernel della macchina.

```
immagine ──docker run──► container acceso ──finisce il processo──► container fermo
(il modello)             (un processo)                             (resta finché
                                                                    non lo togli)
```

**Forma:** `docker sottocomando [opzioni]`

| Sottocomando | Cosa fa |
|---|---|
| `run IMMAGINE` | crea un container **nuovo** e lo avvia ([docker run](#docker-run)) |
| `ps` | i container accesi; `-a` (*all*) anche quelli fermi |
| `stop NOME` | ferma un container; non lo cancella |
| `rm NOME…` | *remove*: cancella uno o più container fermi, e i loro nomi tornano liberi |
| `start NOME` ° | riaccende un container fermo |
| `images` ° | le immagini scaricate |
| `version` ° | versioni di client e server: prova che il servizio risponda |

```
$ docker ps -a
CONTAINER ID   IMAGE         COMMAND    …   STATUS                     …   NAMES
9dd0834dbc49   hello-world   "/hello"   …   Exited (0) 9 seconds ago   …   nifty_rubin
$ docker rm nifty_rubin
nifty_rubin
```

`stop` e `rm` rispondono con il nome del container. Se non glielo dai con `docker run --name`, il nome lo inventa Docker.

**Attenzione**
- `permission denied … docker.sock`: il tuo utente non è nel gruppo `docker`, o ci è entrato dopo il login. Esci e rientra.
- `docker ps` vuoto non vuol dire che non ci sia niente: guarda `docker ps -a`.
- `cannot remove container … container is running`: prima `docker stop`, poi `docker rm`.

**Manuale:** `man docker-ps` › *OPTIONS*, riga 12 (le pagine si chiamano `docker-run`, `docker-ps`…); `docker ps --help`

**Teoria:** [Docker Engine](34-vagrant-docker.md#14-docker-engine), [immagini e container](34-vagrant-docker.md#15-immagini-e-container)

### docker run

**Forma:** `docker run [opzioni] immagine [comando [argomenti…]]`

```
docker run   --rm -it   ubuntu    bash
│            │          │         │
│            │          │         └─ comando da eseguire dentro
│            │          └─ immagine (se manca, la scarica)
│            └─ opzioni di docker: prima dell'immagine
└─ crea un container e lo avvia
```

| Opzione | Per esteso | Cosa fa |
|---|---|---|
| `-d` | *detach* | «stacca»: il container lavora in sottofondo, il prompt torna subito |
| `-p 8081:80` | *publish* | la porta 8081 della macchina porta alla 80 del container |
| `--name web` | «nome» | il nome con cui comandarlo da fuori |
| `-i` | *interactive* | tiene aperto l'input: il programma riceve ciò che scrivi |
| `-t` | *tty* | gli dà un terminale: prompt, colori, Ctrl+C |
| `--rm` | *remove* | cancella il container appena finisce |
| `--restart regola` | «riavvio» | se riaccenderlo da solo: `always`, `unless-stopped`, `on-failure`, `no` |
| `-h nome` ° | *hostname* | il nome della macchina visto **da dentro**: non è `--name` |

Per un **servizio**, che resta acceso, servono `-d`, `-p` e `--name`. Qui l'immagine `httpd` è il server web Apache:

```
$ docker run -d --name web -p 8081:80 httpd
…
303d4ca0f1f11eca62bc924cad6d219313049f5dba107cb0d90ca40df32b1692
$ docker ps
CONTAINER ID   IMAGE   …   STATUS         PORTS                  NAMES
303d4ca0f1f1   httpd   …   Up 2 seconds   0.0.0.0:8081->80/tcp   web
$ docker run -d --name web httpd
docker: Error response from daemon: Conflict. The container name "/web" is already in use …
$ docker stop web
web
$ docker rm web
web
```

Il codice lungo è l'ID del container; `docker ps` ne mostra l'inizio.

Per una **prova** usa e getta servono `--rm` e, se vuoi una shell, `-it`: `docker run --rm -it ubuntu bash`.

```
$ docker run --rm hello-world

Hello from Docker!
This message shows that your installation appears to be working correctly.
…
$ docker run --rm ubuntu cat /etc/os-release
PRETTY_NAME="Ubuntu 26.04.1 LTS"
…
```

**Attenzione**
- Ogni `docker run` crea un container **nuovo**: ciò che avevi fatto in quello prima non c'è. Se il nome è già preso, anche da un container fermo, dà `Conflict`.
- Il container vive quanto il suo processo. `docker run ubuntu` finisce subito: `bash` senza input non ha niente da fare.
- Le opzioni di Docker vanno **prima** dell'immagine: ciò che sta dopo è il comando.
- `requires at least 1 argument`: manca l'immagine. Spesso l'ha presa come valore l'opzione prima, rimasta senza il suo: `--restart httpd`.
- La porta del container (a destra di `:`) la decide l'immagine: è scritta nella sua pagina su Docker Hub, non in `docker run --help`.

**Manuale:** `man docker-run` › *OPTIONS*, riga 234 (cerca `--detach`) · `man docker-run` › *OPTIONS*, riga 639 (cerca `--publish ip`) · `man docker-run` › *OPTIONS*, riga 696 (cerca `--restart policy`); più in breve `docker run --help | grep -iE 'name|publish'`

**Teoria:** [immagini e container](34-vagrant-docker.md#15-immagini-e-container), [la regola di riavvio](34-vagrant-docker.md#la-regola-di-riavvio)

## Editor di testo

### vim

*Vi improved*, il successore di `vi`: l'editor che trovi su ogni server.

**Forma:** `vim file`

Vim ha due modi principali: in modo **normale** i tasti sono comandi, in modo **inserimento** scrivono testo. Si parte in modo normale, ed `Esc` ci riporta sempre.

```
              i  a  A  o  O
   NORMALE  ───────────────►  INSERIMENTO
            ◄───────────────
                  Esc
```

| Salvare e uscire | |
|---|---|
| `:w` | salva |
| `:wq` | salva ed esce |
| `:q` | esce, se non ci sono modifiche |
| `:q!` | esce **senza** salvare |
| `:w NOME` | salva in un altro file; con del testo evidenziato (`v`), solo quello |

| Entrare in inserimento | |
|---|---|
| `i`, `a` | prima, dopo il cursore |
| `A` | in fondo alla riga |
| `o`, `O` | in una riga nuova sotto, sopra |

| Muoversi | |
|---|---|
| frecce, o `h` `j` `k` `l` | sinistra, giù, su, destra |
| `w`, `e` | alla parola dopo, alla fine della parola |
| `0`, `$` | inizio, fine della riga |
| `gg`, `G`, `12G` | inizio del file, fine, riga 12 |
| `%` | alla parentesi corrispondente |
| Ctrl+O, Ctrl+I | dove eri prima, e di nuovo avanti |
| Ctrl+G | non sposta: dice a che punto sei |

| Modificare | |
|---|---|
| `x` | cancella il carattere |
| `dd`, `dw`, `d$` | cancella la riga, la parola, fino in fondo alla riga |
| `yw`, `p` | copia una parola, incolla |
| `r`, `ce`, `c$` | cambia un carattere, il resto della parola, il resto della riga |
| `R` | scrive sopra al testo, finché non premi `Esc` |
| `u`, Ctrl+R | annulla, ripristina |
| `v` e un movimento | evidenzia un pezzo, su cui poi agiscono `d`, `y`, `:w` |

| Cercare e sostituire | |
|---|---|
| `/testo`, poi `n` o `N` | cerca; prossima, precedente. `?testo` cerca all'indietro |
| `:s/vecchio/nuovo/g` | sostituisce nella riga corrente |
| `:2,5s/vecchio/nuovo/g` | nelle righe da 2 a 5 |
| `:%s/vecchio/nuovo/g` | in tutto il file; con `gc` in fondo chiede conferma ogni volta |
| `:set ic` | ignora maiuscole e minuscole (*ignore case*); `:set noic` torna a prima |
| `:set hls is` | evidenzia i risultati, già mentre scrivi; `:nohlsearch` li spegne |

| Senza uscire da Vim | |
|---|---|
| `:!comando` | esegue un comando della shell |
| `:r NOME`, `:r !comando` | inserisce un file, o l'output di un comando, sotto il cursore |

Molti comandi si compongono: *operatore*, *numero*, *movimento*. `d2w` cancella (`d`, *delete*) due (`2`) parole (`w`, *word*); con `c` (*change*) le cambia, con `y` (*yank*) le copia.

**Attenzione:** se Vim fa cose strane, probabilmente sei nel modo sbagliato: `Esc`, poi `u` per annullare.

**Aiuto:** `vimtutor` (lezione di mezz'ora, in italiano), `:help`

## Da completare

- `tar`, `gzip`, `bzip2`, `xz`, `zstd`: il modello è spiegato nel [capitolo 03](03-shell-strumenti-essenziali.md#6-archivi-e-compressione), ma non li hai ancora lanciati. Opzioni ed esempi arriveranno con gli esercizi 7 e 8 di quel capitolo.
- Qualche comando e qualche opzione che sono la risposta di un esercizio ancora aperto: entreranno quando l'avrai risolto.
- I comandi provati nelle prime cinque settimane senza lasciarne traccia scritta: se ne manca uno, basta dirlo.

## Cronologia

- 2026-12-28: creato il manuale con tutti i comandi incontrati dal 15/10/2026: guida per obiettivi, indice alfabetico, voci per tema con opzioni, esempi ed errori. Esempi eseguiti e righe del `man` verificate su Rocky Linux 9.8.
