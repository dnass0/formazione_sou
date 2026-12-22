---
tags:
  - lezione
  - reti
aliases:
  - Reti 10.1 — Le VLAN
---
# Reti 10.1 — Le VLAN

Nel modulo 02 uno switch era una rete sola: tutti vedevano i broadcast di tutti. Le **VLAN** dividono lo stesso switch, e gli stessi cavi, in più reti separate, come se gli switch fossero tanti. Qui separi due gruppi di macchine su un solo switch, porti le VLAN da uno switch all'altro su un solo cavo, leggi l'etichetta che lo rende possibile e fai parlare due VLAN con un router collegato con un cavo solo.

```sh
cd ~/formazione_sou/studio/lab/reti
sudo ./prepara.sh 10 1 && cd palestra/m10/l1
cat dati/variante.txt
```

> [!info] Le ipotesi di tutta la lezione
> - Hai fatto la Tappa 1: sai costruire switch (modulo 02), router e rotte (modulo 03) e leggere un frame byte per byte.
> - Lo switch è ancora un ponte del kernel Linux (`bridge`), ma con il **filtro VLAN** acceso: così si comporta come uno switch gestito. Le pagine sono `ip-link(8)` (tipo `bridge` e tipo `vlan`) e `bridge(8)` (oggetto `vlan`).
> - Le VLAN hanno numeri da 1 a 4094; i tuoi sono in `dati/variante.txt`. La VLAN 1 esiste di default su ogni porta di un ponte con filtro VLAN.
> - In questa lezione IPv6 resta acceso nelle macchine che crei: le catture avranno anche qualche messaggio IPv6, da ignorare.

## La mappa

| # | Problema | Tipo | Stato |
|---|---|---|---|
| 0 | Previsioni — un'etichetta sul frame | Previsioni | — |
| 1 | `p1.sh` — due reti sullo stesso switch | Costruisci | — |
| 2 | `p2.sh` — le VLAN da uno switch all'altro | Costruisci | — |
| 3 | `risposte.txt` — l'etichetta byte a byte | Byte a byte | — |
| 4 | `p4.sh` — un router con un cavo solo | Costruisci | — |

---

## Problema 0 — Previsioni

**Situazione.** Prima di dividere uno switch, guardi cosa cambia in un frame quando porta un'etichetta.

> [!info] Il contesto
> **Lo scenario.** In un'azienda la stessa rete di cavi porta gli uffici, i telefoni, le telecamere e la rete degli ospiti, ognuno nella sua VLAN. Nel cloud e nei data center la stessa idea torna con altri nomi (modulo 11).
> - **VLAN** (*Virtual Local Area Network*, «rete locale virtuale»): un gruppo di porte che si comporta come uno switch a sé. Un broadcast di una VLAN non esce dalla VLAN.
> - **802.1Q**: lo standard IEEE che dice come un frame porta il numero della sua VLAN: quattro byte in più, l'**etichetta** (*tag*), inseriti nell'intestazione Ethernet.
> - **Interfaccia VLAN** (in Linux, tipo `vlan`): un'interfaccia costruita sopra un'altra, che manda i frame con l'etichetta e riceve solo quelli con la sua.
>
> **Perché conta.** Due macchine nella stessa rete IP ma in VLAN diverse non si vedono: il guasto sembra di indirizzi, ed è di strato 2.

**Compito.** Per ogni riga scrivi **prima** cosa ti aspetti, poi lanciala.

```sh
sudo ip netns add v1; sudo ip netns add v2
for n in v1 v2; do sudo ip netns exec $n sysctl -qw net.ipv6.conf.all.disable_ipv6=1 net.ipv6.conf.default.disable_ipv6=1; done   # niente IPv6: cattura senza rumore
sudo ip link add x1 netns v1 type veth peer name x2 netns v2
sudo ip -n v1 link add link x1 name x1.42 type vlan id 42
sudo ip -n v1 -d link show x1.42
sudo ip -n v1 addr add 192.0.2.1/24 dev x1.42
sudo ip -n v2 addr add 192.0.2.2/24 dev x2
sudo ip -n v1 link set x1 up; sudo ip -n v1 link set x1.42 up; sudo ip -n v2 link set x2 up
sudo ip netns exec v2 timeout 3 tcpdump -nn -e -c 2 -i x2 &
sleep 1; sudo ip netns exec v1 ping -c1 -W1 192.0.2.2
sudo ip netns del v1; sudo ip netns del v2
```

