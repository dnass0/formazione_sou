# Glossario

Tutti i termini incontrati nelle sessioni: le parole di cui abbiamo visto l'origine e i nomi tecnici dei meccanismi (per esempio *parameter expansion*).
Si aggiorna a ogni sessione. I termini sono in ordine alfabetico; i simboli stanno in fondo.

Ogni voce ha tre parti:

- **Nome:** cosa significa la parola e da dove viene (sigle sciolte).
- **Cosa indica:** la cosa concreta e cosa fa.
- **Incontrato:** quando e dove l'abbiamo visto, con i link ai file in cui compare (lezioni, capitoli del libro, resoconti), per studiarlo nel suo contesto. Se il termine ricompare altrove, il link si aggiunge qui.

## A

**alternative (Debian, *alternatives*)**

- **Nome:** sistema di Debian (e anche di Rocky) per scegliere quale programma risponde a un nome di comando quando più pacchetti lo forniscono.
- **Cosa indica:** catena di link simbolici `/usr/bin/nc -> /etc/alternatives/nc -> /usr/bin/nc.traditional`, gestita da `update-alternatives`. I link non appartengono a nessun pacchetto: `dpkg -S` va fatto sul file finale.
- **Incontrato:** 10/12/2026, Step 5 delle esercitazioni · [resoconto](../resoconti-chat/2026-12-10-esercitazioni-step5.md) · [Capitolo 16](16-fondamenti-networking.md)

**awk**

- **Nome:** iniziali degli autori: Alfred **A**ho, Peter **W**einberger, Brian **K**ernighan (Bell Labs, 1977).
- **Cosa indica:** linguaggio per elaborare testo: legge una riga (*record*) alla volta, la divide in campi `$1`, `$2`… (separati da spazi e tab, più spazi contano come uno; `$0` è la riga intera) ed esegue il programma `condizione { azione }`. `NR` (*Number of Record*) è il numero della riga corrente, da 1. Esempio: `awk 'NR == 2 { print $4 }'`. Il programma va tra apici singoli perché bash non espanda `$2`. Manuale: `man awk`.
- **Incontrato:** 07/12/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 1 · [resoconto](../resoconti-chat/2026-12-07-lab-scripting-01.md).

**apropos**

- **Nome:** dal greco *apropos* via francese *à propos*, «a proposito (di)».
- **Cosa indica:** cerca una parola nei **nomi e nelle descrizioni brevi** delle pagine `man` e stampa le pagine trovate con la loro sezione. Con più parole basta che ne compaia **una** (`-a` le richiede tutte). Non vede i builtin, che non hanno pagina `man`. Manuale: `man apropos`.
- **Incontrato:** 07/12/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 1 · [resoconto](../resoconti-chat/2026-12-07-lab-scripting-01.md).

**a capo** (*newline*, `\n`, LF)

- **Nome:** *newline*, «nuova riga»; LF = *Line Feed*, «avanzamento di riga», dalle telescriventi che facevano salire la carta di una riga.
- **Cosa indica:** il byte numero 10 (esadecimale `0A`), scritto `\n`, che nei file di testo Linux chiude ogni riga. È un carattere vero, che occupa un byte e si conta: `/etc/hostname` che contiene solo `\n` dà `wc -c` = 1. `wc -l` conta proprio i `\n`.
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).


**alias**

- **Nome:** dal latino *alias*, «altrimenti, in altro modo»: un altro nome per la stessa cosa.
- **Cosa indica:** un nome breve che bash sostituisce con un comando più lungo (per esempio `ll` per `ls -l`; su Rocky `ls` è l'alias di `ls --color=auto`, definito in `/etc/profile.d/colorls.sh`). È il primo posto in cui bash cerca il nome di un comando: alias, parole chiave, funzioni, comandi interni, programmi nelle cartelle di `PATH`.
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

**ambiente** (*environment*)

- **Nome:** dall'inglese *environment*, dal francese antico *environner*, «circondare», da *environ*, «intorno» (*en* + *viron*, «giro», da *virer*, «girare»; l'origine latina di *virer* è incerta). È ciò che circonda un programma quando parte.
- **Cosa indica:** la lista di stringhe `NOME=valore` che il kernel consegna a ogni processo all'avvio, insieme ad `argv`. Il programma può leggerla (per esempio `HOME`). Con `x=5 comando` bash mette `x=5` nell'ambiente di quel solo comando, per quella sola volta; nella shell `x` non viene creata. Per questo `x=5 echo "[$x]"` stampa `[]`: `"[$x]"` viene espanso dalla shell, dove `x` non esiste.
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).


**append** (opzione `-a`)

- **Nome:** inglese, dal latino *appendere*, «appendere, attaccare a».
- **Cosa indica:** aggiungere in fondo a un file invece di sovrascriverlo. `script -f -q -a ~/lab.log` riprende la registrazione nello stesso log.
- **Incontrato:** 27/11/2026, ripresa del log dopo `exec` · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md). 30/11/2026: con `-a` il kernel scrive sempre alla fine *attuale* del file, per questo dopo il troncamento di `lab.log` `script` ha ripreso dal byte 0 · [resoconto](../resoconti-chat/2026-11-30-lab-scripting-01-2.md).


**argomento** (*argument*)

- **Nome:** dal latino *argumentum*, «ciò che chiarisce». In matematica è il valore dato a una funzione.
- **Cosa indica:** ognuna delle parole che seguono il nome del comando sulla riga, dopo che bash l'ha divisa. Il comando riceve gli argomenti già separati, in una lista.
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).


**argv** (*argument vector*)

- **Nome:** «vettore degli argomenti». Viene dal linguaggio C, in cui sono scritti bash e quasi tutti i comandi: il programma principale riceve `argc` (*argument count*, quanti sono) e `argv` (la lista).
- **Cosa indica:** la lista di stringhe che il kernel consegna al programma lanciato. `argv[0]` è il nome del comando, `argv[1]` il primo argomento, e così via. Per `echo ciao mondo` è `["echo", "ciao", "mondo"]`. In bash: `$0` = `argv[0]`, `$1` = `argv[1]`…, `$#` = `argc - 1`. `argv[0]` è una **convenzione**: lo sceglie chi lancia il programma (al login la shell riceve `-bash`; con `bash -c 'echo "$0"' echo` la nuova shell si chiama `echo`).
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).


**array**

- **Nome:** inglese, «schieramento, fila ordinata», dal francese antico *areer*, «mettere in ordine» (dal latino volgare *arredare*; l'origine più antica è incerta).
- **Cosa indica:** una lista di elementi numerati a partire da **0**. `argv[0]` è l'elemento in posizione 0.
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).


**ASCII**

- **Nome:** sigla di *American Standard Code for Information Interchange*, «codice standard americano per lo scambio di informazioni» (1963).
- **Cosa indica:** la tabella che associa i numeri da 0 a 127 a caratteri: `a` = 97, la cifra `0` = 48, `\n` = 10, NUL = 0. Un file contiene solo numeri; il «carattere» è l'interpretazione secondo questa tabella. Documentazione locale: `man ascii` (sezione 7), colonne `Dec` e `Char`.
- **Incontrato:** 30/11/2026, `echo a0 | od -c -t u1` → 97 48 10 · [resoconto](../resoconti-chat/2026-11-30-lab-scripting-01-2.md).

**assegnamento** (*assignment*)

- **Nome:** dal latino *assignare*, «attribuire, segnare a qualcuno».
- **Cosa indica:** l'istruzione che dà un valore a una variabile: `nome=mario`. Se la variabile non esiste la crea. Bash la riconosce solo se **una sola parola** ha la forma `nome=valore`, senza spazi intorno all'`=`: con `nome = mario` le parole sono tre, `nome` viene preso per un comando e si ottiene `bash: nome: comando non trovato`.
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).


**attributo** (di una variabile)

- **Nome:** dal latino *attribuere*, «assegnare a qualcuno».
- **Cosa indica:** una proprietà che bash associa a una variabile, oltre al valore. Per esempio l'attributo *export* (la variabile va nell'ambiente dei processi lanciati) o *readonly* (non si può modificare).
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).


## B

**backtick** (`` `…` ``)

