---
tags:
  - lezione
  - reti
aliases:
  - Reti 13.2 — Le politiche
---
# Reti 13.2 — Le politiche

Un'azienda con due fornitori internet vuole tre cose: decidere da quale fornitore esce il suo traffico, decidere da quale le arriva il traffico degli altri, e non diventare mai la strada fra i due fornitori. In BGP queste decisioni si chiamano **politiche**. Qui guardi cosa succede senza politiche, poi le scrivi tu e ripari una rete in cui due politiche sono state rovinate.

```sh
cd ~/formazione_sou/studio/lab/reti
sudo ./prepara.sh 13 2 && cd palestra/m13/l2
cat dati/variante.txt
```

> [!info] Le ipotesi di tutta la lezione
> - Hai fatto la lezione 1. Restano i tempi della lezione 1.
> - **I fornitori non sono tuoi**: `dati/fornitori.sh` costruisce `web` (`192.0.2.10`, una macchina di internet), `inet` (AS 64530, la sua LAN `192.0.2.0/24`), i fornitori `isp-a` (AS 64500) e `isp-b` (AS 64520) e il namespace `azienda`, vuoto ma già collegato ai due fornitori con le interfacce `isp-a` e `isp-b`, ancora senza indirizzi. I fornitori aspettano azienda come vicino BGP con l'AS 64510 e accettano tutto quello che annuncia. Il tuo script lo lancia per primo, con `bash dati/fornitori.sh`.
> - **Gli indirizzi**: azienda ha `10.X.1.2/30` verso `isp-a` (che ha `.1`) e `10.X.2.2/30` verso `isp-b` (che ha `.1`); la sua LAN è `198.51.100.0/24`, con azienda a `.1` su `lan` e la macchina `uff` a `.10` su `eth0`. L'identificativo di azienda è `10.10.10.10`.
> - Le politiche di FRR si scrivono come nei router Cisco: **liste di prefissi** (*prefix-list*) per dire quali reti, **route-map** per dire cosa farne, applicate a un vicino in entrata o in uscita. Sono nel manuale di FRR, ai capitoli *Filtering* e *Route Maps*.

```text
                         +-----+
                         | web |  192.0.2.10
                         +--+--+
                            |
                        +---+--+
                        | inet |  AS 64530
                        +--+---+
                       /        \
              +-------+          +-------+
              | isp-a | AS 64500 | isp-b | AS 64520
              +---+---+          +---+---+
                   \                /
                  +-+--------------+-+
                  |     azienda      |  AS 64510
                  +--------+---------+
                           |
                        +--+--+
                        | uff |  198.51.100.10
                        +-----+
```

## La mappa

| # | Problema | Tipo | Stato |
|---|---|---|---|
| 0 | Previsioni — due fornitori senza politiche | Previsioni | — |
| 1 | `p1.sh` — da dove si esce, e niente transito | Costruisci | — |
| 2 | `p2.sh` — da dove si entra | Costruisci | — |
| 3 | Le politiche rovinate (due guasti) | Guasto | — |

---

## Problema 0 — Previsioni

**Situazione.** Accendi i fornitori e collega azienda a tutti e due, senza nessuna politica. Guardi quale strada sceglie azienda per internet, e cosa racconta ai fornitori. Lancia le righe dalla palestra, mettendo al posto di `X` il numero della variante.

> [!info] Il contesto
> **Lo scenario.** Due fornitori per non restare mai senza internet: è la configurazione di quasi tutte le aziende medie. Ma con BGP lasciato com'è, l'azienda sceglie il fornitore quasi a caso e, peggio, racconta a ognuno le strade dell'altro.
> - **Come sceglie BGP** fra più strade verso la stessa rete: guarda gli attributi in un ordine preciso, e si ferma al primo che fa differenza. Fra i primi ci sono la **local preference** («preferenza locale», un numero che decidi tu dentro il tuo AS: vince il più alto) e la **lunghezza dell'AS path** (vince la più corta). L'ordine completo è nel manuale di FRR, alla voce *Route Selection*.
> - **Transito involontario** (*route leak*, «perdita di rotte»): un'azienda con due fornitori che passa a uno le strade imparate dall'altro si offre come strada fra i due. Se quel fornitore ci crede, il traffico fra due pezzi di internet passa dalla linea dell'azienda.
>
> **Perché conta.** Nel giugno 2019 un'azienda della Pennsylvania con due fornitori ha annunciato a uno le strade imparate dall'altro: per circa due ore una parte del traffico verso grandi siti è passata dalla sua linea, e in gran parte è andata persa. Le politiche servono prima di tutto a evitare questo.

