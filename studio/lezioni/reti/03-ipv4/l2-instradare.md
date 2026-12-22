---
tags:
  - lezione
  - reti
aliases:
  - Reti 03.2 — Instradare
---
# Reti 03.2 — Instradare

Con un router basta un gateway per parte. Con due o tre router ognuno deve sapere dove stanno le reti che non tocca, e la strada dell'andata non è per forza quella del ritorno. Qui prevedi cosa fa il TTL lungo una catena di router, poi costruisci reti in cui decidi tu la strada.

```sh
cd ~/formazione_sou/studio/lab/reti
sudo ./prepara.sh 03 2 && cd palestra/m03/l2
cat dati/variante.txt
```

> [!info] Le ipotesi di tutta la lezione
> - Hai fatto la lezione 1: sai costruire un router con due reti.
> - I cavi fra due router (**reti di transito**) usano prefissi `/30`: quattro indirizzi, due assegnabili, uno per parte.
> - Le rotte sono **statiche**: le scrivi tu, nessun protocollo le scopre (OSPF arriva nel modulo 12).

## La mappa

| # | Problema | Tipo | Stato |
|---|---|---|---|
| 1 | `previsione.txt` — il TTL lungo la catena | Previsione del filo | — |
| 2 | `p2.sh` — due router e tre reti | Costruisci | — |
| 3 | `p3.sh` — la strada lunga all'andata, la corta al ritorno | Costruisci | — |

---

## Problema 1 — Il TTL lungo la catena

**Situazione.** Il kit costruisce questa rete e da `a` manda due ping a `b`: il primo con un TTL basso (il valore è in `dati/variante.txt`), il secondo con il TTL normale. Prima di guardare, scrivi cosa passerà sul cavo fra `a` e `r1`.

```text
 +---+  LAN 1   +----+  transito /30  +----+  LAN 2   +---+
 | a |----------| r1 |----------------| r2 |----------| b |
 +---+    ^     +----+                +----+          +---+
          cattura qui
```

> [!info] Il contesto
> **Lo scenario.** `traceroute` e `tracepath` scoprono la strada verso una macchina proprio così: pacchetti con TTL 1, 2, 3... e chi risponde «tempo scaduto» a ogni passo è il router di quel salto.
> - **ICMP Time Exceeded** (tipo 11, «tempo scaduto»): il messaggio che un router manda indietro al mittente quando scarta un pacchetto arrivato con TTL 1.
> - **TTL di partenza**: ogni sistema sceglie il suo; Linux usa 64.
>
> **Perché conta.** Il TTL che leggi in un pacchetto ricevuto ti dice quanti router ha attraversato. Chi lo sa leggere capisce da una sola riga di cattura se un pacchetto viene da vicino o da lontano.

**Compito.** In `previsione.txt` scrivi una riga per pacchetto ICMP, nell'ordine in cui passano sul cavo fra `a` e `r1`:

```text
TIPO DA A ttl=N
```

- `TIPO` è uno fra `icmp-richiesta`, `icmp-risposta`, `icmp-tempo-scaduto`.
- `DA` e `A` sono i namespace che possiedono l'indirizzo IP sorgente e quello di destinazione del pacchetto (`a`, `r1`, `r2`, `b`).
- `N` è il TTL scritto nel pacchetto **mentre passa su quel cavo**.

ARP non si conta. Il correttore costruisce la rete, cattura, confronta e ti dice da quale riga la previsione smette di coincidere.

**Verifica.** `sudo ../../../verifica.sh 03 2 1`

<details><summary>Indizio 1</summary>

Segui il primo pacchetto: con quale TTL lascia `a`? Cosa fa `r1` prima di decidere se inoltrarlo? E se lo inoltra, cosa fa `r2`?

</details>

<details><summary>Indizio 2</summary>

Il messaggio «tempo scaduto» è un pacchetto nuovo, creato dal router che scarta. Con quale TTL parte? Quanti router attraversa prima di passare sul cavo che stai guardando?

</details>

**Dopo.** Da quale indirizzo di `r2` arriva il «tempo scaduto», e perché proprio quello? Prova `tracepath -n` e `ping -t` da `a`: cosa usa `tracepath` al posto di ICMP? Cosa vedresti se un router non mandasse i «tempo scaduto»?

---

## Problema 2 — `p2.sh`: due router e tre reti

**Situazione.** Una sede con tre reti: la LAN degli uffici dietro `r1`, la LAN dei server e quella delle stampanti dietro `r2`. I due router sono collegati da un cavo di transito.

> [!info] Il contesto
> **Lo scenario.** In una rete con più router, ognuno deve conoscere le reti che non tocca direttamente: o con una rotta di default, o con rotte precise.
> - **Rotta statica**: scritta a mano, con la rete di destinazione e il next hop, che deve essere un indirizzo **su una rete connessa**.
> - **Rotta di ritorno**: la rotta che serve al router lontano per rispondere. L'errore più comune è dimenticarla: l'andata arriva, la risposta no.
>
> **Perché conta.** Un ping che non torna non dice dove si è perso. Si scopre solo guardando le tabelle di tutti i router sulla strada, di andata *e* di ritorno.

**Compito.** `p2.sh` costruisce da zero questa rete (i prefissi cominciano con `10.W`, in `dati/variante.txt`):

```text
   LAN 1 10.W.1.0/24        transito 10.W.12.0/30        LAN 2 10.W.2.0/24
 +----------+         +----------+           +----------+         +----------+
 | a        |         | r1       |           | r2       |         | b        |
 | eth0 .10 +---------+ .1    .1 +-----------+ .2    .1 +---------+ eth0 .10 |
 +----------+         +----------+           |          |         +----------+
                                             |       .1 +----+
                                             +----------+    |    LAN 3 10.W.3.0/24
                                                             |    +----------+
                                                             +----+ eth0 .10 |
                                                                  | c        |
                                                                  +----------+
```