- **Nome:** inglese, «spunta all'indietro»: l'accento grave, inclinato al contrario dell'apice. Sulla tastiera italiana del Mac: ⌥ + 9.
- **Cosa indica:** la forma antica (Bourne shell) della sostituzione di comando: `` `date +%Y` `` equivale a `$(date +%Y)`. **Non** è una virgoletta e non blocca le espansioni come l'apice singolo `'`. Oggi si preferisce `$( … )`: più leggibile e annidabile.
- **Incontrato:** 03/12/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0, riga 14 · [resoconto](../resoconti-chat/2026-12-03-lab-scripting-01.md).

**basename**

- **Nome:** *base name*, «nome di base»: il nome del file senza le cartelle davanti.
- **Cosa indica:** stampa l'ultimo pezzo di un percorso: `basename "dati/conf di prova.ini"` → `conf di prova.ini`. Accetta un percorso e, facoltativo, un suffisso da togliere; con più argomenti risponde «operando in più». Il percorso va fra virgolette se può contenere spazi. Manuale: `man basename`.
- **Incontrato:** 07/12/2026 (alternativa ad `awk` nel problema 2), 09/12/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 3 · [resoconto](../resoconti-chat/2026-12-07-lab-scripting-01.md).

**brace expansion** (espansione delle graffe)

- **Nome:** *brace*, «graffa»; *expansion*, «espansione».
- **Cosa indica:** le graffe generano più parole solo se contengono una virgola o `..`: `file{1,2}` → `file1 file2`, `{1..3}` → `1 2 3`. Altrimenti restano testo: `{nome}` senza `$` arriva al comando tale e quale. Manuale: `man bash`, *Brace Expansion*.
- **Incontrato:** 09/12/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 3 · [resoconto](../resoconti-chat/2026-12-07-lab-scripting-01.md).

**bash -c**

- **Nome:** `-c` sta per *command*, dal latino *commendare*, «affidare».
- **Cosa indica:** `bash -c 'STRINGA' [nome [arg…]]` avvia una nuova bash che esegue la stringa e termina. Se dopo la stringa ci sono parole, la prima diventa `$0` della nuova shell, le altre `$1`, `$2`… Le virgolette singole servono perché sia la nuova shell, non quella esterna, a espandere `$0`. Manuale: `man bash`, OPTIONS.
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).


**bash -x** (traccia)

- **Nome:** `-x` = *xtrace*, «traccia dell'esecuzione».
- **Cosa indica:** esegue lo script stampando su stderr ogni comando dopo le espansioni, preceduto da `PS4` (`+ `); il `+` si ripete per ogni livello di annidamento (`++` = subshell di `$( )`). Dentro uno script: `set -x`. Manuale: `man bash`, `set` e `PS4`.
- **Incontrato:** 09/12/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 4 · [resoconto](../resoconti-chat/2026-12-07-lab-scripting-01.md).

**bash**

- **Nome:** *Bourne-Again SHell*. È un gioco di parole fra *born again*, «rinato», e il nome di Stephen Bourne, che nel 1979 ai Bell Labs scrisse la shell `sh`. Bash l'ha scritta Brian Fox per il progetto GNU nel 1989.
- **Cosa indica:** la shell predefinita su Rocky Linux, cioè il programma che legge le righe che scrivi, le divide in parole, applica le espansioni e lancia i comandi.
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md) · [Capitolo 03](03-shell-strumenti-essenziali.md).

**bit / byte**

- **Nome:** *bit* = *binary digit*, «cifra binaria»; *byte* è una parola inventata in IBM (1956), deformazione voluta di *bite*, «morso», per non confonderla con *bit*.
- **Cosa indica:** un bit vale 0 o 1. Un byte sono 8 bit: può assumere 256 valori, da 0 a 255. Ogni byte di un file è sempre un numero in questo intervallo.
- **Incontrato:** 30/11/2026, `head -c 5 /dev/zero | od -c` · [resoconto](../resoconti-chat/2026-11-30-lab-scripting-01-2.md).

**builtin** (comando interno)

- **Nome:** inglese *built in*, «costruito dentro» (parole germaniche).
- **Cosa indica:** un comando che fa parte del programma bash stesso, senza un file su disco (es. `echo`, `cd`, `export`, `help`). Non ha una pagina `man` propria, quindi `apropos` non lo trova: si documenta con `help NOME` e in `man bash`, sezione SHELL BUILTIN COMMANDS. `help -d '*'` dà una riga di descrizione per ogni builtin; il modello di `help` si confronta con il **nome**, non con la descrizione, quindi per cercare nelle descrizioni si filtra con `grep`.
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).


## C

**curl**

- **Nome:** *Client URL*, letto anche *see URL*; di Daniel Stenberg (1998, prima `httpget` e `urlget`).
- **Cosa indica:** client da riga di comando per le URL: apre la connessione, invia una richiesta (per HTTP: metodo, percorso, intestazioni), scrive il corpo della risposta su stdout. Codice 0 anche con un errore HTTP, salvo `-f`. `-v` mostra ogni passo. Manuale: `man curl`.
- **Incontrato:** 10/12/2026, Step 5 delle esercitazioni · [Capitolo 16](16-fondamenti-networking.md) · [resoconto](../resoconti-chat/2026-12-10-esercitazioni-step5.md)

**chmod**

- **Nome:** *change mode*, «cambia modo»: il *mode* è l'insieme dei permessi del file.
- **Cosa indica:** cambia i permessi. `chmod +x file` aggiunge l'esecuzione; senza `u`/`g`/`o` vale per tutti (meno quanto toglie la `umask`). Uno script lanciato come `./script` deve avere `x`, perché `execve()` lo controlla. Manuale: `man chmod`.
- **Incontrato:** 07/12/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 1 · [resoconto](../resoconti-chat/2026-12-07-lab-scripting-01.md).

**CPU logica, core, socket, thread**

- **Nome:** *CPU* = *Central Processing Unit*; *core*, «nucleo»; *socket*, «presa, alloggiamento»; *thread*, «filo».
- **Cosa indica:** il **socket** è lo zoccolo del chip sulla scheda madre; ogni chip ha più **core** (unità di calcolo complete); con l'hyper-threading ogni core porta avanti più **thread**. Il kernel assegna i processi alle **CPU logiche** = socket × core × thread, numerate da 0 (`lscpu`: `CPU(s)` e `On-line CPU(s) list`, per esempio `0-47`).
- **Incontrato:** 07/12/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 1 · [resoconto](../resoconti-chat/2026-12-07-lab-scripting-01.md).

**cp**

- **Nome:** *copy*, «copia».
- **Cosa indica:** copia file. Sotto: `stat()` sulla sorgente, poi `open()` della destinazione con `O_CREAT` e `O_TRUNC` (un file con lo stesso nome viene **sovrascritto senza avviso**), poi la copia dei byte. Non crea le cartelle della destinazione. `-r` (*recursive*) copia una **cartella sorgente** con tutto il contenuto. Esce con 1 per qualsiasi errore. Su Rocky root ha `alias cp='cp -i'`, che negli script non vale. Manuale: `man cp` (`--no-clobber`, `--backup` per non sovrascrivere).
- **Incontrato:** 09/12/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 3 · [resoconto](../resoconti-chat/2026-12-07-lab-scripting-01.md).

**cartella di lavoro** (*working directory*, *cwd*)

- **Nome:** *current working directory*, «cartella di lavoro corrente»; *directory* dal latino *dirigere*, «dirigere, ordinare».
- **Cosa indica:** la cartella da cui partono i percorsi relativi. È una proprietà di **ogni processo**, conservata dal kernel; il figlio ne riceve una copia alla nascita. Per questo `cd` deve essere un builtin: `/usr/bin/cd /tmp` cambia la cartella del processo figlio, che poi termina, e la shell resta dov'era. `/usr/bin/cd` esiste solo perché POSIX lo richiede.
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

**codice di uscita** (*exit status*)

- **Nome:** *exit* dal latino *exitus*, «uscita», da *exire*, «andare fuori»; *status* dal latino *status*, «condizione, modo di stare».
- **Cosa indica:** il numero (0–255) che un processo restituisce al kernel quando termina; bash lo mette in `$?`. `0` = successo, diverso da 0 = problema; il significato dei singoli numeri lo decide chi ha scritto il comando ed è nella sua pagina `man` (sezione *Exit status*). Esempio: `ls` restituisce 1 per problemi minori (una sottodirectory illeggibile) e 2 per problemi seri (un argomento della riga di comando inaccessibile, come `ls /nessuno`). `cp` invece usa 1 per qualsiasi errore. Uno script senza `exit` esce con il codice del suo ultimo comando; 0 vuol dire «riuscito», non «ha fatto quello che volevi».
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

**comando**

- **Nome:** dal latino *mandare*, «affidare un incarico».
- **Cosa indica:** la prima parola della riga, cioè il programma (o la funzione interna di bash) a cui affidi il lavoro.
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md) · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

## D

**dpkg -S**

- **Nome:** *Debian package*; `-S` = *search*.
- **Cosa indica:** cerca quale pacchetto installato possiede un file: l'equivalente Debian di `rpm -qf`. Manuale: `man dpkg`.
- **Incontrato:** 10/12/2026, Step 5 delle esercitazioni · [resoconto](../resoconti-chat/2026-12-10-esercitazioni-step5.md) · [Capitolo 16](16-fondamenti-networking.md)

**DHCP**

- **Nome:** *Dynamic Host Configuration Protocol*, protocollo di configurazione dinamica degli host.
- **Cosa indica:** servizio che assegna in automatico a una macchina un indirizzo IP libero della rete, per un tempo limitato (*lease*). Nell'output di `ip` l'indirizzo appare come `dynamic` con `valid_lft` in secondi.
- **Incontrato:** 10/12/2026, Step 5 delle esercitazioni · [Capitolo 16](16-fondamenti-networking.md) · [resoconto](../resoconti-chat/2026-12-10-esercitazioni-step5.md)

**/dev/null**

- **Nome:** `/dev` = *devices*, «dispositivi»; *null* dal latino *nullus*, «nessuno» (*ne* + *ullus*, «non uno»).
- **Cosa indica:** un file di dispositivo a caratteri (`c`, major 1 = driver `mem`, minor 3). Quello che ci si scrive viene scartato dal driver; chi lo legge riceve subito «fine del file» (`read` restituisce 0). Non contiene dati da nessuna parte. Si usa per buttare via l'output: `echo due > /dev/null`. Documentazione: `man 4 null`.
- **Incontrato:** 30/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0, riga 13 · [resoconto](../resoconti-chat/2026-11-30-lab-scripting-01-2.md).


**date**

- **Nome:** inglese *date*, «data», dal latino *data* (*littera*), «(lettera) consegnata»: la formula con cui i Romani datavano i documenti.
- **Cosa indica:** programma che legge l'orologio di sistema e stampa data e ora. Senza argomenti usa il formato predefinito (`gio 3 dic 2026, 17:28:42, CET`); con un argomento che inizia con `+` stampa il **formato** indicato, dove `%lettera` viene sostituito da un pezzo della data (`%Y` = anno a quattro cifre). Manuale: `man date`, sezione FORMAT.
- **Incontrato:** 03/12/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0, riga 14 · [resoconto](../resoconti-chat/2026-12-03-lab-scripting-01.md).

**devtmpfs**

- **Nome:** *dev* (*devices*) + *tmpfs* (*temporary file system*, file system temporaneo).
- **Cosa indica:** il file system in RAM montato su `/dev`, riempito dal kernel all'avvio con i file di dispositivo. Per questo `/dev/null` e `/dev/sda` hanno come data l'orario dell'ultimo avvio.
- **Incontrato:** 30/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0, riga 13 · [resoconto](../resoconti-chat/2026-11-30-lab-scripting-01-2.md).


**df** (*disk free*)

- **Nome:** sigla di *disk free*, «disco libero».
- **Cosa indica:** il comando che mostra, per ogni file system montato, dimensione, spazio usato e disponibile. Con `-h` (*human-readable*) i numeri sono in K, M, G. `df -h ~` mostra solo il file system su cui sta la tua home.
- **Incontrato:** 30/11/2026, svuotamento di `~/lab.log` (da 6,7G a 3,8G usati) · [resoconto](../resoconti-chat/2026-11-30-lab-scripting-01-2.md).

**dispositivo a blocchi / a caratteri** (`b` / `c` in `ls -l`)

- **Nome:** *block device* e *character device*.
- **Cosa indica:** i due tipi di file di dispositivo. **A blocchi** (`b`): si legge e scrive a blocchi di dimensione fissa, in qualsiasi punto, passando dalla cache del kernel (dischi, partizioni, volumi logici). **A caratteri** (`c`): un flusso di byte, uno dopo l'altro, senza blocchi né posizioni (terminali, `/dev/null`, `/dev/zero`). Al posto della dimensione `ls -l` mostra `major, minor`: vedi [Capitolo 14](14-storage-dischi-partizioni-lvm.md).
- **Incontrato:** 30/11/2026, `ls -l /tmp/prova /dev/sda /dev/null` · [resoconto](../resoconti-chat/2026-11-30-lab-scripting-01-2.md).

## E

**file** (comando)

- **Nome:** inglese *file*, «archivio, pratica».
- **Cosa indica:** apre un file e dice di che tipo è (testo, immagine, eseguibile…) guardandone il contenuto, non l'estensione. Comparso per sbaglio in `file = $1`: con gli spazi la riga lancia `/usr/bin/file` invece di assegnare. Manuale: `man file`.
- **Incontrato:** 09/12/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 4 · [resoconto](../resoconti-chat/2026-12-07-lab-scripting-01.md).

**ENOENT**

- **Nome:** *Error NO ENTry*, «errore: nessuna voce»: nella cartella non c'è una voce con quel nome.
- **Cosa indica:** il codice d'errore che il kernel restituisce quando un percorso (o una cartella intermedia) non esiste; i programmi lo stampano come «File o directory non esistente». Manuale: `man 3 errno`.
- **Incontrato:** 09/12/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 3 · [resoconto](../resoconti-chat/2026-12-07-lab-scripting-01.md).

**espressione condizionale** (*conditional expression*) e `[[ … ]]`

- **Nome:** *condizionale*, dal latino *condicio*, «patto, condizione».
- **Cosa indica:** `[[ … ]]` è una parola chiave di bash che valuta un'espressione ed esce con 0 (vera) o 1 (falsa), senza stampare. `[[ stringa ]]` è vera se la stringa non è vuota (guarda il testo); `-e` se il percorso esiste, `-f` se è un file regolare, `-d` se è una cartella (guardano il disco). Dentro `[[ ]]` non c'è word splitting; nel vecchio `[` (`test`) sì. Manuale: `help [[`, `man bash` CONDITIONAL EXPRESSIONS.
- **Incontrato:** 09/12/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 3 · [resoconto](../resoconti-chat/2026-12-07-lab-scripting-01.md).

**env**

- **Nome:** *environment*, «ambiente».
- **Cosa indica:** esegue un comando cercandolo in `$PATH` (eventualmente con un ambiente modificato). Nello shebang `#!/usr/bin/env bash` serve a trovare bash ovunque sia installata. Lancia il comando con `execve()`, quindi **diventa** quel comando con lo stesso PID: in `ps` non compare. Manuale: `man env`.
- **Incontrato:** 07/12/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 1 · [resoconto](../resoconti-chat/2026-12-07-lab-scripting-01.md).

**echo**

- **Nome:** dal greco *ēchṓ*, «eco»: ripete ciò che riceve.
- **Cosa indica:** il comando che stampa i suoi argomenti separati da **un solo spazio**, seguiti da un a capo. Non vede gli spazi o le virgolette della riga originale: riceve solo la lista degli argomenti già preparata da bash. Documentazione: `help echo`.
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md) · [Capitolo 03](03-shell-strumenti-essenziali.md).

**espansione dei parametri** (*parameter expansion*)

- **Nome:** *espandere*, dal latino *expandere*, «distendere»: un nome breve viene «disteso» nel suo valore. *Parametro*, dal greco *para* + *métron*, «misura accanto»: in bash è qualsiasi entità che contiene un valore, come le variabili.
- **Cosa indica:** la sostituzione di `$NOME` con il valore della variabile, fatta da bash **prima** di lanciare il comando. Avviene fuori dalle virgolette e dentro le doppie, non dentro le singole. Manuale: `man bash`, sezione EXPANSION, sottosezione *Parameter Expansion*.
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 (`echo 'ciao $HOME' "ciao $HOME"`) · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

**execve()**

- **Nome:** *execute*, «eseguire» (latino *exsequi*), più *v* (gli argomenti arrivano come *vettore*, l'`argv`) ed *e* (*environment*, l'ambiente passato al nuovo programma).
- **Cosa indica:** chiamata di sistema con cui un processo **sostituisce il proprio programma** con quello di un file su disco. PID, padre e file aperti restano gli stessi; codice e memoria vengono rimpiazzati. Non torna indietro: se riesce, il vecchio programma non c'è più. Manuale: `man 2 execve`.
- **Incontrato:** 07/12/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0, «Dopo» · [resoconto](../resoconti-chat/2026-12-07-lab-scripting-01.md).

**export**

- **Nome:** dal latino *exportare*, *ex* «fuori» + *portare* «portare»: portare fuori.
- **Cosa indica:** il builtin che dà a una variabile di shell l'attributo *export*: da quel momento bash la copia nell'ambiente di ogni comando che lancia. `help export` la descrive come «Set export attribute for shell variables».
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

**exec**

- **Nome:** dal latino *exsequi*, «portare a termine, eseguire».
- **Cosa indica:** builtin che **sostituisce** il processo della shell con il comando indicato, senza crearne uno nuovo (stesso PID, programma diverso). Quando il comando finisce, la shell non c'è più: `exec echo $0` dentro `script` ha chiuso la registrazione. Sotto, bash chiama direttamente `execve()` senza `fork()`: con `bash`, `echo $$` → 2445, `exec ps -o pid,comm` → `ps` ha PID 2445, e alla fine si torna alla shell padre (2395).
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md) · 07/12/2026, [resoconto](../resoconti-chat/2026-12-07-lab-scripting-01.md).

## F

**firewalld**

- **Nome:** *firewall* (muro tagliafuoco) + *d* di *daemon*.
- **Cosa indica:** servizio che su Rocky decide quali pacchetti in arrivo lasciar passare, organizzato in zone e servizi, con regole runtime e permanenti. Si comanda con `firewall-cmd`. Per ciò che non è permesso risponde con un ICMP di rifiuto, che il client legge come `No route to host`.
- **Incontrato:** 10/12/2026, Step 5 delle esercitazioni · [Capitolo 18](18-firewalld.md) · [resoconto](../resoconti-chat/2026-12-10-esercitazioni-step5.md)

**free**

- **Nome:** inglese, «libero».
- **Cosa indica:** mostra la memoria RAM e la swap: `total`, `used`, `free`, `shared`, `buff/cache`, `available`. `-m` = `--mebi` (MiB, 1024²), `--mega` = MB (1000²). Legge `/proc/meminfo`. `total` è la memoria utilizzabile, un po' meno di quella installata. Manuale: `man free`.
- **Incontrato:** 07/12/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 1 · [resoconto](../resoconti-chat/2026-12-07-lab-scripting-01.md).

**fork()**

- **Nome:** inglese, «forchetta, biforcazione»: un processo si divide in due.
- **Cosa indica:** chiamata di sistema con cui un processo crea un **figlio**, una sua copia quasi identica con un PID nuovo. Per lanciare un programma su disco bash fa `fork()`; il figlio fa `execve()` del programma e il padre aspetta che finisca (e ne raccoglie il codice di uscita, `$?`). Un builtin invece gira nel processo della shell, senza `fork()`. Manuale: `man 2 fork`.
- **Incontrato:** 07/12/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0, «Dopo» · [resoconto](../resoconti-chat/2026-12-07-lab-scripting-01.md).

**file aperto** (da un processo)

- **Nome:** «aperto» perché il processo ha chiesto al kernel di aprirlo (*open*) e lo tiene aperto finché non lo chiude o termina.
- **Cosa indica:** finché un processo tiene aperto un file, il kernel non ne libera inode e blocchi, anche se `rm` ha tolto l'ultimo nome (link count 0). Il processo continua a scriverci, ma nessuno può più aprirlo per nome. Vedi [Capitolo 04](04-file-system-inode-link.md).
- **Incontrato:** 30/11/2026, perché non cancellare `~/lab.log` mentre `script` è attivo · [resoconto](../resoconti-chat/2026-11-30-lab-scripting-01-2.md).

**flush** (opzione `-f` di `script`)

- **Nome:** inglese, «sciacquare, svuotare di colpo».
- **Cosa indica:** scrivere subito nel file i dati accumulati in memoria (nel *buffer*), invece di aspettare di averne raccolti abbastanza. Con `script -f` il log è aggiornato in tempo reale.
- **Incontrato:** 27/11/2026, preparazione del log della sessione · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

## G

**grep -i**

- **Nome:** `-i` = `--ignore-case`, «ignora le maiuscole/minuscole» (*case* dalle casse dei tipografi: *upper case* in alto, *lower case* in basso).
- **Cosa indica:** senza `-i`, `grep` confronta i caratteri esattamente: `m` (109) e `M` (77) sono byte diversi, quindi `grep mem` non trova `Mem:`.
- **Incontrato:** 07/12/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 1 · [resoconto](../resoconti-chat/2026-12-07-lab-scripting-01.md).

## H

**hash (tabella dei comandi di bash)**

- **Nome:** *hash table*, tabella che ritrova un dato a partire da una chiave.
- **Cosa indica:** bash ricorda il percorso dei comandi esterni già lanciati, per non cercarli ogni volta nel `PATH`. `type` lo segnala con «hashed» («hash effettuato su nc (/usr/bin/nc)»); il builtin `hash` mostra e svuota la tabella.
- **Incontrato:** 10/12/2026, Step 5 delle esercitazioni · [resoconto](../resoconti-chat/2026-12-10-esercitazioni-step5.md) · [Capitolo 16](16-fondamenti-networking.md)

**handshake TCP (SYN, SYN-ACK, RST)**

- **Nome:** *stretta di mano*; SYN = *synchronize*, ACK = *acknowledge* (ricevuto), RST = *reset*.
- **Cosa indica:** l'apertura di una connessione TCP: il client manda SYN, la destinazione risponde SYN-ACK se qualcuno ascolta sulla porta, RST se non c'è nessuno (`Connection refused`).
- **Incontrato:** 10/12/2026, Step 5 delle esercitazioni · [Capitolo 16](16-fondamenti-networking.md) · [resoconto](../resoconti-chat/2026-12-10-esercitazioni-step5.md)

**HTTP**

- **Nome:** *HyperText Transfer Protocol*, protocollo di trasferimento dell'ipertesto.
- **Cosa indica:** protocollo del web, a testo: il client invia metodo (`GET`), percorso, versione e intestazioni; il server risponde con un codice di stato (`200 OK`, `404 Not Found`), intestazioni e corpo. Porta di default 80.
- **Incontrato:** 10/12/2026, Step 5 delle esercitazioni · [Capitolo 16](16-fondamenti-networking.md) · [resoconto](../resoconti-chat/2026-12-10-esercitazioni-step5.md)

**httpd**

- **Nome:** *HTTP daemon*, demone HTTP.
- **Cosa indica:** nome del pacchetto e del servizio di Apache HTTP Server su Rocky (su Debian `apache2`). Serve i file della *DocumentRoot* `/var/www/html`.
- **Incontrato:** 10/12/2026, Step 5 delle esercitazioni · [Capitolo 18](18-firewalld.md) · [resoconto](../resoconti-chat/2026-12-10-esercitazioni-step5.md)

**hostname**

- **Nome:** *host*, dal latino *hospes*, «chi ospita»: la macchina che offre servizi; più *name*.
- **Cosa indica:** stampa il nome della macchina (su questa VM `localhost.localdomain`). Si cambia in modo permanente con `hostnamectl`. Manuale: `man hostname`.
- **Incontrato:** 07/12/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 1 · [resoconto](../resoconti-chat/2026-12-07-lab-scripting-01.md).

**HOME** (variabile)

- **Nome:** inglese, «casa».
- **Cosa indica:** la variabile che contiene il percorso assoluto della tua cartella personale (sulla VM `/home/dnasso`). La imposta il sistema al login.
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

## I

**ICMP**

- **Nome:** *Internet Control Message Protocol*, protocollo dei messaggi di controllo di Internet.
- **Cosa indica:** messaggi di servizio della rete: lo usa `ping` (echo) e lo usano router e firewall per dire «destinazione irraggiungibile».
- **Incontrato:** 10/12/2026, Step 5 delle esercitazioni · [Capitolo 16](16-fondamenti-networking.md) · [Capitolo 18](18-firewalld.md) · [resoconto](../resoconti-chat/2026-12-10-esercitazioni-step5.md)

**inoltro di porta (*port forwarding*)**

- **Nome:** *forward* = inoltrare, mandare avanti.
- **Cosa indica:** regola che gira il traffico arrivato su una porta verso un'altra porta o un altro indirizzo. In VirtualBox porta dal Mac a una VM in Rete con NAT; in `firewalld` è `--add-forward-port`, che non serve per aprire un servizio locale.
- **Incontrato:** 10/12/2026, Step 5 delle esercitazioni · [Capitolo 18](18-firewalld.md) · [resoconto](../resoconti-chat/2026-12-10-esercitazioni-step5.md)

**ip (comando)**

- **Nome:** da *Internet Protocol*; pacchetto `iproute2`.
- **Cosa indica:** strumento moderno per indirizzi, interfacce e rotte: `ip OGGETTO COMANDO` (`ip address show`, abbreviato `ip a`). Sostituisce `ifconfig`; `ipconfig` è di Windows. Manuale: `ip(8)`, da non confondere con `ip(7)`.
- **Incontrato:** 10/12/2026, Step 5 delle esercitazioni · [Capitolo 16](16-fondamenti-networking.md) · [resoconto](../resoconti-chat/2026-12-10-esercitazioni-step5.md)

**identificatore** (*identifier*, nel manuale anche *name*)

- **Nome:** dal latino *idem*, «lo stesso», da cui *identificare*, riconoscere una cosa come sé stessa.
- **Cosa indica:** il nome di una variabile o di una funzione. In bash è formato da lettere (senza accenti), cifre e `_`, e non può iniziare con una cifra. Dopo un `$`, bash legge il nome finché i caratteri sono validi e si ferma al primo che non lo è: `$nome.txt` è `$nome` seguito da `.txt`, mentre `$nomeX` è la variabile `nomeX`. Manuale: `man bash`, sezione DEFINITIONS, voce *name*.
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

**IFS** (*Internal Field Separator*)

- **Nome:** «separatore di campo interno»: i caratteri che bash usa per dividere il testo in campi.
- **Cosa indica:** variabile di shell che di serie contiene spazio, tab e a capo. Serve al **word splitting** (spezza il risultato delle espansioni non fra virgolette) e a `"$*"`, che unisce i parametri con il suo **primo** carattere. Manuale: `man bash`, *Shell Variables* e *Word Splitting*.
- **Incontrato:** 09/12/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 2 · [resoconto](../resoconti-chat/2026-12-07-lab-scripting-01.md).

**interattiva** (shell)

- **Nome:** dal latino *inter*, «fra», e *agere*, «agire»: c'è uno scambio continuo fra te e il programma.
- **Cosa indica:** una shell che legge i comandi dal terminale, uno alla volta, e mostra il prompt. Il contrario è una shell che esegue uno script da un file.
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

## K

**KiB, MiB, GiB (prefissi binari)**

- **Nome:** *kibi*, *mebi*, *gibi* = *kilo/mega/giga binary*, introdotti dalla IEC nel 1998.
- **Cosa indica:** 1 KiB = 1024 byte, 1 MiB = 1024² byte, 1 GiB = 1024³. I prefissi del Sistema Internazionale (k, M, G) valgono 1000, 1000², 1000³. La RAM si misura in potenze di 2 perché si indirizza in binario; i dischi si vendono in unità decimali (1 TB ≈ 931 GiB).
- **Incontrato:** 07/12/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 1 · [resoconto](../resoconti-chat/2026-12-07-lab-scripting-01.md).

## L

**loopback (`lo`, `127.0.0.1`)**

- **Nome:** *anello di ritorno*.
- **Cosa indica:** interfaccia finta interna al kernel: i pacchetti non escono dalla macchina. `127.0.0.1` è «me stesso»: sul Mac è il Mac, in una VM è la VM.
- **Incontrato:** 10/12/2026, Step 5 delle esercitazioni · [Capitolo 16](16-fondamenti-networking.md) · [resoconto](../resoconti-chat/2026-12-10-esercitazioni-step5.md)

**lscpu**

- **Nome:** *list CPU*.
- **Cosa indica:** stampa le informazioni sul processore: architettura, `CPU(s)`, socket, core, thread, cache. Manuale: `man lscpu`.
- **Incontrato:** 07/12/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 1 · [resoconto](../resoconti-chat/2026-12-07-lab-scripting-01.md).

**locale**

- **Nome:** inglese, «luogo»: le impostazioni legate alla lingua e al paese.
- **Cosa indica:** decide lingua dei messaggi, formato di numeri e date: in italiano `df` scrive `3,9G` con la virgola e le intestazioni tradotte (`Dispon.`).
- **Incontrato:** 07/12/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 1 · [resoconto](../resoconti-chat/2026-12-07-lab-scripting-01.md).

**less (pager)**

- **Nome:** *pager*, da *page*, «pagina»; *less* è un gioco di parole con il vecchio pager `more` («less is more»).
- **Cosa indica:** mostra un testo una pagina alla volta: frecce/spazio per scorrere, `g` inizio, `G` fine, `/parola` cerca in avanti, `?parola` all'indietro, `n` occorrenza successiva (*Pattern not found* = non ce ne sono più in quella direzione), `q` esce. `man` lo usa per le pagine. Si usa con una pipe: `comando | less`.
- **Incontrato:** 07/12/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 1 · [resoconto](../resoconti-chat/2026-12-07-lab-scripting-01.md).

## M

**MAC (indirizzo)**

- **Nome:** *Media Access Control*.
- **Cosa indica:** indirizzo hardware di una scheda di rete (`link/ether` in `ip a`). Il prefisso `08:00:27` è quello delle schede di VirtualBox.
- **Incontrato:** 10/12/2026, Step 5 delle esercitazioni · [Capitolo 16](16-fondamenti-networking.md) · [resoconto](../resoconti-chat/2026-12-10-esercitazioni-step5.md)

**mkdir**

- **Nome:** *make directory*, «crea cartella».
- **Cosa indica:** crea cartelle con la system call `mkdir()`, che crea solo l'ultimo pezzo del percorso. `-p` (*parents*, «genitori») crea anche tutti i livelli mancanti e non dà errore se la cartella esiste già. Manuale: `man mkdir`.
- **Incontrato:** 09/12/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 3 · [resoconto](../resoconti-chat/2026-12-07-lab-scripting-01.md).

**metacarattere** (*metacharacter*)

- **Nome:** dal greco *metá*, «oltre, sopra», più *carattere*. È un carattere che non fa parte del testo, ma dice qualcosa sulla struttura della riga.
- **Cosa indica:** per bash, i caratteri che separano le parole: spazio, tab, a capo, e anche `|`, `&`, `;`, `(`, `)`, `<`, `>`. Fuori dalle virgolette, una sequenza di spazi vale come un solo separatore e viene scartata.
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 (`echo ciao      mondo`) · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

## N

**nc (netcat)**

- **Nome:** *net* + *cat*: `cat` per la rete; originale del 1995 (*Hobbit*).
- **Cosa indica:** legge e scrive attraverso connessioni TCP/UDP: client (`nc host porta`) o server (`-l`); il codice di uscita dice se la connessione è riuscita. Versioni diverse: `ncat` su Rocky, `nc.traditional` o `nc.openbsd` su Debian, con opzioni diverse.
- **Incontrato:** 10/12/2026, Step 5 delle esercitazioni · [resoconto](../resoconti-chat/2026-12-10-esercitazioni-step5.md) · [Capitolo 16](16-fondamenti-networking.md)

**NAT**

- **Nome:** *Network Address Translation*, traduzione degli indirizzi di rete.
- **Cosa indica:** un router riscrive gli indirizzi dei pacchetti, così più macchine escono su internet con un solo indirizzo. In VirtualBox: «NAT» = un router privato per ogni VM, isolate tra loro; «Rete con NAT» = router condiviso, le VM si vedono.
- **Incontrato:** 10/12/2026, Step 5 delle esercitazioni · [Capitolo 16](16-fondamenti-networking.md) · [resoconto](../resoconti-chat/2026-12-10-esercitazioni-step5.md)

**nproc**

- **Nome:** *number of processing units*.
- **Cosa indica:** stampa il numero di CPU logiche disponibili al processo corrente (`--all`: tutte quelle installate). Manuale: `man nproc`.
- **Incontrato:** 07/12/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 1 · [resoconto](../resoconti-chat/2026-12-07-lab-scripting-01.md).

**NUL** (`\0`)

- **Nome:** abbreviazione di *null*, dal latino *nullus*, «nessuno».
- **Cosa indica:** il byte che vale 0. Non ha un disegno, per questo `od -c` lo scrive `\0`. Non è la cifra `0` (che vale 48) e non è un byte mancante: è un byte vero, con valore zero. `/dev/zero` restituisce solo byte NUL.
- **Incontrato:** 30/11/2026, `head -c 5 /dev/zero | od -c` · [resoconto](../resoconti-chat/2026-11-30-lab-scripting-01-2.md).

## O

**O_TRUNC** (troncare)

- **Nome:** `O_` = opzione di *open*, la richiesta al kernel per aprire un file; *TRUNC* da *truncate*, «troncare», dal latino *truncare*, «mozzare».
- **Cosa indica:** aprendo un file in scrittura con questa opzione, se il file esiste il kernel ne porta la lunghezza a 0 e libera i blocchi; **inode e nome restano gli stessi**. È quello che fa bash con `>`. Scritto da solo (`> file`, senza comando) apre, tronca e richiude: è il modo per svuotare un file che un altro processo tiene aperto.
- **Incontrato:** 30/11/2026, svuotamento di `~/lab.log` con `> ~/lab.log` (inode 16926142 prima e dopo) · [resoconto](../resoconti-chat/2026-11-30-lab-scripting-01-2.md).

## P

**porta (TCP)**

- **Nome:** dal latino *porta*.
- **Cosa indica:** numero da 1 a 65535 che identifica, su una macchina, il programma a cui consegnare i dati: un servizio ascolta su una porta (22 SSH, 80 HTTP); il client usa una porta effimera scelta dal kernel.
- **Incontrato:** 10/12/2026, Step 5 delle esercitazioni · [Capitolo 16](16-fondamenti-networking.md) · [resoconto](../resoconti-chat/2026-12-10-esercitazioni-step5.md)

**printf**

- **Nome:** *print formatted*, dalla funzione `printf` del linguaggio C.
- **Cosa indica:** stampa secondo un **formato**: `%s` è sostituito dall'argomento successivo, `\n` è l'a capo, il resto è copiato tale e quale (anche uno spazio in più). Non aggiunge a capo da solo. Se gli argomenti sono più dei segnaposto, **riusa il formato**: `printf '%s\n' a b c` stampa tre righe. Definito da POSIX, più prevedibile di `echo`. Manuale: `help printf`.
- **Incontrato:** 07/12/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 1 · [resoconto](../resoconti-chat/2026-12-07-lab-scripting-01.md).

**pipe** `|`

- **Nome:** inglese, «tubo» (dal latino tardo *pipa*, da *pipare*, «pigolare»: in origine un flauto, poi qualsiasi tubo).
- **Cosa indica:** collega lo standard output di un comando allo standard input del successivo: `help -d '*' | grep 'var'`.
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md) · [Capitolo 03](03-shell-strumenti-essenziali.md).

