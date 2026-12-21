# Esercizio Git 1 – Merge con conflitto

**Obiettivo:** creare un repository con due rami che cambiano in modo diverso la stessa riga dello stesso file, fare il merge da `master`, risolvere il conflitto e chiudere il merge con un commit. Tutta la sessione è registrata in `sessione-p1.txt`.

Ambiente: VM Rocky Linux, Git 2.52, cartella `studio/lab/gitPractice/palestra/l01/p1`.

## 1. Preparazione

Identità di Git, valida per tutti i repository dell'utente (file `~/.gitconfig`):

```sh
git config --global user.name "Domenico Nasso"
git config --global user.email "domenico.nasso@sourcesense.com"
git config --global init.defaultBranch master
```

Registrazione del terminale nel file della prova (si chiude con `exit`):

```sh
script -faq sessione-p1.txt
```

## 2. Repository e commit di base

```sh
mkdir p1
cd p1
git init
vim testMerge1          # un file con cinque righe
git add .
git commit -m "Commit 1, prima di creare i due branch."
```

Il primo `git commit` non ha funzionato: il file non era ancora stato aggiunto con `git add`.

## 3. I due rami

```sh
git branch test1
```

`git branch` crea il ramo ma non ci sposta: la modifica fatta subito dopo era rimasta su `master`, non committata. Una modifica non committata non appartiene a nessun ramo e segue `git switch`. Dopo aver controllato con `git status` e `git log --oneline --graph --all`:

```sh
git switch test1
git add .
git commit -m "Branch 1, prima modifica"    # riga 3: MODIFICA BRANCH "test1"
git switch master
```

Il primo merge è stato un *fast-forward*: su `master` non c'era ancora un commit suo, quindi Git ha solo spostato l'etichetta `master` in avanti, senza conflitto. Tornato indietro con:

```sh
git reset --hard 9f182c7
```

Poi la modifica diversa della stessa riga su `master`:

```sh
vim testMerge1          # riga 3: modifica MASTER.
git add .
git commit -m "MODIFICA MASTER."
```

## 4. Merge e conflitto

```sh
git merge test1
```

```text
Merge automatico di testMerge1 in corso
CONFLITTO (contenuto): conflitto di merge in testMerge1
Merge automatico fallito; risolvi i conflitti ed esegui il commit
del risultato.
```

Nel file:

```text
<<<<<<< HEAD
#riga di prova 3, modifica MASTER.
=======
#riga di prova 3 MODIFICA BRANCH "test1"
>>>>>>> test1
```

## 5. Risoluzione

Riga 3 riscritta a mano senza marcatori (`#riga di prova 3 RISOLUZIONE MERGE.`), poi:

```sh
git add testMerge1
git commit -m "Risoluzione conflitto."
exit
```

## 6. Risultato

```text
*   48faedf Risoluzione conflitto.
|\
| * ffa1323 Branch 1, prima modifica
* | ce30054 MODIFICA MASTER.
|/
* 9f182c7 Commit 1, prima di creare i due branch.
```

Il commit di merge ha due genitori: `ce30054` (`master`) e `ffa1323` (`test1`).

## Cosa ho capito

- **Marcatori:** sopra `=======` c'è la versione del ramo su cui sono (`HEAD`, cioè `master`), sotto quella del ramo che unisco (`test1`).
- **`HEAD`:** indica dove mi trovo; il file `.git/HEAD` contiene `ref: refs/heads/master`.
- **Merge a metà:** Git lo sa perché esiste `.git/MERGE_HEAD`, che contiene il secondo genitore.
- **Genitori:** prima `master`, il ramo da cui ho lanciato il merge, poi `test1`.
