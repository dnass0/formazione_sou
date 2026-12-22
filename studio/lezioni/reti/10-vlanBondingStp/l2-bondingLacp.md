---
tags:
  - lezione
  - reti
aliases:
  - Reti 10.2 — Bonding e LACP
---
# Reti 10.2 — Bonding e LACP

Un cavo si stacca, una porta dello switch si guasta, una scheda muore: un server con un solo collegamento sparisce dalla rete. Con il **bonding** due o più schede diventano un'interfaccia sola: se una cade, l'altra continua; con **LACP** le due parti si accordano e usano tutti i cavi insieme. Qui costruisci le due forme, poi ripari una rete con bond e VLAN in cui i guasti sono più di uno.

```sh
cd ~/formazione_sou/studio/lab/reti
sudo ./prepara.sh 10 2 && cd palestra/m10/l2
cat dati/variante.txt
```

> [!info] Le ipotesi di tutta la lezione
> - Hai fatto la lezione 1 (VLAN e trunk) e il modulo 02 (switch).
> - Il bond è un'interfaccia del kernel Linux di tipo `bond` (`ip link help bond` elenca le opzioni; la guida completa è la documentazione del kernel, *Linux Ethernet Bonding Driver HOWTO*, nel pacchetto `kernel-doc` e in rete su `kernel.org`).
> - Nei namespace il «guasto del cavo» si simula spegnendo un'estremità di una veth: l'altra perde il segnale (*carrier*), come con un cavo vero staccato.
> - Lo stato di un bond si legge in `/proc/net/bonding/NOME`, dentro il namespace, oppure con `ip -d link show`.

## La mappa

| # | Problema | Tipo | Stato |
|---|---|---|---|
| 0 | Previsioni — due schede, un'interfaccia | Previsioni | — |
| 1 | `p1.sh` — il server che sopravvive al cavo staccato | Costruisci | — |
| 2 | `p2.sh` — due cavi usati insieme (LACP) | Costruisci | — |
| 3 | La rete con il bond che non va (guasti multipli) | Guasto | — |

---

## Problema 0 — Previsioni

**Situazione.** Prima di affidare un server a un bond, guardi come nasce e cosa mostra.