**POSIX** (*Portable Operating System Interface*)

- **Nome:** «interfaccia portabile per sistemi operativi»; *portable* dal latino *portare*. La *X* richiama Unix.
- **Cosa indica:** lo standard che descrive comandi e comportamenti comuni ai sistemi di tipo Unix, perché programmi e script funzionino su sistemi diversi. Richiede, per esempio, che anche `cd` esista come file eseguibile (`/usr/bin/cd`).
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

**PID** (*Process IDentifier*)

- **Nome:** «identificatore del processo»; *identifier* dal latino *idem*, «lo stesso».
- **Cosa indica:** il numero che il kernel assegna a ogni processo quando lo crea, unico fra i processi in esecuzione. `$$` contiene il PID della shell; una nuova `bash` lanciata dentro la shell ha un PID diverso (es. 3667 → 3736), perché è un nuovo processo.
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

**od**

- **Nome:** *octal dump*, «scarico in ottale»: in origine mostrava i byte in base 8 (*octal*, dal latino *octo*, «otto»).
- **Cosa indica:** mostra il contenuto di un file byte per byte, anche i caratteri invisibili. `od -c` li mostra come caratteri (`\n` per l'a capo). Ogni riga inizia con un **offset** (posizione del primo byte della riga, in ottale) seguito da al massimo 16 byte; l'ultima riga contiene solo l'offset finale, cioè la dimensione del file (stesso valore di `wc -c`, in ottale). Il numero di righe di `od` non coincide né con i byte né con le righe del file.
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

**offset**

- **Nome:** inglese, «spostamento, compensazione» (*off* + *set*, germanico).
- **Cosa indica:** la posizione di un byte contata dall'inizio del file, a partire da 0.
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

**ottale** (*octal*)

- **Nome:** dal latino *octo*, «otto».
- **Cosa indica:** la numerazione in base 8 (cifre 0–7): `20` ottale = 16 decimale. La usa `od` per gli offset.
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

**padre** e **figlio** (processi; *parent*, *child*)

- **Nome:** *parent* dal latino *parens*, «genitore», da *parere*, «generare»; *child* è germanico.
- **Cosa indica:** il processo che ne crea un altro è il padre, quello creato è il figlio. Il figlio riceve una **copia** di ambiente e cartella di lavoro: le modifiche scendono dal padre al figlio, mai al contrario. La variabile `PPID` (*Parent PID*) contiene il PID del padre.
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

**PAM** (*Pluggable Authentication Modules*)

- **Nome:** «moduli di autenticazione collegabili». *Pluggable* da *plug*, «spina» (germanico); *authentication* dal greco *authentikós*, «autentico, che viene dall'autore stesso».
- **Cosa indica:** il sistema che gestisce login e autenticazione su Linux, a moduli. `pam_env` (sezione 8, file `pam_env.so`) imposta le variabili d'ambiente al login leggendo `/etc/environment`: non è un comando della shell.
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 (trovato con `apropos "environment variable"`) · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

**parametri posizionali** (*positional parameters*)

- **Nome:** *posizionale* perché si riconoscono dalla posizione, cioè dal numero d'ordine.
- **Cosa indica:** `$1`, `$2`, … sono il primo, il secondo, … argomento passato a uno script (la lista `argv` vista dall'interno). Per questo i nomi di variabile non possono iniziare con una cifra. Attenzione: `$10` è `$1` seguito da `0`; il decimo argomento si scrive `${10}`.
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 (annunciati) · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md); 07/12/2026, problema 2: `$#` li conta ma è un parametro **speciale**; `$0` (nome dello script) non è un posizionale.

**parola** (*word*, anche *token*)

- **Nome:** *token* in inglese vuol dire «gettone, segno»: un pezzo che vale come unità.
- **Cosa indica:** ognuno dei pezzi in cui bash divide la riga. La prima parola è il comando, le altre diventano argomenti.
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

**parser**

- **Nome:** dall'inglese *to parse*, «analizzare grammaticalmente», che viene dal latino *pars orationis*, «parte del discorso».
- **Cosa indica:** la parte di bash che legge la riga, decide dove finisce ogni parola e quali caratteri sono speciali (virgolette, `$`, `\`, metacaratteri).
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

**percorso assoluto** (*absolute path*)

- **Nome:** *assoluto*, dal latino *absolutus*, «sciolto, che non dipende da altro».
- **Cosa indica:** un percorso che parte dalla radice `/` e quindi vale da qualunque cartella ti trovi, per esempio `/home/dnasso`. Il contrario è il percorso relativo, che parte dalla cartella corrente.
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 (valore di `$HOME`) · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

**pwd**

- **Nome:** *print working directory*, «stampa la cartella di lavoro».
- **Cosa indica:** stampa la cartella di lavoro della shell.
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

**printenv**

- **Nome:** *print environment*, «stampa l'ambiente». *Print* viene dal francese antico *preinte*, «impronta», dal latino *premere*, «premere» (la stampa preme i caratteri sulla carta).
- **Cosa indica:** il comando che stampa l'ambiente che ha ricevuto; `printenv NOME` stampa solo quella variabile, oppure niente se non c'è.
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

**processo**

- **Nome:** dal latino *processus*, «avanzamento», da *procedere*, «andare avanti».
- **Cosa indica:** un programma in esecuzione. Quando bash lancia un programma su disco (es. `/usr/bin/printenv`), il kernel crea un nuovo processo e gli consegna `argv` e l'ambiente. Il processo non vede le variabili di shell di bash, solo quelle esportate.
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

**prompt secondario** (`PS2`)

- **Nome:** *Prompt String 2*, «seconda stringa di invito».
- **Cosa indica:** il `> ` che bash mostra quando il comando non è finito (una `\` a fine riga, virgolette aperte, `&&` in fondo) e aspetta il resto. Si esce con Ctrl+C.
- **Incontrato:** 09/12/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 3 · [resoconto](../resoconti-chat/2026-12-07-lab-scripting-01.md).

**prompt**

- **Nome:** dall'inglese *to prompt*, «sollecitare, suggerire», come il suggeritore a teatro (*prompter*). Risale al latino *promptus*, «pronto, messo a disposizione», participio di *promere*, «tirare fuori»: il prompt ti dice che la shell è pronta.
- **Cosa indica:** il testo che la shell stampa quando è pronta a ricevere un comando, per esempio `[dnasso@localhost ~]$`.
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md) · [Capitolo 03](03-shell-strumenti-essenziali.md).

**ps**

- **Nome:** *process status*, «stato dei processi».
- **Cosa indica:** stampa l'elenco dei processi. Senza opzioni solo quelli del terminale corrente; `-o` (*output*) sceglie le colonne (`pid`, `ppid`, `comm`…). Manuale: `man ps`, con la sezione EXAMPLES.
- **Incontrato:** 07/12/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0, «Dopo» · [resoconto](../resoconti-chat/2026-12-07-lab-scripting-01.md).

**PS4**

- **Nome:** *Prompt String 4*, «quarta stringa di invito».
- **Cosa indica:** il prefisso delle righe di `bash -x`, di serie `+ `. Il primo carattere viene ripetuto per ogni livello di annidamento.
- **Incontrato:** 09/12/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 4 · [resoconto](../resoconti-chat/2026-12-07-lab-scripting-01.md).

**pseudo-terminale** (*pty*, *pseudo-terminal*)

- **Nome:** dal greco *pseudḗs*, «falso». *pty* sta per *pseudo-teletype*: i primi terminali erano telescriventi (*teletype*, da cui la sigla `tty`).
- **Cosa indica:** un terminale finto creato dal kernel, che un programma può usare come se fosse uno vero. `script`, `ssh` e le finestre del terminale lo usano per far girare la shell. Si vede come `/dev/pts/0`, `/dev/pts/1`…
- **Incontrato:** 27/11/2026, preparazione del log della sessione · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md) · [Capitolo 03](03-shell-strumenti-essenziali.md).

## Q

**quiet** (opzione `-q`)

- **Nome:** inglese, «silenzioso», dal latino *quietus*, «tranquillo, a riposo».
- **Cosa indica:** un'opzione comune a molti comandi, che sopprime i messaggi non essenziali. In `script -q` toglie i messaggi di avvio e di chiusura.
- **Incontrato:** 27/11/2026, preparazione del log della sessione · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

**quote removal** (rimozione delle virgolette)

- **Nome:** inglese *quote*, «virgoletta», e *removal*, «rimozione». *Quote* viene dal latino medievale *quotare*, «numerare» (i capitoli di un testo, per citarli), da *quot*, «quanti»: da «citare un passo» è passato ai segni che racchiudono una citazione. *Removal* viene dal latino *removere*, «spostare via».
- **Cosa indica:** l'ultimo passo con cui bash prepara una riga: toglie le virgolette e i `\` che hanno fatto il loro lavoro, prima di lanciare il comando. Per questo `echo "ciao"` stampa `ciao` senza virgolette: `echo` non le riceve mai. Manuale: `man bash`, sezione EXPANSION, sottosezione *Quote Removal*.
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

## R

**readlink -f**

- **Nome:** *read link*; `-f` risolve tutta la catena (forma canonica).
- **Cosa indica:** stampa il file finale a cui porta una catena di link simbolici. Manuale: `man readlink`.
- **Incontrato:** 10/12/2026, Step 5 delle esercitazioni · [resoconto](../resoconti-chat/2026-12-10-esercitazioni-step5.md) · [Capitolo 16](16-fondamenti-networking.md)

**radix** (`od --address-radix`, `-A`)

- **Nome:** latino *radix*, «radice». In matematica è la **base** di un sistema di numerazione: il numero di cifre disponibili (8 in ottale, 10 in decimale, 16 in esadecimale).
- **Cosa indica:** in `od`, `--address-radix=RADIX` (forma breve `-A`) sceglie in che base scrivere la colonna degli offset: una sola lettera fra `d` (decimale), `o` (ottale, predefinito), `x` (esadecimale), `n` (nessun offset). Non cambia come vengono mostrati i byte: quello lo decidono opzioni come `-c` o `-i`.
- **Incontrato:** 30/11/2026, `od -c --address-radix=d /tmp/prova` → offset 0000000, 0000016, 0000020 · [resoconto](../resoconti-chat/2026-11-30-lab-scripting-01-2.md).

**redirezione ambigua** (*ambiguous redirect*)

- **Cosa indica:** l'errore di bash quando la parola dopo `<` o `>` produce più parole (word splitting di una variabile con spazi senza virgolette) o nessuna: una redirezione apre un solo file. Rimedio: `< "$file"`. Manuale: `man bash`, REDIRECTION.
- **Incontrato:** 09/12/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 4 · [resoconto](../resoconti-chat/2026-12-07-lab-scripting-01.md).

## S

**systemctl enable / start**

- **Nome:** *system control*; *enable* = abilitare, *start* = avviare.
- **Cosa indica:** `start` avvia un servizio adesso; `enable` crea un link in `multi-user.target.wants/` perché parta a ogni avvio. Una non implica l'altra.
- **Incontrato:** 10/12/2026, Step 5 delle esercitazioni · [Capitolo 18](18-firewalld.md) · [resoconto](../resoconti-chat/2026-12-10-esercitazioni-step5.md)

**shellcheck**

- **Nome:** *shell* + *check*, «controllo».
- **Cosa indica:** analizza uno script e segnala gli errori tipici (variabili senza virgolette, costrutti non portabili…). Il correttore del lab lo lancia se è installato.
- **Incontrato:** 07/12/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 1 · [resoconto](../resoconti-chat/2026-12-07-lab-scripting-01.md). · 09/12/2026, problema 4: trova tutti gli errori di testo di `conta-righe.sh` (SC2283, SC2037, SC2086, SC2016), non il permesso `x` né gli errori di logica.

**shebang (`#!`)**

- **Nome:** *sharp* (`#`) + *bang* (`!`).
- **Cosa indica:** prima riga di uno script: `#!/usr/bin/env bash`. La legge il **kernel** durante `execve()`: se il file comincia con i byte `#!` (35, 33), esegue l'interprete indicato passandogli il percorso dello script. Il percorso dev'essere assoluto (il kernel non usa `$PATH`). Con `bash script` lo shebang è ignorato (è un commento). Senza shebang `execve()` fallisce (`ENOEXEC`) e solo bash ripiega eseguendolo da sé.
- **Incontrato:** 07/12/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 1 · [resoconto](../resoconti-chat/2026-12-07-lab-scripting-01.md).

**set** (builtin)

- **Nome:** inglese *to set*, «impostare».
- **Cosa indica:** builtin di bash con molti usi; `set -- a "b c" d` sostituisce i parametri posizionali della shell corrente con quelli scritti dopo `--` (il doppio trattino dice «da qui in poi niente opzioni»). Utile per provare `$1`, `$#`, `"$@"` al prompt, senza scrivere uno script. Manuale: `help set`.
- **Incontrato:** 09/12/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 2 · [resoconto](../resoconti-chat/2026-12-07-lab-scripting-01.md).

**sezioni del manuale**

- **Nome:** *section*, dal latino *sectio*, «taglio».
- **Cosa indica:** le pagine `man` sono divise in sezioni, indicate tra parentesi: 1 comandi, 2 chiamate di sistema, 3 funzioni di libreria (`3ossl` = OpenSSL), 4 file speciali di `/dev`, 5 formati dei file, 7 concetti, 8 amministrazione. `man 2 fork` apre la sezione 2. Elenco in `man man`.
- **Incontrato:** 07/12/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 1 · [resoconto](../resoconti-chat/2026-12-07-lab-scripting-01.md).

**script** (file)

- **Nome:** dal latino *scriptum*, «scritto». Poi è diventato il copione degli attori.
- **Cosa indica:** un file di testo con una lista di comandi, che la shell esegue in ordine.
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md) · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

**script** (comando)

- **Nome:** stessa parola, nel senso di «copione»: il comando registra il copione della sessione.
- **Cosa indica:** apre una nuova shell dentro uno pseudo-terminale e scrive in un file tutto ciò che compare a schermo. Si chiude con `exit` o `Ctrl-D`. Uso nel lab: `script -f -q ~/lab.log`. Fa parte di `util-linux`. Manuale: `man script`.
- **Incontrato:** 27/11/2026, preparazione del log della sessione · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

**shell**

- **Nome:** inglese, «guscio» (parola germanica): avvolge il nucleo del sistema (il kernel) come un guscio.
- **Cosa indica:** il programma che legge ciò che scrivi e lancia i comandi. Su Rocky quella predefinita è bash.
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md) · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

