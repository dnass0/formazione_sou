---
tags:
  - lezione
  - reti
aliases:
  - Reti 12.1 — I vicini
---
# Reti 12.1 — I vicini

Nella Tappa 1 le rotte le scrivevi tu, una per una. Con dieci router e un collegamento che cade alle tre di notte, quel lavoro non lo fa più nessuno a mano: lo fa un **protocollo di instradamento**, con cui i router si scambiano ciò che sanno e calcolano da soli le strade. Qui accendi OSPF su due router e guardi come si riconoscono, prevedi i messaggi che tre router si scambiano su un cavo comune, costruisci una rete in cui scegli tu il router che fa da portavoce e ripari due router che non vogliono diventare vicini.

```sh
cd ~/formazione_sou/studio/lab/reti
sudo ./prepara.sh 12 1 && cd palestra/m12/l1
cat dati/variante.txt
```

> [!info] Le ipotesi di tutta la lezione
> - Hai fatto la Tappa 1, in particolare le rotte statiche del modulo 03 e i ponti del modulo 02.
> - **FRRouting** (FRR, da *Free Range Routing*, «instradamento all'aperto») è il programma di instradamento più usato su Linux: lo trovi nei router Linux, negli switch dei data center e nelle immagini di containerlab. Il provisioning della VM lo installa (pacchetto `frr`). FRR è un insieme di **demoni**: `zebra` scrive le rotte nella tabella del kernel, `ospfd` parla OSPF, `bgpd` parlerà BGP nel modulo 13.
> - **Un FRR per ogni namespace**: il kit lo accende con `sudo ./frr.sh avvia NOME` dalla cartella del kit, cioè `../../../frr.sh` dalla palestra. Lo spegni con `frr.sh ferma NOME`. Il correttore cancella da solo i demoni dei namespace che cancella.
> - **La console**: `sudo vtysh -N NOME` apre la console del router `NOME` (VTY sta per *virtual terminal*, «terminale virtuale»). I comandi somigliano a quelli dei router Cisco: `configure terminal` per entrare in configurazione, `show ...` per guardare, `?` per vedere cosa si può scrivere a quel punto, il tasto Tab per completare. In uno script si danno i comandi uno dopo l'altro, ognuno con il suo `-c`, come nelle Previsioni.
> - **I tempi della lezione**: su ogni interfaccia OSPF un Hello ogni secondo e il vicino dato per morto dopo 4 secondi, invece di 10 e 40. Il correttore li controlla.
> - Le pagine sono `vtysh(1)` e `frr-ospfd(8)` (così si chiama su Rocky; `vtysh --help` ha anche le opzioni che la pagina non ha); i comandi sono spiegati nel manuale di FRR, su docs.frrouting.org (nella Tappa 2 non c'è più il vincolo dell'esame, e la documentazione in rete si usa). Il protocollo è nella RFC 2328.

## La mappa

| # | Problema | Tipo | Stato |
|---|---|---|---|
| 0 | Previsioni — due router che si riconoscono | Previsioni | — |
| 1 | `previsione.txt` — gli Hello su un cavo comune | Previsione del filo | — |
| 2 | `p2.sh` — tre router, e il portavoce lo scegli tu | Costruisci | — |
| 3 | I vicini che non si parlano (due guasti) | Guasto | — |

---

## Problema 0 — Previsioni

**Situazione.** Due router collegati da un cavo, ognuno con un indirizzo suo su `lo`. Accendi OSPF prima su uno e poi sull'altro, e guardi cosa si dicono.

> [!info] Il contesto
> **Lo scenario.** In ogni rete aziendale con più di qualche router gira un protocollo di instradamento interno, e il più diffuso è OSPF. Quando un collegamento cade, i router se ne accorgono e calcolano un'altra strada in meno di un secondo, senza che nessuno tocchi niente.
> - **OSPF** (*Open Shortest Path First*, «prima la strada più corta, aperto», RFC 2328): «aperto» perché è uno standard pubblico, non di un solo produttore; «la strada più corta prima» è il nome dell'algoritmo con cui ogni router calcola le strade (l'algoritmo di Dijkstra, lezione 2). È un protocollo **a stato dei collegamenti** (*link-state*): ogni router descrive i suoi collegamenti a tutti gli altri, così tutti hanno la stessa mappa della rete.
> - **Hello** («ciao»): il messaggio che un router OSPF manda ogni tanto su ogni interfaccia, all'indirizzo multicast `224.0.0.5` (tutti i router OSPF del cavo). Dice chi è, con quali tempi lavora e chi ha già sentito.
> - **Identificativo del router** (*Router ID*): un numero di 32 bit scritto come un indirizzo IPv4, che identifica il router in tutta la rete OSPF. Non è un indirizzo di un'interfaccia, anche se spesso gli somiglia.
> - **Vicino** (*neighbor*) e **adiacenza** (*adjacency*): due router che si sentono sono vicini; quando hanno anche sincronizzato la loro mappa sono adiacenti, e lo stato del vicino è **Full** («pieno»). Gli stati di mezzo (*Init*, *2-Way*, *ExStart*, *Exchange*, *Loading*) dicono a che punto sono.
>
> **Perché conta.** Le rotte di OSPF arrivano solo dopo l'adiacenza. Quando una rotta manca, la prima domanda è sempre «i due router sono Full?», e la seconda è «se no, in quale stato si sono fermati?».

