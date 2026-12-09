---
tags:
  - lezione
  - scripting
aliases:
  - Scripting 01 — Il primo script
---
# Scripting 01 — Il primo script

Prima di programmare serve capire cosa la shell fa di ciò che scrivi: dove finisce un argomento, quando una variabile si spezza, cosa significa «eseguibile».

La teoria scoperta in questa lezione è nel [Capitolo 09 – Scripting Bash](../../../docs/libro/09-scripting-bash.md).

```sh
./prepara.sh 01 && cd palestra/l01
```

## La mappa

| #   | Problema                                     | Stato |
| --- | -------------------------------------------- | ----- |
| 0   | Previsioni — carta e penna, poi la prova     | ✅ |
| 1   | `scheda.sh` — inquadrare una macchina        | ✅ |
| 2   | `argomenti.sh` — cosa riceve uno script      | ✅ |
| 3   | `salva-conf.sh` — copia prima di toccare     | ✅ |
| 4   | `conta-righe.sh` — riparare uno script rotto | ✅ |

---

## Problema 0 — Previsioni

**Situazione.** Prima di scrivere script conviene sapere cosa fa la shell con una riga sola. Ogni previsione sbagliata è una regola che ancora non conosci.

> [!info] Il contesto
> **Lo scenario.** Chi amministra macchine Linux lavora soprattutto scrivendo comandi in un terminale, e presto mette i comandi che ripete in un file.
> - **Shell** (inglese, «guscio»): il programma che legge ciò che scrivi e lancia i comandi. Avvolge il nucleo del sistema come un guscio.
> - **Script** (latino *scriptum*, «scritto», poi il copione degli attori): un file di testo con una lista di comandi, che la shell esegue in ordine.
>
> **Perché conta.** Uno script fa esattamente ciò che la shell capisce, non ciò che intendevi. Se non sai come legge una riga, non sai cosa farà il tuo script.

**Compito.** Per ogni riga scrivi **prima** cosa stampa e perché, poi lanciala.

```sh
echo ciao      mondo
echo "ciao      mondo"
echo 'ciao $HOME' "ciao $HOME"
nome=mario; echo "ciao $nome"; echo "ciao $nomeX"; echo "ciao ${nome}X"
nome = mario
x=5 echo "[$x]"
x=5; echo "[$x]"
ls /nessuno; echo $?
true; echo $?; false; echo $?
echo $0 $$ $#
type echo cd ls
cat /etc/hostname | wc -c
echo uno; echo due > /dev/null; echo tre
echo "$(date +%Y)" e `date +%Y`
```

**Verifica.** Si controlla a mano, con Claude: spiega ogni errore di previsione.

**Dopo.** Perché `nome = mario` dà errore e `nome=mario` no? Cosa vuol dire che in shell una variabile è sempre una stringa? Che differenza c'è fra un comando interno e un programma su disco, secondo `type`?

---

## Problema 1 — `scheda.sh`

**Situazione.** Ti danno l'accesso a un server che non hai mai visto. Prima di toccare qualsiasi cosa vuoi sapere dove sei, e lo vuoi sapere con un solo comando su ogni macchina.

> [!info] Il contesto
> **Lo scenario.** Un nuovo incarico, o un cliente nuovo: ricevi l'accesso a un **server** (il computer che offre servizi ad altri) e non sai niente di lui. Prima di toccarlo fai una ricognizione, la stessa su ogni macchina.
> - **Kernel** (inglese, «nocciolo»): il nucleo del sistema operativo, che gestisce hardware e processi. La sua versione dice quali funzioni ha.
> - **CPU** (*Central Processing Unit*) e **core** («nucleo»): il processore e le unità di calcolo indipendenti che contiene.
> - **RAM** (*Random Access Memory*): la memoria di lavoro. **MiB** (*mebibyte*, «mega binario»): 1024 × 1024 byte.
> - **`/`**: la radice (*root*) dell'albero dei file, da cui partono tutte le cartelle.
>
> **Perché conta.** Un disco quasi pieno o una macchina con poca memoria cambiano cosa puoi fare senza rischi. Raccogliere i dati a mano, macchina per macchina, porta a confonderli.

**Compito.** Lo script stampa esattamente queste sei righe, senza argomenti:

```text
host: <nome della macchina>
kernel: <versione del kernel>
utente: <chi sta eseguendo lo script>
core: <numero di CPU>
ram_mib: <RAM totale in MiB, solo il numero>
disco_root_libero: <spazio libero su />, come 12G
```

