# Capitolo 09 – Scripting Bash

## Obiettivi

Alla fine del capitolo saprai:

- descrivere **in che ordine** bash trasforma una riga di testo in un comando da eseguire: divisione in parole, espansioni, rimozione delle virgolette, esecuzione;
- usare virgolette singole, doppie e barra rovesciata, prevedendo cosa arriva davvero al comando;
- assegnare e leggere **variabili**, e distinguere le variabili di shell da quelle d'**ambiente**;
- usare i **parametri speciali** `$?`, `$0`, `$$`, `$#`;
- mettere l'output di un comando dentro una riga con la **sostituzione di comando** `$( … )`;
- spiegare cosa succede a livello di **processi** quando bash esegue un builtin, un programma su disco o `exec`;
- scrivere uno **script** eseguibile, spiegare chi legge lo **shebang** e perché serve `./`;
- scegliere tra `echo` e `printf` per stampare.

## Prerequisiti

- Capitolo 03, paragrafi 1–4: cos'è la shell, i file descriptor, le redirezioni e la pipe.
- Capitolo 04: file, inode e permessi a grandi linee (il permesso `x` lo usiamo qui, i permessi nel dettaglio sono nel capitolo 05).

Questo capitolo raccoglie la teoria del **lab di scripting** (`studio/lezioni/scripting/`): ogni paragrafo è nato da un problema o da una previsione sbagliata, annotati nel Diario della lezione.

---

## Teoria

### 1. Come bash legge una riga

Quando premi Invio, bash non lancia subito niente. Prima trasforma il testo che hai scritto in una **lista di parole**, e solo alla fine esegue. L'ordine reale dei passi è questo:

1. **Divisione in parole.** Bash spezza la riga sui **metacaratteri**: spazio, tab, a capo, e i caratteri `|`, `&`, `;`, `(`, `)`, `<`, `>`. Spazi e tab servono solo a separare e vengono scartati: dieci spazi valgono quanto uno.
2. **Espansioni.** Nelle parole bash cerca i costrutti che cominciano con `$` (e alcuni altri) e li sostituisce con un valore: `$HOME` diventa `/home/dnasso`, `$(date +%Y)` diventa `2026`.
3. **Divisione del risultato** (*word splitting*). Il risultato delle espansioni fatte **fuori dalle virgolette** viene spezzato di nuovo in parole, a ogni carattere della variabile `IFS` (*Internal Field Separator*, «separatore di campo interno»; di serie: spazio, tab, a capo). Il testo fra virgolette non viene toccato. Per questo `"$var"` resta una parola sola anche se contiene spazi, e `$var` no (§5).
4. **Rimozione delle virgolette** (*quote removal*). Le virgolette che avevano un significato per bash vengono tolte: al comando non arrivano.
5. **Esecuzione.** La prima parola è il **comando**, le altre sono i suoi **argomenti**. Il comando riceve un vettore di stringhe, `argv` (*argument vector*): `argv[0]` è il nome del comando, `argv[1]`, `argv[2]`… gli argomenti.

Esempio scomposto:

```sh
echo ciao      mondo
```

| Passo | Risultato |
|---|---|
| Divisione | tre parole: `echo`, `ciao`, `mondo` (gli spazi sono spariti) |
| Espansioni | nessuna |
| Esecuzione | `echo` riceve `argv = [echo, ciao, mondo]` e stampa gli argomenti separati da **un** spazio |

Output: `ciao mondo`. Non è `echo` a «comprimere» gli spazi: non li ha mai visti.

> **Regola:** quasi tutto il lavoro lo fa **bash, prima** di lanciare il comando. Il comando riceve un elenco di argomenti già pronto e non sa come era scritta la riga.

### 2. Virgolette e barra rovesciata

Le virgolette dicono a bash di **non dividere** in parole e, a seconda del tipo, di **non espandere**.

| Scrittura | Divide in parole? | Espande `$`? | Esempio | Arriva al comando |
|---|---|---|---|---|
| nessuna | sì | sì | `echo ciao   $HOME` | `ciao`, `/home/dnasso` |
| `"…"` doppie | no | **sì** | `echo "ciao   $HOME"` | `ciao   /home/dnasso` (un argomento, spazi conservati) |
| `'…'` singole | no | **no** | `echo 'ciao $HOME'` | `ciao $HOME` (letterale) |
| `\` barra rovesciata | — | — | `echo \"ciao   mondo\"` | `"ciao`, `mondo"` |

La **barra rovesciata** (*backslash*) è il carattere di *escape*: toglie il significato speciale al carattere che la segue. Nell'ultima riga le virgolette, precedute da `\`, diventano caratteri normali: non raggruppano più, quindi gli argomenti sono due e le virgolette arrivano a `echo` come testo.

Sono proprio le virgolette **non** protette a sparire al passo 3 (*quote removal*). La prova che le toglie bash, e non `echo`: con `\"` arrivano a `echo` e vengono stampate.

