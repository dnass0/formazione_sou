---
tags:
  - lezione
  - adminlinux
aliases:
  - AdminLinux 04 — Redirezioni, pipe e alias
---
# AdminLinux 04 — Redirezioni, pipe e alias

Ogni processo nasce con tre canali aperti: lo standard input, lo standard output e lo standard error. Decidere dove vanno è il lavoro della shell, prima ancora di lanciare il comando. Guida: 4.7 e 4.8. Teoria già vista: [Capitolo 03](../../../docs/libro/03-shell-strumenti-essenziali.md).

```sh
./prepara.sh 04 && cd palestra/l04
```

## La mappa

| # | Problema | Tipo | Stato |
|---|---|---|---|
| 0 | Previsioni — dove finisce l'output | Previsioni | — |
| 1 | `p1.sh` — il controllo notturno | Riga | — |
| 2 | `p2.sh` — vedere e salvare insieme | Riga | — |
| 3 | Alias e funzioni che restano | Sistema (senza sudo) | — |

---

## Problema 0 — Previsioni

**Situazione.** Le redirezioni si leggono da sinistra a destra, e l'ordine cambia il risultato.

> [!info] Il contesto
> **Lo scenario.** Un comando lanciato da cron o da un servizio non ha uno schermo: se non decidi tu dove vanno output ed errori, si perdono o finiscono dove non te lo aspetti.
> - **Descrittore di file** (*file descriptor*): il numero con cui un processo indica un file aperto. 0 è lo stdin, 1 lo stdout, 2 lo stderr.
> - **Redirezione** (latino *redigere*, «ricondurre»): la shell riapre uno di questi numeri su un file prima di lanciare il comando.
> - **Pipe** (inglese, «tubo»): collega lo stdout di un comando allo stdin del successivo.
>
> **Perché conta.** Un `2>&1` nel posto sbagliato manda gli errori sullo schermo che nessuno guarda, e il log resta pulito anche quando tutto è rotto.

**Compito.** Per ogni riga scrivi **prima** cosa compare a schermo e cosa nei file, poi lanciala. Alla fine `../../prepara.sh 04`.

```sh
ls /etc/hostname /nessuno > dati/uscita.txt
cat dati/uscita.txt
ls /etc/hostname /nessuno > dati/uscita.txt 2>&1
ls /etc/hostname /nessuno 2>&1 > dati/uscita.txt
wc -l < dati/nomi.txt
cat > dati/saluto.txt << FINE
ciao $USER
FINE
cat dati/saluto.txt
ls dati | tee dati/elenco.txt | wc -l
false && echo sì || echo no
true; echo $?
type ll
\ls dati
```

**Verifica.** A mano, con Claude.

