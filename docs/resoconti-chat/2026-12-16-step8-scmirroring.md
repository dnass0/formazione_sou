# Resoconto – 2026-12-16 – Step 8: Script Coding Mirroring

## Di cosa abbiamo parlato
1. Il 15/12, dopo il ripasso: avvio dello Step 8. Repo `scmirroring` (pubblico su GitHub, cartella `~/Git/sourcesense/scmirroring`), 7 script dell'*Advanced Bash-Scripting Guide* copiati da Claude parola per parola, commit e push dal Mac, clone HTTPS sulla VM.
2. Script 1 (`01-cleanup.sh`): senza `x` non parte; `bash 01-cleanup.sh` da utente normale stampa l'errore della redirezione e comunque «Log files cleaned up.», con codice 0. La redirezione la fa la shell prima di avviare `cat`. Senza shebang, da Bash lo esegue una copia di Bash (`man bash`, *COMMAND EXECUTION*).
3. `spiegazioni/01.md`: scritto dall'utente; corretto da Claude solo con le risposte dell'utente, eccezione chiesta per il 15/12 («per oggi non voglio allenarmi con vim»). Poi torna la regola standard.
4. Script 2 (`02-am-i-root.sh`): previsione prima sbagliata (letta la parte dopo `exit 0`), poi giusta. `$UID` impostata da Bash all'avvio, in sola lettura (`man bash`, *Shell Variables*). `-eq` contro `=`; previsione su `007` e su `[ root -eq 0 ]` (errore *integer expression expected*, codice 2).

5. Script 3 (`03-positional-parameters.sh`): prima prova lanciata senza argomenti; poi giusta. `$10` contro `${10}` previsto giusto. `"…"$*""`: le virgolette si accoppiano da sinistra, `$*` resta fuori e gli spazi multipli si perdono (verificato con `set --`, `echo "$*"` e `echo $*`).
6. Script 4: righe vuote di `echo`/`echo -n`; `let` contro assegnamento testuale; `for` lascia l'ultimo valore.
7. Script 5: `$?`, 127 per comando non trovato (126 non eseguibile), `exit 113`.
8. Script 6: shebang `#!/bin/bash4` → «interprete errato», nessun ripiego sulla subshell; con `bash file` lo shebang è un commento. Array associativi, `${!array[*]}` = chiavi, ordine non garantito.
9. Script 7: background con `&`, durata 10 s; spiegati da zero segnali, `SIGUSR1`, `trap` (richiesta dell'utente); `kill` → trappola `exit` → `wait`; trappola su `EXIT` per Ctrl+C e `trap EXIT` per toglierla.
10. Glossario: aggiunta a ogni voce la riga «Manuale» verificata sulla VM (righe con `MANWIDTH=80`), 17 voci nuove; glossario inglese aggiornato; PDF rigenerati.
11. Nuove regole: spiegazioni dello Step 8 scritte da Claude con le risposte dell'utente, semplici; verificare sempre sulla VM le sezioni del manuale prima di indicarle (aggiunto al `CLAUDE.md`).

- `exit` termina la shell che esegue lo script: le righe dopo non vengono lette.
- `UID`: valore preso dal kernel (`getuid`) all'avvio di Bash, ereditato dal processo padre, sola lettura.
- `test`: `-eq` confronta interi, `=` stringhe; codici 0 vero, 1 falso, 2 errore.
- Git registra dei permessi solo il bit di esecuzione (`100644`/`100755`).

## Decisioni prese
- Le spiegazioni si scrivono sul Mac (dove il push funziona); la VM serve per lanciare gli script e si aggiorna con `git pull`.

## File creati o modificati
- `~/Git/sourcesense/scmirroring/` (repo separato): 7 script, `spiegazioni/01.md`.
- `docs/ripasso/argomenti.md`: argomenti su `test`/`-eq` e sulle virgolette accoppiate.
- `docs/libro/glossario.md` (+PDF), `docs/glossario/inglese-tecnico-man.md`: riga Manuale e voci nuove.
- `CLAUDE.md`: regola sulla verifica delle sezioni del manuale.

## Cose che devo fare io
- [ ] Sulla VM: sistemare la modifica in sospeso a `spiegazioni/01.md` prima di `git pull`
- [x] Spiegazioni 02–07 (scritte da Claude con le risposte dell'utente)
- [ ] Commit e push di `spiegazioni/07.md`
- [ ] Spuntare lo Step 8 in `PIANO_STUDIO.md`
- [ ] Ripasso quotidiano del 16/12

## Domande aperte / da riprendere
- Ripasso settimanale, mensile e recupero in sospeso.
- ~~Libro: parti su `find`, SSH/agente e permessi da scrivere.~~ Scritte il 16/12 (capitoli 05, 19 e §10 del 03).
