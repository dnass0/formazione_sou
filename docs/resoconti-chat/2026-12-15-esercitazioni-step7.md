# Resoconto – 2026-12-15 – Esercitazioni Step 7: `15-soluzioni.pdf`

## Di cosa abbiamo parlato

1. Ripasso quotidiano rimandato a dopo il PDF.
2. Es. 9: risolto con `awk -F":"` su `/etc/passwd` ✅; `cut` senza `-d` stampa intere le righe senza tabulazione ✅.
3. Es. 10: `sort -t: -k4 -n /etc/passwd` ✅. L'utente mi ha ripreso perché gli avevo dato la tabella delle opzioni: d'ora in poi solo la consegna.
4. Es. 11: `find / *.log` ❌ (la shell espande `*.log`, `find` lo prende come punto di partenza, senza espressione stampa tutto); visto con `echo`. Poi `-iname` dopo il percorso ❌ (`paths must precede expression`), infine `find / -iname '*.log'` ✅. Errori `Permesso negato`: «manca la `x`» ◐ (servono `r` per elencare e `x` per entrare); nascosti con `2>/dev/null` ✅.
5. Es. 12: `.htm` come estensione (limite 8.3 del DOS); `-iname '*.htm[l]+'` ❌ (jolly confusi con le regex); `'*.htm*'` troppo largo, previsto ✅; `-o` con un solo test ❌ più volte, poi `find / -iname *.htm -o -iname *.html` ✅ (1515 file), apici aggiunti dopo la previsione sull'espansione ✅.
6. Es. 13: `-size -1Mb` ❌, `-size 1M` ❌ (previsto «solo grande», trova `piccolo`: arrotondamento per eccesso); `+1M` ✅; `b` = blocchi da 512 byte, `c` = byte ✅.
7. Es. 14: `-ls` (dimensione nel campo 7) ✅; `$NR` al posto di `$NF` ❌; `sort -g` crescente ❌, poi `sort -nr` ✅. `/proc/kcore`: «è un processo» ❌, poi FSTYPE `proc` ✅ (file system virtuale); spiegato `-xdev` su richiesta.
8. Es. 15: `rm -f "$(find …)"` → con `printf` previsto un solo argomento ✅; senza virgolette tre (word splitting) ✅; il file `log vecchio.trace` sopravvive (IFS); azioni `-delete`/`-exec rm` ✅; precedenza di `-a` su `-o`: `find . -name '*.trace' -delete -o -name '*.strace' -delete` ✅.
9. Es. 16: chiamate di sistema; prima tentativi a caso (`systemd`, `systeminit`) e `apropos` ❌; poi `grep -nRHi syscall /usr/include`, `read` = 0, `__NR_…`, file x32 contro `unistd_64.h` ✅. **Step 7 completo.**
11. `PIANO_STUDIO.md` diviso in Parte A (piano dell'Academy: Step 1–9 e DevOps Contest, Step 3, 4, 8, 9 e contest dai testi incollati dall'utente) e Parte B (piano personale; calendario per date e fasi, senza numeri di settimana). Aggiornate le voci rimaste indietro (laboratorio, report 7 e 8, argomenti già toccati a `[~]`).
12. Ripasso quotidiano: 6 ✅, 3 ◐, 2 ❌ (dettaglio nel [diario di dicembre](../ripasso/2026-12.md)).
10. Soluzioni dei due PDF raccolte in `esercizi/step7-pdf.md` su richiesta dell'utente.

## Concetti spiegati

- `find`: punti di partenza ed espressione, test e azioni, `-print` predefinita, `-name`/`-iname` con i jolly della shell, `-o` tra due espressioni complete, `-size` con unità e arrotondamento, `-ls`, `-xdev`.
- `awk`: `NR` contro `NF`. `sort -r`. `/proc` come file system virtuale. Ricerca nelle pagine `man` per parola singola (gli a capo spezzano le frasi).

## Decisioni prese

- Negli esercizi solo consegna, contesto e verifica: niente opzioni, passi o righe risolutive.

## File creati o modificati

- `esercizi/step7-pdf.md`: soluzioni dei due PDF (solo i comandi dell'utente).
- `docs/resoconti-chat/2026-12-15-esercitazioni-step7.md`: questo resoconto; aggiunto a `docs/README.md`.
- `docs/ripasso/2026-12.md`, `docs/ripasso/argomenti.md`.

## Cose che devo fare io

- [x] Es. 15 e 16: Step 7 completo
- [x] Spuntare in `PIANO_STUDIO.md` gli Step 6 e 7
- [x] Ripasso quotidiano


## Domande aperte / da riprendere

- Ripasso: settimanale, mensile e recupero in sospeso.
- Da scrivere nel libro: `find`, SSH e permessi.