**Verifica.** A mano, con Claude.

**Dopo.** Il ping è andato? Perché? Cosa ha visto `tcpdump` su `x2`, e in quale punto della riga compare il numero 42? Come faresti rispondere `v2` senza togliere l'etichetta da `v1`?

---

## Problema 1 — `p1.sh`: due reti sullo stesso switch

**Situazione.** Uno switch solo, quattro computer: due dell'amministrazione e due del magazzino. Per un errore di progetto hanno tutti indirizzi della stessa rete IP. Senza toccare gli indirizzi, i due gruppi non devono vedersi.

> [!info] Il contesto
> **Lo scenario.** È la prima cosa che si fa su uno switch nuovo: decidere quale porta va in quale VLAN.
> - **Porta di accesso** (*access port*): una porta che appartiene a una sola VLAN. I frame escono **senza** etichetta (la macchina collegata non sa niente di VLAN) ed entrano senza etichetta: lo switch li assegna alla VLAN della porta.
> - **PVID** (*Port VLAN ID*): la VLAN a cui il ponte assegna i frame che entrano senza etichetta da quella porta.
> - **Filtro VLAN** (*vlan_filtering*): l'impostazione del ponte Linux che lo fa ragionare per VLAN. Senza, il ponte ignora le etichette.
>
> **Perché conta.** Una porta dimenticata nella VLAN di default mette un computer del magazzino nella rete di nessuno, o, peggio, in quella di tutti.

**Compito.** `p1.sh` costruisce da zero (VLAN e indirizzi in `dati/variante.txt`):

```text
                         namespace sw (ponte br0, filtro VLAN)
        +--------------------------------------------------------------+
        |   sw-a1 (VLAN A)  sw-a2 (VLAN A)  sw-b1 (VLAN B)  sw-b2 (VLAN B) |
        +------+----------------+----------------+---------------+-------+
               |                |                |               |
          +----+---+       +----+---+       +----+---+      +----+---+
          | a1 .11 |       | a2 .12 |       | b1 .21 |      | b2 .22 |
          +--------+       +--------+       +--------+      +--------+
                     tutti in 192.168.X.0/24, eth0 senza VLAN
```

- Il namespace `sw` con il ponte `br0`, filtro VLAN acceso, porte `sw-a1`, `sw-a2`, `sw-b1`, `sw-b2`.
- Ogni porta è di accesso: una sola VLAN, quella della macchina, senza etichetta in uscita, e niente VLAN 1.
- Le macchine `a1`, `a2`, `b1`, `b2` hanno `eth0` con l'indirizzo della variante e nessuna interfaccia VLAN.
- Il correttore controlla le VLAN di ogni porta, che `a1` raggiunga `a2` e `b1` raggiunga `b2`, e che `a1` **non** raggiunga `b1` né `a2` `b2`.

**Verifica.** `sudo ../../../verifica.sh 10 1 1`

<details><summary>Indizio 1</summary>

Costruisci prima lo switch del modulo 02 con quattro porte e prova: si vedono tutti? Poi accendi il filtro VLAN e guarda con `bridge vlan show` (nel namespace dello switch) cosa ha già ogni porta.

</details>

<details><summary>Indizio 2</summary>

`man bridge`, oggetto `vlan`: come si aggiunge una VLAN a una porta, e quali due parole la rendono «quella dei frame senza etichetta» in entrata e in uscita? Come si toglie quella che c'era già?

</details>

**Dopo.** Cosa succederebbe se dimenticassi di togliere la VLAN 1 da una sola porta? Cattura su `sw-b1` mentre `a1` fa un ping a un indirizzo che non esiste: la richiesta ARP arriva a `b1`? Perché?

---

## Problema 2 — `p2.sh`: le VLAN da uno switch all'altro

**Situazione.** L'amministrazione e il magazzino si allargano al secondo piano, con un secondo switch. Fra i due switch c'è un solo cavo, e deve portare tutte e due le VLAN tenendole separate.