**Verifica.** `../../verifica.sh 01 1`

> [!question]- Indizio 1
> Riesci a farlo prima a mano, un dato alla volta? Quale comando ti ha già risposto a domande simili negli appunti di [Capitolo 03 §7, La documentazione locale](../../../docs/libro/03-shell-strumenti-essenziali.md#7-la-documentazione-locale)?

> [!question]- Indizio 2
> Ti manca il nome di un comando. Come chiedi al sistema «quale comando parla di memoria»? Cosa cerca `apropos`, e dove?

> [!question]- Indizio 3
> Un comando stampa una tabella e a te serve una casella. Come isoli prima la riga e poi la colonna? E come fai finire l'output di un comando in mezzo a una frase?

**Dopo.** Perché il file parte con `#!`, e chi legge quella riga: la shell o il kernel? Cosa cambia fra `bash scheda.sh` e `./scheda.sh`? Perché `./` è necessario?

---

## Problema 2 — `argomenti.sh`

**Situazione.** Ogni comando Linux riceve una lista di argomenti. Prima di scrivere script che ne accettano, vuoi vedere con i tuoi occhi cosa arriva.

> [!info] Il contesto
> **Lo scenario.** Quasi tutti gli script ricevono qualcosa da chi li lancia: un nome di file, un utente, un numero. Il collega che lo usa scrive la riga, lo script deve capire cosa gli è arrivato.
> - **Comando** (latino *mandare*, «affidare un incarico»): la prima parola della riga, il programma a cui affidi il lavoro.
> - **Argomento** (latino *argumentum*, «ciò che chiarisce»; in matematica il valore dato a una funzione): ciascuna parola che segue il nome del comando sulla riga.
>
> **Perché conta.** Se uno script vede due argomenti dove l'utente ne ha scritto uno, per esempio un nome di file con uno spazio, lavora sul file sbagliato o su un file che non esiste.

**Compito.** `./argomenti.sh uno "due tre" quattro cinque` deve stampare:

```text
script: argomenti.sh
quanti: 4
1: uno
2: due tre
3: quattro
```

Il nome va stampato senza percorso, anche se lanci lo script con `../l01/argomenti.sh`.

**Verifica.** `../../verifica.sh 01 2`

> [!question]- Indizio 1
> Prova `echo` con un argomento fra virgolette e uno senza. Chi toglie le virgolette: la shell o `echo`? Cosa riceve quindi lo script?

> [!question]- Indizio 2
> Lancia lo script da un'altra cartella e guarda cosa contiene la variabile col suo nome. Il percorso è un testo: quale comando visto nel manuale Bash ne tiene solo l'ultimo pezzo?

**Dopo.** Scrivi una prova in cui `"$*"` e `"$@"` danno risultati diversi. Il manuale dice che la differenza si vede cambiando `IFS`: è l'unico modo? Cosa fanno le virgolette?

---

## Problema 3 — `salva-conf.sh`

**Situazione.** Regola di ogni sistemista: prima di modificare una configurazione se ne salva una copia datata. Il manuale parte da uno script simile, ma con i nomi di file scritti dentro: il tuo deve funzionare con qualsiasi file.

> [!info] Il contesto
> **Lo scenario.** Devi cambiare il comportamento di un servizio, per esempio la porta di un server web. Il servizio legge le sue regole da un file di testo, quasi sempre sotto `/etc`.
> - **Configurazione** (latino *configurare*, «dare forma insieme»): il file che decide come si comporta un programma.
> - **`/etc`** (da *et cetera*, «e il resto»): nei primi Unix era la cartella delle cose varie, oggi raccoglie le configurazioni del sistema.
> - **Copia datata**: una copia con la data nel nome, così sai a quale momento risale.
>
> **Perché conta.** Se la modifica rompe il servizio, la copia ti fa tornare indietro in un minuto. Senza, devi ricostruire il file a memoria mentre il servizio è fermo.

**Compito.** `./salva-conf.sh FILE CARTELLA` copia `FILE` in `CARTELLA/<nome del file>.AAAAMMGG`, con la data di oggi.

- La cartella si crea se manca, anche con più livelli.
- Nomi con spazi devono funzionare.
- Se il file non esiste, lo script esce con un codice diverso da 0. Ti basta ciò che già fanno i comandi: `if` arriva nella prossima lezione.

**Verifica.** `../../verifica.sh 01 3`

> [!question]- Indizio 1
> Prova: `./salva-conf.sh "dati/conf di prova.ini" "dati/le copie"`. Quanti argomenti riceve ogni comando dentro lo script? Come lo controlli?

> [!question]- Indizio 2
> Con quale codice esce uno script che non chiama `exit`? Cosa succederebbe se dopo la copia aggiungessi un `echo "fatto"`?

> [!question]- Indizio 3
> Quali opzioni di `date` conosci per scegliere il formato? Cosa dice `man date` sui segnaposto?

**Dopo.** Lancia lo script due volte lo stesso giorno. Cosa succede alla prima copia? È accettabile, per una copia di sicurezza?

---

## Problema 4 — `conta-righe.sh`

**Situazione.** Un collega ti lascia uno script che «funzionava». Lo trovi già in `palestra/l01/conta-righe.sh`. Deve stampare:

```text
dati/nome con spazi.log: 12 righe
```

> [!info] Il contesto
> **Lo scenario.** Chi lavora in un gruppo eredita script scritti da altri: un collega cambia ufficio, lascia una cartella di strumenti e la frase «funzionava». Tocca a te farli ripartire.
> - **Log** (dal *logbook*, il giornale di bordo delle navi): un file in cui un programma annota gli eventi, una riga per evento.
> - **Riparare**, in gergo **fare debug** (*de-bug*, «togliere gli insetti»): trovare e correggere gli errori. Il termine *bug* era in uso già nell'Ottocento; resta famosa la falena trovata nel 1947 dentro il calcolatore Harvard Mark II.
>
> **Perché conta.** Correggere a caso cambia più cose di quelle rotte. Capire ogni errore prima di toccarlo evita di aggiungerne di nuovi.

**Compito.** Ripara lo script. Prima di correggere un errore, prevedi a voce cosa succederà e controlla con `bash -x`, poi passa al successivo. Gli errori sono più d'uno, e uno non è dentro il testo.

**Verifica.** `../../verifica.sh 01 4`

> [!question]- Indizio 1
> Leggi il primo messaggio d'errore parola per parola: cosa ha creduto di dover eseguire la shell?

> [!question]- Indizio 2
> Se assegni a una variabile il nome di un comando, la shell esegue il comando? Cosa stai mettendo in `righe`?

> [!question]- Indizio 3
> Il messaggio finale stampa letteralmente i nomi delle variabili. Quali caratteri decidono se `$` viene interpretato?

**Dopo.** Cosa fa esattamente `bash -x`? E `shellcheck conta-righe.sh`, sullo script ancora rotto? Quanti di questi errori avrebbe trovato al posto tuo?

---

## Diario

Domande numerate, risposte e correzioni di questa lezione.

### Problema 0 — Previsioni (27/11 – 07/12/2026)

> **D1.** `echo ciao      mondo`: cosa stampa? / **R.** `ciao mondo` ✅ — è bash a dividere in parole, `echo` riceve due argomenti.

> **D2.** Chi toglie le virgolette in `echo "ciao      mondo"`? / **R.** «echo» ❌ → con `echo \"ciao      mondo\"` ho visto che è bash (*quote removal*) ✅.

> **D3.** `echo 'ciao $HOME' "ciao $HOME"` / **R.** singole letterali, doppie espandono ✅ (valore di `HOME` previsto `/dnasso` 🟨: è il percorso assoluto `/home/dnasso`).

> **D4.** `echo "ciao $nomeX"` / **R.** previsto con due spazi ❌ → `[ciao ]`: variabile non impostata = stringa vuota ✅. Dove finisce il nome: «allo spazio» 🟨 → `man bash`, DEFINITIONS, *name* ✅.

> **D5.** `nome = mario` / **R.** «non fa niente» ❌ → dal messaggio `nome: comando non trovato` ho ricostruito: `nome` comando, `=` e `mario` argomenti ✅.

> **D6.** `x=5 echo "[$x]"` / **R.** previsto errore ❌ → `[]`: `$x` lo espande la shell prima, dove `x` non c'è ✅; `x=5 printenv x` → `5`.

> **D7.** `x=5; echo "[$x]"` poi `printenv x` / **R.** `[5]` ✅, poi niente ✅ (variabile di shell, non d'ambiente). Cercando il builtin: `apropos` ❌, `help -d '*' | grep var` ✅ → `export`.

> **D8.** `ls /nessuno; echo $?` / **R.** `2` ✅ (verificato in `man ls`, *Exit status*). `true`/`false` → `0 1` ✅; `$?` va salvato subito.

> **D9.** `echo $0 $$ $#` / **R.** significati di `$$` e `$#` scambiati ❌ → corretti da solo guardando lo `0` ✅.

> **D10.** `type echo cd ls` / **R.** «tutti builtin» ❌ → `ls` è un alias. `/usr/bin/cd /tmp; pwd` → resto dov'ero ✅: il figlio cambia la sua cartella e termina.

> **D11.** `cat /etc/hostname | wc -c` / **R.** `1` ✅: il file contiene solo `\n`.

> **D12.** `echo uno; echo due > /dev/null; echo tre` / **R.** `uno`, `tre` ✅. `ls -l /dev/null`: previsto `b` e dimensione 0 ❌ → `c`, `1, 3` (dispositivo a caratteri).

> **D13.** `date +%Y` / **R.** «solo l'anno» ✅. `echo "$(date +%Y)"`: «prima risolve date» ✅, «poi espande la variabile 2026» ❌ → «ha messo l'output di date al suo posto» ✅.

> **D14.** Riga 14 intera / **R.** `2026 date +%Y` ❌ → `2026 e 2026`: confondevo il backtick con l'apice singolo; mi era sfuggita anche la `e`. `echo '$(date +%Y)'` → letterale ✅.

**Dopo.**

> **D15.** Perché `nome = mario` dà errore? / **R.** «la prende come comando: `nome` comando, `=` e `mario` argomenti» ✅.

> **D16.** Cosa contiene `x` dopo `x=5`? / **R.** «il carattere 5, cioè in ASCII» ✅ → `echo -n "$x" | od -t u1` → `53`. `echo $x+$y` → «5+3, sono caratteri» ✅; il `+` chiude il nome ma non divide le parole 🟨.

> **D17.** Builtin contro programma su disco? / **R.** «il builtin dal padre, il programma dal figlio» 🟨 → il builtin gira *nel* processo della shell; per il programma `fork()` + `execve()`. «Si può ovviare con le variabili esportate» ❌ → esperimento `bash`, `echo $$`, `exec ps -o pid,comm`: `ps` ha lo stesso PID della bash → «ha sostituito bash con ps, perché abbiamo chiamato execve» ✅.

Errori di metodo: tre sessioni di `script` annidate sullo stesso log (07/12); una verifica lanciata senza prima la previsione.

### Problema 1 — `scheda.sh` (07/12/2026)

> **D18.** Come ottieni a mano i sei dati? / **R.** utente `whoami`, RAM con `free`, disco con `df` ✅; host, kernel, core «non so».

> **D19.** Come trovi un comando per il nome della macchina? / **R.** `apropos hostname` → `hostname` ✅ (le sezioni del manuale aiutano a scegliere).

> **D20.** `uname -sr` o `-r`? / **R.** «-r è la versione, -s stampa solo Linux» ✅ (attenzione: `-v` non è la versione).

> **D21.** I core: `apropos cpu core | grep cpu` → `lscpu`, «CPU(s) 1 = un processore, non i core» 🟨 → «dimmi tu» → CPU logiche = socket × core × thread. Verifica 2 × 12 × 2 = 48 ✅; `On-line CPU(s) list` numera da 0 ❌ → spiegato. Poi `apropos` con altre parole → `nproc` ✅.

> **D22.** `free -m`: quante righe, dove sta il numero? / **R.** «due righe, total seconda colonna» 🟨: le righe sono tre (intestazione); il campo è il secondo della riga `Mem:` ✅. Domanda mia: «perché /1024?» → prefissi binari.

> **D23.** `free -m | grep mem | awk '{ print $2 }'` non stampa niente → ridotto al secondo pezzo → `grep Mem` ✅, poi `grep -i` ✅.

> **D24.** Spazio libero su `/`: `df --output` ✅, `FIELD_LIST` non trovato in `less` (cercavo in avanti stando sotto) → `/comma-separated` dall'inizio. `… | tail -n 1` previsto «13G» ❌ → con `od -c` visti gli spazi in testa → `xargs` ✅; poi `awk 'NR == 2 { print $5 }'` → `24%` → corretto in `$4` ✅.

> **D25.** `scheda.sh` col correttore: non eseguibile → `chmod +x` ✅; campi vuoti → `./scheda.sh` stampava tutto su una riga: mancavano spazio dopo `:`, a capo, `:` sull'ultima voce (trovati da me). Previsto «passa» ❌ → spazio in coda: ipotesi «lo spazio dopo le variabili» ✅ confermata con `od -c`. 7/7 ✅.

**Dopo.**

> **D26.** Chi legge `#!`? / **R.** «il kernel, per capire che shell usare» ✅ (qualsiasi interprete; percorso assoluto; `env` per trovare bash).

> **D27.** `./scheda.sh` contro `bash scheda.sh` / **R.** senza `x` funziona solo il secondo ✅; catena prevista «env → bash» e «bash → env → bash» ❌ → esperimento `ps -o pid,ppid,args` su `/tmp/p.sh`: output uguali, nessun `env` → «env fa execve e diventa bash, stesso PID» ✅.

> **D28.** Perché `./`? / **R.** «comando non trovato, perché cerca solo nel PATH» ✅.

Errori di metodo: previsioni saltate (`chmod`, `od`), correttore lanciato più volte prima di guardare l'output dello script.

### Problema 2 — `argomenti.sh` (07/12/2026)

> **D29.** Da dove arriva l'informazione di ogni riga? / **R.** «dai parametri posizionali» 🟨: giusto per le righe 1–3; il numero è `$#`, che è un **parametro speciale** (conta i posizionali, non è uno di loro) ✅ dopo la domanda «in quale `$N` c'è scritto 4?».

> **D30.** Da `palestra/`, cosa stampa `echo "$0"` lanciando `l01/argomenti.sh uno`? / **R.** «l01/argomenti.sh, il percorso con cui l'ho lanciato; uso `/` come separatore e prendo l'ultimo campo» ✅.

> **D31.** `awk -F"/" '{ $NF }'` da solo al prompt: cosa succede? / **R.** «resta in attesa perché legge dallo standard input, la tastiera» ✅ → nello script `$0` non arrivava ad `awk`: corretto con una pipe.

> **D32.** Nome vuoto (`script: `) con l'input ormai giusto → confronto con `awk 'NR == 2 { print $4 }'` di D24 → trovato da me cosa mancava fra le graffe ✅. Correttore 2/2 ✅.

**Dopo.**

> **D33.** `"x$@y"` con `a "b c" d` / **R.** `"xa" "b c" "dy"` ✅ (testo attaccato solo alla prima e all'ultima parola).

> **D34.** `printf '[%s]\n' "$*"` e `"$@"` con `uno "due tre" quattro` / **R.** «uguali con IFS standard, tre righe» ❌ → output vero: `"$*"` una riga sola `[uno due tre quattro]` → «con @ stringhe separate, con * la stessa stringa» ✅ (09/12).

> **D35.** `printf '[%s]\n' $*` senza virgolette / **R.** «il word splitting li separa: uno, due, tre, quattro» ✅ (`due tre` si spezza).

> **D36.** `printf '[%s]\n' $@` senza virgolette / **R.** «tre righe, `due tre` resta insieme» ❌ → output vero: quattro righe → «senza virgolette funzionano uguali» ✅: la differenza la fanno le virgolette (09/12).

Errori di metodo: sessione di `script` chiusa senza accorgersene (log fermo per due ore); script scritto e lanciato prima della previsione.

### Problema 3 — `salva-conf.sh` (09/12/2026)

> **D37.** Scomposizione / **R.** «`cp` ricorsivo per creare le cartelle, `date` in una variabile, virgolette per gli spazi, il codice d'uscita lo dà `cp`» 🟨.

> **D38.** `cp -r` verso `/tmp/prova-cp/dicembre/…` che non esiste / **R.** «crea le cartelle, codice 0» ❌ → provato → «serve a copiare le cartelle ricorsivamente, non a crearle» ✅ (la ricorsione agisce sulla sorgente).

> **D39.** Script scritto e mandato al correttore senza le prove a mano: 2/4 (copia non nel posto giusto). Previsione chiesta sul nome creato → lanciato → errore `basename: operando "prova.ini" in più`.

> **D40.** Quanti argomenti riceve `basename $1`? → corretto da me con le virgolette (collegato al word splitting di D35–D36) ✅; `ls` mostra anche il file `{nome}.{data}` creato dal primo tentativo → aggiunto il `$` mancante ✅. Correttore 4/4 ✅.

**Dopo.**

> **D41.** Secondo lancio lo stesso giorno / **R.** «la sovrascrive, ci trovo 9090» ✅.

> **D42.** Domanda mia: funzionerebbe `"$2/$nome.$data"`? / **R.** «sì, `/` `.` e `"` chiudono il nome; i caratteri dopo li scrivo io» ✅.

> **D43.** `"$2/$nome_$data"` / **R.** «errore, un nome non può iniziare con `_`» ❌ → prova al prompt: `[/tmp/le copie/20261209]` e `_prova=ciao` funziona → bash legge `nome_`, non impostata, vuota, nessun errore.

> **D44.** Due lanci nello stesso giorno: accettabile? / **R.** «resta il file vecchio ma sovrascritto → serve un nome nuovo» ✅ → «ora e minuti, con `date`» ✅ (mancano i secondi per due lanci nello stesso minuto).

> **D45.** Difetto non visto dalle prove: file mancante con cartella nuova / **R.** «le cartelle vengono create» ✅, «`$?` = 2» ❌ → 1: ogni comando ha i suoi codici (`cp` usa solo 1, `ls` distingue 1 e 2).

> **D46.** Correggere il difetto subito. Collegamento «lancia il successivo solo se il precedente riesce» / **R.** «`||`» ❌ → prove al prompt falsate da una `\` a fine riga (prompt `>`) e da un `\n` scritto fuori dalle virgolette (diventa la lettera `n`) → letta la sezione *Lists* → «`&&`» ✅; previsione `A` e `D` sulle quattro prove con `;` ✅.

> **D47.** Quale test? / **R.** «`[[ $1 ]]`» → previsto 0 su un file che non esiste ✅ ma «quindi `[[ $nome ]]`» ❌: guarda il testo, non il disco → `CONDITIONAL EXPRESSIONS` → «`[[ -f $1 ]]`» ✅. Correzione mia: `mkdir` solo dopo il test; previsto `$?` 1 e nessuna cartella ✅; correttore 4/4 ✅.

Errori di metodo: correttore lanciato prima delle prove a mano; prove al prompt falsate da `\` e `\n` (rileggere la riga prima di Invio); `ls -d "tmp/vuota"` senza la `/` iniziale.

### Problema 4 — `conta-righe.sh` (09/12/2026)

> **D48.** Cosa succede con `./conta-righe.sh "dati/nome con spazi.log"`? / **R.** «non parte perché manca `+x`» ✅ (l'errore fuori dal testo).

> **D49.** `file = $1` / **R.** «prende 3 variabili» 🟨 → `bash -x`: `+ file = dati/nome con spazi.log` → «prende `file` come comando, togliere gli spazi intorno all'`=`» ✅. Sorpresa: `file` esiste (`/usr/bin/file`), quindi nessun «comando non trovato» ma quattro «cannot open».

> **D50.** `file=$1` senza virgolette, con spazi in `$1` / **R.** «solo `dati/nome`, il resto diventa comando» ❌ → `bash -x`: «lo prende tutto» → nelle assegnazioni non c'è word splitting.

> **D51.** `righe=wc -l` / **R.** «il comando è `-l`, `righe=wc` diventa variabile d'ambiente» ✅; `redirezione ambigua` / **R.** «tre parole, non sa quale file aprire» ✅.

> **D52.** Output previsto: «nome con spazi.log: 12 righe» 🟨 (`wc -l` da stdin stampa solo il numero ✅; manca `dati/`, che sta in `$file`). Prove mie al prompt su `wc -l < "file inesistente"`. Correttore 2/2 ✅.

**Dopo.**

> **D53.** Perché `++` davanti a `wc -l`? / **R.** «due espansioni» ❌ → «indica su quale processo sta lavorando, il figlio» ✅ (livelli di annidamento, primo carattere di `PS4` ripetuto).

> **D54.** `bash -x -c 'x=$(echo $(echo ciao))'` / **R.** «non riesco a prevedere» → spiegato: prima `+++`, poi `++`, poi `+` (ogni livello aspetta quello interno). Esercizio `y=$(echo a)$(echo b)`: «due `++` e un `+`» ✅; ordine «prima `b`, da destra» ❌ → lanciato: `a` poi `b`, `y=ab` → «da sinistra verso destra» ✅.

> **D55.** Quali errori trova `shellcheck`? / **R.** «tutti tranne il `+x`» ✅ (legge solo il testo; il permesso sta nell'inode). Non lanciato: confermato sull'output di `shellcheck` (SC2283, SC2037, SC2086, SC2016).


---

↑ [[00-percorso|Il percorso]] · → [[13-espansioni|Lezione 13]]
