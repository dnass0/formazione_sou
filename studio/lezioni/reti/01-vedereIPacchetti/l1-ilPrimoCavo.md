---
tags:
  - lezione
  - reti
aliases:
  - Reti 01.1 — Il primo cavo
---
# Reti 01.1 — Il primo cavo

Per studiare la rete servono macchine da collegare. Invece di accendere dieci VM, qui ne crei di finte dentro la VM «reti»: ognuna è un **namespace di rete**, e le colleghi con cavi finti. Poi guardi cosa ci passa, un pacchetto alla volta.

```sh
cd ~/formazione_sou/studio/lab/reti
sudo ./prepara.sh 01 1 && cd palestra/m01/l1
cat dati/variante.txt          # gli indirizzi della tua variante
```

> [!info] Prima di cominciare: le ipotesi di tutta la lezione
> - Sei nella VM «reti» (`vagrant ssh`), con un utente che può usare `sudo`. Tutti i comandi di rete di questa lezione vogliono i privilegi di root, perché cambiano la rete del kernel.
> - La VM ha una sua rete «vera» (la scheda da cui entri con `vagrant ssh`): **non la tocchi mai**. Tutto ciò che costruisci vive dentro namespace nuovi.
> - Il correttore, nei problemi Costruisci, cancella tutti i namespace e lancia il tuo script da zero.

## La mappa

| # | Problema | Tipo | Stato |
|---|---|---|---|
| 0 | Previsioni — una macchina dentro la macchina | Previsioni | — |
| 1 | `p1.sh` — due macchine e un cavo | Costruisci | — |
| 2 | `risposte.txt` — buste dentro buste | Risposte | — |
| 3 | `p3.sh` — contare in una cattura | Riga | — |
| 4 | `p4.sh` — due cavi e un centro | Costruisci | — |

---

## Problema 0 — Previsioni

**Situazione.** Prima di costruire, guardi cosa c'è. Ogni previsione sbagliata è una regola che non conosci ancora.

> [!info] Il contesto
> **Lo scenario.** I container (Docker, Podman, Kubernetes) sono processi che vedono una rete tutta loro. Il meccanismo del kernel che lo permette è lo stesso che usi qui.
> - **Namespace** (inglese, «spazio dei nomi»): un recinto del kernel. Un processo dentro un namespace di rete vede solo le interfacce, gli indirizzi, le rotte e le porte di quel recinto.
> - **`ip`**: il comando che legge e cambia la rete del kernel su Linux, dal pacchetto `iproute` (in passato si usavano `ifconfig` e `route`, oggi superati). Si scrive `ip OGGETTO AZIONE`: l'oggetto è ciò su cui lavori (`link`, `addr`, `route`, `netns`...).
> - **Interfaccia** (*link*, per `ip`): il punto da cui una macchina manda e riceve dati, fisico o virtuale. `lo` (*loopback*, «anello di ritorno») è l'interfaccia con cui la macchina parla con se stessa.
>
> **Perché conta.** Se non sai in quale namespace stai lanciando un comando, leggi la rete sbagliata e ripari la cosa sbagliata.

**Compito.** Per ogni riga scrivi **prima** cosa ti aspetti e perché, poi lanciala.

```sh
ip link
sudo ip netns add prova
ip netns list
sudo ip netns exec prova ip link
sudo ip netns exec prova ping -c1 127.0.0.1
sudo ip -n prova link set lo up
sudo ip netns exec prova ping -c1 127.0.0.1
sudo ip netns exec prova ip route
ls -l /run/netns/
sudo ip netns exec prova bash -c 'echo $$; ip link'
sudo ip netns del prova
```

**Verifica.** A mano, con Claude.

**Dopo.** Quante interfacce ha un namespace appena nato, e in che stato? Perché il primo ping a `127.0.0.1` fallisce? Cosa c'è in `/run/netns/`, e perché il namespace sopravvive anche quando nessun processo ci gira dentro? Che differenza c'è fra `ip netns exec prova ip link` e `ip -n prova link`?

---

## Problema 1 — `p1.sh`: due macchine e un cavo

