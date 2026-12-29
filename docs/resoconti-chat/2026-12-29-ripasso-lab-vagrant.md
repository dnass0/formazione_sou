# Resoconto – 2026-12-29 – Ripasso e lab track1Vagrant

Continua la chat del [28/12](2026-12-28-ripasso-lab-vagrant.md).

## Di cosa abbiamo parlato

1. Ripasso quotidiano sulle lezioni 01-04 di track1Vagrant: 5 ✅, 5 ◐, 2 ❌ ([diario](../ripasso/2026-12.md)).
2. Lezione 04 di track1Vagrant: domande del «Dopo». 
3. Lezione 05 (`ping_pong`), problemi 1 e 2: partita funzionante (9 su 9) e collaudo da macchine nuove (8 su 8). Lab track1Vagrant concluso.
4. Rifinitura di `ping_pong`: `start.sh`, il via comune ai due nodi, README rivisto, RAM dei nodi a 1 GiB, controllo che l'altro nodo abbia chiuso prima di accendere. Collaudo finale 8 su 8, passaggi a 62, 60, 60, 60 secondi.

## Concetti spiegati

- Provisioner `file`, unit di systemd, etichetta SELinux dopo `mv`, turni con l'orologio: [Capitolo 34, §17](../libro/34-vagrant-docker.md#17-un-proprio-script-come-servizio).

## Decisioni prese

- Uno script per nodo, minuti pari e dispari, nessun nodo comanda l'altro.

## File creati o modificati

- `studio/lab/track1Vagrant/palestra/l05/`: `Vagrantfile`, `provision.sh`, `pingpong.sh`, `pingpong.service`, `start.sh`, `README.md`.
- `esercizi/devOpsContest/`: copie di `devops_everywhere` (l02) e `ping_pong` (l05) per i tutor.
- `README.md` del repo: sezione «DevOps Contest», cartella nuova nell'albero, elenco dei capitoli aggiornato.
- Capitolo 34, diari delle lezioni 04 e 05, registro e diario del ripasso, piano di studio.

## Cose che devo fare io

- [x] Ripasso quotidiano del 29/12
- [ ] Ripasso settimanale (21–24/12), mensile e recupero
- [x] Lezione 04: domande del «Dopo»
- [x] Lezione 05 (`ping_pong`), problema 1
- [x] Lezione 05, problema 2 (collaudo da zero)
- [ ] Lezione 05: domande del «Dopo»; rileggere il `README.md`; consegna
- [ ] Seconda versione di `ping_pong`: senza orologio, con le attese, turni di 60 secondi precisi (idea mia)
- [ ] Lezione 02: domande del «Dopo»; rileggere il `README.md`; consegna del progetto

## Domande aperte / da riprendere

- Quelle dei resoconti del [28/12](2026-12-28-ripasso-lab-vagrant.md) e del [22/12](2026-12-22-ripasso.md).
