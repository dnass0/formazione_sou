# Resoconto – 2026-12-03 – Lab di scripting: lezione 01, riga 14

## Di cosa abbiamo parlato

1. Ripresa della lezione 01, problema 0, riga 14: `echo "$(date +%Y)" e `` `date +%Y` ``. Registrazione `script` riattivata sulla VM.
2. `date` senza argomenti → `gio 3 dic 2026, 17:28:42, CET` (formato predefinito).
3. Previsione `date +%Y`: «stampa solo l'anno» ✅ (`man date`, FORMAT: `+` introduce il formato, `%Y` = anno). Output `2026`.
4. Previsione `echo "$(date +%Y)"`: «prima risolve date» ✅, «poi espande la variabile 2026 se esiste, altrimenti errore» ❌. Output `2026` → domanda «da dove viene, se la variabile 2026 non esiste?» → «ha messo l'output di date al suo posto» ✅.
5. Riga 14 intera, previsione `2026 date +%Y` ❌ → output `2026 e 2026`. L'utente: «ha fatto espansione anche se era tra gli apici» → confusione tra apice singolo `'` e backtick `` ` ``. Mancava anche la `e` nella previsione (parola letterale, terzo argomento di `echo`).
6. Verifica: `echo '$(date +%Y)'` → previsto `$(date +%Y)`, «gli apici bloccano l'espansione» ✅. **Righe del problema 0 concluse.**
7. «Dopo», D1 – perché `nome = mario` dà errore: «lo prende come comando: `nome` comando, `=` e `mario` argomenti» ✅ (completato: l'assegnazione richiede la forma `NOME=valore` tutta attaccata).
8. Su richiesta, ripasso veloce senza domande di quanto visto sulle variabili (vedi sotto). Poi routine git.

## Concetti spiegati

- Sostituzione di comando `$( … )`: bash esegue il comando in una subshell, cattura il suo standard output, toglie gli a capo finali e mette il testo al posto di `$( … )`; solo dopo lancia `echo`, che riceve `2026` come argomento.
- Backtick `` `…` `` = forma antica (Bourne shell) della sostituzione di comando; `$( … )` (Korn shell, POSIX) è preferita: leggibile e annidabile. L'apice singolo `'` invece blocca ogni espansione.

### Ripasso sulle variabili (da riprendere domani da qui)

**Assegnare**
- `nome=mario` è un'assegnazione solo se è una parola unica, senza spazi intorno all'`=`. Con gli spazi, `nome = mario` diventa il comando `nome` con gli argomenti `=` e `mario`, da cui `comando non trovato`.
- Un nome valido (`man bash`, DEFINITIONS, *name*) contiene lettere, cifre e `_`, e non comincia con una cifra. `$1`, `$2`… sono i parametri posizionali; `$10` è `$1` seguito da `0`, per il decimo serve `${10}`.

**Leggere (espansione)**
- `$nome` viene sostituito da bash **prima** di lanciare il comando: il comando riceve già il valore.
- Il nome finisce al primo carattere che non può farne parte: `"[$nome.txt]"` → `[mario.txt]`, ma `$nomeX` cerca `nomeX`. Per attaccare testo: `${nome}X` → `marioX`.
- Una variabile che non esiste diventa una stringa vuota, senza errori: `"[ciao $nomeX]"` → `[ciao ]`.

**Virgolette**
- `'…'` blocca tutto: `'ciao $HOME'` resta così.
- `"…"` lascia attivo il `$`: `"ciao $HOME"` → `ciao /home/dnasso`. Spazi interni conservati, un solo argomento.
- Le virgolette le toglie bash (*quote removal*), non `echo`.

**Variabili di shell e d'ambiente**
- `x=5; echo "[$x]"` → `[5]`. `x` esiste solo nella shell corrente: `printenv x` (processo figlio) non la vede.
- `x=5 echo "[$x]"` → `[]`. L'assegnazione davanti al comando va solo nell'**ambiente** di quel comando, ma `$x` era già stato espanso dalla shell, dove `x` non c'era. Prova: `x=5 printenv x` → `5`.
- `export x` rende `x` variabile d'ambiente, visibile ai processi figli; l'attributo resta anche cambiando valore (`x=7; printenv x` → `7`). Trovato con `help -d '*' | grep var`. Togliere l'attributo: `export -n x`; cancellare: `unset x`.

**Variabili speciali**
- `$?` codice di uscita dell'ultimo comando (0 = successo; `ls /nessuno` → 2): salvarlo subito.
- `$0` nome del processo (`bash`), `$$` il suo PID, `$#` numero di argomenti posizionali (0 in shell interattiva).

**Oggi**
- `$( … )` e i backtick: il testo stampato dal comando (senza a capo finali) prende il posto dell'espressione. Il `$` non vuol dire sempre «variabile»: vuol dire «qui c'è qualcosa da espandere».

## Decisioni prese

- Domani si riparte dal ripasso qui sopra e poi dalla domanda 2 del «Dopo».

## File creati o modificati

| File | Motivo |
|---|---|
| `docs/resoconti-chat/2026-12-03-lab-scripting-01.md` | Questo resoconto |
| `docs/README.md` | Aggiunto questo resoconto |
| `docs/libro/glossario.md`, PDF | Aggiunti backtick, date, sostituzione di comando, stringa, subshell |

## Cose che devo fare io

- [ ] Domande «Dopo» del problema 0

## Domande aperte / da riprendere

**Dove siamo:** lezione 01, problema 0: righe concluse, «Dopo» D1 fatta. Prossima: **D2** – «Dopo `x=5`, cosa contiene davvero `x`, il numero cinque o qualcos'altro? Cosa cambia in pratica rispetto a un linguaggio che distingue numeri e testo?». Poi D3 (comando interno contro programma su disco, secondo `type`), poi Diario della lezione e problema 1 (`scheda.sh`).


- Perché `echo a0 | od` stampa `030141 000012`.
- Hard link tra file system diversi (esperimento sulla VM `rocky`).
- VM Debian da finire; esercizio MBR con 5 partizioni; `lsblk` e partizione estesa.
