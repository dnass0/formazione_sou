---
tags:
  - lezione
  - reti
aliases:
  - Reti 14.2 — Lo stato delle connessioni
---
# Reti 14.2 — Lo stato delle connessioni

Il firewall della lezione 1 guardava ogni pacchetto da solo. Così però non si può scrivere la regola che serve a ogni router: «lascia uscire chi vuole, e lascia rientrare solo le risposte». Per riconoscere una risposta il kernel deve ricordare le connessioni, ed è il lavoro di **conntrack**. Qui guardi cosa ricorda, costruisci il firewall di un router con una DMZ, lo fai funzionare anche quando la strada si stringe e ripari quello che non va.

```sh
cd ~/formazione_sou/studio/lab/reti
sudo ./prepara.sh 14 2 && cd palestra/m14/l2
cat dati/variante.txt
```

> [!info] Le ipotesi di tutta la lezione
> - Hai fatto la lezione 1, il NAT del modulo 07 (masquerade e inoltro di una porta) e il buco nero del modulo 11.
> - **La rete**: `pc` nella LAN (`10.X.1.0/24`) e `web` nella DMZ (`10.X.2.0/24`) dietro il router `fw`; `fw` ha `198.51.100.2/24` su `wan`, verso il router del fornitore `isp` (`198.51.100.1`). `isp` è collegato al router `dc` di un data center (`192.0.2.0/30`: `isp` ha `.1`, `dc` ha `.2`), e dietro `dc` c'è `est` (`203.0.113.10/24`, con `dc` a `.1`), «internet». `isp` conosce la rete di `est` attraverso `dc`, ma non le reti `10.X`, come un vero fornitore.
> - **I nomi delle interfacce**: quelle di `fw` si chiamano `lan`, `dmz` e `wan`; quelle di `isp` e di `dc` hanno il nome del vicino (`fw`, `dc`, `isp`, `est`); `pc`, `web` ed `est` hanno `eth0`.
> - `conntrack` (pacchetto `conntrack-tools`, modulo 07) mostra le connessioni che il kernel ricorda, namespace per namespace. Le pagine sono `conntrack(8)` e, in `nft(8)`, le espressioni `ct`.
> - I servizi li accende il correttore: su `est` il web (porta 80), un servizio UDP sulla 53 e uno che conta i byte ricevuti sulla 9000; su `web` il web e ssh; su `pc` e su `fw` ssh.

```text
 +----+         +----+            +-----+              +----+            +-----+
 | pc |---------| fw |------------| isp |--------------| dc |------------| est |
 +----+   lan   +-+--+    wan     +-----+   (stretto    +----+            +-----+
                  | dmz                    nel problema 2)
               +--+--+
               | web |
               +-----+
```

## La mappa

| # | Problema | Tipo | Stato |
|---|---|---|---|
| 0 | Previsioni — cosa ricorda il kernel | Previsioni | — |
| 1 | `p1.sh` — il firewall di un router con la DMZ | Costruisci | — |
| 2 | `p2.sh` — quando la strada si stringe | Costruisci | — |
| 3 | Il router che lascia passare troppo, o troppo poco (due guasti) | Guasto | — |

---

## Problema 0 — Previsioni

**Situazione.** Accendi la rete delle Previsioni con il comando di `dati/variante.txt`: la rete del disegno, con il NAT e senza filtri. Guardi cosa ricorda `fw` delle connessioni che lo attraversano, poi scrivi due regole di filtro. Al posto di `X` metti il numero della variante.

> [!info] Il contesto
> **Lo scenario.** Ogni router di casa, ogni firewall aziendale e ogni nodo Kubernetes lavorano così: le connessioni che partono da dentro sono ricordate, e i pacchetti che tornano vengono riconosciuti come risposte. Il NAT del modulo 07 funziona proprio grazie a questa memoria.
> - **conntrack** (*connection tracking*, «tracciamento delle connessioni»): la parte di netfilter che ricorda ogni flusso, con gli indirizzi e le porte di andata e di ritorno, e ne segue lo stato. Ricorda anche UDP e ICMP, che non hanno connessioni: per loro una «connessione» è uno scambio recente fra gli stessi indirizzi e le stesse porte, che dura finché non scade un tempo.
> - **Stati** (`ct state` in nftables): **new** (il primo pacchetto di un flusso), **established** (un flusso che ha già visto traffico nei due sensi), **related** («collegato»: un pacchetto nuovo ma legato a un flusso che esiste, come un ICMP di errore che parla di quel flusso), **invalid** (un pacchetto che non torna con niente di ciò che il kernel ricorda).
>
> **Perché conta.** Con lo stato, un firewall si scrive con poche regole che dicono chi può cominciare una connessione; le risposte passano da sole, e solo quelle.

**Compito.** Per ogni riga scrivi **prima** cosa ti aspetti, poi lanciala.

