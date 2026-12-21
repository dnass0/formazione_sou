---
tags:
  - lezione
  - reti
aliases:
  - Reti 11.2 — I tunnel
---
# Reti 11.2 — I tunnel

Due sedi lontane vogliono essere una rete sola, ma in mezzo c'è internet, che non conosce i loro indirizzi privati. Un **tunnel** mette ogni pacchetto delle sedi dentro un altro pacchetto, con gli indirizzi pubblici dei due capi. Qui costruisci un tunnel GRE, che unisce due reti diverse, e poi un VXLAN, che fa di due sedi la stessa rete ed è la base delle reti dei container e del cloud. Poi leggi un frame VXLAN byte per byte e fai il conto dei byte che un tunnel ruba.

```sh
cd ~/formazione_sou/studio/lab/reti
sudo ./prepara.sh 11 2 && cd palestra/m11/l2
cat dati/variante.txt
```

> [!info] Le ipotesi di tutta la lezione
> - Hai fatto la lezione 1 e il modulo 10, dove hai costruito i ponti del kernel con le loro porte.
> - «Internet» è un namespace, `inet`: un router fra gli indirizzi pubblici delle due sedi, che non conosce le reti delle sedi. Gli indirizzi pubblici del kit sono fissi: `198.51.100.0/24` per la sede A e `203.0.113.0/24` per la sede B, due reti che la RFC 5737 riserva agli esempi e alla documentazione.
> - Le pagine sono `ip-link(8)` (i tipi `gre` e `vxlan`) e `bridge(8)`. I formati sono nella RFC 2784 (GRE) e nella RFC 7348 (VXLAN).
> - Il tunnel GRE del problema 1 usa il modulo del kernel `ip_gre`, che Rocky carica da solo quando crei l'interfaccia.

## La mappa

| # | Problema | Tipo | Stato |
|---|---|---|---|
| 0 | Previsioni — un pacchetto dentro un altro | Previsioni | — |
| 1 | `p1.sh` — due sedi unite da GRE | Costruisci | — |
| 2 | `p2.sh` — due sedi nella stessa rete con VXLAN | Costruisci | — |
| 3 | `risposte.txt` — un frame VXLAN byte per byte | Byte a byte | — |
| 4 | `risposte.txt` — quanto ruba un tunnel | Risposte | — |

---

## Problema 0 — Previsioni

**Situazione.** Due macchine collegate da un cavo, e sopra il cavo un tunnel VXLAN con indirizzi suoi. Guardi cosa passa sul cavo e cosa sul tunnel.

> [!info] Il contesto
> **Lo scenario.** Nei data center e nel cloud le macchine virtuali e i container dello stesso cliente stanno nella stessa rete anche quando girano su server diversi, in stanze diverse. Sotto, quasi sempre, c'è VXLAN: lo usano Kubernetes con Flannel o Calico, Docker in modalità *swarm* e le reti virtuali di VMware.
> - **Tunnel**: un collegamento virtuale fra due macchine, attraverso una rete che non sa niente di cosa trasporta. Ogni pacchetto entra nel tunnel da un capo e diventa il **carico** (*payload*) di un pacchetto nuovo, con un'intestazione esterna. All'altro capo l'intestazione esterna si toglie e il pacchetto originale prosegue.
> - **Incapsulamento** (modulo 01): è la stessa idea di uno strato dentro l'altro, ma qui un frame Ethernet o un pacchetto IP già completo finisce dentro un altro pacchetto IP.
> - **VXLAN** (*Virtual eXtensible LAN*, «LAN virtuale estensibile», RFC 7348): un tunnel che trasporta frame Ethernet interi dentro pacchetti UDP, sulla porta 4789. Ogni rete virtuale ha un numero, il **VNI** (*VXLAN Network Identifier*), di 24 bit: più di 16 milioni di reti, contro le 4094 delle VLAN.
> - **VTEP** (*VXLAN Tunnel End Point*, «capo del tunnel VXLAN»): la macchina, o l'interfaccia, che mette e toglie l'intestazione esterna. In Linux è un'interfaccia di tipo `vxlan`.
>
> **Perché conta.** Su un tunnel convivono due reti: quella interna, con gli indirizzi che il tunnel trasporta, e quella esterna, con gli indirizzi dei capi. Ogni guasto va cercato nella rete giusta, e ogni cattura va letta sapendo quale delle due stai guardando.

**Compito.** Per ogni riga scrivi **prima** cosa ti aspetti, poi lanciala.