**Situazione.** Ti serve un laboratorio minimo: due macchine collegate da un cavo, per guardare il primo pacchetto. Lo vuoi riproducibile: uno script che, lanciato su una VM pulita, costruisce sempre la stessa rete.

> [!info] Il contesto
> **Lo scenario.** Chi lavora su reti virtuali (container, macchine virtuali, cloud) costruisce collegamenti che non esistono fisicamente. Il kernel Linux ha interfacce virtuali apposta.
> - **veth** (*virtual Ethernet*): un cavo virtuale con due estremità, che nascono insieme. Ciò che una estremità trasmette, l'altra lo riceve. Un'estremità può stare in un namespace e l'altra in un altro.
> - **Indirizzo con prefisso** (`10.1.2.1/24`): l'indirizzo della macchina e, dopo la barra, quanti bit indicano la rete (lo hai visto nel [Capitolo 16](../../../../docs/libro/16-fondamenti-networking.md)).
> - **Infrastructure as Code** (inglese, «infrastruttura come codice»): descrivere una rete o un server in un file che la costruisce, invece di farlo a mano. Lo script si può rileggere, correggere e rilanciare.
>
> **Perché conta.** Una rete fatta a mano non si rifà uguale: il giorno dopo manca un pezzo e non sai quale.

**Compito.** `p1.sh` costruisce da zero questa rete (gli indirizzi sono in `dati/variante.txt`):

```text
   namespace alfa                          namespace beta
  +---------------+                       +---------------+
  |  lo  (accesa) |                       |  lo  (accesa) |
  |  veth-a ------+-----------------------+------ veth-b  |
  |  10.A.B.1/24  |                       |  10.A.B.2/24  |
  +---------------+                       +---------------+
```

- I due namespace si chiamano `alfa` e `beta`; ognuno ha solo `lo` e la sua estremità del cavo, con i nomi del disegno.
- Il correttore cancella tutti i namespace, lancia `sudo bash p1.sh` e controlla: nomi, indirizzi, interfacce accese, `alfa` e `beta` si rispondono con `ping`, ognuno risponde a se stesso su `127.0.0.1`.
- Lo script deve finire con codice 0.

**Verifica.** `sudo ../../../verifica.sh 01 1 1`

<details><summary>Indizio 1</summary>

Prima di scrivere lo script, costruisci la rete a mano, un pezzo alla volta, e guarda dopo ogni comando cosa è cambiato. Quali oggetti di `ip` ti servono? Ricordi l'elenco del problema 0?

</details>

<details><summary>Indizio 2</summary>

Un cavo veth ha due estremità che nascono insieme: in `man ip-link` cerca il tipo `veth`. Puoi crearle già nel namespace giusto, oppure crearle e poi spostarle: quale parola di `ip link set` sposta un'interfaccia in un altro namespace?

</details>

<details><summary>Indizio 3</summary>

Hai messo gli indirizzi ma il ping non va? Guarda lo stato delle interfacce con `ip -n alfa link`: cosa vuol dire `DOWN`, e chi le accende? E `lo` di `beta`?

</details>

**Dopo.** Cosa succede se lanci `p1.sh` due volte di fila, e perché? Come lo renderesti rilanciabile? Dopo aver cancellato il namespace `alfa`, cosa resta di `veth-b`? Perché l'indirizzo va su `veth-a` e non sul namespace?

---

## Problema 2 — `risposte.txt`: buste dentro buste

**Situazione.** In `dati/ping.pcap` c'è un solo ping fra `alfa` e `beta`, registrato dalla parte di `beta`. Prima di fidarti di ciò che vedi, impari a leggerlo: ogni pacchetto è una busta dentro una busta.

