# Resoconto – 2026-12-10 – Esercitazioni Step 5: verso il port scanner

## Di cosa abbiamo parlato

1. Esercizio PORTSCANNER (Step 5, parte due, lettera c): uno script Bash che scopre le porte TCP in ascolto sull'altra VM con un ciclo che chiama `nc`, senza la funzione di scansione di `nc`, con host e range di porte passati come argomenti e controllati.
2. Domanda: quanti degli Step 5, 6 e 7 conviene fare prima. Risposta: basta lo Step 5. Lo scanner ha bisogno di due VM che si vedono in rete e di un bersaglio con porte aperte note (SSH 22, Apache 80); gli Step 6 e 7 non servono.
3. VM Debian finita.
4. Rete tra le VM: VirtualBox in NAT semplice isola ogni VM; scelta la «Rete con NAT» su entrambe. Per vedere l'IP ho proposto `ipconfig` (Windows) ❌: su Linux si usa `ip` (iproute2).
5. SSH dal Mac alle due VM: servono `sshd` in ascolto su ogni VM, una regola di inoltro di porta nella Rete con NAT (porta del Mac → IP della VM:22) e quindi prima l'IP di ogni VM.
6. Rocky: `ip address show` letto riga per riga (`lo`, `enp0s3`, `inet 10.0.2.15/24`, `dynamic`, lease). Primo `ssh -p 3333` dal Mac: `Connection refused` (spiegato handshake SYN, SYN-ACK, RST e differenza con timeout); poi SSH sulla Rocky sistemato e si passa alla Debian.
7. Debian: IP `10.0.2.3` (stessa sottorete, previsione ✅; indirizzo insolito, di solito riservato ai servizi di VirtualBox). `systemctl status ssh` attivo (su Debian il servizio si chiama `ssh`). Seconda regola di inoltro; le due VM si pingano. Prossimo: Apache sulla Rocky.
8. Apache: pacchetto `httpd`; `systemctl enable` da solo non avvia (previsione «inactive» ✅), poi avviato. `curl` installato sulla Debian. Previsione su `curl http://10.0.2.15` prima di aprire il firewall: «Connection refused» ❌; `curl -v` mostra `Nessun instradamento per l'host` (No route to host): è `firewalld` che rifiuta con ICMP.
9. `firewall-cmd`: proposto `--add-forward-port` ❌ (è un inoltro, come la regola di VirtualBox); poi HTTP aperto: `curl` dalla Debian raggiunge Apache, ma non riceve ancora «Hello DevOpsTribe!» (manca la pagina).
10. Pagina di test di Apache: `rpm -qc httpd` non mostra `httpd.conf` (Apache diviso in pacchetti; mio errore nel prevedere l'elenco), `rpm -qf` → `httpd-core`; trovate `DocumentRoot` e `DirectoryIndex`; creato `/var/www/html/index.html`. **Step 5 completo.**
11. Lezione di introduzione alle reti per il port scanner (strati, porte, socket, `ss`, aperta/chiusa/filtrata, nomi, `nc`): capitolo 16, paragrafi 7–12.
13. `ss -tln` sulla Rocky: previsione «22 e 80 su tutti gli indirizzi» ✅ (22 su due socket IPv4/IPv6, 80 su un socket `*`). `firewall-cmd --list-services` non mostra `http`: l'HTTP era stato aperto con `--add-port=80/tcp`; spiegazione «vediamo solo UDP» ❌. Poi HTTP aggiunto anche come servizio, tutto permanente. Porta 9090 dalla Debian: «chiusa» ✅.
14. `nc` sulla Debian (comandi dati a livello 3 su richiesta): `type` → hashed, catena di alternative fino a `/usr/bin/nc.traditional` (non openbsd come avevo detto), `dpkg -S` sui link → nessun pacchetto, `nc -h` → v1.10-50.
15. Porta 2223: `ncat -l` sulla Rocky irraggiungibile dalla Debian, il contrario sì → «il firewall della Rocky la blocca» ✅ (in ascolto ma filtrata).
16. Prima bozza dello scanner (sulla Rocky, con `ncat`, bersaglio fisso `10.0.2.3`, ciclo su `seq 0 65535`): si procede con previsioni sui casi che lo fanno fallire. Shebang senza `/` ◐ (capito con la previsione); blocco sulla porta 22 ✅; stdin da `/dev/null` ✅.
17. Script finito: `esercizi/extras/portscanner.sh` (argomenti, controllo con regex, `ncat … < /dev/null 2> /dev/null && echo`). Funziona; restano difetti che le prove normali non vedono: si analizzano uno alla volta con previsioni.
12. Spiegazione approfondita di `curl` (nome e storia, URL, passi della richiesta HTTP, codici di stato e di uscita, opzioni, confronto con `wget`).

## Concetti spiegati

- Modalità di rete di VirtualBox: NAT (un router privato per VM, le VM non si vedono), Rete con NAT (router condiviso, le VM si vedono ed escono su internet), bridge, solo host, rete interna. La Rete con NAT va creata nel gestore delle reti e scelta con lo stesso nome su entrambe le VM; gli indirizzi li assegna il suo DHCP.
- `nc` non è lo stesso programma sulle due VM: su Rocky è `ncat` (pacchetto `nmap-ncat`), su Debian `netcat-openbsd` o, come nella VM del lab, `netcat-traditional`. Le opzioni cambiano: la `man nc` da leggere è quella della VM da cui si lancia lo scanner.
- Lettura di `ip address show`: loopback, flag UP/LOWER_UP, mtu, qdisc, MAC (`08:00:27` = VirtualBox), `inet` IPv4 con maschera, `scope`, `dynamic` (DHCP), lease, IPv6 link-local. Nomi delle schede `enp0s3` (Ethernet, bus PCI 0, slot 3).
- `Connection refused` = la destinazione risponde RST: nessun processo in ascolto su quella porta; il timeout invece è assenza di risposta.
- `systemctl enable` crea solo il link in `multi-user.target.wants/`; avviare e abilitare sono cose distinte.
- `curl` codice 7 = connessione fallita; `-v` mostra l'errore vero. `firewalld` rifiuta ciò che non è permesso con un ICMP «host prohibited», che il client legge come `No route to host` anche se il ping funziona.

## Decisioni prese

- Prima del port scanner: finire lo Step 5 (rete tra le VM, Apache, `curl`). Gli Step 6 e 7 dopo.

## File creati o modificati

- `docs/resoconti-chat/2026-12-10-esercitazioni-step5.md`: questo resoconto.
- `docs/README.md`: aggiunto il resoconto all'elenco.
- `docs/ripasso/argomenti.md`: nuova area «Rete»: `ipconfig`, `No route to host` contro `Connection refused`, `--add-service` contro `--add-forward-port`.
- `docs/libro/16-fondamenti-networking.md`: nuovo capitolo (ip, maschera, TCP, errori di connessione, HTTP e `curl`).
- `docs/libro/18-firewalld.md`: nuovo capitolo (`enable`/`start`, zone, servizi, runtime e permanente, rifiuto ICMP).
- `docs/libro/README.md`, `docs/libro/glossario.md`, `docs/glossario/inglese-tecnico-man.md`, PDF rigenerati.

## Cose che devo fare io

- [x] Step 5a/5b: VM Debian installata
- [x] SSH dal Mac a entrambe le VM (inoltro di porta nella Rete con NAT)
- [x] Step 5: far comunicare in rete le due VM (`ping`)
- [x] Step 5: Apache sulla prima VM, `curl` dalla seconda, pagina «Hello DevOpsTribe!»
- [~] Step 5, parte due, lettera c: port scanner (`esercizi/extras/portscanner.sh`), da rifinire sui casi limite
- [ ] Spuntare in `PIANO_STUDIO.md` la VM Debian

## Domande aperte / da riprendere

- Osservazione dell'utente: sulla Debian `nc` (netcat-traditional) «non si collegava» a 22 e 80 prima di installare `ncat`, poi sì. Da riprodurre con `/usr/bin/nc.traditional`, comando esatto ed `echo $?`.

- Esercizio promesso dopo il livello 3: la stessa indagine su `nc` sulla Rocky (`type`, alternative, `rpm -qf`).

- Perché `echo a0 | od` stampa `030141 000012`.
- Hard link tra file system diversi (esperimento sulla VM `rocky`).
- Esercizio MBR con 5 partizioni; `lsblk` e partizione estesa su Debian.
- Ripasso: restano il recupero generale, il settimanale e il mensile.