**Compito.** Per ogni riga scrivi **prima** cosa ti aspetti, poi lanciala, dalla cartella del kit.

```sh
cd ~/formazione_sou/studio/lab/reti
sudo ip netns add o1; sudo ip netns add o2
sudo ip link add v netns o1 type veth peer name v netns o2
for n in o1 o2; do sudo ip -n $n link set lo up; sudo ip -n $n link set dev v up; done
sudo ip -n o1 addr add 10.0.0.1/24 dev v; sudo ip -n o2 addr add 10.0.0.2/24 dev v
sudo ip -n o1 addr add 10.255.0.1/32 dev lo; sudo ip -n o2 addr add 10.255.0.2/32 dev lo
sudo ./frr.sh avvia o1; sudo ./frr.sh avvia o2
sudo vtysh -N o1 -c 'configure terminal' -c 'interface v' -c 'ip ospf hello-interval 1' \
     -c 'ip ospf dead-interval 4' -c 'router ospf' -c 'ospf router-id 1.1.1.1' -c 'network 10.0.0.0/8 area 0'
sudo ip netns exec o1 timeout 3 tcpdump -nn -v -i v proto ospf   # chi parla, verso quale indirizzo? chi è nella lista dei vicini?
sudo vtysh -N o2 -c 'configure terminal' -c 'interface v' -c 'ip ospf hello-interval 1' \
     -c 'ip ospf dead-interval 4' -c 'router ospf' -c 'ospf router-id 2.2.2.2' -c 'network 10.0.0.0/8 area 0'
sleep 10; sudo vtysh -N o1 -c 'show ip ospf neighbor'            # in quale stato? chi è il DR?
sudo ip -n o1 route                                              # cosa c'è di nuovo, e con quale «proto»?
sudo vtysh -N o2 -c 'configure terminal' -c 'interface v' -c 'ip ospf hello-interval 2'
sleep 6; sudo vtysh -N o1 -c 'show ip ospf neighbor'; sudo ip -n o1 route   # e adesso?
sudo ./frr.sh ferma o1; sudo ./frr.sh ferma o2; sudo ip netns del o1; sudo ip netns del o2
```

**Verifica.** A mano, con Claude.

**Dopo.** Perché il primo Hello di `o1` ha la lista dei vicini vuota, e cosa cambia quando parla anche `o2`? Chi è diventato DR, e perché proprio lui? Ti servirà nel problema 1. La rotta nuova di `o1` dice `proto ospf`: chi l'ha scritta nella tabella del kernel, `ospfd` o `zebra`? Perché, con tempi diversi, i due router smettono di essere vicini, e dopo quanto tempo?

---

## Problema 1 — Gli Hello su un cavo comune

**Situazione.** Il kit costruisce tre router `r1`, `r2`, `r3` attaccati con `eth0` allo stesso switch `sw`, nella rete `10.X.0.0/24` (`rN` ha `10.X.0.N`). Gli identificativi dei router e le loro priorità sono in `dati/variante.txt`. Il kit accende OSPF su tutti e tre insieme, aspetta che abbiano finito e poi guarda gli Hello sullo switch. Prima di guardare, scrivi cosa ci sarà dentro.

```text
              +------------------------------+
              |     sw (switch, 10.X.0.0/24) |
              +----+----------+----------+---+
                   |          |          |
              eth0 |     eth0 |     eth0 |
                +--+--+    +--+--+    +--+--+
                | r1  |    | r2  |    | r3  |
                +-----+    +-----+    +-----+
```