```sh
sudo ip netns exec fw conntrack -L                                  # cosa c'è, prima di tutto?
sudo ip netns exec pc ncat -w2 203.0.113.10 80 </dev/null           # cosa risponde est?
sudo ip netns exec fw conntrack -L -p tcp                           # quante voci? in che stato? con quali indirizzi nei due sensi?
sudo ip netns exec pc ping -c1 203.0.113.10; sudo ip netns exec fw conntrack -L -p icmp
(echo ciao; sleep 1) | sudo ip netns exec pc ncat -u 203.0.113.10 53; sudo ip netns exec fw conntrack -L -p udp
sudo ip netns exec fw nft add table inet prova
sudo ip netns exec fw nft add chain inet prova inoltro '{ type filter hook forward priority 0; policy drop; }'
sudo ip netns exec fw nft add rule inet prova inoltro iifname lan accept
sudo ip netns exec pc ncat -w2 203.0.113.10 80 </dev/null           # passa la risposta?
sudo ip netns exec fw nft add rule inet prova inoltro ct state established accept
sudo ip netns exec pc ncat -w2 203.0.113.10 80 </dev/null           # e adesso?
```

La riga con `sleep 1` tiene aperto lo standard input di `ncat` per un secondo, così fa in tempo a ricevere la risposta UDP prima di chiudere (modulo 05).

**Verifica.** A mano, con Claude.

**Dopo.** Nella voce TCP, perché l'indirizzo di ritorno non è quello di `pc`? Cosa vuol dire il numero che scende, accanto alla voce UDP? Con la sola regola `iifname lan accept`, la connessione si apriva? Fin dove arrivava il SYN, e cosa succedeva al SYN-ACK? Perché la regola sullo stato non apre il router a chi sta fuori?

---

## Problema 1 — `p1.sh`: il firewall di un router con la DMZ

**Situazione.** L'azienda del disegno ha la LAN degli uffici, una DMZ con il server web pubblico e un'uscita verso internet. Il router `fw` deve lasciar fare a ognuno solo ciò che gli serve.

> [!info] Il contesto
> **Lo scenario.** È lo schema classico di un'azienda, o di un VPC nel cloud (modulo 21): una zona privata, una zona pubblica e il router fra le due e internet.
> - **DMZ** (*DeMilitarized Zone*, «zona smilitarizzata»): la rete dei server che devono essere raggiungibili da internet. Se uno di loro viene violato, da lì non si deve poter entrare nella LAN.
> - **Inoltro di una porta** (*port forwarding*, il DNAT del modulo 07): il router riceve sul suo indirizzo pubblico una connessione per una porta e la gira a un server interno. In nftables, nella catena di filtro, una connessione inoltrata così si riconosce con `ct status dnat`.
>
> **Perché conta.** Un firewall con lo stato è sicuro solo se lo stato è l'unica porta per le risposte. Una regola che lascia passare «tutto quello che arriva sulla porta 80», invece di «le connessioni inoltrate verso il web», apre la DMZ e la LAN a chiunque conosca i loro indirizzi.

**Compito.** `p1.sh` costruisce da zero la rete del disegno, con i nomi delle interfacce e gli indirizzi delle ipotesi (`pc` e `web` hanno `.10`, `fw` ha `.1` su `lan` e su `dmz`). Le rotte: le macchine e `fw` hanno la rotta di default verso il router successivo; `dc` verso `isp`; `isp` conosce `203.0.113.0/24` attraverso `dc`. Su `fw`:

- il NAT: la LAN e la DMZ escono su internet con l'indirizzo di `wan`; le connessioni da internet alla porta 80 di `198.51.100.2` vanno a `web`;
- l'inoltro: dalla LAN si può aprire qualunque connessione; dalla DMZ solo verso internet; da internet solo verso il web della DMZ, attraverso l'inoltro della porta; le risposte passano; tutto il resto è scartato;
- `fw` stesso: ssh e ping solo dalla LAN, più le risposte alle connessioni che apre lui; tutto il resto è scartato.

Il correttore lancia `p1.sh`, accende i servizi e prova le connessioni da `pc`, da `web` e da `est`. Poi si mette nei panni di un attaccante collegato al fornitore, che conosce le reti private e prova a raggiungerle direttamente. Infine controlla che le catene dei ganci `input` e `forward` di `fw` abbiano la politica drop.

**Verifica.** `sudo ../../../verifica.sh 14 2 1`

<details><summary>Indizio 1</summary>

Comincia dal modulo 07: rete e NAT, senza filtri. Tutte le prove «che devono passare» passano? Poi la catena di inoltro con la politica drop: cosa si ferma, e perché?

</details>

<details><summary>Indizio 2</summary>

Per ogni frase della consegna: da quale interfaccia entra il pacchetto, da quale esce, e in quale stato è la sua connessione?

</details>

<details><summary>Indizio 3</summary>

