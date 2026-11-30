---
tags:
  - lezione
  - adminlinux
aliases:
  - AdminLinux 01 — Orientarsi e documentarsi
---
# AdminLinux 01 — Orientarsi e documentarsi

All'esame EX200 non c'è internet: c'è solo la documentazione installata sulla macchina. Chi sa trovare la pagina giusta in trenta secondi non ha bisogno di ricordare ogni opzione. Guida: capitolo 3 e paragrafi 4.1–4.3.

```sh
./prepara.sh 01 && cd palestra/l01
```

## La mappa

| # | Problema | Tipo | Stato |
|---|---|---|---|
| 0 | Previsioni — chi sono, dove sono, che ora è | Previsioni | — |
| 1 | `risposte.txt` — il manuale al posto di internet | Risposte | — |
| 2 | `p2.sh` — date che servono ai sistemisti | Riga | — |
| 3 | La history che non dimentica | Sistema (senza sudo) | — |

---

## Problema 0 — Previsioni

**Situazione.** Prima di cercare nel manuale conviene sapere cosa dice già il sistema di te e di sé.

> [!info] Il contesto
> **Lo scenario.** Entri in una macchina, magari via ssh, e prima di tutto vuoi sapere con quale identità ci sei entrato e cosa offre la documentazione locale.
> - **Manuale** (latino *manualis*, «che sta in una mano», da *manus*): il libro da tenere a portata di mano. `man` ne è l'abbreviazione.
> - **apropos** (francese *à propos*, «a proposito di»): cerca le pagine del manuale che parlano di un argomento.
> - **Sezione del manuale**: il manuale è diviso in sezioni numerate; la stessa parola può avere una pagina in più sezioni.
>
> **Perché conta.** Leggere la pagina della sezione sbagliata fa cercare opzioni che non esistono.

**Compito.** Per ogni riga scrivi **prima** cosa farà, poi lanciala.

```sh
whatis passwd
man -f passwd
type man history cd
whoami; id -un
id
who
date +%F
echo -n uno; echo due
echo -e 'a\tb'
history | tail -n 3
apropos -s 5 passwd
```

**Verifica.** A mano, con Claude.

**Dopo.** Perché `passwd` compare due volte in `whatis`? Che differenza c'è fra `whoami` e `who`? `history` è un programma su disco o un comando interno di bash, e perché deve esserlo?

---

## Problema 1 — `risposte.txt`

**Situazione.** All'esame ti chiedono di impostare la scadenza di una password e non ricordi il comando. Su internet ci metteresti un attimo, ma internet non c'è.