```sh
sudo ip netns add x; sudo ip netns add y
for n in x y; do sudo ip netns exec $n sysctl -qw net.ipv6.conf.all.disable_ipv6=1 net.ipv6.conf.default.disable_ipv6=1; done   # niente IPv6: catture senza rumore
sudo ip link add v netns x type veth peer name v netns y
sudo ip -n x addr add 10.0.0.1/24 dev v; sudo ip -n y addr add 10.0.0.2/24 dev v
sudo ip -n x link set dev v up; sudo ip -n y link set dev v up
sudo ip -n x link add vx0 type vxlan id 42 local 10.0.0.1 remote 10.0.0.2 dstport 4789
sudo ip -n y link add vx0 type vxlan id 42 local 10.0.0.2 remote 10.0.0.1 dstport 4789
sudo ip -n x addr add 192.168.42.1/24 dev vx0; sudo ip -n y addr add 192.168.42.2/24 dev vx0
sudo ip -n x link set dev vx0 up; sudo ip -n y link set dev vx0 up
sudo ip -n x -d link show dev vx0          # quale MTU? cosa riconosci nell'ultima riga?
sudo ip -n x route                          # quali reti, su quali interfacce?
sudo ip netns exec y timeout 4 tcpdump -nn -i v &
sleep 1; sudo ip netns exec x ping -c1 192.168.42.2       # quali pacchetti passano sul cavo v?
sudo ip netns exec y timeout 4 tcpdump -nn -i vx0 &
sleep 1; sudo ip netns exec x ping -c1 192.168.42.2       # e sull'interfaccia del tunnel?
sudo ip netns exec y timeout 4 tcpdump -nn -v -i v &
sleep 1; sudo ip netns exec x ping -c1 -M dont -s 1472 192.168.42.2   # quanti pacchetti sul cavo, per un ping solo?
sudo ip netns del x; sudo ip netns del y
```

`-M dont` chiede a `ping` di lasciare spento il bit DF.

**Verifica.** A mano, con Claude.

**Dopo.** Al primo ping, sul cavo `v` passano due coppie di ARP: perché due, e quale delle due viaggia dentro il tunnel? Che MTU ha `vx0`, e chi l'ha decisa? Il ping da 1500 byte è passato: come ha fatto, se il tunnel aggiunge delle intestazioni, e cosa hai visto sul cavo? Cosa vuol dire la `I` fra le parentesi di `flags [I]`? La cerchi nella RFC 7348, sezione 5.

---

## Problema 1 — `p1.sh`: due sedi unite da GRE

**Situazione.** Due sedi con reti private diverse, `10.X.1.0/24` e `10.X.2.0/24`, devono parlarsi attraverso internet. Il router di internet non conosce le reti delle sedi e non deve impararle: ogni gateway ha un solo indirizzo pubblico.

```text
   sede A                                                    sede B
 +---+       +-----+          +------+          +-----+       +---+
 | a |-------| gwA |----------| inet |----------| gwB |-------| b |
 +---+       +-----+          +------+          +-----+       +---+
                |                                  |
                +========== tunnel GRE ============+
```

| Macchina | Interfaccia | Indirizzo |
|---|---|---|
| `a` | `eth0` | `10.X.1.10/24` |
| `gwA` | `lan` | `10.X.1.1/24` |
| `gwA` | `wan` | `198.51.100.2/24` |
| `inet` | `sede-a` | `198.51.100.1/24` |
| `inet` | `sede-b` | `203.0.113.1/24` |
| `gwB` | `wan` | `203.0.113.2/24` |
| `gwB` | `lan` | `10.X.2.1/24` |
| `b` | `eth0` | `10.X.2.10/24` |
| il tunnel | in `gwA` e in `gwB` | `10.X.99.1/30` e `10.X.99.2/30` |