> [!info] Il contesto
> **Lo scenario.** Fra switch, e fra switch e server di virtualizzazione, si usano quasi sempre porte che portano molte VLAN.
> - **Trunk** (inglese, «tronco», come quello da cui partono i rami): una porta che porta più VLAN sullo stesso cavo, ognuna con la sua etichetta 802.1Q.
> - **VLAN nativa** (*native VLAN*): la VLAN che, su un trunk, viaggia senza etichetta. È comoda ma pericolosa (un frame senza etichetta finisce in quella VLAN), e qui non la vuoi.
>
> **Perché conta.** Un trunk che non porta una VLAN la spezza in due metà che non si vedono; uno con la VLAN nativa sbagliata mescola due reti.

**Compito.** `p2.sh` costruisce da zero:

```text
       +--------------------------+  trunk   +--------------------------+
       | sw1 (br0, filtro VLAN)   |          | sw2 (br0, filtro VLAN)   |
       |  sw-a1   sw-b1        tr +----------+ tr        sw-a2   sw-b2  |
       +----+-------+-------------+ VLAN A e +-------------+-------+----+
            |       |                VLAN B                 |       |
        +---+--+ +--+---+         etichettate           +---+--+ +--+---+
        |a1 .11| |b1 .21|                               |a2 .12| |b2 .22|
        +------+ +------+                               +------+ +------+
                            tutti in 192.168.X.0/24
```

- Due switch `sw1` e `sw2` con `br0` e filtro VLAN; sul primo `a1` (VLAN A) e `b1` (VLAN B), sul secondo `a2` (VLAN A) e `b2` (VLAN B), su porte di accesso.
- Il cavo fra i due switch ha la porta `tr` da tutte e due le parti: un trunk con la VLAN A e la VLAN B **etichettate**, e nessun'altra VLAN (niente VLAN 1, niente VLAN nativa).
- Il correttore controlla le porte, chi raggiunge chi (stessa VLAN sì, anche fra switch; VLAN diverse no) e, catturando sul trunk, che i frame di `a1` viaggino con l'etichetta della VLAN A.

**Verifica.** `sudo ../../../verifica.sh 10 1 2`

<details><summary>Indizio 1</summary>

Una porta di accesso aveva una VLAN «senza etichetta». Un trunk deve portare più VLAN: come le dichiari, e cosa non devi aggiungere questa volta?

</details>

**Dopo.** Cattura sul trunk durante un ping fra `b1` e `b2`: cosa cambia rispetto a quello di `a1`? Se a un'estremità il trunk avesse la VLAN B senza etichetta, cosa succederebbe ai frame di `b1`?

---

## Problema 3 — `risposte.txt`: l'etichetta byte a byte

**Situazione.** In `dati/frame.txt` c'è un frame catturato su un trunk, in esadecimale. Lo decifri a mano: dove sta l'etichetta, e cosa contiene.

> [!info] Il contesto
> **Lo scenario.** Le catture su un trunk mostrano le etichette; alcuni analizzatori le nascondono, altri no. Saperle leggere a mano serve quando un frame finisce nella VLAN sbagliata.
> - **TPID** (*Tag Protocol Identifier*): i due byte che dicono «qui comincia un'etichetta 802.1Q». Stanno dove ci sarebbe l'EtherType.
> - **TCI** (*Tag Control Information*): i due byte dopo il TPID. Contengono, in ordine di bit, la **priorità** (PCP, *Priority Code Point*, 3 bit, usata dalla QoS del modulo 19), il bit **DEI** (*Drop Eligible Indicator*, «si può scartare per primo», 1 bit) e il **VID** (*VLAN Identifier*, 12 bit).
>
> **Perché conta.** Chi conta i byte del modulo 02 senza sapere dell'etichetta legge il TPID come EtherType, e tutto il resto spostato di quattro byte.

**Compito.** Aggiungi a `risposte.txt`:

| Chiave | Domanda |
|---|---|
| `mac_destinazione`, `mac_sorgente` | I due MAC, nella forma `aa:bb:cc:dd:ee:ff` |
| `tpid` | Il TPID, in esadecimale (`0x....`) |
| `priorita` | La priorità (PCP), in decimale |
| `dei` | Il bit DEI, `0` o `1` |
| `vlan` | Il numero della VLAN, in decimale |
| `ethertype_interno` | L'EtherType che segue l'etichetta, in esadecimale |
| `ip_sorgente`, `ip_destinazione` | Gli indirizzi IPv4 del pacchetto dentro il frame |
| `byte_aggiunti_dal_tag` | Quanti byte aggiunge l'etichetta a un frame |