> [!info] Il contesto
> **Lo scenario.** Una macchina di produzione spesso non esce su internet per sicurezza, e all'EX200 è la regola. Restano `man`, `info`, `--help` e `/usr/share/doc`.
> - **`whatis`** (inglese, «che cos'è»): la descrizione di una riga di un comando, presa dal manuale.
> - **Indice del manuale**: `apropos` e `whatis` non leggono le pagine, leggono un indice che `mandb` costruisce. Se l'indice è vuoto, non trovano niente.
>
> **Perché conta.** Una ricerca con le parole giuste trova il comando in pochi secondi; una ricerca a caso fa perdere i minuti dell'esame.

**Compito.** Crea `risposte.txt` nella cartella della lezione (non in `dati/`), una riga per domanda nella forma `chiave: valore`, solo il valore richiesto. Per esempio `colore_del_cielo: azzurro`.

| Chiave | Domanda |
|---|---|
| `sezione_formato_shadow` | In quale sezione del manuale è descritto il **formato** del file `/etc/shadow`? Solo il numero |
| `comando_scadenza_password` | Quale comando cambia le informazioni di scadenza della password di un utente? |
| `opzione_ls_per_dimensione` | Quale opzione di `ls` ordina i file per dimensione? Scrivila col trattino |
| `variabile_righe_history` | Quale variabile di bash decide quanti comandi la history tiene in memoria? |
| `formato_date_secondi` | Quale segnaposto di `date` stampa i secondi trascorsi dal 1° gennaio 1970? |
| `sezione_comandi_amministrazione` | In quale sezione stanno i comandi di amministrazione del sistema? Solo il numero |

**Verifica.** `../../verifica.sh 01 1`

> [!question]- Indizio 1
> Per ogni domanda: conosci già il nome del comando (allora ti serve la sua pagina) o solo l'argomento (allora ti serve una ricerca per parole)?

> [!question]- Indizio 2
> `man man` ha una tabella delle sezioni, in cima. E `apropos` cerca anche frasi: quali parole inglesi useresti per «scadenza della password»?

> [!question]- Indizio 3
> Dentro una pagina di `man` si cerca con `/` come in `vi`. In `man bash`, quale parola cercheresti per trovare le variabili della history?

**Dopo.** Se `apropos` risponde «nothing appropriate», cosa è successo e quale comando lo ripara? Perché `man 5 shadow` e `man shadow` mostrano pagine diverse?

---

## Problema 2 — `p2.sh`

**Situazione.** In `/etc/shadow` le date sono scritte come numero di giorni dal 1970, e nei log a volte compare il giorno dell'anno. Devi saper passare da una data a questi numeri senza calcolatrice.

> [!info] Il contesto
> **Lo scenario.** Un collega ti chiede in che giorno della settimana cadeva un incidente, o quanti giorni sono passati dal 1970 a una certa data per leggere `/etc/shadow`.
> - **Data** (latino *data*, «data, consegnata»): le lettere romane finivano con *data Romae*, «consegnata a Roma», seguita dal giorno. La parola è passata al giorno stesso.
> - **Epoca** (greco *epoché*, «sospensione, punto fermo»): per Unix è il 1° gennaio 1970, ore 00:00 UTC, il punto da cui si contano i secondi.
> - **UTC** (*Coordinated Universal Time*): l'ora di riferimento mondiale, senza fusi né ora legale.
>
> **Perché conta.** Un giorno sbagliato in `/etc/shadow` fa scadere un account un giorno prima o un giorno dopo.

**Compito.** `p2.sh` contiene una sola riga e stampa esattamente:

```text
187 Monday
20760
```

- Prima riga: il giorno dell'anno e il nome inglese del giorno della settimana del 6 luglio 2026.
- Seconda riga: i giorni interi trascorsi dal 1° gennaio 1970 al 3 novembre 2026, contati in UTC.
- I numeri non vanno scritti a mano: li calcola `date`. Il correttore lancia tutto con la lingua `C`, cioè in inglese: prova anche tu con `LC_ALL=C bash p2.sh`.

**Verifica.** `../../verifica.sh 01 2`

> [!question]- Indizio 1
> `date` normalmente parla di adesso. Quale opzione, in `man date`, gli fa descrivere una data qualsiasi?

> [!question]- Indizio 2
> Nella stessa pagina c'è l'elenco dei segnaposto `%`. Quali danno il giorno dell'anno e il nome del giorno? E come chiedi a `date` di ragionare in UTC?

> [!question]- Indizio 3
> `date` ti dà i secondi; a te servono i giorni. In `man bash` cerca *ARITHMETIC EVALUATION*: come si fa una divisione intera nella shell?

**Dopo.** Togli l'opzione per l'UTC e prova con `TZ=Asia/Tokyo` e `TZ=America/New_York` davanti al comando: la seconda riga cambia? Perché?

---

## Problema 3 — La history che non dimentica

**Situazione.** Ieri hai sistemato un servizio con un comando lunghissimo e oggi non lo ritrovi: la history ne ricorda solo mille e non dice quando li hai lanciati.

> [!info] Il contesto
> **Lo scenario.** Dopo un guasto ci si chiede «chi ha fatto cosa, e quando». La history con data e ora è il primo posto dove guardare.
> - **History** (greco *historía*, «indagine, racconto di ciò che si è appreso»): l'elenco dei comandi già lanciati in bash.
> - **`~/.bashrc`**: il file che bash legge a ogni avvio interattivo. *rc* sta per *run commands*, dal programma RUNCOM del sistema CTSS (anni Sessanta), che eseguiva una lista di comandi da file.
>
> **Perché conta.** Un'impostazione scritta solo nel terminale sparisce alla chiusura: va scritta nel file giusto.

**Compito.** Per il tuo utente, in modo permanente:

- la history tiene in memoria almeno 5000 comandi;
- `history` mostra davanti a ogni comando data e ora nella forma `2026-11-30 14:05:09 `, con uno spazio finale.

**Verifica.** `../../verifica.sh 01 3`, che apre una nuova shell di login e guarda le impostazioni.

> [!question]- Indizio 1
> Nel problema 1 hai trovato la variabile del numero di comandi. In `man bash`, vicino a lei, c'è una variabile che parla di *time stamp*: cosa dice del formato?

> [!question]- Indizio 2
> Il formato è lo stesso di un comando che hai appena usato. Quali segnaposto danno data e ora in quella forma?

**Dopo.** Che differenza c'è fra `HISTSIZE` e `HISTFILESIZE`? Le nuove impostazioni valgono anche nel terminale che hai già aperto? Come le carichi senza chiuderlo?

---

## Diario

Domande numerate, risposte e correzioni di questa lezione.

## Sintesi

Da scrivere a lezione finita, con le tue parole.

---

↑ [Il percorso](00-percorso.md) · → [Lezione 02](02-albero-dei-file.md)
