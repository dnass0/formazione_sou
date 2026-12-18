---
tags:
  - lezione
  - reti
aliases:
  - Reti 02.2 — La cache ARP
---
# Reti 02.2 — La cache ARP

Un pacchetto IP per `192.168.X.13` non può partire finché il kernel non sa il MAC di `.13`. Lo chiede con ARP e si segna la risposta in una tabella, la **cache ARP**. Qui prevedi cosa passa sul filo al primo ping, costruisci una macchina che ARP non lo usa, e scovi un indirizzo usato da due macchine.

```sh
cd ~/formazione_sou/studio/lab/reti
sudo ./prepara.sh 02 2 && cd palestra/m02/l2
cat dati/variante.txt
```

> [!info] Le ipotesi di tutta la lezione
> - Hai fatto la lezione 1: sai costruire uno switch con tre macchine e leggere un frame ARP.
> - `prepara.sh` lascia accesa la rete del problema 3. I problemi 1 e 2 la cancellano: fai prima il 3, oppure rilancia `prepara.sh` con lo stesso seme.
> - Nelle reti del kit IPv6 è spento, così le catture non hanno rumore.

## La mappa

| # | Problema | Tipo | Stato |
|---|---|---|---|
| 1 | `previsione-*.txt` — il primo ping, visto da due porte | Previsione del filo | — |
| 2 | `p2.sh` — una macchina che non risponde ad ARP | Costruisci | — |
| 3 | `risposte.txt` — due macchine, un indirizzo | Risposte | — |

---

## Problema 1 — Il primo ping, visto da due porte

**Situazione.** Tre macchine su uno switch, cache ARP vuote, switch che non ha ancora imparato niente. Una macchina manda **un solo** ping a un'altra (quali, lo dice `dati/variante.txt`). Prima di guardare, scrivi cosa passerà sulla porta dello switch verso il mittente, e cosa sulla porta verso la terza macchina, quella che non c'entra.

> [!info] Il contesto
> **Lo scenario.** «Da quella porta vedo passare tutto» è una delle frasi più sbagliate nelle reti: uno switch che ha imparato manda i frame solo dove servono. Chi mette un analizzatore su una porta deve sapere cosa ci vedrà.
> - **Cache ARP** (*cache*, francese, «nascondiglio»: una scorta tenuta a portata di mano): la tabella del kernel con le coppie IP → MAC già scoperte. `ip neigh` la mostra (*neighbour*, «vicino»).
> - **Broadcast** (inglese, «trasmissione a tutti», come la radio): un frame per `ff:ff:ff:ff:ff:ff`, che lo switch manda su tutte le porte.
> - **Unicast** («a uno solo»): un frame per un MAC preciso.
>
> **Perché conta.** Se non sai cosa deve passare, non riconosci ciò che passa e non dovrebbe: un ARP che si ripete, una risposta che non arriva.

**Compito.** Scrivi due file, una riga per frame, nell'ordine in cui passano:

- `previsione-mittente.txt`: ciò che passa sulla porta dello switch collegata al mittente;
- `previsione-terzo.txt`: ciò che passa sulla porta collegata alla terza macchina.

Ogni riga ha la forma `TIPO DA A`, dove `TIPO` è uno fra `arp-richiesta`, `arp-risposta`, `icmp-richiesta`, `icmp-risposta`; `DA` e `A` sono i nomi delle macchine (`h1`, `h2`, `h3`) presi dai MAC del frame, oppure `tutti` per il broadcast. Le righe che cominciano con `#` sono commenti.

Il correttore ricostruisce la rete, svuota cache e switch, cattura su quelle due porte durante il ping e confronta con le tue righe. Ti dice solo da quale riga la previsione smette di coincidere.

**Verifica.** `sudo ../../../verifica.sh 02 2 1`

<details><summary>Indizio 1</summary>

Prima del ping, il mittente conosce l'IP del destinatario ma non il suo MAC. Può mandare il pacchetto ICMP? Cosa deve fare prima?

</details>

<details><summary>Indizio 2</summary>

Lo switch impara dal MAC **sorgente** di ogni frame che riceve. Dopo il primo frame del mittente, cosa sa? E dopo la risposta del destinatario? Un frame unicast per un MAC che lo switch conosce, su quali porte esce?

</details>

**Dopo.** Il destinatario, quando riceve la richiesta ARP, deve a sua volta chiedere il MAC del mittente per rispondere? Perché no? Se rilanci il ping dopo un secondo, cosa passa sulla porta del mittente? E dopo dieci minuti? Guarda `ip neigh` e cerca in `man ip-neighbour` cosa vogliono dire gli stati `REACHABLE` e `STALE`; `man 7 arp` racconta i tempi che li fanno cambiare.

---

## Problema 2 — `p2.sh`: una macchina che non risponde ad ARP

**Situazione.** Un vecchio apparato di misura, `h3`, non deve rispondere alle richieste ARP (così una scansione della rete non lo trova). Le altre due macchine devono comunque parlargli, e lui a loro.

