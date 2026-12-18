---
tags:
  - lezione
  - reti
aliases:
  - Reti 10.3 — STP
---
# Reti 10.3 — STP

Per non dipendere da un solo cavo, gli switch si collegano con più strade. Ma un anello di switch è una trappola: un broadcast gira per sempre, si moltiplica e in un secondo satura tutto. **STP** risolve il problema spegnendo, in modo ordinato, le porte che chiudono gli anelli, e riaccendendole se un cavo si rompe. Qui vedi la tempesta (in modo sicuro), costruisci un anello con STP decidendo tu chi comanda, prevedi i messaggi che gli switch si scambiano e ripari una rete in cui STP ha preso decisioni sbagliate.

```sh
cd ~/formazione_sou/studio/lab/reti
sudo ./prepara.sh 10 3 && cd palestra/m10/l3
cat dati/variante.txt
```

> [!info] Le ipotesi di tutta la lezione
> - Hai fatto la lezione 1 e il modulo 02.
> - Il ponte del kernel Linux sa fare STP nella versione classica 802.1D (le versioni più nuove, RSTP e MSTP, nel mondo Linux le fa un programma a parte, `mstpd`, che qui non usi). Le impostazioni si leggono con `ip -d link show` e `bridge -d link show`, e nei file di `/sys/class/net/br0/bridge/` dentro il namespace dello switch.
> - **I tempi della lezione:** per non aspettare mezzo minuto a ogni prova, tutti gli switch usano *hello* 1 s, *max age* 6 s, *forward delay* 4 s, invece dei valori predefiniti 2, 20 e 15. Il kernel vuole questi tempi in **centesimi di secondo**. Dopo un cambiamento, STP ha bisogno di tempo: una porta impiega due *forward delay* (8 s) per passare all'inoltro, e uno switch tiene per buona la radice che conosceva fino a *max age* (6 s) dopo l'ultima BPDU che la annunciava. Prima di giudicare un cambiamento, aspetta una quindicina di secondi.
> - **Regola di sicurezza del lab:** non chiudere mai un anello prima di aver acceso STP su tutti gli switch. Una tempesta nella VM può renderla lentissima: in quel caso, `sudo ip -all netns delete` la ferma. Il correttore controlla STP prima di provare la tua rete, e se lo trova spento taglia un cavo.

## La mappa

| # | Problema | Tipo | Stato |
|---|---|---|---|
| 0 | Previsioni — la tempesta | Previsioni | — |
| 1 | `p1.sh` — l'anello con STP, e chi comanda | Costruisci | — |
| 2 | `previsione-*.txt` — chi parla su ogni cavo | Previsione del filo | — |
| 3 | STP che ha deciso male (guasti multipli) | Guasto | — |

---

## Problema 0 — Previsioni

**Situazione.** Prima di STP, il problema che risolve. Il kit ha preparato `dati/tempesta.sh`: costruisce tre switch ad anello **senza** STP, chiude l'anello, fa mandare a una macchina **una sola** richiesta ARP, poi stacca un cavo. A ogni passo conta i frame che arrivano in un secondo a una porta. Leggilo prima di lanciarlo.

> [!info] Il contesto
> **Lo scenario.** Un tecnico collega per sbaglio due prese della stessa stanza con un cavo: in pochi secondi l'intero piano resta senza rete. Succede davvero, ed è il motivo per cui STP è acceso di default sugli switch gestiti.
> - **Anello** (*loop*): una strada chiusa fra switch. Un frame broadcast entra, viene copiato su tutte le porte, torna indietro dall'altra parte e ricomincia.
> - **Tempesta di broadcast** (*broadcast storm*): i frame che girano negli anelli e si moltiplicano, fino a occupare tutta la banda e la CPU degli switch. Ethernet non ha un TTL che li fermi.
>
> **Perché conta.** In IP un pacchetto in un anello muore quando il TTL arriva a zero (modulo 03); in Ethernet niente lo ferma. Senza STP, una ridondanza diventa un guasto totale.

