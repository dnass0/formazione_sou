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

## Stato per problema

| Problema | Collaudato dove | Semi provati | Cosa manca |
|---|---|---|---|
| 01.1.0 Previsioni | a mano, con Claude | — | — |
| 01.1.1 Costruisci | container: giusta passa, senza `lo` accesa bocciata | 7, 123 | prova sulla VM |
| 01.1.2 Risposte | container: giuste passano, due sbagliate bocciate | 7, 123 | prova sulla VM |
| 01.1.3 Riga | container: filtro giusto passa, filtro solo `icmp` bocciato | 7, 123 | prova sulla VM |
| 01.1.4 Costruisci | container: giusta passa, con inoltro e rotte (alfa raggiunge beta) bocciata | 7, 123 | prova sulla VM |
