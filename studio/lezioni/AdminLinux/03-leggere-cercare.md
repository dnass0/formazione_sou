---
tags:
  - lezione
  - adminlinux
aliases:
  - AdminLinux 03 — Leggere, cercare, filtrare
---
# AdminLinux 03 — Leggere, cercare, filtrare

Metà del lavoro di un sistemista è trovare qualcosa: una riga in un log, un file che occupa troppo, un indirizzo che bussa troppe volte. Guida: 4.5, 4.6, 5.1 (`uniq`), 5.2 (`xargs`).

```sh
./prepara.sh 03 && cd palestra/l03
```

## La mappa

| # | Problema | Tipo | Stato |
|---|---|---|---|
| 0 | Previsioni — filtri e ricerche | Previsioni | — |
| 1 | `p1.sh` — chi bussa più spesso | Riga | — |
| 2 | `p2.sh` — i log vecchi che pesano | Riga | — |
| 3 | `p3.sh` — mettere al sicuro le configurazioni | Riga | — |
| 4 | `p4.sh` — i fallimenti che contano | Riga | — |

---

## Problema 0 — Previsioni

**Situazione.** I filtri si combinano con le pipe, e ognuno ha una regola che sorprende la prima volta.

> [!info] Il contesto
> **Lo scenario.** Un file di log può avere milioni di righe: non si legge tutto, si filtra.
> - **Filtro**: un comando che legge testo, lo trasforma e lo scrive. `sort`, `uniq`, `head`, `tail`, `grep`, `wc` sono filtri.
> - **`grep`**: dal comando `g/re/p` dell'editor `ed`, «*global / regular expression / print*»: su tutte le righe, cerca l'espressione, stampa.
>
> **Perché conta.** Un filtro che si comporta diversamente da come pensi dà un risultato plausibile ma sbagliato, che nessuno controlla.

**Compito.** Per ogni riga scrivi **prima** cosa stampa, poi lanciala.

```sh
head -n 2 dati/accessi.log
tail -n +21 dati/accessi.log
tac dati/messages | head -n 1
wc -l dati/accessi.log
wc -l < dati/accessi.log
printf '10\n9\n100\n' | sort
printf '10\n9\n100\n' | sort -n
printf 'b\na\nb\n' | uniq
printf 'b\na\nb\n' | sort | uniq -c
grep -c sshd dati/messages
find dati/etc -name '*.conf'
find dati/etc -name *.conf
touch x.conf; find dati/etc -name *.conf; rm x.conf
whereis passwd
file dati/accessi.log dati/var
```

**Verifica.** A mano, con Claude.

**Dopo.** Perché le due righe con `wc -l` stampano cose diverse? Perché `find ... -name *.conf` funziona finché in cartella non c'è un file `.conf`?

---

## Problema 1 — `p1.sh`

**Situazione.** Il server web è lento. Nel log degli accessi `dati/accessi.log` ogni riga è una richiesta, e il primo campo è l'indirizzo di chi l'ha fatta. Vuoi sapere chi ne fa di più.

> [!info] Il contesto
> **Lo scenario.** Un indirizzo che fa molte più richieste degli altri è un robot, un cliente mal configurato o un attacco. È la prima cosa da guardare quando un sito rallenta.
> - **Campo**: una parte della riga separata dalle altre da un carattere fisso, qui lo spazio.
> - **`uniq`** (latino *unicus*, «unico»): toglie le righe ripetute **consecutive**.
>
> **Perché conta.** Bloccare l'indirizzo sbagliato chiude fuori un cliente vero e lascia passare il colpevole.

**Compito.** `p1.sh`, una sola riga, stampa i tre indirizzi con più richieste, dal più attivo, nel formato in cui li conta `uniq`:

```text
      9 203.0.113.7
      6 198.51.100.23
      4 192.0.2.44
```

**Verifica.** `../../verifica.sh 03 1`

> [!question]- Indizio 1
> Scomponi: prima ottieni solo la colonna degli indirizzi, poi pensa a contarli. Quale comando taglia un campo da ogni riga?

> [!question]- Indizio 2
> Nelle previsioni `uniq` ha lasciato passare due `b`. Cosa deve succedere alle righe prima di `uniq -c` perché le uguali siano vicine?

> [!question]- Indizio 3
> Ora hai i conteggi. Per ordinarli dal più grande ti servono due opzioni di `sort`: una per i numeri e una per l'ordine inverso.

**Dopo.** Cosa cambierebbe se due indirizzi avessero lo stesso numero di richieste? Come avresti risolto con `sort -u`, e perché non basta?

---

## Problema 2 — `p2.sh`

**Situazione.** Il disco si riempie. Sotto `dati/var` ci sono log di ogni età e dimensione, e vuoi l'elenco di quelli da archiviare.