Una barra rovesciata come **ultimo** carattere della riga vuol dire «la riga continua sotto» (*line continuation*): bash toglie la coppia `\` + a capo, mostra il **prompt secondario** `> ` (la variabile `PS2`) e aspetta il resto. Le due righe diventano **un solo** comando: `true || echo A \` seguito da `false || echo B` è la riga `true || echo A false || echo B`.

Fuori dalle virgolette `\n` **non** è un a capo: la barra rende normale la `n`, che resta la lettera `n` attaccata al resto. `\n` come a capo esiste solo nei formati di `printf` (ed `echo -e`), dove lo interpreta il comando, non la shell.

### 3. Le variabili

#### 3.1 Assegnare

```sh
nome=mario
```

Bash riconosce un'**assegnazione** solo se una parola ha la forma `NOME=valore` **tutta attaccata**, e `NOME` è un nome valido (`man bash`, DEFINITIONS, *name*): lettere, cifre e `_`, senza cominciare con una cifra.

Con gli spazi, `nome = mario` non è più un'assegnazione: bash vede tre parole, prende `nome` come comando con gli argomenti `=` e `mario`, e risponde `bash: nome: comando non trovato`.

Un nome non può cominciare con una cifra perché `$1`, `$2`… sono già occupati dai **parametri posizionali** (§5).

**Nel valore di un'assegnazione non c'è word splitting.** `file=$1`, con `$1` uguale a `dati/nome con spazi.log`, mette in `file` tutto il percorso: bash fa le espansioni e toglie le virgolette, ma non divide in parole (`man bash`, PARAMETERS). È un'eccezione, come `[[ … ]]` (§10); le virgolette (`file="$1"`) restano l'abitudine sicura. Se gli spazi intorno all'`=` trasformano la riga in un comando, il messaggio dipende dal nome: `file = $1` non dà «comando non trovato», perché `/usr/bin/file` esiste e prova ad aprire gli argomenti.

#### 3.2 Leggere: l'espansione dei parametri

`$nome` viene sostituito dal valore **prima** di lanciare il comando (*parameter expansion*). Tre regole:

- **Dove finisce il nome.** Al primo carattere che non può farne parte. `"[$nome.txt]"` → `[mario.txt]`; ma `"$nomeX"` cerca una variabile chiamata `nomeX`, e `"$nome_$data"` cerca `nome_`, perché anche `_` fa parte dei nomi (un nome può perfino cominciare con `_`). Per attaccare del testo al nome si usano le graffe: `"${nome}X"` → `marioX`, `"${nome}_${data}"`. I caratteri dopo il nome li scrive chi fa lo script: il **valore** della variabile non conta, perché bash lo espande una volta sola e non lo rilegge.
- **Senza `$` non c'è espansione.** `{nome}` è testo normale: le graffe da sole hanno un significato (*brace expansion*) solo con una virgola o `..` dentro, come `{a,b}` o `{1..5}`. `cp "$1" "$2/{nome}"` crea un file chiamato letteralmente `{nome}`.
- **Variabile non impostata.** Diventa una stringa **vuota**, senza errori: `echo "[ciao $nomeX]"` → `[ciao ]`.
- **Un carattere che chiude il nome non divide le parole.** In `echo $x+$y` (con `x=5`, `y=3`) il `+` chiude il nome `x`, ma non è un metacarattere: `echo` riceve **un** argomento, `5+3`.

#### 3.3 Una variabile è sempre una stringa

Bash non ha tipi: ogni valore è una sequenza di byte. Dopo `x=5`, `x` contiene il **carattere** `5`, cioè il byte 53 (codice ASCII), non il numero cinque:

```sh
x=5; echo -n "$x" | od -t u1
```
```text
0000000  53
0000001
```

Conseguenze pratiche: `$x+$y` incolla testo (`5+3`), non somma; `5` e `05` sono stringhe diverse; un valore diventa un numero solo se un comando o un costrutto lo interpreta così (l'aritmetica di bash si vede nella lezione 14 del lab).

### 4. Variabili di shell e variabili d'ambiente

Ogni **processo** ha un proprio **ambiente** (*environment*): un elenco di coppie `NOME=valore` che il kernel gli consegna alla nascita, copiandolo dal padre. Bash tiene **due** tipi di variabili:

- **variabili di shell:** esistono solo dentro il processo bash che le ha create;
- **variabili d'ambiente:** variabili di shell con l'attributo *export*, che bash copia nell'ambiente di **ogni** figlio che lancia.

```sh
x=5; echo "[$x]"      # [5]: la shell la conosce
printenv x            # niente: printenv è un figlio, e x non è esportata
export x
printenv x            # 5
x=7; printenv x       # 7: l'attributo resta, il valore nuovo viene esportato
```

`export -n x` toglie l'attributo, `unset x` cancella la variabile. Il passaggio va **in una sola direzione**: un figlio riceve una copia, e se la cambia il padre non vede niente.

**Assegnazione davanti a un comando.** `x=5 comando` mette `x=5` solo nell'ambiente di **quel** comando, senza toccare la shell. Attenzione all'ordine dei passi del §1:

```sh
x=5 echo "[$x]"       # stampa [] se x non esiste nella shell
x=5 printenv x        # stampa 5
```

Nel primo caso `$x` viene espanso **dalla shell**, al passo 2, dove `x` non c'è: `echo` riceve `[]` già pronto. Nel secondo `printenv` legge davvero il proprio ambiente, dove `x` vale 5.

### 5. I parametri speciali

Sono variabili che si leggono soltanto: le aggiorna bash.

| Parametro | Contiene | Esempio |
|---|---|---|
| `$?` | il **codice di uscita** dell'ultimo comando: 0 = successo, diverso da 0 = problema | `ls /nessuno; echo $?` → `2` |
| `$0` | il nome con cui è stato avviato il processo (shell o script), cioè il suo `argv[0]` | `bash` in una shell interattiva |
| `$$` | il **PID** della shell | `2395` |
| `$#` | quanti **parametri posizionali** ci sono | `0` in una shell interattiva |
| `$1`, `$2`, … `${10}` | gli argomenti ricevuti da uno script (**parametri posizionali**) | `$10` è `$1` seguito da `0` |
| `$*`, `$@` | tutti i parametri posizionali, da `$1` in poi | si comportano diversamente fra virgolette (sotto) |