**sostituzione di comando** (*command substitution*)

- **Nome:** *substitution* dal latino *substituere*, «mettere al posto di».
- **Cosa indica:** l'espansione `$( comando )` (o `` `comando` ``): bash esegue il comando in una subshell, ne cattura lo standard output, toglie gli a capo finali e mette il testo al posto dell'espressione; solo dopo lancia il comando della riga. Dentro gli apici singoli non avviene. Manuale: `man bash`, EXPANSION, *Command Substitution*.
- **Incontrato:** 03/12/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0, riga 14 · [resoconto](../resoconti-chat/2026-12-03-lab-scripting-01.md).

**ssh**

- **Nome:** *Secure SHell*, «shell sicura». Creato nel 1995 da Tatu Ylönen per sostituire `rsh` e `telnet`, che facevano viaggiare password e comandi in chiaro.
- **Cosa indica:** il programma e il protocollo per aprire una shell su un'altra macchina attraverso una connessione cifrata. Lo usiamo per leggere il log del lab dal Mac (VM su `127.0.0.1`, porta `2222`).
- **Incontrato:** 27/11/2026, preparazione del log della sessione · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md) · [Capitolo 03](03-shell-strumenti-essenziali.md).

**stringa** (*string*)

- **Nome:** inglese *string*, «filo, spago»: una fila di caratteri infilati uno dopo l'altro.
- **Cosa indica:** una sequenza di caratteri. In shell il valore di ogni variabile è una stringa.
- **Incontrato:** 03/12/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0, domande «Dopo» · [resoconto](../resoconti-chat/2026-12-03-lab-scripting-01.md).