> [!info] Il contesto
> **Lo scenario.** Due uffici, un contratto internet ciascuno: per farli parlare come una rete privata si costruisce un tunnel fra i due router. GRE è il tunnel più semplice, senza cifratura e senza autenticazione: solo un'intestazione in più. La cifratura arriva con WireGuard e IPsec nel modulo 17, che spesso proteggono proprio un GRE.
> - **GRE** (*Generic Routing Encapsulation*, «incapsulamento generico per l'instradamento», RFC 2784): mette un pacchetto IP (o di un altro protocollo) dentro un pacchetto IP, con in mezzo un'intestazione GRE di 4 byte. Il pacchetto esterno ha **47** nel campo *Protocol* dell'intestazione IPv4: non è né TCP né UDP.
> - **Interfaccia tunnel**: in Linux un tunnel GRE è un'interfaccia di tipo `gre`, con un capo locale e uno remoto. Quello che l'instradamento manda su quell'interfaccia esce incapsulato verso il capo remoto. È un collegamento **punto-punto**: dall'altra parte c'è una macchina sola, e non serve ARP.
>
> **Perché conta.** Il tunnel funziona solo se funziona la rete esterna fra i suoi due capi. Per questo, se un tunnel non va, il primo controllo è un ping fra gli indirizzi pubblici.

**Compito.** `p1.sh` costruisce da zero la rete del disegno, con gli indirizzi della tabella e il numero `X` di `dati/variante.txt`:

- `inet` fa da router fra le due reti pubbliche, e non ha rotte verso le reti `10.X`;
- `gwA` e `gwB` hanno la rotta di default verso `inet`;
- c'è un tunnel GRE fra gli indirizzi pubblici di `gwA` e di `gwB`, con gli indirizzi della tabella (il nome dell'interfaccia lo scegli tu);
- ci sono le rotte che servono perché `a` e `b` si raggiungano attraverso il tunnel.

Il correttore controlla che `inet` non conosca le reti `10.X`, che `gwA` abbia un tunnel GRE, che `a` raggiunga `b` e che il primo salto sia `gwA`. Poi cattura fra `gwA` e `inet`: il ping deve viaggiare dentro GRE, fra i due indirizzi pubblici.

**Verifica.** `sudo ../../../verifica.sh 11 2 1`

<details><summary>Indizio 1</summary>

Costruisci prima la rete esterna e prova un ping da `gwA` a `gwB`, fra gli indirizzi pubblici. Funziona? Senza quello, nessun tunnel può funzionare.

</details>

<details><summary>Indizio 2</summary>

Cosa deve sapere ogni capo del tunnel per incapsulare un pacchetto? Da quale indirizzo parte il pacchetto esterno, e verso quale va? Cercalo in `man ip-link`, al tipo GRE.

</details>

<details><summary>Indizio 3</summary>

Il tunnel è un'interfaccia come le altre. In `gwA`, quale strada deve prendere un pacchetto diretto a `10.X.2.0/24`?

</details>

**Dopo.** Lancia `tracepath -n` da `a` verso `b`: quanti salti vedi, e quale manca? In `ip -d link show` guarda il TTL del tunnel: cosa vuol dire `inherit`, e quale TTL esterno ha un pacchetto partito da `a` con TTL 2? Che MTU ha l'interfaccia GRE, e da dove viene quel numero? Manda da `a` a `b` un ping con il bit DF da 1500 byte: chi risponde, e con quale MTU?

---

## Problema 2 — `p2.sh`: due sedi nella stessa rete con VXLAN

**Situazione.** Ora le due sedi devono essere **la stessa rete**: stesso prefisso `192.168.X.0/24`, e le macchine si trovano con ARP come se fossero sullo stesso switch. Un tunnel come GRE, che collega due reti diverse, non basta: serve un tunnel che porti i frame Ethernet.

```text
   sede A                                                      sede B
 +----+     +-------------+         +------+         +-------------+     +----+
 | a1 |-----| gwA  br0    |---------| inet |---------|    br0  gwB |-----| b1 |
 +----+     |      VTEP   |   wan   +------+   wan   |   VTEP      |     +----+
            +-------------+                          +-------------+
                   |                                        |
                   +========== VXLAN, VNI della variante ===+
```

`a1` ha `192.168.X.11/24` su `eth0`, `b1` ha `192.168.X.12/24` su `eth0`. `gwA`, `gwB` e `inet` hanno gli stessi indirizzi pubblici del problema 1.

> [!info] Il contesto
> **Lo scenario.** Spostare una macchina virtuale da un server all'altro senza cambiarle indirizzo, o tenere nella stessa rete i container di un'applicazione che girano su nodi diversi: in tutti e due i casi lo strato 2 deve attraversare una rete IP. Ogni nodo ha un VTEP, e i VTEP si scambiano i frame dentro UDP.
> - **Il VTEP dentro un ponte**: nel gateway, l'interfaccia `vxlan` è una porta del ponte (modulo 10), come il cavo verso la macchina della sede. Il ponte impara i MAC sulle sue porte, e quelli dell'altra sede li vede arrivare dalla porta `vxlan`.
> - **Niente frammenti** (RFC 7348, sezione 4.3): i VTEP non devono frammentare i pacchetti VXLAN. I frame che non entrano nel tunnel vanno resi più piccoli prima, da chi li manda.
>
> **Perché conta.** Un ponte non manda ICMP: se un frame è troppo grande per la porta da cui deve uscire, lo scarta senza avvisare nessuno. In una rete sovrapposta il limite dei pacchetti va quindi deciso a mano, su ogni macchina.