- Namespace `a`, `b`, `c`, `r1`, `r2`; `a`, `b`, `c` hanno `eth0` e una rotta di default verso il loro router.
- **`r1` e `r2` non hanno rotte di default**: solo rotte precise verso le reti che non toccano.
- Il correttore controlla che tutti raggiungano tutti e le strade: `a` → `b` e `a` → `c` passano da `r1` e `r2`; `c` → `a` da `r2` e `r1`; `b` → `c` solo da `r2`.

**Verifica.** `sudo ../../../verifica.sh 03 2 2`

<details><summary>Indizio 1</summary>

Fai una tabella su carta: per ogni router, quali reti conosce già perché le tocca, e quali gli mancano? Per ognuna che manca, qual è il next hop?

</details>

<details><summary>Indizio 2</summary>

`man ip-route`: come si scrive una rotta verso una rete con un next hop? Quando un ping va e non torna, guarda la tabella del router più lontano.

</details>

**Dopo.** Quante rotte statiche hai scritto in tutto? Se aggiungi una LAN 4 dietro `r1`, quali router devi toccare? Perché con cento reti questo modo non scala?

---

## Problema 3 — `p3.sh`: la strada lunga all'andata, la corta al ritorno

**Situazione.** Tre router a triangolo. Il collegamento diretto fra `r1` e `r3` è nuovo e ancora in prova: il traffico da `a` verso `b` deve continuare a passare da `r2`, mentre le risposte da `b` possono già usare il collegamento diretto.

> [!info] Il contesto
> **Lo scenario.** Con più strade possibili, chi scrive le rotte decide quale si usa. Andata e ritorno possono prendere strade diverse: si chiama **instradamento asimmetrico**, ed è normale su internet.
> - **Instradamento asimmetrico**: andata e ritorno di una conversazione passano da router diversi.
> - **Firewall con stato**: un filtro che segue le connessioni (modulo 14). Se vede solo l'andata o solo il ritorno, scarta: è il motivo per cui l'asimmetria va decisa, non subita.
>
> **Perché conta.** Una rotta sbagliata non dà errori finché tutto funziona: il guasto appare quando un collegamento cade o un firewall entra in mezzo.

**Compito.** `p3.sh` costruisce da zero questa rete (prefissi `10.W`, in `dati/variante.txt`):

```text
                              +------------+
                    .12.2/30  |     r2     |  .23.1/30
                  +-----------+            +-----------+
                  |           +------------+           |
                  | .12.1/30                   .23.2/30|
   LAN 1    +-----+------+                      +------+-----+    LAN 2
 +------+   |     r1     |      .13.0/30        |     r3     |   +------+
 | a .10+---+ .1         +----------------------+         .1 +---+ b .10|
 +------+   +------------+ .13.1          .13.2 +------------+   +------+
  10.W.1.0/24                                                 10.W.2.0/24
```

- Namespace `a`, `b`, `r1`, `r2`, `r3`. LAN 1 `10.W.1.0/24` (`a` .10, `r1` .1), LAN 2 `10.W.2.0/24` (`b` .10, `r3` .1). Transiti: `r1`–`r2` `10.W.12.0/30`, `r2`–`r3` `10.W.23.0/30`, `r1`–`r3` `10.W.13.0/30`; in ogni transito il router con il numero più basso ha l'indirizzo `.1`, l'altro `.2`. I nomi delle interfacce dei router li scegli tu.
- Il correttore controlla le strade: `a` → `b` passa da `r1`, `r2`, `r3`; `b` → `a` passa da `r3`, `r1`. Il collegamento diretto `r1`–`r3` funziona.

**Verifica.** `sudo ../../../verifica.sh 03 2 3`

<details><summary>Indizio 1</summary>

Segui i due versi separatamente. Per l'andata: a chi consegna `r1` i pacchetti per la LAN 2? E `r2`? Per il ritorno: a chi consegna `r3` i pacchetti per la LAN 1?

</details>

<details><summary>Indizio 2</summary>

`r2` sta in mezzo solo all'andata. Gli serve comunque una rotta verso la LAN 1? Prova a toglierla e guarda cosa misura la strada a TTL crescente: chi deve rispondere «tempo scaduto» ad `a`?

</details>

<details><summary>Indizio 3</summary>

Le rotte ti sembrano giuste, ma il ping da `a` a `b` non torna? Cattura su ogni interfaccia di `r1` e di `r3`: dove entra l'ultimo pacchetto che vedi, e dove dovrebbe uscire? Su Rocky ogni namespace nasce con un controllo che scarta i pacchetti arrivati da un'interfaccia da cui il router non manderebbe la risposta. Il suo nome comincia con `rp_`: lo trovi con `sysctl -a` dentro un router, ed è spiegato in `/usr/share/doc/kernel-doc-*/Documentation/networking/ip-sysctl.rst`. Leggi bene quale valore vale, fra quello di `all` e quello dell'interfaccia.

</details>

**Dopo.** Cosa vedrebbe un `tcpdump` sul collegamento `r1`–`r2` durante un ping da `a` a `b`? E sul `r1`–`r3`? Se il collegamento `r1`–`r2` cade, cosa succede all'andata, e perché nessuno se ne accorge da solo?

---

## Diario

Domande numerate, risposte e correzioni di questa lezione.


---

← [Lezione 1](l1-indirizziESottoreti.md) · ↑ [Modulo 03](README.md) · → [Lezione 3](l3-ilPrimoGuasto.md)
