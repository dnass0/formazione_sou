# Piano di studio – DevOps Academy

> Inizio: **15/10/2026** · Full-time · Durata: circa 6 mesi
> **Esame Track 1 (Linux): metà gennaio 2027 circa**
> Legenda: `[ ]` da fare · `[x]` fatto · `[~]` in corso

Il piano ha due parti:

- **Parte A – Piano dell'Academy:** il programma originale, con gli step assegnati dagli istruttori (per ora solo la Track 1).
- **Parte B – Piano personale:** come lo studio, l'obiettivo EX200, il laboratorio, il materiale nostro e il calendario verso l'esame.

---

# Parte A – Piano dell'Academy

## Attività iniziali

- [x] Creare il repo GitHub `formazione_sou` e comunicare l'URL agli istruttori
- [x] Accesso a Rocket Chat (canale Academy DevOps)
- [x] Impostare la firma email
- [x] Seguire CNCF, antirez, FSF, Apache, Linux Foundation
- [x] Guardare la presentazione di Giosuè Manzo (Academy #2)
- [ ] Iniziare IT Crowd 🙂
- [x] Corso sulla sicurezza sul lavoro (29/10)

## Report settimanali

Mail "[DevOps Academy] Report Studio", ogni venerdì.

- [x] Settimana 1 · [x] Settimana 2 · [x] Settimana 3 · [x] Settimana 4 · [x] Settimana 5
- [x] Settimana 6 (`11-23-26-REPORT_6`) · [x] Settimana 7 (`11-27-26-REPORT_7`) · [x] Settimana 8 (`12-04-26-REPORT_8`) · [ ] Settimana 9

## Track 1 – Linux System Administration & Networking

### Step 1 – Libri e video corsi
- [x] Video: Introduzione Linux
- [x] Video: Architettura
- [x] Video: Installazione e Package Management (test finale non svolto: link Udemy senza accesso)
- [x] Video: Comandi Linux
- [x] Video: File System

### Step 2 – GNU/Linux e filosofia open source
- [x] Documentario Revolution OS
- [x] TED Talk di Linus Torvalds
- [x] Talk di Kat Cosgrove "Fly Me to the Moon"
- [x] Commento con le impressioni sulla pagina Confluence

### Step 3 – SysAdmin Books (Rocky Linux) e Git
- [x] Libro Rocky Linux Admin
- [x] Libro Bash
- [ ] Libro Ansible
- [ ] Feedback sui tre libri → mail agli istruttori
- [x] Pro Git, capitoli 1–3 → mail con i concetti compresi
- [ ] Corso Git su ACloudGuru (credenziali dagli istruttori)
- [x] learngitbranching.js.org
- [~] Esercizi Git (merge conflict, due remote e mirroring, rimozione di un file dalla storia, merge che sovrascrive, `foo.yaml`) → lab [gitPractice](studio/lezioni/gitPractice/00-percorso.md), creato il 17/12; problemi 1 (merge conflict), 2 (file tolto dalla storia), 3 (merge che sovrascrive) e Bonus (due remote e mirroring) fatti il 21/12
- [x] "Accenni di Networking" + To Do inviato (09/11): indirizzi disponibili con [ipcalc](https://jodies.de/ipcalc) per `10.10.0.0/16`, `10.10.10.0/24`, `10.10.10.0/32`, responso agli istruttori
- [ ] Video consigliato sul subnetting
- [ ] *Bash Beginners Guide*: tutti i capitoli, ad alto livello
- [ ] Opzionale: SRE e *Cloud Native Infrastructure* (Kris Nóva)

### Step 4 – Clean Code
- [ ] Libro *Clean Code in Python* (Mariano Anaya, Packt, seconda edizione)

### Step 4 – Studio e commento su materiale random in rete
- [x] Comprensione del comando `man` come primo strumento di supporto ai comandi *nix ([Wikipedia: Man (Unix)](https://it.wikipedia.org/wiki/Man_(Unix)))
- [x] Pausa lettura divertente: [IP over Avian Carriers](https://en.wikipedia.org/wiki/IP_over_Avian_Carriers)
- [ ] Bonus, facoltativo: *Cybersecurity Ops with Bash* (Troncone, Albing), solo per approfondire DevSecOps, avvisando prima gli istruttori
- [ ] To Do: commento con impressioni sul materiale nella pagina Confluence

### Step 5 – Esercitazioni: due VM e rete
- [x] Due VM da ISO (Rocky e Debian), senza desktop, partizioni personalizzate
- [x] Rete tra le due VM (`ping`)
- [x] Apache sulla prima VM con la pagina «Hello DevOpsTribe!», chiamata con `curl` dalla seconda (10/12)
- [x] Esercizio bonus: port scanner in Bash con `nc` ([`esercizi/extras/bash/portscanner.sh`](esercizi/extras/bash/portscanner.sh))

### Step 6 – Esercitazioni: utenti e chiavi SSH (14/12)
- [x] Scadenza delle password in `/etc/login.defs`, prima di creare gli utenti: 90 giorni, 5 di preavviso
- [x] Cinque utenti dalla riga di comando, con la stessa password
- [x] Coppia di chiavi RSA con `ssh-keygen`
- [x] Accesso al server con la chiave SSH

### Step 7 – Esercitazioni: permessi e PDF di esercizi (14–15/12)
- [x] `foo.log` con `touch`; lettura, scrittura ed esecuzione per il proprietario
- [x] Gruppo `foobar` come gruppo proprietario di `foo.log`
- [x] Esercizi di `shell_linux.pdf`
- [x] Esercizi di `15-soluzioni.pdf` (soluzioni dei due PDF in [`esercizi/altro/step7-pdf.md`](esercizi/altro/step7-pdf.md))

### Step 8 – Script Coding Mirroring (15–16/12)
Repo GitHub con gli script, versionati con Git; per ogni script un file con la spiegazione del codice (con `man` e la rete). Riferimento: [Advanced Bash-Scripting Guide](https://tldp.org/LDP/abs/html/).
- [x] Creare il repo GitHub — `scmirroring` (15/12), spiegazioni in `spiegazioni/NN.md` (15–16/12)
- [x] Example 2-1: `cleanup`, pulizia dei log in `/var/log`
- [x] Example 9-5: `am-i-root.sh`
- [x] Example 4-5: parametri posizionali
- [x] Example 4-2: assegnazione di variabili
- [x] Example 6-1: `exit` e codice di uscita
- [x] Example 37-5: rubrica con array associativo (`fetch_address.sh`)
- [x] Example 32-7: barra di avanzamento (`progress-bar2.sh`)

### Step 9 – Red Hat Certified System Administrator (RHEL9)
- [ ] Video corsi RHCSA (cartella Google Drive dell'Academy; senza accesso, scrivere agli istruttori)

### DevOps Contest
Si preparano con il mini lab [track1Vagrant](studio/lezioni/track1Vagrant/00-percorso.md) (lezioni 02 e 05).

- [x] `devops_everywhere` (semplice, fatto 28/12/2026, da consegnare): progetto Vagrant con un provisioner a scelta che configura una macchina Linux, portabile con `vagrant up`
- [x] `ping_pong` (difficile, fatto 29/12/2026, da consegnare): progetto Vagrant a due nodi con Docker; il container `ealen/echo-server` gira su un nodo alla volta e ogni 60 secondi migra sull'altro

### Track Extra – Esercizi
- [x] Esercizi 1–4 (Bash), con correzione dell'esercizio 3
- [x] Esercizi 5–6 (11/11)
- [x] Esercizio bonus di Paolo (19/11): cognomi da un CSV con `grep`, `sed` e `awk` ([`esercizi/altro/esercizio_bonus_Paolo.md`](esercizi/altro/esercizio_bonus_Paolo.md))

### Esame
- [ ] **Esame Track 1** (metà gennaio 2027)

## Tracce successive (indicative, da dettagliare dopo l'esame)

| Periodo | Track |
|---|---|
| 18/01 – 19/02 | **Track 2** – Jenkins & Ansible Ops + K8s Deploy & Quality Gate |
| 22/02 – 05/03 | **Track 3** – Configuration Management |
| 08/03 – 19/03 | **Track 4** – Supporto OpenShift 1° livello (k8s locale) |
| 22/03 – 02/04 | **Track 5** – Cloud Azure / AWS |
| 05/04 – 16/04 | **Track 6** – Cloud Native & Observability |
| 19/04 – 30/04 | **Track π** – LLM e GenAI · Track Extra / Random · OBS2.0 (opzionali) |

---

# Parte B – Piano personale

> Obiettivo per la Track 1: livello **Red Hat EX200 (RHCSA)**

## Routine settimanale

| Giorno | Mattina | Pomeriggio |
|---|---|---|
| Lun–Gio | Teoria (video, libri, man page, capitolo del libro) | Laboratorio sulle VM + note nel repo |
| Ven | Mini-simulazione cronometrata sugli argomenti della settimana | Ripasso dei punti deboli + report settimanale |

Ogni giorno:
- 15 minuti di Vim (niente altri editor nel laboratorio)
- prima `man`/`--help`/`/usr/share/doc`, poi la rete, LLM il meno possibile
- gli errori finiscono nel registro del ripasso, [`docs/ripasso/argomenti.md`](docs/ripasso/argomenti.md), che decide cosa ripassare e quando (utile anche per i report)
- commit delle note nel repo (`formazione_sou`)

## Attività una tantum

- [ ] Scaricare gli obiettivi ufficiali EX200 dal sito Red Hat e confrontarli con questo piano
- [~] Preparare il laboratorio (vedi sotto)

## Laboratorio

Hypervisor: VirtualBox (già installato sul Mac: Intel x86_64, 16 GB di RAM).

- [x] Verificare da terminale l'architettura del Mac e scaricare l'ISO di Rocky Linux corrispondente
- [x] Creare 2 VM, `server1` e `server2` (circa 2 GB di RAM, 2 CPU, disco da 20 GB ciascuna) — esistono già una VM Rocky Linux e una Debian (20/10); nuove VM da ISO per lo Step 5: Rocky (`rocky`, 01/12) e Debian (10/12)
- [x] Installazione minimale, senza interfaccia grafica — Rocky (01/12), Debian (10/12)
- [x] Creare un utente normale con permessi da amministratore, oltre a root — Rocky: `drocky` nel gruppo `wheel` (01/12); Debian fatta
- [ ] Aggiungere a ogni VM un secondo disco da circa 5 GB, lasciato vuoto (serve per lo storage)
- [x] Configurare la rete: le VM comunicano tra loro **e** escono su internet (scegliere il tipo di rete VirtualBox giusto) — «Rete con NAT» (10/12)
- [x] Verifica: da `server1` raggiungere `server2` e un sito internet (10/12)
- [ ] Snapshot "pulito" di ogni VM, per rompere e ripristinare senza paura

## Materiale nostro e attività in più

- [~] **Lab di scripting** ([percorso](studio/lezioni/scripting/00-percorso.md)): lezione 01 ✅, lezione 13 (espansioni e virgolette) in corso
- [ ] **Lab AdminLinux** ([percorso](studio/lezioni/adminLinux/00-percorso.md)): 15 lezioni di comandi sulla *Admin Guide*, non iniziato
- [ ] **Lab di reti** ([percorso](studio/lezioni/reti/00-percorso.md)): 25 moduli in due tappe nella VM «reti»; Tappa 1 (moduli 01-09, la pila fino a DNS e NAT e la rete dell'EX200) stimata in 4 giornate prima dell'esame, Tappa 2 dopo l'esame
- [x] Libro di testo ([`docs/libro/`](docs/libro/README.md)), glossario e [manuale dei comandi](docs/libro/comandi.md) (28/12), aggiornati a ogni sessione
- [x] Ripasso a intervalli ([`docs/ripasso/`](docs/ripasso/README.md)), attivo dall'08/12
- [x] Installazione manuale di Arch Linux in VM, BIOS + MBR, in gruppo (30/10 – 02/11)
- [x] `vimtutor` (04/11)
- [x] Partizioni e volumi logici (LVM) da terminale su VM (09/11)
- [x] Accesso SSH alla VM con chiavi (`ssh-keygen`) (10/11)

## Calendario verso l'esame

Due fasi: fino al 13/11 il materiale dell'Academy (Parte A), poi gli argomenti dell'EX200, settimana per settimana.

### Fase 1 · 15/10 – 13/11 – Materiale dell'Academy
- [x] Step 1–3, Track Extra, Arch Linux, LVM e SSH (vedi Parte A e «Materiale nostro»)

### Fase 2 · dal 16/11 – Argomenti dell'EX200

#### 16/11 – 20/11 · Strumenti essenziali
- [x] Spuntare nel piano le attività già fatte (aggiornato il 07/12)
- [ ] Recuperare il materiale dell'Academy rimasto indietro (Parte A)
- [~] Preparare il laboratorio (vedi sezione **Laboratorio**)
- [x] Test d'ingresso sugli strumenti essenziali (16/11, [esito](docs/test/2026-11-16-test-ingresso-settimana-6.md))
- [~] **Strumenti essenziali:** shell, redirezioni (`>`, `>>`, `2>`, `|`), `grep` ed espressioni regolari — test d'ingresso, `awk` e `sed` (19/11), lab di scripting
- [x] File: creare, copiare, spostare, cancellare; hard link e link simbolici — esercizi del cap. 04 (17–18/11)
- [~] Archivi e compressione: `tar`, `gzip`, `bzip2`, `xz` — solo teoria (test d'ingresso)
- [~] Trovare la documentazione: `man` (sezioni, `man -k`), `info`, `/usr/share/doc` — sezioni, `apropos`, `less` sì; poco `info` e `/usr/share/doc`
- [~] Pacchetti: `dnf` (install, remove, search, provides, history), configurare un repository — solo `dnf provides`

#### 23/11 – 27/11 · Utenti, permessi, script
- [~] **Utenti e gruppi:** creare, modificare ed eliminare utenti e gruppi; `/etc/passwd`, `/etc/shadow`, `/etc/group` — creati e modificati (Step 6, 14/12); eliminazione no
- [~] Password e scadenza (`chage`), configurare `sudo` (`visudo`, `/etc/sudoers.d/`) — `login.defs`, `chage`, `chpasswd` (14/12); `sudo` no
- [~] **Permessi:** rwx, ugo, notazione ottale, `umask`, SUID/SGID/sticky, directory condivise con SGID — `chmod` simbolico, `chgrp`, `r`/`w`/`x` sulle directory (14/12); ottale, `umask`, SUID/SGID/sticky no
- [~] Diagnosticare problemi di permessi — prove con `test1`, `cat` e `rm` (14/12)
- [~] **Script shell:** variabili, argomenti (`$1`, `$@`, `$#`), exit code, `if`/`test`, cicli `for`/`while`, catturare l'output dei comandi — variabili, `$#`, `$?`, `$( )` sì (lab scripting 01); `if`, `test`, cicli no

#### 30/11 – 04/12 · Processi, servizi, boot
- [~] **Processi:** `ps`, `top`, segnali e `kill`, `nice`/`renice`, job in background — `ps` (lab scripting 01); segnali, `kill`, `trap`, `&` e `wait` (Step 8, 16/12); `top`, `nice`/`renice`, job control no
- [~] **systemd:** unit, `systemctl` (start, stop, enable, status), target, target di default — `enable`, `start`, `status` (10/12); unit e target no
- [ ] **Boot:** sequenza di avvio, GRUB, avviare un target diverso, **interrompere il boot e reimpostare la password di root**
- [ ] **Log:** `journalctl`, journal persistente, `/var/log`
- [ ] `tuned`: profili e profilo raccomandato

#### 07/12 – 11/12 (08/12 festivo) · Storage
- [~] **Storage:** dischi, MBR e GPT, partizioni (`fdisk`, `gdisk`, `parted`) — teoria (25–26/11) e installer (01/12); niente `fdisk`/`gdisk`/`parted` da terminale
- [~] **LVM:** PV, VG, LV; creare, estendere, ridimensionare — da terminale (09/11) e negli installer (01/12); estendere e ridimensionare no
- [ ] **File system:** creare e montare ext4, xfs, vfat; `/etc/fstab` con UUID ed etichette
- [ ] Swap: aggiungere swap senza toccare quello esistente
- [ ] Estendere un LV e il suo file system

#### 14/12 – 18/12 · Rete ← siamo qui
- [~] **Fondamenti di rete:** modello TCP/IP, IPv4 e subnetting, IPv6, gateway, DNS, porte TCP/UDP — TCP, porte, socket (10/12); subnetting, IPv6, DNS no
- [ ] **NetworkManager:** `nmcli`, IP statici IPv4/IPv6, hostname, risoluzione dei nomi (`/etc/hosts`, `resolv.conf`)
- [~] Strumenti di diagnosi: `ip`, `ss`, `ping`, `tracepath`, `dig`, `curl` — `ip`, `ss`, `ping`, `curl` (10/12); `tracepath`, `dig` no
- [~] **firewalld:** zone, servizi, porte, regole permanenti — servizi, porte, permanenti (10/12); zone solo teoria
- [~] **SSH:** chiavi, configurazione, `scp`/`sftp`/`rsync` — chiavi, `ssh-copy-id`, agente (14/12); configurazione e `scp`/`sftp`/`rsync` no

#### 21/12 – 23/12 (settimana corta) · Servizi di rete e pianificazione
- [ ] **NFS:** montare condivisioni NFS (con `server2` come server)
- [ ] **autofs:** mount automatici, anche delle home
- [ ] **Pianificazione:** `cron`, `at`, timer systemd
- [ ] **Ora:** `chrony`, client NTP
- [ ] Bootloader: modificare i parametri del kernel (`grubby`)

#### 28/12 – 01/01 · Buffer festivo
- [ ] Ripasso leggero, flashcard
- [ ] **Prima simulazione d'esame completa** (cronometrata, senza internet)

#### 04/01 – 08/01 (06/01 festivo) · SELinux e container
- [ ] **SELinux:** modalità enforcing/permissive, contesti di file e processi, `restorecon`, `semanage fcontext`, porte, booleani
- [ ] Diagnosticare violazioni SELinux (`ausearch`, `sealert`, journal)
- [ ] **Container (verificare sugli obiettivi attuali):** `podman`, `skopeo`, storage persistente, container come servizio systemd
- [ ] Seconda simulazione d'esame

#### 11/01 – 15/01 · Esame
- [ ] Simulazioni d'esame e ripasso dei punti deboli (dal registro del ripasso, `docs/ripasso/argomenti.md`)
- [ ] **Esame Track 1**
