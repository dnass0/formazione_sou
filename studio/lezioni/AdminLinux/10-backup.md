---
tags:
  - lezione
  - adminlinux
aliases:
  - AdminLinux 10 — Backup e compressione
---
# AdminLinux 10 — Backup e compressione

Un archivio mette tanti file in uno solo, conservando nomi, cartelle, permessi e date; la compressione lo rende più piccolo. Sono due lavori diversi, fatti da programmi diversi che `tar` sa chiamare. Guida: capitolo 10.

```sh
./prepara.sh 10 && cd palestra/l10
```

## La mappa

| # | Problema | Tipo | Stato |
|---|---|---|---|
| 0 | Previsioni — archiviare e comprimere | Previsioni | — |
| 1 | `p1.sh` — il backup del sito | Riga | — |
| 2 | `p2.sh` — ripescare un solo file | Riga | — |
| 3 | `p3.sh` — un archivio cpio | Riga | — |

---

## Problema 0 — Previsioni

**Situazione.** `tar` ha una sintassi antica, con le opzioni senza trattino, e qualche messaggio che spaventa la prima volta.

> [!info] Il contesto
> **Lo scenario.** Prima di ogni modifica importante si fa un archivio, e un archivio vale solo se si sa ripristinarlo.
> - **`tar`** (*Tape ARchive*): nato per scrivere archivi su nastro magnetico. Per questo legge e scrive un flusso continuo, senza indice.
> - **`gzip` / `bzip2`**: comprimono **un** file. `gzip` (*GNU zip*) è veloce; `bzip2` comprime di più ed è più lento.
> - **`cpio`** (*CoPy In and Out*): un altro formato di archivio, che riceve l'elenco dei file da stdin invece che dagli argomenti.
>
> **Perché conta.** Un archivio con i percorsi assoluti, ripristinato, sovrascrive i file veri del sistema invece di finire nella cartella in cui ti trovi.

**Compito.** Dalla cartella della lezione, per ogni riga scrivi **prima** cosa succede, poi lanciala.

```sh
cd dati
tar cvf /tmp/prova.tar sito
tar tvf /tmp/prova.tar
tar cf /tmp/assoluto.tar /etc/hostname
tar tf /tmp/assoluto.tar
gzip /tmp/prova.tar; ls /tmp/prova.tar*
gunzip -c /tmp/prova.tar.gz | tar t | head -n 3
file /tmp/prova.tar.gz
find sito -name '*.conf' | cpio -o > /tmp/prova.cpio
cpio -it < /tmp/prova.cpio
cd ..
```

**Verifica.** A mano, con Claude.

**Dopo.** Cosa vuol dire «Removing leading `/` from member names»? Dov'è finito `/tmp/prova.tar` dopo `gzip`? Perché `file` riconosce l'archivio anche senza guardare l'estensione?

---

## Problema 1 — `p1.sh`

**Situazione.** Prima di aggiornare il sito in `dati/sito` vuoi un archivio compresso, senza i file temporanei, che si possa ripristinare in qualsiasi cartella.

> [!info] Il contesto
> **Lo scenario.** Un backup prima di un aggiornamento: se qualcosa va storto, si torna indietro estraendo l'archivio.
> - **Percorso nell'archivio**: `tar` salva i nomi come glieli dai. Se gli dai `dati/sito`, all'estrazione ricrea `dati/sito`.
> - **File temporaneo**: un file che il programma rigenera da solo, come una cache. Salvarlo occupa spazio senza servire.
>
> **Perché conta.** Un archivio con il prefisso sbagliato si estrae nel posto sbagliato, e chi ripristina sotto stress non se ne accorge.

**Compito.** `p1.sh`, una sola riga, crea `dati/backup/sito.tar.gz`:

- compresso con gzip;
- i percorsi nell'archivio iniziano con `sito/`, non con `dati/`;
- senza i file che finiscono in `.tmp`.

**Verifica.** `../../verifica.sh 10 1`

