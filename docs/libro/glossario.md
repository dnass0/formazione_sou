# Glossario

Tutti i termini incontrati nelle sessioni: le parole di cui abbiamo visto l'origine e i nomi tecnici dei meccanismi (per esempio *parameter expansion*).
Si aggiorna a ogni sessione. I termini sono in ordine alfabetico; i simboli stanno in fondo.

Ogni voce ha queste parti:

- **Nome:** cosa significa la parola e da dove viene (sigle sciolte), risalendo al latino o al greco quando l'origine è attestata. Se la parola è germanica (senza radice latina o greca) o l'origine è incerta, lo dice.
- **Cosa indica:** la cosa concreta e cosa fa.
- **Manuale:** dove se ne parla nella documentazione della VM: pagina, sezione › sottosezione e riga. Le righe valgono aprendo la pagina con `MANWIDTH=80` (es. `MANWIDTH=80 man bash`): con un'altra larghezza del terminale cambiano. Dentro `man`, scrivi il numero seguito da `g` (es. `1658g`) per saltare alla riga, oppure cerca la parola indicata con `/`. Verificato sulla VM Rocky 9.8 del lab. Manca quando il termine non ha una pagina sul sistema.
- **Incontrato:** quando e dove l'abbiamo visto, con i link ai file in cui compare (lezioni, capitoli del libro, resoconti), per studiarlo nel suo contesto. Se il termine ricompare altrove, il link si aggiunge qui.

## A

**a capo** (*newline*, `\n`, LF)

- **Nome:** *newline*, «nuova riga»; LF = *Line Feed*, «avanzamento di riga», dalle telescriventi che facevano salire la carta di una riga. *Line* viene dal latino *linea*, in origine «filo di lino» (*linum*); *new* e *feed*, «alimentare», sono germaniche.
- **Cosa indica:** il byte numero 10 (esadecimale `0A`), scritto `\n`, che nei file di testo Linux chiude ogni riga. È un carattere vero, che occupa un byte e si conta: `/etc/hostname` che contiene solo `\n` dà `wc -c` = 1. `wc -l` conta proprio i `\n`.
- **Manuale:** `man 7 ascii` › *DESCRIPTION*, riga 28 (cerca `012`)
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

**alias**

- **Nome:** dal latino *alias*, «altrimenti, in altro modo»: un altro nome per la stessa cosa.
- **Cosa indica:** un nome breve che bash sostituisce con un comando più lungo (per esempio `ll` per `ls -l`; su Rocky `ls` è l'alias di `ls --color=auto`, definito in `/etc/profile.d/colorls.sh`). È il primo posto in cui bash cerca il nome di un comando: alias, parole chiave, funzioni, comandi interni, programmi nelle cartelle di `PATH`.
- **Manuale:** `man bash` › *ALIASES*, riga 2332
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

**allineamento** (delle partizioni)

- **Nome:** da *linea* (latino *linea*, «filo di lino»): mettere in linea. In inglese *alignment*, dal francese *aligner*, stessa radice.
- **Cosa indica:** una partizione è allineata quando inizia a un settore multiplo della dimensione del settore fisico (8 settori logici da 512 byte = 4096 byte): così ogni blocco del file system coincide con **un** pezzo fisico del disco. Se inizia al settore 1, ogni blocco sta a cavallo di due pezzi fisici: la lettura ne richiede due, la scrittura costringe il disco a leggere, modificare e riscrivere entrambi (*read-modify-write*). Per questo le partizioni iniziano al settore 2048 = 1 MiB, multiplo di tutte le dimensioni interne in uso.
- **Manuale:** `man 8 fdisk` › *DESCRIPTION*, riga 23 (cerca `alignment offset`)
- **Incontrato:** 25/11/2026, perché `sda1` inizia al settore 2048 · [resoconto 25/11](../resoconti-chat/2026-11-25-partizioni.md) · [Capitolo 14](14-storage-dischi-partizioni-lvm.md)

**alternative (Debian, *alternatives*)**

- **Nome:** dal latino *alternus*, «che si alterna», da *alter*, «l'altro (di due)». È il sistema di Debian (e anche di Rocky) per scegliere quale programma risponde a un nome di comando quando più pacchetti lo forniscono.
- **Cosa indica:** catena di link simbolici `/usr/bin/nc -> /etc/alternatives/nc -> /usr/bin/nc.traditional`, gestita da `update-alternatives`. I link non appartengono a nessun pacchetto: `dpkg -S` va fatto sul file finale.
- **Manuale:** `man update-alternatives` › *DESCRIPTION*, riga 29
- **Incontrato:** 10/12/2026, Step 5 delle esercitazioni · [resoconto](../resoconti-chat/2026-12-10-esercitazioni-step5.md) · [Capitolo 16](16-fondamenti-networking.md)

**ambiente** (*environment*)

- **Nome:** dall'inglese *environment*, dal francese antico *environner*, «circondare», da *environ*, «intorno» (*en* + *viron*, «giro», da *virer*, «girare»; l'origine latina di *virer* è incerta). È ciò che circonda un programma quando parte.
- **Cosa indica:** la lista di stringhe `NOME=valore` che il kernel consegna a ogni processo all'avvio, insieme ad `argv`. Il programma può leggerla (per esempio `HOME`). Con `x=5 comando` bash mette `x=5` nell'ambiente di quel solo comando, per quella sola volta; nella shell `x` non viene creata. Per questo `x=5 echo "[$x]"` stampa `[]`: `"[$x]"` viene espanso dalla shell, dove `x` non esiste.
- **Manuale:** `man bash` › *ENVIRONMENT*, riga 2791
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

**àncora** (`^`, `$`)

- **Nome:** dal latino *ancora*, a sua volta dal greco *ánkyra*: come l'àncora tiene ferma la nave in un punto, l'àncora tiene ferma la ricerca in una posizione.
- **Cosa indica:** nelle espressioni regolari, un simbolo che non corrisponde a un carattere ma a una **posizione**: `^` l'inizio della riga, `$` la fine. `grep '^root'` trova le righe che iniziano con `root`, `grep 'bash$'` quelle che finiscono con `bash`, `^…$` la riga intera. Lavorano sui caratteri, non sulle parole: `root$` trova anche `chroot`, `bash$` anche `rbash`. Fra apici singoli, perché la shell non tocchi il `$`.
- **Manuale:** `man 7 regex` › *DESCRIPTION*, riga 41 (cerca `beginning of a line`)
- **Incontrato:** 16/11/2026, test d'ingresso, domanda 4 · [test d'ingresso](../test/2026-11-16-test-ingresso-settimana-6.md) · [resoconto 16/11, piano](../resoconti-chat/2026-11-16-organizzazione-piano.md) · [Capitolo 03](03-shell-strumenti-essenziali.md)

**append** (opzione `-a`)

- **Nome:** inglese, dal latino *appendere*, «appendere, attaccare a».
- **Cosa indica:** aggiungere in fondo a un file invece di sovrascriverlo. `script -f -q -a ~/lab.log` riprende la registrazione nello stesso log.
- **Manuale:** `man script` › *OPTIONS*, riga 38 (cerca `-a,`)
- **Incontrato:** 27/11/2026, ripresa del log dopo `exec` · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md). 30/11/2026: con `-a` il kernel scrive sempre alla fine *attuale* del file, per questo dopo il troncamento di `lab.log` `script` ha ripreso dal byte 0 · [resoconto](../resoconti-chat/2026-11-30-lab-scripting-01-2.md).

**apropos**

- **Nome:** dal francese *à propos*, «a proposito (di)», che viene dal latino *ad propositum*, «riguardo a ciò che è stato proposto» (*proponere*, «mettere davanti»).
- **Cosa indica:** cerca una parola nei **nomi e nelle descrizioni brevi** delle pagine `man` e stampa le pagine trovate con la loro sezione. Con più parole basta che ne compaia **una** (`-a` le richiede tutte). Non vede i builtin, che non hanno pagina `man`. Manuale: `man apropos`.
- **Manuale:** `man apropos` › *DESCRIZIONE*, riga 10
- **Incontrato:** 07/12/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 1 · [resoconto](../resoconti-chat/2026-12-07-lab-scripting-01.md) · 16/11/2026, test d'ingresso, domanda 8 · [test d'ingresso](../test/2026-11-16-test-ingresso-settimana-6.md) · [resoconto 16/11](../resoconti-chat/2026-11-16-test-ingresso-2.md) · [Capitolo 03](03-shell-strumenti-essenziali.md) · 25/11/2026, come cercare con `apropos` · [resoconto 25/11](../resoconti-chat/2026-11-25-partizioni.md)

**argomento** (*argument*)

- **Nome:** dal latino *argumentum*, «ciò che chiarisce». In matematica è il valore dato a una funzione.
- **Cosa indica:** ognuna delle parole che seguono il nome del comando sulla riga, dopo che bash l'ha divisa. Il comando riceve gli argomenti già separati, in una lista.
- **Manuale:** `man bash` › *ARGUMENTS*, riga 122
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

**argv** (*argument vector*)

- **Nome:** «vettore degli argomenti». Viene dal linguaggio C, in cui sono scritti bash e quasi tutti i comandi: il programma principale riceve `argc` (*argument count*, quanti sono) e `argv` (la lista).
- **Cosa indica:** la lista di stringhe che il kernel consegna al programma lanciato. `argv[0]` è il nome del comando, `argv[1]` il primo argomento, e così via. Per `echo ciao mondo` è `["echo", "ciao", "mondo"]`. In bash: `$0` = `argv[0]`, `$1` = `argv[1]`…, `$#` = `argc - 1`. `argv[0]` è una **convenzione**: lo sceglie chi lancia il programma (al login la shell riceve `-bash`; con `bash -c 'echo "$0"' echo` la nuova shell si chiama `echo`).
- **Manuale:** `man 2 execve` › *SYNOPSIS*, riga 12 (cerca `int`)
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

**array**

- **Nome:** inglese, «schieramento, fila ordinata», dal francese antico *areer*, «mettere in ordine» (dal latino volgare *arredare*; l'origine più antica è incerta).
- **Cosa indica:** una lista di elementi numerati a partire da **0**. `argv[0]` è l'elemento in posizione 0.
- **Manuale:** `man bash` › *PARAMETERS* › *Arrays*, riga 1422
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

**array associativo** (*associative array*)

- **Nome:** *associative* = «associativo»: ogni valore è associato a un nome. Dal latino *associare*, *ad* + *socius*, «compagno».
- **Cosa indica:** una tabella in cui ogni valore si ritrova con una **chiave** testuale invece che con una posizione numerata. Si crea con `declare -A nome`, si riempie con `nome[chiave]=valore`, si legge con `${nome[chiave]}`. Bash lo conserva come tabella hash, quindi **l'ordine delle chiavi non è garantito**.
- **Manuale:** `man bash` › *PARAMETERS* › *Arrays*, riga 1439 (cerca `Associative`) · `man bash` › *SHELL BUILTIN COMMANDS*, riga 4661 (cerca `declare`)
- **Incontrato:** 16/12/2026, Step 8, script 6 · [resoconto](../resoconti-chat/2026-12-16-step8-scmirroring.md)

**ASCII**

- **Nome:** sigla di *American Standard Code for Information Interchange*, «codice standard americano per lo scambio di informazioni» (1963). *Code* dal latino *codex*, «tavoletta, libro»; *information* dal latino *informare*, «dare forma».
- **Cosa indica:** la tabella che associa i numeri da 0 a 127 a caratteri: `a` = 97, la cifra `0` = 48, `\n` = 10, NUL = 0. Un file contiene solo numeri; il «carattere» è l'interpretazione secondo questa tabella. Documentazione locale: `man ascii` (sezione 7), colonne `Dec` e `Char`.
- **Manuale:** `man 7 ascii` › *DESCRIPTION*, riga 6
- **Incontrato:** 30/11/2026, `echo a0 | od -c -t u1` → 97 48 10 · [resoconto](../resoconti-chat/2026-11-30-lab-scripting-01-2.md).

**assegnamento** (*assignment*)

- **Nome:** dal latino *assignare*, «attribuire, segnare a qualcuno».
- **Cosa indica:** l'istruzione che dà un valore a una variabile: `nome=mario`. Se la variabile non esiste la crea. Bash la riconosce solo se **una sola parola** ha la forma `nome=valore`, senza spazi intorno all'`=`: con `nome = mario` le parole sono tre, `nome` viene preso per un comando e si ottiene `bash: nome: comando non trovato`.
- **Manuale:** `man bash` › *PARAMETERS*, riga 672
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

**attributo** (di una variabile)

- **Nome:** dal latino *attribuere*, «assegnare a qualcuno».
- **Cosa indica:** una proprietà che bash associa a una variabile, oltre al valore. Per esempio l'attributo *export* (la variabile va nell'ambiente dei processi lanciati) o *readonly* (non si può modificare).
- **Manuale:** `man bash` › *SHELL BUILTIN COMMANDS*, riga 4661 (cerca `declare`)
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

**authorized_keys** (`~/.ssh/authorized_keys`)

- **Nome:** «chiavi autorizzate»: *authorize* dal latino *auctor*, «garante», da *augere*, «accrescere»; *key* è germanica.
- **Cosa indica:** file nella home dell'utente **sul server**: una chiave pubblica per riga, quelle ammesse a entrare come quell'utente. `ssh-copy-id` ci aggiunge la chiave in fondo. `sshd` lo ignora se la home, `~/.ssh` o il file sono scrivibili da altri (`StrictModes`).
- **Manuale:** `man ssh` › *AUTHENTICATION*, riga 517 (cerca `authorized_keys lists`)
- **Incontrato:** 14/12/2026, Step 6 delle esercitazioni · [resoconto 14/12](../resoconti-chat/2026-12-14-esercitazioni-step6-7.md) · [Capitolo 26](26-ssh.md)

**awk**

- **Nome:** iniziali degli autori: Alfred **A**ho, Peter **W**einberger, Brian **K**ernighan (Bell Labs, 1977).
- **Cosa indica:** linguaggio per elaborare testo: legge una riga (*record*) alla volta, la divide in campi `$1`, `$2`… (separati da spazi e tab, più spazi contano come uno; `$0` è la riga intera) ed esegue il programma `condizione { azione }`. `NR` (*Number of Record*) è il numero della riga corrente, da 1. Esempio: `awk 'NR == 2 { print $4 }'`. Il programma va tra apici singoli perché bash non espanda `$2`. Manuale: `man awk`.
- **Manuale:** `man awk` › *AWK PROGRAM EXECUTION* › *Built-in Variables*, riga 525 (cerca `NR`)
- **Incontrato:** 07/12/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 1 · [resoconto](../resoconti-chat/2026-12-07-lab-scripting-01.md) · 19/11/2026, esercizio bonus ed esercizi su `/etc/passwd` · [resoconto 19/11](../resoconti-chat/2026-11-19-lezione-file-system.md) · [Capitolo 03](03-shell-strumenti-essenziali.md) · 17/12/2026, `NR`, `NF`, `RS` contro `FS` · [resoconto 17/12](../resoconti-chat/2026-12-17-ripasso.md)

## B

**background** (`&`)

- **Nome:** inglese, «sfondo» (germanica): il comando gira «dietro», mentre la shell va avanti.
- **Cosa indica:** un comando terminato da `&` viene lanciato in una subshell e bash **non aspetta** che finisca: passa subito alla riga successiva. Il PID del processo lanciato finisce in `$!`. Il contrario è *foreground*, «primo piano».
- **Manuale:** `man bash` › *SHELL GRAMMAR* › *Lists*, riga 311 (cerca `If`)
- **Incontrato:** 16/12/2026, Step 8, script 7 · [resoconto](../resoconti-chat/2026-12-16-step8-scmirroring.md)

**backtick** (`` `…` ``)

