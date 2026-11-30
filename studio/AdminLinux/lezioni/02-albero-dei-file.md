---
tags:
  - lezione
  - adminlinux
aliases:
  - AdminLinux 02 — L'albero dei file
---
# AdminLinux 02 — L'albero dei file

Creare, spostare, copiare e cancellare sono le operazioni più frequenti, e le più pericolose: un `rm` o un `mv` sbagliato non chiede conferma. Guida: 4.4, 5.6 (`install`), 5.7 (`tree`), 5.8 (`stat`), 8.5. Teoria già vista: [Capitolo 04 – inode e link](../../../docs/libro/04-file-system-inode-link.md).

```sh
./prepara.sh 02 && cd palestra/l02
```

## La mappa

| # | Problema | Tipo | Stato |
|---|---|---|---|
| 0 | Previsioni — muoversi e creare | Previsioni | — |
| 1 | `p1.sh` — lo scheletro di un progetto | Riga | — |
| 2 | `p2.sh` — la scrivania in disordine | Riga | — |
| 3 | `risposte.txt` — file misteriosi | Risposte | — |

---

## Problema 0 — Previsioni

**Situazione.** Sono i comandi che userai mille volte: conviene sapere cosa fanno nei casi di confine, quando qualcosa non esiste o non è vuoto.

> [!info] Il contesto
> **Lo scenario.** Lavori sempre «da qualche parte» nell'albero: la cartella corrente decide dove finiscono i percorsi relativi.
> - **Directory** (latino *dirigere*, «dirigere, indirizzare»): in origine l'elenco che indica dove trovare qualcosa. Per il file system è proprio questo: un elenco di nomi e numeri di inode.
> - **Percorso relativo**: un percorso che non inizia con `/` e parte dalla cartella corrente.
>
> **Perché conta.** Un comando giusto lanciato nella cartella sbagliata fa danni veri.

**Compito.** Dalla cartella `palestra/l02`, per ogni riga scrivi **prima** cosa succede, poi lanciala. Alla fine rigenera i dati con `../../prepara.sh 02`, perché alcune righe li cambiano.

```sh
cd /tmp; cd -; pwd
ls dati/scrivania
ls -a dati/scrivania
ls -ld dati/scrivania
mkdir dati/x/y/z
rmdir dati/scrivania
cp dati/scrivania dati/copia
mv dati/scrivania/note.txt dati/misteri
touch dati/nuovo; ls -l dati/nuovo
stat -c '%s %h %F' dati/misteri/a.txt
tree -L 1 dati
```

**Verifica.** A mano, con Claude.

**Dopo.** Perché `ls -l dati/scrivania` e `ls -ld dati/scrivania` mostrano cose diverse? Nell'ultima `mv`, `dati/misteri` era una cartella: cosa sarebbe successo se non lo fosse stata?

---

## Problema 1 — `p1.sh`

**Situazione.** Ogni nuovo progetto del gruppo parte dalla stessa struttura di cartelle. Crearla a mano, una cartella alla volta, porta a dimenticarne qualcuna.

> [!info] Il contesto
> **Lo scenario.** Script di installazione e configurazioni preparano spesso alberi di cartelle con permessi precisi, per esempio una cartella che solo il proprietario e il suo gruppo possono aprire.
> - **`install`** (latino medievale *installare*, «mettere nello stallo», cioè al suo posto): copia file o crea cartelle impostando subito permessi e proprietario.
> - **Permessi 750**: proprietario tutto (7 = lettura, scrittura, esecuzione), gruppo lettura ed esecuzione (5), altri niente (0). Su una cartella «esecuzione» vuol dire poterci entrare.
>
> **Perché conta.** Una cartella creata con i permessi predefiniti e corretta dopo resta per qualche istante aperta a tutti. Crearla già giusta chiude quella finestra.

**Compito.** `p1.sh`, una sola riga, crea dentro `dati/` questo albero:

```text
progetto/
├── LEGGIMI        file vuoto
├── doc/
│   └── vecchi/
├── segreti/       permessi 750
├── src/
└── test/
```

Tutto il resto ha i permessi predefiniti (il correttore usa la umask 022: cartelle 755, file 644).

**Verifica.** `../../verifica.sh 02 1`

> [!question]- Indizio 1
> `mkdir dati/x/y/z` nelle previsioni ha fallito: quale opzione crea anche le cartelle intermedie?

> [!question]- Indizio 2
> Scrivere quattro volte `progetto/` è noioso. La shell sa espandere una lista fra parentesi graffe: prova `echo a{1,2,3}b` e `echo progetto/{x,y/z}`.

> [!question]- Indizio 3
> Per i permessi di `segreti` ci sono due strade: un'opzione di `mkdir` o il comando `install`. Cosa dicono `mkdir --help` e `man install` sull'opzione `-m`?

