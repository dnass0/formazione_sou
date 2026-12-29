# formazione_sou – DevOps Academy

Repository del mio percorso nella **DevOps Academy di Sourcesense**: 6 mesi full-time, iniziata il **15/10/2026**.

Qui raccolgo note, lezioni, esercizi e report settimanali. La parte più importante è la **Track 1 – Linux System Administration & Networking**, che si chiude con un esame verso **metà gennaio 2027**. Come obiettivo personale studio per arrivare al livello dell'esame **Red Hat EX200 (RHCSA)**.

---

## Struttura del repository

```
formazione_sou/
├── README.md              ← questo file
├── PIANO_STUDIO.md        ← piano di studio e checklist degli argomenti
├── CLAUDE.md              ← istruzioni per Claude, usato come "professore"
├── .gitignore
├── docs/
│   ├── README.md          ← indice della documentazione
│   ├── libro/             ← libro di testo, un capitolo per argomento
│   │   ├── glossario.md   ← tutti i termini incontrati, aggiornato a ogni sessione
│   │   ├── comandi.md     ← manuale dei comandi usati, con opzioni, esempi ed errori
│   │   └── pdf/           ← PDF del libro, del glossario e del manuale, con lo script che li genera
│   ├── ripasso/           ← ripasso a intervalli: metodo, registro degli argomenti, diario del mese
│   ├── resoconti/         ← i miei report settimanali per l'Academy
│   ├── resoconti-chat/    ← resoconto di ogni sessione di studio con Claude
│   ├── test/              ← test d'ingresso, quiz e simulazioni, con l'esito
│   ├── glossario/         ← inglese tecnico delle pagine man
│   └── vagrant/           ← materiale di riferimento per il lab track1Vagrant
├── studio/
│   ├── README.md          ← come si usano lezioni e kit
│   ├── lezioni/
│   │   ├── scripting/     ← 24 lezioni di scripting bash a problemi, più gli allenamenti
│   │   ├── adminLinux/    ← 15 lezioni veloci di comandi sulla Rocky Linux Admin Guide
│   │   ├── gitPractice/   ← cinque esercizi Git: i quattro dell'Academy e il Bonus sui due remote
│   │   ├── reti/          ← 25 moduli in due tappe, dal filo Ethernet ai servizi
│   │   └── track1Vagrant/ ← 5 lezioni su Vagrant e Docker per il DevOps Contest
│   └── lab/
│       ├── scripting/     ← kit: prepara.sh, verifica.sh e palestra/ con i miei script
│       ├── adminLinux/    ← kit dello stesso tipo, con correttore anche sullo stato del sistema
│       ├── gitPractice/   ← kit con correttore sullo stato dei repository
│       ├── reti/          ← kit e Vagrantfile della VM «reti», dove gira il lab
│       └── track1Vagrant/ ← kit da usare sul Mac, con Vagrant e VirtualBox
└── esercizi/
    ├── altro/
    │   ├── esercizio_bonus_Paolo.md   ← awk, grep e sed in pipe su un CSV
    │   ├── rubrica.csv                ← dati di prova dell'esercizio bonus
    │   └── step7-pdf.md               ← soluzioni dei due PDF dello Step 7
    ├── devOpsContest/                 ← i due progetti Vagrant del DevOps Contest
    │   ├── devops_everywhere/         ← una macchina che mostra questo repository in una pagina web
    │   └── ping_pong/                 ← due macchine e un container che passa dall'una all'altra
    └── extras/
        ├── bash/                      ← esercizi extra e corretti, regex, port scanner, script e immagini
        └── git/                       ← i cinque esercizi Git (p1, p2, p3, pBonus; p4 da fare)
```

| Percorso | Cosa contiene |
|---|---|
| [`PIANO_STUDIO.md`](PIANO_STUDIO.md) | Piano dell'Academy (step della Track 1) e piano personale (EX200, laboratorio, calendario), con le checklist dei progressi |
| [`docs/README.md`](docs/README.md) | Indice di tutta la documentazione e cronologia delle sessioni |
| [`docs/libro/`](docs/libro/README.md) | Lezioni teoriche in stile libro di testo, dal basso livello (kernel, file system, processi) fino ai comandi |
| [`docs/libro/glossario.md`](docs/libro/glossario.md) | Glossario di tutti i termini incontrati: origine del nome, cosa indica, dove l'ho incontrato ([PDF](docs/libro/pdf/glossario.pdf)) |
| [`docs/libro/comandi.md`](docs/libro/comandi.md) | Manuale dei comandi usati finora: opzioni in ordine di utilità, esempi eseguiti, errori da non rifare ([PDF](docs/libro/pdf/comandi.pdf)) |
| [`docs/ripasso/`](docs/ripasso/README.md) | Ripasso a intervalli: registro degli errori per area (Linux, Scripting, Reti) e per argomento, con livelli e scadenze |
| [`docs/resoconti/`](docs/resoconti/) | Report settimanali inviati all'Academy |
| [`docs/resoconti-chat/`](docs/resoconti-chat/) | Cosa è stato fatto in ogni sessione: concetti, esercizi, errori, cose in sospeso |
| [`docs/test/`](docs/test/) | Test con le mie risposte e la valutazione di ciascuna |
| [`docs/glossario/`](docs/glossario/inglese-tecnico-man.md) | Parole inglesi frequenti nelle pagine `man` e metodo per leggerle |
| [`studio/`](studio/README.md) | I cinque lab a problemi ([scripting](studio/lezioni/scripting/00-percorso.md), [AdminLinux](studio/lezioni/adminLinux/00-percorso.md), [gitPractice](studio/lezioni/gitPractice/00-percorso.md), [reti](studio/lezioni/reti/00-percorso.md), [track1Vagrant](studio/lezioni/track1Vagrant/00-percorso.md)): lezioni, kit e palestra |
| [`esercizi/`](esercizi/) | Esercizi svolti: extra di [Bash](esercizi/extras/bash/) e di [Git](esercizi/extras/git/), [altro](esercizi/altro/) (esercizio bonus, Step 7), [DevOps Contest](esercizi/devOpsContest/) (`devops_everywhere`, `ping_pong`) |