> [!question]- Indizio 1
> Quale lettera fa usare a `tar` la compressione gzip?

> [!question]- Indizio 2
> `man tar`: quale opzione fa entrare `tar` in una cartella prima di aggiungere i file? In che punto della riga va messa?

> [!question]- Indizio 3
> `tar --help | grep exclude`. Il modello va protetto dalla shell?

**Dopo.** Come controlli un archivio senza estrarlo? Come estrai `sito.tar.gz` in `/tmp/prova`?

---

## Problema 2 — `p2.sh`

**Situazione.** Qualcuno ha rovinato la configurazione dell'applicazione. In `dati/vecchio.tar.bz2` c'è un backup di ieri, ma vuoi ripristinare **solo** `etc/app/app.conf`, senza tirare fuori il resto.

> [!info] Il contesto
> **Lo scenario.** Un ripristino parziale: estrarre tutto sovrascriverebbe anche i file buoni con le loro versioni vecchie.
> - **Membro** (*member*): ciascun file dentro un archivio. A `tar` si possono indicare i membri da estrarre, scritti come compaiono nell'elenco.
>
> **Perché conta.** Ripristinare tutto per recuperare un file solo fa tornare indietro di un giorno anche il lavoro di chi non aveva sbagliato.

**Compito.** `p2.sh`, una sola riga, crea `dati/ripristino/` ed estrae lì dentro solo `etc/app/app.conf` di `dati/vecchio.tar.bz2`, con il suo percorso: alla fine esiste `dati/ripristino/etc/app/app.conf`, e nient'altro.

**Verifica.** `../../verifica.sh 10 2`

> [!question]- Indizio 1
> Elenca prima il contenuto dell'archivio: come è scritto esattamente il nome del membro che ti serve?

> [!question]- Indizio 2
> Quale lettera, al posto di `z`, legge gli archivi bzip2? E come dici a `tar` dove estrarre?

**Dopo.** Cosa succede se scrivi il membro con `./` davanti, o con una `/` iniziale? `tar` riconosce da solo la compressione, in estrazione?

---

## Problema 3 — `p3.sh`

**Situazione.** Un vecchio strumento di ripristino accetta solo archivi `cpio`. Ti servono le configurazioni del sito in quel formato.

> [!info] Il contesto
> **Lo scenario.** `cpio` si incontra ancora nei pacchetti RPM (il loro contenuto è un archivio cpio) e nell'*initramfs*, il piccolo file system che il kernel carica all'avvio.
> - **Copy-out / copy-in** (`-o` / `-i`): crea un archivio leggendo i nomi da stdin; estrae da un archivio letto da stdin.
>
> **Perché conta.** Con `cpio` i nomi entrano da stdin, quindi l'archivio contiene esattamente i percorsi che `find` stampa: da dove lanci `find` decide cosa finisce dentro.

**Compito.** `p3.sh`, una sola riga, crea `dati/backup/conf.cpio` con tutti i file `.conf` sotto `dati/sito`, salvati con percorsi che iniziano con `sito/`. Deve usare `cpio`.

**Verifica.** `../../verifica.sh 10 3`

> [!question]- Indizio 1
> Nelle previsioni eri dentro `dati`. Cosa cambia nei nomi se lanci `find` da un'altra cartella?

> [!question]- Indizio 2
> Puoi cambiare cartella dentro la riga stessa: con `cd ... &&`, oppure in una subshell fra parentesi. In entrambi i casi, dove deve puntare la redirezione dell'archivio?

**Dopo.** Come estrai solo `sito/conf/db.conf` da `conf.cpio`? Cosa fa `rpm2cpio`?

---

## Diario

Domande numerate, risposte e correzioni di questa lezione.

## Sintesi

Da scrivere a lezione finita, con le tue parole.

---

← [Lezione 09](09-processi.md) · ↑ [Il percorso](00-percorso.md) · → [Lezione 11](11-systemd.md)
