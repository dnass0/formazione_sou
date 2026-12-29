# Documentazione – DevOps Academy

Tutto il materiale prodotto durante lo studio.

## Contenuto

| Percorso | Cosa contiene |
|---|---|
| [`libro/`](libro/README.md) | Libro di testo: lezioni teoriche per argomento |
| [`libro/glossario.md`](libro/glossario.md) | Glossario dei termini incontrati, aggiornato a ogni sessione ([PDF](libro/pdf/glossario.pdf)) |
| [`libro/comandi.md`](libro/comandi.md) | Manuale dei comandi usati finora: a cosa servono, opzioni, esempi, errori da non rifare ([PDF](libro/pdf/comandi.pdf)) |
| [`resoconti-chat/`](resoconti-chat/) | Resoconto di ogni chat con Claude, in ordine di data (elenco qui sotto): cosa abbiamo fatto, concetti, decisioni, domande aperte |
| [`resoconti/`](resoconti/) | I miei report settimanali per l'Academy (scritti da me: Claude li rilegge soltanto) |
| [`ripasso/`](ripasso/README.md) | Ripasso a intervalli: metodo, registro degli argomenti ([argomenti.md](ripasso/argomenti.md)) e diario del mese |
| [`test/`](test/) | Test, quiz e simulazioni, con l'esito delle risposte |
| [`glossario/`](glossario/inglese-tecnico-man.md) | Glossario dell'inglese tecnico delle pagine `man` |
| [`vagrant/`](vagrant/vagrantfile-di-partenza.md) | Materiale di riferimento per il lab track1Vagrant: il `Vagrantfile` di partenza con i commenti |

