# Resoconto – 2026-11-27 – Lab di scripting: lezione 01

## Di cosa abbiamo parlato

1. Cambio di priorità deciso dall'utente: per ora solo il lab di scripting. Ripasso e studio teorico si riprendono quando lo dirà l'utente.
2. Lezione 01, Problema 0 (Previsioni), una riga alla volta.

## Concetti spiegati

- `echo ciao      mondo` → `ciao mondo` (previsione ✅). È bash a dividere la riga in parole (gli spazi sono metacaratteri e vengono scartati) e a passare a `echo` la lista degli argomenti (`argv`). `echo` stampa gli argomenti separati da un solo spazio.
- `echo "ciao      mondo"`: un solo argomento, spazi conservati ✅. Chi toglie le virgolette? Risposta iniziale «echo» ❌ → esperimento con `\"` (backslash): `echo \"ciao      mondo\"` stampa `"ciao mondo"` (previsione ✅) → è bash (*quote removal*); gli argomenti sono `"ciao` e `mondo"`.
- `echo 'ciao $HOME' "ciao $HOME"` → `ciao $HOME ciao /home/dnasso` ✅ (valore previsto `/dnasso`: `HOME` contiene il percorso assoluto). Singole = tutto letterale; doppie = `$` attivo (*parameter expansion*). Due argomenti ✅.
- `nome=mario; echo "ciao $nome"; echo "ciao $nomeX"; echo "ciao ${nome}X"` → righe 1 e 3 ✅; riga 2 prevista con due spazi ❌ → con `echo "[ciao $nomeX]"` → `[ciao ]` ✅: una variabile non impostata diventa stringa vuota, senza errori.
- Dove finisce un nome di variabile: «allo spazio» 🟨 → `echo "[$nome.txt]"` → `[mario.txt]` → letto `man bash`, DEFINITIONS, *name*: lettere, cifre, `_`, non inizia con una cifra ✅. Spiegati su domanda dell'utente *identifier* e il perché della cifra iniziale (parametri posizionali `$1`…, `$10` ≠ `${10}`; tradizione dei compilatori).
- `nome = mario`: previsto «non fa niente» ❌ → `bash: nome: comando non trovato` → l'utente ha ricostruito da solo dal messaggio: `nome` preso come comando, `=` e `mario` argomenti ✅. Assegnamento solo se una parola è `nome=valore`; ordine di ricerca dei comandi (alias, parole chiave, funzioni, builtin, `PATH`).
- `x=5 echo "[$x]"`: previsto errore ❌ → `[]`: `$x` è espanso prima, nella shell (dove `x` non c'è) ✅ dopo la domanda. Spiegato l'ambiente di un processo; esperimento `x=5 printenv x` → `5`, `printenv x` → niente ✅✅.
- `x=5; echo "[$x]"` → `[5]` ✅. Poi `printenv x` → niente ✅ (motivo «shell diversa» 🟨 → processo separato; variabili di shell e d'ambiente).
- Ricerca del builtin che esporta: `apropos "environment variable"` → `pam_env` ❌ (modulo PAM; apropos non vede i builtin) → `help` senza argomenti, troppo lungo → `help -d env` non trova (il modello si confronta col nome ✅ dedotto dall'utente) → `help -d '*' | grep 'var'` ✅ → con l'etimologia *ex-portare* trovato `export` ✅.
- `export x; printenv x` → `5`; `x=7; printenv x` → `7` ✅ (l'attributo resta). `export -n`, `unset`.
- `ls /nessuno; echo $?` → `2` ✅ (indovinato) → verificato in `man ls`, *Exit status*: 1 problemi minori, 2 problemi seri (argomento inaccessibile).
- `true; echo $?; false; echo $?` → `0 1` ✅ (prima risposta 0 0, poi corretta). `false; echo $?; echo $?` → `1 0` ✅: salvare subito `$?`.
- `echo $0 $$ $#` → `bash 2246 0`. Ipotesi iniziali scambiate ($$ = numero di posizionali, $# = ultimo) ❌ → con lo `0` corrette da solo ✅. Spiegati argv come array da 0, argv[0] convenzione (`-bash`), perché `echo $0` non dà `echo` (espansione prima, builtin). `bash -c 'echo "$0"'` / `… echo` → `bash` / `echo` ✅ (previsto senza capire il perché → spiegato). «$0 = come si chiama questo processo» ✅ con precisazione.
- Esperimento spontaneo `exec echo $0`: la shell è stata sostituita, `script` si è chiuso → spiegato `exec`; ripresa con `script -f -q -a`.
- `bash` / `echo $$` / `exit`: PID diverso (3736 contro 3667) ✅, perché è un nuovo processo.
- `type echo cd ls`: previsto «tutti builtin» → `ls` è un alias ❌. Domanda «perché cd deve essere builtin»: l'utente ha trovato `/usr/bin/cd` con `type -a` (mia frase imprecisa, corretta: esiste per POSIX ma non può cambiare la cartella del padre). Letto `/usr/bin/cd` (`builtin cd "$@"`) ✅; `/usr/bin/cd /tmp; pwd` → resta in `formazione_sou` ✅, motivo raffinato: il figlio arriva in `/tmp` e termina, `pwd` gira nel padre ✅.
- `cat /etc/hostname | wc -c` → `1` ✅: il file contiene solo `\n` (riconosciuto dall'utente). Nome predefinito `localhost.localdomain`.
- Formato di `od -c` (offset in ottale, max 16 byte per riga, ultima riga = dimensione). Dubbio dell'utente: «ogni riga è un byte?» e «wc -c non conta le righe?» → chiariti: `-c` byte, `-l` righe, `-w` parole; le coincidenze su `/etc/hostname` dipendono dal file di un solo byte `\n`.
- Log della sessione con `script -f -q ~/lab.log` sulla VM, letto da Claude via ssh (`127.0.0.1:2222`): niente più screenshot.

## Decisioni prese

- Concentrarsi sulla parte pratica (lab). Non nominare ripasso e teoria finché non lo chiede l'utente.
- Output del terminale della VM registrato con `script` e letto da Claude via ssh (solo lettura: i comandi li lancia l'utente).
- Glossario di tutti i termini incontrati, in Markdown e PDF, aggiornato a ogni sessione.

## File creati o modificati

| File | Motivo |
|---|---|
| `docs/resoconti-chat/2026-11-27-lab-scripting-01.md` | Questo resoconto |
| `docs/README.md` | Aggiunti questo resoconto e il glossario |
| `docs/libro/glossario.md`, `docs/libro/pdf/glossario.pdf` | Nuovo glossario dei termini, da aggiornare a ogni sessione |
| `docs/libro/pdf/genera-pdf.sh` | Genera anche il PDF del glossario |
| `docs/libro/README.md` | Link al glossario |

## Cose che devo fare io

- [ ] Esperimento in sospeso: `echo abcdefghijklmnopqrs > /tmp/prova; od -c /tmp/prova; wc -c /tmp/prova; wc -l /tmp/prova` (prevedere byte, righe, righe di `od`, ultimo offset in ottale)
- [ ] Problema 0 della lezione 01: righe rimaste `echo uno; echo due > /dev/null; echo tre` e `echo "$(date +%Y)" e \`date +%Y\``; poi le domande «Dopo»
- [ ] Sulla VM, a inizio sessione: `script -f -q -a ~/lab.log`

## Domande aperte / da riprendere

**Dove ci siamo fermati (27/11, sera):** lezione 01, problema 0. Fatte le righe 1–12 (fino a `cat /etc/hostname | wc -c`); in sospeso l'esperimento con `od` e `wc` su `/tmp/prova`, poi la riga 13 (`/dev/null`) e la 14 (sostituzione di comando).

Le domande in sospeso dei resoconti del 26/11 restano lì, da riprendere quando l'utente lo deciderà.
