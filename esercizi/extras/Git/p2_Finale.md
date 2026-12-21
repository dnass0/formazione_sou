# Esercizio Git 2 – Due remote per lo stesso progetto

**Obiettivo:** il progetto `rubrica` sta su un server (`remoti/origine.git`) e ne ho un clone in `p2`. Creare un secondo server (`remoti/secondo.git`), aggiungerlo al clone come remote `backup` e farne lo specchio esatto del primo: tutti i rami, tutte le tag, sugli stessi commit, niente di più. Sessione registrata in `sessione-p2.txt`.

Ambiente: VM Rocky Linux, Git 2.52, cartella `studio/lab/gitPractice/palestra/l01`.

## 1. Situazione di partenza

```sh
script -faq sessione-p2.txt
cd p2
git branch -a
git ls-remote
```

Il server ha 3 rami (`master`, `devel`, `feature/ricerca`) e 2 tag (`v1.0`, `v1.1`). Nel clone l'unico ramo mio è `master`: gli altri ci sono solo come rami remoti (`origin/devel`, `origin/feature/ricerca`), cioè promemoria di dove stavano sul server.

## 2. Il secondo server

```sh
cd ../remoti
git init --bare secondo.git
ls secondo.git/
ls origine.git/
```

Un repository nudo non ha cartella di lavoro: contiene solo quello che in un clone sta dentro `.git`.

## 3. Il remote `backup`

```sh
cd ../p2
git remote add backup ../remoti/secondo.git
git remote -v
```

## 4. Lo specchio

Primo tentativo, dal clone:

```sh
git push --mirror backup
git ls-remote backup
git ls-remote origin
```

Non va bene: `--mirror` manda i riferimenti del repository da cui lo lancio. Dal clone sono arrivati su `secondo.git` i `refs/remotes/origin/...`, che sul primo server non esistono, mentre `devel` e `feature/ricerca` non sono arrivati come rami.

La sorgente giusta è un repository con esattamente i riferimenti del primo server: un clone `--mirror`.

```sh
cd ..
mkdir clone
cd clone
git clone --mirror ../remoti/origine.git/
cd origine.git/
git push --mirror ../../remoti/secondo.git/
```

Il push ha cancellato i riferimenti in più (`- [deleted] origin/devel` …) e creato i rami mancanti (`* [new branch] devel -> devel` …). Adesso `git ls-remote` dà la stessa lista sui due server.

## 5. Verifica

```sh
cd ../..
../../verifica.sh 01 2
```

Passate 5 su 5.

## Cosa ho capito

- **Rami remoti:** `origin/devel` è un promemoria nel clone. Resta dov'è finché non faccio `git fetch`.
- **`--mirror`:** copia i riferimenti di chi lo lancia, con lo stesso nome. La sorgente deve quindi avere esattamente quei riferimenti.
- **Ramo cancellato sul primo server:** rifacendo lo specchio, sparisce anche dal secondo.
- **Commit fatto solo sul secondo server:** rifacendo lo specchio, si perde.
- **Tag:** un nome fisso dato a un commit, che non si sposta mai.
