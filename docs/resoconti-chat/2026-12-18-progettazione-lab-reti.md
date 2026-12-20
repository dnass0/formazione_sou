# Resoconto – 2026-12-18 – Progettazione del lab di reti (grill-me)

## Di cosa abbiamo parlato

1. Richiesta: un lab sulle reti molto approfondito e a basso livello (pila ISO/OSI, TCP/IP, NAT e tutti i protocolli principali), con percorso e documentazione basati su certificazioni di rete, anche difficili. Deve essere migliore del lab di scripting.
2. Aggiunta al CLAUDE.md la sezione «Gestione dell'effort»: fasce xhigh, high e medium; l'effort lo cambi tu con `/effort`, Claude lo propone e chiede sempre.
3. Avviata la progettazione seguendo a mano la skill `grill-me`; poi installata in `.claude/skills/` e rilanciata davvero dopo il riavvio della sessione.
4. Sessione automatica (la sera, a PC spento): costruzione del lab sul ramo `lab-reti` seguendo le decisioni D1-D17: scheletro, rinumerazione del libro, regole e registri, moduli 01-09 della Tappa 1 con collaudo.
5. Ripreso da te: la sessione automatica non era girata all'effort xhigh che il `CLAUDE.md` chiede per questo lavoro, e Claude non l'aveva segnalato. Scelta: **revisione** a effort max invece di ricominciare (il kit e i collaudi reggono; il rischio stava nei testi e nelle parti non collaudabili), riscrivendo dove serve.

## Concetti spiegati

Nessuno per ora: è una sessione di progettazione.

## Decisioni prese