> [!info] Il contesto
> **Lo scenario.** I log vecchi e grandi sono i primi candidati da comprimere o spostare. Prima di toccarli se ne fa un elenco.
> - **`find`** (inglese, «trovare»): scende in un albero di cartelle e, per ogni file, valuta una serie di **test** (`-name`, `-size`, `-mtime`...). Stampa i file per cui tutti i test sono veri.
> - **KiB** (*kibibyte*, «kilo binario»): 1024 byte.
>
> **Perché conta.** Un test sbagliato, per esempio sulle maiuscole o sull'arrotondamento dei giorni, lascia fuori proprio il file che riempie il disco.

**Compito.** `p2.sh`, una sola riga, stampa in ordine alfabetico, uno per riga, i **file regolari** sotto `dati/var` che:

- hanno il nome che finisce esattamente in `.log`;
- sono più grandi di 10 KiB;
- sono stati modificati più di 30 giorni fa.

I percorsi sono quelli che stampa `find` partendo da `dati/var`. Deve usare `find`.

**Verifica.** `../../verifica.sh 03 2`

> [!question]- Indizio 1
> Aggiungi un test alla volta e guarda come cambia l'elenco. Quali test di `man find` parlano di tipo, nome, dimensione e giorni?

> [!question]- Indizio 2
> In `man find`, cosa significano `+30`, `-30` e `30` dopo `-mtime`? E come arrotonda `-size` le unità?

> [!question]- Indizio 3
> L'ordine con cui `find` stampa dipende da come i nomi sono scritti nelle cartelle, non dall'alfabeto. Cosa aggiungi in fondo?

**Dopo.** `errori.LOG` è stato escluso: quale test lo avrebbe incluso? E `collegamento.log`, che punta a un file grande, perché non compare?

---

## Problema 3 — `p3.sh`

**Situazione.** Prima di un aggiornamento vuoi una copia di tutte le configurazioni di un'applicazione, sparse in più cartelle, alcune nascoste, alcune con spazi nel nome.

> [!info] Il contesto
> **Lo scenario.** Raccogliere in un solo posto i file che rispondono a un criterio è un lavoro tipico prima di modifiche rischiose.
> - **`-exec`**: l'azione di `find` che lancia un comando per ogni file trovato; `{}` è il segnaposto del nome.
> - **`xargs`** (*extended arguments*): legge nomi da stdin e li passa come argomenti a un comando.
>
> **Perché conta.** Una pipe che spezza i nomi agli spazi copia metà dei file e dà errore sull'altra metà, magari in mezzo a cento righe di output.

**Compito.** `p3.sh`, una sola riga, crea `dati/salvati/` e ci copia tutti i file che finiscono in `.conf` sotto `dati/etc`, senza ricreare le sottocartelle. Deve usare `find`.

**Verifica.** `../../verifica.sh 03 3`

> [!question]- Indizio 1
> Il comando che `-exec` lancia finisce con un terminatore: quale, secondo `man find`, e perché va protetto dalla shell?

> [!question]- Indizio 2
> Se preferisci `xargs`: cosa succede a `sito uno.conf` in `find ... | xargs cp ...`? Quali due opzioni, una di `find` e una di `xargs`, fanno viaggiare i nomi separati da un carattere che nei nomi non può esserci?

**Dopo.** Che differenza c'è fra `-exec cp {} dati/salvati/ \;` e `-exec cp -t dati/salvati/ {} +`? Quanti processi `cp` partono nei due casi?

---

## Problema 4 — `p4.sh`

**Situazione.** In `dati/messages` cerchi i fallimenti dell'applicazione. Quelli di `sshd` li guarda già un collega: vanno esclusi.

> [!info] Il contesto
> **Lo scenario.** I log di sistema mescolano i messaggi di tutti i programmi. Si filtra per parola e si toglie il rumore.
> - **Maiuscole e minuscole**: `fail`, `FAIL` e `Failover` contengono tutti la stessa parola, scritta in modi diversi.
> - **Numero di riga**: dice dove si trova la riga nel file originale, per aprirlo poi in un editor proprio lì.
>
> **Perché conta.** Un numero di riga sbagliato ti manda a leggere la riga sbagliata del file.

**Compito.** `p4.sh`, una sola riga, stampa le righe di `dati/messages` che contengono `fail` scritto in qualsiasi modo, tranne quelle di `sshd`, precedute dal loro numero di riga **nel file** e da due punti, come fa `grep`:

```text
2:Nov 30 10:00:05 lab app[900]: FAIL: connessione al database
...
```

**Verifica.** `../../verifica.sh 03 4`

> [!question]- Indizio 1
> Quali opzioni di `grep` ignorano le maiuscole, invertono la ricerca e mostrano il numero di riga?

> [!question]- Indizio 2
> Ti servono due `grep` in fila. Prova a scambiarne l'ordine: i numeri restano quelli del file?

**Dopo.** Perché l'ordine dei due `grep` cambia i numeri? Cosa conta `grep -c` con le stesse opzioni, e in quale dei due ordini?

---

## Diario

Domande numerate, risposte e correzioni di questa lezione.

## Sintesi

Da scrivere a lezione finita, con le tue parole.

---

← [Lezione 02](02-albero-dei-file.md) · ↑ [Il percorso](00-percorso.md) · → [Lezione 04](04-redirezioni-pipe.md)
