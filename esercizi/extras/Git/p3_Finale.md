# Esercizio Git 3 – Un file da cancellare dalla storia

**Obiettivo:** nel repository `p3` il file `credenziali.env`, con una password, è stato committato e poi modificato su `master` e su `devel`, e c'è una tag `v0.1` su un commit che lo contiene. Il file non deve comparire in nessun commit raggiungibile da rami e tag, e nessuna sua versione deve restare recuperabile dentro `.git`. Tutto il resto deve restare com'era. Sessione registrata in `sessione-p3.txt`.

Ambiente: VM Rocky Linux, Git 2.52, cartella `studio/lab/gitPractice/palestra/l01`.

## 1. Quali commit contengono il file

```sh
script -faq sessione-p3.txt
cd p3
git log --oneline --graph --all -- ./credenziali.env
```

Tre commit **cambiano** il file: `c6473a3` (lo crea, prima che i rami si separino), `0821387` su `master` e `60295c4` su `devel`. Ma un commit è una fotografia completa, quindi i commit che lo **contengono** sono cinque: anche `ca2d374` (tag `v0.1`) e `d6b196f`, l'ultimo di `master`.

## 2. Lo strumento

`git filter-branch` («Riscrive branch» in `git help -a`). Il manuale consiglia `git filter-repo`, ma sulla VM non è installato: non fa parte di Git.

## 3. La riscrittura

```sh
git filter-branch --index-filter 'git rm --cached --ignore-unmatch credenziali.env' --tag-name-filter cat -- --all
```

- `--index-filter`: per ogni commit lavora solo sull'indice, senza estrarre i file (più veloce di `--tree-filter`);
- `git rm --cached --ignore-unmatch`: toglie il file dall'indice, e va avanti anche se in un commit il file non c'è;
- `--tag-name-filter cat`: sposta la tag sul commit riscritto, con lo stesso nome;
- `-- --all`: riscrive tutti i rami e tutte le tag, non solo il ramo corrente.

Dopo la riscrittura `git log --all` mostrava ancora la storia vecchia: `git show-ref` ha fatto vedere i backup in `refs/original/`, che puntano ai commit vecchi.

## 4. La pulizia

Dalla sezione «CHECKLIST FOR SHRINKING A REPOSITORY» di `man git-filter-branch`, in quest'ordine:

```sh
git for-each-ref --format="%(refname)" refs/original/ | xargs -n 1 git update-ref -d
git reflog expire --expire=now --all
git gc --prune=now
```

Controllo:

```sh
git show-ref
git log --all -- credenziali.env
```

Restano solo `devel`, `master` e `v0.1`, e il log del file non stampa niente.

## 5. Verifica

```sh
cd ..
../../verifica.sh 01 3
```

Passate 11 su 11.

## Cosa ho capito

- **Hash a catena:** l'hash di un commit si calcola anche da quello del genitore, quindi riscrivere un commit vecchio cambia tutti quelli dopo.
- **Chi tiene in vita i vecchi commit:** i backup in `refs/original/`, i reflog e gli oggetti rimasti su disco.
- **Colleghi con un clone vecchio:** al `pull` la loro storia e quella del server non coincidono più.
- **Server:** il push normale viene rifiutato, perché la storia nuova non discende da quella vecchia.
- **La password va cambiata comunque:** non si sa chi l'ha già scaricata.
