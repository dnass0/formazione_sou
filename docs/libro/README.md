# Libro di testo – DevOps Academy

Lezioni teoriche scritte man mano che affrontiamo gli argomenti.
Ogni capitolo cresce nel tempo: le aggiunte sono annotate nella sua sezione "Cronologia".

**Versione PDF:** [`pdf/libro-devops-academy.pdf`](pdf/libro-devops-academy.pdf), con tutti i capitoli uniti, solo scale di grigi. Si rigenera con `sh docs/libro/pdf/genera-pdf.sh` (servono `pandoc` e `typst`).

**Glossario:** [`glossario.md`](glossario.md) ([PDF](pdf/glossario.pdf)), tutti i termini incontrati nelle sessioni, con il nome, cosa indicano e dove li abbiamo visti. Si aggiorna a ogni sessione e il PDF si rigenera con lo stesso script.

Stato: ⬜ da scrivere · 🟨 in corso · ✅ completo

## Parte I – Track 1: Linux System Administration & Networking

| # | Capitolo | Stato | Obiettivi EX200 |
|---|---|---|---|
| 01 | Introduzione a Linux e al software libero (GNU, kernel, distribuzioni, licenze) | ⬜ | — |
| 02 | Architettura di un sistema Linux (hardware, kernel, user space, system call) | ⬜ | — |
| 03 | [La shell e gli strumenti essenziali (redirezioni, pipe, grep, regex, archivi, documentazione)](03-shell-strumenti-essenziali.md) | 🟨 | Strumenti essenziali |
| 04 | [Il file system: gerarchia FHS, inode, file, hard link e link simbolici](04-file-system-inode-link.md) | 🟨 | Strumenti essenziali |
| 05 | Permessi: rwx, ugo, umask, SUID/SGID/sticky bit | ⬜ | Strumenti essenziali, Sicurezza, File system |
| 06 | Vim | ⬜ | Strumenti essenziali |
| 07 | [Gestione dei pacchetti: rpm, dnf, repository](07-gestione-pacchetti.md) | 🟨 | Deploy e manutenzione |
| 08 | [Utenti, gruppi, password e sudo](08-utenti-gruppi-password.md) | 🟨 | Utenti e gruppi |
| 09 | Scripting Bash | ⬜ | Script shell |
| 10 | Processi, segnali e priorità | ⬜ | Sistema in esecuzione |
| 11 | systemd: unit, servizi, target | ⬜ | Sistema in esecuzione, Deploy |
| 12 | Il processo di boot, GRUB e il recupero del sistema | ⬜ | Sistema in esecuzione, Deploy |
| 13 | Log: journald e rsyslog | ⬜ | Sistema in esecuzione |
| 14 | [Storage: dischi, partizioni, LVM, swap](14-storage-dischi-partizioni-lvm.md) | 🟨 | Storage locale |
| 15 | File system e mount: ext4, xfs, vfat, fstab, UUID | ⬜ | File system |
| 16 | Fondamenti di networking: TCP/IP, subnetting, DNS, porte | ⬜ | Networking |
| 17 | Networking su RHEL/Rocky: NetworkManager, nmcli, hostname | ⬜ | Networking |
| 18 | Firewall: firewalld | ⬜ | Networking, Sicurezza |
| 19 | SSH e trasferimento sicuro dei file | ⬜ | Strumenti essenziali, Sicurezza |
| 20 | NFS e autofs | ⬜ | File system |
| 21 | Pianificazione: cron, at, timer systemd | ⬜ | Deploy e manutenzione |
| 22 | Sincronizzazione dell'ora: chrony | ⬜ | Deploy e manutenzione |
| 23 | Tuning: tuned | ⬜ | Sistema in esecuzione |
| 24 | SELinux | ⬜ | Sicurezza |
| 25 | Container con Podman | ⬜ | Container (da verificare sugli obiettivi attuali) |
| 26 | Git | ⬜ | — (richiesto dall'Academy) |

## Appendici

| # | Appendice | Stato |
|---|---|---|
| A | Come è fatto l'esame EX200 e come prepararsi | ⬜ |
| B | Preparazione del laboratorio (VM, snapshot, rete tra VM) | ⬜ |