**Compito.** Per ogni riga scrivi **prima** cosa ti aspetti, poi lanciala.

```sh
sudo bash dati/fornitori.sh
sudo ip -n azienda addr add 10.X.1.2/30 dev isp-a; sudo ip -n azienda addr add 10.X.2.2/30 dev isp-b
sudo ../../../frr.sh avvia azienda bgpd
sudo vtysh -N azienda -c 'configure terminal' -c 'router bgp 64510' -c 'no bgp ebgp-requires-policy' \
     -c 'timers bgp 3 9' -c 'neighbor 10.X.1.1 remote-as 64500' -c 'neighbor 10.X.2.1 remote-as 64520'
sleep 15
sudo vtysh -N azienda -c 'show bgp ipv4 unicast 192.0.2.0/24'   # quante strade? quale vince, e perché?
sudo vtysh -N azienda -c 'show bgp ipv4 unicast neighbors 10.X.2.1 advertised-routes'   # cosa racconta a isp-b?
sudo vtysh -N isp-b -c 'show bgp ipv4 unicast 192.0.2.0/24'     # quante strade conosce isp-b?
```

Il correttore del problema 1 cancella questa rete prima di provare la tua.

**Verifica.** A mano, con Claude.

**Dopo.** Le due strade di azienda hanno AS path lunghi uguali: in base a cosa ne ha scelta una, e sceglierebbe la stessa se rifacessi tutto da capo? La strada per internet che isp-b impara da azienda, che AS path ha? Perché isp-b non la usa, oggi, e quando la userebbe?

---

## Problema 1 — `p1.sh`: da dove si esce, e niente transito

**Situazione.** `isp-a` è la linea veloce, `isp-b` quella di riserva. Il traffico di azienda verso internet deve uscire da `isp-a`, e passare da `isp-b` solo quando `isp-a` non c'è. Azienda non deve mai fare da strada fra i due fornitori.

> [!info] Il contesto
> **Lo scenario.** È la prima cosa che si configura con due fornitori: la preferenza in uscita, che decide l'azienda da sola, e il filtro sugli annunci, che protegge internet dall'azienda.
> - **Uscita** (*outbound*, il traffico che parte da te): si sceglie con un attributo che vale solo dentro il tuo AS e che non viaggia verso gli altri.
> - **Annunciare solo il proprio**: verso ogni fornitore si annunciano le proprie reti e nient'altro. Un filtro in uscita che lascia passare solo quelle chiude per sempre la porta al transito involontario.
>
> **Perché conta.** I fornitori seri filtrano gli annunci dei clienti (lezione 3), ma non tutti lo fanno: il filtro in uscita è responsabilità di chi annuncia.

**Compito.** `p1.sh` comincia con `bash dati/fornitori.sh` e poi costruisce azienda e `uff`, con gli indirizzi delle ipotesi:

- BGP su azienda, AS 64510, con i due fornitori come vicini e i tempi della lezione; azienda annuncia `198.51.100.0/24` a tutti e due;
- il traffico verso internet esce da `isp-a`; se il collegamento con `isp-a` cade, esce da `isp-b`;
- azienda annuncia ai fornitori solo `198.51.100.0/24`.

Il correttore aspetta le rotte e segue la strada da `uff` verso `192.0.2.1`, poi spegne il collegamento con `isp-a` e la segue di nuovo. Infine, per ogni fornitore, spegne il suo collegamento con `inet` e controlla che quel fornitore non trovi internet attraverso azienda.

**Verifica.** `sudo ../../../verifica.sh 13 2 1`

<details><summary>Indizio 1</summary>

Fra gli attributi che BGP guarda per primi, quale decide azienda da sola, senza che i fornitori lo vedano? Dove lo metti: sulle strade che arrivano da `isp-a`, o su quelle che vanno verso `isp-a`?

</details>

<details><summary>Indizio 2</summary>

Una route-map si applica a un vicino in una direzione. Quale direzione ti serve per la preferenza, e quale per il filtro sugli annunci?

</details>

**Dopo.** Togli il filtro sugli annunci e rifai la prova del correttore a mano: cosa trova `isp-b` quando perde `inet`? Perché il transito involontario non si vede finché tutto funziona? Con la preferenza su `isp-a`, il traffico che arriva **da** internet passa anche lui da `isp-a`? Guardalo con `tracepath` da `web`.

---

## Problema 2 — `p2.sh`: da dove si entra

**Situazione.** Anche il traffico che arriva da internet verso `uff` deve entrare da `isp-a`, e da `isp-b` solo quando `isp-a` non c'è. Restano le regole del problema 1.