> [!info] Il contesto
> **Lo scenario.** Su uno switch con tanti router, se ognuno sincronizzasse la sua mappa con tutti gli altri, i messaggi crescerebbero con il quadrato dei router. OSPF elegge invece un portavoce: ognuno si sincronizza solo con lui.
> - **DR** (*Designated Router*, «router designato»): il portavoce di un cavo comune. Raccoglie gli annunci degli altri e descrive il cavo a nome di tutti. Il **BDR** (*Backup Designated Router*) è la sua riserva, già pronta a sostituirlo; gli altri si chiamano **DROther** («altri»).
> - **Priorità** (*priority*): un numero da 0 a 255, uno per interfaccia, che pesa nell'elezione. Con priorità 0 un router non si candida mai.
> - **I campi di un Hello che contano qui**: l'identificativo di chi lo manda, la sua priorità, chi pensa che siano il DR e il BDR (scritti con l'**indirizzo dell'interfaccia** del DR e del BDR, non con il loro identificativo) e la **lista dei vicini**, cioè gli identificativi dei router di cui ha sentito un Hello di recente.
>
> **Perché conta.** Il DR e il BDR si leggono negli Hello di chiunque, senza entrare nei router. Se un router ha un DR diverso dagli altri, c'è un guasto.

**Compito.** In `previsione.txt` scrivi una riga per router, nell'ordine `r1`, `r2`, `r3`, con l'ultimo Hello che quel router manda sullo switch:

```text
hello NOME rid=ID prio=N dr=IP bdr=IP vicini=ID,ID
```

- `ID` sono identificativi di router; `dr` e `bdr` sono indirizzi di interfaccia, oppure `-` se non c'è nessuno.
- `vicini` è la lista dei vicini, in ordine crescente e separata da virgole, oppure `-` se è vuota.

Il correttore costruisce la rete, aspetta che ogni router abbia imparato le LAN degli altri, cattura tre secondi di Hello sullo switch e confronta.

**Verifica.** `sudo ../../../verifica.sh 12 1 1`

<details><summary>Indizio 1</summary>

Nelle Previsioni i due router avevano la stessa priorità: chi è diventato DR, e cosa aveva di diverso dall'altro? Cerca la regola dell'elezione nella RFC 2328, sezione 9.4.

</details>

<details><summary>Indizio 2</summary>

Un router con priorità 0 compare nella lista dei vicini degli altri? E lui, quali vicini scrive nei suoi Hello?

</details>

**Dopo.** Se un quarto router, con la priorità più alta di tutti, si accendesse dopo l'elezione, chi sarebbe il DR un minuto dopo? Provalo nella rete del problema 2. Perché OSPF non cambia portavoce appena ne arriva uno migliore? Fra due DROther, che stato vedi in `show ip ospf neighbor`, e perché non arrivano mai a Full?

---

## Problema 2 — `p2.sh`: tre router, e il portavoce lo scegli tu

**Situazione.** Tre sedi, ognuna con il suo router e la sua LAN, collegate allo stesso switch. Il router più potente deve fare da DR, un altro da riserva, e il terzo, che è vecchio, non deve diventarlo mai.

```text
                   +----------------------------------+
                   |      sw (switch, 10.X.0.0/24)     |
                   +-----+------------+-----------+---+
                         |            |           |
                    eth0 |       eth0 |      eth0 |
                      +--+--+      +--+--+     +--+--+
                      | r1  |      | r2  |     | r3  |
                      +--+--+      +--+--+     +--+--+
                     lan |        lan |       lan |
                      +--+--+      +--+--+     +--+--+
                      | h1  |      | h2  |     | h3  |
                      +-----+      +-----+     +-----+
                    10.X.1.0/24  10.X.2.0/24  10.X.3.0/24
```

> [!info] Il contesto
> **Lo scenario.** Il DR lavora più degli altri: in una rete vera lo si mette su un router robusto e si toglie la candidatura ai router deboli. Chi lo lascia al caso si ritrova come portavoce l'ultimo router arrivato.
> - **Interfaccia passiva** (*passive interface*): un'interfaccia di cui OSPF annuncia la rete, ma su cui non manda Hello. Si usa verso le LAN degli utenti, dove non c'è nessun router con cui parlare e dove un Hello è solo un regalo a chi ascolta.
>
> **Perché conta.** Un router OSPF che manda Hello su una LAN di utenti permette a chiunque, su quella LAN, di fingersi un router e annunciare rotte false: è uno degli attacchi del modulo 22.

**Compito.** `p2.sh` costruisce da zero la rete del disegno, con il prefisso `10.X` e gli identificativi di `dati/variante.txt`:

- lo switch `sw` è un namespace con un ponte `br0`; `rN` ha `eth0` sullo switch con `10.X.0.N/24` e `lan` verso `hN` con `10.X.N.1/24`; `hN` ha `eth0` con `10.X.N.10/24` e la rotta di default verso il suo router;
- OSPF in area 0 su `eth0` e sulla LAN di ogni router, con i tempi della lezione su `eth0`;
- il DR, il BDR e il router che non può mai essere DR sono quelli della variante;
- le interfacce verso le LAN sono passive.