**Compito.** `p2.sh` costruisce da zero:

- la rete esterna del problema 1 (`gwA`, `gwB`, `inet`, con gli stessi indirizzi pubblici), senza le reti `10.X` e senza GRE;
- in `gwA` e in `gwB` un ponte `br0` che contiene il cavo verso la macchina della sede e un VTEP VXLAN fra gli indirizzi pubblici, con il VNI della variante e la porta UDP 4789;
- `a1` e `b1` con `eth0`, gli indirizzi qui sopra e un'MTU che permetta ai loro pacchetti di attraversare il tunnel senza frammentarsi.

Il correttore controlla che `inet` non conosca `192.168.X.0/24`, il VNI di `gwA`, che `a1` raggiunga `b1` e che `b1` risponda ad ARP, cioè che siano sullo stesso strato 2. Cattura su internet: il ping deve viaggiare dentro VXLAN, con il VNI giusto. Infine manda da `a1` a `b1`, e da `b1` ad `a1`, un ping con il bit DF grande quanto l'MTU di chi lo manda: deve arrivare, e su internet non deve passare nessun frammento.

**Verifica.** `sudo ../../../verifica.sh 11 2 2`

<details><summary>Indizio 1</summary>

Nelle Previsioni il VTEP aveva un indirizzo suo. Qui no: chi ha gli indirizzi, e dove deve stare il VTEP perché i frame di `a1` ci entrino?

</details>

<details><summary>Indizio 2</summary>

Il ponte di `gwA` deve unire due porte: quali? Come si mette un'interfaccia dentro un ponte (modulo 10)?

</details>

<details><summary>Indizio 3</summary>

Il ping grande non arriva? Quanti byte aggiunge il tunnel a un frame? Puoi leggerlo nella RFC 7348 o misurarlo nella cattura delle Previsioni. Quanto può essere grande, allora, un pacchetto di `a1`?

</details>

**Dopo.** Nella riga che crea il VTEP, togli l'indicazione dell'interfaccia esterna se l'avevi messa, o aggiungila se non c'era: che MTU prende il VTEP nei due casi, e perché? In tutti e due i casi, con le macchine a 1500, cosa succede a un ping da 1500 byte con DF? Chi se ne accorge, e da quale indirizzo arriva l'eventuale ICMP? Confrontalo con GRE nel problema 1, dove ad avvisare era un router. Guarda `bridge fdb show` in `gwA`: su quale porta ha imparato il MAC di `b1`, e cosa c'è scritto accanto alle voci del VTEP?

---

## Problema 3 — `risposte.txt`: un frame VXLAN byte per byte

**Situazione.** In `dati/vxlan.txt` c'è un frame catturato sul cavo fra `gwA` e `inet`, mentre `a1` faceva un ping a `b1` attraverso un VXLAN come quello del problema 2. Lo decifri a mano: dentro ci sono due intestazioni Ethernet, due IPv4, un UDP e un VXLAN.

> [!info] Il contesto
> **Lo scenario.** Una cattura su una rete sovrapposta mostra il pacchetto esterno, quello interno o tutti e due, a seconda dello strumento e del punto in cui catturi. Contare i byte a mano serve quando l'analizzatore non riconosce il tunnel, per esempio se usa una porta diversa da 4789, e mostra solo «UDP».
> - **Intestazione VXLAN** (RFC 7348, sezione 5): 8 byte. Un byte di flag (il bit I dice «il VNI è valido»), tre byte riservati, tre byte di VNI e un byte riservato.
> - **Il frame interno**: dopo l'intestazione VXLAN comincia un frame Ethernet intero, con il MAC di destinazione per primo come nel modulo 02. Manca solo il codice di controllo finale (FCS, *Frame Check Sequence*), che VXLAN non trasporta. Anche l'FCS del frame esterno non c'è: le schede lo tolgono prima di passare il frame al sistema.
>
> **Perché conta.** Chi legge il frame dimenticando un'intestazione scambia gli indirizzi esterni con quelli interni, e cerca il guasto nella rete sbagliata.

**Compito.** Aggiungi a `risposte.txt`:

| Chiave | Domanda |
|---|---|
| `ip_esterno_sorgente`, `ip_esterno_destinazione` | Gli indirizzi IPv4 del pacchetto esterno |
| `porta_udp_destinazione` | La porta UDP di destinazione, in decimale |
| `vni` | Il VNI, in decimale |
| `mac_interno_sorgente`, `mac_interno_destinazione` | I MAC del frame interno, nella forma `aa:bb:cc:dd:ee:ff` |
| `ip_interno_sorgente`, `ip_interno_destinazione` | Gli indirizzi IPv4 del pacchetto interno |
| `byte_aggiunti` | Quanti byte ci sono, nel frame catturato, prima del primo byte del frame interno |

Per IPv4 e UDP hai già le RFC 791 e 768 dei moduli 03 e 05.

**Verifica.** `sudo ../../../verifica.sh 11 2 3`

<details><summary>Indizio 1</summary>

Dove finisce l'intestazione Ethernet esterna, e cosa ti dice il suo EtherType su ciò che viene dopo? Quanto è lunga l'intestazione IPv4? Te lo dice il suo primo byte.

</details>

<details><summary>Indizio 2</summary>

Dopo l'IPv4 viene UDP, che ha 8 byte: in quale coppia di byte sta la porta di destinazione? E subito dopo l'UDP, cosa comincia?

</details>

**Dopo.** La porta UDP di origine cambia da un flusso all'altro: perché VXLAN la usa così? La risposta è nella RFC 7348, sezione 5, alla voce *Source Port*. Cosa succederebbe a questo tunnel dietro un firewall che lascia passare solo TCP?

---

## Problema 4 — `risposte.txt`: quanto ruba un tunnel

**Situazione.** Prima di costruire una rete sovrapposta si fa il conto dei byte: quanti ne aggiunge il tunnel, e quindi quale MTU resta dentro.

> [!info] Il contesto
> **Lo scenario.** Dove la rete fisica resta a 1500 byte, sono le macchine dentro il tunnel a dover scendere sotto 1500. Dove invece la rete fisica è tua, puoi alzarla con i jumbo frame: AWS, per esempio, permette 9001 byte fra le macchine della stessa rete virtuale.
> - **Sovraccarico** (*overhead*): i byte di intestazione che il tunnel aggiunge a ogni pacchetto che trasporta.
> - **MTU interna**: l'MTU che resta ai pacchetti dentro il tunnel, quando il tunnel viaggia su un collegamento con un'MTU data.
>
> **Perché conta.** Un conto sbagliato di pochi byte non si vede con il ping piccolo, ma rompe ogni trasferimento grande (lezione 3).

**Compito.** Aggiungi a `risposte.txt` i valori in byte, in decimale. Le ipotesi del conto sono: intestazioni senza opzioni (IPv4 20 byte, IPv6 40), GRE senza campi facoltativi, UDP 8, VXLAN 8, Ethernet 14 senza etichetta 802.1Q.

| Chiave | Domanda |
|---|---|
| `overhead_gre_ipv4` | Quanti byte aggiunge GRE su IPv4 a un pacchetto IP |
| `mtu_interna_gre` | L'MTU dentro un GRE su IPv4, su un collegamento da 1500 |
| `overhead_vxlan_ipv6` | Quanti byte aggiunge VXLAN a un pacchetto IP, quando il tunnel viaggia su IPv6 |
| `mtu_interna_vxlan_ipv6` | L'MTU dentro un VXLAN su IPv6, su un collegamento da 1500 |
| `mtu_trasporto_vxlan` | L'MTU minima del collegamento perché dentro un VXLAN su IPv4 restino 1500 byte |

**Verifica.** `sudo ../../../verifica.sh 11 2 4`

<details><summary>Indizio 1</summary>

Per VXLAN su IPv4 il numero ce l'hai già, dal problema 3. Cosa cambia, fra IPv4 e IPv6, nell'intestazione esterna?

</details>

<details><summary>Indizio 2</summary>

GRE trasporta un pacchetto IP, non un frame Ethernet. Quali intestazioni ci sono fra l'inizio del pacchetto esterno e l'inizio di quello interno?

</details>

**Dopo.** Perché VXLAN ruba più byte di GRE? Cosa compri, con quei byte in più? Se il GRE avesse anche il campo chiave (*key*, 4 byte), quanto resterebbe dentro? Nel modulo 20 Kubernetes con Flannel dà ai pod un'MTU più bassa di 1500: quale ti aspetti, e perché?

---

## Diario

Domande numerate, risposte e correzioni di questa lezione.


---

← [Lezione 1](l1-mtuFrammentazione.md) · ↑ [Modulo 11](README.md) · → [Lezione 3](l3-ilBucoNero.md)