La disposizione dei campi è nello standard IEEE 802.1Q; per l'IPv4 hai già letto la RFC 791 nel modulo 03.

**Verifica.** `sudo ../../../verifica.sh 10 1 3`

<details><summary>Indizio 1</summary>

Scrivi i due byte del TCI in binario, sedici cifre. Quali sono i primi tre, quale il quarto, quali gli ultimi dodici?

</details>

**Dopo.** Il frame è lungo 64 byte, ma il pacchetto IP dice di esserne lungo 28: cosa sono i byte che avanzano, e perché ci sono? Cosa vuol dire, per uno switch, ricevere un frame con un'etichetta su una porta di accesso?

---

## Problema 4 — `p4.sh`: un router con un cavo solo

**Situazione.** L'amministrazione (VLAN A) e il magazzino (VLAN B) ora hanno reti IP diverse, e devono potersi parlare, ma solo passando da un router. Il router ha una sola porta di rete.

> [!info] Il contesto
> **Lo scenario.** È il classico *router-on-a-stick* («router su un bastone») del CCNA: un router con un solo cavo verso lo switch, configurato come trunk, e un'interfaccia logica per ogni VLAN. I firewall delle piccole sedi lavorano spesso così.
> - **Sottointerfaccia** (*subinterface*): nel mondo Cisco, l'interfaccia logica per una VLAN sopra una porta fisica; in Linux è un'interfaccia di tipo `vlan`.
> - **Instradamento fra VLAN** (*inter-VLAN routing*): far passare il traffico da una VLAN all'altra attraverso un router, dove si può anche filtrare.
>
> **Perché conta.** Tutto il traffico fra le VLAN passa da un cavo solo: se il trunk non porta una VLAN, quella VLAN resta isolata e il router sembra spento.

**Compito.** `p4.sh` costruisce da zero:

```text
                 namespace sw (br0, filtro VLAN)
        +------------------------------------------+
        |   sw-a1 (A)        sw-b1 (B)       sw-r  |  trunk A e B
        +------+-----------------+-------------+---+
               |                 |             |
        +------+-----+    +------+-----+  +----+------------------+
        | a1         |    | b1         |  | r                     |
        | 10.X.1.10  |    | 10.X.2.10  |  | un cavo: due VLAN     |
        +------------+    +------------+  | 10.X.1.1   10.X.2.1   |
                                          +-----------------------+
```

- Lo switch `sw` con `br0` e filtro VLAN: `sw-a1` di accesso nella VLAN A, `sw-b1` nella VLAN B, `sw-r` trunk con A e B etichettate e nient'altro.
- `a1` e `b1` hanno `eth0` senza VLAN e una rotta di default verso `r`.
- `r` ha **un solo cavo** verso `sw` e un'interfaccia VLAN per ognuna delle due VLAN, con gli indirizzi `.1`; inoltra i pacchetti.
- Il correttore controlla le porte, che `r` abbia una sola veth e due interfacce VLAN, che `a1` e `b1` si raggiungano e che la strada passi da `r` in tutti e due i versi.

**Verifica.** `sudo ../../../verifica.sh 10 1 4`

<details><summary>Indizio 1</summary>

Nel problema 0 hai costruito un'interfaccia VLAN sopra una veth. Il router ne ha bisogno di una per ogni VLAN, sulla stessa veth. Su quale delle due interfacce vanno gli indirizzi?

</details>

<details><summary>Indizio 2</summary>

Il ping fra le VLAN non va? Cattura su `sw-r`: arrivano frame con l'etichetta giusta? Poi pensa al modulo 03: cosa serve a `r` per rilanciare pacchetti non suoi?

</details>

**Dopo.** Cattura su `sw-r` durante un ping da `a1` a `b1`: quante volte passa ogni pacchetto su quel cavo, e con quali etichette? Cosa succede alla banda del cavo quando le VLAN si parlano molto? Quale apparato risolverebbe il problema (cerca *switch di strato 3*)?

---

## Diario

Domande numerate, risposte e correzioni di questa lezione.


---

↑ [Modulo 10](README.md) · → [Lezione 2](l2-bondingLacp.md)