**Dopo.** `mkdir -p -m 750 a/b/c`: quali delle tre cartelle prendono 750? Perché `install -d` esiste, se c'è già `mkdir`?

---

## Problema 2 — `p2.sh`

**Situazione.** La cartella `dati/scrivania` è un deposito di tutto: testi, foto, un PDF importante e copie di riserva lasciate dagli editor.

> [!info] Il contesto
> **Lo scenario.** Molti editor, salvando, lasciano una copia della versione precedente con il nome che finisce in `~`. Con il tempo si accumulano.
> - **Glob** (da *global*, il nome di un programma dei primi Unix che espandeva i caratteri jolly): i caratteri `*`, `?` e `[...]` che la shell trasforma in un elenco di nomi di file **prima** di lanciare il comando.
> - **Data di modifica** (*mtime*): l'ora dell'ultima scrittura del contenuto, quella che mostra `ls -l`.
>
> **Perché conta.** Una copia che non conserva la data fa sembrare «nuovo» un documento vecchio, e confonde backup e ricerche per data.

**Compito.** `p2.sh`, una sola riga:

- crea `dati/testi/` e ci **sposta** tutti i file di `dati/scrivania` che finiscono in `.txt`, tranne quelli nascosti (quelli che iniziano col punto);
- crea `dati/archivio/` e ci **copia** `relazione.pdf`, conservando la sua data di modifica;
- **cancella** da `dati/scrivania` i file che finiscono con `~`.

Attenzione ai nomi con gli spazi.

**Verifica.** `../../verifica.sh 02 2`

> [!question]- Indizio 1
> Prova `echo dati/scrivania/*.txt`: quali nomi produce il glob? Perché `.nascosto.txt` non c'è?

> [!question]- Indizio 2
> `cp` normalmente dà alla copia la data di adesso. Cerca in `man cp` l'opzione che *preserva* gli attributi.

> [!question]- Indizio 3
> Il carattere `~` ha un significato speciale per la shell solo in certe posizioni. Prova `echo ~` e `echo dati/scrivania/*~`: cambia qualcosa?

**Dopo.** Cosa succede se lanci `p2.sh` due volte di seguito sui dati veri? E `rm dati/scrivania/*~` quando non c'è più nessun file così?

---

## Problema 3 — `risposte.txt`

**Situazione.** In `dati/misteri` qualcuno ha lasciato dei file. Prima di cancellarli vuoi capire cosa sono: copie, collegamenti, file compressi senza estensione.

> [!info] Il contesto
> **Lo scenario.** Su un server sconosciuto trovi file senza estensione o con nomi ingannevoli. Il nome non dice cosa contengono: lo dicono i metadati e i primi byte.
> - **Inode** (*index node*, «nodo indice»): la scheda del file system con i metadati di un file. Il nome nella cartella punta all'inode.
> - **Hard link** (inglese, «collegamento rigido»): un secondo nome per lo stesso inode. **Link simbolico** (greco *sýmbolon*, «segno di riconoscimento»): un file a sé che contiene solo un percorso.
> - **`stat`** (latino *status*, «stato»): mostra tutti i metadati di un inode. **`file`** indovina il tipo leggendo i primi byte del contenuto.
>
> **Perché conta.** Cancellare un «doppione» che è in realtà l'unico nome rimasto di un file significa perderlo.

**Compito.** Aggiungi a `risposte.txt` (nella cartella della lezione):

| Chiave | Domanda |
|---|---|
| `hard_link_di_a` | Il nome del file di `misteri` che è un hard link di `a.txt` |
| `numero_link_di_a` | Quanti nomi ha l'inode di `a.txt`? |
| `tipo_di_c` | La prima parola con cui `file` descrive `c` |
| `modificato_per_ultimo` | Il nome del file di `misteri` con la data di modifica più recente, link simbolico compreso |
| `byte_del_symlink` | La dimensione in byte di `s-link` stesso, non del file a cui punta |

**Verifica.** `../../verifica.sh 02 3`

> [!question]- Indizio 1
> Due nomi dello stesso inode hanno lo stesso numero di inode: quale opzione di `ls` lo mostra?

> [!question]- Indizio 2
> `ls -l` di un link simbolico mostra il link o il file a cui punta? E `stat`? Cosa contiene, byte per byte, un link simbolico?

**Dopo.** Se cancelli `a.txt`, cosa resta di `k-link.txt`, di `s-link` e di `z-copia.txt`? Perché un hard link non può puntare a una cartella né a un altro file system?

---

## Diario

Domande numerate, risposte e correzioni di questa lezione.

## Sintesi

Da scrivere a lezione finita, con le tue parole.

---

← [Lezione 01](01-orientarsi.md) · ↑ [Il percorso](00-percorso.md) · → [Lezione 03](03-leggere-cercare.md)