**subshell**

- **Nome:** latino *sub*, «sotto», più *shell*: una shell figlia.
- **Cosa indica:** un processo figlio che è una copia della shell corrente. Bash la crea, per esempio, per eseguire il comando di una sostituzione di comando `$( … )`.
- **Incontrato:** 03/12/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0, riga 14 · [resoconto](../resoconti-chat/2026-12-03-lab-scripting-01.md).

## T

**TCP**

- **Nome:** *Transmission Control Protocol*, protocollo di controllo della trasmissione.
- **Cosa indica:** protocollo che apre una connessione affidabile tra due porte (handshake), consegna i dati in ordine e ritrasmette quelli persi. Ci viaggiano SSH e HTTP.
- **Incontrato:** 10/12/2026, Step 5 delle esercitazioni · [Capitolo 16](16-fondamenti-networking.md) · [resoconto](../resoconti-chat/2026-12-10-esercitazioni-step5.md)

**tail**

- **Nome:** inglese, «coda»: l'opposto di `head`, «testa».
- **Cosa indica:** stampa le ultime righe di un testo; `-n N` quante (`tail -n 1` = l'ultima). Manuale: `man tail`.
- **Incontrato:** 07/12/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 1 · [resoconto](../resoconti-chat/2026-12-07-lab-scripting-01.md).

**true** e **false**

- **Nome:** *true*, «vero» (germanico); *false* dal latino *falsus*, participio di *fallere*, «ingannare».
- **Cosa indica:** comandi che non fanno niente se non uscire con un codice fisso: `true` con 0, `false` con 1. Servono perché `if` e `while` decidono in base al codice di uscita di un comando (0 = vero). `while true` è il ciclo infinito classico.
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

**type**

- **Nome:** inglese, «tipo», dal greco *týpos*, «impronta, modello».
- **Cosa indica:** builtin che dice che cosa eseguirebbe bash per un nome: alias, parola chiave, funzione, builtin o file. Si ferma alla prima cosa trovata; `type -a` le mostra tutte (es. `ls` è l'alias `ls --color=auto` e anche `/usr/bin/ls`; `cd` è builtin e anche `/usr/bin/cd`).
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

**typescript**

- **Nome:** inglese, «testo battuto a macchina» (da *typewriter*, macchina da scrivere). *Type* viene dal greco *týpos*, «impronta, colpo», *script* dal latino *scriptum*, «scritto».
- **Cosa indica:** il file prodotto dal comando `script`. Se non indichi un nome, si chiama proprio `typescript`.
- **Incontrato:** 27/11/2026, preparazione del log della sessione · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

## U

**uname**

- **Nome:** *Unix name*.
- **Cosa indica:** stampa informazioni sul kernel: `-s` il nome (`Linux`), `-r` il **rilascio**, cioè la versione (`5.14.0-…el9…`), `-v` la build (data di compilazione, non la versione), `-n` il nome della macchina. Manuale: `man uname`.
- **Incontrato:** 07/12/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 1 · [resoconto](../resoconti-chat/2026-12-07-lab-scripting-01.md).

**util-linux**

- **Nome:** *utilities for Linux*, «strumenti di utilità per Linux». *Utility* viene dal latino *utilitas*, «utilità», da *uti*, «usare».
- **Cosa indica:** il pacchetto con molti comandi di base del sistema, come `script`, `mount`, `lsblk`, `fdisk` e `su`. Su Rocky è sempre installato.
- **Incontrato:** 27/11/2026, preparazione del log della sessione · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

## V

**variabile**

- **Nome:** dal latino *variabilis*, «che può cambiare».
- **Cosa indica:** un nome a cui la shell associa un valore, che è sempre una stringa di testo. Si legge con `$NOME`.
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md) · [Capitolo 03](03-shell-strumenti-essenziali.md).

**variabile d'ambiente** e **variabile di shell**

- **Cosa indica:** una *variabile di shell* vive solo nella memoria di bash (`x=5`): bash la espande, ma i processi lanciati non la vedono (`printenv x` non stampa niente). Una *variabile d'ambiente* ha l'attributo *export*: bash la copia nell'ambiente di ogni comando lanciato (es. `HOME`, ricevuta già esportata al login).
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

**variabile non impostata** (*unset*)

- **Nome:** inglese *unset*, «non impostata».
- **Cosa indica:** una variabile che non è mai stata creata (o è stata cancellata con `unset`). Se la espandi, bash la sostituisce con una **stringa vuota**, senza errori né avvisi: `echo "[ciao $nomeX]"` stampa `[ciao ]`. Un errore di battitura in un nome passa quindi inosservato.
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

**virgolette doppie** `"…"`

- **Cosa indica:** raggruppano il testo in una sola parola e conservano gli spazi, ma lasciano attivi `$` (e quindi le espansioni) e `\`.
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md) · [Capitolo 03](03-shell-strumenti-essenziali.md).

**virgolette singole** `'…'`

- **Cosa indica:** raggruppano il testo in una sola parola e rendono **tutto** letterale: dentro, nessun carattere è speciale, nemmeno `$`.
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md) · [Capitolo 03](03-shell-strumenti-essenziali.md).

## W

**word splitting** (divisione in parole del risultato)

- **Nome:** *word*, «parola»; *splitting*, «divisione, spaccatura».
- **Cosa indica:** il passo in cui bash spezza in più parole il risultato di un'espansione (`$var`, `$( )`, `$@`…) fatta **fuori dalle virgolette**, a ogni carattere di `IFS`. Avviene dopo le espansioni e prima della rimozione delle virgolette. Il testo fra virgolette doppie non viene diviso: per questo `"$var"` e `"$@"` proteggono gli spazi. Manuale: `man bash`, *Word Splitting*.
- **Incontrato:** 09/12/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 2 · [resoconto](../resoconti-chat/2026-12-07-lab-scripting-01.md).

**whoami**

- **Nome:** *who am I?*, «chi sono io?».
- **Cosa indica:** stampa il nome dell'utente con cui gira il processo (l'utente *effettivo*). Equivale a `id -un`. Manuale: `man whoami`.
- **Incontrato:** 07/12/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 1 · [resoconto](../resoconti-chat/2026-12-07-lab-scripting-01.md).

**wc**

- **Nome:** *word count*, «conteggio delle parole»; *count* dal latino *computare*, «calcolare».
- **Cosa indica:** conta righe (`-l`, cioè i `\n`), parole (`-w`) e byte (`-c`; senza opzioni stampa tutti e tre, in quest'ordine, da *character*, greco *charaktḗr*, «segno inciso»: nome di quando un carattere era sempre un byte; per i caratteri veri c'è `-m`).
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md) · [Capitolo 03](03-shell-strumenti-essenziali.md).

## X

**xargs**

- **Nome:** *execute with arguments*.
- **Cosa indica:** legge lo standard input, lo divide in parole (spazi e a capo) e lancia un comando con quelle parole come argomenti; senza comando usa `echo`. Per questo `… | xargs` toglie gli spazi in testa. Interpreta virgolette e barre rovesciate. Manuale: `man xargs`.
- **Incontrato:** 07/12/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 1 · [resoconto](../resoconti-chat/2026-12-07-lab-scripting-01.md).

## Simboli

**`$`** (dollaro)

- **Cosa indica:** davanti al nome di una variabile chiede a bash il suo valore (`$HOME` diventa `/home/dnasso`). È speciale fuori dalle virgolette e dentro le doppie, non dentro le singole.
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

**`$*`** e **`$@`**

- **Nome:** `*` è il carattere che nella shell significa «tutto»; `@` (*at*) è solo un simbolo diverso per la seconda variante.
- **Cosa indica:** tutti i parametri posizionali, da `$1` in poi. Fra virgolette: `"$*"` è **una** parola (parametri uniti dal primo carattere di `IFS`), `"$@"` è **una parola per parametro** (`"$1" "$2" …`). Senza virgolette sono uguali e subiscono il word splitting. Per passare gli argomenti a un altro comando: `"$@"`. Manuale: `man bash`, *Special Parameters*.
- **Incontrato:** 09/12/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 2 · [resoconto](../resoconti-chat/2026-12-07-lab-scripting-01.md).

**`&&`** e **`||`**

- **Nome:** *AND list* e *OR list*, «lista E» e «lista O», dagli operatori logici del linguaggio C.
- **Cosa indica:** `A && B` lancia `B` solo se `A` è uscito con 0; `A || B` solo se `A` è uscito con un valore diverso da 0. Il codice della lista è quello dell'ultimo comando eseguito. `true && echo A; false || echo D` stampa `A` e `D`. Manuale: `man bash`, *Lists*.
- **Incontrato:** 09/12/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 3 · [resoconto](../resoconti-chat/2026-12-07-lab-scripting-01.md).

**`;`** (punto e virgola)

- **Cosa indica:** separa due comandi sulla stessa riga. Bash esegue il primo, aspetta che finisca e poi passa al successivo, come se andassi a capo.
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

**`${…}`** (dollaro con graffe)

- **Cosa indica:** la forma completa dell'espansione di una variabile. Le graffe dicono a bash dove finisce il nome: `${nome}X` è il valore di `nome` seguito da `X`. Servono anche per i parametri posizionali oltre il 9 (`${10}`).
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

**`/etc/hostname`**

- **Cosa indica:** il file in cui il sistema conserva il nome della macchina (*hostname*: *host* dal latino *hospes*, «ospite, chi ospita»). Sulla VM contiene solo `\n`: il nome `localhost.localdomain` è quello predefinito usato quando il file è vuoto. Si gestisce con `hostnamectl` (argomento d'esame EX200).
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

**`$?`**

- **Cosa indica:** parametro speciale di bash (si legge soltanto, lo aggiorna bash): il codice di uscita dell'**ultimo** comando eseguito.
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

**`$0`**, **`$$`**, **`$#`**

- **Cosa indica:** parametri speciali. `$0`: il nome con cui è stato avviato il processo (shell o script) in cui lo scrivi, cioè il suo `argv[0]`. `$$`: il PID della shell. `$#`: quanti parametri posizionali ci sono (il `#` si legge *number*). Li espande la shell **prima** di lanciare il comando: `echo $0` stampa il nome della shell, non `echo`.
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

**`\`** (backslash, «barra rovesciata»)

- **Nome:** *back*, «all'indietro», più *slash*, «barra» (entrambe parole germaniche, nessuna radice latina).
- **Cosa indica:** il carattere di *escape* (inglese, «fuga»; probabilmente dal latino tardo *excappare*, «uscire dalla cappa», sfilarsi il mantello per sfuggire a chi ti trattiene): fa «sfuggire» il carattere successivo al suo significato speciale e lo rende un carattere normale. Con `echo \"ciao      mondo\"` le virgolette arrivano a `echo` come testo, non raggruppano più, e gli argomenti diventano due: `"ciao` e `mondo"`. Come **ultimo** carattere della riga unisce la riga alla successiva (prompt `> `). Fuori dalle virgolette `\n` è solo la lettera `n`.
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

**`!`** (punto esclamativo)

- **Cosa indica:** nella shell interattiva è un carattere speciale; per scriverlo come testo si usa `\!`. Il perché lo vedremo più avanti.
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

## Cronologia

- 2026-12-09: aggiunti bash -x, file (comando), PS4, redirezione ambigua; shellcheck completato.
- 2026-12-09: aggiunti basename, brace expansion, cp, ENOENT, espressione condizionale e `[[ ]]`, mkdir, prompt secondario, `&&` e `||`; `\` e codice di uscita completati.
- 2026-12-09: aggiunti IFS, set, word splitting, `$*` e `$@`; parametri posizionali completati.
- 2026-12-07: aggiunti apropos, awk, chmod, CPU logica/core/socket/thread, env, free, grep -i, hostname, KiB/MiB, less, locale, lscpu, nproc, printf, sezioni del manuale, shebang, shellcheck, tail, uname, whoami, xargs.
- 2026-12-07: aggiunti execve(), fork(), ps; exec completato con l'esperimento dei PID.
- 2026-12-03: aggiunti backtick, date, sostituzione di comando, stringa, subshell.
- 2026-11-30: aggiunti df, file aperto, O_TRUNC, radix, /dev/null, devtmpfs, dispositivo a blocchi/caratteri, ASCII, bit/byte, NUL; append aggiornato.
- 2026-11-27: aggiunti offset, ottale; formato di `od`; opzioni di `wc`.
- 2026-11-27: aggiunti a capo, od, /etc/hostname, wc.
- 2026-11-27: aggiunti cartella di lavoro, padre/figlio, POSIX, pwd, type.
- 2026-11-27: aggiunti append, array, bash -c, exec, PID, true/false, `$0` `$$` `$#`; argv[0] come convenzione.
- 2026-11-27: aggiunti codice di uscita e `$?`.
- 2026-11-27: aggiunti attributo, builtin, export, PAM, pipe, processo, variabile di shell/d'ambiente.
- 2026-11-27: aggiunti ambiente e printenv; etimologie più profonde (latino, greco) dove attestate.
- 2026-11-27: aggiunto alias; ordine di ricerca dei comandi; assegnamento senza spazi.
- 2026-11-27: aggiunti assegnamento, identificatore, parametri posizionali, variabile non impostata, `;`, `${…}`.
- 2026-11-27: aggiunti a ogni voce i link ai file in cui compare il termine (per Obsidian).
- 2026-11-27: creato il glossario con i termini della lezione 01 (problema 0) e del log della sessione con `script`.