**Compito.** Per ognuna di queste righe scrivi **prima** cosa ti aspetti, poi lanciala.

```sh
less dati/tempesta.sh                # leggilo: cosa farà, passo per passo?
sudo bash dati/tempesta.sh           # i tre numeri: quale ti aspetti per ognuno?
sudo ip netns add s; sudo ip -n s link add br0 type bridge
sudo ip -n s -d link show br0        # cerca stp_state e i tempi
sudo ip -n s link set br0 type bridge stp_state 1
sudo ip netns exec s ls /sys/class/net/br0/bridge/
sudo ip netns exec s cat /sys/class/net/br0/bridge/bridge_id /sys/class/net/br0/bridge/root_id
sudo ip netns del s
```

**Verifica.** A mano, con Claude.

**Dopo.** Perché con l'anello chiuso ma nessuno che parla il contatore resta fermo? Da dove vengono, allora, i frame del secondo passo, se ne è partito uno solo? Perché il terzo numero torna a zero? Cosa vogliono dire, in `bridge_id`, le cifre prima del punto e quelle dopo?

---

## Problema 1 — `p1.sh`: l'anello con STP, e chi comanda

**Situazione.** Tre switch in triangolo, per avere sempre una strada di riserva. `sw1` è lo switch centrale, il più potente: deve essere lui a comandare. Fra `sw2` e `sw3` il collegamento diretto deve restare di riserva, con la porta di `sw3` spenta da STP.

