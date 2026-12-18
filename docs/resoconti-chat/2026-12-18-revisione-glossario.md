# Resoconto – 2026-12-18 – Glossario (etimologie e recupero) e ripasso quotidiano

## Di cosa abbiamo parlato

1. Controllo richiesto da te: la regola dell'etimologia profonda (risalire al latino o al greco quando l'origine è attestata) non era più applicata con costanza nelle voci del glossario aggiunte dal 07/12 in poi. Ho rivisto la riga «Nome» di tutte le voci.
2. Domanda: perché manca *firmware* nel glossario? Il glossario è nato il 27/11 e i termini delle sessioni precedenti non erano mai entrati. Recupero (100 voci nuove: file system e inode, dischi e avvio, shell e testo, pacchetti, utenti e password, Git, rete), poi righe «Manuale» verificate sulla VM. Prevenzione: a fine sessione confronto resoconto ↔ glossario.
3. Ripasso quotidiano sul 17/12 (lab track1Vagrant, spiegazioni del ripasso del 17/12), più la domanda a distanza (10/12) e tre extra: 7 ✅, 5 ◐, 0 ❌. Dettaglio nel [diario di dicembre](../ripasso/2026-12.md).

## Concetti spiegati

- Etimologie e termini recuperati: [glossario](../libro/glossario.md).
- `$$` in una sottoshell resta il PID della shell principale (copiato da `fork()`, senza `execve()`); `bash prova` è un processo nuovo. Esperimento `( echo $$ )` sul Mac. `man bash` › *Special Parameters*, riga 776: [Capitolo 09, §8.1](../libro/09-scripting-bash.md).
- Il file `.vagrant/machines/default/virtualbox/id` (UUID) lega il progetto alla VM; senza, `not created` e `vagrant up` crea una seconda VM; con un UUID scaduto Vagrant 2.4.9 svuota la cartella della macchina (letto nel codice): [Capitolo 27](../libro/27-vagrant-docker.md).
- `awk`: record (`RS`, a capo) e campi (`FS`, spazi): [Capitolo 03, §8](../libro/03-shell-strumenti-essenziali.md).
- `systemctl enable` legge `WantedBy=` e crea un link in `multi-user.target.wants/`; non apre porte.
- Allineamento: partizione al settore 1 → read-modify-write; 2048 × 512 = 1 MiB: [Capitolo 14, §7](../libro/14-storage-dischi-partizioni-lvm.md).

## Decisioni prese

- Nella riga «Nome» si dice esplicitamente quando una parola è germanica (e quindi ci si ferma) o quando l'origine è incerta.

## File creati o modificati

- `docs/libro/glossario.md`: circa 90 righe «Nome» completate; corretti *apropos* (latino *ad propositum*, non greco) e *Vagrant* (origine incerta); aggiunta la riga «Nome» a redirezione ambigua, virgolette doppie e singole, `$`; legenda e Cronologia aggiornate.
- `docs/libro/glossario.md`: 100 voci recuperate, con righe «Manuale» verificate sulla VM.
- `docs/libro/pdf/` e `docs/libro/latex/`: PDF rigenerati.
- `docs/ripasso/2026-12.md`, `docs/ripasso/argomenti.md`: quotidiano del 18/12; due argomenti nuovi (script senza shebang e `$$`; `.vagrant/` e UUID); schema «nomi simili confusi» a 12.

## Cose che devo fare io

- [ ] Rileggere il glossario (anche le 100 voci nuove) e segnalarmi ciò che non ti convince.
- [x] Ripasso quotidiano del 18/12
- [ ] Ripasso settimanale, mensile e recupero (in sospeso dal 14/12, rimandati anche oggi)
- [x] Ordine alfabetico del glossario (sistemato)

## Domande aperte / da riprendere

- `vagrant halt` forzato dopo 60 s (17/12): secondo te la VM era ancora in avvio; si lascia, e si verifica (`vagrant halt --debug`, `journalctl`) solo se ricapita.
- Lezione 04 di track1Vagrant (due VM): controllare allora che la correzione delle porte regga.
- Issue #1 (glossario per argomenti); scelta fra PDF Typst e LaTeX.
- Idea «fantasiosa» per la lezione 02 (`devops_everywhere`), da scegliere.
