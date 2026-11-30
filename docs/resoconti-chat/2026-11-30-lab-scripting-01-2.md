# Resoconto – 2026-11-30 – Lab di scripting: lezione 01 (seguito)

## Di cosa abbiamo parlato

1. Ripresa dalla lezione 01, problema 0, con l'esperimento su `od` e `wc` in sospeso.
2. `~/lab.log` pesava 3 GB: il 27/11 alle 10:20 il file era stato aperto a schermo intero dentro la stessa sessione `script` che lo registrava. Il log ha registrato sé stesso in un ciclo (6739 sessioni annidate). L'utente ha scelto di svuotarlo subito.

## Concetti spiegati

- `rm ~/lab.log` con `script` attivo: «lo spazio resta occupato finché script tiene aperto il file» ✅; «i caratteri continuano ad andare nello stesso spazio» 🟨 → nello stesso inode, che però non ha più nomi: il log diventa illeggibile, e un nuovo `script -a` creerebbe un file nuovo ([Capitolo 04](../libro/04-file-system-inode-link.md)).
- Obiettivo: dimensione 0 con lo stesso inode. L'utente ha proposto `> ~/lab.log` e la verifica con `ls -i` prima e dopo ✅.
- Meccanismo: bash prepara le redirezioni prima del comando; `>` apre con `O_TRUNC`; senza comando apre, tronca, richiude. Con `-a` (append) `script` scrive alla fine attuale, quindi riparte dal byte 0.
- Previsione: dimensione nel secondo `ls -li` = 0 ✅. Risultato: inode 16926142 invariato, dimensione 0, `df` da 6,7G a 3,8G usati.

- Esperimento `/tmp/prova`: `wc -c` previsto 20 (19 + `\n`) ✅. `od -c` previsto su una riga con offset 0 e 20 ❌ → confrontando con l'output l'utente ha ritrovato la regola dei 16 byte per riga ✅; chiesto «perché 24?» → offset in ottale: `q` è in posizione 16 = `20` in ottale, quindi venti = `24` ✅.
- Domanda dell'utente: «si può mettere in decimale?». Cercando «decimal» in `man od` ha provato `-i` ❌ → l'output ha mostrato che `-i` cambia come vengono mostrati i byte (interi da 4 byte), non gli offset. Cercando «offsets» ha trovato `--address-radix`; con `=DECIMAL` l'errore `it must be one character from [doxn]` lo ha portato a `=d` ✅ (offset 0000016 e 0000020).
- `wc -l /tmp/prova` → 1 ✅ («sta tutto su una riga» 🟨 → `wc -l` conta i caratteri `\n`, *newline counts*; le due righe di `od` sono solo impaginazione). Verifica: `echo -n abc | wc -l` → 0 ✅ («una riga c'è, però wc conta solo \n»).
- Riga 13, `echo uno; echo due > /dev/null; echo tre` → `uno`, `tre` ✅. `cat /dev/null` → niente ✅ («buco nero» ✅, «file fittizio che gira in RAM» 🟨). Previsione su `ls -l /dev/null`: «non so» → confronto con `/dev/sda` e `/tmp/prova` → previsto `b` e dimensione 0 ❌ → l'utente ha osservato `c`, `1, 3`; «dimmi tu» → spiegati dispositivi a blocchi e a caratteri, major 1 = driver `mem` (`/proc/devices`), minor 3 = null; `write` scartato, `read` restituisce 0 (fine file); `devtmpfs` su `/dev` creato all'avvio (data 09:39); `man 4 null`.
- Esercizio di verifica: `head -c 5 /dev/zero | od -c` previsto «5 righe con \0» → `\0` ✅, righe ❌ → l'utente: «od non stampa le righe, su /dev/zero non ci sono a capo; 0000005 = 5 byte» ✅. Dubbio: «5 byte di valore 0, non capisco il concetto» → spiegati byte (0–255), bit, ASCII come convenzione, NUL ≠ cifra `0`, byte che vale 0 ≠ byte assente. `man ascii` (sez. 7), `od -t u1`: previsione `echo a0 | od -c -t u1` → 97 48 10 ✅. L'utente ha provato da solo anche `od` senza opzioni → `030141 000012` (formato predefinito: parole di 2 byte in ottale; rimandato).

## Decisioni prese

- Non aprire mai `~/lab.log` (con editor, `less`, `tail -f`…) dalla stessa sessione registrata.

## File creati o modificati

| File | Motivo |
|---|---|
| `docs/resoconti-chat/2026-11-30-lab-scripting-01-2.md` | Questo resoconto |
| `docs/README.md` | Aggiunto questo resoconto |
| `docs/libro/glossario.md`, PDF | df, file aperto, O_TRUNC; append aggiornato |

## Cose che devo fare io

- [ ] Problema 0, riga 14: prevedere `date +%Y` (con `man date`, FORMAT), poi la riga intera; poi le domande «Dopo»
- [ ] Sulla VM, a inizio sessione: `script -f -q -a ~/lab.log` (e mai aprire il log dalla stessa sessione)

## Domande aperte / da riprendere

**Dove siamo:** lezione 01, problema 0: esperimento `od`/`wc` concluso; riga 13 fatta; esercizio su `/dev/zero` e ASCII fatto; riga 14 iniziata: in sospeso la previsione di `date +%Y` da solo (dopo `man date`, sezione FORMAT), poi `$( … )` e i backtick, poi le domande «Dopo». Rimandato: perché `echo a0 | od` stampa `030141 000012`.
