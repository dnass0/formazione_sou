---
tags:
  - lezione
  - reti
aliases:
  - Reti — Il percorso
---
# Reti — Il percorso

Un lab per capire le reti dal filo in su: si costruiscono reti vere dentro una VM Rocky, si guardano i pacchetti passare, si rompono e si riparano. Funziona come il [lab di scripting](../scripting/00-percorso.md) e il [lab AdminLinux](../adminLinux/00-percorso.md): ogni problema descrive una situazione e il risultato atteso, non i comandi per ottenerlo. La differenza: qui il risultato è quasi sempre **una rete**, e il correttore la prova dall'esterno, controllando chi raggiunge chi e per quale strada.

Il lab ha due tappe:

- **Tappa 1** (moduli 01-09, circa 25 ore e mezza, prima dell'esame della Track 1 di metà gennaio 2027): la pila dal basso, da Ethernet fino ai nomi e al NAT, e tutta la rete dell'EX200. Si chiude con una prova a tempo, senza indizi e senza Claude.
- **Tappa 2** (moduli 10-25, dopo l'esame): le reti in profondità e nei mestieri (DevOps, cloud, sicurezza, automazione). Si chiude con una prova finale senza Claude.

Le certificazioni della colonna «Voci di blueprint» sono un elenco di riferimento, non un vincolo: dicono dove quell'argomento compare nei programmi d'esame più usati. Un argomento utile ma fuori dai programmi entra lo stesso.

## La mappa

Si va nell'ordine dei numeri: ogni modulo usa ciò che hanno costruito i precedenti. Ogni modulo ha un README con la mappa delle sue lezioni e il disegno della rete.

| # | Modulo | Tappa | Voci di blueprint | Forme speciali | Tempo | Stato |
|---|---|---|---|---|---|---|
| 01 | [Vedere i pacchetti](01-vedereIPacchetti/README.md) | 1 | CCNA: fondamenti (modelli a strati, interfacce virtuali) · LPIC-2: rete | — | 2 h | — |
| 02 | [Ethernet e ARP](02-ethernetArp/README.md) | 1 | CCNA: fondamenti (Ethernet, MAC, switching) · CCNA: accesso alla rete | Byte a byte, Previsione del filo | 3 h | — |
| 03 | [IPv4](03-ipv4/README.md) | 1 | CCNA: fondamenti (IPv4, sottoreti) · CCNA: connettività IP (rotte statiche) · RHCSA: rete | Byte a byte, Previsione del filo | 4,5 h | — |
| 04 | [IPv6 di base](04-ipv6/README.md) | 1 | CCNA: fondamenti (IPv6, SLAAC) · CCNA: connettività IP (rotte IPv6) · RHCSA: IPv6 | — | 2 h | — |
| 05 | [TCP e UDP](05-tcpUdp/README.md) | 1 | CCNA: fondamenti (TCP e UDP) · LPIC-2: rete · CKA: porte dei Service | Previsione del filo, Byte a byte | 3 h | — |
| 06 | [DHCP](06-dhcp/README.md) | 1 | CCNA: servizi IP (DHCP, relay) · LPIC-2: DHCP | Previsione del filo | 2 h | — |
| 07 | [Nomi e traduzioni](07-nomiTraduzioni/README.md) | 1 | CCNA: servizi IP (DNS, NAT) · RHCSA: risoluzione dei nomi · LPIC-2: DNS client | Previsione del filo | 3 h | — |
| 08 | [Servizi EX200](08-serviziEx200/README.md) | 1 | RHCSA: SSH, NFS, autofs, chrony, firewalld · LPIC-2: NFS | — | 3 h | — |
| 09 | [La rete su RHEL](09-reteSuRhel/README.md) | 1 | RHCSA: nmcli, IPv4 e IPv6 statici, nome host | Prova di tappa | 3 h | — |
| 10 | [VLAN, bonding e STP](10-vlanBondingStp/README.md) | 2 | CCNA: accesso (VLAN, trunk, EtherChannel, STP) · ENCOR: switching | Byte a byte, Previsione del filo | 5 h | — |
| 11 | [MTU e reti sovrapposte](11-mtuOverlay/README.md) | 2 | ENCOR: tunnel GRE e VXLAN · CKA: overlay · ANS-C01: MTU | Previsione del filo, Byte a byte | 5 h | — |
| 12 | [OSPF](12-ospf/README.md) | 2 | CCNA: connettività IP (OSPFv2) · ENCOR: OSPF | Previsione del filo | 5 h | — |
| 13 | [BGP](13-bgp/README.md) | 2 | ENCOR: eBGP · ANS-C01: BGP verso il cloud | Previsione del filo | 5 h | — |
| 14 | [nftables e conntrack](14-nftablesConntrack/README.md) | 2 | SCOR: firewall · CKS: isolamento · LPIC-2: netfilter | — | 5 h | — |
| 15 | [DNS a fondo](15-dnsAFondo/README.md) | 2 | LPIC-2: server DNS · ANS-C01: Route 53 · SCOR: DNSSEC | Previsione del filo | 5 h | — |
| 16 | [TLS e PKI](16-tlsPki/README.md) | 2 | SCOR: PKI · CKS: TLS e certificati | Previsione del filo | 5 h | — |
| 17 | [VPN](17-vpn/README.md) | 2 | SCOR: VPN · ENCOR: IPsec · ANS-C01: VPN | Previsione del filo | 5 h | — |
| 18 | [HTTP, proxy e bilanciatori](18-httpProxy/README.md) | 2 | CKA: Ingress · ANS-C01: bilanciatori · CCNA Automation: HTTP | Previsione del filo | 6 h | — |
| 19 | [Prestazioni](19-prestazioni/README.md) | 2 | ENCOR: QoS · ANS-C01: prestazioni | — | 5 h | — |
| 20 | [Reti dei container e Kubernetes](20-containerKubernetes/README.md) | 2 | CKA: Services & Networking (Gateway API, CoreDNS) · CKS: NetworkPolicy | Previsione del filo | 8 h | — |
| 21 | [Reti cloud](21-retiCloud/README.md) | 2 | ANS-C01: VPC, instradamento, connettività | — | 6 h | — |
| 22 | [Sicurezza di rete](22-sicurezza/README.md) | 2 | CCNA: sicurezza · SCOR · CKS | Attacco e difesa | 8 h | — |
| 23 | [Automazione](23-automazione/README.md) | 2 | CCNA Automation 200-901 · CCNA: automazione (REST, JSON, Ansible) | — | 8 h | — |
| 24 | [Osservabilità](24-osservabilita/README.md) | 2 | ENCOR: NetFlow e telemetria · ANS-C01: flow log · CCNA: SNMP | — | 4,5 h | — |
| 25 | [Prova finale](25-provaFinale/README.md) | 2 | tutte | Prova senza Claude | 6 h | — |

Stati: ✅ fatto · ⏳ in corso · — da fare. I tempi sono un ordine di grandezza: se un problema apre un dubbio vero, il dubbio viene prima del tempo.

Le sigle delle certificazioni: **CCNA** (*Cisco Certified Network Associate*, esame 200-301 v2.0, attivo dal 3 febbraio 2027), **ENCOR** (*Implementing Cisco Enterprise Network Core Technologies*, 350-401), **RHCSA** (*Red Hat Certified System Administrator*, EX200), **LPIC-2** (*Linux Professional Institute Certification*, livello 2), **CKA** e **CKS** (*Certified Kubernetes Administrator* e *Security Specialist*), **ANS-C01** (*AWS Certified Advanced Networking – Specialty*), **CCNA Automation** (200-901, prima *DevNet Associate*), **SCOR** (*Implementing and Operating Cisco Security Core Technologies*, 350-701). Le voci sono indicate per area d'esame; i numeri esatti delle voci della v2.0 del CCNA vanno ricontrollati sul PDF ufficiale.

## Come funziona un problema

1. **Situazione:** cosa succede e perché serve intervenire. Il riquadro **Il contesto** racconta dove si incontra quel caso nel lavoro vero, spiega le parole del mestiere e dice cosa va storto se lo si fa male.
2. **Compito:** cosa deve risultare: nomi, indirizzi, strade, file da consegnare, cosa misura il correttore.
3. **Il tuo tentativo:** `man`, `--help` e `/usr/share/doc` sono parte del lavoro, come all'esame. Ogni problema nomina lo strumento e la sua pagina di manuale, non le opzioni.
4. **Indizi:** domande chiuse in riquadri da aprire uno alla volta. Partono da lontano e nessuna contiene la soluzione.
5. **Verifica:** il correttore, oppure Claude.
6. **Dopo:** le domande finali, a cui rispondi spiegando ciò che hai fatto e cosa è successo sotto.

Le regole per lavorarci con Claude sono in [`CLAUDE.md`](../../../CLAUDE.md): quelle delle lezioni di scripting, con le aggiunte della sezione «Lab di reti».

## I tipi di problema

| Tipo | Cosa consegni | Come si controlla |
|---|---|---|
| **Previsioni** (problema 0) | Prima di lanciare ogni riga scrivi cosa farà | A mano, con Claude |
| **Costruisci** (la forma base) | Dal disegno, uno script `pN.sh` che costruisce la rete da zero (moduli 01-07) | Il correttore cancella tutti i namespace, lancia `pN.sh` e prova chi raggiunge chi e per quale strada |
| **Riga** | `pN.sh` con una sola riga di comando | Il correttore la lancia e confronta l'uscita |
| **Risposte** | Righe `chiave: valore` in `risposte.txt` | Il correttore le confronta con la tua variante, o con le impronte sha256 se le risposte sono fisse |
| **Sistema** | Cambi la VM con `sudo` (moduli 08-09) | Il correttore guarda lo stato del sistema, anche dopo un riavvio, come all'EX200 |
| **Ripara** | Uno script rotto (di solito di un «collega»), corretto cambiando il meno possibile | Il correttore lo lancia da zero e prova la rete, come nei Costruisci |
| **Guasto** | `prepara.sh` costruisce una rete e la rompe in un punto nascosto: dici dove e cosa (`risposte.txt`) e la ripari sul posto | Il correttore controlla la diagnosi e che la rete torni a funzionare senza rifarla da capo |
| **Previsione del filo** | `previsione.txt`: i pacchetti che passeranno, in ordine | Il correttore li cattura con `tcpdump` e confronta solo i campi chiave, scartando il rumore (per esempio gli annunci IPv6) |
| **Byte a byte** | Un pacchetto in esadecimale da decifrare a mano, risposte in `risposte.txt` | Il correttore confronta con la tua variante |
| **Attacco e difesa** (solo modulo 22) | L'attacco, poi la difesa | Il correttore ripete l'attacco e controlla che fallisca |

Il Guasto cresce: dalla fine del modulo 03 un solo guasto in uno strato dichiarato; nei moduli 04-07 un guasto in uno strato qualsiasi; nel modulo 09 un guasto a tempo; nella Tappa 2 guasti multipli. Ogni lezione ha al massimo una forma speciale (Previsione del filo, Byte a byte, Attacco e difesa) oltre a Costruisci e Guasto.

**Le varianti.** Nei problemi Costruisci, Guasto, Byte a byte e nei calcoli di sottorete `prepara.sh` sceglie una variante (indirizzi, nomi, punto del guasto) da un numero detto **seme** e la stampa; la ritrovi in `dati/variante.txt`. Con `--seme N` rifai esattamente la variante N, utile per riprovare o per il ripasso. Senza seme ne esce una nuova. I problemi in cui conta un caso preciso sono fissi. Quando una lezione ha sia una rete da osservare sia un Guasto, la rete del Guasto si accende a parte, con `--guasto` (il comando esatto è in `dati/variante.txt`).

**Non leggere `prepara.sh`, `verifica.sh` e la cartella `moduli/`:** per costruire le reti dei Guasti il kit deve sapere come sono fatte, e i controlli dicono troppo.

## Preparare la VM

Si lavora in una VM Rocky 9 dedicata, **«reti»**, creata da Vagrant: è una macchina usa e getta, e nel lab si cancellano spesso tutti i namespace di rete. Non usare `lab-rocky`.

**1. Le macchine.** Sul Mac, da `studio/lab/reti`, dove c'è il [`Vagrantfile`](../../lab/reti/Vagrantfile):

```sh
cd ~/Git/sourcesense/formazione_sou/studio/lab/reti
RETI_RAMO=lab-reti vagrant up     # la prima volta qualche minuto: installa tutti gli strumenti
vagrant ssh                       # dentro la VM «reti»
```

`RETI_RAMO=lab-reti` serve finché il lab non è su `main`. Il provisioning installa `iproute`, `tcpdump`, `tshark`, `nftables`, `bind-utils`, `dnsmasq`, `dhcp-client`, `nmap-ncat`, `nfs-utils`, `autofs`, `chrony`, `iperf3`, `python3-scapy` e le pagine di manuale, e clona il repository in `~/formazione_sou`. La seconda macchina, `reti-b`, serve dal modulo 08: `vagrant up reti-b`. La VM `reti-docker` serve solo nella Tappa 2. Se una VM si rompe: `vagrant destroy -f reti && vagrant up reti`.

**2. Il registro del terminale.** Dentro la VM, a ogni sessione:

```sh
script -f -q -a ~/lab.log
```

Così Claude può leggere cosa hai lanciato con `vagrant ssh reti -c 'tail -n 100 ~/lab.log'`.

**3. Il kit.** Gira dentro la VM, sempre con `sudo`, perché crea e distrugge namespace di rete:

```sh
cd ~/formazione_sou/studio/lab/reti
sudo ./prepara.sh 01 1          # modulo 01, lezione 1
cd palestra/m01/l1
vim p1.sh                       # la tua rete, come script
sudo ../../../verifica.sh 01 1 1    # modulo 01, lezione 1, problema 1
sudo ../../../verifica.sh 01        # tutte le lezioni preparate del modulo
../../../verifica.sh stato          # l'ultimo esito di ogni problema
```

Nei moduli 01-07 **tutta la rete vive nei namespace**: nel namespace principale della VM non si crea niente, così `vagrant ssh` non si rompe mai. I file `pN.sh`, `previsione.txt` e `risposte.txt` restano fra una preparazione e l'altra; `dati/` si rigenera. Salvali con git dalla VM.

## Le fonti

| Fonte | Da dove viene | Cosa ho preso |
|---|---|---|
| RFC 791 (IPv4), 792 (ICMP), 826 (ARP), 768 (UDP), 9293 (TCP), 8200 e 4291 (IPv6), 4861 e 4862 (NDP e SLAAC), 2131 (DHCP), 1034 e 1035 (DNS), 3022 (NAT), 1918 e 5737 (indirizzi privati e di documentazione) | IETF, gratuite su `rfc-editor.org` | I formati dei pacchetti, i campi da decifrare, i comportamenti attesi |
| Pagine `man` di Rocky 9: `ip(8)`, `ip-netns(8)`, `ip-link(8)`, `ip-neighbour(8)`, `bridge(8)`, `tcpdump(1)`, `pcap-filter(7)`, `ss(8)`, `nft(8)`, `dnsmasq(8)`, `dhclient(8)`, `dig(1)`, `nmcli(1)`, `nm-settings(5)`, `exports(5)`, `auto.master(5)`, `chrony.conf(5)`, `firewalld.zones(5)`, `sshd_config(5)` | I pacchetti della VM | Il nome dello strumento e della pagina da consultare in ogni problema |
| [*Configuring and managing networking*](https://docs.redhat.com/en/documentation/red_hat_enterprise_linux/9/html/configuring_and_managing_networking/index), RHEL 9 | Red Hat, gratuita | NetworkManager, nmcli, firewalld, per i moduli 08-09 |
| [*Computer Networks: A Systems Approach*](https://book.systemsapproach.org/) | L. Peterson, B. Davie, gratuito (CC BY 4.0) | L'ordine della pila e i problemi di progetto: perché un protocollo è fatto così |
| [*High Performance Browser Networking*](https://hpbn.co/) | I. Grigorik, gratuito in rete | TCP, TLS, HTTP/2 e QUIC visti dalle prestazioni (Tappa 2) |
| RFC 2784 (GRE), 7348 (VXLAN), 1191 e 2923 (PMTUD e i suoi buchi neri), 2328 (OSPF), 4271 e 8212 (BGP e le sue politiche), 2308 e 4033 (cache negativa e DNSSEC), 5246 e 8446 (TLS 1.2 e 1.3), 4303 e 4106 (ESP e AES-GCM) | IETF, gratuite su `rfc-editor.org` | I formati e i comportamenti dei protocolli della Tappa 2 |
| Documentazione dei progetti: [FRRouting](https://docs.frrouting.org/), [nftables](https://wiki.nftables.org/), BIND 9, unbound, OpenSSL, [WireGuard](https://www.wireguard.com/) (con il documento *WireGuard: Next Generation Kernel Network Tunnel* di J. A. Donenfeld) | Gratuita in rete | I comandi e i comportamenti dei programmi della Tappa 2 |
| PDF dell'Academy sugli indirizzi IP | DevOps Academy | Il calcolo delle sottoreti nel modulo 03 |
| Obiettivi dell'esame [EX200](https://www.redhat.com/en/services/training/ex200-red-hat-certified-system-administrator-rhcsa-exam) e programmi CCNA, ENCOR, CKA, CKS, ANS-C01, 200-901, SCOR | Red Hat, Cisco, Linux Foundation, AWS | La colonna «Voci di blueprint» e la forma della prova di tappa |
| *TCP/IP Illustrated* vol. 1, 2ª ed. (K. Fall, W. R. Stevens) | A pagamento, facoltativo | Lettura in parallelo: cap. 3 (Ethernet), 4 (ARP), 5 (IPv4 e IPv6), 6 (DHCP), 7 (NAT), 8 (ICMP), 10 (UDP), 11 (DNS), 12-17 (TCP) |
| *Computer Networking: A Top-Down Approach*, 8ª ed. (J. Kurose, K. Ross) | A pagamento, facoltativo | Cap. 2 (applicazioni, DNS), 3 (trasporto), 4-5 (rete, instradamento), 6 (collegamento) |
| *CCNA 200-301 Official Cert Guide* (W. Odom) | Cisco Press, a pagamento, facoltativo | Le parti su VLAN, STP, OSPF e servizi IP, per la Tappa 2 |

Nessun testo è copiato: i problemi sono riscritti come casi da sistemista e le reti sono generate da `prepara.sh`. Gli indirizzi «pubblici» dei problemi appartengono ai blocchi riservati alla documentazione (`192.0.2.0/24`, `198.51.100.0/24`, `203.0.113.0/24`, `2001:db8::/32`); quelli privati vengono dalla RFC 1918.

---

↑ [Studio](../../README.md) · → [Modulo 01](01-vedereIPacchetti/README.md)