> [!info] Il contesto
> **Lo scenario.** Voci ARP scritte a mano si usano per apparati critici, per difendersi dagli ARP falsi (lo vedrai nel modulo 22) o con interfacce che non possono usare ARP.
> - **Voce statica** (o permanente): una coppia IP → MAC scritta a mano nella cache, che non scade e non viene mai chiesta sul filo.
> - **NOARP** (*no ARP*, «niente ARP»): il segno che `ip link` mostra su un'interfaccia che non usa ARP: non chiede e non risponde.
>
> **Perché conta.** Togliere ARP a una macchina senza dare le voci a tutti quelli che le parlano la rende irraggiungibile, e il guasto non lascia tracce nei log.

**Compito.** `p2.sh` costruisce da zero la rete del problema 1 della lezione 1 (nomi, MAC e indirizzi di questa variante, in `dati/variante.txt`), con in più:

- l'interfaccia `eth0` di `h3` non usa ARP;
- `h1` e `h2` hanno una voce permanente per `h3`; `h3` ha una voce permanente per `h1` e una per `h2`;
- fra `h1` e `h2`, che usano ARP normalmente, niente voci permanenti.

Il correttore controlla le voci, che tutte e tre le macchine si raggiungano, e che `h1`, tolta la sua voce per `h3`, **non** riesca più a raggiungerlo.

**Verifica.** `sudo ../../../verifica.sh 02 2 2`

<details><summary>Indizio 1</summary>

Quale oggetto di `ip` gestisce la cache ARP? `man ip-neighbour`: come si aggiunge una voce, e quale stato la rende permanente?

</details>

<details><summary>Indizio 2</summary>

Togliere ARP a un'interfaccia è un'impostazione dell'interfaccia stessa: cercala in `man ip-link`, fra le parole che si danno a `ip link set`. Poi chiediti: `h3` riesce a rispondere a un ping di `h1` se non sa il MAC di `h1`, e non può chiederlo?

</details>

**Dopo.** Come appare la voce permanente in `ip neigh`, rispetto a una imparata? Cosa succede se la scheda di `h3` viene sostituita e cambia MAC? Perché le voci statiche non scalano su una rete di mille macchine?

---

## Problema 3 — `risposte.txt`: due macchine, un indirizzo

**Situazione.** Sulla rete accesa da `prepara.sh` una delle tre macchine ogni tanto «sparisce»: i suoi ping a volte rispondono, a volte no. Il sospetto: qualcuno ha preso il suo stesso indirizzo IP. Il MAC vero della macchina legittima è in `dati/variante.txt`.

> [!info] Il contesto
> **Lo scenario.** Un indirizzo doppio nasce da un indirizzo statico scritto due volte, o da un apparato portato da casa. I sintomi sembrano un guasto intermittente.
> - **Indirizzo conteso** (*IP conflict*): due interfacce sulla stessa rete con lo stesso IPv4. Chi chiede con ARP riceve due risposte, e la cache tiene quella arrivata per ultima.
> - **`arping`** (da *ARP* e *ping*: un ping fatto con ARP invece che con ICMP): manda richieste ARP a mano e mostra chi risponde; sa anche controllare se un indirizzo è già usato (*duplicate address detection*, «rilevamento degli indirizzi doppi»). Pagina `arping(8)`, pacchetto `iputils`.
>
> **Perché conta.** Il traffico finisce a caso all'una o all'altra macchina: connessioni che cadono, risposte da un server sbagliato.

**Compito.** Senza cambiare la rete, trova l'intruso e aggiungi a `risposte.txt`:

| Chiave | Domanda |
|---|---|
| `indirizzo_conteso` | L'indirizzo IPv4 usato due volte |
| `mac_intruso` | Il MAC dell'intruso |
| `namespace_intruso` | Il nome del namespace in cui sta l'intruso |
| `porta_intruso` | La porta dello switch dietro cui sta l'intruso |

**Verifica.** `sudo ../../../verifica.sh 02 2 3`

<details><summary>Indizio 1</summary>

Da una delle macchine legittime, chiedi con ARP chi ha ciascuno degli indirizzi della rete. Quante risposte arrivano per ognuno? `man arping`.

</details>

<details><summary>Indizio 2</summary>

Ora hai un MAC. Chi sa dove sta un MAC? E per il nome del namespace: quale comando elenca i namespace, e come cerchi in quale c'è quel MAC?

</details>

**Dopo.** Perché `ping` da solo non ti avrebbe mai detto che gli indirizzi erano due? Cosa vede la cache ARP di `h1` se le due risposte arrivano in ordine diverso? Come lo impedirebbe un server DHCP (modulo 06)?

---

## Diario

Domande numerate, risposte e correzioni di questa lezione.


---

← [Lezione 1](l1-loSwitch.md) · ↑ [Modulo 02](README.md) · → [Modulo 03](../03-ipv4/README.md)