> [!info] Il contesto
> **Lo scenario.** La strada di ritorno non la decide l'azienda: la decidono gli altri AS, con le loro regole. L'azienda può solo rendere meno attraente un annuncio, perché gli altri scelgano l'altro.
> - **Allungare l'AS path** (*AS path prepending*): annunciare una rete con il proprio AS ripetuto più volte. Per chi la riceve la strada sembra più lunga, e a parità di tutto il resto ne sceglie un'altra.
>
> **Perché conta.** È il modo più usato per bilanciare il traffico in entrata fra due fornitori, ma è una richiesta, non un ordine: un AS che usa la local preference ignora la lunghezza dell'AS path.

**Compito.** `p2.sh` costruisce tutto ciò che costruiva `p1.sh`, più ciò che serve perché il traffico da internet verso `198.51.100.0/24` entri da `isp-a`, e da `isp-b` quando `isp-a` non c'è.

Il correttore segue la strada da `web` verso `uff` fino al fornitore da cui entra, spegne il collegamento fra azienda e `isp-a` e la segue di nuovo. Poi rifà le prove dell'uscita del problema 1.

**Verifica.** `sudo ../../../verifica.sh 13 2 2`

<details><summary>Indizio 1</summary>

Chi sceglie da dove entra il traffico per `uff`? Che strade conosce `inet` verso `198.51.100.0/24`, e con quali AS path?

</details>

<details><summary>Indizio 2</summary>

Su quale dei due annunci di azienda deve sembrare più lunga la strada? Cerca *prepend* nel capitolo sulle route-map del manuale di FRR.

</details>

**Dopo.** Quante volte hai ripetuto l'AS, e quante ne servono davvero qui? Cosa succederebbe se `inet` desse una local preference più alta alle strade imparate da `isp-b`? Perché i grandi fornitori mettono spesso una local preference più alta sulle strade dei loro clienti che su quelle degli altri fornitori?

---

## Problema 3 — Le politiche rovinate

**Situazione.** Accendi la rete del guasto con il comando di `dati/variante.txt`: è la rete del problema 2, costruita dal kit. La documentazione di azienda dice: preferenza alta sulle strade che arrivano da `isp-a`; AS path allungato sugli annunci verso `isp-b`; verso tutti e due i fornitori solo `198.51.100.0/24`; da tutti e due si accetta tutto. Qualcuno ha «sistemato» le politiche, e sono cambiate **due** cose.

> [!info] Il contesto
> **Lo scenario.** Le politiche BGP si rovinano quasi sempre allo stesso modo: una route-map copiata sul vicino sbagliato, una riga tolta «perché sembrava inutile», una route-map applicata nella direzione sbagliata. Niente si spegne: il traffico prende un'altra strada, o la riserva non funziona quando serve.
>
> **Perché conta.** Per trovare questi guasti bisogna guardare cosa entra e cosa esce, vicino per vicino, e confrontarlo con la documentazione: la sessione è sempre aperta.

**Compito.**

1. Trova le due cose cambiate e scrivile in `risposte.txt` con la chiave `cause:`, separate da uno spazio. Scegli fra:
   - `preferenza`: la preferenza alta data alle strade del fornitore sbagliato;
   - `allungamento`: l'AS path allungato verso il fornitore sbagliato;
   - `perdita`: un annuncio che lascia passare più della rete di azienda;
   - `entrata`: un filtro che, da un fornitore, non lascia entrare le sue strade.
2. Riparale sul posto, senza rifare la rete.

Il correttore controlla le cause e che la rete sia ancora quella del kit. Poi rifà le prove dell'uscita, dell'entrata e del transito dei problemi 1 e 2.

**Verifica.** `sudo ../../../verifica.sh 13 2 3`

<details><summary>Indizio 1</summary>

Da `uff` verso internet, e da `web` verso `uff`: da dove passa oggi il traffico? Cosa succede se spegni il collegamento con `isp-a`?

</details>

<details><summary>Indizio 2</summary>

Per ogni vicino di azienda: cosa riceve (`received-routes` o la tabella BGP) e cosa annuncia (`advertised-routes`)? Cosa c'è scritto in `show running-config` sotto le route-map?

</details>

**Dopo.** Quale dei quattro guasti non cambia niente finché tutto funziona? Come lo scopriresti senza aspettare un guasto vero? Prova a scrivere un controllo da mettere in uno script, che confronti gli annunci verso i fornitori con l'elenco delle reti di azienda.

---

## Diario

Domande numerate, risposte e correzioni di questa lezione.


---

← [Lezione 1](l1-laSessione.md) · ↑ [Modulo 13](README.md) · → [Lezione 3](l3-quandoVaStorto.md)
