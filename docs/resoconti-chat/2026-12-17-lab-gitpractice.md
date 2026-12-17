# Resoconto – 2026-12-17 – Creazione del lab gitPractice

## Di cosa abbiamo parlato
1. L'utente ha passato i quattro esercizi Git dell'Academy (merge conflict con evidenza della sessione; file da togliere da tutta la storia; merge che sovrascrive un ramo; `foo.yaml` indentato diversamente su `master` e `devel`, con la domanda «conviene evitare questi conflitti?») e ha chiesto un lab veloce chiamato `gitPractice`.
2. Creato il lab: una lezione con quattro problemi, uno per esercizio, kit `prepara.sh` / `verifica.sh` collaudato sulla VM (git 2.52) in `/tmp`, poi cancellato.
3. Presentato il problema 1; l'utente ha chiesto di aggiungere un problema 2 su due remote per lo stesso progetto (secondo remote, mirroring, altre operazioni, automazione facoltativa). Aggiunto come problema 2 (più 2s «un push, due server» e 2a «allinea.sh», facoltativi, e una lista di prove non controllate); gli altri scalano a 3, 4, 5. Nuovo collaudo: 36/36 con le soluzioni giuste; bocciati il `push --all` dal clone (mancano i rami non locali) e il `push --mirror` dal clone (porta i rami remoti), e un `allinea.sh` che non propaga riscritture e cancellazioni.

## Concetti spiegati
- Nessuno ancora: si parte dal problema 1.

## Decisioni prese
- Un'unica lezione (`01-merge-conflitti-storia.md`); il repository del problema 1 lo crea l'utente, quelli dei problemi 2–4 `prepara.sh`, con autore e date fissi.
- I repository della palestra (e `remoti/`) stanno fuori da git (`.gitignore`); le prove da consegnare (`sessione-p1.txt`, `sessione-p5.txt`, `risposte-p5.md`, `allinea.sh`) restano versionate.
- I due «server» del problema 2 sono repository nudi in cartelle locali: il correttore li può guardare e non serve internet. Lo specchio verso GitHub resta fra le prove facoltative.
- Collaudo: la soluzione giusta passa 31/31; vengono bocciati il merge senza conflitto, il `git rm` semplice, la riscrittura che lascia i riferimenti di backup, la strategia intera al posto dell'opzione, il file preso per intero durante il conflitto e i marcatori committati.

## File creati o modificati
- `studio/lezioni/gitPractice/00-percorso.md`, `01-merge-conflitti-storia.md`: il lab.
- `studio/lab/gitPractice/prepara.sh`, `verifica.sh`: il kit.
- `.gitignore`, `studio/README.md`, `docs/README.md`, `PIANO_STUDIO.md` (voce degli esercizi Git, Step 3).

## Cose che devo fare io
- [ ] Sulla VM: `git pull`, poi `cd studio/lab/gitPractice && ./prepara.sh 01`
- [ ] Problemi 1–5 del lab gitPractice (2s e 2a facoltativi)
- [ ] Ripasso settimanale, mensile e recupero (in sospeso dal 14/12)
- [ ] Scegliere fra PDF Typst e PDF LaTeX
- [ ] Installare Vagrant; lab track1Vagrant, lezione 01, problema 0

## Domande aperte / da riprendere
- Nessuna domanda dell'utente senza risposta.
- In sospeso la domanda del problema 1: con quale comando registrare la sessione in `sessione-p1.txt`, e come chiuderla.
- Sulla VM Git non ha ancora un'identità (`user.name`, `user.email`): se ne accorgerà al primo commit del problema 1.
