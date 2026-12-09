# Resoconto – 2026-12-07 – Lab di scripting: lezione 01, domande «Dopo»

## Di cosa abbiamo parlato

1. Ripresa dal ripasso sulle variabili salvato in [2026-12-03-lab-scripting-01](2026-12-03-lab-scripting-01.md).
2. «Dopo», D2 – cosa contiene `x` dopo `x=5`: «il carattere 5, cioè in ASCII» ✅ (byte 53). Verifica `x=5; echo -n "$x" | od -t u1` lanciata senza previsione → `53`, offset finale `0000001`; «un byte solo per via di -n, sennò 2» ✅.
3. D2, seconda parte: previsione `echo $x+$y` → «5+3, sono caratteri, non fa la somma» ✅. Dubbio: «il + interrompe e separa le espansioni?» → chiude il nome della variabile, ma non separa le parole: `echo` riceve un solo argomento `5+3`.
4. D3, builtin contro programma su disco. Rispiegato su richiesta perché `cd` deve essere builtin (cartella di lavoro per processo, `chdir()`). Risposta: «builtin dal padre, programma dal figlio» 🟨 (il builtin gira nel processo della shell), «si può ovviare… con le variabili esportate» ❌. Esperimento `bash`, `echo $$` → 2445, `exec ps -o pid,comm` → `2395 bash`, `2445 ps`, poi `echo $$` → 2395. Previsioni: «ps avrà lo stesso PID» ✅, «resta la riga bash 2445» ❌. Conclusione: «ha sostituito bash con ps, perché abbiamo chiamato execve» ✅. **Problema 0 concluso.**
5. Scoperte tre sessioni di `script` annidate sullo stesso log (testo triplicato): chiuderne due con `exit`. Domanda dell'utente: come vedere le sessioni di `script` aperte → indizio su `man ps`, EXAMPLES. L'utente: `ps -ejH | grep script` → niente, perché con un `exit` di troppo aveva chiuso tutte le sessioni. Rilanciato `script` una volta; previsione «una sola riga» ✅ (con `-ejH` la colonna CMD mostra solo il nome, quindi `grep script` non trova sé stesso; con `ps -ef` sì).
6. Problema 1, `scheda.sh`: scomposizione proposta dall'utente: host «non so», kernel «non so», utente `whoami`, core «non so», RAM `free` prendendo il campo, disco `df` prendendo il campo.
7. Host: `apropos hostname` → `hostname` ✅ (sezioni del manuale 1–8). Kernel: `uname -r` ✅ (`-s` = solo `Linux`; trappola `-v`). Core: `apropos cpu core | grep cpu` → `lscpu`; dubbio «CPU(s) 1 = un processore, non i core» → CPU logiche = socket × core × thread (livello 3 su «dimmi tu»); esercizio 2 × 12 × 2 = 48 ✅, `On-line CPU(s) list` = numeri da 0 (0-47) dopo spiegazione. Poi `nproc` ✅ (*number of processing units*).
8. RAM: `free -m` (`--mebi`) ✅; previsione «due righe, total seconda colonna» → tre righe con l'intestazione, `total` = secondo campo della riga `Mem:` ✅ = 1688. Domanda dell'utente: «perché /1024 e non /1000?» → prefissi binari IEC (Ki, Mi) contro decimali SI.
9. Estrazione: `free -m | grep mem | awk '{ print $2 }'` → niente; problema ridotto al secondo pezzo → l'utente ha corretto in `grep Mem` → `1688` ✅.
10. Disco: `df -h --output=avail / | tail -n 1` → previsto «13G», con `od -c` visti gli spazi in testa → `| xargs` ✅; poi `df -h / | awk 'NR == 2 { print $4 }'` (prima `$5` → `24%`, corretto da solo) ✅. Mostrata la tabella dei comandi trovati.
11. `scheda.sh`: `echo` o `printf`? → spiegate le differenze. Correttore: (a) non eseguibile → `chmod +x` ✅; (b) campi vuoti → `./scheda.sh` stampava tutto su una riga: mancavano spazio dopo i due punti, a capo, e i due punti sull'ultima voce (trovati dall'utente); (c) previsione «passa» ❌ → valori con spazio in coda; ipotesi dell'utente «lo spazio dopo le variabili» ✅ confermata con `od -c` (`"%s \n"`). Poi **7/7** ✅.
12. «Dopo» del problema 1: D1 shebang letto dal kernel ✅; D2 `./` contro `bash`: senza `x` funziona solo `bash` ✅, catena env/bash ❌ → esperimento `ps -o pid,ppid,args` → «env fa execve e diventa bash» ✅; D3 `./` perché bash cerca solo in `PATH` ✅. **Problema 1 concluso.**
13. Su richiesta: presa dal repo di DMGiulioRomano la sezione «Ripasso» del `CLAUDE.md`, aggiunta come «Ripasso a intervalli» (percorsi in `docs/ripasso/`). Poi, su conferma, portato anche il metodo e creati registro e diario del mese.
14. Registro del ripasso esteso a tutte le sessioni dal 16/11 (46 argomenti) e diviso in aree Linux e Scripting, con ripassi a richiesta per area e generale.
- **Problema 2 `argomenti.sh` risolto (2/2).** Scomposizione: righe 1–3 dai parametri posizionali, il conteggio da `$#` (parametro speciale), il nome da `$0` (contiene il percorso come scritto). Ultimo campo con `awk -F"/"`: prima `awk` senza input (aspettava il terminale), poi `{ $NF }` senza `print`.
- **09/12 – «Dopo» del problema 2.** Il passo del manuale su `"$@"` dentro una parola e senza parametri; `"$*"` contro `"$@"` provati con `set --` e `printf '[%s]\n'`; senza virgolette sono uguali (word splitting). Teoria nel [capitolo 09](../libro/09-scripting-bash.md) (§1 passo 3, §5), glossario: IFS, set, word splitting, `$*` e `$@`. Ammesso un errore mio: avevo rimandato al §1 per il word splitting, che lì non c'era; aggiunto.
- **09/12 – Problema 3 `salva-conf.sh` risolto (4/4).** `cp -r` non crea la destinazione → `mkdir -p`; nome con `basename` (prima senza virgolette: «operando in più») e `{nome}` senza `$`. «Dopo»: due lanci nello stesso giorno sovrascrivono la copia (`O_TRUNC`) → ora, minuti e secondi. Variante `$nome_$data` (`_` valido nei nomi). Difetto non visto dal correttore: cartelle create anche con file mancante → corretto con `[[ -f … ]] &&` dopo aver scoperto `&&`/`||` (prove falsate da `\` a fine riga e `\n`) e la differenza fra `[[ stringa ]]` e `-f`. Teoria nel capitolo 09 (§2, §3.2, nuovi §10 e §11) e nel glossario.
- **09/12 – Problema 4 `conta-righe.sh` riparato (2/2): lezione 01 finita.** Permesso `x` (l'errore fuori dal testo); `file = $1` lancia `/usr/bin/file`; nessun word splitting nel valore di un'assegnazione; `righe=wc -l` assegna nell'ambiente di `-l`; redirezione ambigua. «Dopo»: livelli `+`/`++`/`+++` di `bash -x`, sostituzioni annidate e affiancate; `shellcheck` trova tutto tranne il permesso. Su richiesta tolta la «Sintesi» di fine lezione da `CLAUDE.md` e da tutte le lezioni.

## Concetti spiegati

- In shell non ci sono tipi: ogni valore è una sequenza di byte (testo). `5` è il byte 53. Un valore diventa numero solo se un comando o un costrutto lo interpreta così; `05` e `5` sono stringhe diverse.
- Builtin: codice dentro bash, eseguito nel processo della shell. Programma su disco: `fork()` (figlio copia) + `execve()` (sostituzione del programma), il padre aspetta e raccoglie `$?`. `exec` = `execve()` senza `fork()`: stesso PID, la shell sparisce; alla fine si torna al padre.
- Fine del nome di variabile (primo carattere non valido) ≠ divisione in parole (solo metacaratteri come spazio, tab, a capo, `|`, `;`…).

## Decisioni prese

- Attivato il ripasso a intervalli (quotidiano, settimanale, mensile) con registro degli argomenti, diviso in aree Linux e Scripting.
- Domani (08/12): quotidiano, poi ripasso generale di recupero sugli argomenti scaduti.
- Il «ripasso di fine giornata» è sostituito dal quotidiano del giorno dopo: a fine giornata solo il resoconto.
- Il lab di scripting è nato da un'idea dell'utente, sviluppata insieme a Giulio Romano De Mattia. Su richiesta, nessun riferimento all'origine nei README e nel `CLAUDE.md`: è superfluo.
- Regola sui nomi: le cartelle dentro `studio/lezioni/` e `studio/lab/` cominciano con la minuscola, le parole successive possono avere la maiuscola (`adminLinux`). `AdminLinux` rinominato in `adminLinux`.
- Stile dei README: completi ma concisi e puliti, senza emoji né cruscotti; `studio/README.md` riscritto breve.
- Piano di studio: su richiesta esplicita le spunte le ho messe io (eccezione alla regola del `CLAUDE.md`).
- AdminLinux spostato: lezioni in `studio/lezioni/adminLinux/`, kit in `studio/lab/adminLinux/`.
- Le domande aperte restano nei resoconti, non nel registro; il lab AdminLinux andrà nell'area Linux.

## File creati o modificati

| File | Motivo |
|---|---|
| `docs/resoconti-chat/2026-12-07-lab-scripting-01.md` | Questo resoconto |
| `docs/README.md` | Aggiunti questo resoconto e la cartella `ripasso/` |
| `studio/AdminLinux/` → `studio/lezioni/adminLinux/` e `studio/lab/adminLinux/` | Lab divisi come quelli di scripting (lezioni con le lezioni, kit con i kit); aggiornati `.gitignore`, `CLAUDE.md`, `studio/README.md`, `docs/README.md`, `00-percorso.md` |
| `docs/libro/09-scripting-bash.md` | Nuovo capitolo con la teoria della lezione 01 del lab (prima finita solo nel glossario) |
| `docs/libro/README.md` | Capitolo 09 🟨 |
| `studio/README.md` | Riscritto: due lab, com'è fatto un kit, uso con `script` e `sudo`, regole, origine separata (scripting da Giulio, AdminLinux scritto con Claude) |
| `docs/README.md`, `docs/libro/README.md`, `00-percorso.md` dei due lab | Descrizioni aggiornate; corretto il rimando a una sezione «Modalità problema» che nel nostro `CLAUDE.md` non esiste |
| `README.md`, `studio/README.md`, `docs/libro/README.md` | Su richiesta («per la dopamina»): cruscotto con barre e traguardi; poi, visto il confronto prima/dopo in immagine, il README principale è tornato alla versione del 03/12 tenendo solo la nuova «Struttura del repository»; tolti anche i blocchi di avanzamento da `studio/README.md` e `docs/libro/README.md` |
| `PIANO_STUDIO.md` | Su richiesta: allineato ai resoconti (spunte `[x]`/`[~]` con note), «siamo qui» alla settimana 9, registro del ripasso al posto di `diario-errori.md`, sezione «Lab, esercitazioni e materiale nostro», report 6 e 7 |
| `CLAUDE.md` | Nuova sezione «Ripasso a intervalli» con aree; «Ripasso di fine giornata» diventa «Fine giornata» (solo resoconto) |
| `docs/ripasso/README.md` | Metodo del ripasso, adattato da DMGiulioRomano; aree e ripassi a richiesta |
| `docs/ripasso/argomenti.md` | Registro diviso in aree Linux/Scripting, 46 argomenti dagli errori dal 16/11 al 07/12 |
| `docs/ripasso/2026-12.md` | Diario del ripasso di dicembre |
| `studio/lezioni/scripting/01-primo-script.md` | Problemi 0 e 1 ✅, problema 2 ⏳, Diario dei problemi 0 e 1; link al capitolo 09 e al capitolo 03 §7 al posto di `[[orientarsi-documentarsi]]` |
| `studio/lezioni/scripting/00-percorso.md` | Lezione 01 ⏳ |
| `docs/libro/glossario.md`, PDF | Aggiunti execve(), fork(), ps e 21 termini del problema 1; exec completato |

## Cose che devo fare io

- [x] Chiudere due delle tre sessioni di `script` annidate (`exit` due volte)
- [x] Problema 2: `argomenti.sh` (e anche 3 e 4: lezione 01 finita il 09/12)
- [ ] Ciclo git: commit e push delle modifiche del 07–09/12, poi `git pull` sulla VM
- [ ] Sulla VM, se è rimasta: `mv conta-righe-riparato.sh conta-righe.sh` (in `palestra/l01`); cancellare `/tmp/le copie` e `/tmp/prova-cp`
- [ ] Prossima volta: ripasso quotidiano e di recupero, poi lezione **13** «Espansioni e virgolette» (seconda nell'ordine del percorso, non la 02)

## Domande aperte / da riprendere

- Perché `echo a0 | od` stampa `030141 000012`.
- Hard link tra file system diversi (esperimento sulla VM `rocky`).
- VM Debian da finire; esercizio MBR con 5 partizioni; `lsblk` e partizione estesa.
