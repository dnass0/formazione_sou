# Glossario – Inglese tecnico delle pagine di manuale

All'esame EX200 la documentazione è in inglese. Questo glossario raccoglie le parole che ricorrono nelle pagine `man`, con il significato **nel contesto** dei comandi. Cresce man mano che le incontriamo.

## Come leggere una pagina `man` senza tradurre tutto

1. **SYNOPSIS** prima di tutto: dice come si scrive il comando. `[ ]` = facoltativo, `...` = si può ripetere, `|` = in alternativa.
2. **EXAMPLES** (se c'è, in fondo): spesso basta un esempio per capire.
3. Cerca con `/parola` solo la parte che ti serve; `n` passa al risultato successivo.
4. Nella descrizione di un'opzione o funzione, cerca il **verbo** (*return*, *print*, *remove*…): è lì che sta cosa fa.
5. Prova: un comando su un file di prova chiarisce più di tre letture.
6. Aiuti in italiano: molti comandi hanno `--help` e i messaggi tradotti (la VM è in italiano). La pagina `man` resta però la fonte completa.

## Struttura delle pagine

| Inglese | Significato |
|---|---|
| NAME | nome e descrizione in una riga |
| SYNOPSIS | sintassi del comando |
| DESCRIPTION | descrizione |
| OPTIONS | opzioni |
| EXAMPLES | esempi |
| EXIT STATUS | codice di uscita (0 = successo) |
| FILES | file usati dal comando |
| SEE ALSO | pagine collegate |

## Parole frequenti

| Inglese | Significato nel contesto |
|---|---|
| argument | argomento, il valore passato a un comando o a una funzione |
| blank | spazio o tabulazione (in `man bash`, DEFINITIONS) |
| builtin | comando interno della shell: non ha pagina `man`, si legge con `help` |
| case-sensitive / ignore case | distingue / non distingue maiuscole e minuscole |
| decimal / octal / hexadecimal | decimale (base 10) / ottale (base 8) / esadecimale (base 16) |
| default | valore predefinito, usato se non specifichi niente |
| environment variable | variabile d'ambiente, ereditata dai processi figli |
| field | campo (una colonna di una riga) |
| field separator | separatore dei campi |
| identifier | identificatore: il nome di una variabile o funzione (in `man bash` è sinonimo di *name*) |
| index | posizione (in `awk` i caratteri si contano da 1) |
| input / output | dati in ingresso / in uscita |
| line / record | riga |
| lowercase / uppercase | minuscolo / maiuscolo |
| match | corrispondere a un pattern; "una corrispondenza" |
| minor problems / serious trouble | in EXIT STATUS di `man ls`: problemi lievi (codice 1) / gravi (codice 2) |
| offset | scostamento: la posizione di un byte contata dall'inizio del file (`od`) |
| omitted / if not supplied | se non lo indichi |
| optional | facoltativo (in SYNOPSIS è tra `[ ]`) |
| pattern | modello da cercare (spesso un'espressione regolare) |
| processing unit | unità di elaborazione, cioè una CPU logica (`nproc`) |
| radix | base di numerazione (`od --address-radix=d` = offset in decimale) |
| regular expression (regexp) | espressione regolare |
| replace / substitute | sostituire |
| return | restituire (il risultato di una funzione) |
| standard input / output | stdin / stdout (capitolo 03) |
| string | stringa, sequenza di caratteri |
| substring | sottostringa, un pezzo di una stringa |
| suppress | sopprimere, non mostrare |
| translate / convert | trasformare (es. da minuscolo a maiuscolo) |
| whitespace | spazi e tabulazioni |

## Cronologia

- 2026-11-19: creato durante lo studio di `man awk` (sezione *String Functions*), perché i termini tecnici in inglese rendevano difficile la lettura.
- 2026-12-09: recuperate le parole delle pagine lette dal 19/11 a oggi (`man bash` DEFINITIONS, `help`, `man ls` EXIT STATUS, `man od`, `nproc`); da ora il glossario si aggiorna a ogni sessione, insieme a quello del libro.
