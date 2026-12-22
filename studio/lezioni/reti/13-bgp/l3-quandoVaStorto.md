---
tags:
  - lezione
  - reti
aliases:
  - Reti 13.3 — Quando va storto
---
# Reti 13.3 — Quando va storto

BGP si fida di ciò che gli annunciano. Se un AS annuncia una rete che non è sua, per sbaglio o apposta, il traffico per quella rete va da lui. Qui guardi un dirottamento dal vivo, fai i conti di come BGP sceglie fra più strade e ripari una rete in cui il fornitore, l'azienda o un cliente ha sbagliato qualcosa.

```sh
cd ~/formazione_sou/studio/lab/reti
sudo ./prepara.sh 13 3 && cd palestra/m13/l3
cat dati/variante.txt
```

> [!info] Le ipotesi di tutta la lezione
> - Hai fatto le lezioni 1 e 2. La rete è quella della lezione 2, con le politiche di azienda come da documentazione (preferenza su `isp-a`, AS path allungato verso `isp-b`, annunci limitati a `198.51.100.0/24`).
> - In più c'è `intruso` (AS 64666, la sua rete `203.0.113.0/24`), un altro cliente di `isp-b`, sul transito `10.X.4.0/30` (`isp-b` ha `.1`, `intruso` ha `.2`).
> - In questa lezione `isp-b` è tuo: sei tu il suo amministratore, oltre che quello di azienda. `intruso` invece non lo è.

```text
                         +-----+
                         | web |
                         +--+--+
                        +---+--+
                        | inet |
                        +--+---+
                       /        \
              +-------+          +-------+       +---------+
              | isp-a |          | isp-b |-------| intruso |  AS 64666
              +---+---+          +---+---+       +---------+
                   \                /
                  +-+--------------+-+
                  |     azienda      |
                  +--------+---------+
                        +--+--+
                        | uff |
                        +-----+
```

## La mappa

| # | Problema | Tipo | Stato |
|---|---|---|---|
| 0 | Previsioni — un dirottamento | Previsioni | — |
| 1 | `risposte.txt` — come sceglie BGP | Risposte | — |
| 2 | Quando va storto (due guasti) | Guasto | — |

---

## Problema 0 — Previsioni

**Situazione.** Accendi la rete delle Previsioni con il comando di `dati/variante.txt`: la rete del disegno, ma `isp-b` non filtra gli annunci dei suoi clienti. Poi `intruso` annuncia un pezzo della rete di azienda.

> [!info] Il contesto
> **Lo scenario.** Nel 2008 un fornitore pachistano, per bloccare YouTube nel suo paese, ha annunciato un pezzo della rete di YouTube; l'annuncio è uscito dal paese, e per circa due ore gran parte di internet ha mandato il traffico di YouTube in Pakistan. Nel 2018 un dirottamento dei server DNS di Amazon ha permesso di rubare criptovalute agli utenti di un sito. Il meccanismo è sempre lo stesso.
> - **Dirottamento** (*BGP hijacking*): un AS annuncia una rete che appartiene a un altro. Se annuncia un pezzo più piccolo, cioè un prefisso più lungo, vince comunque, perché i router scelgono sempre la rotta con il prefisso più lungo prima di guardare qualunque regola di BGP (modulo 03).
> - **Filtrare i clienti**: un fornitore accetta da ogni cliente solo le reti che il cliente ha davvero. È la prima difesa, e la più efficace. Oggi la si accompagna con la **RPKI** (*Resource Public Key Infrastructure*), con cui chi possiede una rete firma quale AS può annunciarla.
>
> **Perché conta.** Un dirottamento non si vede da dentro l'AS dirottato: la tua rete funziona, ma il traffico che dovrebbe arrivarti va altrove.

**Compito.** Per ogni riga scrivi **prima** cosa ti aspetti, poi lanciala.

```sh
sudo ip netns exec web tracepath -n 198.51.100.10          # da dove passa il traffico per uff?
sudo ip -n intruso addr add 198.51.100.1/25 dev lo
sudo vtysh -N intruso -c 'configure terminal' -c 'router bgp 64666' \
     -c 'address-family ipv4 unicast' -c 'network 198.51.100.0/25'
sleep 5
sudo ip -n inet route | grep 198.51.100                     # quante rotte, e verso chi?
sudo ip netns exec web tracepath -n 198.51.100.10          # e adesso?
sudo ip -n azienda route | grep 198.51.100                  # e azienda, dove manda i pacchetti per la sua LAN?
sudo ip netns exec uff ping -c2 -W1 192.0.2.10              # uff raggiunge internet?
sudo vtysh -N intruso -c 'configure terminal' -c 'router bgp 64666' \
     -c 'address-family ipv4 unicast' -c 'no network 198.51.100.0/25'
```

**Verifica.** A mano, con Claude.

**Dopo.** Perché l'annuncio di `intruso` ha vinto, se l'AS path era più lungo? Perché anche `uff` ha smesso di raggiungere internet? Quale filtro di azienda, in entrata, avrebbe almeno salvato la sua LAN? Se `intruso` avesse annunciato `198.51.100.0/24`, uguale a quello di azienda, chi avrebbe vinto?