I parametri posizionali `$1`, `$2`… non sono parametri speciali: sono gli argomenti, ciascuno nella sua posizione. `$#` invece è speciale: li **conta**, ma non è uno di loro. Il nome dello script **non** è un argomento: sta in `$0`, così come è stato scritto sulla riga (`l01/argomenti.sh`, `../l01/argomenti.sh`…), senza essere trasformato in percorso assoluto.

**`"$*"` e `"$@"`.** Supponi `set -- uno "due tre" quattro` (il builtin `set` con `--` assegna i parametri posizionali della shell corrente: utile per fare prove al prompt). Con `IFS` di serie:

| Scrittura | Parole prodotte | `printf '[%s]\n' …` stampa |
|---|---|---|
| `"$*"` | **una**: i parametri uniti dal primo carattere di `IFS` (lo spazio) | `[uno due tre quattro]` |
| `"$@"` | **una per parametro**, ognuna protetta: come `"$1" "$2" "$3"` | `[uno]`, `[due tre]`, `[quattro]` |
| `$*` o `$@` | le parole di prima, poi **spezzate** dal word splitting (§1, passo 3) | `[uno]`, `[due]`, `[tre]`, `[quattro]` |

Senza virgolette i due si comportano allo stesso modo, e `due tre` diventa due argomenti: un nome di file con uno spazio diventerebbe due file che non esistono. La differenza la fanno le virgolette. Per **passare** gli argomenti a un altro comando senza rovinarli si usa `"$@"`; `"$*"` serve per **mostrarli** come un testo unico.

Due casi limite di `"$@"`, dal manuale (`man bash`, *Special Parameters*):

- se è attaccato ad altro testo nella stessa parola, il pezzo prima si unisce solo al primo parametro e il pezzo dopo solo all'ultimo: con `set -- a "b c" d`, `"x$@y"` dà `xa`, `b c`, `dy`;
- se non ci sono parametri, `"$@"` sparisce del tutto (zero parole), mentre `"$1"` dà comunque una parola vuota.

Il **codice di uscita** (*exit status*) è il numero da 0 a 255 che un processo restituisce al kernel quando termina. Il significato dei numeri diversi da 0 lo decide chi ha scritto il comando, ed è nella sua pagina `man` (sezione *Exit status*): per `ls`, 1 = problema minore, 2 = problema serio. `true` restituisce sempre 0, `false` sempre 1.

`$?` va **salvato subito**, perché ogni comando lo sovrascrive: in `false; echo $?; echo $?` il secondo `echo` stampa `0`, il codice del primo `echo`.

`$0` in una shell interattiva vale `bash`, non `echo`, anche in `echo $0`: l'espansione avviene nella shell, prima di lanciare `echo`. Con `bash -c 'echo "$0"' prova`, la parola dopo la stringa diventa il `$0` della nuova shell.

### 6. La sostituzione di comando

```sh
echo "$(date +%Y)"
```

`$( comando )` viene sostituito dal **testo che il comando stampa** (*command substitution*). Nell'ordine:

1. bash crea un processo figlio, una **subshell** (una copia di sé stessa), ed esegue lì `date +%Y`;
2. collega lo standard output del figlio a un canale che legge lei, invece che al terminale: per questo `2026` non compare subito a schermo;
3. aspetta che il figlio finisca, toglie gli **a capo finali** dal testo raccolto e lo mette al posto di `$( … )`;
4. solo ora lancia `echo`, che riceve l'argomento `2026` e non sa che lì c'era un comando.

Il `$` quindi non vuol dire sempre «variabile»: vuol dire «qui c'è qualcosa da espandere», e quello che segue dice cosa (un nome, un parametro speciale, un comando tra parentesi).

**I backtick.** La forma antica, ereditata dalla Bourne shell, usa l'accento grave: `` `date +%Y` `` equivale a `$(date +%Y)`. Il backtick **non è una virgoletta**: non blocca niente, anzi esegue. Oggi si preferisce `$( … )`, perché non si confonde con l'apice `'` e si può annidare (`$(… $(…) …)`).

Dentro gli **apici singoli** la sostituzione non avviene: `echo '$(date +%Y)'` stampa il testo così com'è. Dentro le **doppie** sì, ed è il modo consigliato di usarla, perché il risultato resta un solo argomento anche se contiene spazi.

Il caso d'uso tipico negli script è salvare l'output di un comando in una variabile:

```sh
oggi=$(date +%F)
cartella=$(pwd)
printf '%s\n' "data: $oggi" "cartella: $cartella"
```

### 7. Come bash trova ed esegue un comando

