# Libro di testo – DevOps Academy

Lezioni teoriche scritte man mano che affrontiamo gli argomenti.
Ogni capitolo cresce nel tempo: le aggiunte sono annotate nella sua sezione "Cronologia".

Il libro raccoglie **tutto** quello che abbiamo trattato: le lezioni, le spiegazioni nate dalle mie domande e la teoria scoperta nei lab a problemi di [`studio/`](../../studio/README.md) (lo scripting nel capitolo 09). Ogni capitolo ha la stessa struttura: obiettivi, prerequisiti, teoria dal basso livello con output reali della VM, comandi di riferimento, errori comuni, collegamento con l'EX200, esercizi e domande di autoverifica **senza soluzioni**, fonti e cronologia.

**Versione PDF:** [`pdf/libro-devops-academy.pdf`](pdf/libro-devops-academy.pdf), con tutti i capitoli uniti, solo scale di grigi. Si rigenera con `sh docs/libro/pdf/genera-pdf.sh` (servono `pandoc` e `typst`).

**Glossario:** [`glossario.md`](glossario.md) ([PDF](pdf/glossario.pdf)), tutti i termini incontrati nelle sessioni, con il nome, cosa indicano e dove li abbiamo visti. Si aggiorna a ogni sessione e il PDF si rigenera con lo stesso script. Per l'inglese delle pagine `man` c'è anche il [glossario dell'inglese tecnico](../glossario/inglese-tecnico-man.md).

Stato: da scrivere · in corso · completo

## Parte I – Track 1: Linux System Administration & Networking

| # | Capitolo | Stato | Obiettivi EX200 |
|---|---|---|---|
| 01 | Introduzione a Linux e al software libero (GNU, kernel, distribuzioni, licenze) | da scrivere | — |
| 02 | Architettura di un sistema Linux (hardware, kernel, user space, system call) | da scrivere | — |
| 03 | [La shell e gli strumenti essenziali (redirezioni, pipe, grep, regex, archivi, documentazione, find)](03-shell-strumenti-essenziali.md) | in corso | Strumenti essenziali |
| 04 | [Il file system: gerarchia FHS, inode, file, hard link e link simbolici](04-file-system-inode-link.md) | in corso | Strumenti essenziali |
| 05 | [Permessi: rwx, ugo, umask, SUID/SGID/sticky bit](05-permessi.md) | in corso | Strumenti essenziali, Sicurezza, File system |
| 06 | Vim | da scrivere | Strumenti essenziali |
| 07 | [Gestione dei pacchetti: rpm, dnf, repository](07-gestione-pacchetti.md) | in corso | Deploy e manutenzione |
| 08 | [Utenti, gruppi, password e sudo](08-utenti-gruppi-password.md) | in corso | Utenti e gruppi |
| 09 | [Scripting Bash: come bash legge una riga, variabili, espansioni, processi, script](09-scripting-bash.md) | in corso | Script shell |
| 10 | Processi, segnali e priorità | da scrivere | Sistema in esecuzione |
| 11 | systemd: unit, servizi, target | da scrivere | Sistema in esecuzione, Deploy |
| 12 | Il processo di boot, GRUB e il recupero del sistema | da scrivere | Sistema in esecuzione, Deploy |
| 13 | Log: journald e rsyslog | da scrivere | Sistema in esecuzione |
| 14 | [Storage: dischi, partizioni, LVM, swap](14-storage-dischi-partizioni-lvm.md) | in corso | Storage locale |
| 15 | File system e mount: ext4, xfs, vfat, fstab, UUID | da scrivere | File system |
| 16 | [Fondamenti di networking: TCP/IP, subnetting, DNS, porte, HTTP e curl](16-fondamenti-networking.md) | in corso | Networking |
| 17 | Networking su RHEL/Rocky: NetworkManager, nmcli, hostname | da scrivere | Networking |
| 18 | [Firewall: firewalld](18-firewalld.md) | in corso | Networking, Sicurezza |
| 19 | [SSH e trasferimento sicuro dei file](19-ssh.md) | in corso | Strumenti essenziali, Sicurezza |
| 20 | NFS e autofs | da scrivere | File system |
| 21 | Pianificazione: cron, at, timer systemd | da scrivere | Deploy e manutenzione |
| 22 | Sincronizzazione dell'ora: chrony | da scrivere | Deploy e manutenzione |
| 23 | Tuning: tuned | da scrivere | Sistema in esecuzione |
| 24 | SELinux | da scrivere | Sicurezza |
| 25 | Container con Podman | da scrivere | Container (da verificare sugli obiettivi attuali) |
| 26 | Git | da scrivere | — (richiesto dall'Academy) |
| 27 | [Vagrant e Docker](27-vagrant-docker.md) | in corso | — (DevOps Contest) |

## Appendici

| # | Appendice | Stato |
|---|---|---|
| A | Come è fatto l'esame EX200 e come prepararsi | da scrivere |
| B | Preparazione del laboratorio (VM, snapshot, rete tra VM) | da scrivere |
