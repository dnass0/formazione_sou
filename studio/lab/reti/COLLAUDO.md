# Collaudo del lab di reti

Stato del collaudo di ogni problema: dove è stato provato, con quali semi, cosa manca. Non contiene soluzioni. «Container» indica l'ambiente di sviluppo usato per scrivere il kit (Ubuntu 24.04 con root, bash 5.2, iproute2, tcpdump e iputils 20240117): i namespace di rete sono veri, ma non è Rocky 9 e non ha systemd né VirtualBox.

Ogni problema automatico è stato provato con una soluzione giusta (deve passare) e una ingenua (deve essere bocciata), scritte in `/tmp` e cancellate dopo; dove c'è una variante, su almeno due semi.

## Da verificare sulla VM, per tutti i moduli

- `vagrant up` con la box `openlogic/rockylinux-9`: che il provisioning installi tutti i pacchetti (in particolare `python3-scapy` e `ShellCheck` da EPEL, `dhcp-client`, `wireshark-cli`, `man-pages-overrides`) e cloni il repository.
- Rocky 9 ha iputils 20210202 e bash 5.1: i messaggi di `ping` («From ... Time to live exceeded») e di `tracepath` letti dal correttore vanno ricontrollati.
- Nomi delle schede delle VM (`eth0`/`eth1`/`eth2` oppure `enp0s3`/`enp0s8`/`enp0s9`).

## Pagine di manuale citate, da verificare sulla VM

Le lezioni citano queste pagine e sezioni: vanno controllate con `man -w` e `man` sulla VM «reti» (regola del CLAUDE.md: prima di indicarle allo studente).

| Pagina | Sezione o parola citata | Stato |
|---|---|---|
| `ip-netns(8)` | `exec`, `-n` (in `ip(8)`) | da verificare sulla VM |
| `ip-link(8)` | il tipo `veth` e lo spostamento in un namespace (`netns`) | da verificare sulla VM |
| `tcpdump(1)` | stampa dell'intestazione di collegamento, stampa in esadecimale, lettura da file | da verificare sulla VM |
| `pcap-filter(7)` | campi ICMP (`icmp[...]`), nomi simbolici dei tipi, `and` | da verificare sulla VM |
| `/etc/protocols` | presenza del file e della riga `icmp` | da verificare sulla VM |
| `ip-link(8)` | `address` (MAC), `master`, il tipo `bridge` e `ageing_time` (unità di misura), `arp off` | da verificare sulla VM |
| `bridge(8)` | `bridge link`, `bridge fdb show`, la parola `permanent` | da verificare sulla VM |
| `ip-neighbour(8)` | `add`, stato `permanent` | da verificare sulla VM |
| `arp(7)` | stati `REACHABLE` e `STALE` | da verificare sulla VM |
| `ip-route(8)` | aggiunta di una rotta con next hop, tipi `prohibit`, `blackhole`, `unreachable` | da verificare sulla VM |
| `ip-link(8)` | il tipo `dummy` | da verificare sulla VM |
| `ipcalc(1)` | presenza del comando (pacchetto `ipcalc`, aggiunto al provisioning) | da verificare sulla VM |
| `tracepath(8)` | `-n` | da verificare sulla VM |
| `ip(8)` | scelta della famiglia (`-6`) | da verificare sulla VM |
| `dnsmasq(8)` | annunci dei router (`enable-ra`), intervalli «ra-only», lavoro su una sola interfaccia, DNS spento | da verificare sulla VM |
| `nm-settings(5)` | *stable privacy* (`addr-gen-mode`) | da verificare sulla VM |
| `ncat(1)` | ascolto, `-k`, esecuzione di un comando per connessione, UDP | da verificare sulla VM (Rocky ha nmap-ncat 7.92) |
| `ss(8)` | scelte per ascolto/TCP/UDP/numeri, significato di `Recv-Q` e `Send-Q` per i socket in ascolto, sezioni *STATE-FILTER* ed *EXPRESSION* | da verificare sulla VM |
| `nft(8)` | elenco di tutte le regole (`list ruleset`) | da verificare sulla VM |
| `ascii(7)` | presenza della pagina (pacchetto `man-pages`) | da verificare sulla VM |
| `dnsmasq(8)` | solo DHCP, intervallo e durata, prenotazione per MAC (`dhcp-host`), opzione router, relay (`dhcp-relay`) | da verificare sulla VM |
| `dhclient(8)` | uscita a parole (`-v`), file della concessione | da verificare sulla VM |
| `/etc/services` | righe `67/udp` e `68/udp` | da verificare sulla VM |
| `ip-netns(8)` | i file di `/etc/netns/NOME/` montati al posto di quelli di `/etc/` | da verificare sulla VM |
| `dig(1)` | `-x`, `+short`, sezioni *QUESTION*, *ANSWER*, *AUTHORITY*, flag `aa` | da verificare sulla VM |
| `dnsmasq(8)` | `host-record`, `cname`, `mx-host`, `local`, `no-hosts`, `no-resolv` | da verificare sulla VM |
| `nft(8)` | tabelle, catene con gancio `nat`, `masquerade`, `dnat` | da verificare sulla VM |
| `conntrack(8)` | `-L` (pacchetto `conntrack-tools`) | da verificare sulla VM |
| `arping(8)` | risposte multiple, rilevamento dei doppioni | da verificare sulla VM (Rocky ha iputils 20210202) |