---

## Problema 1 — `risposte.txt`: come sceglie BGP

**Situazione.** Prima di cambiare una politica si fa il conto: fra le strade che il router conosce, quale vincerà. Le tre strade della tua variante sono in `dati/variante.txt`.

> [!info] Il contesto
> **Lo scenario.** Un collega chiede perché il traffico esce dalla linea sbagliata. La risposta sta quasi sempre nei primi passi della scelta: chi li sa a memoria risponde guardando una tabella.
> - **MED** (*Multi-Exit Discriminator*, «discriminante fra più uscite»): un numero che un AS vicino mette sulle strade per dirti da quale dei suoi collegamenti preferisce ricevere il traffico; vince il più basso. Di solito si confronta solo fra strade che arrivano dallo stesso AS vicino.
> - **Origine** (*origin*): da dove la strada è entrata in BGP (IGP, EGP o «incompleta»); qui è uguale per tutte.
>
> **Perché conta.** L'ordine dei criteri spiega perché un attributo che sembra decisivo, come la lunghezza dell'AS path, a volte non conta niente.

**Compito.** Aggiungi a `risposte.txt`:

| Chiave | Domanda |
|---|---|
| `strada_vincente` | Quale delle tre strade della variante sceglie BGP: `1`, `2` o `3`. Se nessuno dei tre attributi della variante le distingue, scrivi `pari`. |
| `attributo_piu_forte` | Fra local preference, lunghezza dell'AS path e MED, quale guarda BGP per primo? |
| `prefisso_piu_specifico_vince` | Nelle Previsioni c'erano `198.51.100.0/24` (da azienda) e `198.51.100.0/25` (da intruso): quale prefisso usa `inet` per un pacchetto verso `198.51.100.10`? |

**Verifica.** `sudo ../../../verifica.sh 13 3 1`

<details><summary>Indizio 1</summary>

Cerca la voce *Route Selection* nel manuale di FRR, o la sezione 9.1 della RFC 4271: in che ordine vengono gli attributi?

</details>

**Dopo.** Perché la local preference viene prima della lunghezza dell'AS path? Chi la decide, e chi decide invece l'AS path? Perché il MED non si confronta fra strade che arrivano da AS diversi?

---

## Problema 2 — Quando va storto

**Situazione.** Accendi la rete del guasto con il comando di `dati/variante.txt`. La documentazione dice: `isp-b` accetta da azienda solo `198.51.100.0/24` e da `intruso` solo `203.0.113.0/24`; le politiche di azienda sono quelle della lezione 2. Gli utenti segnalano problemi, ma non sono d'accordo su quali. Sono cambiate **due** cose.

> [!info] Il contesto
> **Lo scenario.** Un incidente BGP vero ha quasi sempre più di una causa: un filtro mancante da una parte e un annuncio sbagliato dall'altra. Il centro operativo di un fornitore (il NOC, *Network Operations Center*) li cerca partendo dai sintomi di chi chiama.
>
> **Perché conta.** Riparare un sintomo senza trovare la causa lascia il buco aperto: il dirottamento si ripete la prossima volta che `intruso` sbaglia.

**Compito.**

1. Trova le due cose cambiate e scrivile in `risposte.txt` con la chiave `cause:`, separate da uno spazio. Scegli fra:
   - `dirottamento`: `isp-b` accetta da un cliente una rete che non è sua;
   - `perdita`: azienda annuncia a un fornitore più della sua rete;
   - `sessione`: una sessione di `isp-b` che non si apre.
2. Riparale sul posto, senza rifare la rete. `intruso` non è tuo: non lo toccare.

Il correttore controlla le cause e che la rete sia ancora quella del kit. Poi fa annunciare a `intruso` un pezzo della rete di azienda e controlla che non arrivi a `inet`, che il traffico da `web` verso `uff` passi da `isp-a`, che `web` raggiunga la rete di `intruso` e che nessun fornitore trovi internet attraverso azienda.

**Verifica.** `sudo ../../../verifica.sh 13 3 2`

<details><summary>Indizio 1</summary>

Prova ogni servizio della documentazione: `uff` raggiunge internet? `web` raggiunge `uff`, e da dove passa? `web` raggiunge la rete di `intruso`?

</details>

<details><summary>Indizio 2</summary>

In `isp-b`, cosa accetta da ogni cliente, e cosa dovrebbe accettare? In azienda, cosa annuncia a ogni fornitore? Uno dei guasti non si vede finché tutto funziona: quale prova del problema 1 della lezione 2 lo scopre?

</details>

**Dopo.** Quale guasto avrebbe fermato la RPKI, e quale no? Se `isp-a` filtrasse i clienti come `isp-b`, quale dei tre guasti non avrebbe fatto danni? Scrivi in due righe cosa diresti a `intruso`.

---

## Diario

Domande numerate, risposte e correzioni di questa lezione.


---

← [Lezione 2](l2-lePolitiche.md) · ↑ [Modulo 13](README.md) · → [Modulo 14](../14-nftablesConntrack/README.md)