- **Nome:** inglese, «spunta all'indietro»: l'accento grave, inclinato al contrario dell'apice (*back* e *tick* sono germaniche). Sulla tastiera italiana del Mac: ⌥ + 9.
- **Cosa indica:** la forma antica (Bourne shell) della sostituzione di comando: `` `date +%Y` `` equivale a `$(date +%Y)`. **Non** è una virgoletta e non blocca le espansioni come l'apice singolo `'`. Oggi si preferisce `$( … )`: più leggibile e annidabile.
- **Manuale:** `man bash` › *EXPANSION* › *Command Substitution*, riga 1903 (cerca `When`)
- **Incontrato:** 03/12/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0, riga 14 · [resoconto](../resoconti-chat/2026-12-03-lab-scripting-01.md).

**basename**

- **Nome:** *base name*, «nome di base»: il nome del file senza le cartelle davanti. *Base* dal greco *básis*, «passo, ciò su cui si poggia», attraverso il latino *basis*; *name* è germanica.
- **Cosa indica:** stampa l'ultimo pezzo di un percorso: `basename "dati/conf di prova.ini"` → `conf di prova.ini`. Accetta un percorso e, facoltativo, un suffisso da togliere; con più argomenti risponde «operando in più». Il percorso va fra virgolette se può contenere spazi. Manuale: `man basename`.
- **Manuale:** `man basename` › *DESCRIPTION*, riga 10
- **Incontrato:** 07/12/2026 (alternativa ad `awk` nel problema 2), 09/12/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 3 · [resoconto](../resoconti-chat/2026-12-07-lab-scripting-01.md).

**bash**

- **Nome:** *Bourne-Again SHell*. È un gioco di parole fra *born again*, «rinato», e il nome di Stephen Bourne, che nel 1979 ai Bell Labs scrisse la shell `sh`. Bash l'ha scritta Brian Fox per il progetto GNU nel 1989.
- **Cosa indica:** la shell predefinita su Rocky Linux, cioè il programma che legge le righe che scrivi, le divide in parole, applica le espansioni e lancia i comandi.
- **Manuale:** `man bash` › *DESCRIPTION*, riga 12
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md) · [Capitolo 03](03-shell-strumenti-essenziali.md).

**bash -c**

- **Nome:** `-c` sta per *command*, dal latino *commendare*, «affidare».
- **Cosa indica:** `bash -c 'STRINGA' [nome [arg…]]` avvia una nuova bash che esegue la stringa e termina. Se dopo la stringa ci sono parole, la prima diventa `$0` della nuova shell, le altre `$1`, `$2`… Le virgolette singole servono perché sia la nuova shell, non quella esterna, a espandere `$0`. Manuale: `man bash`, OPTIONS.
- **Manuale:** `man bash` › *OPTIONS*, riga 27 (cerca `-c`)
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

**bash -x** (traccia)

- **Nome:** `-x` = *xtrace*, «traccia dell'esecuzione». *Trace* dal francese antico *tracier*, dal latino *tractus*, «linea tirata» (*trahere*, «tirare»).
- **Cosa indica:** esegue lo script stampando su stderr ogni comando dopo le espansioni, preceduto da `PS4` (`+ `); il `+` si ripete per ogni livello di annidamento (`++` = subshell di `$( )`). Dentro uno script: `set -x`. Manuale: `man bash`, `set` e `PS4`.
- **Manuale:** `man bash` › *SHELL BUILTIN COMMANDS*, riga 5510 (cerca `-x`)
- **Incontrato:** 09/12/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 4 · [resoconto](../resoconti-chat/2026-12-07-lab-scripting-01.md).

**BIOS**

- **Nome:** sigla di *Basic Input/Output System*, «sistema di base per l'ingresso e l'uscita». *Basic* dal greco *básis* (vedi *basename*); *input* e *output* sono germaniche; *system* dal greco *sýstēma*. Il nome viene dal sistema operativo CP/M di Gary Kildall (anni '70) ed è passato ai PC IBM.
- **Cosa indica:** il firmware storico dei PC: all'accensione inizializza l'hardware e avvia il sistema leggendo il codice di avvio dal **settore 0** del disco (l'MBR). È il modo di avvio della VM Debian delle esercitazioni (avvio BIOS, tabella MBR). Il suo successore è UEFI. Sui sistemi BIOS lo spazio libero prima del primo MiB ospita una parte del boot loader.
- **Incontrato:** 01/12/2026, installazione della VM Debian · [resoconto 01/12](../resoconti-chat/2026-12-01-esercitazioni-step5-7.md) · [Capitolo 14](14-storage-dischi-partizioni-lvm.md)

**bit / byte**

- **Nome:** *bit* = *binary digit*, «cifra binaria»: *binary* dal latino *binarius*, «a due a due»; *digit* dal latino *digitus*, «dito» (si contava sulle dita). *Byte* è una parola inventata in IBM (1956), deformazione voluta di *bite*, «morso» (germanica), per non confonderla con *bit*.
- **Cosa indica:** un bit vale 0 o 1. Un byte sono 8 bit: può assumere 256 valori, da 0 a 255. Ogni byte di un file è sempre un numero in questo intervallo.
- **Incontrato:** 30/11/2026, `head -c 5 /dev/zero | od -c` · [resoconto](../resoconti-chat/2026-11-30-lab-scripting-01-2.md).

**bitmap**

- **Nome:** *bit* (vedi *bit / byte*) + *map*, «mappa», dal latino *mappa*, «tovagliolo, drappo»: le carte geografiche medievali si disegnavano su teli (*mappa mundi*).
- **Cosa indica:** una sequenza di bit, uno per ogni blocco (o per ogni inode) del file system: `1` = occupato, `0` = libero. È il registro con cui ext4 sa cosa è libero; XFS usa invece alberi B+, ma il principio è lo stesso. Cancellare un file da 1 GB è quasi istantaneo perché cambiano solo pochi bit di questo registro: i byte del contenuto restano sul disco. `df` legge proprio questi contatori.
- **Incontrato:** 16/11/2026, test d'ingresso, domanda 5 (spazio liberato) · [resoconto 16/11](../resoconti-chat/2026-11-16-test-ingresso-2.md) · [Capitolo 04](04-file-system-inode-link.md)

**blocco** (del file system)

- **Nome:** dal francese *bloc*, di origine germanica (medio olandese *blok*, «tronco»). In inglese *block*.
- **Cosa indica:** l'unità in cui il file system divide lo spazio della partizione: «cassetti» numerati della stessa dimensione, di solito **4 KiB**. Un file occupa sempre blocchi interi (vedi *frammentazione interna*) e l'inode ne tiene l'elenco. Non è il **settore**, che è l'unità del disco (512 byte): un blocco da 4 KiB sono 8 settori. Attenzione: il campo `Blocchi:` di `stat` conta unità da 512 byte, quindi un blocco da 4 KiB vale 8.
- **Manuale:** `man 1 stat` › *DESCRIPTION*, riga 53 (cerca `%b`)
- **Incontrato:** 16/11/2026, test d'ingresso · [resoconto 16/11](../resoconti-chat/2026-11-16-test-ingresso-2.md) · 17/11 · [resoconto 17/11](../resoconti-chat/2026-11-17-esercizi-cap04.md) · 18/11 (`Blocchi:` di `stat`) · [resoconto 18/11](../resoconti-chat/2026-11-18-file-system-directory.md) · 03/12 (blocchi, non settori) · [resoconto 03/12, ripasso](../resoconti-chat/2026-12-03-ripasso-admin-guide.md) · [Capitolo 04](04-file-system-inode-link.md)

**box** (Vagrant)

- **Nome:** inglese, «scatola», dal latino *buxus*, «bosso», il legno con cui si facevano piccoli contenitori; a sua volta dal greco *pýxos*.
- **Cosa indica:** il disco di una macchina già installata, impacchettato e scaricato una volta in `~/.vagrant.d/boxes`; è lo stampo da cui Vagrant crea le macchine, ognuna con una copia del disco. Nome `organizzazione/nome`.
- **Manuale:** non c'è una pagina `man`: `vagrant box -h` e developer.hashicorp.com/vagrant/docs/boxes
- **Incontrato:** 17/12/2026, [Lezione 01 di track1Vagrant](../../studio/lezioni/track1Vagrant/01-vagrant.md), problema 0 · [resoconto](../resoconti-chat/2026-12-17-ripasso.md) · [Capitolo 34](34-vagrant-docker.md)

**brace expansion** (espansione delle graffe)

- **Nome:** *brace*, «graffa», dal francese antico *brace*, «le due braccia», dal latino *bracchia* (a sua volta dal greco *brachíōn*): la graffa abbraccia il testo. *Expansion* dal latino *expandere*, «distendere».
- **Cosa indica:** le graffe generano più parole solo se contengono una virgola o `..`: `file{1,2}` → `file1 file2`, `{1..3}` → `1 2 3`. Altrimenti restano testo: `{nome}` senza `$` arriva al comando tale e quale. Manuale: `man bash`, *Brace Expansion*.
- **Manuale:** `man bash` › *EXPANSION* › *Brace Expansion*, riga 1551
- **Incontrato:** 09/12/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 3 · [resoconto](../resoconti-chat/2026-12-07-lab-scripting-01.md).

**builtin** (comando interno)

- **Nome:** inglese *built in*, «costruito dentro» (parole germaniche).
- **Cosa indica:** un comando che fa parte del programma bash stesso, senza un file su disco (es. `echo`, `cd`, `export`, `help`). Non ha una pagina `man` propria, quindi `apropos` non lo trova: si documenta con `help NOME` e in `man bash`, sezione SHELL BUILTIN COMMANDS. `help -d '*'` dà una riga di descrizione per ogni builtin; il modello di `help` si confronta con il **nome**, non con la descrizione, quindi per cercare nelle descrizioni si filtra con `grep`.
- **Manuale:** `man bash` › *SHELL BUILTIN COMMANDS*, riga 4281
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

## C

**cartella di lavoro** (*working directory*, *cwd*)

- **Nome:** *current working directory*, «cartella di lavoro corrente»; *current* dal latino *currere*, «correre» (ciò che sta scorrendo ora); *working* è germanica; *directory* dal latino *dirigere*, «dirigere, ordinare».
- **Cosa indica:** la cartella da cui partono i percorsi relativi. È una proprietà di **ogni processo**, conservata dal kernel; il figlio ne riceve una copia alla nascita. Per questo `cd` deve essere un builtin: `/usr/bin/cd /tmp` cambia la cartella del processo figlio, che poi termina, e la shell resta dov'era. `/usr/bin/cd` esiste solo perché POSIX lo richiede.
- **Manuale:** `man bash` › *PARAMETERS* › *Shell Variables*, riga 1035 (cerca `PWD`)
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md) · 17/11/2026, `/proc/$$/cwd` · [resoconto 17/11](../resoconti-chat/2026-11-17-esercizi-cap04.md) · [Capitolo 03](03-shell-strumenti-essenziali.md)

**CGI** (*Common Gateway Interface*)

- **Nome:** «interfaccia comune di passaggio». *Common* dal latino *communis*; *interface* da *inter* + *facies*, «faccia»; *gateway* è germanica.
- **Cosa indica:** il modo in cui un server web esegue un programma a ogni richiesta e spedisce al browser ciò che stampa.
- **Manuale:** non c'è una pagina `man` dedicata; un esempio è `man gitweb`
- **Incontrato:** 28/12/2026, [Lezione 02 di track1Vagrant](../../studio/lezioni/track1Vagrant/02-devops-everywhere.md), problema 1 · [resoconto](../resoconti-chat/2026-12-28-ripasso-lab-vagrant.md) · [Capitolo 34](34-vagrant-docker.md)

**chage**

- **Nome:** *change age*, «cambia l'età» (della password). *Change* dal latino tardo *cambiare*; *age* dal francese antico *aage*, dal latino *aetas*, «età».
- **Cosa indica:** modifica i campi di scadenza della riga di un utente in `/etc/shadow`: `-d` ultimo cambio (campo 3), `-M` età massima (5), `-W` preavviso (6), `-l` elenca le regole in forma leggibile. Trappola: `chage -d 5 utente` non imposta 5 giorni di preavviso, ma sposta l'ultimo cambio al 6 gennaio 1970, e la password risulta scaduta.
- **Manuale:** `man 1 chage` › *DESCRIZIONE*, riga 10
- **Incontrato:** 14/12/2026, Step 6 delle esercitazioni · [resoconto 14/12](../resoconti-chat/2026-12-14-esercitazioni-step6-7.md) · [Capitolo 08](08-utenti-gruppi-password.md) · compare anche in: [Lezione 06 di adminLinux](../../studio/lezioni/adminLinux/06-utenti-gruppi.md)

**chgrp**

- **Nome:** *change group*, «cambia gruppo». *Change* dal latino tardo *cambiare*; *group* dall'italiano *gruppo*, di origine germanica.
- **Cosa indica:** cambia il gruppo di un file. Il proprietario può farlo solo verso un gruppo di cui fa parte (altrimenti `Operazione non permessa`); root verso qualunque gruppo.
- **Manuale:** `man chgrp` › *DESCRIPTION*, riga 10
- **Incontrato:** 14/12/2026, Step 7 (`foo.log` nel gruppo `foobar`) · [resoconto 14/12](../resoconti-chat/2026-12-14-esercitazioni-step6-7.md) · [Capitolo 05](05-permessi.md)

**chiamata di sistema** (*system call*)

- **Nome:** *system* dal greco *sýstēma*, «insieme di parti composte»; *call*, «chiamata», è germanica. Si chiama il kernel come si chiama un servizio.
- **Cosa indica:** la richiesta che un programma fa al kernel per un servizio che non può fare da solo: aprire un file (`open`), leggerlo (`read`), creare un processo (`fork`), lanciare un programma (`execve`), togliere un nome (`unlink`). Un programma in esecuzione non tocca mai direttamente dischi, rete o altri processi: passa sempre da qui. Le chiamate di sistema sono documentate nella **sezione 2** del manuale (`man 2 open`).
- **Manuale:** `man 2 syscalls` › *DESCRIPTION*, riga 10 (cerca `fundamental interface`) · `man 2 intro` › *DESCRIPTION*, riga 7 (cerca `system calls`)
- **Incontrato:** 16/11/2026, test d'ingresso · [resoconto 16/11](../resoconti-chat/2026-11-16-test-ingresso-2.md) · [Capitolo 03](03-shell-strumenti-essenziali.md) · [Capitolo 04](04-file-system-inode-link.md) · [Capitolo 09](09-scripting-bash.md) · compare anche in: [Lezione 12 di scripting](../../studio/lezioni/scripting/12-processi-pipe-subshell.md)

**chiavi di un array** (`${!nome[@]}`, `${!nome[*]}`)

- **Nome:** *key* = «chiave» (germanica); nel manuale anche *indices*, «indici», dal latino *index*, «che indica».
- **Cosa indica:** con `!` subito dopo la graffa, l'espansione dà le **chiavi** (o gli indici) dell'array invece dei valori.
- **Manuale:** `man bash` › *EXPANSION* › *Parameter Expansion*, riga 1754 (cerca `List`)
- **Incontrato:** 16/12/2026, Step 8, script 6 · [resoconto](../resoconti-chat/2026-12-16-step8-scmirroring.md)

**chmod**

- **Nome:** *change mode*, «cambia modo»: il *mode* è l'insieme dei permessi del file. *Change* dal latino tardo *cambiare*, «scambiare» (di origine celtica); *mode* dal latino *modus*, «misura, maniera».
- **Cosa indica:** cambia i permessi. `chmod +x file` aggiunge l'esecuzione; senza `u`/`g`/`o` vale per tutti (meno quanto toglie la `umask`). Uno script lanciato come `./script` deve avere `x`, perché `execve()` lo controlla. Manuale: `man chmod`.
- **Manuale:** `man chmod` › *DESCRIPTION*, riga 11
- **Incontrato:** 07/12/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 1 · [resoconto](../resoconti-chat/2026-12-07-lab-scripting-01.md).

**chown**

- **Nome:** *change owner*, «cambia proprietario». *Change* dal latino tardo *cambiare*; *owner* è germanica.
- **Cosa indica:** cambia il proprietario di un file (e il gruppo, con `utente:gruppo`). Regalare un file a un altro utente può farlo solo root.
- **Manuale:** `man chown` › *DESCRIPTION*, riga 10
- **Incontrato:** 16/12/2026 · [Capitolo 05](05-permessi.md)

**cifratura** (*crittografia*)

- **Nome:** *cifra* dall'arabo *ṣifr*, «vuoto, zero», attraverso il latino medievale *cifra*: le cifre erano i segni dei numeri, poi i segni di un codice segreto. *Crittografia* dal greco *kryptós*, «nascosto», + *gráphein*, «scrivere».
- **Cosa indica:** trasformare i dati in modo che siano **illeggibili** senza una **chiave**, e **reversibile** per chi la possiede. Non riduce la dimensione (la compressione sì, ma non protegge niente) e non è un **hash**, che è a senso unico: `/etc/shadow` contiene hash, non password cifrate. SSH cifra la connessione.
- **Incontrato:** 16/11/2026, test d'ingresso, domande 7 e 8 · [test d'ingresso](../test/2026-11-16-test-ingresso-settimana-6.md) · [resoconto 16/11](../resoconti-chat/2026-11-16-test-ingresso-2.md) · [Capitolo 03](03-shell-strumenti-essenziali.md) · [Capitolo 08](08-utenti-gruppi-password.md) · [Capitolo 26](26-ssh.md)

**codice di uscita** (*exit status*)

- **Nome:** *exit* dal latino *exitus*, «uscita», da *exire*, «andare fuori»; *status* dal latino *status*, «condizione, modo di stare».
- **Cosa indica:** il numero (0–255) che un processo restituisce al kernel quando termina; bash lo mette in `$?`. `0` = successo, diverso da 0 = problema; il significato dei singoli numeri lo decide chi ha scritto il comando ed è nella sua pagina `man` (sezione *Exit status*). Esempio: `ls` restituisce 1 per problemi minori (una sottodirectory illeggibile) e 2 per problemi seri (un argomento della riga di comando inaccessibile, come `ls /nessuno`). `cp` invece usa 1 per qualsiasi errore. Uno script senza `exit` esce con il codice del suo ultimo comando; 0 vuol dire «riuscito», non «ha fatto quello che volevi».
- **Manuale:** `man bash` › *EXIT STATUS*, riga 2821 · `man bash` › *EXIT STATUS*, riga 2834 (cerca `If`)
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

**comando**

- **Nome:** dal latino *mandare*, «affidare un incarico».
- **Cosa indica:** la prima parola della riga, cioè il programma (o la funzione interna di bash) a cui affidi il lavoro.
- **Manuale:** `man bash` › *SHELL GRAMMAR* › *Simple Commands*, riga 246
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md) · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

**commit** (Git)

- **Nome:** dal latino *committere*, «affidare, mettere insieme» (*cum* + *mittere*, «mandare»). In inglese «impegnarsi, consegnare»: si consegna una versione alla storia.
- **Cosa indica:** una fotografia del progetto salvata nel repository (`git commit -m "messaggio"`), con autore, data, messaggio e il riferimento al commit precedente (il genitore). Contiene ciò che era nella **staging area**, non tutto ciò che c'è nella cartella. Ogni commit ha un nome calcolato dal contenuto (un hash): cambiare un commit vecchio cambia il nome di tutti quelli che vengono dopo. Ciclo quotidiano: `git status`, `git add`, `git commit`, `git push`.
- **Manuale:** `man git-commit` › *DESCRIPTION*, riga 17
- **Incontrato:** 19/11/2026, creazione del repository · [resoconto 19/11](../resoconti-chat/2026-11-19-lezione-file-system.md) · 17/12/2026 · [resoconto 17/12, gitPractice](../resoconti-chat/2026-12-17-lab-gitpractice.md) · compare anche in: [Lezione 01 di gitPractice](../../studio/lezioni/gitPractice/01-merge-conflitti-storia.md)

**compressione** (`gzip`, `bzip2`, `xz`, `zstd`)

- **Nome:** dal latino *compressio*, da *comprimere*, «premere insieme». *gzip* = *GNU zip*: *zip* imita il suono di qualcosa che passa veloce. *Lossless*, «senza perdita» (*loss* è germanica).
- **Cosa indica:** rendere un file più piccolo eliminando le **ripetizioni** (invece di `AAAAAAAAAA`, «10 volte A»). Un compressore lavora su **un solo flusso di byte**: non sa cosa sia una cartella, per questo prima serve `tar`. Archivi, backup e programmi usano sempre compressione **lossless** (decomprimendo si riottengono esattamente i byte originali); JPEG e MP3 sono **lossy**. Comprimere non è cifrare: chiunque può decomprimere un `.gz`. Un `.gz` è un file compresso, non un archivio.
- **Manuale:** `man 1 gzip` › *DESCRIPTION*, riga 12 (cerca `Lempel-Ziv`)
- **Incontrato:** 16/11/2026, test d'ingresso, domanda 7 · [test d'ingresso](../test/2026-11-16-test-ingresso-settimana-6.md) · [resoconto 16/11](../resoconti-chat/2026-11-16-test-ingresso-2.md) · [Capitolo 03](03-shell-strumenti-essenziali.md) · compare anche in: [Lezione 10 di adminLinux](../../studio/lezioni/adminLinux/10-backup.md)

**controller** (del disco)

- **Nome:** da *control* (latino medievale *contrarotulus*, il registro di riscontro: vedi *ICMP*): «chi controlla».
- **Cosa indica:** il piccolo computer che ogni disco contiene, con il suo programma (il **firmware**). Il sistema operativo non vede la superficie del disco: parla con il controller e chiede settori per **numero** (indirizzamento LBA). È il controller a tradurre i settori logici da 512 byte nei settori fisici da 4096 con cui scrive davvero.
- **Incontrato:** 25/11/2026, domanda «in che senso unità logica del disco?» · [resoconto 25/11](../resoconti-chat/2026-11-25-partizioni.md) · [Capitolo 14](14-storage-dischi-partizioni-lvm.md)

**cp**

- **Nome:** *copy*, «copia», dal latino *copia*, «abbondanza»: nel latino medievale *copiare* era «moltiplicare» uno scritto.
- **Cosa indica:** copia file. Sotto: `stat()` sulla sorgente, poi `open()` della destinazione con `O_CREAT` e `O_TRUNC` (un file con lo stesso nome viene **sovrascritto senza avviso**), poi la copia dei byte. Non crea le cartelle della destinazione. `-r` (*recursive*) copia una **cartella sorgente** con tutto il contenuto. Esce con 1 per qualsiasi errore. Su Rocky root ha `alias cp='cp -i'`, che negli script non vale. Manuale: `man cp` (`--no-clobber`, `--backup` per non sovrascrivere).
- **Manuale:** `man cp` › *DESCRIPTION*, riga 11
- **Incontrato:** 09/12/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 3 · [resoconto](../resoconti-chat/2026-12-07-lab-scripting-01.md).

**CPU logica, core, socket, thread**

- **Nome:** *CPU* = *Central Processing Unit*, «unità centrale di elaborazione» (*centrum*, dal greco *kéntron*, «punta del compasso»; *procedere*, «andare avanti»; *unitas*, da *unus*). *Core*, «nucleo», origine incerta; *socket*, «presa, alloggiamento», dall'anglo-normanno *soket*, «punta di lancia», origine probabilmente celtica; *thread*, «filo», germanica.
- **Cosa indica:** il **socket** è lo zoccolo del chip sulla scheda madre; ogni chip ha più **core** (unità di calcolo complete); con l'hyper-threading ogni core porta avanti più **thread**. Il kernel assegna i processi alle **CPU logiche** = socket × core × thread, numerate da 0 (`lscpu`: `CPU(s)` e `On-line CPU(s) list`, per esempio `0-47`).
- **Manuale:** `man lscpu` › *DESCRIPTION*, riga 9
- **Incontrato:** 07/12/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 1 · [resoconto](../resoconti-chat/2026-12-07-lab-scripting-01.md) · 14/12/2026, Step 7 · [resoconto 14/12](../resoconti-chat/2026-12-14-esercitazioni-step6-7.md) · [Capitolo 05](05-permessi.md).

**curl**

- **Nome:** *Client URL*, letto anche *see URL*; di Daniel Stenberg (1998, prima `httpget` e `urlget`). *Client* dal latino *cliens*, «protetto, chi si affida a un patrono»; URL = *Uniform Resource Locator*.
- **Cosa indica:** client da riga di comando per le URL: apre la connessione, invia una richiesta (per HTTP: metodo, percorso, intestazioni), scrive il corpo della risposta su stdout. Codice 0 anche con un errore HTTP, salvo `-f`. `-v` mostra ogni passo. Manuale: `man curl`.
- **Manuale:** `man curl` › *DESCRIPTION*, riga 9
- **Incontrato:** 10/12/2026, Step 5 delle esercitazioni · [Capitolo 16](16-fondamenti-networking.md) · [resoconto](../resoconti-chat/2026-12-10-esercitazioni-step5.md)

## D

**date**

- **Nome:** inglese *date*, «data», dal latino *data* (*littera*), «(lettera) consegnata»: la formula con cui i Romani datavano i documenti.
- **Cosa indica:** programma che legge l'orologio di sistema e stampa data e ora. Senza argomenti usa il formato predefinito (`gio 3 dic 2026, 17:28:42, CET`); con un argomento che inizia con `+` stampa il **formato** indicato, dove `%lettera` viene sostituito da un pezzo della data (`%Y` = anno a quattro cifre). Manuale: `man date`, sezione FORMAT.
- **Manuale:** `man date` › *DESCRIPTION*, riga 10
- **Incontrato:** 03/12/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0, riga 14 · [resoconto](../resoconti-chat/2026-12-03-lab-scripting-01.md).

**date di un file** (atime, mtime, ctime, btime)

- **Nome:** *access time*, *modification time*, *change time*, *birth time*. *Access* dal latino *accessus* (*accedere*, «avvicinarsi»); *modification* dal latino *modificare*; *change* dal latino tardo *cambiare*; *birth* e *time* sono germaniche.
- **Cosa indica:** le quattro date nell'inode. **atime**: ultima lettura del contenuto; **mtime**: ultima modifica del contenuto; **ctime**: ultima modifica dell'**inode** (permessi, proprietario, link count, e anche ogni modifica del contenuto); **btime**: creazione, non modificabile con i comandi normali. Trappola classica: la *c* di ctime è *change*, non *creation*. `>>` aggiorna mtime e ctime ma non la atime, perché non legge niente. `stat` le mostra tutte; `ls -l` mostra la mtime, `ls -lu` la atime, `ls -lc` la ctime.
- **Manuale:** `man 7 inode` › *DESCRIPTION*, riga 96 (cerca `timestamp`)
- **Incontrato:** 16/11/2026, test d'ingresso, domanda 6 · [test d'ingresso](../test/2026-11-16-test-ingresso-settimana-6.md) · [resoconto 16/11](../resoconti-chat/2026-11-16-test-ingresso-2.md) · 17/11 · [resoconto 17/11](../resoconti-chat/2026-11-17-esercizi-cap04.md) · 18/11 (esercizio 5 del capitolo 04) · [resoconto 18/11](../resoconti-chat/2026-11-18-file-system-directory.md) · 03/12 · [resoconto 03/12, ripasso](../resoconti-chat/2026-12-03-ripasso-admin-guide.md) · 14/12 (`ls -t`, `-u`) · [resoconto 14/12](../resoconti-chat/2026-12-14-esercitazioni-step6-7.md) · [Capitolo 04](04-file-system-inode-link.md) · compare anche in: [Lezione 02 di adminLinux](../../studio/lezioni/adminLinux/02-albero-dei-file.md)

**device mapper**

- **Nome:** *device* dal francese antico *devis*, dal latino *dividere* (vedi *dispositivo a blocchi*); *mapper*, «chi fa la mappa», da *map*, latino *mappa*.
- **Cosa indica:** la parte del kernel che crea **dispositivi a blocchi virtuali** descritti da una «mappa»: per ogni pezzo del dispositivo virtuale, dove stanno davvero i dati. LVM la usa per i volumi logici, che possono essere fatti di pezzi sparsi anche su dischi diversi. Sulla VM ha **major 253** (`rlm-root` = 253:0, `rlm-swap` = 253:1), mentre le partizioni restano del driver del disco (major 8). I nomi sono nella forma `VG-LV`.
- **Manuale:** `man 8 dmsetup` › *DESCRIPTION*, riga 56 (cerca `device-mapper`)
- **Incontrato:** 25/11/2026, perché `sda2` e `rlm-root` hanno major diversi · [resoconto 25/11](../resoconti-chat/2026-11-25-partizioni.md) · 01/12 · [resoconto 01/12](../resoconti-chat/2026-12-01-esercitazioni-step5-7.md) · [Capitolo 14](14-storage-dischi-partizioni-lvm.md)

**/dev/null**

- **Nome:** `/dev` = *devices*, «dispositivi» (dal francese antico *devis*, «divisione, progetto», dal latino *dividere*); *null* dal latino *nullus*, «nessuno» (*ne* + *ullus*, «non uno»).
- **Cosa indica:** un file di dispositivo a caratteri (`c`, major 1 = driver `mem`, minor 3). Quello che ci si scrive viene scartato dal driver; chi lo legge riceve subito «fine del file» (`read` restituisce 0). Non contiene dati da nessuna parte. Si usa per buttare via l'output: `echo due > /dev/null`. Documentazione: `man 4 null`.
- **Manuale:** `man 4 null` › *DESCRIPTION*, riga 6
- **Incontrato:** 30/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0, riga 13 · [resoconto](../resoconti-chat/2026-11-30-lab-scripting-01-2.md).

**devtmpfs**

- **Nome:** *dev* (*devices*) + *tmpfs* (*temporary file system*, file system temporaneo). *Temporary* dal latino *tempus*, «tempo»; *file* dal latino *filum*, «filo»; *system* dal greco *sýstēma*, «insieme di parti composte».
- **Cosa indica:** il file system in RAM montato su `/dev`, riempito dal kernel all'avvio con i file di dispositivo. Per questo `/dev/null` e `/dev/sda` hanno come data l'orario dell'ultimo avvio.
- **Incontrato:** 30/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0, riga 13 · [resoconto](../resoconti-chat/2026-11-30-lab-scripting-01-2.md).

**df** (*disk free*)

- **Nome:** sigla di *disk free*, «disco libero». *Disk* dal latino *discus*, dal greco *dískos*, «disco da lancio»; *free* è germanica.
- **Cosa indica:** il comando che mostra, per ogni file system montato, dimensione, spazio usato e disponibile. Con `-h` (*human-readable*) i numeri sono in K, M, G. `df -h ~` mostra solo il file system su cui sta la tua home.
- **Manuale:** `man df` › *DESCRIPTION*, riga 9
- **Incontrato:** 30/11/2026, svuotamento di `~/lab.log` (da 6,7G a 3,8G usati) · [resoconto](../resoconti-chat/2026-11-30-lab-scripting-01-2.md) · 26/11/2026, `df -i` e inode esauriti · [resoconto 26/11, Admin Guide](../resoconti-chat/2026-11-26-confronto-admin-guide.md) · [Capitolo 04](04-file-system-inode-link.md) · 03/12/2026, `df` contro `du` · [resoconto 03/12, ripasso](../resoconti-chat/2026-12-03-ripasso-admin-guide.md)

**DHCP**

- **Nome:** *Dynamic Host Configuration Protocol*, protocollo di configurazione dinamica degli host. *Dynamic* dal greco *dýnamis*, «forza»; *host* dal latino *hospes*; *configuration* dal latino *configurare*, «dare forma insieme»; *protocol* dal greco *prōtókollon*, il primo foglio incollato a un documento, con i dati per riconoscerlo.
- **Cosa indica:** servizio che assegna in automatico a una macchina un indirizzo IP libero della rete, per un tempo limitato (*lease*). Nell'output di `ip` l'indirizzo appare come `dynamic` con `valid_lft` in secondi.
- **Incontrato:** 10/12/2026, Step 5 delle esercitazioni · [Capitolo 16](16-fondamenti-networking.md) · [resoconto](../resoconti-chat/2026-12-10-esercitazioni-step5.md)

**directory**

- **Nome:** dal latino medievale *directorium*, «guida, elenco», da *dirigere*, «dirigere, ordinare».
- **Cosa indica:** un file come gli altri, con il suo inode e i suoi blocchi, il cui **contenuto** è una tabella di coppie *nome → numero di inode* (le voci di directory). I nomi dei file stanno qui, non negli inode. Il suo link count vale 2 + il numero delle sottodirectory (il nome nella madre, il proprio `.`, il `..` di ogni figlia). La mtime di una directory cambia quando si aggiunge o si toglie un nome, perché cambia il suo contenuto. `cat` su una directory risponde `EISDIR` (*is a directory*); `ls` ne legge le voci con `getdents`.
- **Manuale:** `man 7 path_resolution` › *DESCRIPTION* › *Step 2: walk along the path*, riga 38 (cerca `looked up`)
- **Incontrato:** 16/11/2026 · [resoconto 16/11](../resoconti-chat/2026-11-16-test-ingresso-2.md) · 18/11 (com'è fatta una directory) · [resoconto 18/11](../resoconti-chat/2026-11-18-file-system-directory.md) · [Capitolo 04](04-file-system-inode-link.md)

**dispositivo a blocchi / a caratteri** (`b` / `c` in `ls -l`)

- **Nome:** *block device* e *character device*. *Block* dal francese *bloc*, di origine germanica (medio olandese); *character* dal greco *charaktḗr*, «segno inciso, impronta» (*charássein*, «incidere»); *device* dal francese antico *devis*, dal latino *dividere*.
- **Cosa indica:** i due tipi di file di dispositivo. **A blocchi** (`b`): si legge e scrive a blocchi di dimensione fissa, in qualsiasi punto, passando dalla cache del kernel (dischi, partizioni, volumi logici). **A caratteri** (`c`): un flusso di byte, uno dopo l'altro, senza blocchi né posizioni (terminali, `/dev/null`, `/dev/zero`). Al posto della dimensione `ls -l` mostra `major, minor`: vedi [Capitolo 14](14-storage-dischi-partizioni-lvm.md).
- **Incontrato:** 30/11/2026, `ls -l /tmp/prova /dev/sda /dev/null` · [resoconto](../resoconti-chat/2026-11-30-lab-scripting-01-2.md) · 19/11/2026, lettura di `lsblk` · [resoconto 19/11](../resoconti-chat/2026-11-19-lezione-file-system.md) · [Capitolo 14](14-storage-dischi-partizioni-lvm.md) · 14/12/2026, tipi di file `b` e `c` · [resoconto 14/12](../resoconti-chat/2026-12-14-esercitazioni-step6-7.md)

**dnf**

- **Nome:** *Dandified YUM*, «YUM agghindato» (*dandy*, «elegante», di origine incerta): il successore di `yum`, sigla di *Yellowdog Updater, Modified*. Per questo i file dei repository stanno ancora in `/etc/yum.repos.d/`.
- **Cosa indica:** il programma che scarica i pacchetti dai repository, risolve le dipendenze, li installa, aggiorna e rimuove (con i privilegi di root). Prima calcola una **transazione** e mostra il riepilogo. `dnf provides FILE` cerca quale pacchetto fornisce un file nei metadati di tutti i pacchetti, installati e non (`@System` = già installato); i jolly vanno fra apici singoli. `dnf repolist` elenca i repository abilitati.
- **Manuale:** `man 8 dnf` › *COMMANDS* › *Provides Command*, riga 1192
- **Incontrato:** 16/11/2026, test d'ingresso, domanda 10 · [test d'ingresso](../test/2026-11-16-test-ingresso-settimana-6.md) · [resoconto 16/11](../resoconti-chat/2026-11-16-test-ingresso-2.md) · 26/11 (EPEL e pacchetti del lab) · [resoconto 26/11, scripting](../resoconti-chat/2026-11-26-lezioni-scripting.md) · [Capitolo 07](07-gestione-pacchetti.md) · compare anche in: [Lezione 14 di adminLinux](../../studio/lezioni/adminLinux/14-software.md)

**DNS** (e `/etc/hosts`)

- **Nome:** sigla di *Domain Name System*, «sistema dei nomi di dominio». *Domain* dal francese *domaine*, latino *dominium*, «proprietà del signore» (*dominus*); *name* è germanica.
- **Cosa indica:** il servizio che traduce un nome (per esempio `rocky`) nel suo indirizzo IP. Prima di chiederlo al DNS, Linux guarda il file `/etc/hosts` (righe `IP nome`), nell'ordine scritto nella riga `hosts:` di `/etc/nsswitch.conf`. `getent hosts nome` fa la stessa ricerca dei programmi.
- **Manuale:** `man 5 hosts` › *DESCRIPTION*, riga 34 (cerca `DNS`) · `man 5 nsswitch.conf` › *DESCRIPTION*, riga 67 (cerca `hosts:`)
- **Incontrato:** 10/12/2026, Step 5 delle esercitazioni · [Capitolo 16](16-fondamenti-networking.md) · compare anche in: [Lezione 13 di adminLinux](../../studio/lezioni/adminLinux/13-rete.md)

**dpkg -S**

- **Nome:** *Debian package*; `-S` = *search*. *Debian* unisce i nomi di Debra e Ian Murdock, il fondatore; *package* è di origine germanica; *search* dal latino tardo *circare*, «girare intorno».
- **Cosa indica:** cerca quale pacchetto installato possiede un file: l'equivalente Debian di `rpm -qf`. Manuale: `man dpkg`.
- **Incontrato:** 10/12/2026, Step 5 delle esercitazioni · [resoconto](../resoconti-chat/2026-12-10-esercitazioni-step5.md) · [Capitolo 16](16-fondamenti-networking.md)

**du**

- **Nome:** *disk usage*, «uso del disco». *Disk* dal latino *discus*, greco *dískos*; *usage* dal latino *usus*, da *uti*, «usare».
- **Cosa indica:** percorre l'albero delle cartelle e somma i blocchi dei file che trova **per nome** (con `stat()`). `df` invece legge i contatori del file system (con `statfs()`). Per questo, dopo `rm` di un log ancora aperto da un servizio, `df` mostra lo spazio ancora occupato e `du` no: il file non ha più un nome, ma i suoi blocchi non sono liberi. Procedura per un disco pieno: `df -h`, poi `du -d 1 | sort -h`. La dimensione di un dispositivo invece si legge con `lsblk`, non con `du`.
- **Manuale:** `man 1 du` › *DESCRIPTION*, riga 11
- **Incontrato:** 03/12/2026, ripasso con la Admin Guide · [resoconto 03/12, ripasso](../resoconti-chat/2026-12-03-ripasso-admin-guide.md) · 14/12 · [resoconto 14/12](../resoconti-chat/2026-12-14-esercitazioni-step6-7.md)

## E

**echo**

- **Nome:** dal greco *ēchṓ*, «eco»: ripete ciò che riceve.
- **Cosa indica:** il comando che stampa i suoi argomenti separati da **un solo spazio**, seguiti da un a capo. Non vede gli spazi o le virgolette della riga originale: riceve solo la lista degli argomenti già preparata da bash. Documentazione: `help echo`.
- **Manuale:** `man bash` › *SHELL BUILTIN COMMANDS*, riga 4769 (cerca `echo`)
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md) · [Capitolo 03](03-shell-strumenti-essenziali.md).

**ENOENT**

- **Nome:** *Error NO ENTry*, «errore: nessuna voce»: nella cartella non c'è una voce con quel nome. *Error* dal latino *errare*, «vagare, sbagliare»; *entry* dal francese *entrée*, latino *intrare*, «entrare».
- **Cosa indica:** il codice d'errore che il kernel restituisce quando un percorso (o una cartella intermedia) non esiste; i programmi lo stampano come «File o directory non esistente». Manuale: `man 3 errno`.
- **Manuale:** `man 3 errno` › *DESCRIPTION* › *Error numbers and names*, riga 56 (cerca `ENOENT`)
- **Incontrato:** 09/12/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 3 · [resoconto](../resoconti-chat/2026-12-07-lab-scripting-01.md).

**env**

- **Nome:** *environment*, «ambiente», dal francese antico *environner*, «circondare» (vedi la voce *ambiente*).
- **Cosa indica:** esegue un comando cercandolo in `$PATH` (eventualmente con un ambiente modificato). Nello shebang `#!/usr/bin/env bash` serve a trovare bash ovunque sia installata. Lancia il comando con `execve()`, quindi **diventa** quel comando con lo stesso PID: in `ps` non compare. Manuale: `man env`.
- **Manuale:** `man env` › *DESCRIPTION*, riga 9
- **Incontrato:** 07/12/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 1 · [resoconto](../resoconti-chat/2026-12-07-lab-scripting-01.md).

**EOF** (*End Of File*)

- **Nome:** «fine del file»: *end* e *file*; *end* è germanica, *file* dal latino *filum*.
- **Cosa indica:** non è un carattere né un byte scritto nel file: è la **condizione** «non arriverà più niente», che il programma riconosce quando `read()` restituisce 0 byte. In una pipe arriva quando chi scrive chiude la sua estremità: per questo in `cat … | grep … | wc -l` i comandi finiscono uno dopo l'altro. `/dev/null` dà subito EOF a chi lo legge.
- **Manuale:** `man 2 read` › *DESCRIPTION*, riga 20 (cerca `end of file`)
- **Incontrato:** 16/11/2026, test d'ingresso, domanda 3 (pipe) · [Capitolo 03](03-shell-strumenti-essenziali.md)

**EPEL**

- **Nome:** sigla di *Extra Packages for Enterprise Linux*, «pacchetti in più per Enterprise Linux». *Extra* latino, «fuori»; *enterprise* dal francese *entreprendre*, latino *inter* + *prehendere*, «prendere».
- **Cosa indica:** repository curato dal progetto Fedora con pacchetti che RHEL e Rocky non forniscono (per esempio `ShellCheck`, `dash`). Si aggiunge installando il pacchetto `epel-release` (dal repository `extras`), che non contiene programmi ma tre file `.repo` e le chiavi per verificare le firme.
- **Incontrato:** 26/11/2026, preparazione della VM per il lab di scripting · [resoconto 26/11, scripting](../resoconti-chat/2026-11-26-lezioni-scripting.md) · [Capitolo 07](07-gestione-pacchetti.md)

**esadecimale** (*hexadecimal*, base 16)

- **Nome:** dal greco *héx*, «sei», + latino *decimus*, «decimo»: «sedici». È una parola ibrida, mezza greca e mezza latina.
- **Cosa indica:** la numerazione in base 16, con cifre `0`–`9` e `a`=10 … `f`=15; ogni cifra vale 16 volte quella alla sua destra: `fd` = 15 × 16 + 13 = 253. Una cifra esadecimale rappresenta esattamente 4 bit, due cifre un byte. In `stat`, `Device: fd00h/64768d` è lo stesso numero in esadecimale (`h`) e in decimale (`d`): le cifre alte sono il major (253), le basse il minor (0); in decimale major × 256 + minor.
- **Manuale:** `man 7 ascii` › *DESCRIPTION*, riga 16 (cerca `Hex`)
- **Incontrato:** 25/11/2026, conversione del campo `Device:` · [resoconto 25/11](../resoconti-chat/2026-11-25-partizioni.md) · [Capitolo 14](14-storage-dischi-partizioni-lvm.md)

**espansione dei parametri** (*parameter expansion*)

- **Nome:** *espandere*, dal latino *expandere*, «distendere»: un nome breve viene «disteso» nel suo valore. *Parametro*, dal greco *para* + *métron*, «misura accanto»: in bash è qualsiasi entità che contiene un valore, come le variabili.
- **Cosa indica:** la sostituzione di `$NOME` con il valore della variabile, fatta da bash **prima** di lanciare il comando. Avviene fuori dalle virgolette e dentro le doppie, non dentro le singole. Manuale: `man bash`, sezione EXPANSION, sottosezione *Parameter Expansion*.
- **Manuale:** `man bash` › *EXPANSION* › *Parameter Expansion*, riga 1644
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 (`echo 'ciao $HOME' "ciao $HOME"`) · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

**espressione condizionale** (*conditional expression*) e `[[ … ]]`

- **Nome:** *espressione*, dal latino *exprimere*, «premere fuori»; *condizionale*, dal latino *condicio*, «patto, condizione».
- **Cosa indica:** `[[ … ]]` è una parola chiave di bash che valuta un'espressione ed esce con 0 (vera) o 1 (falsa), senza stampare. `[[ stringa ]]` è vera se la stringa non è vuota (guarda il testo); `-e` se il percorso esiste, `-f` se è un file regolare, `-d` se è una cartella (guardano il disco). Dentro `[[ ]]` non c'è word splitting; nel vecchio `[` (`test`) sì. Manuale: `help [[`, `man bash` CONDITIONAL EXPRESSIONS.
- **Manuale:** `man bash` › *CONDITIONAL EXPRESSIONS*, riga 2521
- **Incontrato:** 09/12/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 3 · [resoconto](../resoconti-chat/2026-12-07-lab-scripting-01.md).

**espressione regolare** (*regular expression*, regex)

- **Nome:** *regular* dal latino *regula*, «regola, righello»; *espressione* dal latino *exprimere*, «premere fuori». Il nome viene dagli «insiemi regolari» descritti dal matematico Stephen Kleene negli anni '50.
- **Cosa indica:** una stringa che descrive un **insieme** di testi possibili, con caratteri normali e metacaratteri: `^` e `$` (àncore), `.` (un carattere qualsiasi), `*` (ripetizione), `[1-3]` (uno fra). La usano `grep`, `sed`, `awk`. La ricerca è «contenuta in», non «uguale a»: `grep bash` trova anche `bashful`. Va fra apici singoli perché la shell non interpreti `$` e `*`. In BRE (*basic*) e ERE (`grep -E`, *extended*) alcuni simboli cambiano significato: in BRE `*` subito dopo `^` è un asterisco letterale.
- **Manuale:** `man 7 regex` › *DESCRIPTION*, riga 6
- **Incontrato:** 16/11/2026, test d'ingresso · [test d'ingresso](../test/2026-11-16-test-ingresso-settimana-6.md) · [resoconto 16/11](../resoconti-chat/2026-11-16-test-ingresso-2.md) · 19/11 (esercizio bonus) · [resoconto 19/11](../resoconti-chat/2026-11-19-lezione-file-system.md) · [Capitolo 03](03-shell-strumenti-essenziali.md) · compare anche in: [Lezione 17 di scripting](../../studio/lezioni/scripting/17-regex.md) · [Lezione 05 di scripting](../../studio/lezioni/scripting/05-sed-awk.md)

**EXDEV**