> [!info] Il contesto
> **Lo scenario.** Quasi tutti i server di un data center hanno due schede collegate a due switch diversi, unite in un bond (Red Hat lo chiama anche *teaming* o, nella documentazione di RHEL 9, *network bonding*).
> - **Bond** (inglese, «legame»): l'interfaccia che ne unisce altre. Le interfacce unite sono i suoi **membri** (in Linux *slave*, «schiavi»; nei documenti recenti *port*).
> - **Modo** (*mode*): come il bond usa i membri. Per esempio **active-backup** (uno lavora, l'altro aspetta) o **802.3ad** (LACP, tutti insieme). Il modo predefinito, se non ne scegli uno, è un altro ancora.
> - **MII monitoring** (*Media Independent Interface*, la parte della scheda che sa se il cavo ha segnale): il controllo periodico del collegamento di ogni membro, ogni `miimon` millisecondi.
>
> **Perché conta.** Un bond nel modo sbagliato funziona finché tutto va bene, e sbaglia proprio quando un cavo si stacca.

**Compito.** Per ogni riga scrivi **prima** cosa ti aspetti, poi lanciala.

```sh
sudo ip netns add b
sudo ip -n b link add bond0 type bond
sudo ip -n b -d link show bond0
sudo ip netns exec b cat /proc/net/bonding/bond0
sudo ip -n b link add m1 type veth peer name m1x
sudo ip -n b link set m1 master bond0
sudo ip -n b link show
sudo ip netns exec b cat /proc/net/bonding/bond0
sudo ip netns del b
```

**Verifica.** A mano, con Claude.

**Dopo.** Qual è il modo predefinito, e cosa fa? Che MAC ha preso `bond0`, e da dove? Cosa è cambiato in `m1` quando è diventato un membro (guarda la parola `master` e lo stato)?

---

## Problema 1 — `p1.sh`: il server che sopravvive al cavo staccato

**Situazione.** Il server `srv` è collegato allo switch con due cavi. Deve lavorare sempre sul primo, e passare al secondo da solo se il primo si stacca; quando il primo torna, deve tornare sul primo.

> [!info] Il contesto
> **Lo scenario.** È la configurazione più semplice e più usata quando lo switch non sa niente di bonding: funziona con qualunque switch.
> - **Active-backup** (in Linux anche *mode 1*): un solo membro trasmette e riceve; se cade, il bond passa a un altro e annuncia il cambio con un ARP gratuito, così lo switch impara la porta nuova.
> - **Membro preferito** (*primary*): quello che il bond usa ogni volta che può.
> - **ARP gratuito** (*gratuitous ARP*): un messaggio ARP che nessuno ha chiesto, con cui una macchina dice «questo indirizzo è mio, e sta qui».
>
> **Perché conta.** Senza il membro preferito, dopo un guasto il bond resta sul secondo cavo anche quando il primo torna: con due switch di qualità diversa, il traffico resta sul peggiore.

**Compito.** `p1.sh` costruisce da zero (indirizzi in `dati/variante.txt`):

```text
   +---------------------+          namespace sw (ponte br0)        +-----------+
   | srv                 |       +-----------------------------+     | cli       |
   |  bond0 .10   eth0 --+-------+ sw-e0                       |     |           |
   |  (active-backup) eth1-------+ sw-e1               sw-cli +-----+ eth0 .20  |
   +---------------------+       +-----------------------------+     +-----------+
```

- `srv` ha `eth0` ed `eth1` come membri di `bond0`, in modo active-backup, con `eth0` preferito; l'indirizzo sta su `bond0`.
- Lo switch `sw` è un ponte `br0` (senza VLAN) con le porte `sw-e0`, `sw-e1`, `sw-cli`; `cli` ha `eth0`.
- Il correttore controlla il bond, poi stacca il cavo di `eth0` dalla parte dello switch (`sw-e0`): `cli` deve raggiungere ancora `srv` e `srv` deve lavorare su `eth1`. Poi lo riattacca: `srv` deve tornare su `eth0`.

**Verifica.** `sudo ../../../verifica.sh 10 2 1`

<details><summary>Indizio 1</summary>

Comincia dal bond da solo, come nelle Previsioni, e cambia una cosa alla volta guardando `/proc/net/bonding/bond0`. Quali proprietà del tipo `bond` cerchi in `man ip-link`?

</details>

<details><summary>Indizio 2</summary>

Il bond non vuole il modo nuovo, o non accetta un membro? Alcune proprietà si cambiano solo quando il bond è spento o senza membri: in che ordine conviene fare le cose? E un membro deve essere spento o acceso quando lo unisci?

</details>

**Dopo.** Guarda la tabella dello switch (`bridge fdb`) prima e dopo il taglio: su quale porta sta il MAC di `srv`, e chi l'ha spostato? Perché un bond active-backup non raddoppia la banda?

---

## Problema 2 — `p2.sh`: due cavi usati insieme (LACP)

**Situazione.** Il server ha bisogno di più banda, e lo switch questa volta sa fare LACP: i due cavi devono lavorare insieme, e la caduta di uno deve solo dimezzare la banda.

> [!info] Il contesto
> **Lo scenario.** Fra server e switch, e fra switch e switch, i collegamenti importanti sono quasi sempre aggregati. Cisco lo chiama *EtherChannel* (o *port-channel*), il CCNA lo chiede.
> - **LACP** (*Link Aggregation Control Protocol*, IEEE 802.3ad, oggi 802.1AX): le due parti si scambiano messaggi (LACPDU) per mettersi d'accordo su quali cavi formano un **aggregato**. In Linux è il modo `802.3ad`.
> - **Partner**: l'apparato dall'altra parte dell'aggregato, come lo vede il protocollo. Se non c'è un partner, l'aggregato non si forma.
> - **Velocità di LACP** (*lacp_rate*): ogni quanto si mandano le LACPDU; **fast** (ogni secondo) fa accorgere prima di un guasto.
> - **Ripartizione** (*hashing*): ogni conversazione usa un solo cavo, scelto con un calcolo sugli indirizzi; tante conversazioni usano tutti i cavi.
>
> **Perché conta.** Un'estremità in LACP e l'altra no dà un collegamento che a volte funziona e a volte no, a seconda di quale cavo sceglie il calcolo.

**Compito.** `p2.sh` costruisce da zero:

```text
   +----------------------+          +--------------------------------------+     +-----------+
   | srv                  |  LACP    | sw                                   |     | cli       |
   |  bond0 .10    eth0 --+----------+-- p0                                 |     |           |
   |  (802.3ad)    eth1 --+----------+-- p1   bond0 (802.3ad) in br0  sw-cli+-----+ eth0 .20  |
   +----------------------+          +--------------------------------------+     +-----------+
```

- Su `srv`, `bond0` con `eth0` ed `eth1`, in modo LACP veloce, con l'indirizzo.
- Su `sw`, un `bond0` con `p0` e `p1`, anche lui in LACP veloce, unito come porta al ponte `br0` (senza VLAN), insieme a `sw-cli`.
- Il correttore controlla i due bond, che il server veda lo switch come partner, che i due membri del server stiano nello stesso aggregato, che `cli` raggiunga `srv`, anche dopo aver spento `eth0` del server.

**Verifica.** `sudo ../../../verifica.sh 10 2 2`

<details><summary>Indizio 1</summary>

Due bond da costruire, uno per parte, quasi uguali. Cosa leggi in `/proc/net/bonding/bond0` del server, alla voce *Partner*, quando lo switch è pronto e quando no?

</details>

<details><summary>Indizio 2</summary>

Nello switch la porta del ponte non è più una veth, ma il bond: chi va unito a chi, e in che ordine?

</details>

**Dopo.** Cosa contiene *Aggregator ID* per ogni membro, e cosa succede se i due membri finiscono in aggregati diversi? Cattura su `eth0` del server: ogni quanto passa una LACPDU, e a quale MAC è diretta? Perché quel MAC è fra quelli che uno switch non inoltra mai?

---

## Problema 3 — La rete con il bond che non va

**Situazione.** Accendi la rete del guasto con il comando di `dati/variante.txt`. Il server `srv` è collegato allo switch `sw` con un aggregato LACP di due cavi; sopra il bond c'è un'interfaccia VLAN; lo switch porta la VLAN sul bond come trunk e ha il client `cli` su una porta di accesso della stessa VLAN. `cli` non raggiunge `srv`.

```text
   srv: bond0 (LACP) --> bond0.VID (10.X.1.10)        cli: eth0 (10.X.1.20)
          |  |  due cavi                                    |
   sw:  p0  p1 --> bond0 (LACP, trunk VLAN) -- br0 -- sw-cli (accesso VLAN)
```

> [!info] Il contesto
> **Lo scenario.** Nella Tappa 2 i guasti vengono a gruppi, come nella realtà: dopo un cambio fatto in fretta, o un aggiornamento che ha riscritto una configurazione, le cose rotte sono spesso più di una. Una diagnosi che si ferma al primo guasto trovato lascia la rete ancora rotta.
> - **Guasto multiplo**: più cause indipendenti dello stesso sintomo; si ripara una causa e il sintomo resta.
> - **Ridondanza persa**: un cavo di un aggregato caduto non ferma il traffico, ma toglie la protezione. Non si vede dal client, e va trovato lo stesso.
>
> **Perché conta.** Chi ripara un guasto, riprova, vede che non va e ricomincia da capo perde il lavoro fatto; chi controlla strato per strato trova tutto.

**Compito.**

1. Due cose impediscono a `cli` di raggiungere `srv`. Scrivile in `risposte.txt` con la chiave `cause:`, separate da uno spazio, scegliendo fra: `trunk` (il trunk dello switch non porta la VLAN), `accesso` (la porta del client è nella VLAN sbagliata), `etichetta` (l'interfaccia VLAN del server usa il numero sbagliato), `aggregato` (il bond del server è spento).
2. Un cavo dell'aggregato è staccato, ma il traffico non ne dipende: scrivi quale, con la chiave `ridondanza_persa:` nella forma `namespace porta` (per esempio `sw p9`).
3. Ripara tutto sul posto, senza rifare la rete: `cli` raggiunge `srv`, e i due cavi dell'aggregato lavorano. (Il numero di un'interfaccia VLAN non si può cambiare: se è sbagliato, quella sola interfaccia la puoi ricreare.)

**Verifica.** `sudo ../../../verifica.sh 10 2 3`

<details><summary>Indizio 1</summary>

Procedi per strati, dal basso: tutte le interfacce sono accese? Il bond del server ha un partner, e con quanti membri? Poi le VLAN, punto per punto: cosa manda il server, cosa accetta lo switch dal bond, cosa manda alla porta del client?

</details>

<details><summary>Indizio 2</summary>

Cattura in tre punti mentre `cli` fa un ping: su `sw-cli`, sul `bond0` dello switch e sul `bond0` del server. Dove si ferma la richiesta ARP? Con quale etichetta passa, dove passa?

</details>

**Dopo.** In che ordine li hai trovati, e quale avresti trovato prima guardando dall'alto della pila verso il basso? Perché la ridondanza persa non si vede da `cli`, e come la scopriresti se non ci fosse un correttore?

---

## Diario

Domande numerate, risposte e correzioni di questa lezione.


---

← [Lezione 1](l1-leVlan.md) · ↑ [Modulo 10](README.md) · → [Lezione 3](l3-stp.md)