La connessione da internet alla porta 80 di `fw`: quando arriva alla catena `forward`, che indirizzo di destinazione ha già? Cerca `ct status` in `man nft`.

</details>

**Dopo.** Togli `ct state invalid drop`, se l'hai messo: quale pacchetto lascerebbe passare, e perché la regola sugli stati non basta? Un attaccante sul collegamento del fornitore riesce a fare un ping alla LAN? E se la DMZ fosse violata, cosa potrebbe raggiungere chi l'ha violata?

---

## Problema 2 — `p2.sh`: quando la strada si stringe

**Situazione.** Il collegamento fra `isp` e `dc` diventa un collegamento di riserva a MTU 1000, ai due capi. `pc` deve poter mandare un file grande a `est` (il servizio sulla porta 9000 conta i byte che riceve). Restano le regole del problema 1.

> [!info] Il contesto
> **Lo scenario.** È il buco nero del modulo 11, ma questa volta l'ICMP «frammentazione necessaria» lo scarta il tuo firewall, non quello di un altro. Succede a chi scrive «lascia passare le risposte» dimenticando che non tutte le risposte sono pacchetti della stessa connessione.
>
> **Perché conta.** Un firewall che scarta gli errori ICMP legati alle connessioni rompe PMTUD per tutta la rete che protegge: i download e gli upload grandi si bloccano, e la causa è lontana da dove si vede il sintomo.

**Compito.** `p2.sh` costruisce tutto ciò che costruiva `p1.sh`, con in più il collegamento `isp`–`dc` a MTU 1000 ai due capi. `pc` deve poter mandare a `est` 200000 byte. Le regole del problema 1 restano tutte, e nessun ICMP che non sia legato a una connessione può entrare dall'esterno.

Il correttore controlla l'MTU del collegamento stretto, rifà le prove del problema 1 e fa mandare a `pc` 200000 byte verso la porta 9000 di `est`.

**Verifica.** `sudo ../../../verifica.sh 14 2 2`

<details><summary>Indizio 1</summary>

L'upload si blocca? Cattura su `wan` di `fw` e su `lan`: chi manda un ICMP, a chi, e fin dove arriva?

</details>

<details><summary>Indizio 2</summary>

In quale stato di conntrack è quell'ICMP? Le tue regole lo lasciano passare?

</details>

**Dopo.** Se il tuo `p1.sh` lasciava già passare quell'ICMP, cosa sarebbe successo con una regola solo per le connessioni stabilite? Perché il collegamento stretto è fra `isp` e `dc`, e non direttamente davanti a `est`? Pensa all'MSS che `est` annuncerebbe (modulo 11). Perché non basta lasciar passare tutti gli ICMP dall'esterno?

---

## Problema 3 — Il router che lascia passare troppo, o troppo poco

**Situazione.** Accendi la rete del guasto con il comando di `dati/variante.txt`: è la rete del problema 2, con il NAT e il filtro documentati nella tabella `inet filtro` di `fw`, scritti come chiedevano i problemi 1 e 2. Sono cambiate **due** cose.

> [!info] Il contesto
> **Lo scenario.** Le regole con lo stato sono poche, e ogni riga conta: toglierne o cambiarne una sola rompe una funzione intera, o ne apre una che doveva restare chiusa.
>
> **Perché conta.** Le prove «da dentro» (il web va, la posta va) non bastano: un firewall si prova anche dall'esterno, da dove arriverebbe un attaccante.

**Compito.**

1. Trova le due cose cambiate e scrivile in `risposte.txt` con la chiave `cause:`, separate da uno spazio. Scegli fra:
   - `risposte`: le risposte delle connessioni non passano;
   - `errori`: gli ICMP legati alle connessioni non passano;
   - `inoltro`: le connessioni inoltrate verso il web non passano;
   - `dmz`: la DMZ può aprire connessioni verso la LAN.
2. Riparale sul posto, nella tabella del kit, senza cancellarla e rifarla.

Il correttore controlla le cause e che la tabella sia ancora quella del kit. Poi rifà le prove dei problemi 1 e 2.

**Verifica.** `sudo ../../../verifica.sh 14 2 3`

<details><summary>Indizio 1</summary>

Rifai a mano le prove del correttore, una per volta: da `pc`, da `web`, da `est`, e l'upload. Quali falliscono?

</details>

<details><summary>Indizio 2</summary>

Aggiungi un `counter` alle regole della catena di inoltro, o guarda `conntrack -L` mentre provi: quale regola decide i pacchetti delle prove che falliscono?

</details>

**Dopo.** Quale dei quattro guasti avrebbe visto per primo un utente, e quale un attaccante? Perché `dmz` è il più pericoloso, anche se nessuno se ne lamenta?

---

## Diario

Domande numerate, risposte e correzioni di questa lezione.


---

← [Lezione 1](l1-tabelleCateneRegole.md) · ↑ [Modulo 14](README.md) · → [Lezione 3](l3-chiScriveLeRegole.md)