> [!info] Il contesto
> **Lo scenario.** Quando una rete non va, si cattura il traffico e lo si legge. È il primo strumento di chi fa reti, dall'helpdesk all'ingegnere di rete.
> - **`tcpdump`** (*TCP dump*, «scarico di TCP»: nato nel 1988 per studiare la congestione di TCP): legge i pacchetti da un'interfaccia o da un file e li stampa. Pagine `tcpdump(8)` e `pcap-filter(7)`.
> - **pcap** (*packet capture*): il formato dei file con i pacchetti registrati. Lo leggono `tcpdump`, `tshark` e Wireshark.
> - **Incapsulamento** (dal latino *capsula*, «piccola scatola»: chiudere qualcosa in una scatola): ogni strato mette i dati dello strato sopra dentro la sua busta, con un'intestazione propria davanti. Il ping è un messaggio **ICMP** (*Internet Control Message Protocol*), dentro un pacchetto **IP**, dentro un **frame Ethernet**.
> - **Frame** (inglese, «telaio, cornice»): l'unità di dati dello strato di collegamento, Ethernet qui.
>
> **Perché conta.** Chi legge una cattura senza sapere quale busta sta guardando confonde gli indirizzi dei diversi strati, e cerca il guasto nello strato sbagliato.

**Compito.** Leggendo `dati/ping.pcap` con `tcpdump` (il file è tuo: non serve `sudo` per leggerlo), aggiungi a `risposte.txt` (in questa cartella):

| Chiave | Domanda |
|---|---|
| `ethertype_ipv4` | Il numero che, nell'intestazione Ethernet, dice «dentro c'è un pacchetto IPv4», in esadecimale |
| `protocollo_ip_icmp` | Il numero che, nell'intestazione IP, dice «dentro c'è ICMP», in decimale |
| `tipo_icmp_richiesta` | Il tipo ICMP della richiesta di eco |
| `tipo_icmp_risposta` | Il tipo ICMP della risposta |
| `byte_intestazione_ethernet` | Quanti byte occupa l'intestazione Ethernet in questi frame |
| `mac_sorgente_richiesta` | L'indirizzo MAC da cui parte la richiesta |
| `ttl_richiesta` | Il TTL della richiesta, come arriva a `beta` |

Il formato è `chiave: valore`, una riga per chiave.

**Verifica.** `sudo ../../../verifica.sh 01 1 2`

<details><summary>Indizio 1</summary>

`tcpdump` letto da un file senza altro stampa una riga per pacchetto, ma non tutte le buste. In `man tcpdump` cerca come fargli stampare anche l'intestazione dello strato di collegamento, e come renderlo più loquace.

</details>

<details><summary>Indizio 2</summary>

Alcuni numeri `tcpdump` non li stampa mai a parole: ti servono i byte. Come gli chiedi di mostrare il pacchetto in esadecimale? Contando i byte dall'inizio, dove finisce la prima busta? Le tabelle dei numeri (tipi ICMP, protocolli IP) sono anche nella VM: guarda `/etc/protocols`.

</details>

**Dopo.** Chi ha scelto il MAC sorgente, e chi il TTL? Perché la lunghezza che `tcpdump` scrive per il frame è diversa da quella del pacchetto IP? Dove sta, nel pacchetto, il numero che lega la risposta alla sua richiesta?

---

## Problema 3 — `p3.sh`: contare in una cattura

**Situazione.** In `dati/misto.pcap` c'è un po' di tutto fra `alfa` e `beta`: ping nei due sensi, qualche datagramma UDP e le risposte d'errore. Ti chiedono quante richieste di eco ha mandato `alfa`, e il numero deve uscire da un comando, non dal tuo conto a occhio.

> [!info] Il contesto
> **Lo scenario.** Le catture vere hanno migliaia di pacchetti. Si filtra prima di guardare: «solo ICMP», «solo da questo indirizzo», «solo le richieste».
> - **Filtro BPF** (*Berkeley Packet Filter*): il piccolo linguaggio con cui si dice a `tcpdump` quali pacchetti tenere; il kernel lo esegue prima di copiarli. Pagina `pcap-filter(7)`.
> - **Richiesta di eco** (*echo request*): il messaggio ICMP che manda `ping`; la **risposta di eco** (*echo reply*) è quella che torna.
>
> **Perché conta.** Un filtro troppo largo conta anche le risposte o i messaggi d'errore, e il numero sembra giusto finché qualcuno non lo controlla.

**Compito.** `p3.sh` contiene **una sola riga di comando** (pipe ammesse) che, lanciata da questa cartella, stampa solo il numero di richieste di eco ICMP mandate da `alfa` in `dati/misto.pcap`. Deve usare `tcpdump`.