#### 7.1 L'ordine di ricerca

Se la prima parola **non contiene `/`**, bash la cerca in quest'ordine:

1. **alias** (`ls` su Rocky è un alias di `ls --color=auto`);
2. **parole chiave** della shell (`if`, `for`, `while`…);
3. **funzioni** definite nella shell;
4. **builtin**, i comandi interni di bash (`cd`, `echo`, `export`, `help`…);
5. **programmi su disco**, cercati nelle cartelle elencate in `$PATH` (separate da `:`), nell'ordine.

`type nome` dice in quale categoria cade; `type -a nome` le elenca tutte (per esempio `echo` è sia un builtin sia `/usr/bin/echo`).

Se la parola **contiene almeno una `/`**, bash non cerca niente: la usa come percorso. Per questo uno script nella cartella corrente si lancia con `./script.sh` (`.` è la cartella corrente): la cartella corrente non è in `$PATH`, e `script.sh` da solo dà `comando non trovato`. È una scelta di sicurezza: se ci fosse, un file chiamato `ls` lasciato in una cartella condivisa verrebbe eseguito al posto del vero `ls`.

I builtin non hanno pagina `man` e `apropos` non li trova: si documentano con `help nome`, oppure in `man bash`, sezione SHELL BUILTIN COMMANDS (`help -d '*' | grep parola` cerca nelle loro descrizioni).

#### 7.2 Builtin e programmi: cosa succede ai processi

- **Builtin:** è codice dentro il programma bash, eseguito dal **processo della shell stessa**, senza creare processi. Per questo un builtin può cambiare lo stato della shell.
- **Programma su disco:** bash crea un **figlio** con la chiamata di sistema `fork()` (una copia di sé con un PID nuovo); il figlio chiama `execve()`, che **sostituisce** il suo programma con quello del file (stesso PID, codice e memoria nuovi); il padre aspetta che il figlio finisca e ne raccoglie il codice di uscita, che diventa `$?`.

**Perché `cd` deve essere un builtin.** La cartella di lavoro (*current working directory*) è una proprietà di ogni processo, e un processo può cambiare solo la propria (`chdir()`). Esiste anche `/usr/bin/cd` (lo richiede POSIX), ma lanciato come programma cambia la cartella del **figlio**, che poi termina: `/usr/bin/cd /tmp; pwd` ti lascia dov'eri. Lo stesso vale per tutto ciò che modifica la shell: `export`, `exit`, le assegnazioni.

#### 7.3 `exec`: `execve()` senza `fork()`

Il builtin `exec comando` chiama `execve()` **direttamente nel processo della shell**, senza creare un figlio: la shell viene sostituita dal comando, con lo stesso PID. Quando il comando finisce, la shell non c'è più. Esperimento:

```sh
bash                  # nuova shell figlia
echo $$               # 2445
exec ps -o pid,comm   # PID COMMAND: 2395 bash, 2445 ps
echo $$               # 2395: si è tornati alla shell padre
```

`ps` ha il PID che era della bash 2445, e la bash 2445 non compare più. Fatto nella shell principale di una sessione, `exec` la chiude: `exec echo $0` dentro `script` termina la registrazione.

### 8. Lo script

Uno **script** (dal latino *scriptum*, «scritto») è un file di testo con una lista di comandi che la shell esegue in ordine, uno dopo l'altro.

#### 8.1 Lo shebang

```sh
#!/usr/bin/env bash
```

La prima riga comincia con `#!`, lo **shebang** (*sharp* `#` + *bang* `!`). Per bash è un commento; la legge invece il **kernel**:

1. scrivi `./script.sh`; bash fa `fork()` e il figlio chiama `execve("./script.sh", …)`;
2. il kernel controlla che il file abbia il permesso `x`, poi ne legge i primi byte. Se sono `#!` (in ASCII 35 e 33, il «numero magico» degli script), legge il resto della riga;
3. esegue l'interprete indicato passandogli il percorso dello script: in pratica `/usr/bin/env bash ./script.sh`;
4. `env` cerca `bash` in `$PATH` e chiama `execve()`: **diventa** bash, con lo stesso PID. Per questo in `ps` non compare nessun processo `env`;
5. bash apre il file come testo, salta la prima riga (commento) ed esegue il resto.

Il percorso nello shebang dev'essere **assoluto**, perché il kernel non usa `$PATH`. `/usr/bin/env bash` serve a trovare bash ovunque sia installata (su certi sistemi non è in `/bin`). L'interprete può essere qualsiasi programma che legge un file: `python3`, `awk`…

**Senza shebang** il kernel non riconosce il formato ed `execve()` fallisce con l'errore `ENOEXEC`. Bash ripiega eseguendo il file da sé, quindi da terminale sembra funzionare; lanciato da un altro programma (`cron`, uno script Python) lo stesso file fallisce.

**Come ripiega Bash, passo per passo** (`man bash` › *COMMAND EXECUTION*, riga 2706 con `MANWIDTH=80`):