Fuori da `docs/`:
- il piano di studio è in [`PIANO_STUDIO.md`](../PIANO_STUDIO.md);
- i lab a problemi sono in [`studio/`](../studio/README.md): il [lab di scripting](../studio/lezioni/scripting/00-percorso.md) (24 lezioni) il lab veloce di comandi [AdminLinux](../studio/lezioni/adminLinux/00-percorso.md) (15 lezioni) il lab veloce [gitPractice](../studio/lezioni/gitPractice/00-percorso.md) (cinque esercizi Git: i quattro dell'Academy e il Bonus) il [lab di reti](../studio/lezioni/reti/00-percorso.md) (25 moduli in due tappe, nella VM «reti») e il mini lab [track1Vagrant](../studio/lezioni/track1Vagrant/00-percorso.md) (5 lezioni, Vagrant e Docker per il DevOps Contest), ciascuno con lezioni in `studio/lezioni/` e kit in `studio/lab/`;
- gli esercizi svolti sono in [`esercizi/`](../esercizi/): extra di [Bash](../esercizi/extras/bash/) e di [Git](../esercizi/extras/git/), [DevOps Contest](../esercizi/devOpsContest/) (`devops_everywhere`, `ping_pong`), [altro](../esercizi/altro/) (esercizio bonus, Step 7);
- la presentazione del repository è nel [`README.md`](../README.md) principale.

## Resoconti delle chat

| Data | Argomento |
|---|---|
| 16/11/2026 | [Organizzazione del percorso e piano di studio](resoconti-chat/2026-11-16-organizzazione-piano.md) |
| 16/11/2026 | [Test d'ingresso settimana 6 (seguito)](resoconti-chat/2026-11-16-test-ingresso-2.md) |
| 17/11/2026 | [Esercizi del capitolo 04 (inode e link)](resoconti-chat/2026-11-17-esercizi-cap04.md) |
| 18/11/2026 | [Capitolo 04: date, hard link tra file system, com'è fatta una directory](resoconti-chat/2026-11-18-file-system-directory.md) |
| 19/11/2026 | [Lezione sui file system](resoconti-chat/2026-11-19-lezione-file-system.md) |
| 25/11/2026 | [Lezione sui file system: dal campo `Device:` alle partizioni](resoconti-chat/2026-11-25-partizioni.md) |
| 26/11/2026 | [Confronto con la Rocky Linux Admin Guide (cap. 8)](resoconti-chat/2026-11-26-confronto-admin-guide.md) |
| 26/11/2026 | [Integrazione delle lezioni di scripting a problemi](resoconti-chat/2026-11-26-lezioni-scripting.md) |
| 27/11/2026 | [Lab di scripting: lezione 01](resoconti-chat/2026-11-27-lab-scripting-01.md) |
| 30/11/2026 | [Creazione del lab AdminLinux](resoconti-chat/2026-11-30-lab-adminlinux.md) |
| 30/11/2026 | [Lab di scripting: lezione 01 (seguito)](resoconti-chat/2026-11-30-lab-scripting-01-2.md) |
| 01/12/2026 | [Esercitazioni Step 5–7: due VM, utenti, permessi](resoconti-chat/2026-12-01-esercitazioni-step5-7.md) |
| 03/12/2026 | [Ripasso generale sulla Rocky Admin Guide (interrogazione)](resoconti-chat/2026-12-03-ripasso-admin-guide.md) |
| 03/12/2026 | [Lab di scripting: lezione 01, riga 14](resoconti-chat/2026-12-03-lab-scripting-01.md) |
| 07/12/2026 | [Lab di scripting: lezione 01, domande «Dopo»](resoconti-chat/2026-12-07-lab-scripting-01.md) |
| 10/12/2026 | [Esercitazioni Step 5: verso il port scanner](resoconti-chat/2026-12-10-esercitazioni-step5.md) |
| 14/12/2026 | [Ripasso quotidiano](resoconti-chat/2026-12-14-ripasso.md) |
| 14/12/2026 | [Esercitazioni Step 6 e 7: scadenze, utenti, chiavi, permessi](resoconti-chat/2026-12-14-esercitazioni-step6-7.md) |
| 15/12/2026 | [Esercitazioni Step 7: `15-soluzioni.pdf` e `find`](resoconti-chat/2026-12-15-esercitazioni-step7.md) |
| 16/12/2026 | [Step 8: Script Coding Mirroring, script 1 e 2](resoconti-chat/2026-12-16-step8-scmirroring.md) |
| 16/12/2026 | [Creazione del mini lab track1Vagrant](resoconti-chat/2026-12-16-lab-track1vagrant.md) |
| 16/12/2026 | [Libro: permessi, SSH e `find`; avvio del lab track1Vagrant](resoconti-chat/2026-12-16-libro-permessi-ssh-find.md) |
| 17/12/2026 | [Ripasso quotidiano e avvio del lab track1Vagrant](resoconti-chat/2026-12-17-ripasso.md) |
| 17/12/2026 | [Creazione del lab gitPractice](resoconti-chat/2026-12-17-lab-gitpractice.md) |
| 18/12/2026 | [Glossario (etimologie e recupero) e ripasso quotidiano](resoconti-chat/2026-12-18-revisione-glossario.md) |
| 18/12/2026 | [Lab track1Vagrant, lezione 01, problema 2](resoconti-chat/2026-12-18-lab-track1vagrant.md) |
| 18/12/2026 | [Progettazione del lab di reti (grill-me)](resoconti-chat/2026-12-18-progettazione-lab-reti.md) |
| 18/12/2026 | [Ripresa di trap e wait (Step 8, script 7)](resoconti-chat/2026-12-18-trap-scmirroring.md) |
| 21/12/2026 | [Collaudi del lab di reti](resoconti-chat/2026-12-21-collaudi-lab-reti.md) |
| 21/12/2026 | [Ripasso quotidiano](resoconti-chat/2026-12-21-ripasso.md) |
| 22/12/2026 | [Collaudi del lab di reti, moduli 19-25: collaudo chiuso](resoconti-chat/2026-12-22-collaudi-lab-reti.md) |
| 22/12/2026 | [Ripasso quotidiano e settimanale, lab track1Vagrant](resoconti-chat/2026-12-22-ripasso.md) |
| 24/12/2026 | [Ripasso quotidiano](resoconti-chat/2026-12-24-ripasso.md) |
| 28/12/2026 | [Ripasso quotidiano, lab track1Vagrant](resoconti-chat/2026-12-28-ripasso-lab-vagrant.md) |
| 28/12/2026 | [Creazione del manuale dei comandi](resoconti-chat/2026-12-28-manuale-comandi.md) |
| 29/12/2026 | [Ripasso quotidiano, lab track1Vagrant](resoconti-chat/2026-12-29-ripasso-lab-vagrant.md) |