- **Nome:** *Error, cross(X)-DEVice*: «errore: tra dispositivi diversi». La *X* sta per *cross*, «attraverso»; *device* dal latino *dividere* (vedi *dispositivo a blocchi*).
- **Cosa indica:** il codice d'errore che il kernel restituisce quando si tenta un hard link verso un altro file system: `ln` stampa «Collegamento tra dispositivi non valido» (*Invalid cross-device link*). Il kernel lo rifiuta perché una voce di directory contiene solo il numero di inode, che verrebbe cercato nella tabella del file system sbagliato. Un link simbolico invece funziona. Per sapere se due file stanno sullo stesso file system si confronta il campo `Device:` di `stat`.
- **Manuale:** `man 3 errno` › *DESCRIPTION* › *List of error names*, riga 375 (cerca `EXDEV`) · `man 2 link` › *ERRORS*, riga 143 (cerca `EXDEV`)
- **Incontrato:** 18/11/2026, esercizio 6 del capitolo 04 · [resoconto 18/11](../resoconti-chat/2026-11-18-file-system-directory.md) · [Capitolo 04](04-file-system-inode-link.md)

**exec**

- **Nome:** dal latino *exsequi*, «portare a termine, eseguire».
- **Cosa indica:** builtin che **sostituisce** il processo della shell con il comando indicato, senza crearne uno nuovo (stesso PID, programma diverso). Quando il comando finisce, la shell non c'è più: `exec echo $0` dentro `script` ha chiuso la registrazione. Sotto, bash chiama direttamente `execve()` senza `fork()`: con `bash`, `echo $$` → 2445, `exec ps -o pid,comm` → `ps` ha PID 2445, e alla fine si torna alla shell padre (2395).
- **Manuale:** `man bash` › *SHELL BUILTIN COMMANDS*, riga 4829 (cerca `exec`)
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md) · 07/12/2026, [resoconto](../resoconti-chat/2026-12-07-lab-scripting-01.md).

**execve()**

- **Nome:** *execute*, «eseguire» (latino *exsequi*), più *v* (gli argomenti arrivano come *vettore*, l'`argv`) ed *e* (*environment*, l'ambiente passato al nuovo programma).
- **Cosa indica:** chiamata di sistema con cui un processo **sostituisce il proprio programma** con quello di un file su disco. PID, padre e file aperti restano gli stessi; codice e memoria vengono rimpiazzati. Non torna indietro: se riesce, il vecchio programma non c'è più. Manuale: `man 2 execve`.
- **Manuale:** `man 2 execve` › *DESCRIPTION*, riga 15
- **Incontrato:** 07/12/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0, «Dopo» · [resoconto](../resoconti-chat/2026-12-07-lab-scripting-01.md).

**exit**

- **Nome:** latino *exit*, «esce».
- **Cosa indica:** builtin che **termina la shell** (o lo script) con il codice indicato: `exit 113`. Le righe dopo non vengono lette. Senza numero usa il codice dell'ultimo comando.
- **Manuale:** `man bash` › *SHELL BUILTIN COMMANDS*, riga 4845 (cerca `exit`)
- **Incontrato:** 16/12/2026, Step 8, script 2 e 5 · [resoconto](../resoconti-chat/2026-12-16-step8-scmirroring.md)

**export**

- **Nome:** dal latino *exportare*, *ex* «fuori» + *portare* «portare»: portare fuori.
- **Cosa indica:** il builtin che dà a una variabile di shell l'attributo *export*: da quel momento bash la copia nell'ambiente di ogni comando che lancia. `help export` la descrive come «Set export attribute for shell variables».
- **Manuale:** `man bash` › *SHELL BUILTIN COMMANDS*, riga 4850 (cerca `export`)
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

**ext4**

- **Nome:** *fourth extended file system*, «quarto file system esteso»: *extended* dal latino *extendere*, «distendere». Il primo, *ext* (1992), «estendeva» il file system di Minix usato dalle prime versioni di Linux; ext2, ext3 ed ext4 (2008) lo hanno seguito.
- **Cosa indica:** file system molto diffuso su Linux (predefinito su Debian, non su Rocky). Divide la partizione in **gruppi di blocchi** (di solito 128 MiB), ognuno con le sue bitmap e il suo pezzo di tabella degli inode (inode da 256 byte). Il numero di inode è **deciso una volta per tutte** da `mkfs` (di default uno ogni 16 KiB): con milioni di file minuscoli gli inode possono finire con lo spazio ancora libero (*No space left on device*, si vede con `df -i`). Il superblocco sta al byte 1024 della partizione. Ha un journal. Si ingrandisce con `resize2fs`.
- **Manuale:** `man 5 ext4` › *DESCRIPTION*, riga 8
- **Incontrato:** 16/11/2026 · [resoconto 16/11](../resoconti-chat/2026-11-16-test-ingresso-2.md) · 26/11 (dove stanno gli inode) · [resoconto 26/11, Admin Guide](../resoconti-chat/2026-11-26-confronto-admin-guide.md) · 01/12 (VM Debian) · [resoconto 01/12](../resoconti-chat/2026-12-01-esercitazioni-step5-7.md) · [Capitolo 04](04-file-system-inode-link.md) · [Capitolo 14](14-storage-dischi-partizioni-lvm.md) · compare anche in: [Lezione 08 di adminLinux](../../studio/lezioni/adminLinux/08-dischi-lvm.md)

**extent** (LVM)

- **Nome:** inglese, «estensione, tratto», dal latino *extentus*, participio di *extendere*, «distendere».
- **Cosa indica:** il pezzetto di dimensione fissa (di solito 4 MiB) in cui LVM divide ogni volume fisico (PV). Il gruppo di volumi (VG) è un serbatoio di extent; un volume logico (LV) è fatto di extent presi dal VG, anche sparsi e su dischi diversi. `lvcreate -l` e `lvextend -l` vogliono un **numero di extent** (o la forma `100%FREE`), `-L` una dimensione.
- **Manuale:** `man 8 lvcreate` › *DESCRIPTION*, riga 93 (cerca `free physical extents`)
- **Incontrato:** 25/11/2026, perché esiste LVM · [resoconto 25/11](../resoconti-chat/2026-11-25-partizioni.md) · 26/11 · [resoconto 26/11, Admin Guide](../resoconti-chat/2026-11-26-confronto-admin-guide.md) · [Capitolo 14](14-storage-dischi-partizioni-lvm.md) · compare anche in: [Lezione 08 di adminLinux](../../studio/lezioni/adminLinux/08-dischi-lvm.md)

## F

**file** (comando)

- **Nome:** inglese *file*, «archivio, pratica», dal francese *fil*, latino *filum*, «filo»: i documenti si infilavano su un filo per tenerli in ordine.
- **Cosa indica:** apre un file e dice di che tipo è (testo, immagine, eseguibile…) guardandone il contenuto, non l'estensione. Comparso per sbaglio in `file = $1`: con gli spazi la riga lancia `/usr/bin/file` invece di assegnare. Manuale: `man file`.
- **Manuale:** `man file` › *DESCRIPTION*, riga 13
- **Incontrato:** 09/12/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 4 · [resoconto](../resoconti-chat/2026-12-07-lab-scripting-01.md).

**file aperto** (da un processo)

- **Nome:** «aperto» perché il processo ha chiesto al kernel di aprirlo (*open*, germanica) e lo tiene aperto finché non lo chiude o termina.
- **Cosa indica:** finché un processo tiene aperto un file, il kernel non ne libera inode e blocchi, anche se `rm` ha tolto l'ultimo nome (link count 0). Il processo continua a scriverci, ma nessuno può più aprirlo per nome. Vedi [Capitolo 04](04-file-system-inode-link.md).
- **Manuale:** `man 2 unlink` › *DESCRIPTION*, riga 32 (cerca `If`)
- **Incontrato:** 30/11/2026, perché non cancellare `~/lab.log` mentre `script` è attivo · [resoconto](../resoconti-chat/2026-11-30-lab-scripting-01-2.md) · 16/11/2026 · [resoconto 16/11](../resoconti-chat/2026-11-16-test-ingresso-2.md) · 17/11/2026, cartella corrente ≠ file aperto · [resoconto 17/11](../resoconti-chat/2026-11-17-esercizi-cap04.md) · [Capitolo 03](03-shell-strumenti-essenziali.md) · 03/12/2026 · [resoconto 03/12, ripasso](../resoconti-chat/2026-12-03-ripasso-admin-guide.md)

**file carving**

- **Nome:** *carving*, «intaglio» (da *to carve*, germanica): si «intagliano» i file fuori dal disco grezzo.
- **Cosa indica:** tecnica di recupero dei file cancellati che ignora inode e directory e cerca nei blocchi del dispositivo grezzo (per esempio `/dev/sda1`) le **firme** dei formati noti: ogni JPEG inizia con `FF D8 FF`. I file recuperati così sono **senza nome**, perché il nome stava nella voce di directory. Regola: dopo una cancellazione per errore, smettere subito di scrivere su quel file system.
- **Incontrato:** 16/11/2026, recupero dei file cancellati · [resoconto 16/11](../resoconti-chat/2026-11-16-test-ingresso-2.md) · [Capitolo 04](04-file-system-inode-link.md) · [Capitolo 03](03-shell-strumenti-essenziali.md)

**file descriptor** (fd)

- **Nome:** «descrittore di file»: *descriptor* dal latino *describere*, «descrivere»; *file* dal latino *filum*.
- **Cosa indica:** il numero intero che il kernel restituisce a un processo quando apre una risorsa (file, terminale, pipe, connessione). Da lì il programma dice «scrivi sull'fd 3». Ogni processo ha la sua tabella; per convenzione 0 = standard input, 1 = standard output, 2 = standard error. Il figlio eredita gli fd del padre. Si vedono in `/proc/<PID>/fd/` (link simbolici, per esempio `0 -> /dev/pts/0`); bash tiene anche un fd 255 sul terminale per uso proprio. Un file è «aperto» solo se un processo ha un fd su di esso.
- **Manuale:** `man 2 open` › *DESCRIPTION*, riga 37 (cerca `file descriptor`)
- **Incontrato:** 16/11/2026, test d'ingresso, domanda 2 · [test d'ingresso](../test/2026-11-16-test-ingresso-settimana-6.md) · [resoconto 16/11, piano](../resoconti-chat/2026-11-16-organizzazione-piano.md) · 17/11 (`/proc/$$/fd`) · [resoconto 17/11](../resoconti-chat/2026-11-17-esercizi-cap04.md) · [Capitolo 03](03-shell-strumenti-essenziali.md) · compare anche in: [Lezione 04 di adminLinux](../../studio/lezioni/adminLinux/04-redirezioni-pipe.md) · [Lezione 12 di scripting](../../studio/lezioni/scripting/12-processi-pipe-subshell.md) · [Lezione 18 di scripting](../../studio/lezioni/scripting/18-redirezioni.md)

**file system**

- **Nome:** *file* dal latino *filum*, «filo» (vedi *file*); *system* dal greco *sýstēma*, «insieme di parti composte».
- **Cosa indica:** l'insieme di strutture scritte su una partizione (o un volume logico) che permettono di salvare file con nome, permessi e date e di ritrovarli: superblocco, tabella degli inode, registro dei blocchi liberi, blocchi dati. Le scrive vuote `mkfs`. Esempi: XFS (predefinito su Rocky), ext4, vfat. Ogni file system ha i propri blocchi e inode: uno pieno non consuma lo spazio degli altri. Esistono anche file system **virtuali** (`/proc`, `/sys`, `devtmpfs`), i cui file non stanno su nessun disco. Quando se ne parla si dice «disco», non «memoria».
- **Manuale:** `man 5 filesystems` › *DESCRIPTION*, riga 8
- **Incontrato:** 16/11/2026 · [resoconto 16/11](../resoconti-chat/2026-11-16-test-ingresso-2.md) · 18/11 · [resoconto 18/11](../resoconti-chat/2026-11-18-file-system-directory.md) · 19/11 (lezione sui file system) · [resoconto 19/11](../resoconti-chat/2026-11-19-lezione-file-system.md) · 01/12 (file system separati) · [resoconto 01/12](../resoconti-chat/2026-12-01-esercitazioni-step5-7.md) · [Capitolo 04](04-file-system-inode-link.md) · [Capitolo 14](14-storage-dischi-partizioni-lvm.md) · compare anche in: [Lezione 08 di adminLinux](../../studio/lezioni/adminLinux/08-dischi-lvm.md)

**find**

- **Nome:** inglese, «trova»; parola germanica, senza radice latina o greca.
- **Cosa indica:** cerca file percorrendo le directory: `find [punti di partenza] [espressione]`. L'espressione è fatta di test (`-name`, `-iname`, `-size`…), azioni (`-print`, implicita se manca un'azione; `-ls`, `-delete`, `-exec`) e operatori (`-a` implicito, che lega più forte di `-o`). Il modello di `-name` usa i jolly della shell e va tra apici.
- **Manuale:** `man find` › *EXPRESSION*, riga 197; `-size` riga 614; `-xdev` riga 358
- **Incontrato:** 15/12/2026, es. 11–15 di `15-soluzioni.pdf` · [resoconto 15/12](../resoconti-chat/2026-12-15-esercitazioni-step7.md) · [Capitolo 03](03-shell-strumenti-essenziali.md)

**firewalld**

- **Nome:** *firewall* (muro tagliafuoco) + *d* di *daemon*. *Fire* è germanica, *wall* dal latino *vallum*, «palizzata»; *daemon* dal greco *daímōn*, «spirito»: al MIT chiamarono così i processi che lavorano da soli in sottofondo.
- **Cosa indica:** servizio che su Rocky decide quali pacchetti in arrivo lasciar passare, organizzato in zone e servizi, con regole runtime e permanenti. Si comanda con `firewall-cmd`. Per ciò che non è permesso risponde con un ICMP di rifiuto, che il client legge come `No route to host`.
- **Manuale:** `man firewalld` › *DESCRIPTION*, riga 9
- **Incontrato:** 10/12/2026, Step 5 delle esercitazioni · [Capitolo 25](25-firewalld.md) · [resoconto](../resoconti-chat/2026-12-10-esercitazioni-step5.md)

**firmware**

- **Nome:** *firm*, «saldo» (dal latino *firmus*), + *ware*, «merce» (germanica), sul modello di *hardware* e *software*: un programma «solido», che sta a metà fra i due. Coniato da Ascher Opler nel 1967.
- **Cosa indica:** il programma scritto dentro un dispositivo, che lo fa funzionare: nel disco è il programma del **controller**, che traduce i settori logici in settori fisici; nel PC è il BIOS o UEFI, che parte all'accensione e avvia il sistema.
- **Incontrato:** 25/11/2026, domanda «in che senso unità logica del disco?» · [resoconto 25/11](../resoconti-chat/2026-11-25-partizioni.md) · [Capitolo 14](14-storage-dischi-partizioni-lvm.md) · compare anche in: [Lezione 11 di adminLinux](../../studio/lezioni/adminLinux/11-systemd.md)

**flush** (opzione `-f` di `script`)

- **Nome:** inglese, «sciacquare, svuotare di colpo»; origine incerta, forse imitativa del suono.
- **Cosa indica:** scrivere subito nel file i dati accumulati in memoria (nel *buffer*), invece di aspettare di averne raccolti abbastanza. Con `script -f` il log è aggiornato in tempo reale.
- **Manuale:** `man script` › *OPTIONS*, riga 69 (cerca `-f,`)
- **Incontrato:** 27/11/2026, preparazione del log della sessione · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

**fork()**

- **Nome:** inglese, «forchetta, biforcazione», dal latino *furca*, «forca, forcone»: un processo si divide in due.
- **Cosa indica:** chiamata di sistema con cui un processo crea un **figlio**, una sua copia quasi identica con un PID nuovo. Per lanciare un programma su disco bash fa `fork()`; il figlio fa `execve()` del programma e il padre aspetta che finisca (e ne raccoglie il codice di uscita, `$?`). Un builtin invece gira nel processo della shell, senza `fork()`. Manuale: `man 2 fork`.
- **Manuale:** `man 2 fork` › *DESCRIPTION*, riga 14
- **Incontrato:** 07/12/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0, «Dopo» · [resoconto](../resoconti-chat/2026-12-07-lab-scripting-01.md).

**frammentazione interna**

- **Nome:** dal latino *fragmentum*, «pezzo rotto», da *frangere*, «rompere»; *interna* dal latino *internus*.
- **Cosa indica:** lo spazio sprecato dentro l'ultimo blocco di un file: il blocco è l'unità minima, quindi un file da 26 byte occupa un blocco intero da 4 KiB. Per questo **dimensione** (byte contenuti, nell'inode) e **spazio occupato** sono due numeri diversi; `totale` nella prima riga di `ls -l` mostra lo spazio occupato, in KiB.
- **Incontrato:** 17/11/2026, esercizi del capitolo 04 · [resoconto 17/11](../resoconti-chat/2026-11-17-esercizi-cap04.md) · [Capitolo 04](04-file-system-inode-link.md)

**free**

- **Nome:** inglese, «libero»; parola germanica, senza radice latina o greca.
- **Cosa indica:** mostra la memoria RAM e la swap: `total`, `used`, `free`, `shared`, `buff/cache`, `available`. `-m` = `--mebi` (MiB, 1024²), `--mega` = MB (1000²). Legge `/proc/meminfo`. `total` è la memoria utilizzabile, un po' meno di quella installata. Manuale: `man free`.
- **Manuale:** `man free` › *DESCRIPTION*, riga 9
- **Incontrato:** 07/12/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 1 · [resoconto](../resoconti-chat/2026-12-07-lab-scripting-01.md).

**fstab** (`/etc/fstab`)

- **Nome:** *file systems table*, «tabella dei file system». *Table* dal latino *tabula*, «tavola»; *etc* dal latino *et cetera*, «e le altre cose».
- **Cosa indica:** il file letto all'avvio che dice **quale file system montare, dove e con quali opzioni**: una riga per file system, con sei colonne (dispositivo o UUID, punto di montaggio, tipo, opzioni, *dump*, ordine di controllo). Non dice dove iniziano le partizioni (quello è nella tabella delle partizioni) e non dice quanto è grande un file system: dopo aver ingrandito un volume logico non va aggiornato. Un errore in `fstab` può bloccare l'avvio.
- **Manuale:** `man 5 fstab` › *DESCRIPTION*, riga 10
- **Incontrato:** 25/11/2026, dove sono scritte le partizioni · [resoconto 25/11](../resoconti-chat/2026-11-25-partizioni.md) · 26/11 · [resoconto 26/11, Admin Guide](../resoconti-chat/2026-11-26-confronto-admin-guide.md) · [Capitolo 14](14-storage-dischi-partizioni-lvm.md) · compare anche in: [Lezione 08 di adminLinux](../../studio/lezioni/adminLinux/08-dischi-lvm.md)

## G

**gcc**

- **Nome:** *GNU Compiler Collection*, «raccolta di compilatori GNU»; *compile* dal latino *compilare*, «mettere insieme, saccheggiare».
- **Cosa indica:** il compilatore: trasforma un sorgente (per esempio in C) in codice eseguibile. Serve per costruire i moduli del kernel delle Guest Additions.
- **Manuale:** `man gcc` (da verificare sulla VM)
- **Incontrato:** 22/12/2026, [Lezione 01 di track1Vagrant](../../studio/lezioni/track1Vagrant/01-vagrant.md), problema 2 · [resoconto](../resoconti-chat/2026-12-22-ripasso.md) · [Capitolo 34](34-vagrant-docker.md)

**Git**

- **Nome:** parola gergale inglese, «persona sgradevole» (da *get*, germanica). Linus Torvalds, che lo scrisse nel 2005 per il kernel Linux, scherzò di dare ai progetti il proprio nome.
- **Cosa indica:** sistema di controllo delle versioni: conserva la storia di un progetto come una catena di **commit**. Il modello: **working tree** (i file su cui lavori) → `git add` → **staging area** → `git commit` → **repository** (la storia, in `.git/`) → `git push` → **remote** (per esempio GitHub). Conserva per i file solo i permessi `100644` e `100755`: al `clone` i permessi li decide la `umask`.
- **Manuale:** `man git` › *DESCRIPTION*, riga 15 (cerca `distributed`)
- **Incontrato:** 19/11/2026, creazione del repository `formazione_sou` · [resoconto 19/11](../resoconti-chat/2026-11-19-lezione-file-system.md) · 17/12 (permessi conservati da Git) · [resoconto 17/12](../resoconti-chat/2026-12-17-ripasso.md) · [resoconto 17/12, gitPractice](../resoconti-chat/2026-12-17-lab-gitpractice.md) · compare anche in: [Lezione 01 di gitPractice](../../studio/lezioni/gitPractice/01-merge-conflitti-storia.md)

**gitweb**

- **Nome:** *Git* + *web*.
- **Cosa indica:** programma CGI del progetto Git che mostra i repository in pagine web. Cerca i repository nella directory indicata da `$projectroot` in `/etc/gitweb.conf`.
- **Manuale:** `man gitweb`, `man gitweb.conf`
- **Incontrato:** 28/12/2026, [Lezione 02 di track1Vagrant](../../studio/lezioni/track1Vagrant/02-devops-everywhere.md), problema 1 · [resoconto](../resoconti-chat/2026-12-28-ripasso-lab-vagrant.md) · [Capitolo 34](34-vagrant-docker.md)

**GPT**

- **Nome:** sigla di *GUID Partition Table*, «tabella delle partizioni a GUID»; GUID = *Globally Unique IDentifier*, «identificatore unico globale» (*globus*, «sfera»; *unicus*; *idem*).
- **Cosa indica:** lo schema moderno della tabella delle partizioni, che sostituisce l'MBR: fa parte della specifica UEFI, supera il limite dei 2 TiB dell'MBR (2³² settori × 512 byte) e non distingue fra partizioni primarie, estese e logiche. Sta nello spazio prima del primo MiB del disco. La struttura in dettaglio è ancora da trattare (capitolo 14).
- **Manuale:** `man 8 fdisk` › *DISK LABELS*, riga 195 (cerca `GPT (GUID`)
- **Incontrato:** 25/11/2026, annunciato dopo l'MBR · [resoconto 25/11](../resoconti-chat/2026-11-25-partizioni.md) · 01/12 (tabella GPT della VM Rocky) · [resoconto 01/12](../resoconti-chat/2026-12-01-esercitazioni-step5-7.md) · [Capitolo 14](14-storage-dischi-partizioni-lvm.md) · compare anche in: [Lezione 08 di adminLinux](../../studio/lezioni/adminLinux/08-dischi-lvm.md)

**grep**

- **Nome:** dal comando `g/re/p` dell'editor `ed`: *global / regular expression / print*, «in tutto il testo, cerca l'espressione regolare e stampa». Scritto da Ken Thompson ai Bell Labs (1973). *Global* dal latino *globus*; *print* dal latino *premere*.
- **Cosa indica:** legge il testo riga per riga e stampa le righe che contengono una corrispondenza con il modello (una espressione regolare). `-i` ignora maiuscole e minuscole, `-c` conta, `-q` non stampa (conta solo il codice di uscita), `-E` regex estese, `-w` parola intera, `-x` riga intera. Legge da solo i file passati come argomenti: `cat file | grep testo` ha un `cat` superfluo.
- **Manuale:** `man 1 grep` › *DESCRIPTION*, riga 12
- **Incontrato:** 16/11/2026, test d'ingresso, domande 3 e 4 · [test d'ingresso](../test/2026-11-16-test-ingresso-settimana-6.md) · [resoconto 16/11, piano](../resoconti-chat/2026-11-16-organizzazione-piano.md) · 19/11 (esercizio bonus) · [resoconto 19/11](../resoconti-chat/2026-11-19-lezione-file-system.md) · [Capitolo 03](03-shell-strumenti-essenziali.md) · compare anche in: [Lezione 03 di adminLinux](../../studio/lezioni/adminLinux/03-leggere-cercare.md) · [Lezione 17 di scripting](../../studio/lezioni/scripting/17-regex.md)

**grep -i**

- **Nome:** `-i` = `--ignore-case`, «ignora le maiuscole/minuscole» (*case* dalle casse dei tipografi, dal francese *casse*, latino *capsa*, «cassa»: *upper case* in alto, *lower case* in basso). *Ignore* dal latino *ignorare*, «non sapere».
- **Cosa indica:** senza `-i`, `grep` confronta i caratteri esattamente: `m` (109) e `M` (77) sono byte diversi, quindi `grep mem` non trova `Mem:`.
- **Manuale:** `man grep` › *OPTIONS* › *Matching Control*, riga 63 (cerca `-i,`)
- **Incontrato:** 07/12/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 1 · [resoconto](../resoconti-chat/2026-12-07-lab-scripting-01.md).

**GRUB**

- **Nome:** sigla di *GRand Unified Bootloader*, «grande caricatore di avvio unificato», del progetto GNU. *Grand* dal latino *grandis*; *unified* dal latino *unus* + *facere*; *boot* da *bootstrap*, la linguetta dello stivale (germanica), dal modo di dire «tirarsi su per i lacci degli stivali».
- **Cosa indica:** il **boot loader** di Rocky e Debian: il programma che il firmware (BIOS o UEFI) avvia per primo, che mostra il menu di avvio e carica in memoria il **kernel** e l'**initramfs** da `/boot`. Anche le ISO di installazione usano un menu di GRUB.
- **Manuale:** `info grub2` › nodo *Top*, riga 6 (cerca `GRand Unified`) · `man 8 grub2-mkconfig` › *DESCRIPTION*, riga 10
- **Incontrato:** 01/12/2026, installazione delle VM · [resoconto 01/12](../resoconti-chat/2026-12-01-esercitazioni-step5-7.md) · compare anche in: [Lezione 11 di adminLinux](../../studio/lezioni/adminLinux/11-systemd.md)

**Guest Additions**

- **Nome:** «aggiunte per l'ospite»: *guest* è la VM, *host* il computer che la ospita.
- **Cosa indica:** moduli e programmi di VirtualBox da installare **dentro** la VM; fra questi il modulo `vboxsf`, che legge le cartelle condivise. Si compilano per il kernel in esecuzione.
- **Manuale:** non c'è una pagina `man`: manuale di VirtualBox, capitolo *Guest Additions*
- **Incontrato:** 22/12/2026, [Lezione 01 di track1Vagrant](../../studio/lezioni/track1Vagrant/01-vagrant.md), problema 2 · [resoconto](../resoconti-chat/2026-12-22-ripasso.md) · [Capitolo 34](34-vagrant-docker.md)

## H

**handshake TCP (SYN, SYN-ACK, RST)**

- **Nome:** *stretta di mano* (germanica); SYN = *synchronize*, dal greco *sýn*, «insieme», + *chrónos*, «tempo»; ACK = *acknowledge*, «ricevuto» (germanica); RST = *reset* (germanica).
- **Cosa indica:** l'apertura di una connessione TCP: il client manda SYN, la destinazione risponde SYN-ACK se qualcuno ascolta sulla porta, RST se non c'è nessuno (`Connection refused`).
- **Incontrato:** 10/12/2026, Step 5 delle esercitazioni · [Capitolo 16](16-fondamenti-networking.md) · [resoconto](../resoconti-chat/2026-12-10-esercitazioni-step5.md)

**hard link**

- **Nome:** «collegamento rigido»: *hard* e *link* sono germaniche.
- **Cosa indica:** un'altra **voce di directory** che punta allo **stesso inode**: nessun dato duplicato, e il link count dell'inode sale di 1. Non esiste un «originale»: i nomi sono equivalenti, perché il nome non sta nell'inode. Cancellando un nome, i dati restano raggiungibili dagli altri. Non si può fare verso un altro file system (`EXDEV`). Si crea con `ln` senza opzioni.
- **Manuale:** `man 2 link` › *DESCRIPTION*, riga 29 (cerca `hard link`) · `man 1 ln` › *DESCRIPTION*, riga 16 (cerca `hard links`)
- **Incontrato:** 16/11/2026, test d'ingresso, domanda 5 · [test d'ingresso](../test/2026-11-16-test-ingresso-settimana-6.md) · [resoconto 16/11](../resoconti-chat/2026-11-16-test-ingresso-2.md) · 17/11 (esercizi 1–2 del capitolo 04) · [resoconto 17/11](../resoconti-chat/2026-11-17-esercizi-cap04.md) · 18/11 · [resoconto 18/11](../resoconti-chat/2026-11-18-file-system-directory.md) · [Capitolo 04](04-file-system-inode-link.md) · compare anche in: [Lezione 02 di adminLinux](../../studio/lezioni/adminLinux/02-albero-dei-file.md)

**hash** (funzione crittografica)

- **Nome:** dal francese *hacher*, «tritare» (vedi la voce *hash*, tabella dei comandi): il dato viene «sminuzzato» in un'impronta. SHA = *Secure Hash Algorithm*.
- **Cosa indica:** un calcolo **a senso unico** che trasforma un dato in un'impronta di lunghezza fissa: dall'impronta non si torna al dato, e basta un byte diverso perché cambi. `/etc/shadow` conserva l'hash delle password (`$6$` = SHA-512), mai la password: al login si calcola l'hash di ciò che digiti e lo si confronta. Le ISO si verificano confrontando la loro impronta SHA-256 con il file `CHECKSUM`. Non è cifratura: non c'è una chiave per tornare indietro.
- **Manuale:** `man 5 crypt` › *DESCRIPTION*, riga 8 · `man 1 sha256sum` › *DESCRIPTION*, riga 10
- **Incontrato:** 16/11/2026, test d'ingresso, domanda 8 · [test d'ingresso](../test/2026-11-16-test-ingresso-settimana-6.md) · [resoconto 16/11](../resoconti-chat/2026-11-16-test-ingresso-2.md) · 01/12 (impronta della ISO) · [resoconto 01/12](../resoconti-chat/2026-12-01-esercitazioni-step5-7.md) · 14/12 · [resoconto 14/12, ripasso](../resoconti-chat/2026-12-14-ripasso.md) · [Capitolo 08](08-utenti-gruppi-password.md)

**hash (tabella dei comandi di bash)**

- **Nome:** *hash table*, tabella che ritrova un dato a partire da una chiave. *Hash* dal francese *hacher*, «tritare» (da *hache*, «ascia», germanica): la chiave viene «sminuzzata» in un numero; *table* dal latino *tabula*, «tavola».
- **Cosa indica:** bash ricorda il percorso dei comandi esterni già lanciati, per non cercarli ogni volta nel `PATH`. `type` lo segnala con «hashed» («hash effettuato su nc (/usr/bin/nc)»); il builtin `hash` mostra e svuota la tabella.
- **Manuale:** `man bash` › *SHELL BUILTIN COMMANDS*, riga 4959 (cerca `hash`)
- **Incontrato:** 10/12/2026, Step 5 delle esercitazioni · [resoconto](../resoconti-chat/2026-12-10-esercitazioni-step5.md) · [Capitolo 16](16-fondamenti-networking.md)

**HOME** (variabile)

- **Nome:** inglese, «casa»; parola germanica, senza radice latina o greca.
- **Cosa indica:** la variabile che contiene il percorso assoluto della tua cartella personale (sulla VM `/home/dnasso`). La imposta il sistema al login.
- **Manuale:** `man bash` › *PARAMETERS* › *Shell Variables*, riga 1225 (cerca `HOME`)
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

**host-only (rete)**

- **Nome:** «solo l'ospitante»: *host* dal latino *hospes*, «chi ospita» e «chi è ospitato».
- **Cosa indica:** rete di VirtualBox fra il Mac e le sue VM, senza uscita su internet; per Vagrant è la rete privata (*private network*).
- **Manuale:** non c'è una pagina `man`: manuale di VirtualBox, capitolo *Virtual Networking*
- **Incontrato:** 22/12/2026, [Lezione 01 di track1Vagrant](../../studio/lezioni/track1Vagrant/01-vagrant.md), problema 2 · [resoconto](../resoconti-chat/2026-12-22-ripasso.md) · [Capitolo 34](34-vagrant-docker.md)