1. Bash fa `fork()`: il figlio è una **copia** della shell interattiva, con tutto ciò che questa ha in memoria (variabili anche non esportate, funzioni, alias, opzioni).
2. Il figlio chiama `execve("./senza.sh", …)`. Il kernel non riconosce il formato e risponde con l'errore `ENOEXEC` (`man 2 execve`, riga 305): non esegue nulla e non sceglie nessuna shell.
3. È **Bash**, nel figlio, a decidere che il file è uno script. Il figlio è già una Bash, quindi non deve avviarne una nuova: si **reinizializza**, cioè butta via ciò che ha ereditato dalla copia (variabili non esportate, funzioni, alias, opzioni) e tiene solo l'ambiente. Imposta `$0` e i parametri posizionali e legge il file riga per riga. L'effetto è come se fosse stata lanciata una Bash nuova (*as if a new shell had been invoked*).
4. Unica eccezione: la **tabella hash**, l'elenco dei percorsi completi dei comandi già trovati in `$PATH` (`hash` senza argomenti la mostra). Il figlio la tiene, così non deve ricercare in `$PATH` i comandi che il padre aveva già trovato.

Il *subshell* di cui parla il manuale è proprio questo figlio. Come in ogni subshell, però, `$$` **non** viene ricalcolato: nello script stampa il PID della shell interattiva, anche se il processo è un altro. Prova sulla VM, 17/12, con `x=1` non esportata e l'alias `ll` definiti nel padre:

```
padre 2424
figlio 2424 x=[]
./senza.sh: riga 1: type: ll: non trovata
```

Stesso `$$`, ma `x` e l'alias sono spariti: la reinizializzazione li ha buttati. Con lo shebang, invece, `execve` avvia una Bash davvero nuova e `$$` è il suo PID.

#### 8.2 Il permesso di esecuzione

Un file creato con un editor nasce senza il permesso `x`. Si aggiunge con `chmod`:

```sh
chmod +x script.sh     # senza u/g/o vale per tutti, meno quanto toglie la umask
ls -l script.sh        # -rwxr-xr-x
```

#### 8.3 `./script.sh` contro `bash script.sh`

| | `./script.sh` | `bash script.sh` |
|---|---|---|
| Su cosa si chiama `execve()` | sullo script | su `/usr/bin/bash` |
| Chi legge lo shebang | il kernel, che lancia `env`, che diventa `bash` | nessuno: per bash è un commento |
| Permessi necessari sullo script | `x` e `r` | solo `r` |
| Chi sceglie l'interprete | l'autore, con lo shebang | chi lancia il comando |

In entrambi i casi c'è **un solo** processo nuovo, `bash script.sh`, figlio della shell: lo mostra `ps -o pid,ppid,args` messo dentro lo script.

### 9. Stampare: `echo` e `printf`

- **`echo`** stampa gli argomenti separati da uno spazio e aggiunge un a capo. Semplice, ma il suo comportamento con le opzioni (`-n`, `-e`) e con le barre rovesciate cambia da una shell all'altra, e un valore che comincia con `-` può essere preso per un'opzione.
- **`printf`** (*print formatted*, dal linguaggio C) usa un **formato**: il primo argomento è un testo in cui `%s` viene sostituito dall'argomento successivo e `\n` è l'a capo. Tutto il resto del formato viene **copiato tale e quale**, spazi compresi, e nessun a capo viene aggiunto da solo. Se gli argomenti sono più dei segnaposto, `printf` **riusa il formato** da capo:

```sh
printf '%s\n' uno "due tre" quattro
```
```text
uno
due tre
quattro
```

`printf` è definito da POSIX e si comporta ovunque allo stesso modo: negli script è la scelta più sicura, soprattutto con dati che arrivano dall'esterno.

**Spazi invisibili.** Un formato `'%s \n'` aggiunge uno spazio prima di ogni a capo: a occhio non si vede, ma un confronto esatto fallisce. Quando due valori «sembrano uguali» ma non lo sono, si guardano i byte:

```sh
./script.sh | head -n 1 | od -c
```

### 10. Collegare i comandi: `;`, `&&`, `||` e i test

Un comando comunica com'è andato **solo** con il codice di uscita (§5). Bash lo usa per decidere se lanciare il comando successivo (`man bash`, sezione *Lists*):

| Scrittura | Il comando `B` parte… | Si legge |
|---|---|---|
| `A ; B` | sempre, dopo che `A` è finito | «poi» |
| `A && B` | solo se `A` è uscito con **0** (*AND list*) | «e, se è andato bene» |
| `A \|\| B` | solo se `A` è uscito con un valore **diverso da 0** (*OR list*) | «oppure, se è fallito» |

```sh
true && echo A; false && echo B; true || echo C; false || echo D
```

stampa `A` e `D`. Il codice di uscita dell'intera lista è quello dell'**ultimo comando eseguito**; anche uno script senza `exit` esce con il codice del suo ultimo comando.

**Ogni comando ha i suoi codici.** `ls` distingue 1 (problema minore) e 2 (argomento inaccessibile); `cp` usa 1 per qualsiasi fallimento. Si leggono nella sezione *Exit status* della pagina `man`. E un codice 0 vuol dire solo che il comando è riuscito, non che abbia fatto quello che volevi: `cp` che copia in `{nome}` esce con 0.

**I test.** `[[ … ]]` è una **parola chiave** di bash (`type [[`): valuta un'**espressione condizionale** e esce con 0 se è vera, 1 se è falsa, senza stampare niente. Le espressioni sono in `man bash`, *CONDITIONAL EXPRESSIONS*, e in breve in `help [[`:

| Espressione | Vera se… | Guarda |
|---|---|---|
| `[[ stringa ]]` | la stringa non è vuota | il testo |
| `[[ -e percorso ]]` | qualcosa esiste a quel percorso | il disco (`stat()`) |
| `[[ -f percorso ]]` | esiste ed è un **file regolare** | il disco |
| `[[ -d percorso ]]` | esiste ed è una **cartella** | il disco |

`[[ "dati/non esiste.ini" ]]` è **vero**: controlla solo che la stringa non sia vuota. Per sapere se un file c'è serve `-f` (o `-e`), che chiede al kernel. Dentro `[[ … ]]` bash non fa il word splitting, quindi `[[ -f $1 ]]` funziona anche con gli spazi; il vecchio comando `[` (cioè `test`) invece è un comando normale e senza virgolette si rompe. Le virgolette conviene metterle sempre.

Insieme, test e `&&` fanno partire un comando solo a una condizione, senza `if` (che arriva nella lezione 02): `[[ -f "$1" ]] && mkdir -p "$2"` crea la cartella solo se il file da copiare esiste.

### 11. Copiare e creare cartelle: cosa succede sotto

- **`cp SORGENTE DESTINAZIONE`** (*copy*): fa `stat()` sulla sorgente (se manca: «impossibile eseguire stat», codice 1), poi apre la destinazione con `open()` e i flag `O_CREAT` (crea se manca) e `O_TRUNC` (svuota se esiste), e ci copia i byte. Un file con lo stesso nome viene **sovrascritto senza avviso**. Il kernel crea solo l'**ultimo** pezzo del percorso: se manca una cartella intermedia risponde `ENOENT` (*Error NO ENTry*), che diventa «File o directory non esistente».
- **`cp -r`** (*recursive*): la ricorsione riguarda la **sorgente**, cioè copia una cartella con tutto quello che contiene. Non crea le cartelle della destinazione.
- **`mkdir -p`** (*make directory*, *parents*): crea ogni cartella che manca lungo il percorso, una `mkdir()` per livello, e non dà errore se esiste già.
- **`basename PERCORSO`**: stampa l'ultimo pezzo di un percorso (`basename "dati/conf di prova.ini"` → `conf di prova.ini`). Il percorso è **un** argomento: senza virgolette un nome con spazi diventa più operandi («operando in più»).
- **Alias e script.** Su Rocky il `.bashrc` di root contiene `alias cp='cp -i'` (*interactive*, chiede prima di sovrascrivere): negli script gli alias **non valgono**, quindi lì `cp` sovrascrive in silenzio. Si controlla con `type cp`.

