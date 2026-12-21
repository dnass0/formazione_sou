# Esercizio Git 4 – Vince l'altro ramo

**Obiettivo:** nel repository `p4`, `master` e `feature` hanno cambiato tutti e due `config.ini`. Fare il merge di `feature` in `master` con un solo comando, senza conflitti da risolvere a mano: dove i due rami non sono d'accordo vince `feature`, il resto del lavoro di `master` resta.

Ambiente: VM Rocky Linux, Git 2.52, cartella `studio/lab/gitPractice/palestra/l01/p4`.

## 1. Strategia o opzione

In `man git-merge` ci sono due opzioni vicine:

- `-s <strategy>` sceglie la **strategia**, cioè l'algoritmo di merge (quello predefinito è `ort`);
- `-X <option>` (`--strategy-option`) passa un'**opzione** alla strategia, che resta `ort`.

Con l'opzione `theirs`, `ort` unisce da solo tutto quello che può e, solo nei pezzi in conflitto, sceglie la versione del ramo che sto unendo.

## 2. Il merge

Dal ramo `master`:

```sh
git merge --strategy-option=theirs feature
```

Git non si ferma: i conflitti li risolve `ort` con l'opzione `theirs`, e crea subito il commit di merge.

## 3. Risultato

```text
*   10dd01f Merge branch 'feature'
|\
| * 2360e67 Nuovo database e ascolto su tutte le interfacce
* | a0d8f23 Log dedicato al magazzino
* | 7f47520 Porta 8081 in produzione
|/
* 1a6b648 Configurazione iniziale
```

Commit di merge con due genitori: il vecchio `master` e `feature`.

## 4. Verifica

```sh
cd ..
../../verifica.sh 01 4
```

Passate 7 su 7.