**hostname**

- **Nome:** *host*, dal latino *hospes*, «chi ospita»: la macchina che offre servizi; più *name*, germanica.
- **Cosa indica:** stampa il nome della macchina (su questa VM `localhost.localdomain`). Si cambia in modo permanente con `hostnamectl`. Manuale: `man hostname`.
- **Manuale:** `man hostname` › *DESCRIPTION*, riga 22
- **Incontrato:** 07/12/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 1 · [resoconto](../resoconti-chat/2026-12-07-lab-scripting-01.md).

**HTTP**

- **Nome:** *HyperText Transfer Protocol*, protocollo di trasferimento dell'ipertesto. *Hyper* dal greco *hypér*, «oltre»; *text* dal latino *textus*, «tessuto»; *transfer* dal latino *transferre*, «portare oltre»; *protocol* dal greco *prōtókollon* (vedi DHCP).
- **Cosa indica:** protocollo del web, a testo: il client invia metodo (`GET`), percorso, versione e intestazioni; il server risponde con un codice di stato (`200 OK`, `404 Not Found`), intestazioni e corpo. Porta di default 80.
- **Incontrato:** 10/12/2026, Step 5 delle esercitazioni · [Capitolo 16](16-fondamenti-networking.md) · [resoconto](../resoconti-chat/2026-12-10-esercitazioni-step5.md)

**httpd**

- **Nome:** *HTTP daemon*, demone HTTP; *daemon* dal greco *daímōn* (vedi firewalld).
- **Cosa indica:** nome del pacchetto e del servizio di Apache HTTP Server su Rocky (su Debian `apache2`). Serve i file della *DocumentRoot* `/var/www/html`.
- **Incontrato:** 10/12/2026, Step 5 delle esercitazioni · [Capitolo 25](25-firewalld.md) · [resoconto](../resoconti-chat/2026-12-10-esercitazioni-step5.md)

## I

**ICMP**

- **Nome:** *Internet Control Message Protocol*, protocollo dei messaggi di controllo di Internet. *Control* dal latino medievale *contrarotulus*, il registro di riscontro; *message* dal latino *missus*, «mandato» (*mittere*); *Internet* = latino *inter*, «fra», + *net*, «rete» (germanica).
- **Cosa indica:** messaggi di servizio della rete: lo usa `ping` (echo) e lo usano router e firewall per dire «destinazione irraggiungibile».
- **Manuale:** `man 7 icmp` › *DESCRIPTION*, riga 6
- **Incontrato:** 10/12/2026, Step 5 delle esercitazioni · [Capitolo 16](16-fondamenti-networking.md) · [Capitolo 25](25-firewalld.md) · [resoconto](../resoconti-chat/2026-12-10-esercitazioni-step5.md)

**id**

- **Nome:** da *identity*, «identità», dal latino tardo *identitas*, da *idem*, «lo stesso».
- **Cosa indica:** stampa UID, GID e gruppi dell'utente. `-u` solo l'utente, `-n` il nome invece del numero: `id -nu` = `whoami`.
- **Manuale:** `man id` › *DESCRIPTION*, riga 9
- **Incontrato:** 16/12/2026, Step 8, script 2 · [resoconto](../resoconti-chat/2026-12-16-step8-scmirroring.md)

**idempotente**

- **Nome:** dal latino *idem*, «lo stesso», + *potens*, «che ha potere»: «che ha lo stesso effetto». Termine coniato dal matematico Benjamin Peirce (1870).
- **Cosa indica:** un'operazione che, ripetuta più volte, lascia il sistema nello stesso stato di una volta sola. Esempio: lo scriptlet di `dash` aggiunge `/bin/dash` a `/etc/shells` **solo se manca** (`grep -q … || echo … >>`), quindi rilanciarlo non crea righe doppie. È una proprietà chiave degli script di amministrazione e degli strumenti di automazione.
- **Incontrato:** 26/11/2026, scriptlet di `dash` · [resoconto 26/11, scripting](../resoconti-chat/2026-11-26-lezioni-scripting.md) · [Capitolo 07](07-gestione-pacchetti.md) · compare anche in: [Lezione 07 di scripting](../../studio/lezioni/scripting/07-utenti-permessi.md) · [Lezione 24 di scripting](../../studio/lezioni/scripting/24-progetto-finale-2.md) · 28/12/2026, [Lezione 01 di track1Vagrant](../../studio/lezioni/track1Vagrant/01-vagrant.md), problema 3 · [resoconto](../resoconti-chat/2026-12-28-ripasso-lab-vagrant.md) · [Capitolo 34](34-vagrant-docker.md)

**identificatore** (*identifier*, nel manuale anche *name*)

- **Nome:** dal latino *idem*, «lo stesso», da cui *identificare*, riconoscere una cosa come sé stessa.
- **Cosa indica:** il nome di una variabile o di una funzione. In bash è formato da lettere (senza accenti), cifre e `_`, e non può iniziare con una cifra. Dopo un `$`, bash legge il nome finché i caratteri sono validi e si ferma al primo che non lo è: `$nome.txt` è `$nome` seguito da `.txt`, mentre `$nomeX` è la variabile `nomeX`. Manuale: `man bash`, sezione DEFINITIONS, voce *name*.
- **Manuale:** `man bash` › *DEFINITIONS*, riga 223 (cerca `name`)
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

**IFS** (*Internal Field Separator*)

- **Nome:** «separatore di campo interno»: i caratteri che bash usa per dividere il testo in campi. *Internal* dal latino *internus*; *separator* dal latino *separare*, «mettere da parte»; *field*, «campo», è germanica.
- **Cosa indica:** variabile di shell che di serie contiene spazio, tab e a capo. Serve al **word splitting** (spezza il risultato delle espansioni non fra virgolette) e a `"$*"`, che unisce i parametri con il suo **primo** carattere. Manuale: `man bash`, *Shell Variables* e *Word Splitting*.
- **Manuale:** `man bash` › *PARAMETERS* › *Shell Variables*, riga 1238 (cerca `IFS`)
- **Incontrato:** 09/12/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 2 · [resoconto](../resoconti-chat/2026-12-07-lab-scripting-01.md).

**indirizzo IP** (IPv4, IPv6)

- **Nome:** IP = *Internet Protocol* (latino *inter* + greco *prōtókollon*: vedi *ip*); *indirizzo*, dal latino *directus*, «diritto, diretto».
- **Cosa indica:** il numero che identifica una macchina (un'interfaccia) in rete. **IPv4**: 32 bit scritti come quattro numeri da 0 a 255 (`10.0.2.15`), seguiti dalla maschera (`/24`). **IPv6**: 128 bit in esadecimale; `fe80::…` è un indirizzo *link-local*, valido solo sul collegamento diretto. Lo assegna spesso un server DHCP. L'IP dice a **quale macchina**; la porta a **quale programma**.
- **Manuale:** `man 8 ip-address` › *DESCRIPTION* › *ip address add - add new protocol address*, riga 69 (cerca `dotted quad`)
- **Incontrato:** 10/12/2026, Step 5 delle esercitazioni (`ip address show`) · [resoconto 10/12](../resoconti-chat/2026-12-10-esercitazioni-step5.md) · [Capitolo 16](16-fondamenti-networking.md) · compare anche in: [Lezione 13 di adminLinux](../../studio/lezioni/adminLinux/13-rete.md) · [Lezione 21 di scripting](../../studio/lezioni/scripting/21-rete.md)

**initramfs**

- **Nome:** *initial RAM file system*, «file system iniziale in RAM». *Initial* dal latino *initium*, «inizio»; RAM = *Random Access Memory* (*memory* dal latino *memoria*).
- **Cosa indica:** un piccolo file system compresso che il boot loader carica in memoria insieme al kernel. Contiene i driver e i programmi che servono per trovare e montare il vero `/` (per esempio attivare LVM); fatto questo, il sistema passa al file system vero. Sta in `/boot` accanto al kernel; su Rocky lo genera `dracut`.
- **Manuale:** `man 8 dracut` › *DESCRIPTION*, riga 10
- **Incontrato:** 01/12/2026, cosa contiene `/boot` · [resoconto 01/12](../resoconti-chat/2026-12-01-esercitazioni-step5-7.md) · compare anche in: [Lezione 10 di adminLinux](../../studio/lezioni/adminLinux/10-backup.md)

**inode** (*index node*)

- **Nome:** quasi certamente *index node*, «nodo indice» (*index* dal latino *index*, «che indica»; *node* dal latino *nodus*, «nodo»). Lo stesso Dennis Ritchie disse di non sapere con certezza da dove venisse la *i*: *index* era la sua ipotesi migliore.
- **Cosa indica:** la «scheda» di un file nel file system: tipo, permessi, UID e GID (numeri, tradotti in nomi da `ls`), dimensione, link count, date, elenco dei blocchi. **Non contiene il nome**, che sta nella directory. Il **numero di inode** (`ls -i`) è la sua posizione nella tabella, locale a ogni file system; la casella di un file cancellato può essere riassegnata a un file nuovo. Gli inode stanno sul disco, dentro la partizione: in ext4 in tabelle fisse decise da `mkfs`, in XFS creati a gruppi di 64 quando servono. `df -i` mostra quelli usati e liberi.
- **Manuale:** `man 7 inode` › *DESCRIPTION*, riga 7 (cerca `metadata`)
- **Incontrato:** 16/11/2026, test d'ingresso, domanda 6 · [test d'ingresso](../test/2026-11-16-test-ingresso-settimana-6.md) · [resoconto 16/11](../resoconti-chat/2026-11-16-test-ingresso-2.md) · 17/11 · [resoconto 17/11](../resoconti-chat/2026-11-17-esercizi-cap04.md) · 18/11 · [resoconto 18/11](../resoconti-chat/2026-11-18-file-system-directory.md) · 26/11 (dove stanno gli inode) · [resoconto 26/11, Admin Guide](../resoconti-chat/2026-11-26-confronto-admin-guide.md) · 30/11 (inode di `lab.log`) · [resoconto 30/11](../resoconti-chat/2026-11-30-lab-scripting-01-2.md) · 03/12 · [resoconto 03/12, ripasso](../resoconti-chat/2026-12-03-ripasso-admin-guide.md) · [Capitolo 04](04-file-system-inode-link.md) · compare anche in: [Lezione 02 di adminLinux](../../studio/lezioni/adminLinux/02-albero-dei-file.md)

**inoltro di porta (*port forwarding*)**

- **Nome:** *forward* = inoltrare, mandare avanti (germanica); *port* dal latino *porta*.
- **Cosa indica:** regola che gira il traffico arrivato su una porta verso un'altra porta o un altro indirizzo. In VirtualBox porta dal Mac a una VM in Rete con NAT; in `firewalld` è `--add-forward-port`, che non serve per aprire un servizio locale.
- **Manuale:** `man firewall-cmd` › *OPTIONS* › *Policy Options*, riga 442 (cerca `--add-forward-port=port=portid-portid:proto=protocol:toport=portid`)
- **Incontrato:** 10/12/2026, Step 5 delle esercitazioni · [Capitolo 25](25-firewalld.md) · [resoconto](../resoconti-chat/2026-12-10-esercitazioni-step5.md) · 28/12/2026, [Lezione 01 di track1Vagrant](../../studio/lezioni/track1Vagrant/01-vagrant.md), problema 3 · [resoconto](../resoconti-chat/2026-12-28-ripasso-lab-vagrant.md) · [Capitolo 34](34-vagrant-docker.md)

**interattiva** (shell)

- **Nome:** dal latino *inter*, «fra», e *agere*, «agire»: c'è uno scambio continuo fra te e il programma.
- **Cosa indica:** una shell che legge i comandi dal terminale, uno alla volta, e mostra il prompt. Il contrario è una shell che esegue uno script da un file.
- **Manuale:** `man bash` › *INVOCATION*, riga 138 (cerca `An`)
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

**interprete errato** (*bad interpreter*)

- **Nome:** *interpreter*, il programma che legge ed esegue lo script; dal latino *interpres*, «mediatore, chi spiega». *Errato* dal latino *errare*.
- **Cosa indica:** errore di bash quando lo shebang indica un interprete che non esiste (`#!/bin/bash4`): `execve` fallisce con «file non trovato» e bash **non** ripiega su una subshell. Con `bash script.sh` lo shebang è solo un commento e lo script parte.
- **Manuale:** `man 2 execve` › *DESCRIPTION* › *Interpreter scripts*, riga 192
- **Incontrato:** 16/12/2026, Step 8, script 6 · [resoconto](../resoconti-chat/2026-12-16-step8-scmirroring.md)

**ip (comando)**

- **Nome:** da *Internet Protocol* (latino *inter* + greco *prōtókollon*); pacchetto `iproute2`, da *route*, «strada», dal latino *rupta* (*via*), «via aperta rompendo».
- **Cosa indica:** strumento moderno per indirizzi, interfacce e rotte: `ip OGGETTO COMANDO` (`ip address show`, abbreviato `ip a`). Sostituisce `ifconfig`; `ipconfig` è di Windows. Manuale: `ip(8)`, da non confondere con `ip(7)`.
- **Manuale:** `man ip` › *SYNOPSIS*, riga 6
- **Incontrato:** 10/12/2026, Step 5 delle esercitazioni · [Capitolo 16](16-fondamenti-networking.md) · [resoconto](../resoconti-chat/2026-12-10-esercitazioni-step5.md)

**ISO** (immagine)

- **Nome:** dallo standard ISO 9660, il formato dei CD, pubblicato dall'*International Organization for Standardization*. L'organizzazione spiega la sigla con il greco *ísos*, «uguale», per non avere una sigla diversa in ogni lingua. *Immagine* dal latino *imago*.
- **Cosa indica:** un file che contiene l'immagine completa di un CD o DVD, byte per byte. Rocky ne offre tre: *boot* (solo l'installatore, i pacchetti arrivano dalla rete), *minimal* (installatore + pacchetti per un sistema base), *dvd* (repository BaseOS e AppStream completi). L'integrità si verifica con l'impronta SHA-256 del file `CHECKSUM`.
- **Incontrato:** 01/12/2026, scelta della ISO per la VM dello Step 5 · [resoconto 01/12](../resoconti-chat/2026-12-01-esercitazioni-step5-7.md) · [Capitolo 34](34-vagrant-docker.md)

## J

**journal**

- **Nome:** dal francese *journal*, «giornale, registro quotidiano», dal latino *diurnalis*, da *dies*, «giorno».
- **Cosa indica:** nei file system ext4 e XFS, un registro in cui il file system annota le modifiche **prima** di farle: se il sistema si spegne di colpo, al montaggio successivo le rifà o le scarta e resta coerente. Per questo non serve più salvare il superblocco «solo con `sync` allo spegnimento». A volte permette di recuperare una copia vecchia di un inode. Da non confondere con il journal di systemd (`journalctl`), che raccoglie i messaggi di log.
- **Manuale:** `man 5 ext4` › *FILE SYSTEM FEATURES*, riga 170 (cerca `has_journal`)
- **Incontrato:** 16/11/2026, recupero dei file cancellati · [resoconto 16/11](../resoconti-chat/2026-11-16-test-ingresso-2.md) · 26/11 (correzioni alla Admin Guide) · [resoconto 26/11, Admin Guide](../resoconti-chat/2026-11-26-confronto-admin-guide.md) · [Capitolo 04](04-file-system-inode-link.md)

## K

**kernel**

- **Nome:** inglese, «gheriglio, nocciolo», dall'inglese antico *cyrnel*, diminutivo di *corn*, «seme»: parola germanica, senza radice latina o greca. È il nucleo del sistema, avvolto dalla *shell*, il «guscio».
- **Cosa indica:** il programma centrale del sistema operativo, caricato all'avvio dal boot loader e sempre in memoria: gestisce processi, memoria, file system e dispositivi, e decide chi può fare cosa. I programmi non toccano l'hardware: gli chiedono i servizi con le **chiamate di sistema**. In Linux sta in `/boot` (`vmlinuz-…`); `uname -r` ne stampa la versione.
- **Incontrato:** 16/11/2026 · [resoconto 16/11](../resoconti-chat/2026-11-16-test-ingresso-2.md) · 25/11 (traduzione dei blocchi, `/sys`) · [resoconto 25/11](../resoconti-chat/2026-11-25-partizioni.md) · 01/12 (`/boot` contiene kernel, initramfs e GRUB) · [resoconto 01/12](../resoconti-chat/2026-12-01-esercitazioni-step5-7.md) · [Capitolo 03](03-shell-strumenti-essenziali.md) · [Capitolo 04](04-file-system-inode-link.md) · [Capitolo 14](14-storage-dischi-partizioni-lvm.md) · compare anche in quasi tutte le lezioni, per esempio: [Lezione 01 di scripting](../../studio/lezioni/scripting/01-primo-script.md) · [Lezione 09 di scripting](../../studio/lezioni/scripting/09-processi-segnali.md) · [Lezione 09 di adminLinux](../../studio/lezioni/adminLinux/09-processi.md)

**KiB, MiB, GiB (prefissi binari)**

- **Nome:** *kibi*, *mebi*, *gibi* = *kilo/mega/giga binary*, introdotti dalla IEC nel 1998. *Kilo* dal greco *chílioi*, «mille»; *mega* da *mégas*, «grande»; *giga* da *gígas*, «gigante»; *binary* dal latino *binarius*, «a due a due».
- **Cosa indica:** 1 KiB = 1024 byte, 1 MiB = 1024² byte, 1 GiB = 1024³. I prefissi del Sistema Internazionale (k, M, G) valgono 1000, 1000², 1000³. La RAM si misura in potenze di 2 perché si indirizza in binario; i dischi si vendono in unità decimali (1 TB ≈ 931 GiB).
- **Manuale:** `man 7 units` › *DESCRIPTION*, riga 6
- **Incontrato:** 07/12/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 1 · [resoconto](../resoconti-chat/2026-12-07-lab-scripting-01.md) · 25/11/2026, MB e MiB · [resoconto 25/11](../resoconti-chat/2026-11-25-partizioni.md) · [Capitolo 14](14-storage-dischi-partizioni-lvm.md) · 14/12/2026, GB contro GiB · [resoconto 14/12, ripasso](../resoconti-chat/2026-12-14-ripasso.md)

**kill**

- **Nome:** inglese, «uccidere» (germanica); ma in realtà **manda un segnale**, non per forza mortale.
- **Cosa indica:** `kill PID` manda `SIGTERM`; `kill -USR1 PID` manda `SIGUSR1`; `kill -9 PID` manda `SIGKILL`. In bash è un builtin, ed esiste anche il programma `/usr/bin/kill`.
- **Manuale:** `man bash` › *SHELL BUILTIN COMMANDS*, riga 5067 (cerca `kill`) · `man 1 kill` › *DESCRIPTION*, riga 12
- **Incontrato:** 16/12/2026, Step 8, script 7 · [resoconto](../resoconti-chat/2026-12-16-step8-scmirroring.md)

**known_hosts** (`~/.ssh/known_hosts`)

- **Nome:** «host conosciuti»: *known* è germanica, *host* dal latino *hospes*, «chi ospita».
- **Cosa indica:** file sul **client** con le chiavi pubbliche dei server già visti. Alla prima connessione `ssh` chiede se fidarsi e salva la chiave; se poi cambia, si rifiuta di proseguire.
- **Manuale:** `man ssh` › *VERIFYING HOST KEYS*, riga 691
- **Incontrato:** 16/12/2026 · [Capitolo 26](26-ssh.md)

## L

**LBA** (*Logical Block Addressing*)

- **Nome:** «indirizzamento a blocchi logici»: *logical* dal greco *logikós*, da *lógos*, «parola, ragione»; *block* di origine germanica; *addressing* dal francese *adresser*, latino *ad* + *directiare*.
- **Cosa indica:** il modo in cui il sistema chiede i dati al disco: per **numero** di settore, 0, 1, 2, …, senza sapere come sono disposti fisicamente. Ha sostituito la vecchia numerazione CHS (cilindro, testina, settore), dove i settori partivano da 1: per questo il «settore 1» delle vecchie guide è il settore 0 in LBA.
- **Incontrato:** 25/11/2026 · [resoconto 25/11](../resoconti-chat/2026-11-25-partizioni.md) · 26/11 (correzioni alla Admin Guide) · [resoconto 26/11, Admin Guide](../resoconti-chat/2026-11-26-confronto-admin-guide.md) · [Capitolo 14](14-storage-dischi-partizioni-lvm.md)

**less (pager)**

- **Nome:** *pager*, da *page*, «pagina» (latino *pagina*); *less* è un gioco di parole con il vecchio pager `more` («less is more»); *less* e *more* sono germaniche.
- **Cosa indica:** mostra un testo una pagina alla volta: frecce/spazio per scorrere, `g` inizio, `G` fine, `/parola` cerca in avanti, `?parola` all'indietro, `n` occorrenza successiva (*Pattern not found* = non ce ne sono più in quella direzione), `q` esce. `man` lo usa per le pagine. Si usa con una pipe: `comando | less`.
- **Manuale:** `man less` › *COMMANDS*, riga 197 (cerca `/pattern`)
- **Incontrato:** 07/12/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 1 · [resoconto](../resoconti-chat/2026-12-07-lab-scripting-01.md).

**let**

- **Nome:** inglese, «lascia che, sia» (germanica): come in matematica «sia a = …»; viene dal BASIC.
- **Cosa indica:** builtin che calcola un'**espressione aritmetica** e assegna il risultato: `let a=16+5` dà 21, mentre `a=16+5` salva il testo `16+5`. Oggi si usa di più `(( a = 16 + 5 ))`.
- **Manuale:** `man bash` › *SHELL BUILTIN COMMANDS*, riga 5083 (cerca `let`)
- **Incontrato:** 16/12/2026, Step 8, script 4 · [resoconto](../resoconti-chat/2026-12-16-step8-scmirroring.md)

**link count** (contatore dei link)

- **Nome:** *link*, «anello, collegamento» (germanica); *count* dal latino *computare*, «calcolare».
- **Cosa indica:** il numero, scritto nell'inode, di voci di directory (nomi) che puntano a quell'inode: la seconda colonna di `ls -l`. Conta i nomi, non i file. `ln` lo aumenta, `rm` lo diminuisce; quando arriva a 0 **e** nessun processo ha il file aperto, inode e blocchi vengono segnati liberi (non azzerati). Per una directory vale 2 + il numero delle sottodirectory. I link simbolici non lo cambiano.
- **Manuale:** `man 7 inode` › *DESCRIPTION*, riga 38 (cerca `Link count`)
- **Incontrato:** 16/11/2026, test d'ingresso, domanda 5 · [test d'ingresso](../test/2026-11-16-test-ingresso-settimana-6.md) · [resoconto 16/11](../resoconti-chat/2026-11-16-test-ingresso-2.md) · 17/11 · [resoconto 17/11](../resoconti-chat/2026-11-17-esercizi-cap04.md) · 18/11 (`Coll.: 7` della home) · [resoconto 18/11](../resoconti-chat/2026-11-18-file-system-directory.md) · 03/12 · [resoconto 03/12, ripasso](../resoconti-chat/2026-12-03-ripasso-admin-guide.md) · [Capitolo 04](04-file-system-inode-link.md)

**link simbolico** (*symbolic link*, *symlink*)

- **Nome:** *simbolico* dal greco *sýmbolon*, «segno di riconoscimento» (*syn*, «insieme», + *bállein*, «gettare»): il link è un segno che rimanda a un'altra cosa. *Link* è germanica.
- **Cosa indica:** un file a sé, con il **suo** inode (tipo `l`), che contiene **solo un percorso**, esattamente come è stato scritto e senza controllare che esista: la sua dimensione è il numero di caratteri del percorso. Il kernel lo risolve a ogni uso; un percorso relativo si risolve rispetto alla **cartella del link**. Se il file a quel percorso sparisce, il link è **pendente** (*dangling*, rosso in `ls`); se ne nasce uno nuovo con lo stesso nome, lo segue. Funziona anche verso altri file system. Si crea con `ln -s`; `readlink -m` mostra dove porta davvero.
- **Manuale:** `man 7 symlink` › *DESCRIPTION*, riga 7
- **Incontrato:** 16/11/2026, test d'ingresso, domanda 5 · [test d'ingresso](../test/2026-11-16-test-ingresso-settimana-6.md) · [resoconto 16/11](../resoconti-chat/2026-11-16-test-ingresso-2.md) · 17/11 (esercizi 3–4 del capitolo 04) · [resoconto 17/11](../resoconti-chat/2026-11-17-esercizi-cap04.md) · 18/11 · [resoconto 18/11](../resoconti-chat/2026-11-18-file-system-directory.md) · 17/12 (percorso relativo) · [resoconto 17/12](../resoconti-chat/2026-12-17-ripasso.md) · [Capitolo 04](04-file-system-inode-link.md) · [Capitolo 03](03-shell-strumenti-essenziali.md) · [Capitolo 25](25-firewalld.md) · compare anche in: [Lezione 02 di adminLinux](../../studio/lezioni/adminLinux/02-albero-dei-file.md)

**locale**

- **Nome:** inglese, «luogo», dal latino *localis*, da *locus*, «luogo»: le impostazioni legate alla lingua e al paese.
- **Cosa indica:** decide lingua dei messaggi, formato di numeri e date: in italiano `df` scrive `3,9G` con la virgola e le intestazioni tradotte (`Dispon.`).
- **Manuale:** `man 7 locale` › *DESCRIPTION*, riga 9
- **Incontrato:** 07/12/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 1 · [resoconto](../resoconti-chat/2026-12-07-lab-scripting-01.md).

**login.defs** (`/etc/login.defs`)

- **Nome:** *login definitions*, «definizioni per il login». *Log in* da *log*, «registro di bordo» (origine incerta), + *in*; *definition* dal latino *definire*, «delimitare».
- **Cosa indica:** file di configurazione con una regola per riga (`NOME valore`), fra cui la scadenza delle password: `PASS_MAX_DAYS` (età massima), `PASS_WARN_AGE` (preavviso). Sono solo valori **predefiniti per gli utenti nuovi**: vengono copiati in `/etc/shadow` alla creazione dell'utente, quindi cambiarli non tocca gli utenti già esistenti (per quelli c'è `chage`).
- **Manuale:** `man 5 login.defs` › *DESCRIZIONE*, riga 37 (cerca `PASS_MAX_DAYS`)
- **Incontrato:** 01/12/2026, Step 6 delle esercitazioni · [resoconto 01/12](../resoconti-chat/2026-12-01-esercitazioni-step5-7.md) · 14/12 · [resoconto 14/12](../resoconti-chat/2026-12-14-esercitazioni-step6-7.md) · [Capitolo 08](08-utenti-gruppi-password.md) · compare anche in: [Lezione 06 di adminLinux](../../studio/lezioni/adminLinux/06-utenti-gruppi.md)

**loop device (`/dev/loop0`)**

- **Nome:** *loop*, «anello» (inglese, origine incerta).
- **Cosa indica:** dispositivo a blocchi finto che presenta un **file** come se fosse un disco. `mount` ne crea uno da solo quando gli si passa una ISO.
- **Manuale:** `man mount`, `man losetup` (da verificare sulla VM)
- **Incontrato:** 22/12/2026, [Lezione 01 di track1Vagrant](../../studio/lezioni/track1Vagrant/01-vagrant.md), problema 2 · [resoconto](../resoconti-chat/2026-12-22-ripasso.md) · [Capitolo 34](34-vagrant-docker.md)

**loopback (`lo`, `127.0.0.1`)**

- **Nome:** *anello di ritorno*: *loop* e *back* sono germaniche.
- **Cosa indica:** interfaccia finta interna al kernel: i pacchetti non escono dalla macchina. `127.0.0.1` è «me stesso»: sul Mac è il Mac, in una VM è la VM.
- **Incontrato:** 10/12/2026, Step 5 delle esercitazioni · [Capitolo 16](16-fondamenti-networking.md) · [resoconto](../resoconti-chat/2026-12-10-esercitazioni-step5.md)

**lsblk**

- **Nome:** *list block devices*, «elenca i dispositivi a blocchi». *List* è di origine germanica; *block* anche; *device* dal latino *dividere*.
- **Cosa indica:** mostra i dispositivi a blocchi come un albero: sotto ogni disco le partizioni, sotto ogni partizione ciò che contiene (per esempio i volumi logici). Colonne: `NAME`, `MAJ:MIN`, `RM` (rimovibile), `SIZE` (in potenze di 1024), `RO` (sola lettura), `TYPE` (`disk`, `part`, `lvm`, `rom`), `MOUNTPOINTS`. Non mostra lo spazio **non partizionato** di un disco: quello lo mostrano `fdisk` e `parted`. Prende i dati dal kernel, attraverso `/sys`.
- **Manuale:** `man 8 lsblk` › *DESCRIPTION*, riga 10
- **Incontrato:** 19/11/2026, `/` e `/boot` stanno sullo stesso disco? · [resoconto 19/11](../resoconti-chat/2026-11-19-lezione-file-system.md) · 25/11 · [resoconto 25/11](../resoconti-chat/2026-11-25-partizioni.md) · 01/12 (schema delle partizioni) · [resoconto 01/12](../resoconti-chat/2026-12-01-esercitazioni-step5-7.md) · 14/12 · [resoconto 14/12](../resoconti-chat/2026-12-14-esercitazioni-step6-7.md) · [Capitolo 14](14-storage-dischi-partizioni-lvm.md) · compare anche in: [Lezione 08 di adminLinux](../../studio/lezioni/adminLinux/08-dischi-lvm.md)

**lscpu**

- **Nome:** *list CPU*, «elenca le CPU»; *list*, «elenco», è di origine germanica.
- **Cosa indica:** stampa le informazioni sul processore: architettura, `CPU(s)`, socket, core, thread, cache. Manuale: `man lscpu`.
- **Manuale:** `man lscpu` › *DESCRIPTION*, riga 9
- **Incontrato:** 07/12/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 1 · [resoconto](../resoconti-chat/2026-12-07-lab-scripting-01.md).

**LVM** (*Logical Volume Manager*: PV, VG, LV)

- **Nome:** «gestore dei volumi logici». *Volume* dal latino *volumen*, «rotolo» (da *volvere*, «avvolgere»); *manager* dall'italiano *maneggiare*, da *mano* (latino *manus*); *logical* dal greco *logikós*.
- **Cosa indica:** uno strato fra partizioni e file system, che supera i limiti delle partizioni (contigue, su un solo disco, difficili da ingrandire). **PV** (*Physical Volume*): una partizione o un disco **inizializzato** con `pvcreate` e diviso in extent. **VG** (*Volume Group*): il serbatoio di extent di uno o più PV, che si estende con `vgextend`. **LV** (*Logical Volume*): un dispositivo virtuale fatto di extent del VG (sulla VM `rlm-root` e `rlm-swap` nel VG `rlm`), gestito dal device mapper. Gli strati sono indipendenti: ingrandire l'LV (`lvextend`) non ingrandisce il file system (`xfs_growfs`, oppure `lvextend -r`). Permette anche gli snapshot.
- **Manuale:** `man 8 lvm` › *DESCRIPTION*, riga 10
- **Incontrato:** 19/11/2026, lettura di `lsblk` · [resoconto 19/11](../resoconti-chat/2026-11-19-lezione-file-system.md) · 25/11 (perché esiste il volume logico) · [resoconto 25/11](../resoconti-chat/2026-11-25-partizioni.md) · 26/11 · [resoconto 26/11, Admin Guide](../resoconti-chat/2026-11-26-confronto-admin-guide.md) · 01/12 (schema LVM delle VM) · [resoconto 01/12](../resoconti-chat/2026-12-01-esercitazioni-step5-7.md) · [Capitolo 14](14-storage-dischi-partizioni-lvm.md) · compare anche in: [Lezione 08 di adminLinux](../../studio/lezioni/adminLinux/08-dischi-lvm.md)