> [!info] Il contesto
> **Lo scenario.** In una rete di campus gli switch di accesso sono collegati a due switch di distribuzione. Chi progetta decide quale switch è la radice di STP: lasciarlo al caso mette la radice su uno switch qualunque, magari quello sotto una scrivania.
> - **STP** (*Spanning Tree Protocol*, IEEE 802.1D; *spanning tree* è l'«albero che copre» tutti gli switch senza anelli): gli switch eleggono una **radice** (*root bridge*) e ognuno tiene accese solo le porte sulla strada più corta verso di lei; le altre vanno in **blocco** (*blocking*): ricevono i messaggi di STP, ma non inoltrano frame.
> - **Identificativo del ponte** (*bridge ID*): la **priorità** (un numero, di default 32768) seguita dal MAC. Vince il più basso: si sceglie la radice abbassando la priorità.
> - **Stati di una porta**: *blocking*, *listening* (ascolta, non impara e non inoltra), *learning* (impara i MAC, non inoltra), *forwarding* (lavora), *disabled*. Il passaggio da un ascolto all'inoltro dura due volte il *forward delay*.
> - **Costo** (*path cost*): quanto «costa» attraversare una porta; la strada verso la radice è quella con la somma più bassa. A parità di costo vince lo switch con l'identificativo più basso.
>
> **Perché conta.** STP sceglie sempre una strada sola: se la radice è nel posto sbagliato, tutto il traffico passa da uno switch che non era fatto per portarlo.

**Compito.** `p1.sh` costruisce da zero (indirizzi in `dati/variante.txt`):

```text
                         +------------------+
                         |       sw1        |  la radice
                         |   p2        p3   |
                         +---+---------+----+
                             |         |
               +-------------+--+   +--+-------------+
               | p1   sw2   p3  +---+ p2   sw3   p1  |
               |      ph        |   |      ph        |
               +-------+--------+   +--------+-------+
                       |   (p2 di sw3 bloccata)|
                   +---+---+                +--+----+
                   |  h1   |                |  h2   |
                   +-------+                +-------+
```

- Tre switch `sw1`, `sw2`, `sw3`, ognuno con un ponte `br0`. Nello switch `swN` la porta verso `swM` si chiama `pM`; quella verso la macchina si chiama `ph`.
- `h1` su `sw2` e `h2` su `sw3`, con `eth0` e gli indirizzi della variante.
- STP acceso su tutti e tre, con i tempi della lezione; `sw1` è la radice; l'unica porta bloccata è `p2` di `sw3`. I MAC dei ponti non li scegli: la radice e la porta bloccata le decidi con le priorità.
- Il correttore controlla STP e i tempi, aspetta che STP abbia deciso, poi controlla la radice vista da ogni switch, lo stato di ogni porta, che `h1` raggiunga `h2` e che il loro traffico passi da `sw1`.

**Verifica.** `sudo ../../../verifica.sh 10 3 1`

<details><summary>Indizio 1</summary>

Rispetta la regola di sicurezza: in che ordine devi creare i ponti, accendere STP e collegare i cavi perché l'anello non si chiuda mai senza STP?

</details>

<details><summary>Indizio 2</summary>

`sw1` è la radice: e poi? Sul cavo fra `sw2` e `sw3` tutti e due hanno la stessa distanza dalla radice. Chi tiene accesa la sua porta su quel cavo, a parità di costo? Cosa devi decidere, allora, fra `sw2` e `sw3`?

</details>

<details><summary>Indizio 3</summary>

`man ip-link`, tipo `bridge`: come si scrivono lo stato di STP, la priorità e i tre tempi? Poi aspetta una decina di secondi e guarda gli stati con `bridge link show` in ogni switch.

</details>

**Dopo.** Stacca il cavo fra `sw1` e `sw3` (spegni `p3` di `sw1`): cosa fa la porta `p2` di `sw3`, e dopo quanto tempo `h1` raggiunge di nuovo `h2`? Perché tanto? Cosa cambia con RSTP, che converge in meno di un secondo?

---

## Problema 2 — Chi parla su ogni cavo

**Situazione.** Il kit costruisce quattro switch ad anello, `sw1` – `sw2` – `sw3` – `sw4` – `sw1`, con STP acceso, priorità e costi diversi (in `dati/variante.txt`). Su due cavi (anche questi nella variante) metterai un analizzatore: prima di guardare, scrivi quali messaggi di STP passeranno.

> [!info] Il contesto
> **Lo scenario.** Capire una rete STP che non hai progettato vuol dire sapere chi è la radice e quale porta è bloccata senza poter entrare negli switch: lo si ricava dai messaggi che passano sui cavi.
> - **BPDU** (*Bridge Protocol Data Unit*): il messaggio di STP. Quella di configurazione dice: chi la manda (identificativo del ponte), chi crede che sia la radice, e quanto costa a chi la manda arrivare alla radice (**costo verso la radice**, *root path cost*).
> - **Porta designata** (*designated port*): su ogni cavo, la porta dello switch più vicino alla radice (a parità, con l'identificativo più basso). **Solo la porta designata manda BPDU** sul suo cavo; dall'altra parte c'è una porta radice o una porta bloccata, che le riceve.
> - **Porta radice** (*root port*): in ogni switch che non è la radice, la porta con la strada più corta verso la radice.
>
> **Perché conta.** Le BPDU dicono la verità sulla topologia meglio di qualunque disegno: chi le sa leggere trova in un minuto la radice sbagliata o il cavo di riserva che sta portando tutto il traffico.

**Compito.** Per ognuno dei due cavi della variante scrivi il file indicato (per esempio `previsione-sw1-sw2.txt`), con una riga per ogni BPDU di configurazione **diversa** che passerà su quel cavo (le ripetizioni ogni secondo contano una volta):

```text
bpdu MITTENTE radice=NOME costo=N
```

- `MITTENTE` e `NOME` sono i nomi degli switch (`sw1`...`sw4`): chi manda la BPDU e chi c'è scritto come radice.
- `N` è il costo verso la radice scritto nella BPDU: quello di chi la manda, senza il costo del cavo su cui viaggia.

Il correttore costruisce la rete, aspetta che STP abbia deciso, cattura su quei due cavi e confronta.

**Verifica.** `sudo ../../../verifica.sh 10 3 2`

<details><summary>Indizio 1</summary>

Prima su carta: chi è la radice? Poi, per ogni switch, qual è la strada meno costosa verso la radice, e quanto costa?

</details>

<details><summary>Indizio 2</summary>

Per ogni cavo che ti interessa: quale delle due estremità è la porta designata? Cosa scrive, quella porta, nei campi della BPDU?

</details>

**Dopo.** Su quale cavo dell'anello c'è la porta bloccata, e da quale parte? Cattura un'altra volta su quel cavo con `tcpdump -v`: cosa vedi nei campi *message-age* e *max-age*, e cosa succede a uno switch che smette di ricevere BPDU per più di *max age*?

---

## Problema 3 — STP che ha deciso male

**Situazione.** Accendi la rete del guasto con il comando di `dati/variante.txt`: quattro switch ad anello come nel problema 2, con `h1` su `sw2` e `h2` su `sw4`. La documentazione della rete dice:

| Switch | Priorità prevista |
|---|---|
| `sw1` | 4096 (la radice) |
| `sw2` | 8192 |
| `sw3` | 32768 |
| `sw4` | 16384 |

e tutte le porte fra switch hanno costo 10. Con questi valori l'unica porta bloccata dovrebbe essere `p4` di `sw3`. Ma oggi la rete fa altro: qualcuno ha cambiato **due** cose.

> [!info] Il contesto
> **Lo scenario.** Un nuovo switch messo in rete con la priorità di fabbrica bassa che diventa la radice, un costo cambiato «per prova» e mai rimesso, una protezione accesa sulla porta sbagliata: guasti di STP che non spengono la rete ma la fanno lavorare male, finché qualcosa non si rompe.
> - **BPDU guard** («guardia delle BPDU»; in Linux l'impostazione `guard` di una porta): spegne la porta appena riceve una BPDU. Serve sulle porte verso i computer, dove nessuno dovrebbe parlare STP; su una porta fra switch è un guasto.
>
> **Perché conta.** STP sceglie sempre qualcosa: per questo i suoi errori non si vedono finché il traffico non passa dalla strada sbagliata, o finché un cavo di riserva, l'unico rimasto, era proprio quello spento.

**Compito.**

1. Trova le due cose cambiate e scrivile in `risposte.txt` con la chiave `cause:`, separate da uno spazio, scegliendo fra `radice` (una priorità diversa da quella prevista), `costo` (un costo di porta diverso da quello previsto), `guardia` (la BPDU guard su una porta fra switch).
2. Riparale sul posto, senza rifare la rete. Una porta spenta dalla guardia non si riaccende da sola.

Il correttore controlla le cause, che la rete sia quella del kit, la radice vista da ogni switch, gli stati di tutte le porte fra switch e, dopo aver svuotato le tabelle MAC degli switch, che `h1` raggiunga `h2`.

**Verifica.** `sudo ../../../verifica.sh 10 3 3`

<details><summary>Indizio 1</summary>

Prima la radice: cosa vede ogni switch in `root_id`? Poi le porte: quali sono bloccate o spente, e quali dovrebbero esserlo secondo la documentazione?

</details>

<details><summary>Indizio 2</summary>

Per ogni porta fra switch: `bridge -d link show`, nel namespace di ogni switch, mostra costo, stato e protezioni. Cosa c'è di diverso dalla documentazione?

</details>

**Dopo.** Se dopo la riparazione il ping fra `h1` e `h2` non passa, guarda le tabelle MAC (`bridge fdb`) degli switch: su quale porta credono che stia `h1`, e perché quella voce non sparisce subito? Perché il correttore le svuota, e cosa fa RSTP di diverso? Con la sola causa `radice`, quale porta si sarebbe bloccata? E con la sola `costo`? Prova a ragionarci prima, poi rifai la rete con un altro seme. Su quali porte di questa rete metteresti la guardia, e perché?

---

## Diario

Domande numerate, risposte e correzioni di questa lezione.


---

← [Lezione 2](l2-bondingLacp.md) · ↑ [Modulo 10](README.md) · → [Modulo 11](../11-mtuOverlay/README.md)
