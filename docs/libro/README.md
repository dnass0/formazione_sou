# Libro di testo – DevOps Academy

Lezioni teoriche scritte man mano che affrontiamo gli argomenti.
Ogni capitolo cresce nel tempo: le aggiunte sono annotate nella sua sezione "Cronologia".

Il libro raccoglie **tutto** quello che abbiamo trattato: le lezioni, le spiegazioni nate dalle mie domande e la teoria scoperta nei lab a problemi di [`studio/`](../../studio/README.md) (lo scripting nel capitolo 09). Ogni capitolo ha la stessa struttura: obiettivi, prerequisiti, teoria dal basso livello con output reali della VM, comandi di riferimento, errori comuni, collegamento con l'EX200, esercizi e domande di autoverifica **senza soluzioni**, fonti e cronologia.

**Versione PDF:** [`pdf/libro-devops-academy.pdf`](pdf/libro-devops-academy.pdf), con tutti i capitoli uniti, solo scale di grigi. Si rigenera con `sh docs/libro/pdf/genera-pdf.sh` (servono `pandoc` e `typst`).

**Glossario:** [`glossario.md`](glossario.md) ([PDF](pdf/glossario.pdf)), tutti i termini incontrati nelle sessioni, con il nome, cosa indicano e dove li abbiamo visti. Si aggiorna a ogni sessione e il PDF si rigenera con lo stesso script. Per l'inglese delle pagine `man` c'è anche il [glossario dell'inglese tecnico](../glossario/inglese-tecnico-man.md).

**Manuale dei comandi:** [`comandi.md`](comandi.md) ([PDF](pdf/comandi.pdf)), tutti i comandi usati finora: forma, opzioni in ordine di utilità, esempi eseguiti, errori da non rifare e riga del `man`. Si consulta per obiettivo («Cosa voglio fare») o per nome (indice alfabetico). Si aggiorna a ogni sessione; per rigenerare solo questo PDF: `sh docs/libro/pdf/genera-pdf.sh comandi`.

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
| 17 | Ethernet e ARP: frame, indirizzi MAC, bridge, cache ARP | da scrivere | Networking |
| 18 | IPv4: indirizzi, sottoreti, ICMP, TTL, instradamento | da scrivere | Networking |
| 19 | IPv6: indirizzi, link-local, NDP, SLAAC | da scrivere | Networking |
| 20 | TCP e UDP: porte, connessioni, stati, socket | da scrivere | Networking |
| 21 | DHCP | da scrivere | Networking |
| 22 | DNS e risoluzione dei nomi: `dig`, `/etc/hosts`, `nsswitch.conf`, `resolv.conf` | da scrivere | Networking |
| 23 | NAT: masquerade e inoltro di porte | da scrivere | Networking |
| 24 | Networking su RHEL/Rocky: NetworkManager, nmcli, hostname | da scrivere | Networking |
| 25 | [Firewall: firewalld](25-firewalld.md) | in corso | Networking, Sicurezza |
| 26 | [SSH e trasferimento sicuro dei file](26-ssh.md) | in corso | Strumenti essenziali, Sicurezza |
| 27 | NFS e autofs | da scrivere | File system |
| 28 | Sincronizzazione dell'ora: chrony | da scrivere | Deploy e manutenzione |
| 29 | Pianificazione: cron, at, timer systemd | da scrivere | Deploy e manutenzione |
| 30 | Tuning: tuned | da scrivere | Sistema in esecuzione |
| 31 | SELinux | da scrivere | Sicurezza |
| 32 | Container con Podman | da scrivere | Container (da verificare sugli obiettivi attuali) |
| 33 | Git | da scrivere | — (richiesto dall'Academy) |
| 34 | [Vagrant e Docker](34-vagrant-docker.md) | in corso | — (DevOps Contest) |

I capitoli 17-23 seguono la pila dal basso e accompagnano i moduli 02-07 del [lab di reti](../../studio/lezioni/reti/00-percorso.md); i capitoli 24-28 sono i servizi di rete dell'EX200 (moduli 08-09). La numerazione è stata riorganizzata il 18/12/2026: firewalld era il 18, SSH il 19, Vagrant e Docker il 27.

## Parte II – Le reti in profondità

Gli approfondimenti della Tappa 2 del [lab di reti](../../studio/lezioni/reti/00-percorso.md), scritti dopo averli scoperti nei problemi. La numerazione parte da 50 per lasciare spazio alla Parte I.

| # | Capitolo | Stato | Modulo del lab |
|---|---|---|---|
| 50 | VLAN, bonding e STP | da scrivere | 10 |
| 51 | MTU, frammentazione e tunnel (GRE, VXLAN) | da scrivere | 11 |
| 52 | OSPF | da scrivere | 12 |
| 53 | BGP | da scrivere | 13 |
| 54 | nftables e conntrack | da scrivere | 14 |
| 55 | DNS a fondo: autoritativo, ricorsione, cache, DNSSEC | da scrivere | 15 |
| 56 | TLS e PKI | da scrivere | 16 |
| 57 | VPN: WireGuard e IPsec | da scrivere | 17 |
| 58 | HTTP/1.1, HTTP/2, HTTP/3, proxy e bilanciatori | da scrivere | 18 |
| 59 | Prestazioni: congestione TCP, tc, netem, QoS | da scrivere | 19 |
| 60 | Reti dei container e di Kubernetes | da scrivere | 20 |
| 61 | Reti cloud | da scrivere | 21 |
| 62 | Sicurezza di rete (DevSecOps) | da scrivere | 22 |
| 63 | Automazione di rete | da scrivere | 23 |
| 64 | Osservabilità della rete | da scrivere | 24 |

## Appendici

| # | Appendice | Stato |
|---|---|---|
| A | Come è fatto l'esame EX200 e come prepararsi | da scrivere |
| B | Preparazione del laboratorio (VM, snapshot, rete tra VM) | da scrivere |