Il correttore lancia `p2.sh`, spegne e riaccende insieme le `eth0` dei tre router (così l'elezione riparte da zero) e aspetta che ogni router impari da OSPF le LAN degli altri due. Poi guarda gli Hello sullo switch (identificativi, area, tempi, DR, BDR, la priorità 0), controlla che verso le LAN non passi nessun pacchetto OSPF e che le macchine si raggiungano, con la strada giusta.

**Verifica.** `sudo ../../../verifica.sh 12 1 2`

<details><summary>Indizio 1</summary>

Comincia dalla rete senza OSPF: ogni router raggiunge gli altri due sullo switch? Poi OSPF su un router solo: cosa vedi in `show ip ospf interface`?

</details>

<details><summary>Indizio 2</summary>

La priorità è un'impostazione del router intero o di un'interfaccia? Con `?` dentro `interface eth0`, nella console, cosa trovi che cominci con `ip ospf`?

</details>

<details><summary>Indizio 3</summary>

Dove si dice a OSPF di non parlare su un'interfaccia? Cerca *passive* nel manuale di FRR, al capitolo su OSPFv2, o con `?` dentro `interface lan` nella console.

</details>

**Dopo.** Spegni il DR (`ip link set dev eth0 down` dentro `rN`): chi diventa DR, e chi BDR? Riaccendilo: torna DR? Perché, in un collegamento fra due soli router, il DR non serve a niente (lo vedi nella lezione 2)?

---

## Problema 3 — I vicini che non si parlano

**Situazione.** Accendi la rete del guasto con il comando di `dati/variante.txt`: è la rete del problema 2, costruita dal kit con le priorità di fabbrica. Due sedi non raggiungono più le altre: rispetto alla documentazione (area 0 ovunque, tempi della lezione, indirizzi `/24`, MTU 1500, OSPF acceso su `eth0`) sono cambiate **due** cose, su due router diversi.

> [!info] Il contesto
> **Lo scenario.** Due router OSPF diventano vicini solo se sono d'accordo su alcune cose, e la lista è sempre quella: chi la sa a memoria trova il guasto guardando un Hello e lo stato del vicino.
> - **Cosa deve combaciare** fra due vicini su un cavo comune: l'area, i tempi di Hello e di vicino morto, la maschera della rete; e, per arrivare a Full, l'MTU delle interfacce, che i due router si scambiano durante la sincronizzazione.
> - **Gli stati che si fermano**: un vicino che non compare proprio, o che resta in *Init* («ho sentito te, ma tu non hai sentito me»), dice che gli Hello non vanno d'accordo; uno che resta in *ExStart* o *Exchange* dice che il problema viene dopo gli Hello.
>
> **Perché conta.** I messaggi di errore di FRR dicono spesso qual è il disaccordo, ma solo a chi sa dove guardarli. Con la lista in testa basta una cattura.

**Compito.**

1. Trova le due cose cambiate e scrivile in `risposte.txt` con la chiave `cause:`, separate da uno spazio. Scegli fra:
   - `tempi`: i tempi di Hello diversi da quelli della lezione;
   - `area`: `eth0` in un'area diversa dalla 0;
   - `mtu`: l'MTU di `eth0` diversa da 1500;
   - `maschera`: l'indirizzo di `eth0` con una maschera diversa da `/24`;
   - `passiva`: OSPF che non parla su `eth0`.
2. Riparale sul posto, senza rifare la rete.

Il correttore controlla le cause e che la rete sia ancora quella del kit. Poi controlla `eth0` di ogni router (MTU 1500, indirizzo `/24`) e i suoi Hello (area 0, tempi 1 e 4, maschera `/24`), le rotte di ogni router verso le LAN degli altri e che le macchine si raggiungano.

**Verifica.** `sudo ../../../verifica.sh 12 1 3`

<details><summary>Indizio 1</summary>

Cosa vede ogni router in `show ip ospf neighbor`? Chi manca, e in quale stato si sono fermati quelli che ci sono?

</details>

<details><summary>Indizio 2</summary>

Cattura gli Hello sullo switch, con i dettagli: quali campi sono diversi fra un router e l'altro? E chi non manda Hello affatto?

</details>

<details><summary>Indizio 3</summary>

Un guasto che non si vede negli Hello si vede nella configurazione o nelle interfacce: cosa mostrano `show running-config` nella console e `ip link` nel namespace?

</details>

**Dopo.** Quale dei cinque guasti lascia i router vicini ma mai adiacenti, e perché quel controllo esiste? Quale si potrebbe aggirare spegnendo un controllo in FRR, e perché non conviene? Con il guasto `tempi`, cosa scrive nella sua lista dei vicini il router sbagliato, e cosa scrivono gli altri?

---

## Diario

Domande numerate, risposte e correzioni di questa lezione.


---

↑ [Modulo 12](README.md) · → [Lezione 2](l2-laStradaPiuCorta.md)