## M

**MAC (indirizzo)**

- **Nome:** *Media Access Control*. *Media* dal latino *medium*, «ciò che sta in mezzo»; *access* dal latino *accessus* (*accedere*, «avvicinarsi»); *control* dal latino medievale *contrarotulus*.
- **Cosa indica:** indirizzo hardware di una scheda di rete (`link/ether` in `ip a`). Il prefisso `08:00:27` è quello delle schede di VirtualBox.
- **Incontrato:** 10/12/2026, Step 5 delle esercitazioni · [Capitolo 16](16-fondamenti-networking.md) · [resoconto](../resoconti-chat/2026-12-10-esercitazioni-step5.md)

**magic number** (firma di un file)

- **Nome:** «numero magico»: *magic* dal greco *magikós*, da *mágos*, il sacerdote persiano; *number* dal latino *numerus*. Il nome viene dai numeri fissi all'inizio degli eseguibili dei primi Unix.
- **Cosa indica:** i primi byte di un file, fissi per ogni formato, che ne rivelano il tipo indipendentemente dall'estensione: un JPEG inizia con `FF D8 FF`, uno script con `#!`. Il comando `file` li legge per dire di che tipo è un file; il file carving li cerca nel disco grezzo. Le estensioni invece sono solo una convenzione nel nome.
- **Manuale:** `man 1 file` › *DESCRIPTION*, riga 40 (cerca `The magic tests`)
- **Incontrato:** 16/11/2026, test d'ingresso, domanda 7 · [resoconto 16/11](../resoconti-chat/2026-11-16-test-ingresso-2.md) · [Capitolo 03](03-shell-strumenti-essenziali.md) · [Capitolo 04](04-file-system-inode-link.md)

**major e minor** (numeri di un dispositivo)

- **Nome:** dal latino *maior*, «più grande», e *minor*, «più piccolo»: il numero principale e quello secondario.
- **Cosa indica:** la coppia con cui il kernel identifica un dispositivo. **major**: quale **driver** lo gestisce (8 = dischi `sd`, 11 = lettori CD, 253 = device mapper, 1 = `mem`, per `/dev/null`); **minor**: quale dispositivo fra quelli del driver (`sda2` = 8:2). `ls -l /dev/sda` li mostra al posto della dimensione, `lsblk` nella colonna `MAJ:MIN`, `stat` nel campo `Device:` (in esadecimale e in decimale). L'elenco dei driver con il loro major è in `/proc/devices`.
- **Manuale:** `man 3 makedev` › *DESCRIPTION*, riga 18
- **Incontrato:** 19/11/2026, da `fd00h` di `stat` a 253:0 · [resoconto 19/11](../resoconti-chat/2026-11-19-lezione-file-system.md) · 25/11 · [resoconto 25/11](../resoconti-chat/2026-11-25-partizioni.md) · 30/11 (`/dev/null` = 1, 3) · [resoconto 30/11](../resoconti-chat/2026-11-30-lab-scripting-01-2.md) · 01/12 · [resoconto 01/12](../resoconti-chat/2026-12-01-esercitazioni-step5-7.md) · [Capitolo 14](14-storage-dischi-partizioni-lvm.md)

**make e `Makefile`**

- **Nome:** *make*, «fare, costruire» (germanico, senza radice latina).
- **Cosa indica:** programma che legge nel `Makefile` quali pezzi compilare, in quale ordine e con quali comandi.
- **Manuale:** `man make` (da verificare sulla VM)
- **Incontrato:** 22/12/2026, [Lezione 01 di track1Vagrant](../../studio/lezioni/track1Vagrant/01-vagrant.md), problema 2 · [resoconto](../resoconti-chat/2026-12-22-ripasso.md) · [Capitolo 34](34-vagrant-docker.md)

**man** (pagine di manuale)

- **Nome:** abbreviazione di *manual*, dal latino *manualis*, «che si tiene in mano» (*manus*).
- **Cosa indica:** il programma che mostra le pagine del manuale installate sul sistema, l'unica documentazione disponibile all'esame EX200. Le pagine sono file compressi in `/usr/share/man/manN/nome.N.gz`, divise in sezioni; senza numero, `man` segue l'ordine della riga `SECTION` di `/etc/man_db.conf` (`1 n l 8 3 0 2 5 4 9 6 7`), scavalcabile indicando la sezione, con `-S` o con la variabile `MANSECT`. `MANPATH` (e `-M`) indica invece in quali cartelle cercare. Dentro `man` si cerca con `/parola`. Le pagine delle sezioni 2, 3, 5 e 7 stanno nel pacchetto `man-pages`.
- **Manuale:** `man man` › *DESCRIZIONE*, riga 26 (cerca `tabella`)
- **Incontrato:** 16/11/2026, test d'ingresso, domande 8–10 · [test d'ingresso](../test/2026-11-16-test-ingresso-settimana-6.md) · [resoconto 16/11](../resoconti-chat/2026-11-16-test-ingresso-2.md) · [Capitolo 03](03-shell-strumenti-essenziali.md) · compare anche in quasi tutte le lezioni, per esempio: [Lezione 01 di adminLinux](../../studio/lezioni/adminLinux/01-orientarsi.md)

**maschera di rete** (`/24`)

- **Nome:** *maschera* dall'italiano, di origine incerta (vedi *umask*): copre una parte dell'indirizzo. In inglese *netmask* o *prefix*.
- **Cosa indica:** il numero dopo la `/` di un indirizzo IPv4: quanti bit, da sinistra, identificano la **rete**. Con `/24` i primi tre numeri: `10.0.2.15` e `10.0.2.3` stanno nella stessa sottorete `10.0.2.0/24`; l'indirizzo con tutti i bit della parte macchina a 1 (`10.0.2.255`) è il broadcast. Il calcolo completo (subnetting) è ancora da trattare.
- **Manuale:** `man 8 ip-address` › *DESCRIPTION* › *ip address add - add new protocol address*, riga 72 (cerca `prefix length`)
- **Incontrato:** 10/12/2026, Step 5 delle esercitazioni · [resoconto 10/12](../resoconti-chat/2026-12-10-esercitazioni-step5.md) · [Capitolo 16](16-fondamenti-networking.md)

**MBR** (*Master Boot Record*)

- **Nome:** «registro di avvio principale». *Master* dal latino *magister*, «maestro»; *boot* da *bootstrap* (vedi *GRUB*); *record* dal latino *recordari*, «ricordare» (*cor*, «cuore»).
- **Cosa indica:** lo schema storico della tabella delle partizioni: occupa il **settore 0** del disco (512 byte) con 446 byte di codice di avvio, la tabella (4 voci da 16 byte) e la firma `55 AA`. Per questo nessuna partizione può iniziare dal settore 0. Limiti: 4 partizioni primarie (oltre si usano estesa e logiche) e 2 TiB (2³² settori × 512 byte). Lo sostituisce GPT.
- **Manuale:** `man 8 fdisk` › *DISK LABELS*, riga 209 (cerca `DOS-type (MBR)`)
- **Incontrato:** 25/11/2026, dove sono scritte le partizioni · [resoconto 25/11](../resoconti-chat/2026-11-25-partizioni.md) · 26/11 (correzioni alla Admin Guide) · [resoconto 26/11, Admin Guide](../resoconti-chat/2026-11-26-confronto-admin-guide.md) · 01/12 (VM Debian) · [resoconto 01/12](../resoconti-chat/2026-12-01-esercitazioni-step5-7.md) · [Capitolo 14](14-storage-dischi-partizioni-lvm.md) · compare anche in: [Lezione 08 di adminLinux](../../studio/lezioni/adminLinux/08-dischi-lvm.md)

**metacarattere** (*metacharacter*)

- **Nome:** dal greco *metá*, «oltre, sopra», più *carattere*. È un carattere che non fa parte del testo, ma dice qualcosa sulla struttura della riga.
- **Cosa indica:** per bash, i caratteri che separano le parole: spazio, tab, a capo, e anche `|`, `&`, `;`, `(`, `)`, `<`, `>`. Fuori dalle virgolette, una sequenza di spazi vale come un solo separatore e viene scartata.
- **Manuale:** `man bash` › *DEFINITIONS*, riga 226 (cerca `metacharacter`)
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 (`echo ciao      mondo`) · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

**metadati**

- **Nome:** dal greco *metá*, «oltre, sopra», + latino *data*, «cose date»: dati che descrivono altri dati.
- **Cosa indica:** in un file system, le informazioni **sul** file (tipo, permessi, proprietario, date, blocchi: il contenuto dell'inode), distinte dal contenuto; `tar` ne salva una copia ma crea inode nuovi all'estrazione. In un repository di pacchetti, il **catalogo** di ciò che contiene (nomi, versioni, dipendenze, elenco dei file), che `dnf` conserva in cache in `/var/cache/dnf`.
- **Incontrato:** 16/11/2026, test d'ingresso, domande 7 e 10 · [test d'ingresso](../test/2026-11-16-test-ingresso-settimana-6.md) · [resoconto 16/11](../resoconti-chat/2026-11-16-test-ingresso-2.md) · 18/11 · [resoconto 18/11](../resoconti-chat/2026-11-18-file-system-directory.md) · [Capitolo 03](03-shell-strumenti-essenziali.md) · [Capitolo 04](04-file-system-inode-link.md) · [Capitolo 07](07-gestione-pacchetti.md)

**mkdir**

- **Nome:** *make directory*, «crea cartella»; *make* è germanica, *directory* dal latino *dirigere*, «dirigere, ordinare».
- **Cosa indica:** crea cartelle con la system call `mkdir()`, che crea solo l'ultimo pezzo del percorso. `-p` (*parents*, «genitori») crea anche tutti i livelli mancanti e non dà errore se la cartella esiste già. Manuale: `man mkdir`.
- **Manuale:** `man mkdir` › *DESCRIPTION*, riga 18 (cerca `-p,`)
- **Incontrato:** 09/12/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 3 · [resoconto](../resoconti-chat/2026-12-07-lab-scripting-01.md).

**mkfs**

- **Nome:** *make file system*, «crea un file system»; *make* è germanica.
- **Cosa indica:** la famiglia di comandi (`mkfs.xfs`, `mkfs.ext4`…) che «formatta» una partizione o un volume logico: ci scrive le strutture **vuote** del file system (superblocco, tabelle, registro dei blocchi). Su un dispositivo che inizia al settore 0 del disco sovrascriverebbe la tabella delle partizioni. `fdisk` crea dispositivi; `mkfs`, `mkswap` e `pvcreate` ci scrivono un **formato**.
- **Manuale:** `man 8 mkfs` › *DESCRIPTION*, riga 13 · `man 8 mkfs.xfs` › *DESCRIPTION*, riga 15
- **Incontrato:** 25/11/2026 · [resoconto 25/11](../resoconti-chat/2026-11-25-partizioni.md) · 26/11 · [resoconto 26/11, Admin Guide](../resoconti-chat/2026-11-26-confronto-admin-guide.md) · 01/12 · [resoconto 01/12](../resoconti-chat/2026-12-01-esercitazioni-step5-7.md) · [Capitolo 04](04-file-system-inode-link.md) · [Capitolo 14](14-storage-dischi-partizioni-lvm.md) · compare anche in: [Lezione 08 di adminLinux](../../studio/lezioni/adminLinux/08-dischi-lvm.md)

**modello a strati** (TCP/IP)