**Verifica.** `sudo ../../../verifica.sh 01 1 3`. Il correttore lancia la riga su una copia di `dati/`.

<details><summary>Indizio 1</summary>

Prima guarda tutta la cattura, poi aggiungi un filtro alla volta e guarda cosa sparisce. Quali pacchetti ICMP ci sono, oltre a quelli che vuoi?

</details>

<details><summary>Indizio 2</summary>

In `man pcap-filter` cerca come si fa riferimento a un campo dell'intestazione ICMP, e quali nomi simbolici esistono per i suoi tipi. Come si dice «e» fra due condizioni?

</details>

**Dopo.** Perché nella cattura ci sono messaggi ICMP che nessuno ha chiesto con `ping`? Cosa dicono? Il filtro lo applica `tcpdump` o il kernel?

---

## Problema 4 — `p4.sh`: due cavi e un centro

**Situazione.** Aggiungi una terza macchina, `centro`, collegata con un cavo ad `alfa` e con un altro a `beta`. Ogni cavo è una rete a sé. Prima di provarlo, prevedi: `alfa` riuscirà a parlare con `beta`?

> [!info] Il contesto
> **Lo scenario.** È la forma di ogni rete con un router: una macchina in mezzo con un piede in più reti. In questo problema però `centro` è solo una macchina con due schede.
> - **Rete** (qui): l'insieme degli indirizzi che condividono lo stesso prefisso, come `10.X.1.0/24`. Due macchine sulla stessa rete si parlano direttamente.
> - **Rotta**: una riga della tabella del kernel che dice «per arrivare a quella rete, esci da qui». `ip route` la mostra.
>
> **Perché conta.** Capire perché due macchine *non* si parlano vale quanto farle parlare: è la base di ogni isolamento e di ogni guasto.

**Compito.** `p4.sh` costruisce da zero questa rete (indirizzi in `dati/variante.txt`):

```text
  +------------+                  +---------------------+                  +------------+
  | alfa       |                  | centro              |                  | beta       |
  | eth0 ------+------------------+-- ver-alfa          |                  |            |
  | 10.X.1.2/24|                  |   10.X.1.1/24       |                  |            |
  +------------+                  |          ver-beta --+------------------+---- eth0   |
                                  |          10.X.2.1/24|                  | 10.X.2.2/24|
                                  +---------------------+                  +------------+
```

- Tre namespace `alfa`, `beta`, `centro`, con le interfacce e gli indirizzi del disegno, `lo` accesa.
- Il correttore controlla che `alfa` e `beta` raggiungano `centro` e viceversa, e che **`alfa` non raggiunga `beta`** (né `beta` `alfa`). Non aggiungere niente oltre al disegno.

**Verifica.** `sudo ../../../verifica.sh 01 1 4`

<details><summary>Indizio 1</summary>

Due interfacce in due namespace diversi possono chiamarsi tutte e due `eth0`? Perché sì o perché no?

</details>

<details><summary>Indizio 1 bis (se <code>ip</code> risponde «File exists»)</summary>

Quale namespace ha già un'interfaccia chiamata `eth0`? Guarda `ip link` nella VM. E da quale namespace stai lanciando il comando che crea il cavo? Sul kernel di Rocky 9 il nome della prima estremità si controlla lì, prima che il cavo arrivi a destinazione.

</details>

<details><summary>Indizio 2</summary>

Prima di lanciare il ping da `alfa` a `beta`, guarda `ip -n alfa route`. Quali reti conosce `alfa`? Cosa farà il kernel di `alfa` con un pacchetto per un indirizzo che non è in nessuna di quelle reti?

</details>

**Dopo.** Quale messaggio d'errore stampa il ping da `alfa` a `beta`, e chi lo produce? Cosa servirebbe perché `alfa` e `beta` si parlino? Lo farai nel modulo 03: prova a dire già ora quali due cose mancano, una in `alfa` e una in `centro`.

---

## Diario

Domande numerate, risposte e correzioni di questa lezione.


---

↑ [Modulo 01](README.md) · → [Modulo 02](../02-ethernetArp/README.md)
