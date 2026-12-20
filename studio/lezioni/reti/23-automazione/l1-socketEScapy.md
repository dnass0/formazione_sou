---
tags:
  - lezione
  - reti
aliases:
  - Reti 23.1 — Socket e Scapy
---
# Reti 23.1 — Socket e Scapy

Ogni programma di rete, da `curl` a un database, parla con la rete attraverso i socket del kernel: apre, manda, riceve, chiude. Qui scrivi due programmi in Python. Il primo è un piccolo server TCP a righe, dello stesso tipo dei protocolli di testo che hai già incontrato (HTTP/1.1, SMTP, Redis). Il secondo trova le macchine vive di una LAN costruendo a mano le richieste ARP.

```sh
cd ~/formazione_sou/studio/lab/reti
sudo ./prepara.sh 23 1 && cd palestra/m23/l1
cat dati/variante.txt
```

> [!info] Le ipotesi di tutta la lezione
> - Hai fatto i moduli 02 (Ethernet e ARP), 05 (TCP, UDP, socket, `ss`) e la lezione 18.1 (HTTP scritto a mano).
> - **Python.** È la prima lezione in cui scrivi Python (la versione 3.9 di Rocky 9, il comando `python3`). Se non l'hai mai usato, prima leggi il tutorial ufficiale, capitoli 3, 4, 5, 7 e 8 (<https://docs.python.org/3.9/tutorial/>): tipi, cicli, funzioni, liste e dizionari, file, eccezioni. La documentazione di ogni modulo è anche sulla VM, senza internet: `pydoc3 socket`, `pydoc3 socketserver`, `pydoc3 threading`.
> - **I tuoi programmi girano nei namespace**, lanciati da te con `sudo ip netns exec NOME python3 FILE ...`.
> - **La rete delle Previsioni** (con `--prova`): `cli` (`10.X.23.20`) e `srv` (`10.X.23.10`), collegati da un cavo.
> - **La rete del problema 2** la accende il correttore: una LAN `10.X.24.0/24` con uno switch, da quattro a sei macchine con indirizzi sparsi, e `cli` collegato con l'interfaccia `lan` (`10.X.24.1`).
> - **Scapy** (pacchetto `python3-scapy`, da EPEL, installato dal provisioning): una libreria Python per costruire, mandare, catturare e leggere pacchetti campo per campo. Documentazione: `pydoc3 scapy` e la guida ufficiale (<https://scapy.readthedocs.io/>).

## La mappa

| # | Problema | Tipo | Stato |
|---|---|---|---|
| 0 | Previsioni — socket TCP e UDP, un pacchetto fatto a mano | Previsioni | — |
| 1 | `p1.py` — un server a righe | Costruisci | — |
| 2 | `p2.py` — chi c'è nella LAN | Costruisci | — |

---

## Problema 0 — Previsioni

**Situazione.** Accendi la rete delle Previsioni con il comando di `dati/variante.txt`. Al posto di `X` metti il numero della variante.

> [!info] Il contesto
> **Lo scenario.** Un socket è il punto in cui un programma attacca la rete: lo crea con una chiamata al kernel, e da lì in poi tutto (l'apertura di TCP, le ritrasmissioni, la coda dei byte) lo fa il kernel. Capire cosa fa il kernel da solo e cosa deve fare il programma spiega metà dei guasti dei servizi.
> - **Socket** (in inglese «presa»): l'oggetto del kernel che rappresenta un capo di una comunicazione. In Python lo crea `socket.socket(FAMIGLIA, TIPO)`: la famiglia è `AF_INET` per IPv4 (*address family*, «famiglia di indirizzi»), il tipo è `SOCK_STREAM` per TCP (un flusso di byte) o `SOCK_DGRAM` per UDP (datagrammi, cioè messaggi separati).
> - **Le chiamate di un server TCP**: `bind` (lega il socket a un indirizzo e una porta), `listen` (lo mette in ascolto: da qui il kernel accetta le connessioni da solo e le mette in coda), `accept` (il programma prende dalla coda una connessione già aperta, e ottiene un socket nuovo per parlarci).
> - **Scapy** costruisce un pacchetto sovrapponendo gli strati con l'operatore `/`: `IP(dst=...)/ICMP()` è un pacchetto IP che contiene un ICMP. I campi che non scrivi li riempie lui, con i valori sensati.
>
> **Perché conta.** Ogni servizio che scriverai, e ogni strumento di automazione, sta sopra queste chiamate. Quando un servizio «accetta le connessioni ma non risponde», la ragione si vede solo sapendo che il kernel le accetta per conto suo.

**Compito.** Per ogni riga scrivi **prima** cosa ti aspetti, poi lanciala.

```sh
sudo ip netns exec srv python3 -c 'import socket, time
s = socket.socket(socket.AF_INET, socket.SOCK_STREAM); s.bind(("0.0.0.0", 7000)); s.listen(); time.sleep(120)' &
sudo ip netns exec srv ss -tln                         # cosa c'è in ascolto?
sudo ip netns exec cli ncat -v -z 10.X.23.10 7000      # il server non chiama mai accept: la connessione si apre?
sudo ip netns exec srv ss -tn                          # in che stato è la connessione, dalla parte di srv?
sudo ip netns exec cli ncat -v -z 10.X.23.10 7001      # e su una porta dove nessuno ascolta?
sudo ip netns exec cli python3 -c 'import socket
u = socket.socket(socket.AF_INET, socket.SOCK_DGRAM); u.sendto(b"ciao", ("10.X.23.10", 7000)); print("mandato")'
                                                       # nessuno ascolta in UDP sulla 7000: cosa stampa?
sudo ip netns exec cli python3 -c 'from scapy.all import IP, ICMP; p = IP(dst="10.X.23.10")/ICMP(); p.show()'
                                                       # quali campi ha riempito Scapy, e con che valori?
sudo ip netns exec cli python3 -c 'from scapy.all import IP, ICMP, sr1; print(sr1(IP(dst="10.X.23.10")/ICMP(), timeout=2, verbose=0).summary())'
                                                       # cosa torna?
```

**Verifica.** A mano, con Claude.

**Dopo.** Chi ha fatto la stretta di mano di TCP sulla 7000, se il programma non ha mai chiamato `accept`? Cosa succede quando la coda di `listen` è piena? Perché `sendto` di UDP non si è accorto di niente, e cosa è tornato indietro sul filo (prova con `tcpdump` su `cli`)? Perché Scapy deve girare come root?

---

## Problema 1 — `p1.py`: un server a righe

**Situazione.** Il gruppo che gestisce i server vuole un piccolo servizio di prova da mettere dietro i bilanciatori: risponde a comandi di testo, una riga per volta, e serve a vedere al volo se una macchina è viva e se ha l'ora giusta.

> [!info] Il contesto
> **Lo scenario.** Molti protocolli veri sono così: il client manda una riga, il server risponde con una riga (Redis, memcached, SMTP; il «ping» dei controlli di salute dei bilanciatori). Un server vero deve servire più clienti insieme e non deve cadere quando un client sbaglia o se ne va.
> - **Server concorrente**: un server che serve più clienti nello stesso momento. Senza, un cliente fermo blocca tutti gli altri. I modi classici sono un *thread* (un filo di esecuzione in più nello stesso processo) per ogni cliente, oppure un solo filo che guarda molti socket insieme (`select`, *multiplexing*). La libreria standard ha `socketserver` e `threading`.
> - **Riga**: una sequenza di byte che finisce con il carattere `\n` (*line feed*, «a capo»). TCP è un flusso di byte, non di righe: una riga può arrivare in due pezzi, o due righe in un pezzo solo. Le righe le deve ricomporre il programma.
> - **UTC** (*Coordinated Universal Time*, «tempo coordinato universale»): l'ora di riferimento senza fuso. La forma `2026-12-20T09:30:00Z` è quella dello standard ISO 8601 (RFC 3339): la `T` separa data e ora, la `Z` vuol dire UTC.
>
> **Perché conta.** Un servizio che si blocca per un cliente lento, o cade per una riga malformata, va giù proprio quando serve: sotto carico, o quando qualcuno lo scansiona.

**Compito.** `p1.py PORTA` è un server TCP che ascolta su tutti gli indirizzi, sulla porta che riceve come argomento. Per ogni riga che riceve risponde con una riga:

| Riga ricevuta | Risposta |
|---|---|
| `PING` | `PONG` |
| `ORA` | l'ora UTC, nella forma `2026-12-20T09:30:00Z` |
| `SOMMA A B` (due numeri interi) | la loro somma, per esempio `42` |
| `ESCI` | nessuna: chiude la connessione con quel cliente |
| qualunque altra cosa, compreso `SOMMA` con argomenti che non sono numeri | `ERRORE` |

Il correttore lancia `p1.py` in `srv` sulla porta della tua variante e, da `cli`: manda una serie di comandi giusti e sbagliati; chiede l'ora e la confronta con quella vera (cinque secondi di tolleranza); tiene aperta una connessione senza dire niente e intanto, da un'altra, manda `PING`; apre una connessione, manda mezza riga e chiude; infine controlla che il server risponda ancora e che il processo sia vivo.

**Verifica.** `sudo ../../../verifica.sh 23 1 1`

<details><summary>Indizio 1</summary>

Comincia da un server che serve un cliente solo e risponde solo a `PING`, e provalo con `ncat` da `cli`. Poi apri due `ncat` insieme: cosa succede al secondo, finché il primo resta collegato?

</details>

<details><summary>Indizio 2</summary>

Un cliente se ne va a metà, o manda `SOMMA 2 x`, e il server si ferma? Leggi l'errore che stampa: quale riga del tuo programma lo solleva, e cosa dovrebbe fare il server in quel caso, invece di cadere?

</details>

**Dopo.** Cosa vedi con `ss -tn` in `srv` mentre tre clienti sono collegati? Quanti socket ha il server, e perché uno in più dei clienti? Cosa cambierebbe usare un thread per cliente con diecimila clienti, e perché i server molto carichi usano invece un filo solo con `select` o `epoll`?

---

## Problema 2 — `p2.py`: chi c'è nella LAN

**Situazione.** Arrivi in un ufficio di cui nessuno ha l'elenco delle macchine. Prima di qualunque altra cosa vuoi sapere chi c'è sulla LAN, con il suo indirizzo fisico, anche le macchine che non rispondono al ping.

> [!info] Il contesto
> **Lo scenario.** Una macchina con il firewall può ignorare il ping, ma non può ignorare ARP: se non risponde alle richieste ARP, nessuno le può parlare in IPv4. Per questo la scansione ARP è il modo più affidabile di contare le macchine di una LAN (lo fanno `arp-scan`, `nmap -sn` sulle reti locali, molti inventari automatici).
> - **Richiesta ARP** (modulo 02): «chi ha l'indirizzo IP tale? lo dica a me». Va in *broadcast* (`ff:ff:ff:ff:ff:ff`), e risponde solo chi ha quell'indirizzo, con il suo MAC.
> - **Rete in notazione CIDR** (*Classless Inter-Domain Routing*, modulo 03): `10.X.24.0/24` vuol dire gli indirizzi da `10.X.24.0` a `10.X.24.255`; quelli da interrogare sono gli indirizzi delle macchine, da `.1` a `.254`.
>
> **Perché conta.** L'inventario della rete è il primo passo di ogni lavoro: documentare, mettere in sicurezza, migrare. E costruire una richiesta campo per campo è il modo più diretto di vedere cosa c'è davvero dentro un protocollo.

**Compito.** `p2.py RETE` riceve una rete in notazione CIDR, manda una richiesta ARP a ogni indirizzo delle macchine di quella rete dall'interfaccia `lan`, e stampa una riga per ogni macchina che risponde:

```text
INDIRIZZO_IP INDIRIZZO_MAC
```

in ordine di indirizzo IP crescente (come numeri, non come testo: `.9` viene prima di `.10`), con i MAC in minuscolo e i due punti, una riga per macchina anche se risponde due volte, e niente altro sull'uscita (i messaggi, se ne vuoi, vanno sull'errore standard). Non deve elencare `cli` stesso.

Il correttore accende la LAN, lancia `p2.py 10.X.24.0/24` in `cli` (al massimo sessanta secondi) e confronta l'uscita con l'elenco vero.

**Verifica.** `sudo ../../../verifica.sh 23 1 2`

<details><summary>Indizio 1</summary>

Prima una richiesta sola, a un indirizzo che sai che c'è: in Scapy, quali strati servono per una richiesta ARP, e a quale indirizzo Ethernet va mandata? Prova in `cli` e guarda con `tcpdump` cosa parte e cosa torna.

</details>

<details><summary>Indizio 2</summary>

Mandare una richiesta e aspettare la risposta, 254 volte di seguito, è lento. Scapy ha una funzione che manda molti pacchetti e raccoglie tutte le risposte insieme, allo strato 2: cercala in `pydoc3 scapy.sendrecv`. Come costruisci molti pacchetti in una volta sola, a partire da una rete?

</details>

**Dopo.** Perché la scansione ARP non funziona per una rete dietro un router? Cosa vedrebbe un difensore che guarda la LAN durante la tua scansione (pensa alla difesa della lezione 22.1)? Cosa succede alla cache ARP delle macchine che hai interrogato?

---

## Diario

Domande numerate, risposte e correzioni di questa lezione.


---

↑ [Modulo 23](README.md) · → [Lezione 2](l2-unApiRest.md)