## Stato per problema

| Problema | Collaudato dove | Semi provati | Cosa manca |
|---|---|---|---|
| 01.1.0 Previsioni | a mano, con Claude | — | — |
| 01.1.1 Costruisci | container: giusta passa, senza `lo` accesa bocciata | 7, 123 | prova sulla VM |
| 01.1.2 Risposte | container: giuste passano, due sbagliate bocciate | 7, 123 | prova sulla VM |
| 01.1.3 Riga | container: filtro giusto passa, filtro solo `icmp` bocciato | 7, 123 | prova sulla VM |
| 01.1.4 Costruisci | container: giusta passa, con inoltro e rotte (alfa raggiunge beta) bocciata | 7, 123 | prova sulla VM |
| 02.1.0 Previsioni | a mano, con Claude | — | — |
| 02.1.1 Costruisci | container: giusta passa, porte fuori dal ponte bocciata | 5, 77 | prova sulla VM |
| 02.1.2 Byte a byte | container: lettura giusta passa, mittente e cercato scambiati bocciata; il seme 5 dà una risposta ARP, il 77 una richiesta | 5, 77 | prova sulla VM |
| 02.1.3 Risposte | container: giuste passano, centesimi al posto dei secondi bocciati | 5, 77 | prova sulla VM; se dietro l'armadio comparisse un MAC in più (quello del ponte `br1`), avvisare |
| 02.2.1 Previsione del filo | container: previsione giusta passa, «il terzo vede tutto» bocciata | 5, 77 | prova sulla VM (formato delle righe ARP di `tcpdump -e`) |
| 02.2.2 Costruisci | container: giusta passa, senza le voci in `h3` bocciata | 5, 77 | prova sulla VM |
| 02.2.3 Risposte | container: giuste passano, MAC del legittimo bocciato | 5, 77 | prova sulla VM, con `arping` di Rocky |
| 03.1.0 Previsioni | a mano, con Claude | — | — |
| 03.1.1 Risposte | container: risposte calcolate a parte con Python passano, `numero_host` con rete e broadcast bocciato | 3, 58 | prova sulla VM |
| 03.1.2 Byte a byte | container: lettura giusta (calcolata a parte con Python) passa, lunghezza dell'intestazione in parole bocciata; checksum sbagliata nel seme 3, giusta nel 58 | 3, 58 | prova sulla VM |
| 03.1.3 Costruisci | container: giusta passa, senza inoltro bocciata | 3, 58 | prova sulla VM |
| 03.2.1 Previsione del filo | container: giusta passa (TTL 1 e 2), TTL della risposta invariato bocciato | 3, 58 | prova sulla VM (formato di `tcpdump -v`) |
| 03.2.2 Costruisci | container: giusta passa, senza rotta di ritorno bocciata | 3, 58 | prova sulla VM |
| 03.2.3 Costruisci | container: giusta passa, strada più corta all'andata bocciata | 3, 58 | prova sulla VM |
| 03.3.1 Risposte | container: risposte misurate sul filo passano, codice 13 scambiato con 1 bocciato | 3, 58, 11, 200, 7 | prova sulla VM (l'attesa ARP di Rocky prima del codice 1) |
| 03.3.2 Guasto | container: tutte e quattro le cause provate; diagnosi senza riparazione bocciata, riparazione sul posto passa, rete rifatta da capo bocciata | 3, 58, 11, 200, 7 | prova sulla VM |
| 04.1.0 Previsioni | a mano, con Claude | — | — |
| 04.1.1 Risposte | container: i conti del kit (forma canonica, forma estesa, EUI-64, multicast sollecitato) confrontati con `ipaddress` di Python su 300 semi, nessuna differenza | 1-300 | prova del problema sulla VM |
| 04.1.2 Costruisci | **non collaudato**: il kernel del container ha IPv6 spento (`ipv6.disable=1`) | — | da collaudare sulla VM: soluzione giusta e una senza inoltro IPv6; tempi di DAD (`ATTESA=3`) |
| 04.1.3 Costruisci | **non collaudato**, stesso motivo | — | da collaudare sulla VM: `dnsmasq` con RA nel namespace, rotta `proto ra`, flag `dynamic`; tempi (`ATTESA=6`) |
| 04.1.4 Guasto | **non collaudato**, stesso motivo | — | da collaudare sulla VM: le quattro cause, riparazione sul posto, rete rifatta bocciata; formato «Time exceeded: Hop limit» letto da `salti` |
| 05.1.0 Previsioni | a mano, con Claude | — | — |
| 05.1.1 Previsione del filo | container: sequenza giusta (11 segmenti) passa, chiusura in tre bocciata | 4, 91 | prova sulla VM (server e client in Python con pause fisse: controllare che la sequenza resti stabile anche lì) |
| 05.1.2 Risposte | container: letture con `ss` passano, porta del server al posto dell'effimera bocciata | 4, 91 | prova sulla VM |
| 05.1.3 Risposte | container: misure dal client con `ncat` passano, «rifiutata» scambiata per «scartata» bocciata | 4, 91 | prova sulla VM |
| 05.2.1 Byte a byte | container: lettura giusta (Python) passa, lunghezza UDP senza intestazione bocciata | 4, 91 | prova sulla VM |
| 05.2.2 Costruisci | container: giusta passa, servizio in ascolto su tutti gli indirizzi bocciato | 4, 91 | prova sulla VM con `ncat` di Rocky (`-c`, eco UDP con `-e /bin/cat`) |
| 05.2.3 Riga | container: filtro di `ss` per stato e porta passa, `grep` (conta anche CLOSE-WAIT) bocciato | 4, 91 | prova sulla VM |
| 05.2.4 Guasto | container: le quattro cause provate, non riparata bocciata, riparata passa | 4, 91, 6, 2 | prova sulla VM; manca la prova «rete rifatta da capo» (stesso meccanismo del 03.3.2, collaudato lì) |
| 06.1.0 Previsioni | a mano, con Claude | — | — |
| 06.1.1 Previsione del filo | container: DORA (client nuovo) e Request-Ack (client che ricorda) passano, sequenze sbagliate bocciate | 8, 21 | prova sulla VM (`dhclient` 4.4 di Rocky: messaggio di INIT-REBOOT) |
| 06.1.2 Costruisci | container: giusta passa, senza prenotazione bocciata | 8, 21, 7, 4 | prova sulla VM |
| 06.1.3 Costruisci | container: giusta passa, senza rotta di ritorno sul server bocciata | 8, 21, 7, 4 | prova sulla VM |
| 06.1.4 Guasto | container: le quattro cause, non riparata bocciata, riparata passa | 8, 21, 7, 4 | prova sulla VM |
| 07.1.0 Previsioni | a mano, con Claude | — | — |
| 07.1.1 Previsione del filo | container: giusta passa, nome inverso non rovesciato bocciato | 12, 40 | prova sulla VM (formato delle righe DNS di `tcpdump` 4.99) |
| 07.1.2 Costruisci | container: giusta passa, senza `local` e con il file hosts bocciata | 12, 40 | prova sulla VM |
| 07.1.3 Risposte | container: letture giuste passano con i due ordini di `nsswitch.conf`, `getent` scambiato con `dig` bocciato | 12, 40 | prova sulla VM: su Rocky `/etc/nsswitch.conf` è un collegamento gestito da `authselect`; verificare che il montaggio per namespace funzioni |
| 07.2.1 Previsione del filo | container: giusta passa, «senza traduzione» bocciata | 12, 40 | prova sulla VM |
| 07.2.2 Costruisci | container: giusta passa, rotta su esterno al posto del NAT bocciata | 12, 40 | prova sulla VM |
| 07.2.3 Costruisci | container: giusta passa, web senza gateway bocciata | 12, 40 | prova sulla VM |
| 07.2.4 Guasto | container: le quattro cause, non riparata bocciata, riparata passa | 12, 40, 1, 9 | prova sulla VM |