**Dopo.** Perché `2>&1 > file` e `> file 2>&1` danno risultati diversi? Cosa fa il `\` davanti a `ls`?

---

## Problema 1 — `p1.sh`

**Situazione.** Lo script `dati/controllo.sh` gira ogni notte. Scrive i controlli riusciti su stdout e gli errori su stderr. Vuoi tenere lo storico dei controlli riusciti e solo gli errori dell'ultima notte.

> [!info] Il contesto
> **Lo scenario.** I lavori notturni scrivono in file di log che qualcuno legge al mattino. Lo storico si allunga, gli errori di ieri non servono più.
> - **Aggiungere** (*append*): scrivere in fondo a un file senza cancellare ciò che c'è. **Sovrascrivere**: svuotare il file e poi scrivere.
>
> **Perché conta.** Un `>` al posto di `>>` cancella mesi di storico in un colpo, e nessuno se ne accorge finché non serve.

**Compito.** `p1.sh`, una sola riga, lancia `dati/controllo.sh` in modo che:

- le righe di stdout si **aggiungano** in fondo a `dati/ok.log`, che contiene già lo storico;
- le righe di stderr **sostituiscano** il contenuto di `dati/errori.log`;
- a schermo non compaia niente.

**Verifica.** `../../verifica.sh 04 1`

> [!question]- Indizio 1
> Nelle previsioni hai visto che il descrittore 2 si redirige a parte. Quale operatore aggiunge, e quale sovrascrive?

> [!question]- Indizio 2
> Si possono mettere due redirezioni sullo stesso comando? Prova con `ls /etc/hostname /nessuno` e due file diversi.

**Dopo.** Se volessi un solo file con stdout e stderr mescolati nell'ordine in cui escono, cosa scriveresti? E per buttare via solo gli errori?

---

## Problema 2 — `p2.sh`

**Situazione.** In `dati/nomi.txt` ci sono nomi ripetuti. Vuoi vedere l'elenco pulito a schermo e, nello stesso momento, salvarlo e contarlo.

> [!info] Il contesto
> **Lo scenario.** Mentre lavori vuoi guardare l'output e anche tenerne una copia per il collega o per il rapporto.
> - **`tee`** (dalla raccorderia idraulica a T, *tee*): un tubo che entra e due che escono. Copia lo stdin sullo stdout e in un file.
>
> **Perché conta.** Rilanciare un comando per salvarne l'output può dare un risultato diverso, se nel frattempo il sistema è cambiato.

**Compito.** `p2.sh`, una sola riga:

- a schermo stampa i nomi senza doppioni, in ordine alfabetico;
- li salva uguali in `dati/unici.txt`;
- scrive in `dati/quanti.txt` **solo il numero** dei nomi diversi, senza il nome del file.

**Verifica.** `../../verifica.sh 04 2`

> [!question]- Indizio 1
> Nelle previsioni `wc -l file` e `wc -l < file` hanno stampato cose diverse. Quale delle due serve qui?

> [!question]- Indizio 2
> Se il conteggio sta in fondo alla stessa pipe di `tee`, cosa resta da vedere a schermo? Puoi dividere il lavoro in due comandi sulla stessa riga?

**Dopo.** Cosa fa `tee -a`? Come scriveresti in un file di root con `sudo`, visto che `sudo echo x > /etc/file` fallisce?

---

## Problema 3 — Alias e funzioni che restano

**Situazione.** La guida (4.8.3) propone un alias `cmount` che mostra i mount in colonne e una funzione `mcd` che crea una cartella ed entra subito dentro. Li vuoi in ogni terminale che apri.

> [!info] Il contesto
> **Lo scenario.** Ogni sistemista ha le sue scorciatoie. Scritte solo nel terminale, spariscono alla chiusura.
> - **Alias** (latino *alias*, «altrimenti», poi «detto anche»): un nome breve che la shell sostituisce con un testo più lungo.
> - **Funzione**: un gruppo di comandi con un nome, che gira **dentro** la shell corrente. Per questo può cambiare la cartella della shell, mentre uno script no.
>
> **Perché conta.** Un alias non accetta argomenti in mezzo e non cambia la cartella della shell: sapere quando serve una funzione evita ore di tentativi.

**Compito.** Per il tuo utente, in modo permanente:

- `cmount` è un **alias** che stampa l'output di `mount` incolonnato;
- `mcd CARTELLA` è una **funzione** che crea `CARTELLA`, anche con più livelli e con spazi nel nome, e ci entra.

**Verifica.** `../../verifica.sh 04 3`

> [!question]- Indizio 1
> In quale file hai scritto le impostazioni della history nella lezione 01? Vale anche qui.

> [!question]- Indizio 2
> Quale comando incolonna un testo? `apropos column`. Dentro una funzione, come si chiama il primo argomento, e cosa gli serve per sopravvivere agli spazi?

**Dopo.** Perché `mcd` non può essere uno script in `/usr/local/bin`? Come scopri se `ls` sul tuo sistema è un alias, e come lanci il `ls` vero una volta sola?

---

## Diario

Domande numerate, risposte e correzioni di questa lezione.

## Sintesi

Da scrivere a lezione finita, con le tue parole.

---

← [Lezione 03](03-leggere-cercare.md) · ↑ [Il percorso](00-percorso.md) · → [Lezione 05](05-vi.md)