---

## DevOps Contest

I due progetti sono in [`esercizi/devOpsContest/`](esercizi/devOpsContest/). Ogni cartella è completa: contiene il `Vagrantfile`, gli script e un README con le istruzioni.

| Progetto | Cosa fa | Come si avvia |
|---|---|---|
| [`devops_everywhere`](esercizi/devOpsContest/devops_everywhere/README.md) | Una macchina Rocky Linux mostra i commit e i file di questo repository in una pagina web, con gitweb | `vagrant up` |
| [`ping_pong`](esercizi/devOpsContest/ping_pong/README.md) | Due macchine Rocky Linux con Docker: il container `ealen/echo-server` gira su una sola alla volta e cambia macchina ogni 60 secondi | `bash start.sh` |

Servono Vagrant e VirtualBox. I comandi si lanciano dalla cartella del progetto.

---

## Il libro di testo

Ogni argomento affrontato diventa un capitolo, con la stessa struttura:
- obiettivi e prerequisiti;
- teoria, con esempi di output reali della VM letti riga per riga;
- comandi e file di riferimento;
- errori comuni;
- collegamento con gli obiettivi EX200;
- esercizi e domande di autoverifica, senza soluzioni;
- fonti e cronologia delle aggiunte.

Capitoli già iniziati (l'elenco completo, con lo stato, è in [`docs/libro/README.md`](docs/libro/README.md)):

| # | Capitolo | Argomenti principali |
|---|---|---|
| 03 | [La shell e gli strumenti essenziali](docs/libro/03-shell-strumenti-essenziali.md) | file descriptor, `/proc`, redirezioni, pipe, `grep` e regex, archivi e compressione, documentazione locale, `awk`, `sed` |
| 04 | [Il file system: inode e link](docs/libro/04-file-system-inode-link.md) | blocchi, inode, directory e voci di directory, hard link e link simbolici, cancellazione e recupero, date e `relatime`, dettagli di XFS |
| 05 | [I permessi](docs/libro/05-permessi.md) | `rwx`, `chmod`, `umask`, proprietario e gruppo, bit speciali |
| 07 | [Gestione dei pacchetti](docs/libro/07-gestione-pacchetti.md) | pacchetti e repository, nome completo (NEVRA), metadati, `dnf provides` |
| 08 | [Utenti, gruppi e password](docs/libro/08-utenti-gruppi-password.md) | `passwd` e `chpasswd`, `/etc/shadow`, hash e cifratura |
| 09 | [Scripting Bash](docs/libro/09-scripting-bash.md) | come Bash legge una riga, virgolette, variabili, parametri, sostituzione di comando, test |
| 14 | [Storage: dischi, partizioni, LVM](docs/libro/14-storage-dischi-partizioni-lvm.md) | dispositivi a blocchi, numeri major e minor, `lsblk` |
| 16 | [Fondamenti di networking](docs/libro/16-fondamenti-networking.md) | indirizzi e maschera, porte, connessione TCP, HTTP e `curl`, `nc` |
| 25 | [Firewall: firewalld](docs/libro/25-firewalld.md) | rifiutare e scartare, aprire un servizio, inoltrare una porta |
| 26 | [SSH](docs/libro/26-ssh.md) | coppia di chiavi, `ssh-agent`, `known_hosts` |
| 34 | [Vagrant e Docker](docs/libro/34-vagrant-docker.md) | box, `Vagrantfile`, provisioner, immagini e container, più macchine, servizio systemd |

---

## Laboratorio

- **VM Rocky Linux 9** (compatibile con RHEL) su VirtualBox, con un disco virtuale da 20 GB: `/boot/efi`, `/boot` e LVM con `/` e swap. File system XFS.
- Accesso dal Mac via SSH con port forwarding (`127.0.0.1`, porta 2222) e autenticazione a chiave.
- Regola di studio: prima `man`, `info`, `--help` e `/usr/share/doc`, come all'esame EX200, dove non c'è internet.

---

## Come è prodotto il materiale

- **Scritti da me:** i report settimanali (`docs/resoconti/`), le soluzioni degli esercizi (`esercizi/`), le risposte ai test e la checklist del piano di studio.
- **Scritti con Claude (Anthropic), usato come professore:** il libro di testo (`docs/libro/`), i resoconti delle sessioni (`docs/resoconti-chat/`), le domande dei test, il glossario e il manuale dei comandi.

Claude segue le regole di [`CLAUDE.md`](CLAUDE.md): non risolve gli esercizi al posto mio, dà aiuti graduali (prima il *cosa*, poi un indizio, solo alla fine la spiegazione completa), fa domande per verificare che ho capito e non scrive i report settimanali.

---

## Flusso di lavoro con Git

Il repository è versionato con Git e pubblicato su GitHub. Il ciclo di ogni giorno:

```
git status                          # cosa è cambiato
git add .                           # prepara le modifiche (staging area)
git commit -m "Cosa è cambiato"     # salva una "fotografia" nella storia
git push                            # invia i commit a GitHub
```

Il file [`.gitignore`](.gitignore) esclude i file del Finder del Mac (`.DS_Store`) e le impostazioni locali di Claude Code.