- **D1 – Scopo e scadenza:** due parti. Parte 1, per l'esame della Track 1 di metà gennaio 2027: basi a basso livello (Ethernet e ARP, IPv4 e subnetting, ICMP, TCP/UDP, DNS, NAT, routing di base) e tutta la rete dell'EX200, sulla VM Rocky. Parte 2, dopo l'esame: resto del programma da certificazione e approfondimento.
- **Aggiunta:** il lab deve servire anche ai mestieri pratici (DevOps, Cloud Engineer, automazione): reti di container e Kubernetes, reti cloud, load balancer, TLS, automazione.
- **D2 – Certificazioni come ossatura**, una per ruolo, usate come elenco di argomenti (non da sostenere): CCNA 200-301 v2.0 per l'ampiezza (filo principale); CCNP ENCOR 350-401, solo alcuni argomenti, per la profondità; RHCSA e la parte di rete di LPIC-2 per Linux; il dominio «Services & Networking» del CKA per i container; AWS ANS-C01 per il cloud; CCNA Automation 200-901 per l'automazione. Aggiunta su tua richiesta: DevSecOps, con CKS e la parte di rete di CCNP Security SCOR 350-701.
- **Struttura:** un solo lab grande con sottocartelle (un `00-percorso.md` e un solo kit).
- **D3 – Sottocartelle per modulo tematico**, nell'ordine della pila dal basso verso l'alto; Parti e certificazioni sono colonne della mappa.
- **D4 – Ambiente ibrido:** base nei namespace di rete della VM Rocky; VM Vagrant quando servono macchine vere (DHCP, nmcli, EX200); nella Parte 2, dentro una VM, containerlab per le topologie grandi e kind per Kubernetes. Mac Intel, 16 GB, VirtualBox 7.2, Vagrant; Docker non installato.
- **D5 – Forme nuove di problema:** oltre a Previsioni, Riga, Risposte, Sistema, Ripara e alla forma base Costruisci: Guasto (dalla fine del modulo IP, poi crescente fino ai guasti multipli), Previsione del filo (una per protocollo nuovo, confronto automatico solo sui campi chiave, in caso di fragilità controllo a mano), Byte a byte (circa sei in tutto), Attacco e difesa (solo nella Parte 2, nel modulo sicurezza, come ripasso dei protocolli della Parte 1). Al massimo una forma speciale per lezione, 3–6 problemi per lezione, tempi indicati nella mappa.
- **D6 – Tempo della Parte 1: 4 giornate** (circa 6 ore l'una), con NFS, autofs, chrony, SSH (configurazione, scp, rsync) e zone di firewalld dentro il modulo dei servizi, trattati come protocolli. Stima: il resto dell'EX200 chiede circa 11 giornate su 15 disponibili; così ne restano circa 12,5. Ciò che non entra passa alla Parte 2.
- **D7 – Macchina di lavoro:** VM Rocky dedicata «reti», creata da un Vagrantfile in `studio/lab/reti/` con gli strumenti già installati; si lavora dentro con `vagrant ssh`, il kit gira lì con sudo; se si rompe, `vagrant destroy` e `vagrant up`. Le VM in più escono dallo stesso Vagrantfile.
- **D8 – Libro:** criterio per livello, non per tempo: le basi nella Parte I, gli approfondimenti in una nuova «Parte II – Le reti in profondità» (dal capitolo 50, per lasciare spazio alla Parte I), scritti appena si incontrano. Si **rinumera** la Parte I: capitoli base separati nell'ordine della pila subito dopo il 16, poi i servizi EX200, poi gli altri; una volta sola, con uno script che aggiorna tutti i link e un controllo dei link rotti, quando si costruisce il lab. Le due parti del lab si chiamano Tappa 1 e Tappa 2.
- **Principio:** le certificazioni sono un riferimento, non un vincolo: contano la preparazione personale e la forma sensata del libro.
- **D9 – Moduli della Tappa 1 (circa 25,5 ore):** 01 Vedere i pacchetti · 02 Ethernet e ARP · 03 IPv4 · 04 IPv6 di base · 05 TCP e UDP · 06 DHCP · 07 Nomi e traduzioni (DNS, NAT) · 08 Servizi EX200 (SSH, NFS, autofs, chrony, zone di firewalld) · 09 La rete su RHEL (nmcli) con prova di tappa.
- **D10 – Mappa della Tappa 2:** 10 VLAN, bonding, STP · 11 MTU e overlay (GRE, VXLAN) · 12 OSPF · 13 BGP · 14 nftables e conntrack · 15 DNS a fondo e DNSSEC · 16 TLS e PKI · 17 VPN (WireGuard, IPsec) · 18 HTTP 1.1/2/3, proxy e load balancer · 19 Prestazioni (congestione TCP, tc, netem, QoS) · 20 Reti dei container e Kubernetes · 21 Reti cloud · 22 Sicurezza, attacco e difesa · 23 Automazione · 24 Osservabilità · 25 Prova finale.
- **Tutto pronto subito:** lezioni, problemi e kit di **entrambe** le tappe si scrivono ora, non a febbraio, così puoi studiare anche da solo nel tempo libero. I lab sono progetti tuoi, anche fuori da lavoro e Academy. La teoria nel libro resta dopo la scoperta (regola 7).
- **D11 – Controllo:** anche studiando nel tempo libero userai Claude, quindi resta il modello degli altri lab: il correttore misura ciò che si può misurare, il resto si guarda insieme in sessione.
- **D12 – Consegna:** moduli 01-07 (namespace, volatili) uno script `pN.sh` che costruisce la rete da zero, lanciato dal correttore su un ambiente ripulito (Infrastructure as Code); moduli 08-09 (servizi EX200, nmcli) lavoro a mano e correttore sullo stato del sistema, anche dopo un riavvio. Nella Tappa 2 vale di norma lo script o il file di topologia.
- **D13 – Kit:** ogni modulo è una cartella con un README (mappa e disegno della rete) e 1-3 lezioni da 3-6 problemi; palestra in `palestra/mMM/lL/`; comandi `verifica.sh MM L P`, `verifica.sh MM`, `verifica.sh stato`.
- **D14 – Cloud (modulo 21):** prima un VPC ricostruito con i namespace, poi un ultimo problema su AWS vero descritto in Terraform, con allarme di spesa e `terraform destroy`; il correttore controlla con la CLI di AWS. Da verificare le condizioni attuali del piano gratuito.
- **D15 – Fonti:** gratuite come base (RFC, man, documentazione Red Hat, *Computer Networks: A Systems Approach*, *High Performance Browser Networking*, il PDF dell'Academy sugli indirizzi IP); libri a pagamento citati capitolo per capitolo come lettura facoltativa (*TCP/IP Illustrated* vol. 1, Kurose e Ross, guide ufficiali CCNA).
- **D16 – Varianti:** dove ha senso (Costruisci, Guasto, Byte a byte, calcoli di subnetting) `prepara.sh` genera la variante da un seme (`--seme N` per rifarne una precisa); problemi fissi dove conta il caso preciso. Le varianti servono anche al ripasso a intervalli.
- **D17 – Calendario:** decidi tu giorno per giorno; nel piano solo la stima di 4 giornate per la Tappa 1.
- **Proposte di Claude per il resto (da confermare):** cartelle `studio/lezioni/reti/` e `studio/lab/reti/`; sezione «Lab di reti» nel CLAUDE.md; area Reti nel registro del ripasso e «ripasso Reti»; voce nel piano; disegno ASCII della rete in ogni README di modulo; registro del terminale con `script` nella VM, letto con `vagrant ssh -c`; `tshark` nella VM e Wireshark sul Mac (facoltativo) per guardare le catture; per la Tappa 2 una seconda VM con Docker per containerlab e kind. Ordine di costruzione: prima scheletro (percorso, Vagrantfile, kit, README dei 25 moduli) e rinumerazione del libro, poi i moduli 01-09 collaudati uno per uno, poi la Tappa 2.
- Nota: il CCNA 200-301 passa alla v2.0 il 3 febbraio 2027 (argomenti pubblicati il 20/05/2026), quindi la Parte 2 coincide con il nuovo programma.

## File creati o modificati

- `CLAUDE.md`: nuova sezione «Gestione dell'effort».
- `docs/resoconti-chat/2026-12-18-progettazione-lab-reti.md`: questo resoconto.
- `docs/README.md`: aggiunto il resoconto all'elenco.
- `.claude/skills/grill-me/`: skill grill-me installata nel progetto (da `domeniconasso/skills`, a sua volta fork di `mattpocock/skills`).

Sessione automatica, ramo `lab-reti` (commit locali: **il push su GitHub è stato rifiutato con errore 403**, sia su `lab-reti` sia su `claude/lab-reti`; vedi «Cose che devo fare io»):

- `studio/lezioni/reti/00-percorso.md`: introduzione, mappa dei 25 moduli (tappa, voci di blueprint, forme, tempi, stato), come funziona un problema, i tipi di problema, preparare la VM, le fonti.
- `studio/lezioni/reti/NN-nome/README.md` per tutti i 25 moduli: mappa, disegno ASCII della rete, ore; per la Tappa 2 le lezioni previste (da scrivere). Nel 21 le condizioni attuali del piano gratuito AWS, controllate sul sito.
- Lezioni complete della Tappa 1: 01 (1 lezione), 02 (2), 03 (3), 04 (1), 05 (2), 06 (1), 07 (2), 08 (3), 09 (2, con la prova di tappa): 17 lezioni, circa 60 problemi.
- `studio/lab/reti/`: `Vagrantfile` (VM `reti`, `reti-b`, `reti-docker`, provisioning con tutti gli strumenti), `prepara.sh` (semi, `--guasto`), `verifica.sh` (`MM L P`, `MM`, `stato`), `lib/comune.sh` (generatore delle varianti, pulizia dei namespace, prove di raggiungibilità e di strada a TTL crescente, lettura del filo), `moduli/m01.sh`-`m09.sh`, `COLLAUDO.md`.
- Libro: rinumerata la Parte I (firewalld 18 → 25, SSH 19 → 26, Vagrant e Docker 27 → 34; capitoli 17-23 della pila e 24-28 dei servizi nell'indice), nuova «Parte II – Le reti in profondità» dal capitolo 50 (solo indice); link aggiornati in tutto il repo e controllati con uno script (nessun link relativo rotto); Cronologia dei capitoli spostati e del 16.
- `CLAUDE.md`: sezione «Lab di reti»; area Reti e «ripasso Reti» nella sezione del ripasso.
- `docs/ripasso/README.md` e `argomenti.md`: area Reti e «ripasso Reti».
- `PIANO_STUDIO.md`: voce del lab di reti, 4 giornate per la Tappa 1.
- `studio/README.md`, `docs/README.md`, `.gitignore`: il lab di reti.

Revisione a effort max (stessa giornata):

- **Kit:** `verifica.sh MM L` lanciava i problemi in ordine, e quelli che ricostruiscono la rete cancellavano la rete accesa che serviva ai successivi (per esempio 05.1, problemi 2 e 3, sempre bocciati nel giro completo): ora i problemi che leggono la rete accesa (`VIVE_MM_L` nei moduli) vanno per primi. `salti` legge anche gli indirizzi IPv6 link-local (`fe80::1%eth0`). Modulo 04: il guasto «collegamento» non cancella più gli indirizzi IPv6 insieme alla scheda. Modulo 08: la zona permanente di un'interfaccia si legge anche dal profilo di NetworkManager (`connection.zone`), il confronto fra configurazione attiva e permanente guarda solo servizi e porte, il confronto della copia con `rsync` non usa più la dimensione delle cartelle (dipende dal file system).
- **Problemi nuovi:** 03.3.2 *Ripara* (lo script di un collega con tre sbagli, di cui uno silenzioso; il Guasto diventa 03.3.3) e 08.2.3 *Sistema* (esportazione NFS in sola lettura a una sola macchina, con `all_squash`): le due lezioni avevano due soli problemi.
- **Testi:** riquadri «Il contesto» scritti dove mancavano (09.1 problemi 1-4, 08.3 problema 3) o senza scenario (08.1, 08.3); tolta un'ipotesi falsa (09.1 dava per fatto AdminLinux 13); spiegati dal nome `arping`, NOARP, `ipcalc`, `dummy`, multicast, `dnsmasq`, demone, `nmap`, MSS, `getent`, `dig`, i tipi di record, `in-addr.arpa`, SELinux, `semanage`, `StrictModes`, metadati, NetworkManager e `nmcli`, `hostnamectl`, FQDN; aggiunto il modello del viaggio di un pacchetto in un router Linux (ganci di netfilter) prima dei problemi di NAT; spiegato il sottofondo (il capitolo 09 non lo tratta ancora).
- **Indizi:** riscritti quelli che elencavano le scelte da cercare o i passi da fare (04.1.3, 05.2.2, 06.1.2, 07.1.2, 07.2.2, 08.2.1): ora partono da una prova o da una domanda; tolto un comando quasi risolutivo (`bridge fdb show`) da un «Dopo» e da un indizio del modulo 02.
- **Previsioni:** 05.1.0 riscritto (`ncat -l ... &` in sottofondo si fermava leggendo la tastiera e lasciava processi vivi in un namespace cancellato).
- **Disegni:** ridisegnati 03.2 (problemi 2 e 3), 06.1 (problema 2 e README), 07.2 (problemi 2 e 3).
- **Controllo strutturale** di tutti i problemi (Situazione, contesto con scenario e «Perché conta», Compito, Verifica, indizi numerati, Dopo): aggiunti gli indizi di 08.3.3 e indizi e «Dopo» di 09.1.4.
- **09.1.4 rifatto:** due delle tre risposte erano già nelle Previsioni e nel contesto; ora chiede il file del profilo `lab-statico` e i suoi permessi.
- **Rimandi alla documentazione:** tolte tre affermazioni non verificate (esempi in fondo a `man nft` e in `man dnsmasq`, gli stati ARP in `arp(7)`) e sostituite con sezioni più sicure; tutte le pagine citate restano in `COLLAUDO.md` da verificare sulla VM.

Tappa 2, modulo 10 (VLAN, bonding e STP), stessa giornata, effort max:

- **Tre lezioni scritte** (`l1-leVlan.md`, `l2-bondingLacp.md`, `l3-stp.md`) con 14 problemi: VLAN su uno switch, trunk, etichetta 802.1Q byte a byte, router su un solo cavo; bond active-backup, LACP, guasto multiplo su bond e VLAN; tempesta dimostrativa, anello con STP e radice scelta, previsione delle BPDU, guasto multiplo di STP. Kit in `moduli/m10.sh`.
- **Collaudo:** il kernel del container non ha VLAN, filtro VLAN né bonding, quindi 10.1 (tranne il Byte a byte) e 10.2 sono da collaudare sulla VM; le letture JSON del kit sono provate su uscite d'esempio. STP (10.3) collaudato tutto, con un modello indipendente di 802.1D per le BPDU attese.
- **Difetti trovati dal collaudo e corretti:** `nodo` usciva con errore dove IPv6 manca e interrompeva le catene di comandi; il kernel del container stampa male la radice in `ip -d link` (il kit ora legge `/sys/class/net/br0/bridge/`); il correttore STP guardava prima che gli switch scordassero la radice vecchia (*max age*) e prima che le tabelle MAC dimenticassero la strada di prima (in 802.1D fino a 5 minuti: ora le svuota, e la lezione lo spiega).

Tappa 2, modulo 11 (MTU e reti sovrapposte), stessa giornata, effort max:

- **Tre lezioni scritte** (`l1-mtuFrammentazione.md`, `l2-iTunnel.md`, `l3-ilBucoNero.md`) con 14 problemi: il pacchetto troppo grande, la previsione dei frammenti su due cavi, tre collegamenti con tre MTU, il download che si blocca (guasto multiplo fra ICMP del router, ICMP del server e MTU del transito); tunnel GRE, VXLAN fra due sedi, un frame VXLAN byte per byte, il conto dei byte; il blocco dell'MSS, il buco nero in una rete sovrapposta, l'MSS giusto. Kit in `moduli/m11.sh`.
- **Collaudo:** tutto nel container tranne il GRE (il kernel non ha `ip_gre`), con i semi 9, 13, 21, 5 e 41: soluzioni giuste passano, ingenue bocciate.
- **Difetti trovati dal collaudo e corretti:** il servizio di download serviva una connessione alla volta, e una connessione rimasta appesa nel buco nero bloccava quelle arrivate dopo la riparazione (ora ogni connessione ha il suo filo e al massimo 15 secondi); nelle reti dei guasti 11.1.3 e 11.3.2 le offload delle schede virtuali facevano passare i blocchi troppo grandi e nascondevano il guasto «mtu» (il download funzionava lo stesso: il kit ora le spegne, e la lezione 1 spiega cosa sono); due risposte del problema 11.2.4 e la formula di 11.3.3 erano scritte in chiaro nel kit (ora solo impronte).

Tappa 2, modulo 12 (OSPF), notte fra il 18 e il 19, effort max:

- **Tre lezioni scritte** (`l1-iVicini.md`, `l2-laStradaPiuCorta.md`, `l3-areeEAnnunci.md`) con 12 problemi: due router che si riconoscono, la previsione degli Hello su un cavo comune, il DR scelto con le priorità, i vicini che non si parlano (guasto multiplo fra tempi, area, MTU, maschera e interfaccia passiva); le rotte quando un cavo cade, le strade previste su carta, i costi scelti per la strada e le riserve, il traffico che sbaglia strada; gli annunci di due aree, il riassunto, la rotta di default verso internet, aree e annunci sbagliati. Kit in `moduli/m12.sh`; `frr.sh` accende FRRouting in un namespace; `frr` aggiunto al provisioning.
- **Collaudo:** nel container non c'è FRRouting e l'installazione non era permessa, quindi tutto il modulo è da collaudare sulla VM. Il correttore guarda soprattutto il kernel (rotte `proto ospf`, strade a TTL crescente) e gli Hello catturati, non le uscite di `vtysh`, che cambiano fra le versioni. Il lettore degli Hello è provato su pacchetti costruiti a mano; la costruzione delle reti e i controlli di rotte e strade sono provati con un FRR finto e rotte scritte a mano.

Tappa 2, modulo 13 (BGP), stessa notte, effort max:

- **Tre lezioni scritte** (`l1-laSessione.md`, `l2-lePolitiche.md`, `l3-quandoVaStorto.md`) con 11 problemi: la prima sessione, la previsione dei messaggi fra due AS, una catena di tre organizzazioni, le sessioni che non si aprono (guasto multiplo fra AS, indirizzo, politica e annuncio); due fornitori senza politiche, l'uscita preferita e niente transito, l'entrata preferita, le politiche rovinate; un dirottamento dal vivo, come sceglie BGP, un incidente con due cause. Kit in `moduli/m13.sh`; i fornitori della lezione 2 li costruisce `dati/fornitori.sh`, che lo script dello studente lancia per primo.
- **Collaudo:** come per il modulo 12, tutto da collaudare sulla VM. Il lettore dei messaggi BGP è provato su pacchetti costruiti a mano; reti, rotte e strade con un FRR finto.

Tappa 2, modulo 14 (nftables e conntrack), 20/12, effort max:

- **Tre lezioni scritte** (`l1-tabelleCateneRegole.md`, `l2-loStatoDelleConnessioni.md`, `l3-chiScriveLeRegole.md`) con 10 problemi: come si legge una catena, il firewall di un server, il firewall del collega (guasto multiplo); cosa ricorda conntrack, il firewall di un router con DMZ, NAT e inoltro di una porta, l'upload che si blocca senza gli ICMP «related», il router che lascia passare troppo o troppo poco; due tabelle sullo stesso gancio, le regole di firewalld e di Docker, le tabelle in più lasciate su un server. Kit in `moduli/m14.sh`.
- **Collaudo:** nel container, con i semi 101, 512 e 158, scelti perché coprono tutti i guasti: soluzioni giuste passano, ingenue bocciate. Restano da provare sulla VM `conntrack -L` (il container non ha `conntrack-tools`) e le domande su firewalld e Docker.
- **Difetto trovato dal collaudo e corretto:** in 14.2.2 il collegamento stretto arrivava direttamente a `est`, che allora annunciava un MSS piccolo: l'upload passava anche senza lasciar entrare gli ICMP «related», e il problema non metteva alla prova niente. Ora il collegamento stretto è fra due router (`isp` e il nuovo `dc`), e senza `related` l'upload si blocca.
- **Scoperto nel collaudo:** con i semi vicini il generatore delle varianti dà spesso la stessa variante (per esempio in 14.3 i semi da 100 a 123 danno gli stessi guasti); sui semi da 1 a 1000, che `prepara.sh` sceglie a caso, le varianti escono in proporzioni giuste. Annotato, non corretto: cambiare il generatore cambierebbe le varianti di tutti i moduli già collaudati.

Tappa 2, modulo 15 (DNS a fondo), 20/12, effort max:

- **Tre lezioni scritte** (`l1-laGerarchia.md`, `l2-ricorsioneECache.md`, `l3-dnssec.md`) con 9 problemi: una domanda a ogni livello di una gerarchia finta (radice, `lab.`, `azienda.lab.`), la previsione del giro del risolutore, il server autoritativo dell'azienda con named; la cache e il TTL, il risolutore con unbound, la risoluzione che non arriva in fondo (accesso, suggerimenti della radice, colla, delega zoppa); una zona firmata e un record falsificato, la firma della zona con il DS consegnato al registro, le firme che non tornano (scadute, modificate, DS sbagliato, ancora sbagliata). Kit in `moduli/m15.sh`; `bind`, `bind-dnssec-utils` e `unbound` aggiunti al provisioning; gli script `dati/gerarchia.sh` e `dati/registro.sh` costruiscono la parte del kit.
- **Collaudo:** nel container non ci sono named e unbound, quindi tutto è da collaudare sulla VM. Provati qui: il lettore del filo DNS su pacchetti costruiti a mano, le letture delle uscite di `dig` su risposte vere di dnsmasq, la costruzione della rete, le zone e gli script generati.

Tappa 2, modulo 16 (TLS e PKI), 20/12, effort max:

- **Tre lezioni scritte** (`l1-laCatenaDiFiducia.md`, `l2-laStrettaDiMano.md`, `l3-mtls.md`) con 9 problemi: leggere un certificato e la sua catena, costruire una PKI con radice e intermedia, leggere un certificato sconosciuto; cosa resta in chiaro sul filo, la previsione dei messaggi di TLS 1.2 e 1.3, il servizio HTTPS che i client rifiutano (scaduto, nome, catena, versione); il server mTLS, il certificato del client e `openssl s_server`, mTLS che non fa entrare nessuno (CA, catena, uso della chiave, scadenza). Kit in `moduli/m16.sh`, con un lettore dei record TLS che ricompone i flussi TCP di una cattura.
- **Collaudo:** nel container, con i semi 3, 101, 158 e 40: soluzioni giuste passano, ingenue bocciate (64 prove). Difetti trovati e corretti: il `curl` del kit usava i proxy dell'ambiente (ora `--noproxy '*'`); il controllo mTLS cercava la riga di stato HTTP, che `curl` non stampa (ora legge il codice HTTP).

Tappa 2, modulo 17 (VPN), 20/12, effort max:

- **Tre lezioni scritte** (`l1-wireguard.md`, `l2-ipsec.md`, `l3-ilDipendenteDaCasa.md`) con 10 problemi: cosa vede chi sta in mezzo a un tunnel WireGuard, la previsione dei messaggi WireGuard sul filo in tre casi (il primo ping, il ping in senso opposto, la chiave sbagliata), le due sedi del modulo 11 unite da WireGuard, il tunnel che non porta il traffico (chiave, indirizzi consentiti, rotta); le associazioni e le politiche di IPsec, il tunnel ESP con le chiavi scritte a mano, il tunnel che non va (SPI, chiave, politica `fwd`, selettore); il NAT del router di casa, il collegamento del dipendente con il tunnel diviso, il collegamento del collega (keepalive, tutto nel tunnel, indirizzi consentiti). Kit in `moduli/m17.sh`; `wireguard-tools` aggiunto al provisioning.
- **Collaudo:** il kernel del container non ha WireGuard né i tipi ESP di xfrm, quindi il modulo è da collaudare sulla VM. Provati qui: le reti delle sedi e di casa, il lettore dei messaggi WireGuard su una cattura costruita a mano, il NAT del router di casa con un flusso UDP emulato in Python.
- **Difetti trovati nella rilettura e corretti:** l'attesa di 15 secondi in 17.3 non bastava, perché WireGuard manda da solo un pacchetto vuoto dieci secondi dopo l'ultimo pacchetto ricevuto, e il NAT resta aperto altri dieci (confermato con il flusso emulato: a 15 secondi l'ufficio raggiunge ancora casa, a 25 no); ora il correttore aspetta 25 secondi e controlla tutti e due i tempi di conntrack, altrimenti con il solo tempo dei flussi senza risposta a 10 secondi passerebbe anche il client senza keepalive. Il tunnel di 17.1 aveva il keepalive, che fa la stretta di mano appena acceso: tolto, così la stretta di mano si vede sul filo.

Tappa 2, modulo 18 (HTTP, proxy e bilanciatori), 20/12, effort max:

- **Tre lezioni scritte** (`l1-httpAMano.md`, `l2-proxyEBilanciatori.md`, `l3-httpsHttp2Http3.md`) con 11 problemi: richieste scritte a mano con `ncat` e `curl`, la previsione delle connessioni, richieste e codici di un giro di comandi `curl`, una riga per un'API con nome senza DNS, autenticazione e JSON; un bilanciatore acceso, lo strato 4 con il TLS che passa fino ai server, lo strato 7 con percorsi, cookie e controllo di salute HTTP, il bilanciatore del collega (salute, tempo, percorso, inoltro); la terminazione del TLS e HTTP/2 sul bilanciatore, la previsione delle connessioni con HTTP/1.1 e HTTP/2, il bilanciatore in HTTPS con il rinvio, HTTP/3 e QUIC da una cattura. Kit in `moduli/m18.sh`, con un server HTTP/1.1 in Python che fa sia il sito della lezione 1 sia i tre server dietro il bilanciatore; `haproxy` aggiunto al provisioning.
- **Collaudo:** la lezione 1 tutta nel container (semi 3, 101 e 40, che coprono i tre giri): giuste passano, ingenue bocciate. Le lezioni 2 e 3 usano HAProxy, che nel container non c'è: la logica dei correttori dei problemi 18.2.1 e 18.2.2 è provata con un bilanciatore finto in Python (giusta passa, ogni ingenua bocciata nel controllo giusto), il lettore delle connessioni di 18.3.1 con un TLS finto, il problema 18.3.3 per intero; il resto è da collaudare sulla VM.
- **Difetto trovato e corretto:** la configurazione delle Previsioni della lezione 2 era identica alla soluzione del problema 2; ora è più semplice (tre server a turno, controllo TCP), e i suoi limiti sono proprio ciò che il problema 2 chiede di superare.

Tappa 2, modulo 19 (Prestazioni), 20/12, effort max:

- **Tre lezioni scritte** (`l1-latenzaEFinestra.md`, `l2-congestione.md`, `l3-codeEPriorita.md`) con 9 problemi: lo stesso trasferimento vicino e lontano, la previsione dei giri della partenza lenta di TCP, i conti di banda, ritardo e finestra; CUBIC e BBR su una linea che perde, il backup che deve superare 20 Mbit/s su quella linea, il backup lento (scala della finestra, buffer di ricezione, buffer di invio, una coda rimasta); la coda che si allunga sotto carico, la videochiamata davanti al backup con HTB e DSCP, la QoS del collega (marcatura, filtro, garanzia, classe predefinita). Kit in `moduli/m19.sh`, con un programma che misura perdite e ritardo di due flussi video mentre gira il backup; `kernel-modules-extra` (netem) aggiunto al provisioning.
- **Collaudo:** nel container non c'è netem, quindi le lezioni 1 e 2 sono da collaudare sulla VM, tranne i conti di 19.1.2 (tre semi, confrontati con un calcolo a parte) e il lettore dei giri. La lezione 3 tutta nel container: 19.3.1 con quattro soluzioni (giusta passa; senza QoS, per porta, senza marcatura bocciate), 19.3.2 con tutte e sei le coppie di cause.
- **Difetti trovati dal collaudo e corretti:** con 3 Mbit/s garantiti alla classe della videochiamata e 4 Mbit/s di traffico marcato, la videochiamata perdeva pacchetti anche con la QoS giusta, perché la priorità di HTB decide solo chi prende la banda avanzata: ora la garanzia è di 5 Mbit/s, e l'indizio 3 di 19.3.1 porta lo studente proprio lì. I pacchetti rimasti in coda da una prova precedente falsavano la misura dopo una riparazione: ora ogni prova ha un numero suo. Il conto di `mbit_con_la_finestra` non teneva conto della banda del collegamento.

Tappa 2, modulo 20 (Reti dei container e Kubernetes), 20/12, effort max:

- **Tre lezioni scritte** (`l1-daiNamespaceADocker.md`, `l2-kubernetesConKind.md`, `l3-entrareEChiudere.md`) con 10 problemi: la rete di un container vero, la rete di Docker rifatta a mano con i namespace (ponte, veth, masquerade, porta pubblicata), le risposte lette dalla rete che Docker ha costruito; nodi, pod, Service e kube-proxy in un cluster kind, la previsione dei SYN che arrivano al nodo di un pod (da pod, da NodePort sul nodo giusto e su quello sbagliato), un servizio con due repliche e un NodePort; le NetworkPolicy, un ingresso descritto con la Gateway API, l'applicazione a tre strati chiusa, le politiche del collega (DNS, etichetta, porta, uscita). Kit in `moduli/m20.sh`, con i pod `agnhost` dei test di Kubernetes; kind 0.33.0 e kubectl 1.37.0 aggiunti al provisioning di `reti-docker`.
- **Collaudo:** nel container Docker non era acceso e kind non c'era: collaudati qui solo 20.1.1 (semi 7 e 44: giusta passa, senza masquerade e senza porta pubblicata bocciate) e 20.3.1; il resto è da collaudare sulla VM `reti-docker`, cominciando dal controllo che kindnet applichi le NetworkPolicy.

Tappa 2, modulo 21 (Reti cloud), 20/12, effort max:

- **Tre lezioni scritte** (`l1-unVpcFattoInCasa.md`, `l2-securityGroupENacl.md`, `l3-awsVero.md`) con 11 problemi: il VPC fatto con i namespace (il router del VPC con una tabella per sottorete scelta con `ip rule`, l'internet gateway che traduce uno a uno gli Elastic IP, il NAT gateway), il VPC del collega (Elastic IP, NAT, rotte, associazione); security group con stato e NACL senza stato con nftables, una NACL da leggere come nella console, i filtri del collega (risposte in entrata, risposte in uscita, stato, sorgente); su AWS vero il budget prima di tutto, lo stesso VPC in Terraform senza le parti che costano, il `destroy` controllato con la CLI. Kit in `moduli/m21.sh`; un provisioning a richiesta (`vagrant provision reti --provision-with cloud`) per Terraform e la CLI di AWS; lo stato di Terraform escluso da git.
- **Collaudo:** le lezioni 1 e 2 nel container, su due semi per i Costruisci e su tutte e sei le coppie di cause per i Guasti. La lezione 3 con una CLI di AWS e un Terraform finti, che rispondono con dati preparati: giusti passano, sbagliati bocciati; con il conto vero è tutta da collaudare.
- **Difetto trovato e corretto:** il correttore di 21.3.2 accettava solo le rotte e le regole dei security group scritte dentro le loro risorse; ora accetta anche le risorse a parte, che la documentazione di Terraform oggi consiglia.

Tappa 2, modulo 22 (Sicurezza di rete), 20/12, effort max:

- **Tre lezioni scritte** (`l1-attacchiAlloStrato2.md`, `l2-serviziFloodEDns.md`, `l3-vedere.md`) con 10 problemi: l'attacco ARP (uomo nel mezzo) e il DHCP abusivo, con le difese sullo switch in nftables (come la *Dynamic ARP Inspection* e il *DHCP snooping* degli switch); una scansione e un Redis aperto, il SYN flood con sorgenti false e le connessioni tenute ferme, una risposta DNS falsa in una cattura; Suricata al lavoro, le regole per gli attacchi della lezione 2, l'IDS del collega. Gli attacchi sono programmi Python del kit (socket grezzi, senza scapy) e rifiutano di partire fuori dai namespace del lab. `suricata` aggiunto al provisioning.
- **Collaudo:** le lezioni 1 e 2 nel container (semi 7 e 44 per la 1, seme 7 per la 2): difese giuste passano, ingenue bocciate. La lezione 3 è da collaudare sulla VM.
- **Difetti trovati dal collaudo e corretti:** il SYN flood del kit, mandato alla massima velocità, riempiva anche la tabella di conntrack di `srv`, e allora la difesa giusta (il limite per sorgente usa conntrack) bocciava il cliente: ora il flood è di duemila SYN al secondo, abbastanza per la coda dei SYN, e la questione è una domanda del «Dopo» (`synproxy`). Il server del sito chiudeva dopo dieci secondi le connessioni ferme, e l'esaurimento non riusciva: ora aspetta un minuto, come molti server veri. `nuovo` chiedeva l'indirizzo con il `resolv.conf` della macchina, e `dhclient` lo riscriveva: ora ha il suo (`/etc/netns/nuovo/resolv.conf`), come i client del modulo 06. Nel container una prova di prima della correzione aveva riscritto il `resolv.conf`, che ho rimesso a posto.

## Cose che devo fare io

- [ ] Rispondere alle domande del grill-me
- [ ] **Portare su GitHub il ramo `lab-reti`**: la sessione automatica non aveva i permessi di scrittura (errore 403). Ricollegare GitHub a Claude (https://claude.ai/customize/connectors?auth_start=github&auth_start_force=1, oppure installare la Claude GitHub App sul repository) e far ripartire il lavoro, oppure recuperare i commit dal file `lab-reti.bundle` (`git fetch lab-reti.bundle lab-reti:lab-reti`, poi `git push origin lab-reti`).
- [ ] `RETI_RAMO=lab-reti vagrant up` da `studio/lab/reti`: controllare che il provisioning installi tutto (in particolare `python3-scapy`, `ShellCheck`, `dhcp-client`, `wireshark-cli`, `policycoreutils-python-utils`).
- [ ] Collaudare sulla VM i problemi segnati «da collaudare» in `studio/lab/reti/COLLAUDO.md`: tutto il modulo 04 (il kernel del contenitore aveva IPv6 spento) e i problemi «Sistema» dei moduli 08 e 09 (servono systemd, SELinux, firewalld, NetworkManager e le due VM).
- [ ] Collaudare sulla VM i moduli 12 e 13 (FRRouting), cominciando da `sudo ./frr.sh avvia r1` in un namespace di prova: nel contenitore FRR non c'era, e tutto il resto dipende da quel passo.
- [ ] Collaudare sulla VM i moduli 15 (named e unbound) e 17 (WireGuard e IPsec): nel contenitore mancavano i programmi o il supporto del kernel.
- [ ] Collaudare sulla VM le lezioni 2 e 3 del modulo 18 (HAProxy), cominciando da `haproxy -c -f` sulle tre configurazioni del kit.
- [ ] Collaudare sulla VM le lezioni 1 e 2 del modulo 19 (netem), dopo aver controllato che `modprobe sch_netem` funzioni.
- [ ] Collaudare il modulo 20 nella VM `reti-docker` (`vagrant up reti-docker`), cominciando dal controllo che kindnet applichi le NetworkPolicy (problema 0 della lezione 3).
- [ ] Collaudare la lezione 3 del modulo 21 con un conto AWS vero (budget, `terraform apply`, `terraform destroy`), dopo aver ricontrollato le condizioni del piano gratuito.
- [ ] Collaudare sulla VM la lezione 3 del modulo 22 (Suricata), cominciando dalle Previsioni.
- [ ] Rifare sulla VM almeno un giro dei problemi già collaudati nel contenitore (Ubuntu, iputils 20240117, bash 5.2): su Rocky ci sono iputils 20210202 e bash 5.1.
- [ ] Verificare sulla VM tutte le pagine di `man` elencate in `COLLAUDO.md` (regola del CLAUDE.md: prima di indicarle).
- [ ] Ricontrollare la colonna «Voci di blueprint» sul PDF ufficiale degli argomenti del CCNA v2.0: il sito di Cisco non era raggiungibile dalla sessione.
- [ ] Rigenerare i PDF del libro (`sh docs/libro/pdf/genera-pdf.sh`) dopo la rinumerazione.

## Domande aperte / da riprendere

Scelte fatte da solo nella sessione automatica (da confermare):

- Indizi in riquadri `<details>` (come chiesto), ma il riquadro «Il contesto» resta un callout `> [!info]` come negli altri lab.
- Finché un capitolo del libro non esiste, le lezioni rimandano all'indice del libro e non a un file futuro: altrimenti il controllo dei link avrebbe trovato link rotti.
- Lezioni dentro le cartelle dei moduli con nomi `lL-nomeInCamelCase.md` (es. `l1-ilPrimoCavo.md`), come `palestra/mMM/lL/`.
- Il kit costruisce da sé le reti dei Guasti e di alcuni Risposte: quel codice è nel kit (`moduli/`), sotto la stessa regola «non leggere» degli altri lab.
- Quando una lezione ha sia una rete da osservare sia un Guasto, la rete del Guasto si accende a parte con `prepara.sh ... --guasto`.
- Un Guasto «riparato sul posto» si riconosce da un segno (alias) messo dal kit su ogni interfaccia: se la rete è rifatta da capo, il correttore boccia.
- `verifica.sh stato` mostra l'ultimo esito salvato di ogni problema invece di rilanciarli: rilanciarli cancellerebbe le reti accese.
- Nei moduli 01-07 il kit spegne IPv6 nei namespace (catture senza rumore); il modulo 04 lo accende.
- Rotte in IPv4 di transito `/30`; reti «pubbliche» solo nei blocchi di documentazione.
- Nel modulo 08 le prove si lanciano su tutte e due le VM: ognuna controlla la sua parte (niente chiavi di servizio fra le VM). Il repository nelle VM è clonato da GitHub dal provisioning, non condiviso con il Mac.
- Il problema 1 del modulo 09 configura la terza scheda (rete interna di VirtualBox) su entrambe le VM, per poter provare il ping fra le due.
- Ore: modulo 08 3 h e modulo 09 3 h (prova inclusa), per restare a 25,5 h in tutto.
- Moduli 23-25 (Tappa 2): solo README con mappa, disegno e lezioni previste; lezioni, problemi e kit da scrivere in una sessione successiva. I moduli 10-22 sono scritti.
- 11.1.1: il ping della variante non supera mai 1500 byte, così si frammenta in un punto solo; il caso con due frammentazioni è una domanda del «Dopo».
- 11.2.1: il correttore del GRE guarda solo il primo salto, non tutta la strada: con il TTL esterno ereditato, che è il predefinito di Linux, il salto di `gwB` non risponde, e lo studente lo scopre nel «Dopo».
- 11.2.2: il correttore chiede che passino senza frammenti i ping grandi quanto l'MTU degli host (RFC 7348, sezione 4.3), così l'MTU giusta dentro il VXLAN la trova lo studente.
- 11.2.4: le domande sono quelle che i problemi 2 e 3 non danno già (GRE, VXLAN su IPv6, trasporto necessario per tenere 1500 dentro).
- 11.3.0: la rete delle Previsioni si accende con `prepara.sh 11 3 --prova`.
- Modulo 12: FRRouting acceso dal kit dentro i namespace (`frr.sh`, un *pathspace* per router), non containerlab: si resta con gli strumenti della Tappa 1; nel modulo 10 e nel 12 tolto l'annuncio di containerlab.
- 12.1: tempi di Hello 1 s e di vicino morto 4 s su ogni interfaccia OSPF, come nella lezione STP; il correttore spegne e riaccende insieme le `eth0` dei tre router dopo lo script, così l'elezione del DR non dipende dall'ordine in cui lo script accende i router.
- 12.2.1: costi potenze di due, così nessuna destinazione ha due strade dello stesso costo e la previsione ha una sola risposta giusta.
- 12.3: le LAN di `r3` sono interfacce `dummy`; il kit annuncia la default con «always», così i guasti `default` e `statica` danno sintomi diversi.
- Modulo 13: numeri di AS privati (RFC 6996) o di documentazione (RFC 5398); tempi BGP della lezione (keepalive 3 s, hold 9 s, nuovo tentativo dopo 1 s).
- 13.2: i fornitori non sono dello studente: li costruisce `dati/fornitori.sh`, che il suo script lancia per primo; «internet» ha una macchina `web`, così le risposte ICMP delle prove di strada sanno dove tornare.
- 13.3: lo studente amministra anche `isp-b`; il correttore fa riannunciare a `intruso` il pezzo di rete di azienda, così la riparazione deve essere il filtro di `isp-b` e non un ritocco a `intruso`.
- 14.1 e 14.2: «riparata sul posto» si controlla con la maniglia della tabella di nftables, salvata da `prepara.sh` in `dati/.tabella` (cancellare e rifare la tabella cambia la maniglia).
- 14.2: l'attaccante «sul collegamento del fornitore» è `isp` con una rotta verso le reti private, aggiunta dal correttore solo durante la prova; nella Previsione del filo prevista dal README si è preferito un problema sull'upload e gli ICMP «related», più vicino ai guasti veri.
- 14.3: le domande su firewalld e Docker si rispondono guardando le VM vere; il guasto si prova nei namespace con tabelle che imitano quelle lasciate da altri programmi.
- Modulo 15: named e unbound girano come root dentro il loro namespace, con i file in `/run/lab-dns/NOME`, per non scontrarsi con i permessi della home e con i file di sistema; nella lezione si dice che su un server vero li avvia systemd con il loro utente.
- 15.1: il risolutore del kit ha la minimizzazione dei nomi spenta, così la previsione del giro ha una risposta sola; le domande per altri nomi (per esempio quelle sulla radice) non si contano.
- 15.3: l'ancora del risolutore è la chiave di `lab.` e la radice finta non è firmata: la catena resta di due anelli (`lab.` e `azienda.lab.`), con il DS che si consegna al registro.
- Modulo 16: il nome `web.lab` si dà a `curl` con `--resolve`, senza DNS; il servizio HTTPS del kit non dà biglietti di sessione, così ogni connessione fa la stretta di mano intera e la previsione ha una risposta sola.
- 16.3: il server mTLS è `openssl s_server` (con `-www`), per non aggiungere un server web vero al modulo.
- 17.2: IPsec con le SA e le politiche scritte a mano con `ip xfrm`, senza IKE (Libreswan o strongSwan): si vede cosa fa il kernel, e non serve un demone per namespace; IKE resta una domanda del «Dopo». Il README prevedeva IKEv2.
- 17.1: la Previsione del filo (la forma speciale del modulo nella mappa) è nella lezione 1, sui messaggi di WireGuard; le Previsioni di quella lezione catturano solo un ping dopo la stretta di mano, per non anticiparla.
- 17.3: il router di casa dimentica i flussi UDP dopo 10 secondi (tutti e due i tempi di conntrack), più in fretta dei router veri, per non aspettare minuti a ogni prova.
- Modulo 18: il bilanciatore è HAProxy (strato 4 e 7 con lo stesso programma); nginx compare solo nel contesto. Le lezioni 2 e 3 sono scambiate rispetto al README (prima i bilanciatori, poi HTTP/2 e HTTP/3), perché HTTP/2 si accende sul bilanciatore.
- 18.1: il nome `www.lab` è nel file hosts del namespace `cli` (`/etc/netns/cli/hosts`), `api.lab` no, così il problema 2 chiede di dare il nome senza DNS.
- 18.2.1: lo strato 4 è un passaggio del TLS: ogni server ha un certificato suo, e il correttore controlla che il certificato ricevuto sia quello del server che risponde, così la soluzione non può essere uno strato 7 con la chiave copiata.
- 18.3.3: HTTP/3 si studia su una cattura costruita dal kit (intestazioni vere, contenuto casuale), perché il `curl` di Rocky 9 non lo parla e HAProxy di Rocky forse non ha QUIC.
- 19.1.1: la finestra iniziale di `srv` (4 o 10 segmenti) la decide la variante con `initcwnd` sulla rotta; i byte da mandare sono scelti perché l'ultimo giro non tocchi la finestra di ricezione iniziale di `cli`, così la previsione ha una risposta sola.
- 19.2: il correttore spegne le offload delle schede dopo lo script dello studente: con le offload accese netem perderebbe blocchi di decine di segmenti invece di un segmento.
- 19.3: la videochiamata e il flusso già marcato fanno 2 Mbit/s ciascuno, e il backup ha otto connessioni: così una coda per flusso (fq_codel) non basta, e serve una garanzia.
- Modulo 20: niente Ingress con ingress-nginx, ritirato a marzo 2026: la lezione 3 legge le risorse della Gateway API senza installare un controller (le versioni e le immagini dei controller cambiano troppo in fretta per un lab da collaudare a distanza); le NetworkPolicy le applica kindnet, da verificare.
- 20.2: kind e kubectl si installano dal provisioning (il README del modulo diceva «nel modulo 20»), con versioni fissate nel `Vagrantfile`; `prepara.sh` crea il cluster `lab` se non c'è e passa la configurazione di kubectl all'utente `vagrant`.
- 20.2.1: il pod `web` e il pod `client` sono fissati su nodi diversi (dalla variante), così il filo ha una risposta sola.
- Modulo 21: nel VPC fatto in casa le tabelle di instradamento delle sottoreti sono tabelle di Linux scelte con `ip rule` dalla sorgente, che è ciò che fa il router implicito di AWS; l'internet gateway traduce uno a uno, e nessuna istanza ha l'Elastic IP sulla scheda, come in AWS.
- Modulo 22: zero trust e NetworkPolicy, previsti dal README per la lezione 3, restano nei moduli 16 e 20 e tornano in una domanda del «Dopo»; la lezione 3 è tutta sull'IDS. Le difese di strato 2 sono regole di nftables nella famiglia `bridge` sullo switch, scritte con i legami già noti (gli switch veri li imparano dal DHCP).
- 22.3: Suricata gira nel router `gw`, sull'interfaccia verso internet, invece che su una porta specchio: nel lab vede lo stesso traffico, e non servono le azioni di `tc` per copiare i pacchetti.
- 21.3: su AWS vero solo risorse senza costo (VPC, sottoreti, internet gateway, tabelle, security group); il NAT gateway e le istanze restano una domanda del «Dopo». Il budget (al massimo 5 USD, con un'email) è un problema a sé, prima di Terraform. Regione `eu-central-1`, perché `eu-south-1` (Milano) va attivata a mano nel conto.
- Restano dal resoconto precedente: la seconda scheda si dichiara dentro la VM o altrove; ripasso settimanale, mensile e recupero; `vagrant halt` forzato; porte nella lezione 04; issue #1; PDF Typst o LaTeX; idea per la lezione 02; rilettura del glossario.