**Copie datate.** Con il formato `date +%Y%m%d` due lanci nello stesso giorno producono lo stesso nome e la seconda copia cancella la prima: per una copia di sicurezza è un guasto. Si aggiungono ora, minuti e secondi (`+%Y%m%d%H%M%S`: l'ordine alfabetico coincide con quello cronologico) oppure si evita di sovrascrivere (`man cp`: `--no-clobber`, `--backup`).

### 12. Trovare gli errori: `bash -x` e `shellcheck`

**`bash -x script ARGOMENTI`** (*xtrace*, «traccia dell'esecuzione»; anche `set -x` dentro lo script) stampa su **stderr**, prima di eseguirlo, ogni comando come lo vede bash **dopo le espansioni**, preceduto dal contenuto di `PS4` (di serie `+ `). Le virgolette singole nella traccia le aggiunge bash per mostrare i confini delle parole; le redirezioni non compaiono.

Il primo carattere di `PS4` si ripete per ogni **livello di annidamento**: `+` è la shell dello script, `++` la subshell di una `$( )`, `+++` una `$( )` dentro un'altra.

```sh
bash -x -c 'x=$(echo $(echo ciao))'     # +++ echo ciao   ++ echo ciao   + x=ciao
bash -x -c 'y=$(echo a)$(echo b)'       # ++ echo a   ++ echo b   + y=ab
```

Le sostituzioni **annidate** escono dalla più interna (ogni livello aspetta il risultato di quello sotto); quelle **affiancate** si eseguono da sinistra a destra, e i risultati attaccati nella stessa parola si incollano senza spazio.

La traccia di uno script rotto mostra subito il tipo di errore: `+ file = dati/nome con spazi.log` (cinque parole: comando `file`); `+ righe=wc` seguito da `+ -l` (un'assegnazione nell'ambiente del comando `-l`); `redirezione ambigua` quando la parola dopo `<` diventa più parole.

**`shellcheck script`** legge il **testo** e segnala schemi rischiosi, con un codice (`SC2086`…) e un livello (*error*, *warning*, *info*). Sullo script rotto della lezione 01 trova spazi intorno all'`=` (SC2283), output di un comando assegnato senza `$( )` (SC2037), variabili senza virgolette (SC2086), espansioni dentro apici singoli (SC2016). Non vede ciò che non sta nel testo (il permesso `x` è nell'inode) né gli errori di logica (le cartelle create prima di controllare il file). Il livello non dice la gravità reale: un *info* sulle virgolette può bloccare lo script.

---

## Comandi e file di riferimento

| Comando / file | A cosa serve | Documentazione |
|---|---|---|
| `echo` | stampa gli argomenti con un a capo | `help echo` |
| `printf` | stampa secondo un formato | `help printf`, `man 1 printf` |
| `export`, `unset` | esporta o cancella una variabile | `help export`, `help unset` |
| `printenv` | stampa l'ambiente del processo | `man printenv` |
| `type` | dice se un nome è alias, parola chiave, funzione, builtin o file | `help type` |
| `help` | documentazione dei builtin | `help help` |
| `exec` | sostituisce la shell con un comando | `help exec` |
| `bash -c 'stringa' [nome]` | esegue una stringa in una nuova bash | `man bash`, OPTIONS |
| `env` | esegue un comando cercandolo in `$PATH` | `man env` |
| `chmod +x` | aggiunge il permesso di esecuzione | `man chmod` |
| `ps -o pid,ppid,args` | processi con PID, PID del padre e riga di comando completa | `man ps` |
| `od -c` | mostra i byte di un testo, caratteri invisibili compresi | `man od` |
| `fork()`, `execve()` | creare un processo, sostituirne il programma | `man 2 fork`, `man 2 execve` |
| `set -- a b c` | imposta i parametri posizionali della shell corrente | `help set` |
| `[[ … ]]` | valuta un'espressione condizionale (`-f`, `-e`, `-d`…) | `help [[`, `man bash` CONDITIONAL EXPRESSIONS |
| `&&`, `\|\|`, `;` | collegano i comandi secondo il codice di uscita | `man bash`, *Lists* |
| `cp`, `cp -r` | copiare file; copiare cartelle con il contenuto | `man cp` |
| `mkdir -p` | creare cartelle con tutti i livelli mancanti | `man mkdir` |
| `basename` | ultimo pezzo di un percorso | `man basename` |
| `bash -x`, `set -x` | traccia dei comandi dopo le espansioni | `man bash` (`set`, `PS4`) |
| `shellcheck` | analisi del testo di uno script | `man shellcheck` |
| `man bash` | sezioni DEFINITIONS, Special Parameters, Word Splitting, EXPANSION (*Parameter Expansion*, *Command Substitution*), QUOTING, SHELL BUILTIN COMMANDS | — |

## Errori comuni e troubleshooting

| Sintomo | Causa | Come accorgersene |
|---|---|---|
| `nome: comando non trovato` dopo `nome = valore` | spazi intorno all'`=`: non è un'assegnazione | il messaggio cita il nome della variabile come se fosse un comando |
| `x=5 echo "$x"` stampa vuoto | `$x` è espanso dalla shell prima, dove `x` non c'è | prova con `x=5 printenv x` |
| `$( … )` scambiata per una variabile | il `$` non vuol dire sempre «variabile» | rileggi cosa segue il `$` |
| un backtick trattato come un apice | `` ` `` esegue, `'` protegge | `echo '$(date)'` contro ``echo `date` `` |
| `Permesso negato` con `./script.sh` | manca il permesso `x` | `ls -l script.sh` |
| `comando non trovato` con `script.sh` | la cartella corrente non è in `$PATH` | usa `./script.sh` |
| due valori «uguali» che il confronto dice diversi | spazi in testa o in coda (formato di `printf`, colonne allineate) | `… | od -c` |
| un argomento con uno spazio arriva diviso in due | `$@` o `$*` (o `$var`) senza virgolette: word splitting | `printf '[%s]\n' $@` contro `"$@"` |
| il risultato di `$( … | awk …)` è vuoto | `awk` senza `print` non scrive niente | prova il pezzo da solo al prompt |
| lo script resta fermo senza stampare | un comando (es. `awk`) non ha input e legge dal terminale | il comando nella pipeline riceve qualcosa? |
| un file chiamato `{nome}` o un percorso senza il nome | `{nome}` senza `$`, o `$nome_` letto come variabile `nome_` | `echo "[…]"` della stessa stringa |
| `basename: operando … in più` | `basename $1` senza virgolette, nome con spazi | conta gli argomenti con `printf '[%s]\n' $1` |
| `cp -r` non crea le cartelle di destinazione | la ricorsione riguarda la sorgente | serve `mkdir -p` prima |
| la seconda copia del giorno cancella la prima | stesso nome, `cp` tronca e riscrive | data con ora, minuti e secondi |
| la riga continua con `>` | `\` come ultimo carattere | togli la barra o premi Ctrl+C |
| `grep mem` non trova `Mem:` | `grep` distingue maiuscole e minuscole | `grep -i` |

**Metodo.** Quando uno script non fa quello che ti aspetti: lancialo **da solo** e guarda l'output prima del correttore; se è una pipeline, accorciala e controlla un pezzo alla volta da sinistra; se l'occhio non basta, guarda i byte.

## Collegamento con l'esame EX200

Obiettivo «Create simple shell scripts»:
- usare l'output dei comandi dentro uno script (sostituzione di comando, §6);
- elaborare gli argomenti di uno script (`$1`, `$#`, §5; da completare con il problema 2 del lab);
- scrivere script eseguibili con lo shebang (§8).

Le parti su condizioni (`if`, `test`) e cicli (`for`, `while`) arriveranno con le lezioni 02 e 03 del lab.

## Esercizi

1. Senza lanciarlo, scrivi cosa stampa `echo "a   b" 'c   $HOME' d\ \ e` e quanti argomenti riceve `echo`. Poi verificalo con `printf '[%s]\n' "a   b" 'c   $HOME' d\ \ e`.
2. Assegna `file=report` e stampa `report_2026.txt` usando la variabile. Spiega perché `"$file_2026.txt"` non funziona.
3. Prevedi l'output di `y=1; y=2 bash -c 'echo "$y"'; echo "$y"`, poi verificalo.
4. Scrivi uno script che stampa su due righe, con `printf`, la data di oggi nel formato `AAAA-MM-GG` e il numero di file nella tua home (prefissi `data: ` e `file: `). Controlla con `od -c` che non ci siano spazi in coda.
5. Crea `/tmp/qual.sh` con `#!/usr/bin/env bash` e una riga `echo "$0"`. Prevedi cosa stampa lanciato come `/tmp/qual.sh`, come `bash /tmp/qual.sh` e come `cd /tmp; ./qual.sh`.
6. Con `ps -o pid,ppid,args` dentro uno script, verifica quanti processi nascono lanciando `bash -c ./script.sh` da terminale. Disegna l'albero padre → figlio.

## Domande di autoverifica

1. In che ordine bash divide in parole, espande e toglie le virgolette? Perché l'ordine conta in `x=5 echo "$x"`?
2. Chi toglie le virgolette, bash o il comando? Come lo dimostri?
3. Perché in shell `5` e `05` sono valori diversi?
4. Che differenza c'è tra una variabile di shell e una d'ambiente? In che direzione viaggiano le variabili tra padre e figlio?
5. Cosa fa bash, passo per passo, con `$(comando)`? Cosa succede agli a capo finali?
6. Perché `cd` non può essere un programma esterno?
7. Cosa resta uguale e cosa cambia in un processo dopo `execve()`?
8. Chi legge la riga `#!`? Cosa succede se manca?
9. Perché in `ps` non compare mai un processo `env` quando lanci uno script con `#!/usr/bin/env bash`?
10. Quali permessi servono sullo script con `./script.sh` e con `bash script.sh`, e perché sono diversi?
11. Perché `printf` è preferibile a `echo` negli script?
12. Quante parole producono `"$*"`, `"$@"` e `$@` con `set -- a "b c"`? Da cosa dipende la differenza?
13. Perché `$0` non basta a sapere il nome di uno script senza percorso?
14. Che differenza c'è tra `A ; B`, `A && B` e `A || B`? Con quale codice esce ciascuna lista?
15. Perché `[[ $1 ]]` non dice se un file esiste? Quale espressione serve, e cosa chiede al kernel?
16. Perché `cp -r` non crea le cartelle di destinazione, e cosa succede nel kernel quando manca una cartella intermedia?
17. Perché `"$nome_$data"` non dà errore pur non funzionando?
18. Cosa indica il numero di `+` nella traccia di `bash -x`? In che ordine compaiono sostituzioni annidate e affiancate?
19. Quali errori di uno script `shellcheck` non può trovare, e perché?

## Fonti

- `man bash`: DEFINITIONS, QUOTING, PARAMETERS, EXPANSION, COMMAND EXECUTION, SHELL BUILTIN COMMANDS.
- `man 2 fork`, `man 2 execve`, `man 1 env`, `help printf`, `help exec`, `help type`.
- *Learning Bash with Rocky* (libro dell'Academy).
- Lab di scripting, [lezione 01](../../studio/lezioni/scripting/01-primo-script.md): problemi 0 e 1 e Diario.

## Cronologia

- 2026-12-17: §8.1, come ripiega Bash su uno script senza shebang (`ENOEXEC`, figlio che si reinizializza, tabella hash conservata, `$$` del padre), dalla domanda 8 del ripasso quotidiano, con prova sulla VM.
- 2026-12-07: creato il capitolo con la teoria della lezione 01 del lab (problemi 0 e 1, 27/11 – 07/12): lettura di una riga, virgolette, variabili e ambiente, parametri speciali, sostituzione di comando, ricerca ed esecuzione dei comandi (`fork`, `execve`, `exec`), shebang, `echo` e `printf`.
- 2026-12-09: problema 2 della lezione 01 (`argomenti.sh`): divisione del risultato delle espansioni (*word splitting*, `IFS`) come passo del §1; parametri posizionali contro speciali, `$0` con il percorso, `"$*"` e `"$@"` (§5); tre righe di errori comuni; due domande di autoverifica.
- 2026-12-09: problema 3 della lezione 01 (`salva-conf.sh`): fine del nome di una variabile con `_`, `{nome}` senza `$` (§3.2); continuazione di riga e `\n` fuori dalle virgolette (§2); nuovi §10 (`;`, `&&`, `||`, codici di uscita per comando, `[[ … ]]` e `-f`) e §11 (`cp`, `cp -r`, `mkdir -p`, `basename`, alias negli script, copie datate); cinque righe di errori comuni; quattro domande di autoverifica.
- 2026-12-09: problema 4 della lezione 01 (`conta-righe.sh`): niente word splitting nel valore delle assegnazioni (§3.1); nuovo §12 su `bash -x` (livelli di `PS4`, ordine delle sostituzioni) e `shellcheck`; due domande di autoverifica. Lezione 01 del lab conclusa.
