# Resoconto – 2026-12-18 – Progettazione del lab di reti (grill-me)

## Di cosa abbiamo parlato

1. Richiesta: un lab sulle reti molto approfondito e a basso livello (pila ISO/OSI, TCP/IP, NAT e tutti i protocolli principali), con percorso e documentazione basati su certificazioni di rete, anche difficili. Deve essere migliore del lab di scripting.
2. Aggiunta al CLAUDE.md la sezione «Gestione dell'effort»: fasce xhigh, high e medium; l'effort lo cambi tu con `/effort`, Claude lo propone e chiede sempre.
3. Avviata la progettazione seguendo a mano la skill `grill-me`; poi installata in `.claude/skills/` e rilanciata davvero dopo il riavvio della sessione.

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

## Cose che devo fare io

- [ ] Rispondere alle domande del grill-me

## Domande aperte / da riprendere

- Restano dal resoconto precedente: la seconda scheda si dichiara dentro la VM o altrove; ripasso settimanale, mensile e recupero; `vagrant halt` forzato; porte nella lezione 04; issue #1; PDF Typst o LaTeX; idea per la lezione 02; rilettura del glossario.