- **Nome:** *strato* dal latino *stratum*, «ciò che è disteso», da *sternere*, «stendere». *Incapsulamento* dal latino *capsula*, «piccola scatola».
- **Cosa indica:** il modo di descrivere la rete come quattro strati, ognuno con il suo indirizzo: **applicazione** (HTTP, SSH, DNS), **trasporto** (TCP, UDP: la porta, cioè quale programma), **rete** (IP, ICMP: l'indirizzo IP, cioè quale macchina), **collegamento** (Ethernet: il MAC). Ogni strato aggiunge la sua «busta» ai dati (*incapsulamento*) e quello corrispondente dall'altra parte la toglie. `ping` lavora allo strato di rete e non sa niente delle porte.
- **Incontrato:** 10/12/2026, Step 5 delle esercitazioni · [Capitolo 16](16-fondamenti-networking.md)

**modulo del kernel**

- **Nome:** dal latino *modulus*, «piccola misura», diminutivo di *modus*.
- **Cosa indica:** codice che si carica nel kernel acceso per aggiungergli una capacità (un file system, un driver). Funziona solo con il kernel per cui è compilato. `modinfo` legge un modulo sul disco, `lsmod` elenca quelli caricati.
- **Manuale:** `man lsmod`, `man modinfo` (da verificare sulla VM)
- **Incontrato:** 22/12/2026, [Lezione 01 di track1Vagrant](../../studio/lezioni/track1Vagrant/01-vagrant.md), problema 2 · [resoconto](../resoconti-chat/2026-12-22-ripasso.md) · [Capitolo 34](34-vagrant-docker.md)

**montare** (*mount*) e **punto di montaggio**

- **Nome:** dal latino volgare *montare*, «salire», da *mons*, «monte»: mettere sopra, agganciare. *Mount point*, «punto di montaggio» (*point* dal latino *punctum*).
- **Cosa indica:** agganciare un file system a una cartella dell'**unico albero** che parte da `/`: da quel momento la cartella (il punto di montaggio) mostra il contenuto di quel file system. Sulla VM `/boot` è un file system separato, `/home` no (è una cartella del file system di `/`); il campo `Device:` di `stat` lo rivela. Le opzioni di montaggio (`relatime`, `noexec`…) valgono per tutto il file system. Al boot i montaggi si leggono da `/etc/fstab`. Comando: `mount`.
- **Manuale:** `man 8 mount` › *DESCRIPTION*, riga 26 (cerca `serves to attach`)
- **Incontrato:** 16/11/2026, test d'ingresso (smontare `/home`) · [resoconto 16/11](../resoconti-chat/2026-11-16-test-ingresso-2.md) · 18/11 (`/home` non è separata) · [resoconto 18/11](../resoconti-chat/2026-11-18-file-system-directory.md) · 01/12 (file system separati) · [resoconto 01/12](../resoconti-chat/2026-12-01-esercitazioni-step5-7.md) · [Capitolo 04](04-file-system-inode-link.md) · [Capitolo 14](14-storage-dischi-partizioni-lvm.md) · compare anche in: [Lezione 08 di adminLinux](../../studio/lezioni/adminLinux/08-dischi-lvm.md)

## N

**NAT**

- **Nome:** *Network Address Translation*, traduzione degli indirizzi di rete. *Address* dal francese *adresser*, latino *ad* + *directiare* (*dirigere*); *translation* dal latino *translatio*, «trasporto»; *network* è germanica.
- **Cosa indica:** un router riscrive gli indirizzi dei pacchetti, così più macchine escono su internet con un solo indirizzo. In VirtualBox: «NAT» = un router privato per ogni VM, isolate tra loro; «Rete con NAT» = router condiviso, le VM si vedono.
- **Incontrato:** 10/12/2026, Step 5 delle esercitazioni · [Capitolo 16](16-fondamenti-networking.md) · [resoconto](../resoconti-chat/2026-12-10-esercitazioni-step5.md)

**nc (netcat)**

- **Nome:** *net* + *cat*: `cat` per la rete; originale del 1995 (*Hobbit*). *Net* è germanica; `cat` viene da *concatenate*, dal latino *catena*.
- **Cosa indica:** legge e scrive attraverso connessioni TCP/UDP: client (`nc host porta`) o server (`-l`); il codice di uscita dice se la connessione è riuscita. Versioni diverse: `ncat` su Rocky, `nc.traditional` o `nc.openbsd` su Debian, con opzioni diverse.
- **Manuale:** `man ncat` › *DESCRIPTION*, riga 9
- **Incontrato:** 10/12/2026, Step 5 delle esercitazioni · [resoconto](../resoconti-chat/2026-12-10-esercitazioni-step5.md) · [Capitolo 16](16-fondamenti-networking.md)

**NEVRA** ed **epoch**

- **Nome:** sigla di *Name, Epoch, Version, Release, Architecture*. *Epoch* dal greco *epochḗ*, «arresto, punto fermo» (da *epéchein*, «trattenere»): un punto da cui si ricomincia a contare. *Version* dal latino *versio* (*vertere*, «volgere»); *release* dal francese antico *relaisser*, latino *relaxare*, «allentare»; *architecture* dal greco *architéktōn*, «capo costruttore».
- **Cosa indica:** il nome completo di un pacchetto RPM, per esempio `man-pages-6.04-10.el9_8.noarch`: nome, versione (di chi scrive il software), release (quante volte la distribuzione l'ha ricostruito; `el9_8` = Enterprise Linux 9.8), architettura (`x86_64`, `noarch`). L'**epoch** (`libpcap-14:1.10.0-…`) è un contatore che vince su tutto il resto nel confronto fra versioni: serve quando cambia lo schema di numerazione. Se manca vale 0.
- **Manuale:** `man 8 dnf` › *SPECIFYING PACKAGES* › *NEVRA Matching*, riga 1939
- **Incontrato:** 26/11/2026, output di `dnf install` · [Capitolo 07](07-gestione-pacchetti.md)

**nproc**

- **Nome:** *number of processing units*, «numero di unità di elaborazione»; *number* dal latino *numerus*, *processing* da *procedere*, «andare avanti».
- **Cosa indica:** stampa il numero di CPU logiche disponibili al processo corrente (`--all`: tutte quelle installate). Manuale: `man nproc`.
- **Manuale:** `man nproc` › *DESCRIPTION*, riga 9
- **Incontrato:** 07/12/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 1 · [resoconto](../resoconti-chat/2026-12-07-lab-scripting-01.md).

**NUL** (`\0`)

- **Nome:** abbreviazione di *null*, dal latino *nullus*, «nessuno».
- **Cosa indica:** il byte che vale 0. Non ha un disegno, per questo `od -c` lo scrive `\0`. Non è la cifra `0` (che vale 48) e non è un byte mancante: è un byte vero, con valore zero. `/dev/zero` restituisce solo byte NUL.
- **Manuale:** `man 7 ascii` › *DESCRIPTION*, riga 18 (cerca `000`)
- **Incontrato:** 30/11/2026, `head -c 5 /dev/zero | od -c` · [resoconto](../resoconti-chat/2026-11-30-lab-scripting-01-2.md).

## O

**od**

- **Nome:** *octal dump*, «scarico in ottale»: in origine mostrava i byte in base 8 (*octal*, dal latino *octo*, «otto»).
- **Cosa indica:** mostra il contenuto di un file byte per byte, anche i caratteri invisibili. `od -c` li mostra come caratteri (`\n` per l'a capo). Ogni riga inizia con un **offset** (posizione del primo byte della riga, in ottale) seguito da al massimo 16 byte; l'ultima riga contiene solo l'offset finale, cioè la dimensione del file (stesso valore di `wc -c`, in ottale). Il numero di righe di `od` non coincide né con i byte né con le righe del file.
- **Manuale:** `man od` › *DESCRIPTION*, riga 11
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

**offset**

- **Nome:** inglese, «spostamento, compensazione» (*off* + *set*, germanico).
- **Cosa indica:** la posizione di un byte contata dall'inizio del file, a partire da 0.
- **Manuale:** `man od` › *DESCRIPTION*, riga 28 (cerca `-A,`)
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

**O_TRUNC** (troncare)

- **Nome:** `O_` = opzione di *open*, la richiesta al kernel per aprire un file; *TRUNC* da *truncate*, «troncare», dal latino *truncare*, «mozzare».
- **Cosa indica:** aprendo un file in scrittura con questa opzione, se il file esiste il kernel ne porta la lunghezza a 0 e libera i blocchi; **inode e nome restano gli stessi**. È quello che fa bash con `>`. Scritto da solo (`> file`, senza comando) apre, tronca e richiude: è il modo per svuotare un file che un altro processo tiene aperto.
- **Manuale:** `man 2 open` › *DESCRIPTION*, riga 65 (cerca `O_TRUNC.`)
- **Incontrato:** 30/11/2026, svuotamento di `~/lab.log` con `> ~/lab.log` (inode 16926142 prima e dopo) · [resoconto](../resoconti-chat/2026-11-30-lab-scripting-01-2.md) · 16/11/2026, `sort f > f` svuota il file · [test d'ingresso](../test/2026-11-16-test-ingresso-settimana-6.md) · [Capitolo 03](03-shell-strumenti-essenziali.md)

**ottale** (*octal*)

- **Nome:** dal latino *octo*, «otto».
- **Cosa indica:** la numerazione in base 8 (cifre 0–7): `20` ottale = 16 decimale. La usa `od` per gli offset.
- **Manuale:** `man od` › *DESCRIPTION*, riga 28 (cerca `-A,`)
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

## P

**pacchetto** (RPM)

- **Nome:** *pacchetto*, diminutivo di *pacco*, dal medio olandese *pak* (germanica); in inglese *package*. RPM in origine era *Red Hat Package Manager*, oggi *RPM Package Manager* (una sigla che contiene sé stessa).
- **Cosa indica:** un archivio con i file di un programma (eseguibili, librerie, configurazione, documentazione) più le informazioni per installarlo: nome completo (NEVRA), dipendenze (`Requires:`), raccomandazioni (`Recommends:`), elenco dei file, scriptlet. `rpm -ql nome` elenca i file di un pacchetto installato, `rpm -qf file` dice a quale pacchetto appartiene un file. Lo installa `dnf`; il database dei pacchetti installati è quello di RPM.
- **Manuale:** `man 8 rpm` › *DESCRIPTION* › *PACKAGE QUERY OPTIONS*, riga 598 (cerca `-l, --list`)
- **Incontrato:** 16/11/2026, test d'ingresso, domanda 10 · [test d'ingresso](../test/2026-11-16-test-ingresso-settimana-6.md) · [resoconto 16/11](../resoconti-chat/2026-11-16-test-ingresso-2.md) · 26/11 · [resoconto 26/11, scripting](../resoconti-chat/2026-11-26-lezioni-scripting.md) · [Capitolo 07](07-gestione-pacchetti.md) · compare anche in: [Lezione 14 di adminLinux](../../studio/lezioni/adminLinux/14-software.md)

**padre** e **figlio** (processi; *parent*, *child*)

- **Nome:** *parent* dal latino *parens*, «genitore», da *parere*, «generare»; *child* è germanico.
- **Cosa indica:** il processo che ne crea un altro è il padre, quello creato è il figlio. Il figlio riceve una **copia** di ambiente e cartella di lavoro: le modifiche scendono dal padre al figlio, mai al contrario. La variabile `PPID` (*Parent PID*) contiene il PID del padre.
- **Manuale:** `man 2 fork` › *DESCRIPTION*, riga 14
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

**page cache**

- **Nome:** *page*, «pagina» (latino *pagina*); *cache* dal francese *cacher*, «nascondere», a sua volta dal latino volgare *coacticare*, «stringere insieme»: un deposito nascosto, a portata di mano.
- **Cosa indica:** la memoria in cui il kernel tiene copie dei file in pezzi da 4 KiB (le *pagine*), ognuno collegato a un blocco sul disco: le letture successive non toccano il disco. I dati dei file regolari passano sempre da qui; per questo in XFS un file regolare, anche di pochi byte, ha sempre almeno un blocco, mentre directory e link simbolici piccoli possono stare dentro l'inode. `free` la conta in `buff/cache`.
- **Incontrato:** 18/11/2026, directory shortform di XFS · [resoconto 18/11](../resoconti-chat/2026-11-18-file-system-directory.md) · [Capitolo 04](04-file-system-inode-link.md)

**PAM** (*Pluggable Authentication Modules*)

- **Nome:** «moduli di autenticazione collegabili». *Pluggable* da *plug*, «spina» (germanico); *authentication* dal greco *authentikós*, «autentico, che viene dall'autore stesso».
- **Cosa indica:** il sistema che gestisce login e autenticazione su Linux, a moduli. `pam_env` (sezione 8, file `pam_env.so`) imposta le variabili d'ambiente al login leggendo `/etc/environment`: non è un comando della shell.
- **Manuale:** `man 8 pam` › *DESCRIPTION*, riga 6
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 (trovato con `apropos "environment variable"`) · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

**parametri posizionali** (*positional parameters*)

- **Nome:** *posizionale* perché si riconoscono dalla posizione, cioè dal numero d'ordine; dal latino *positio*, da *ponere*, «porre».
- **Cosa indica:** `$1`, `$2`, … sono il primo, il secondo, … argomento passato a uno script (la lista `argv` vista dall'interno). Per questo i nomi di variabile non possono iniziare con una cifra. Attenzione: `$10` è `$1` seguito da `0`; il decimo argomento si scrive `${10}`.
- **Manuale:** `man bash` › *PARAMETERS* › *Positional Parameters*, riga 731
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 (annunciati) · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md); 07/12/2026, problema 2: `$#` li conta ma è un parametro **speciale**; `$0` (nome dello script) non è un posizionale.

**parola** (*word*, anche *token*)

- **Nome:** dal latino *parabola*, «paragone, discorso», dal greco *parabolḗ*. *Token* in inglese vuol dire «gettone, segno» (germanica): un pezzo che vale come unità.
- **Cosa indica:** ognuno dei pezzi in cui bash divide la riga. La prima parola è il comando, le altre diventano argomenti.
- **Manuale:** `man bash` › *DEFINITIONS*, riga 221 (cerca `word`)
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

**parser**

- **Nome:** dall'inglese *to parse*, «analizzare grammaticalmente», che viene dal latino *pars orationis*, «parte del discorso».
- **Cosa indica:** la parte di bash che legge la riga, decide dove finisce ogni parola e quali caratteri sono speciali (virgolette, `$`, `\`, metacaratteri).
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

**partizione**

- **Nome:** dal latino *partitio*, da *partire*, «dividere in parti».
- **Cosa indica:** un **intervallo contiguo** di blocchi di un disco, trattato come un dispositivo a sé (`sda1`, `sda2`…) con i blocchi numerati di nuovo da 0. Il kernel ne conosce due numeri: l'**inizio**, per tradurre (blocco 100 di `sda2` = blocco 1100 di `sda`, se `sda2` inizia a 1000), e la **dimensione**, per proteggere le altre partizioni (una richiesta oltre la fine riceve un errore di I/O). Stanno scritti nella tabella delle partizioni. È gestita dallo stesso driver del disco (stesso major, minor diverso). Una partizione senza punto di montaggio può essere usata da LVM o dalla swap.
- **Manuale:** `man 8 fdisk` › *DESCRIPTION*, riga 16
- **Incontrato:** 19/11/2026 · [resoconto 19/11](../resoconti-chat/2026-11-19-lezione-file-system.md) · 25/11 (definizione, inizio e dimensione) · [resoconto 25/11](../resoconti-chat/2026-11-25-partizioni.md) · 01/12 (schemi delle VM) · [resoconto 01/12](../resoconti-chat/2026-12-01-esercitazioni-step5-7.md) · [Capitolo 14](14-storage-dischi-partizioni-lvm.md) · compare anche in: [Lezione 08 di adminLinux](../../studio/lezioni/adminLinux/08-dischi-lvm.md)

**partizione primaria, estesa e logica**

- **Nome:** *primaria* dal latino *primarius*, «di primo grado»; *estesa* dal latino *extendere*; *logica* dal greco *logikós*. EBR = *Extended Boot Record*.
- **Cosa indica:** il modo di superare le 4 voci della tabella MBR. Le **primarie** sono le voci del settore 0 (numeri 1–4); una di queste può essere **estesa**, cioè un contenitore; dentro l'estesa ci sono le **logiche**, descritte da una catena di EBR e numerate da **5**. Con GPT la distinzione non esiste. «Logico» ha più significati da non confondere: partizione logica (MBR), volume logico (LVM), settore logico (disco).
- **Manuale:** `man 8 fdisk` › *DISK LABELS*, riga 212 (cerca `primary`)
- **Incontrato:** 25/11/2026, le partizioni logiche esistono per via dei settori logici? · [resoconto 25/11](../resoconti-chat/2026-11-25-partizioni.md) · 26/11 · [resoconto 26/11, Admin Guide](../resoconti-chat/2026-11-26-confronto-admin-guide.md) · 01/12 (VM Debian) · [resoconto 01/12](../resoconti-chat/2026-12-01-esercitazioni-step5-7.md) · compare anche in: [Lezione 08 di adminLinux](../../studio/lezioni/adminLinux/08-dischi-lvm.md)

**passphrase**

- **Nome:** *pass phrase*, «frase d'accesso»: come una password, ma può essere una frase intera. *Pass* dal latino *passus*, «passo»; *phrase* dal greco *phrásis*, «modo di dire».
- **Cosa indica:** cifra la chiave privata SSH sul disco: senza, chi copia il file non lo può usare. Si chiede ogni volta che la chiave serve, a meno che non sia già decifrata in `ssh-agent`.
- **Manuale:** `man ssh-keygen` › *DESCRIPTION*, riga 44 (cerca `passphrase`)
- **Incontrato:** 14/12/2026, Step 6 · [resoconto 14/12](../resoconti-chat/2026-12-14-esercitazioni-step6-7.md) · [Capitolo 26](26-ssh.md)

**passwd** (file, `/etc/passwd`)

- **Nome:** *password*: *pass*, «passaggio» (latino *passus*, «passo»), + *word*, «parola» (germanica). Il file ha questo nome perché in origine conteneva anche le password.
- **Cosa indica:** l'elenco degli utenti, leggibile da tutti: una riga per utente, campi separati da `:` (nome, `x`, UID, GID, commento, home, shell di login). La `x` dice che la password sta in `/etc/shadow`. `ls -l` lo usa per tradurre gli UID dell'inode in nomi. Formato: `man 5 passwd`, diverso dal comando `passwd(1)`.
- **Manuale:** `man 5 passwd` › *DESCRIPTION*, riga 7
- **Incontrato:** 16/11/2026, test d'ingresso, domande 8 e 9 · [test d'ingresso](../test/2026-11-16-test-ingresso-settimana-6.md) · [resoconto 16/11](../resoconti-chat/2026-11-16-test-ingresso-2.md) · 19/11 (esercizi di `awk`) · [resoconto 19/11](../resoconti-chat/2026-11-19-lezione-file-system.md) · [Capitolo 03](03-shell-strumenti-essenziali.md) · [Capitolo 04](04-file-system-inode-link.md) · [Capitolo 08](08-utenti-gruppi-password.md) · compare anche in: [Lezione 06 di adminLinux](../../studio/lezioni/adminLinux/06-utenti-gruppi.md) · [Lezione 02 di scripting](../../studio/lezioni/scripting/02-decisioni.md)

**passwd** e **chpasswd** (comandi)

- **Nome:** `passwd` da *password*; `chpasswd` = *change passwords*, «cambia le password» (*change* dal latino tardo *cambiare*).
- **Cosa indica:** `passwd` cambia la password di **un** utente in modo interattivo (senza argomenti la propria; da root, quella dell'utente indicato). `chpasswd` legge righe `nome:password` dallo standard input e aggiorna **molti utenti insieme**: è pensato per gli script, con una redirezione o una pipe. Entrambi scrivono in `/etc/shadow` l'hash, mai la password.
- **Manuale:** `man 1 passwd` › *DESCRIPTION*, riga 11 · `man 8 chpasswd` › *DESCRIZIONE*, riga 10
- **Incontrato:** 16/11/2026, test d'ingresso, domanda 8 · [test d'ingresso](../test/2026-11-16-test-ingresso-settimana-6.md) · [resoconto 16/11](../resoconti-chat/2026-11-16-test-ingresso-2.md) · [Capitolo 03](03-shell-strumenti-essenziali.md) · [Capitolo 08](08-utenti-gruppi-password.md) · compare anche in: [Lezione 01 di adminLinux](../../studio/lezioni/adminLinux/01-orientarsi.md)

**percorso assoluto** (*absolute path*)

- **Nome:** *assoluto*, dal latino *absolutus*, «sciolto, che non dipende da altro».
- **Cosa indica:** un percorso che parte dalla radice `/` e quindi vale da qualunque cartella ti trovi, per esempio `/home/dnasso`. Il contrario è il percorso relativo, che parte dalla cartella corrente.
- **Manuale:** `man 7 path_resolution` › *DESCRIPTION* › *Step 2: walk along the path*, riga 35
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 (valore di `$HOME`) · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

**PID** (*Process IDentifier*)

- **Nome:** «identificatore del processo»; *process* dal latino *processus*, «avanzamento»; *identifier* dal latino *idem*, «lo stesso».
- **Cosa indica:** il numero che il kernel assegna a ogni processo quando lo crea, unico fra i processi in esecuzione. `$$` contiene il PID della shell; una nuova `bash` lanciata dentro la shell ha un PID diverso (es. 3667 → 3736), perché è un nuovo processo.
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md) · 17/11/2026, `$$` e `/proc/$$` · [resoconto 17/11](../resoconti-chat/2026-11-17-esercizi-cap04.md)

**pipe** `|`

- **Nome:** inglese, «tubo» (dal latino tardo *pipa*, da *pipare*, «pigolare»: in origine un flauto, poi qualsiasi tubo).
- **Cosa indica:** collega lo standard output di un comando allo standard input del successivo: `help -d '*' | grep 'var'`.
- **Manuale:** `man bash` › *SHELL GRAMMAR* › *Pipelines*, riga 256
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md) · [Capitolo 03](03-shell-strumenti-essenziali.md) · 16/11/2026, test d'ingresso, domanda 3 · [test d'ingresso](../test/2026-11-16-test-ingresso-settimana-6.md) · [resoconto 16/11, piano](../resoconti-chat/2026-11-16-organizzazione-piano.md)

**porta (TCP)**

- **Nome:** dal latino *porta*.
- **Cosa indica:** numero da 1 a 65535 che identifica, su una macchina, il programma a cui consegnare i dati: un servizio ascolta su una porta (22 SSH, 80 HTTP); il client usa una porta effimera scelta dal kernel.
- **Manuale:** `man 5 services` › *DESCRIPTION*, riga 6
- **Incontrato:** 10/12/2026, Step 5 delle esercitazioni · [Capitolo 16](16-fondamenti-networking.md) · [resoconto](../resoconti-chat/2026-12-10-esercitazioni-step5.md)

**POSIX** (*Portable Operating System Interface*)

- **Nome:** «interfaccia portabile per sistemi operativi»; *portable* dal latino *portare*. La *X* richiama Unix.
- **Cosa indica:** lo standard che descrive comandi e comportamenti comuni ai sistemi di tipo Unix, perché programmi e script funzionino su sistemi diversi. Richiede, per esempio, che anche `cd` esista come file eseguibile (`/usr/bin/cd`).
- **Manuale:** `man 7 standards` › *DESCRIPTION*, riga 138 (cerca `POSIX.1-2001,`)
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

**printenv**

- **Nome:** *print environment*, «stampa l'ambiente». *Print* viene dal francese antico *preinte*, «impronta», dal latino *premere*, «premere» (la stampa preme i caratteri sulla carta).
- **Cosa indica:** il comando che stampa l'ambiente che ha ricevuto; `printenv NOME` stampa solo quella variabile, oppure niente se non c'è.
- **Manuale:** `man printenv` › *DESCRIPTION*, riga 9
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

**printf**

- **Nome:** *print formatted*, «stampa formattata», dalla funzione `printf` del linguaggio C. *Print* dal latino *premere* (vedi *printenv*); *format* dal latino *forma*, «forma, stampo».
- **Cosa indica:** stampa secondo un **formato**: `%s` è sostituito dall'argomento successivo, `\n` è l'a capo, il resto è copiato tale e quale (anche uno spazio in più). Non aggiunge a capo da solo. Se gli argomenti sono più dei segnaposto, **riusa il formato**: `printf '%s\n' a b c` stampa tre righe. Definito da POSIX, più prevedibile di `echo`. Manuale: `help printf`.
- **Manuale:** `man bash` › *SHELL BUILTIN COMMANDS*, riga 5168 (cerca `printf`)
- **Incontrato:** 07/12/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 1 · [resoconto](../resoconti-chat/2026-12-07-lab-scripting-01.md).

**proc** (`/proc`, procfs)

- **Nome:** da *process*, latino *processus*, «avanzamento» (vedi *processo*).
- **Cosa indica:** un **file system virtuale**: i suoi file non stanno su nessun disco, li genera il kernel al momento della lettura (`ls -l /proc/cpuinfo` mostra dimensione 0, ma `cat` stampa molte righe). Ogni processo ha la sua cartella `/proc/<PID>/`, con `fd/` (i file aperti, leggibili anche se cancellati) e `cwd` (la cartella di lavoro); `/proc/$$` è la shell corrente. Altri file: `/proc/meminfo`, `/proc/devices`.
- **Manuale:** `man 5 proc` › *DESCRIPTION*, riga 8
- **Incontrato:** 16/11/2026 · [resoconto 16/11](../resoconti-chat/2026-11-16-test-ingresso-2.md) · 17/11 (`/proc/$$/fd`) · [resoconto 17/11](../resoconti-chat/2026-11-17-esercizi-cap04.md) · 25/11 (`/proc`, `/sys`, `/etc`) · [resoconto 25/11](../resoconti-chat/2026-11-25-partizioni.md) · 15/12 · [resoconto 15/12](../resoconti-chat/2026-12-15-esercitazioni-step7.md) · [Capitolo 03](03-shell-strumenti-essenziali.md) · [Capitolo 04](04-file-system-inode-link.md) · [Capitolo 14](14-storage-dischi-partizioni-lvm.md) · compare anche in: [Lezione 20 di scripting](../../studio/lezioni/scripting/20-processi-avanzati.md)

**processo**

- **Nome:** dal latino *processus*, «avanzamento», da *procedere*, «andare avanti».
- **Cosa indica:** un programma in esecuzione. Quando bash lancia un programma su disco (es. `/usr/bin/printenv`), il kernel crea un nuovo processo e gli consegna `argv` e l'ambiente. Il processo non vede le variabili di shell di bash, solo quelle esportate.
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

**prompt**

- **Nome:** dall'inglese *to prompt*, «sollecitare, suggerire», come il suggeritore a teatro (*prompter*). Risale al latino *promptus*, «pronto, messo a disposizione», participio di *promere*, «tirare fuori»: il prompt ti dice che la shell è pronta.
- **Cosa indica:** il testo che la shell stampa quando è pronta a ricevere un comando, per esempio `[dnasso@localhost ~]$`.
- **Manuale:** `man bash` › *PROMPTING*, riga 2969
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md) · [Capitolo 03](03-shell-strumenti-essenziali.md).

**prompt secondario** (`PS2`)

- **Nome:** *Prompt String 2*, «seconda stringa di invito»; *secondary* dal latino *secundus*, «che segue»; *string* è germanica.
- **Cosa indica:** il `> ` che bash mostra quando il comando non è finito (una `\` a fine riga, virgolette aperte, `&&` in fondo) e aspetta il resto. Si esce con Ctrl+C.
- **Manuale:** `man bash` › *PARAMETERS* › *Shell Variables*, riga 1341 (cerca `PS2`)
- **Incontrato:** 09/12/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 3 · [resoconto](../resoconti-chat/2026-12-07-lab-scripting-01.md).

**provider** (Vagrant)

- **Nome:** inglese, «fornitore» (latino *providere*, «provvedere»).
- **Cosa indica:** il programma che fa girare davvero le macchine di Vagrant: qui VirtualBox.
- **Manuale:** non c'è una pagina `man`: developer.hashicorp.com/vagrant/docs/providers
- **Incontrato:** 17/12/2026, [Lezione 01 di track1Vagrant](../../studio/lezioni/track1Vagrant/01-vagrant.md), problema 0 · [resoconto](../resoconti-chat/2026-12-17-ripasso.md) · [Capitolo 34](34-vagrant-docker.md)

**provisioner** (Vagrant)

- **Nome:** da *to provision*, «rifornire», dal latino *providere*, «provvedere» (*pro*, «avanti» + *videre*, «vedere»).
- **Cosa indica:** ciò che configura la macchina dopo l'avvio. Quello `shell` copia uno script nella VM e lo lancia come `root`; parte alla creazione della macchina o con `vagrant provision`.
- **Manuale:** non c'è una pagina `man`: `vagrant provision -h`
- **Incontrato:** 28/12/2026, [Lezione 01 di track1Vagrant](../../studio/lezioni/track1Vagrant/01-vagrant.md), problema 3 · [resoconto](../resoconti-chat/2026-12-28-ripasso-lab-vagrant.md) · [Capitolo 34](34-vagrant-docker.md)

**ps**

- **Nome:** *process status*, «stato dei processi»: *processus*, «avanzamento», e *status*, «condizione».
- **Cosa indica:** stampa l'elenco dei processi. Senza opzioni solo quelli del terminale corrente; `-o` (*output*) sceglie le colonne (`pid`, `ppid`, `comm`…). Manuale: `man ps`, con la sezione EXAMPLES.
- **Manuale:** `man ps` › *DESCRIPTION*, riga 9
- **Incontrato:** 07/12/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0, «Dopo» · [resoconto](../resoconti-chat/2026-12-07-lab-scripting-01.md).

**PS4**

- **Nome:** *Prompt String 4*, «quarta stringa di invito» (*prompt* dal latino *promptus*; *string* germanica).
- **Cosa indica:** il prefisso delle righe di `bash -x`, di serie `+ `. Il primo carattere viene ripetuto per ogni livello di annidamento.
- **Manuale:** `man bash` › *PARAMETERS* › *Shell Variables*, riga 1345 (cerca `PS4`)
- **Incontrato:** 09/12/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 4 · [resoconto](../resoconti-chat/2026-12-07-lab-scripting-01.md).

**pseudo-terminale** (*pty*, *pseudo-terminal*)

- **Nome:** dal greco *pseudḗs*, «falso». *pty* sta per *pseudo-teletype*: i primi terminali erano telescriventi (*teletype*, da cui la sigla `tty`).
- **Cosa indica:** un terminale finto creato dal kernel, che un programma può usare come se fosse uno vero. `script`, `ssh` e le finestre del terminale lo usano per far girare la shell. Si vede come `/dev/pts/0`, `/dev/pts/1`…
- **Manuale:** `man 7 pty` › *DESCRIPTION*, riga 6
- **Incontrato:** 27/11/2026, preparazione del log della sessione · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md) · [Capitolo 03](03-shell-strumenti-essenziali.md) · 17/11/2026, `/dev/pts/0` in `/proc/$$/fd` · [resoconto 17/11](../resoconti-chat/2026-11-17-esercizi-cap04.md)

**pwd**

- **Nome:** *print working directory*, «stampa la cartella di lavoro». *Print* dal latino *premere*; *working* germanica; *directory* dal latino *dirigere*.
- **Cosa indica:** stampa la cartella di lavoro della shell.
- **Manuale:** `man bash` › *SHELL BUILTIN COMMANDS*, riga 5239 (cerca `pwd`)
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

## Q

**quiet** (opzione `-q`)

- **Nome:** inglese, «silenzioso», dal latino *quietus*, «tranquillo, a riposo».
- **Cosa indica:** un'opzione comune a molti comandi, che sopprime i messaggi non essenziali. In `script -q` toglie i messaggi di avvio e di chiusura.
- **Manuale:** `man script` › *OPTIONS*, riga 130 (cerca `-q,`)
- **Incontrato:** 27/11/2026, preparazione del log della sessione · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

**quote removal** (rimozione delle virgolette)

- **Nome:** inglese *quote*, «virgoletta», e *removal*, «rimozione». *Quote* viene dal latino medievale *quotare*, «numerare» (i capitoli di un testo, per citarli), da *quot*, «quanti»: da «citare un passo» è passato ai segni che racchiudono una citazione. *Removal* viene dal latino *removere*, «spostare via».
- **Cosa indica:** l'ultimo passo con cui bash prepara una riga: toglie le virgolette e i `\` che hanno fatto il loro lavoro, prima di lanciare il comando. Per questo `echo "ciao"` stampa `ciao` senza virgolette: `echo` non le riceve mai. Manuale: `man bash`, sezione EXPANSION, sottosezione *Quote Removal*.
- **Manuale:** `man bash` › *EXPANSION* › *Quote Removal*, riga 2091
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

## R

**radix** (`od --address-radix`, `-A`)

- **Nome:** latino *radix*, «radice». In matematica è la **base** di un sistema di numerazione: il numero di cifre disponibili (8 in ottale, 10 in decimale, 16 in esadecimale).
- **Cosa indica:** in `od`, `--address-radix=RADIX` (forma breve `-A`) sceglie in che base scrivere la colonna degli offset: una sola lettera fra `d` (decimale), `o` (ottale, predefinito), `x` (esadecimale), `n` (nessun offset). Non cambia come vengono mostrati i byte: quello lo decidono opzioni come `-c` o `-i`.
- **Manuale:** `man od` › *DESCRIPTION*, riga 28 (cerca `-A,`)
- **Incontrato:** 30/11/2026, `od -c --address-radix=d /tmp/prova` → offset 0000000, 0000016, 0000020 · [resoconto](../resoconti-chat/2026-11-30-lab-scripting-01-2.md).

**readlink -f**

- **Nome:** *read link*, «leggi il collegamento» (germaniche); `-f` risolve tutta la catena (forma canonica, dal greco *kanṓn*, «regola»).
- **Cosa indica:** stampa il file finale a cui porta una catena di link simbolici. Manuale: `man readlink`.
- **Manuale:** `man readlink` › *DESCRIPTION*, riga 15 (cerca `-f,`)
- **Incontrato:** 10/12/2026, Step 5 delle esercitazioni · [resoconto](../resoconti-chat/2026-12-10-esercitazioni-step5.md) · [Capitolo 16](16-fondamenti-networking.md) · 17/12/2026, `readlink -m` per un link relativo · [resoconto 17/12](../resoconti-chat/2026-12-17-ripasso.md) · [Capitolo 04](04-file-system-inode-link.md)

**redirezione** (`>`, `>>`, `<`, `2>`, `2>&1`)

- **Nome:** dal latino *re-*, «di nuovo», + *dirigere*: dirigere altrove.
- **Cosa indica:** l'istruzione con cui si dice alla shell «prima di lanciare il comando, fai puntare questo file descriptor da un'altra parte». `>` collega l'fd 1 a un file (creato o **troncato**), `>>` in aggiunta in fondo, `<` collega l'fd 0, `2>` lo stderr, `2>&1` copia nell'fd 2 la destinazione attuale dell'fd 1 (`dup2`). Le applica la shell, **prima** del comando e da sinistra a destra: per questo `sort f > f` svuota il file e `cmd 2>&1 > file` lascia gli errori a schermo. Il comando non sa niente di redirezioni.
- **Manuale:** `man bash` › *REDIRECTION*, riga 2096
- **Incontrato:** 16/11/2026, test d'ingresso, domande 1 e 2 · [test d'ingresso](../test/2026-11-16-test-ingresso-settimana-6.md) · [resoconto 16/11, piano](../resoconti-chat/2026-11-16-organizzazione-piano.md) · 30/11 (`> ~/lab.log`) · [resoconto 30/11](../resoconti-chat/2026-11-30-lab-scripting-01-2.md) · [Capitolo 03](03-shell-strumenti-essenziali.md) · [Capitolo 09](09-scripting-bash.md) · compare anche in: [Lezione 04 di adminLinux](../../studio/lezioni/adminLinux/04-redirezioni-pipe.md) · [Lezione 18 di scripting](../../studio/lezioni/scripting/18-redirezioni.md)

**redirezione ambigua** (*ambiguous redirect*)

- **Nome:** *redirect* dal latino *re-*, «di nuovo», + *dirigere*: dirigere altrove. *Ambiguous* dal latino *ambiguus*, «incerto, che va da due parti» (*ambi-*, «da due parti», + *agere*, «spingere»).
- **Cosa indica:** l'errore di bash quando la parola dopo `<` o `>` produce più parole (word splitting di una variabile con spazi senza virgolette) o nessuna: una redirezione apre un solo file. Rimedio: `< "$file"`. Manuale: `man bash`, REDIRECTION.
- **Manuale:** `man bash` › *REDIRECTION*, riga 2126 (cerca `splitting.`)
- **Incontrato:** 09/12/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 4 · [resoconto](../resoconti-chat/2026-12-07-lab-scripting-01.md).

**relatime** (opzioni di montaggio della atime)

- **Nome:** *relative atime*, «atime relativa» (*relativus*, dal latino *referre*, «riportare»): la atime si aggiorna in relazione alle altre date.
- **Cosa indica:** l'opzione di montaggio predefinita su Linux: la atime si aggiorna alla lettura solo se è più vecchia (o uguale) della mtime **o** della ctime, oppure se ha più di 24 ore. Confronta solo date: dopo un `chmod` la lettura successiva aggiorna la atime. Serve a non scrivere sull'inode a ogni lettura. Alternative: `noatime` (mai), `strictatime` (sempre).
- **Manuale:** `man 8 mount` › *FILESYSTEM-INDEPENDENT MOUNT OPTIONS*, riga 807 (cerca `relatime`)
- **Incontrato:** 16/11/2026, date dell'inode · [resoconto 16/11](../resoconti-chat/2026-11-16-test-ingresso-2.md) · 18/11 (esercizio 5 del capitolo 04) · [resoconto 18/11](../resoconti-chat/2026-11-18-file-system-directory.md) · [Capitolo 04](04-file-system-inode-link.md)

**remote** e **push** (Git)

- **Nome:** *remote* dal latino *remotus*, «allontanato» (*removere*); *push*, «spingere», dal francese *pousser*, latino *pulsare*. *Origin* dal latino *origo*, «origine».
- **Cosa indica:** un **remote** è un altro repository (per esempio su GitHub) registrato con un nome; quello da cui si è clonato, o il primo aggiunto, si chiama di solito **`origin`** (`git remote add origin git@github.com:…`). `git push` invia i commit locali al remote; `-u` (*upstream*) ricorda il collegamento fra il ramo locale e quello remoto, così i `push` successivi non hanno bisogno di argomenti.
- **Manuale:** `man git-remote` › *DESCRIPTION*, riga 22 · `man git-push` › *DESCRIPTION*, riga 15
- **Incontrato:** 19/11/2026, collegamento a GitHub · [resoconto 19/11](../resoconti-chat/2026-11-19-lezione-file-system.md) · 26/11 (clone sulla VM) · [resoconto 26/11, scripting](../resoconti-chat/2026-11-26-lezioni-scripting.md) · 17/12 · [resoconto 17/12, gitPractice](../resoconti-chat/2026-12-17-lab-gitpractice.md) · compare anche in: [Lezione 01 di gitPractice](../../studio/lezioni/gitPractice/01-merge-conflitti-storia.md)

**repository** (dei pacchetti)

- **Nome:** dal latino *repositorium*, «ripostiglio», da *reponere*, «riporre».
- **Cosa indica:** un server (o una cartella) che raccoglie pacchetti e il loro catalogo (metadati). `dnf` sa quali consultare dai file `/etc/yum.repos.d/*.repo`: ogni sezione `[id]` è un repository, attivo se ha `enabled=1`. Su Rocky 9: `baseos`, `appstream`, `extras` abilitati, `crb` no. Un file può descriverne diversi. `dnf repolist` elenca quelli abilitati.
- **Manuale:** `man 5 dnf.conf` › *DESCRIPTION*, riga 17 (cerca `define the configuration`) · `man 8 dnf` › *COMMANDS* › *Repolist Command*, riga 1294
- **Incontrato:** 16/11/2026, test d'ingresso, domanda 10 · [resoconto 16/11](../resoconti-chat/2026-11-16-test-ingresso-2.md) · 26/11 (EPEL) · [resoconto 26/11, scripting](../resoconti-chat/2026-11-26-lezioni-scripting.md) · [Capitolo 07](07-gestione-pacchetti.md) · compare anche in: [Lezione 14 di adminLinux](../../studio/lezioni/adminLinux/14-software.md)

**repository Git** (`.git/`)

- **Nome:** dal latino *repositorium*, «ripostiglio» (vedi la voce precedente).
- **Cosa indica:** la cartella `.git/` dentro un progetto, che contiene tutta la storia: i commit, i rami, la configurazione, la staging area. Si crea con `git init` (o `git clone`); i file del progetto fuori da `.git/` sono la working tree. Il nome della cartella locale può essere diverso da quello del repository su GitHub.
- **Manuale:** `man 7 gitglossary` › *DESCRIPTION*, riga 564 (cerca `A collection of refs`)
- **Incontrato:** 16/11/2026, nome della cartella del repo · [resoconto 16/11, piano](../resoconti-chat/2026-11-16-organizzazione-piano.md) · 19/11 (`git init`) · [resoconto 19/11](../resoconti-chat/2026-11-19-lezione-file-system.md) · compare anche in: [Lezione 01 di gitPractice](../../studio/lezioni/gitPractice/01-merge-conflitti-storia.md)

**restorecon**

- **Nome:** *restore context*, «ripristina il contesto». *Restore* dal latino *restaurare*; *context* da *contextus*, «intreccio».
- **Cosa indica:** rimette sui file l'etichetta SELinux prevista dalle regole per quel percorso. `-R` vale anche per il contenuto.
- **Manuale:** `man restorecon`
- **Incontrato:** 28/12/2026, [Lezione 02 di track1Vagrant](../../studio/lezioni/track1Vagrant/02-devops-everywhere.md), problema 1 · [resoconto](../resoconti-chat/2026-12-28-ripasso-lab-vagrant.md) · [Capitolo 34](34-vagrant-docker.md)

## S

**sale** (*salt*)

- **Nome:** dal latino *sal*, «sale»; l'inglese *salt*, germanica, è della stessa famiglia: si «sala» la password prima di calcolarne l'hash.
- **Cosa indica:** una stringa casuale, diversa per ogni utente, mescolata alla password prima del calcolo dell'hash e scritta in chiaro in `/etc/shadow` (`$6$sale$hash`). Così due utenti con la stessa password hanno valori diversi nel file, e chi ruba il file non può usare tabelle di hash già calcolati.
- **Manuale:** `man 5 crypt` › *DESCRIPTION*, riga 18 (cerca `salt`)
- **Incontrato:** 16/11/2026, test d'ingresso, domanda 8 · [resoconto 16/11](../resoconti-chat/2026-11-16-test-ingresso-2.md) · 14/12 · [resoconto 14/12](../resoconti-chat/2026-12-14-esercitazioni-step6-7.md) · [Capitolo 08](08-utenti-gruppi-password.md)

**script** (comando)

- **Nome:** stessa parola, nel senso di «copione»: il comando registra il copione della sessione.
- **Cosa indica:** apre una nuova shell dentro uno pseudo-terminale e scrive in un file tutto ciò che compare a schermo. Si chiude con `exit` o `Ctrl-D`. Uso nel lab: `script -f -q ~/lab.log`. Fa parte di `util-linux`. Manuale: `man script`.
- **Manuale:** `man script` › *DESCRIPTION*, riga 9
- **Incontrato:** 27/11/2026, preparazione del log della sessione · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

**script** (file)

- **Nome:** dal latino *scriptum*, «scritto». Poi è diventato il copione degli attori.
- **Cosa indica:** un file di testo con una lista di comandi, che la shell esegue in ordine.
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md) · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

**scriptlet**

- **Nome:** *script* (latino *scriptum*) + il suffisso diminutivo *-let*, dal francese *-elet*: «piccolo script».
- **Cosa indica:** piccoli script di shell contenuti in un pacchetto RPM, eseguiti prima o dopo l'installazione o la rimozione (`postinstall`, `postuninstall`…). Si leggono con `rpm -q --scripts nome`. Il loro `$1` è il numero di versioni del pacchetto che resteranno installate: 1 in un aggiornamento, 0 in una rimozione vera. Esempio: quelli di `dash` aggiungono e tolgono `/bin/dash` da `/etc/shells`.
- **Manuale:** `man 8 rpm` › *DESCRIPTION* › *PACKAGE QUERY OPTIONS*, riga 620 (cerca `specific scriptlet`)
- **Incontrato:** 26/11/2026, installazione di `dash` · [resoconto 26/11, scripting](../resoconti-chat/2026-11-26-lezioni-scripting.md) · [Capitolo 07](07-gestione-pacchetti.md)

**sed**

- **Nome:** *stream editor*, «editor di flusso». *Stream*, «corrente», è germanica; *editor* dal latino *edere*, «dare fuori, pubblicare». Scritto da Lee McMahon ai Bell Labs (anni '70).
- **Cosa indica:** modifica il testo mentre scorre, in **un solo passaggio**: per ogni riga la legge nel *pattern space*, esegue lo script, la stampa (se non c'è `-n`) e solo dopo passa alla successiva. Ogni istruzione ha la forma `[indirizzo]comando[argomenti]`: `5p`, `/nologin/d`, `s/cerca/sostituisci/g`. `d` scarta la riga e interrompe lo script per quella riga. Scrive su stdout e non modifica il file, salvo `-i` (*in place*). Il separatore di `s` può essere qualunque carattere (`s%/bin/bash%/bin/zsh%`).
- **Manuale:** `man 1 sed` › *DESCRIPTION*, riga 10
- **Incontrato:** 19/11/2026, esercizio bonus dei cognomi · [resoconto 19/11](../resoconti-chat/2026-11-19-lezione-file-system.md) · 26/11 (scriptlet di `dash`) · [resoconto 26/11, scripting](../resoconti-chat/2026-11-26-lezioni-scripting.md) · [Capitolo 03](03-shell-strumenti-essenziali.md) · [Capitolo 07](07-gestione-pacchetti.md) · compare anche in: [Lezione 05 di scripting](../../studio/lezioni/scripting/05-sed-awk.md)

**segnale** (*signal*)

- **Nome:** latino *signum*, «segno, avviso».
- **Cosa indica:** un numero che il kernel recapita a un processo per avvisarlo. Il processo reagisce con l'azione predefinita (spesso terminare), lo ignora, o esegue un gestore (in bash con `trap`). `SIGKILL` e `SIGSTOP` non si possono intercettare. Ctrl+C manda `SIGINT`.
- **Manuale:** `man 7 signal` › *DESCRIPTION* › *Standard signals*, riga 234
- **Incontrato:** 16/12/2026, Step 8, script 7 · [resoconto](../resoconti-chat/2026-12-16-step8-scmirroring.md)

**SELinux** (contesto)

- **Nome:** *Security-Enhanced Linux*, «Linux con sicurezza rafforzata», sviluppato dalla NSA (2000). *Security* dal latino *securus*; *enhance* dal francese antico *enhaucier*, latino *altus*, «alto». *Contesto* dal latino *contextus*, «intreccio».
- **Cosa indica:** un sistema di sicurezza aggiuntivo ai permessi, che assegna a ogni file e processo un'**etichetta** (il contesto). Il `.` dopo i permessi in `ls -l` indica che il file ha un contesto SELinux; `stat` lo mostra alla riga `Contesto`. In XFS l'etichetta è un attributo esteso salvato dentro l'inode. `tar` lo salva solo se richiesto. Si studierà nel capitolo 31.
- **Manuale:** `man 8 selinux` › *FILE LABELING*, riga 73 (cerca `security context`)
- **Incontrato:** 17/11/2026, lettura di `ls -l` · [resoconto 17/11](../resoconti-chat/2026-11-17-esercizi-cap04.md) · 18/11 · [resoconto 18/11](../resoconti-chat/2026-11-18-file-system-directory.md) · [Capitolo 04](04-file-system-inode-link.md) · [Capitolo 03](03-shell-strumenti-essenziali.md) · [Capitolo 05](05-permessi.md) · 28/12/2026, [Lezione 02 di track1Vagrant](../../studio/lezioni/track1Vagrant/02-devops-everywhere.md), problema 1 · [resoconto](../resoconti-chat/2026-12-28-ripasso-lab-vagrant.md) · [Capitolo 34](34-vagrant-docker.md)

**set** (builtin)

- **Nome:** inglese *to set*, «impostare»; parola germanica, senza radice latina o greca.
- **Cosa indica:** builtin di bash con molti usi; `set -- a "b c" d` sostituisce i parametri posizionali della shell corrente con quelli scritti dopo `--` (il doppio trattino dice «da qui in poi niente opzioni»). Utile per provare `$1`, `$#`, `"$@"` al prompt, senza scrivere uno script. Manuale: `help set`.
- **Manuale:** `man bash` › *SHELL BUILTIN COMMANDS*, riga 5368 (cerca `set`)
- **Incontrato:** 09/12/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 2 · [resoconto](../resoconti-chat/2026-12-07-lab-scripting-01.md).

**settore**

- **Nome:** dal latino *sector*, «che taglia», da *secare*, «tagliare»: come il settore di un cerchio, una fetta della traccia del disco.
- **Cosa indica:** la più piccola unità che un disco legge o scrive, tradizionalmente di **512 byte**, numerata da 0 (LBA). È diversa dal **blocco** del file system (di solito 4 KiB = 8 settori). In `/sys/block/sda/sdaN/` i file `start` e `size` danno inizio e dimensione di una partizione in settori da 512 byte.
- **Manuale:** `man 8 fdisk` › *DESCRIPTION*, riga 18 (cerca `sector 0`)
- **Incontrato:** 25/11/2026, tabella delle partizioni · [resoconto 25/11](../resoconti-chat/2026-11-25-partizioni.md) · 26/11 · [resoconto 26/11, Admin Guide](../resoconti-chat/2026-11-26-confronto-admin-guide.md) · 03/12 (blocchi, non settori) · [resoconto 03/12, ripasso](../resoconti-chat/2026-12-03-ripasso-admin-guide.md) · [Capitolo 14](14-storage-dischi-partizioni-lvm.md)

**settore logico** e **settore fisico** (512e)

- **Nome:** *logico* dal greco *logikós*, da *lógos*; *fisico* dal greco *physikós*, da *phýsis*, «natura». 512e = *512 emulation*, «emulazione dei 512» (*emulare* dal latino *aemulari*, «imitare»).
- **Cosa indica:** il **settore logico** è la dimensione che il disco **dichiara** (512 byte), l'unità della «conversazione» con il sistema; il **settore fisico** è l'unità con cui il disco **scrive davvero** (4096 byte). Il firmware del controller traduce tra i due, per compatibilità con i sistemi vecchi (dischi *512e*). Il kernel li mostra in `/sys/block/sda/queue/logical_block_size` e `physical_block_size`. Da qui nasce il bisogno dell'allineamento.
- **Manuale:** `man 8 lsblk` › *OPTIONS*, riga 157 (cerca `PHY-SEC`)
- **Incontrato:** 25/11/2026, domanda «in che senso unità logica del disco?» · [resoconto 25/11](../resoconti-chat/2026-11-25-partizioni.md) · [Capitolo 14](14-storage-dischi-partizioni-lvm.md)

**sezioni del manuale**

- **Nome:** *section*, dal latino *sectio*, «taglio».
- **Cosa indica:** le pagine `man` sono divise in sezioni, indicate tra parentesi: 1 comandi, 2 chiamate di sistema, 3 funzioni di libreria (`3ossl` = OpenSSL), 4 file speciali di `/dev`, 5 formati dei file, 7 concetti, 8 amministrazione. `man 2 fork` apre la sezione 2. Elenco in `man man`.
- **Manuale:** `man man` › *DESCRIZIONE*, riga 29
- **Incontrato:** 07/12/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 1 · [resoconto](../resoconti-chat/2026-12-07-lab-scripting-01.md) · 16/11/2026, test d'ingresso, domanda 9 · [test d'ingresso](../test/2026-11-16-test-ingresso-settimana-6.md) · [resoconto 16/11](../resoconti-chat/2026-11-16-test-ingresso-2.md) · [Capitolo 03](03-shell-strumenti-essenziali.md)

**shadow** (`/etc/shadow`)

- **Nome:** inglese, «ombra» (germanica): le password stanno «nell'ombra», in un file che solo root può leggere.
- **Cosa indica:** il file con gli hash delle password e le regole di scadenza: una riga per utente, 9 campi separati da `:`. Campo 2: `$6$sale$hash` (6 = SHA-512), `!!` se la password non è mai stata impostata (nessuna password può coincidere, ma una chiave SSH sì). Campi 3–8: ultimo cambio, età minima e massima, preavviso, tolleranza, scadenza dell'account (in giorni dal 1° gennaio 1970). Contiene hash, non password cifrate: root non può leggere le password, solo reimpostarle. Non si modifica a mano (al massimo `vipw -s`).
- **Manuale:** `man 5 shadow` › *DESCRIZIONE*, riga 7
- **Incontrato:** 16/11/2026, test d'ingresso, domanda 8 · [test d'ingresso](../test/2026-11-16-test-ingresso-settimana-6.md) · [resoconto 16/11](../resoconti-chat/2026-11-16-test-ingresso-2.md) · 14/12 · [resoconto 14/12](../resoconti-chat/2026-12-14-esercitazioni-step6-7.md) · [resoconto 14/12, ripasso](../resoconti-chat/2026-12-14-ripasso.md) · [Capitolo 08](08-utenti-gruppi-password.md) · [Capitolo 05](05-permessi.md) · compare anche in: [Lezione 06 di adminLinux](../../studio/lezioni/adminLinux/06-utenti-gruppi.md)

**shebang (`#!`)**

- **Nome:** *sharp* (`#`) + *bang* (`!`); *sharp* è germanica, *bang* imita il suono.
- **Cosa indica:** prima riga di uno script: `#!/usr/bin/env bash`. La legge il **kernel** durante `execve()`: se il file comincia con i byte `#!` (35, 33), esegue l'interprete indicato passandogli il percorso dello script. Il percorso dev'essere assoluto (il kernel non usa `$PATH`). Con `bash script` lo shebang è ignorato (è un commento). Senza shebang `execve()` fallisce (`ENOEXEC`) e solo bash ripiega eseguendolo da sé.
- **Manuale:** `man 2 execve` › *DESCRIPTION* › *Interpreter scripts*, riga 192
- **Incontrato:** 07/12/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 1 · [resoconto](../resoconti-chat/2026-12-07-lab-scripting-01.md).

**shell**

- **Nome:** inglese, «guscio» (parola germanica): avvolge il nucleo del sistema (il kernel) come un guscio.
- **Cosa indica:** il programma che legge ciò che scrivi e lancia i comandi. Su Rocky quella predefinita è bash.
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md) · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

**shellcheck**

- **Nome:** *shell* + *check*, «controllo». *Check* viene dal francese antico *eschec*, «scacco», dal persiano *šāh*, «re»: dallo «scacco al re» si è passati a «fermare, verificare».
- **Cosa indica:** analizza uno script e segnala gli errori tipici (variabili senza virgolette, costrutti non portabili…). Il correttore del lab lo lancia se è installato.
- **Manuale:** `man shellcheck` › *DESCRIPTION*, riga 9
- **Incontrato:** 07/12/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 1 · [resoconto](../resoconti-chat/2026-12-07-lab-scripting-01.md). · 09/12/2026, problema 4: trova tutti gli errori di testo di `conta-righe.sh` (SC2283, SC2037, SC2086, SC2016), non il permesso `x` né gli errori di logica.

**shells** (`/etc/shells`) e **shell di login**

- **Nome:** plurale di *shell*, «guscio» (germanica). *Login* da *log in*, «entrare registrandosi».
- **Cosa indica:** la **shell di login** è quella scritta nell'ultimo campo della riga dell'utente in `/etc/passwd`, che parte quando l'utente entra. `/etc/shells` è l'elenco delle shell di login **valide**: lo leggono `chsh` (un utente normale può scegliere solo shell elencate) e alcuni servizi, che rifiutano chi ha una shell non elencata. Per **eseguire** una shell non serve esserci.
- **Manuale:** `man 5 shells` › *DESCRIPTION*, riga 7
- **Incontrato:** 26/11/2026, scriptlet di `dash` · [resoconto 26/11, scripting](../resoconti-chat/2026-11-26-lezioni-scripting.md) · [Capitolo 07](07-gestione-pacchetti.md) · compare anche in: [Lezione 01 di adminLinux](../../studio/lezioni/adminLinux/01-orientarsi.md) · [Lezione 07 di adminLinux](../../studio/lezioni/adminLinux/07-permessi.md)

**shortform** (directory e link in XFS)

- **Nome:** *short form*, «forma corta»: *short* è germanica, *form* dal latino *forma*.
- **Cosa indica:** il formato con cui XFS scrive il contenuto di una directory piccola (o il percorso di un link simbolico corto) **dentro l'inode**, nello spazio libero dei suoi 512 byte, invece che in un blocco: nessun blocco sprecato e una lettura in meno. `stat` mostra `Blocchi: 0`. Esempio: `link/` con `Dim.: 26` = intestazione di 6 byte (numero di voci, dimensione dei numeri di inode, inode della madre, cioè `..`) + la voce `hl_prova.txt` (8 byte fissi + 12 di nome). Quando i nomi non ci stanno più, XFS sposta l'elenco in un blocco dati.
- **Incontrato:** 18/11/2026, `stat` sulla cartella `link/` · [resoconto 18/11](../resoconti-chat/2026-11-18-file-system-directory.md) · [Capitolo 04](04-file-system-inode-link.md)

**SIGUSR1**

- **Nome:** *SIGnal USeR 1*, «segnale dell'utente 1» (esiste anche `SIGUSR2`). *Signal* dal latino *signum*; *user* dal latino *uti*, «usare».
- **Cosa indica:** segnale numero 10 che il sistema non usa mai: lo usano i programmi con il significato che vogliono. Azione predefinita: terminare.
- **Manuale:** `man 7 signal` › *DESCRIPTION* › *Standard signals*, riga 280 (cerca `SIGUSR1`)
- **Incontrato:** 16/12/2026, Step 8, script 7 · [resoconto](../resoconti-chat/2026-12-16-step8-scmirroring.md)

**sleep**

- **Nome:** inglese, «dormire»; parola germanica, senza radice latina o greca.
- **Cosa indica:** attende il numero di secondi indicato e termina: `sleep 10`.
- **Manuale:** `man sleep` › *DESCRIPTION*, riga 10
- **Incontrato:** 16/12/2026, Step 8, script 7 · [resoconto](../resoconti-chat/2026-12-16-step8-scmirroring.md)

**smontare** (*umount*) e *target is busy*

- **Nome:** *unmount*, «smontare»; nel nome del comando la *n* manca fin dai primi Unix, per un motivo non documentato (origine incerta). *Target*, «bersaglio», dal francese antico *targe*, «scudo» (germanica); *busy*, «occupato», germanica.
- **Cosa indica:** staccare un file system dall'albero delle cartelle. Fallisce con `target is busy` se un processo lo sta usando (un file aperto, una cartella di lavoro dentro di esso), e `/` non si può smontare a sistema acceso. Dopo una cancellazione per errore, le misure per smettere di scrivere sono, in ordine: rimontare in sola lettura, smontare, spegnere.
- **Manuale:** `man 8 umount` › *DESCRIPTION*, riga 20 (cerca `busy`)
- **Incontrato:** 16/11/2026, test d'ingresso (smontare `/home`) · [resoconto 16/11](../resoconti-chat/2026-11-16-test-ingresso-2.md) · [Capitolo 04](04-file-system-inode-link.md) · compare anche in: [Lezione 08 di adminLinux](../../studio/lezioni/adminLinux/08-dischi-lvm.md)

**socket** (di rete)

- **Nome:** inglese, «presa, alloggiamento», dall'anglo-normanno *soket*, origine probabilmente celtica (vedi *CPU logica, core, socket, thread*: stessa parola, altro significato).
- **Cosa indica:** l'oggetto del kernel attraverso cui un processo usa la rete: un capo di una connessione, identificato da protocollo, indirizzo IP e porta. Un server crea un socket, lo **lega** a una porta e a un indirizzo (`bind`), si mette **in ascolto** (`listen`) e accetta le connessioni (`accept`). L'indirizzo di ascolto decide da dove il servizio è raggiungibile: `0.0.0.0` da ovunque, `127.0.0.1` solo dalla macchina stessa.
- **Manuale:** `man 7 socket` › *DESCRIPTION*, riga 13 (cerca `BSD compatible`)
- **Incontrato:** 10/12/2026, Step 5 delle esercitazioni · [resoconto 10/12](../resoconti-chat/2026-12-10-esercitazioni-step5.md) · [Capitolo 16](16-fondamenti-networking.md) · compare anche in: [Lezione 13 di adminLinux](../../studio/lezioni/adminLinux/13-rete.md)

**sostituzione di comando** (*command substitution*)

- **Nome:** *substitution* dal latino *substituere*, «mettere al posto di».
- **Cosa indica:** l'espansione `$( comando )` (o `` `comando` ``): bash esegue il comando in una subshell, ne cattura lo standard output, toglie gli a capo finali e mette il testo al posto dell'espressione; solo dopo lancia il comando della riga. Dentro gli apici singoli non avviene. Manuale: `man bash`, EXPANSION, *Command Substitution*.
- **Manuale:** `man bash` › *EXPANSION* › *Command Substitution*, riga 1888
- **Incontrato:** 03/12/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0, riga 14 · [resoconto](../resoconti-chat/2026-12-03-lab-scripting-01.md).

**ss**

- **Nome:** *socket statistics*, «statistiche dei socket». *Statistics* dal tedesco *Statistik*, dal latino *status*, «stato». Pacchetto `iproute2`; sostituisce il vecchio `netstat`.
- **Cosa indica:** mostra i socket della macchina su cui gira: `-t` TCP, `-l` solo quelli in ascolto, `-n` numeri invece dei nomi di `/etc/services`, `-p` il processo (serve root per vederli tutti). Colonne: `State`, `Local Address:Port`, `Peer Address:Port`. Dice cosa ascolta, non se è raggiungibile da fuori: per quello contano anche il firewall e l'indirizzo di ascolto.
- **Manuale:** `man 8 ss` › *OPTIONS*, riga 44 (cerca `--listening`)
- **Incontrato:** 10/12/2026, Step 5 delle esercitazioni · [resoconto 10/12](../resoconti-chat/2026-12-10-esercitazioni-step5.md) · [Capitolo 16](16-fondamenti-networking.md) · compare anche in: [Lezione 13 di adminLinux](../../studio/lezioni/adminLinux/13-rete.md)

**ssh**

- **Nome:** *Secure SHell*, «shell sicura» (*secure* dal latino *securus*, *se* + *cura*, «senza preoccupazione»). Creato nel 1995 da Tatu Ylönen per sostituire `rsh` e `telnet`, che facevano viaggiare password e comandi in chiaro.
- **Cosa indica:** il programma e il protocollo per aprire una shell su un'altra macchina attraverso una connessione cifrata. Lo usiamo per leggere il log del lab dal Mac (VM su `127.0.0.1`, porta `2222`).
- **Manuale:** `man ssh` › *DESCRIPTION*, riga 16
- **Incontrato:** 27/11/2026, preparazione del log della sessione · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md) · [Capitolo 03](03-shell-strumenti-essenziali.md) · 14/12/2026, Step 6 · [resoconto 14/12](../resoconti-chat/2026-12-14-esercitazioni-step6-7.md) · [Capitolo 26](26-ssh.md).

**ssh-agent** e **ssh-add**

- **Nome:** *agent*, «agente» (latino *agens*, «che agisce»): un processo che lavora per conto tuo.
- **Cosa indica:** `ssh-agent` tiene in **RAM** le chiavi private già decifrate e firma al posto di `ssh`, che lo trova con la variabile `SSH_AUTH_SOCK`. `ssh-add` gli consegna una chiave chiedendo la passphrase una volta; `ssh-add -l` elenca quelle caricate. Al riavvio la RAM si svuota e la passphrase viene chiesta di nuovo.
- **Manuale:** `man ssh-agent` › *DESCRIPTION*, riga 13; `man ssh-add` › *DESCRIPTION*, riga 13
- **Incontrato:** 14/12/2026, Step 6 · [resoconto 14/12](../resoconti-chat/2026-12-14-esercitazioni-step6-7.md) · [Capitolo 26](26-ssh.md)

**ssh-copy-id**

- **Nome:** «copia l'identità SSH»: *id* sta per *identity*, la coppia di chiavi. *Copy* dal latino *copia*; *identity* dal latino *idem*.
- **Cosa indica:** script che entra nel server con la password e **aggiunge** la chiave pubblica in `~/.ssh/authorized_keys` dell'utente remoto, creando file e cartella con i permessi giusti. `-i` sceglie la chiave.
- **Manuale:** `man ssh-copy-id` › *DESCRIPTION*, riga 13
- **Incontrato:** 14/12/2026, Step 6 · [resoconto 14/12](../resoconti-chat/2026-12-14-esercitazioni-step6-7.md) · [Capitolo 26](26-ssh.md)

**ssh-keygen**

- **Nome:** *SSH key generator*, «generatore di chiavi SSH»; *generator* dal latino *generare*; *key* è germanica.
- **Cosa indica:** crea una coppia di chiavi: la privata (`~/.ssh/id_rsa`, permessi 600) e la pubblica (`id_rsa.pub`). `-t` sceglie l'algoritmo (`rsa`, `ed25519`…), `-b` i bit.
- **Manuale:** `man ssh-keygen` › *DESCRIPTION*, riga 44
- **Incontrato:** 14/12/2026, Step 6 (RSA a 3072 bit) · [resoconto 14/12](../resoconti-chat/2026-12-14-esercitazioni-step6-7.md) · [Capitolo 26](26-ssh.md)

**staging area** (Git)

- **Nome:** *stage*, «palco, fase», dal francese antico *estage*, dal latino volgare *staticum* (*stare*); *area* latino. È la zona in cui si prepara la scena prima di andare in onda. Nel manuale si chiama anche *index*.
- **Cosa indica:** l'elenco di modifiche pronte per il prossimo commit. `git add file` ce le mette; `git commit` registra solo ciò che c'è lì, non tutto ciò che è cambiato nella working tree; `git status` mostra cosa è in staging e cosa no.
- **Manuale:** `man 7 gitglossary` › *DESCRIPTION*, riga 235 (cerca `stored version`)
- **Incontrato:** 19/11/2026, creazione del repository · [resoconto 19/11](../resoconti-chat/2026-11-19-lezione-file-system.md)

**standard input, output, error** (stdin, stdout, stderr)

- **Nome:** *standard* dal francese antico *estandart*, «stendardo», di origine discussa (forse germanica); *input* e *output* sono germaniche; *error* dal latino *errare*.
- **Cosa indica:** i tre file descriptor che ogni processo ha per convenzione: **0** stdin, da dove legge; **1** stdout, dove scrive l'output normale; **2** stderr, dove scrive errori e diagnostica. In una shell interattiva puntano tutti al terminale (lo 0 al dispositivo del terminale, non «alla tastiera»). Due canali di uscita separati permettono di salvare i dati e vedere gli errori, o viceversa. In una pipe passa solo lo stdout.
- **Manuale:** `man 3 stdin` › *DESCRIPTION*, riga 24 (cerca `standard input`)
- **Incontrato:** 16/11/2026, test d'ingresso, domanda 2 · [test d'ingresso](../test/2026-11-16-test-ingresso-settimana-6.md) · [resoconto 16/11, piano](../resoconti-chat/2026-11-16-organizzazione-piano.md) · [resoconto 16/11](../resoconti-chat/2026-11-16-test-ingresso-2.md) · 14/12 (la pipe collega solo lo stdout) · [resoconto 14/12, ripasso](../resoconti-chat/2026-12-14-ripasso.md) · [Capitolo 03](03-shell-strumenti-essenziali.md) · compare anche in: [Lezione 04 di adminLinux](../../studio/lezioni/adminLinux/04-redirezioni-pipe.md) · [Lezione 18 di scripting](../../studio/lezioni/scripting/18-redirezioni.md)

**stat**

- **Nome:** da *status*, latino, «condizione»: il comando mostra lo stato di un file. È anche il nome della chiamata di sistema `stat()` che usa.
- **Cosa indica:** stampa tutto il contenuto dell'inode: dimensione, `Blocchi:` (in unità da 512 byte), tipo, `Device:` (il file system su cui sta, in esadecimale e decimale), numero di inode, link count (`Coll.:`), permessi, UID/GID, contesto SELinux e le quattro date. Nell'output italiano «Accesso» compare due volte: la prima riga sono i permessi (*Access*), la seconda la atime.
- **Manuale:** `man 1 stat` › *DESCRIPTION*, riga 10
- **Incontrato:** 16/11/2026, date dell'inode · [test d'ingresso](../test/2026-11-16-test-ingresso-settimana-6.md) · 18/11 (campo `Device:`) · [resoconto 18/11](../resoconti-chat/2026-11-18-file-system-directory.md) · 19/11 · [resoconto 19/11](../resoconti-chat/2026-11-19-lezione-file-system.md) · 25/11 · [resoconto 25/11](../resoconti-chat/2026-11-25-partizioni.md) · 14/12 (`stat` su quattro tipi di file) · [resoconto 14/12](../resoconti-chat/2026-12-14-esercitazioni-step6-7.md) · [Capitolo 04](04-file-system-inode-link.md) · [Capitolo 14](14-storage-dischi-partizioni-lvm.md) · compare anche in: [Lezione 02 di adminLinux](../../studio/lezioni/adminLinux/02-albero-dei-file.md)

**sticky bit** (1000, `t`)

- **Nome:** *sticky*, «appiccicoso» (germanica): sui vecchi Unix teneva il codice di un programma nella memoria di scambio anche dopo la fine.
- **Cosa indica:** su una **directory**: un file si cancella o rinomina solo se ne sei proprietario (o della directory, o root), anche con la `w` sulla directory. Esempio: `/tmp`, `drwxrwxrwt` (1777).
- **Manuale:** `man chmod` › *RESTRICTED DELETION FLAG OR STICKY BIT*, riga 76
- **Incontrato:** 14/12/2026, accennato nell'es. 4 di `15-soluzioni.pdf` · [resoconto 14/12](../resoconti-chat/2026-12-14-esercitazioni-step6-7.md) · [Capitolo 05](05-permessi.md)

**StrictModes**

- **Nome:** *strict*, «rigoroso», dal latino *strictus*, «stretto» (*stringere*); *modes*, i permessi (come in *change mode*), dal latino *modus*, «maniera».
- **Cosa indica:** opzione di `sshd`, attiva di default: rifiuta `authorized_keys` se la home, `~/.ssh` o il file sono scrivibili da altri.
- **Manuale:** `man sshd_config` › *DESCRIPTION*, riga 1247
- **Incontrato:** 16/12/2026 · [Capitolo 26](26-ssh.md)

**stringa** (*string*)

- **Nome:** inglese *string*, «filo, spago» (germanica): una fila di caratteri infilati uno dopo l'altro.
- **Cosa indica:** una sequenza di caratteri. In shell il valore di ogni variabile è una stringa.
- **Incontrato:** 03/12/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0, domande «Dopo» · [resoconto](../resoconti-chat/2026-12-03-lab-scripting-01.md).

**subshell**

- **Nome:** latino *sub*, «sotto», più *shell*: una shell figlia.
- **Cosa indica:** un processo figlio che è una copia della shell corrente. Bash la crea, per esempio, per eseguire il comando di una sostituzione di comando `$( … )`.
- **Manuale:** `man bash` › *COMMAND EXECUTION ENVIRONMENT*, riga 2722
- **Incontrato:** 03/12/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0, riga 14 · [resoconto](../resoconti-chat/2026-12-03-lab-scripting-01.md).

**sudo** (e il gruppo `wheel`)

- **Nome:** *su* (*substitute user*, «utente sostitutivo»; in origine letto anche *superuser*) + *do*, «fai» (germanica): «esegui come un altro utente». *Wheel*, «ruota», dal gergo *big wheel*, «pezzo grosso» (germanica).
- **Cosa indica:** esegue un comando con i privilegi di un altro utente, di solito root, chiedendo la password **di chi lo lancia**. Le regole stanno in `/etc/sudoers`, da modificare con `visudo` (che controlla la sintassi): su Rocky la riga `%wheel ALL=(ALL) ALL` dà pieni poteri ai membri del gruppo `wheel`; su Debian il gruppo è `sudo`. Con `sudo` il processo gira come root, quindi `$UID` vale 0.
- **Manuale:** `man 8 sudo` › *DESCRIPTION*, riga 19 · `man 5 sudoers` › *EXAMPLES*, riga 3513 (cerca `%wheel`)
- **Incontrato:** 01/12/2026, utente amministratore nell'installazione · [resoconto 01/12](../resoconti-chat/2026-12-01-esercitazioni-step5-7.md) · [Capitolo 05](05-permessi.md) · [Capitolo 07](07-gestione-pacchetti.md) · [Capitolo 08](08-utenti-gruppi-password.md) · compare anche in: [Lezione 07 di adminLinux](../../studio/lezioni/adminLinux/07-permessi.md)

**SUID** e **SGID** (4000 e 2000, `s`)

- **Nome:** *Set User ID* e *Set Group ID*, «imposta l'ID dell'utente / del gruppo». *Set* è germanica; *user* dal latino *uti*, «usare»; *ID* da *identity*, latino *idem*.
- **Cosa indica:** SUID su un programma: il processo gira con l'UID del proprietario del file (`/usr/bin/passwd`, `-rwsr-xr-x`). SGID su una directory: i file nuovi prendono il gruppo della directory.
- **Manuale:** `man chmod` › *SETUID AND SETGID BITS*, riga 61
- **Incontrato:** 16/12/2026 · [Capitolo 05](05-permessi.md)

**superblocco** (*superblock*)

- **Nome:** dal latino *super*, «sopra», + *blocco*: il blocco che sta sopra tutti gli altri.
- **Cosa indica:** la «scheda» del file system intero: tipo, dimensione del blocco, quanti blocchi e inode ci sono e quanti sono liberi, e **dove** si trovano le altre strutture. Sta in una **posizione fissa** rispetto all'inizio della partizione (ext4 al byte 1024, XFS al settore 0 della partizione), nota al codice del driver: è da lì che il kernel parte a ogni montaggio. Se si danneggia il file system diventa illeggibile, per questo ne esistono copie sparse sul disco (in XFS una per gruppo di allocazione). Lo scrive `mkfs`.
- **Manuale:** `man 5 xfs` › *DESCRIPTION*, riga 47 (cerca `superblock`)
- **Incontrato:** 26/11/2026, ripasso su dove stanno gli inode · [resoconto 26/11, Admin Guide](../resoconti-chat/2026-11-26-confronto-admin-guide.md) · [Capitolo 04](04-file-system-inode-link.md)

**swap**

- **Nome:** inglese, «scambio»; parola germanica, forse di origine imitativa (in origine «colpire», poi «battersi la mano per concludere uno scambio»).
- **Cosa indica:** una zona del disco (una partizione o un volume logico, come `rlm-swap` sulla VM) che il kernel usa come estensione della RAM quando la memoria scarseggia, spostandoci le pagine usate meno. `lsblk` la mostra come `[SWAP]`; non ha un file system né un punto di montaggio. Si prepara con `mkswap` e si attiva con `swapon` (ancora da trattare).
- **Manuale:** `man 8 mkswap` › *DESCRIPTION*, riga 10 · `man 8 swapon` › *DESCRIPTION*, riga 13
- **Incontrato:** 19/11/2026, lettura di `lsblk` · [resoconto 19/11](../resoconti-chat/2026-11-19-lezione-file-system.md) · 01/12 (schema delle VM) · [resoconto 01/12](../resoconti-chat/2026-12-01-esercitazioni-step5-7.md) · [Capitolo 14](14-storage-dischi-partizioni-lvm.md) · compare anche in: [Lezione 08 di adminLinux](../../studio/lezioni/adminLinux/08-dischi-lvm.md)

**sysfs** (`/sys`)

- **Nome:** *system file system*: *system* dal greco *sýstēma*.
- **Cosa indica:** un file system virtuale montato su `/sys` molto presto all'avvio: i suoi file li genera il kernel alla lettura, organizzati per dispositivi e driver. Non è la **fonte** delle partizioni, ma una finestra: il kernel legge la tabella dal settore 0 del disco, la tiene in memoria e la mostra in `/sys`. `/sys/block/sda/sda1/start` e `size` danno inizio e dimensione in settori; `/sys/block/sda/queue/` le dimensioni dei settori logici e fisici.
- **Manuale:** `man 5 sysfs` › *DESCRIPTION*, riga 7 · `man 5 sysfs` › *DESCRIPTION* › *Files and directories*, riga 28 (cerca `/sys/block`)
- **Incontrato:** 25/11/2026, verifica di inizio e dimensione delle partizioni · [resoconto 25/11](../resoconti-chat/2026-11-25-partizioni.md) · [Capitolo 14](14-storage-dischi-partizioni-lvm.md)

**systemctl enable / start**

- **Nome:** *system control*; *enable* = abilitare, dal latino *habilis*, «adatto»; *start* = avviare (germanica). *System* dal greco *sýstēma*; *control* dal latino medievale *contrarotulus*.
- **Cosa indica:** `start` avvia un servizio adesso; `enable` crea un link in `multi-user.target.wants/` perché parta a ogni avvio. Una non implica l'altra.
- **Manuale:** `man systemctl` › *COMMANDS* › *Unit File Commands*, riga 553 (cerca `enable`)
- **Incontrato:** 10/12/2026, Step 5 delle esercitazioni · [Capitolo 25](25-firewalld.md) · [resoconto](../resoconti-chat/2026-12-10-esercitazioni-step5.md)

## T

**tabella delle partizioni** (*partition table*)

- **Nome:** *tabella* dal latino *tabella*, diminutivo di *tabula*, «tavola»; *partizione* dal latino *partitio*.
- **Cosa indica:** l'elenco, scritto **all'inizio del disco**, con inizio e dimensione di ogni partizione: lo legge il kernel all'avvio senza sapere niente in anticipo. Non può stare in un file system né in `/etc/fstab`, perché per trovarli bisognerebbe già conoscere le partizioni (problema dell'uovo e della gallina). Due schemi: MBR (storico, settore 0) e GPT (moderno).
- **Manuale:** `man 8 fdisk` › *DESCRIPTION*, riga 17 (cerca `partition table`)
- **Incontrato:** 25/11/2026, dove sono scritte le partizioni · [resoconto 25/11](../resoconti-chat/2026-11-25-partizioni.md) · 01/12 · [resoconto 01/12](../resoconti-chat/2026-12-01-esercitazioni-step5-7.md) · [Capitolo 14](14-storage-dischi-partizioni-lvm.md) · compare anche in: [Lezione 08 di adminLinux](../../studio/lezioni/adminLinux/08-dischi-lvm.md)

**tail**

- **Nome:** inglese, «coda»: l'opposto di `head`, «testa»; entrambe germaniche.
- **Cosa indica:** stampa le ultime righe di un testo; `-n N` quante (`tail -n 1` = l'ultima). Manuale: `man tail`.
- **Manuale:** `man tail` › *DESCRIPTION*, riga 9
- **Incontrato:** 07/12/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 1 · [resoconto](../resoconti-chat/2026-12-07-lab-scripting-01.md).

**tar**

- **Nome:** *tape archive*, «archivio su nastro»: *tape* è germanica; *archive* dal greco *archeîon*, «sede dei magistrati», dove si conservavano i documenti (da *archḗ*, «comando»).
- **Cosa indica:** mette molti file in **uno solo**, come un unico flusso sequenziale (per ogni file un'intestazione con percorso e metadati, poi il contenuto), perché nasce per i nastri, che si leggono solo in ordine. **Non comprime**: la compressione la fa un altro programma (`.tar.gz`, `.tar.xz`), secondo la filosofia Unix «un programma, una cosa sola». Salva una copia dei metadati, ma all'estrazione crea **inode nuovi**; contesti SELinux e ACL solo se richiesto.
- **Manuale:** `man 1 tar` › *DESCRIPTION*, riga 65
- **Incontrato:** 16/11/2026, test d'ingresso, domanda 7 · [test d'ingresso](../test/2026-11-16-test-ingresso-settimana-6.md) · [resoconto 16/11](../resoconti-chat/2026-11-16-test-ingresso-2.md) · [Capitolo 03](03-shell-strumenti-essenziali.md) · compare anche in: [Lezione 10 di adminLinux](../../studio/lezioni/adminLinux/10-backup.md) · [Lezione 08 di scripting](../../studio/lezioni/scripting/08-backup.md)

**TCP**

- **Nome:** *Transmission Control Protocol*, protocollo di controllo della trasmissione. *Transmission* dal latino *transmittere*, «mandare oltre»; *control* dal latino medievale *contrarotulus*; *protocol* dal greco *prōtókollon*.
- **Cosa indica:** protocollo che apre una connessione affidabile tra due porte (handshake), consegna i dati in ordine e ritrasmette quelli persi. Ci viaggiano SSH e HTTP.
- **Manuale:** `man 7 tcp` › *DESCRIPTION*, riga 13
- **Incontrato:** 10/12/2026, Step 5 delle esercitazioni · [Capitolo 16](16-fondamenti-networking.md) · [resoconto](../resoconti-chat/2026-12-10-esercitazioni-step5.md)

**test** e **`[`**

- **Nome:** inglese, «prova», dal latino *testum*, «vaso di terracotta»: in quei vasi gli alchimisti saggiavano i metalli preziosi.
- **Cosa indica:** builtin che valuta una condizione ed esce con **0** (vera), **1** (falsa) o **2** (errore, per esempio `[ root -eq 0 ]`: *integer expression expected*). `-eq` confronta numeri interi, `=` stringhe. `if` tratta il 2 come falso. `man test` descrive il programma `/usr/bin/test` e non ha la sezione dei codici: per quelli `info coreutils "test invocation"`.
- **Manuale:** `man bash` › *SHELL BUILTIN COMMANDS*, riga 5901 (cerca `test`) · `man bash` › *CONDITIONAL EXPRESSIONS*, riga 2628 (cerca `arg1`)
- **Incontrato:** 16/12/2026, Step 8, script 2 · [resoconto](../resoconti-chat/2026-12-16-step8-scmirroring.md)

**time**

- **Nome:** inglese, «tempo»; parola germanica, senza radice latina o greca.
- **Cosa indica:** parola chiave di bash che esegue un comando e alla fine stampa quanto è durato: `real` tempo trascorso, `user` e `sys` tempo di CPU.
- **Manuale:** `man bash` › *SHELL GRAMMAR* › *Pipelines*, riga 280 (cerca `If`)
- **Incontrato:** 16/12/2026, Step 8, script 7 · [resoconto](../resoconti-chat/2026-12-16-step8-scmirroring.md)

**transazione** (`dnf`)

- **Nome:** dal latino *transactio*, da *transigere*, «portare a termine».
- **Cosa indica:** l'insieme di tutte le operazioni che `dnf` calcola per soddisfare una richiesta (pacchetti da installare, aggiornare, dipendenze), applicate **tutte o nessuna**. Il riepilogo prima della conferma la divide in sezioni; poi le fasi: test di transazione (senza toccare niente), preparazione, scrittura dei file, scriptlet, pulizia delle versioni vecchie, verifica.
- **Manuale:** `man 8 dnf` › *COMMANDS* › *History Command*, riga 748 (cerca `transactions`)
- **Incontrato:** 26/11/2026, installazione dei pacchetti del lab · [Capitolo 07](07-gestione-pacchetti.md)

**trap**

- **Nome:** inglese, «trappola» (germanica): cattura il segnale prima dell'azione predefinita.
- **Cosa indica:** builtin: `trap COMANDO SEGNALE` registra cosa fare quando la shell riceve il segnale, e finisce subito. `EXIT` non è un segnale ma l'uscita della shell. `trap EXIT` senza comando toglie la trappola. Se bash sta aspettando un comando esterno, il gestore parte quando quel comando finisce.
- **Manuale:** `man bash` › *SHELL BUILTIN COMMANDS*, riga 5968 (cerca `trap`)
- **Incontrato:** 16/12/2026, Step 8, script 7 · [resoconto](../resoconti-chat/2026-12-16-step8-scmirroring.md)

**true** e **false**

- **Nome:** *true*, «vero» (germanico); *false* dal latino *falsus*, participio di *fallere*, «ingannare».
- **Cosa indica:** comandi che non fanno niente se non uscire con un codice fisso: `true` con 0, `false` con 1. Servono perché `if` e `while` decidono in base al codice di uscita di un comando (0 = vero). `while true` è il ciclo infinito classico.
- **Manuale:** `man true` › *DESCRIPTION*, riga 10
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

**type**

- **Nome:** inglese, «tipo», dal greco *týpos*, «impronta, modello».
- **Cosa indica:** builtin che dice che cosa eseguirebbe bash per un nome: alias, parola chiave, funzione, builtin o file. Si ferma alla prima cosa trovata; `type -a` le mostra tutte (es. `ls` è l'alias `ls --color=auto` e anche `/usr/bin/ls`; `cd` è builtin e anche `/usr/bin/cd`).
- **Manuale:** `man bash` › *SHELL BUILTIN COMMANDS*, riga 6013 (cerca `type`)
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

**typescript**

- **Nome:** inglese, «testo battuto a macchina» (da *typewriter*, macchina da scrivere). *Type* viene dal greco *týpos*, «impronta, colpo», *script* dal latino *scriptum*, «scritto».
- **Cosa indica:** il file prodotto dal comando `script`. Se non indichi un nome, si chiama proprio `typescript`.
- **Manuale:** `man script` › *NAME*, riga 4 (cerca `script`)
- **Incontrato:** 27/11/2026, preparazione del log della sessione · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

## U

**UDP**

- **Nome:** sigla di *User Datagram Protocol*, «protocollo dei datagrammi dell'utente». *Datagram* unisce *data* (latino) e *-gram* (greco *grámma*, «lettera, scritto»), sul modello di *telegram*.
- **Cosa indica:** protocollo dello strato di trasporto **senza connessione**: manda pacchetti singoli, senza handshake né conferme. Per questo una porta UDP aperta spesso non risponde affatto, e «nessuna risposta» non distingue aperta da filtrata. Una porta vale per protocollo: la TCP 53 e la UDP 53 sono diverse.
- **Manuale:** `man 7 udp` › *DESCRIPTION*, riga 15 (cerca `connectionless`)
- **Incontrato:** 10/12/2026, Step 5 delle esercitazioni · [resoconto 10/12](../resoconti-chat/2026-12-10-esercitazioni-step5.md) · [Capitolo 16](16-fondamenti-networking.md) · compare anche in: [Lezione 13 di adminLinux](../../studio/lezioni/adminLinux/13-rete.md)

**UEFI** (e partizione EFI)

- **Nome:** sigla di *Unified Extensible Firmware Interface*, «interfaccia firmware estensibile unificata». *Unified* dal latino *unus* + *facere*; *extensible* da *extendere*; *interface* da *inter* + *facies*, «faccia»: ciò che sta fra due facce.
- **Cosa indica:** il firmware moderno che sostituisce il BIOS. Invece di eseguire il codice del settore 0, legge il boot loader da un **file** in una partizione apposita, la **partizione di sistema EFI** (sulla VM `sda1`, 600 MiB, montata su `/boot/efi`). La presenza di `/boot/efi` dice che il sistema si avvia in modalità UEFI. Usa normalmente la tabella GPT.
- **Incontrato:** 19/11/2026, lettura di `lsblk` · [resoconto 19/11](../resoconti-chat/2026-11-19-lezione-file-system.md) · 01/12 (VM creata con EFI) · [resoconto 01/12](../resoconti-chat/2026-12-01-esercitazioni-step5-7.md) · [Capitolo 14](14-storage-dischi-partizioni-lvm.md)

**UID** (variabile)

- **Nome:** *User IDentifier*, «identificatore dell'utente»: *uti*, «usare», e *idem*, «lo stesso».
- **Cosa indica:** variabile in **sola lettura** che bash riempie all'avvio con l'UID reale del proprio processo (chiamata di sistema `getuid`). Root ha 0. Con `sudo` il processo gira come root e vale 0.
- **Manuale:** `man bash` › *PARAMETERS* › *Shell Variables*, riga 1080 (cerca `UID`) · `man 2 getuid` › *DESCRIPTION*, riga 15
- **Incontrato:** 16/12/2026, Step 8, script 2 · [resoconto](../resoconti-chat/2026-12-16-step8-scmirroring.md)

**umask**

- **Nome:** *user file-creation mode mask*, «maschera dei permessi per i file creati dall'utente». *Mask* dal francese *masque*, dall'italiano *maschera*, di origine incerta.
- **Cosa indica:** attributo del processo: i bit accesi nella `umask` vengono spenti nei permessi dei file nuovi (666 per i file, 777 per le directory). Con 0022: 644 e 755. È un builtin perché deve cambiare la shell stessa. `chmod` senza «chi» non tocca i bit accesi nella `umask`.
- **Manuale:** `man bash` › *SHELL BUILTIN COMMANDS*, riga 6091; `help umask`
- **Incontrato:** 15/12/2026, ripasso quotidiano (`chmod +x` con `umask 0022`) · [diario del ripasso](../ripasso/2026-12.md) · [Capitolo 05](05-permessi.md)

**uname**

- **Nome:** *Unix name*. *Unix* è un gioco di parole su *Multics*, il sistema da cui nacque: dal latino *multus*, «molti», a *unus*, «uno».
- **Cosa indica:** stampa informazioni sul kernel: `-s` il nome (`Linux`), `-r` il **rilascio**, cioè la versione (`5.14.0-…el9…`), `-v` la build (data di compilazione, non la versione), `-n` il nome della macchina. Manuale: `man uname`.
- **Manuale:** `man uname` › *DESCRIPTION*, riga 9
- **Incontrato:** 07/12/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 1 · [resoconto](../resoconti-chat/2026-12-07-lab-scripting-01.md).

**unlink()**

- **Nome:** *un-* + *link*: «togli un collegamento» (germanica).
- **Cosa indica:** la chiamata di sistema usata da `rm`: toglie la voce dalla directory e diminuisce di 1 il link count dell'inode. Il file «sparisce» solo come effetto collaterale, quando si toglie l'**ultimo** nome e nessun processo lo tiene aperto. Non esiste la chiamata inversa «collega un nome all'inode numero N»: `link()` vuole un percorso esistente.
- **Manuale:** `man 2 unlink` › *DESCRIPTION*, riga 28
- **Incontrato:** 16/11/2026, test d'ingresso, domanda 6 · [resoconto 16/11](../resoconti-chat/2026-11-16-test-ingresso-2.md) · 03/12 (`df` contro `du`) · [resoconto 03/12, ripasso](../resoconti-chat/2026-12-03-ripasso-admin-guide.md) · [Capitolo 04](04-file-system-inode-link.md) · [Capitolo 03](03-shell-strumenti-essenziali.md)

**usermod -aG**

- **Nome:** *user modify*; `-a` = *append*, «aggiungi in fondo»; `-G` = *groups*. *Modify* dal latino *modificare*, *modus* + *facere*, «dare misura».
- **Cosa indica:** aggiunge l'utente ai gruppi supplementari indicati. `-G` senza `-a` **sostituisce** l'elenco (l'utente esce dagli altri gruppi). Il gruppo nuovo vale dal login successivo.
- **Manuale:** `man usermod` › *OPTIONS*, riga 16
- **Incontrato:** 14/12/2026, Step 7 (`dnasso` in `foobar`) · [resoconto 14/12](../resoconti-chat/2026-12-14-esercitazioni-step6-7.md) · [Capitolo 05](05-permessi.md)

**util-linux**

- **Nome:** *utilities for Linux*, «strumenti di utilità per Linux». *Utility* viene dal latino *utilitas*, «utilità», da *uti*, «usare».
- **Cosa indica:** il pacchetto con molti comandi di base del sistema, come `script`, `mount`, `lsblk`, `fdisk` e `su`. Su Rocky è sempre installato.
- **Incontrato:** 27/11/2026, preparazione del log della sessione · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

**UUID**

- **Nome:** *Universally Unique IDentifier*, «identificatore unico universale». *Universal* dal latino *universus*, «volto verso l'uno» (*unus* + *vertere*); *unique* dal latino *unicus*.
- **Cosa indica:** codice di 128 bit scritto in esadecimale (`12e2dd07-2202-…`), generato perché due oggetti non abbiano mai lo stesso. VirtualBox identifica così le VM (`VBoxManage list vms`); Vagrant lo salva in `.vagrant/`. Lo stesso tipo di codice identifica i file system (`blkid`).
- **Manuale:** `man uuidgen` › *DESCRIPTION*, riga 9
- **Incontrato:** 17/12/2026, [Lezione 01 di track1Vagrant](../../studio/lezioni/track1Vagrant/01-vagrant.md), problema 0 · [resoconto](../resoconti-chat/2026-12-17-ripasso.md) · [Capitolo 34](34-vagrant-docker.md)

## V

**Vagrant**

- **Nome:** inglese, «vagabondo». Origine incerta: forse dall'anglo-francese *wacrant*, «che vaga» (di origine germanica), accostato poi al latino *vagari*, «vagare».
- **Cosa indica:** programma (Mitchell Hashimoto, 2010, HashiCorp) che crea e configura macchine virtuali a partire da un file di testo, comandando un provider come VirtualBox.
- **Manuale:** non c'è una pagina `man`: `vagrant help`
- **Incontrato:** 17/12/2026, [Lezione 01 di track1Vagrant](../../studio/lezioni/track1Vagrant/01-vagrant.md), problema 0 · [resoconto](../resoconti-chat/2026-12-17-ripasso.md) · [Capitolo 34](34-vagrant-docker.md)

**Vagrantfile**

- **Nome:** il file (*file*, dal latino *filum*, «filo») di Vagrant.
- **Cosa indica:** programma Ruby che descrive le macchine che devono esistere (box, nome, rete, provisioner). `vagrant status` lo cerca nella cartella corrente e in quelle sopra; le macchine create davvero stanno invece in `.vagrant/`.
- **Manuale:** non c'è una pagina `man`: developer.hashicorp.com/vagrant/docs/vagrantfile
- **Incontrato:** 17/12/2026, [Lezione 01 di track1Vagrant](../../studio/lezioni/track1Vagrant/01-vagrant.md), problema 0 · [resoconto](../resoconti-chat/2026-12-17-ripasso.md) · [Capitolo 34](34-vagrant-docker.md)

**variabile**

- **Nome:** dal latino *variabilis*, «che può cambiare».
- **Cosa indica:** un nome a cui la shell associa un valore, che è sempre una stringa di testo. Si legge con `$NOME`.
- **Manuale:** `man bash` › *PARAMETERS*, riga 661
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md) · [Capitolo 03](03-shell-strumenti-essenziali.md).

**variabile d'ambiente** e **variabile di shell**

- **Cosa indica:** una *variabile di shell* vive solo nella memoria di bash (`x=5`): bash la espande, ma i processi lanciati non la vedono (`printenv x` non stampa niente). Una *variabile d'ambiente* ha l'attributo *export*: bash la copia nell'ambiente di ogni comando lanciato (es. `HOME`, ricevuta già esportata al login).
- **Manuale:** `man bash` › *ENVIRONMENT*, riga 2791
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

**variabile non impostata** (*unset*)

- **Nome:** inglese *unset*, «non impostata»; *set* è germanica.
- **Cosa indica:** una variabile che non è mai stata creata (o è stata cancellata con `unset`). Se la espandi, bash la sostituisce con una **stringa vuota**, senza errori né avvisi: `echo "[ciao $nomeX]"` stampa `[ciao ]`. Un errore di battitura in un nome passa quindi inosservato.
- **Manuale:** `man bash` › *SHELL BUILTIN COMMANDS*, riga 6108 (cerca `unset`)
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

**virgolette doppie** `"…"`

- **Nome:** *virgoletta*, diminutivo di *virgola*, dal latino *virgula*, «piccola verga» (*virga*); *doppio* dal latino *duplus*.
- **Cosa indica:** raggruppano il testo in una sola parola e conservano gli spazi, ma lasciano attivi `$` (e quindi le espansioni) e `\`.
- **Manuale:** `man bash` › *QUOTING*, riga 607 (cerca `Enclosing`)
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md) · [Capitolo 03](03-shell-strumenti-essenziali.md).

**virgolette singole** `'…'`

- **Nome:** *virgoletta*, dal latino *virgula*, «piccola verga»; *singolo* dal latino *singulus*, «uno per volta».
- **Cosa indica:** raggruppano il testo in una sola parola e rendono **tutto** letterale: dentro, nessun carattere è speciale, nemmeno `$`.
- **Manuale:** `man bash` › *QUOTING*, riga 603 (cerca `Enclosing`)
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md) · [Capitolo 03](03-shell-strumenti-essenziali.md).

**voce di directory** (*directory entry*)

- **Nome:** *voce* dal latino *vox*, «voce, parola»: come le voci di un dizionario. *Entry* dal francese *entrée*, latino *intrare*.
- **Cosa indica:** una riga della tabella che forma il contenuto di una directory: il **numero** di inode (mai l'inode), la lunghezza della voce, la lunghezza del nome (massimo 255), il tipo di file (copiato qui per comodità di `ls`) e il nome, senza `\0` finale. Sul disco è una sequenza di byte, una voce dopo l'altra. Un hard link è solo un'altra voce con lo stesso numero.
- **Manuale:** `man 3 readdir` › *DESCRIPTION*, riga 16 (cerca `directory entry`)
- **Incontrato:** 16/11/2026 · [resoconto 16/11](../resoconti-chat/2026-11-16-test-ingresso-2.md) · 18/11 (com'è fatta una voce) · [resoconto 18/11](../resoconti-chat/2026-11-18-file-system-directory.md) · [Capitolo 04](04-file-system-inode-link.md)

## W

**wait**

- **Nome:** inglese, «aspettare»; arriva dal francese antico *waitier*, «fare la guardia», di origine germanica.
- **Cosa indica:** builtin che aspetta la fine di un processo figlio (`wait $pid`) e ne restituisce il codice di uscita.
- **Manuale:** `man bash` › *SHELL BUILTIN COMMANDS*, riga 6128 (cerca `wait`)
- **Incontrato:** 16/12/2026, Step 8, script 7 · [resoconto](../resoconti-chat/2026-12-16-step8-scmirroring.md)

**wc**

- **Nome:** *word count*, «conteggio delle parole»; *count* dal latino *computare*, «calcolare».
- **Cosa indica:** conta righe (`-l`, cioè i `\n`), parole (`-w`) e byte (`-c`; senza opzioni stampa tutti e tre, in quest'ordine, da *character*, greco *charaktḗr*, «segno inciso»: nome di quando un carattere era sempre un byte; per i caratteri veri c'è `-m`).
- **Manuale:** `man wc` › *DESCRIPTION*, riga 10
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md) · [Capitolo 03](03-shell-strumenti-essenziali.md).

**whatis**

- **Nome:** *what is*, «che cos'è»; parole germaniche.
- **Cosa indica:** mostra in quali sezioni del manuale esiste una pagina con **quel nome esatto**, con la descrizione breve (equivale a `man -f`): `whatis passwd` mostra, fra le altre, `passwd (1)` e `passwd (5)`. Come `apropos`, consulta un indice generato periodicamente, non le pagine.
- **Manuale:** `man 1 whatis` › *DESCRIZIONE*, riga 11
- **Incontrato:** 16/11/2026, test d'ingresso, domanda 9 · [test d'ingresso](../test/2026-11-16-test-ingresso-settimana-6.md) · [resoconto 16/11](../resoconti-chat/2026-11-16-test-ingresso-2.md) · [Capitolo 03](03-shell-strumenti-essenziali.md) · compare anche in: [Lezione 01 di adminLinux](../../studio/lezioni/adminLinux/01-orientarsi.md)

**whoami**

- **Nome:** *who am I?*, «chi sono io?»; parole germaniche.
- **Cosa indica:** stampa il nome dell'utente con cui gira il processo (l'utente *effettivo*). Equivale a `id -un`. Manuale: `man whoami`.
- **Manuale:** `man whoami` › *DESCRIPTION*, riga 9
- **Incontrato:** 07/12/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 1 · [resoconto](../resoconti-chat/2026-12-07-lab-scripting-01.md).

**word splitting** (divisione in parole del risultato)

- **Nome:** *word*, «parola»; *splitting*, «divisione, spaccatura»; entrambe germaniche.
- **Cosa indica:** il passo in cui bash spezza in più parole il risultato di un'espansione (`$var`, `$( )`, `$@`…) fatta **fuori dalle virgolette**, a ogni carattere di `IFS`. Avviene dopo le espansioni e prima della rimozione delle virgolette. Il testo fra virgolette doppie non viene diviso: per questo `"$var"` e `"$@"` proteggono gli spazi. Manuale: `man bash`, *Word Splitting*.
- **Manuale:** `man bash` › *EXPANSION* › *Word Splitting*, riga 1948
- **Incontrato:** 09/12/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 2 · [resoconto](../resoconti-chat/2026-12-07-lab-scripting-01.md).

**working tree** (Git)

- **Nome:** «albero di lavoro»: *working* e *tree* sono germaniche.
- **Cosa indica:** i file del progetto così come sono sul disco, quelli che si modificano: tutto ciò che sta nella cartella del repository fuori da `.git/`. Le modifiche passano alla staging area con `git add` e alla storia con `git commit`.
- **Manuale:** `man 7 gitglossary` › *DESCRIPTION*, riga 691 (cerca `checked out files`)
- **Incontrato:** 19/11/2026, creazione del repository · [resoconto 19/11](../resoconti-chat/2026-11-19-lezione-file-system.md)

## X

**xargs**

- **Nome:** *execute with arguments*, «esegui con argomenti»: *exsequi*, «portare a termine», e *argumentum*, «ciò che chiarisce».
- **Cosa indica:** legge lo standard input, lo divide in parole (spazi e a capo) e lancia un comando con quelle parole come argomenti; senza comando usa `echo`. Per questo `… | xargs` toglie gli spazi in testa. Interpreta virgolette e barre rovesciate. Manuale: `man xargs`.
- **Manuale:** `man xargs` › *DESCRIPTION*, riga 9
- **Incontrato:** 07/12/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 1 · [resoconto](../resoconti-chat/2026-12-07-lab-scripting-01.md).

**XFS**

- **Nome:** file system creato da SGI (Silicon Graphics) nel 1993–94 per il suo Unix, IRIX; *FS* = *file system*. Il significato della *X* non è mai stato fissato: origine incerta.
- **Cosa indica:** il file system predefinito su Rocky e RHEL. Divide la partizione in **gruppi di allocazione** (*allocation groups*), ognuno con una copia del superblocco; crea gli inode (512 byte) **quando servono**, a gruppi di 64, e cerca di metterli vicino alla loro directory: il numero di inode codifica la posizione. Il totale di `df -i` è quindi teorico. Directory e link simbolici piccoli stanno dentro l'inode (*shortform*). Ha un journal. Si ingrandisce con `xfs_growfs` (non si restringe) e si ripara con `xfs_repair`, non con `fsck`.
- **Manuale:** `man 5 xfs` › *DESCRIPTION*, riga 21 (cerca `allocation groups`)
- **Incontrato:** 16/11/2026 · [resoconto 16/11](../resoconti-chat/2026-11-16-test-ingresso-2.md) · 17/11 (posizione degli inode) · [resoconto 17/11](../resoconti-chat/2026-11-17-esercizi-cap04.md) · 18/11 (shortform) · [resoconto 18/11](../resoconti-chat/2026-11-18-file-system-directory.md) · 26/11 (inode a gruppi di 64) · [resoconto 26/11, Admin Guide](../resoconti-chat/2026-11-26-confronto-admin-guide.md) · [Capitolo 04](04-file-system-inode-link.md) · [Capitolo 14](14-storage-dischi-partizioni-lvm.md) · compare anche in: [Lezione 08 di adminLinux](../../studio/lezioni/adminLinux/08-dischi-lvm.md)

## Simboli

**`$`** (dollaro)

- **Nome:** *dollaro*, dal tedesco *Taler*, moneta d'argento di *Joachimsthal*, «valle di San Gioacchino», in Boemia.
- **Cosa indica:** davanti al nome di una variabile chiede a bash il suo valore (`$HOME` diventa `/home/dnasso`). È speciale fuori dalle virgolette e dentro le doppie, non dentro le singole.
- **Manuale:** `man bash` › *EXPANSION* › *Parameter Expansion*, riga 1644
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

**`$*`** e **`$@`**

- **Nome:** `*` è il carattere che nella shell significa «tutto»; `@` (*at*) è solo un simbolo diverso per la seconda variante.
- **Cosa indica:** tutti i parametri posizionali, da `$1` in poi. Fra virgolette: `"$*"` è **una** parola (parametri uniti dal primo carattere di `IFS`), `"$@"` è **una parola per parametro** (`"$1" "$2" …`). Senza virgolette sono uguali e subiscono il word splitting. Per passare gli argomenti a un altro comando: `"$@"`. Manuale: `man bash`, *Special Parameters*.
- **Manuale:** `man bash` › *PARAMETERS* › *Special Parameters*, riga 745 (cerca `*`)
- **Incontrato:** 09/12/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 2 · [resoconto](../resoconti-chat/2026-12-07-lab-scripting-01.md).

**`&&`** e **`||`**

- **Nome:** *AND list* e *OR list*, «lista E» e «lista O», dagli operatori logici del linguaggio C.
- **Cosa indica:** `A && B` lancia `B` solo se `A` è uscito con 0; `A || B` solo se `A` è uscito con un valore diverso da 0. Il codice della lista è quello dell'ultimo comando eseguito. `true && echo A; false || echo D` stampa `A` e `D`. Manuale: `man bash`, *Lists*.
- **Manuale:** `man bash` › *SHELL GRAMMAR* › *Lists*, riga 319 (cerca `AND`)
- **Incontrato:** 09/12/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 3 · [resoconto](../resoconti-chat/2026-12-07-lab-scripting-01.md).

**`;`** (punto e virgola)

- **Cosa indica:** separa due comandi sulla stessa riga. Bash esegue il primo, aspetta che finisca e poi passa al successivo, come se andassi a capo.
- **Manuale:** `man bash` › *SHELL GRAMMAR* › *Lists*, riga 300
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

**`${…}`** (dollaro con graffe)

- **Cosa indica:** la forma completa dell'espansione di una variabile. Le graffe dicono a bash dove finisce il nome: `${nome}X` è il valore di `nome` seguito da `X`. Servono anche per i parametri posizionali oltre il 9 (`${10}`).
- **Manuale:** `man bash` › *EXPANSION* › *Parameter Expansion*, riga 1658 (cerca `when`)
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

**`/etc/hostname`**

- **Cosa indica:** il file in cui il sistema conserva il nome della macchina (*hostname*: *host* dal latino *hospes*, «ospite, chi ospita»). Sulla VM contiene solo `\n`: il nome `localhost.localdomain` è quello predefinito usato quando il file è vuoto. Si gestisce con `hostnamectl` (argomento d'esame EX200).
- **Manuale:** `man 5 hostname` › *DESCRIPTION*, riga 9
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

**`$?`**

- **Cosa indica:** parametro speciale di bash (si legge soltanto, lo aggiorna bash): il codice di uscita dell'**ultimo** comando eseguito.
- **Manuale:** `man bash` › *PARAMETERS* › *Special Parameters*, riga 771 (cerca `?`)
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

**`$0`**, **`$$`**, **`$#`**

- **Cosa indica:** parametri speciali. `$0`: il nome con cui è stato avviato il processo (shell o script) in cui lo scrivi, cioè il suo `argv[0]`. `$$`: il PID della shell. `$#`: quanti parametri posizionali ci sono (il `#` si legge *number*). Li espande la shell **prima** di lanciare il comando: `echo $0` stampa il nome della shell, non `echo`.
- **Manuale:** `man bash` › *PARAMETERS* › *Special Parameters*, riga 742 · `man bash` › *PARAMETERS* › *Special Parameters*, riga 776 (cerca `$`)
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

**`\`** (backslash, «barra rovesciata»)

- **Nome:** *back*, «all'indietro», più *slash*, «barra» (entrambe parole germaniche, nessuna radice latina).
- **Cosa indica:** il carattere di *escape* (inglese, «fuga»; probabilmente dal latino tardo *excappare*, «uscire dalla cappa», sfilarsi il mantello per sfuggire a chi ti trattiene): fa «sfuggire» il carattere successivo al suo significato speciale e lo rende un carattere normale. Con `echo \"ciao      mondo\"` le virgolette arrivano a `echo` come testo, non raggruppano più, e gli argomenti diventano due: `"ciao` e `mondo"`. Come **ultimo** carattere della riga unisce la riga alla successiva (prompt `> `). Fuori dalle virgolette `\n` è solo la lettera `n`.
- **Manuale:** `man bash` › *QUOTING*, riga 597
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

**`!`** (punto esclamativo)

- **Cosa indica:** nella shell interattiva è un carattere speciale; per scriverlo come testo si usa `\!`. Il perché lo vedremo più avanti.
- **Manuale:** `man bash` › *HISTORY EXPANSION*, riga 4140
- **Incontrato:** 27/11/2026, [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), problema 0 · [resoconto](../resoconti-chat/2026-11-27-lab-scripting-01.md).

**`$!`**

- **Nome:** punto esclamativo dopo `$`.
- **Cosa indica:** il PID dell'ultimo processo lanciato in background con `&`.
- **Manuale:** `man bash` › *PARAMETERS* › *Special Parameters*, riga 779 (cerca `!`)
- **Incontrato:** 16/12/2026, Step 8, script 7 · [resoconto](../resoconti-chat/2026-12-16-step8-scmirroring.md)

## Cronologia

- 2026-12-28: aggiunti CGI, gitweb, provisioner, restorecon (lab track1Vagrant); link nuovi in idempotente e inoltro di porta.
- 2026-12-18: ordine alfabetico sistemato in tutte le lettere (accenti, maiuscole e simboli ignorati); spostate nella lettera giusta *file* (da E a F) e *od*, *offset*, *ottale* (da P a O).
- 2026-12-18: recupero dei termini delle sessioni dal 16/11 al 26/11 (e di quelli mancanti dopo): file system e inode (blocco, frammentazione interna, file system, XFS, ext4, superblocco, bitmap, journal, mkfs, inode, link count, directory, voce di directory, shortform, hard link, link simbolico, EXDEV, unlink(), date di un file, relatime, stat, page cache, file carving, magic number, SELinux, montare e punto di montaggio, smontare, fstab, proc, sysfs, du); dischi e avvio (major e minor, esadecimale, device mapper, lsblk, partizione, partizione primaria/estesa/logica, tabella delle partizioni, settore, settore logico e fisico, controller, firmware, LBA, allineamento, MBR, GPT, LVM, extent, swap, BIOS, UEFI, GRUB, initramfs, kernel, ISO); shell e testo (chiamata di sistema, file descriptor, standard input/output/error, redirezione, EOF, espressione regolare, àncora, grep, sed, tar, compressione, man, whatis); pacchetti (pacchetto RPM, repository, dnf, NEVRA ed epoch, metadati, EPEL, transazione, scriptlet, idempotente, shells e shell di login); utenti e password (passwd file e comandi, shadow, hash crittografico, sale, cifratura, login.defs, chage, sudo); Git (Git, repository Git, working tree, staging area, commit, remote e push); rete (indirizzo IP, maschera di rete, socket, ss, UDP, DNS, modello a strati). Link nuovi in apropos, awk, cartella di lavoro, df, dispositivo a blocchi/caratteri, file aperto, KiB/MiB, O_TRUNC, PID, pipe, pseudo-terminale, readlink, sezioni del manuale. Righe Manuale da verificare sulla VM.
- 2026-12-18: verificate sulla VM le righe Manuale delle voci recuperate (83 righe: pagina, sezione, sottosezione e riga con `MANWIDTH=80`; per GRUB anche `info grub2`).
- 2026-12-18: revisione delle etimologie di tutte le voci: aggiunte le radici latine e greche attestate che mancavano (circa 90 voci, soprattutto dal 07/12), segnalate le parole germaniche e le origini incerte; corretto *apropos* (latino, non greco) e *Vagrant* (origine incerta); aggiunta la riga Nome a redirezione ambigua, virgolette doppie e singole, `$`.
- 2026-12-17: aggiunti box, provider, UUID, Vagrant, Vagrantfile (lab track1Vagrant, capitolo 27, oggi 34).
- 2026-12-16: aggiunti authorized_keys, chgrp, chown, find, known_hosts, passphrase, ssh-agent/ssh-add, ssh-copy-id, ssh-keygen, sticky bit, SUID/SGID, StrictModes, umask, usermod -aG (capitoli 05, 19 e §10 del 03); link nuovi in chmod e ssh.
- 2026-12-16: aggiunta a ogni voce la riga **Manuale** (pagina, sezione, riga con `MANWIDTH=80`), verificata sulla VM; nuove voci dello Step 8: array associativo, background, chiavi di un array, exit, id, interprete errato, kill, let, segnale, SIGUSR1, sleep, test e `[`, time, trap, UID, wait, `$!`.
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
