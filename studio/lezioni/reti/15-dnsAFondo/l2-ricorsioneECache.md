---
tags:
  - lezione
  - reti
aliases:
  - Reti 15.2 — Ricorsione e cache
---
# Reti 15.2 — Ricorsione e cache

Il risolutore fa il giro della lezione 1 una volta sola, poi ricorda la risposta per il tempo che il server autoritativo gli ha concesso. È per questo che il DNS regge miliardi di domande, ed è per questo che un cambio di indirizzo «non si vede» per ore. Qui guardi la cache al lavoro, costruisci il risolutore e ripari una risoluzione che non arriva in fondo.

```sh
cd ~/formazione_sou/studio/lab/reti
sudo ./prepara.sh 15 2 && cd palestra/m15/l2
cat dati/variante.txt
```

> [!info] Le ipotesi di tutta la lezione
> - Hai fatto la lezione 1: la gerarchia del kit e i suoi indirizzi sono gli stessi.
> - Il risolutore è `unbound`. Le pagine sono `unbound(8)`, `unbound.conf(5)` e `unbound-checkconf(8)`.
> - Come per named, nella lezione `unbound` gira dentro il suo namespace, come root (nella configurazione si toglie il cambio di utente e la prigione *chroot*), con il file di configurazione dato con `-c`.

## La mappa

| # | Problema | Tipo | Stato |
|---|---|---|---|
| 0 | Previsioni — la memoria del risolutore | Previsioni | — |
| 1 | `p1.sh` — il risolutore | Costruisci | — |
| 2 | La risoluzione che non arriva in fondo (due guasti) | Guasto | — |

---

## Problema 0 — Previsioni

**Situazione.** Accendi la rete delle Previsioni con il comando di `dati/variante.txt`: la gerarchia completa del kit, con `cli` che usa `ris`. Guardi cosa ricorda il risolutore, poi cambi un indirizzo sul server autoritativo. Al posto di `X` metti il numero della variante.

> [!info] Il contesto
> **Lo scenario.** «Ho cambiato l'indirizzo del sito un'ora fa e metà degli utenti va ancora su quello vecchio»: è la telefonata più comune per chi gestisce un DNS. Non è un guasto, è la cache.
> - **Cache**: la memoria del risolutore. Ogni risposta resta valida per il suo **TTL** (*Time To Live*, «tempo di vita»), scritto dal server autoritativo; il risolutore lo fa scendere secondo dopo secondo, e quando arriva a zero rifà la domanda.
> - **Cache negativa** (RFC 2308): anche «questo nome non esiste» viene ricordato, per il tempo scritto nel SOA della zona.
>
> **Perché conta.** Prima di cambiare un indirizzo importante si abbassa il TTL, e si aspetta che il vecchio TTL sia passato. Chi lo fa dopo il cambio deve solo aspettare.

**Compito.** Per ogni riga scrivi **prima** cosa ti aspetti, poi lanciala.

```sh
sudo ip netns exec cli dig www.azienda.lab                  # quale TTL? (cli usa ris)
sleep 5; sudo ip netns exec cli dig www.azienda.lab         # e adesso?
sudo ip netns exec cli dig nonce.azienda.lab                # cosa c'è in AUTHORITY, e con quale TTL?
sudo sed -i 's/^www 300 IN A .*/www 300 IN A 10.X.80.250/' /run/lab-dns/auth/azienda.zona
sudo kill -HUP $(sudo cat /run/lab-dns/auth/named.pid)      # named rilegge la zona
sudo ip netns exec cli dig @10.X.53.3 www.azienda.lab +norecurse   # cosa dice adesso auth?
sudo ip netns exec cli dig www.azienda.lab                  # e il risolutore?
```

**Verifica.** A mano, con Claude.

**Dopo.** Fra quanto tempo il risolutore darà l'indirizzo nuovo, e da cosa lo capisci? Da dove viene il TTL della risposta negativa? Se il TTL di `www` fosse di un giorno, cosa faresti prima di un trasloco del sito?

---

## Problema 1 — `p1.sh`: il risolutore

**Situazione.** La gerarchia c'è, ma `cli` non ha un risolutore: lo costruisci tu, in `ris`, con l'indirizzo `10.X.53.4`.

> [!info] Il contesto
> **Lo scenario.** Ogni rete aziendale, ogni fornitore e ogni cluster Kubernetes ha i suoi risolutori. Un risolutore aperto a tutta internet (*open resolver*) viene usato per amplificare gli attacchi: per questo si decide sempre chi può usarlo.
> - **Controllo di accesso** (`access-control` in unbound): l'elenco delle reti a cui il risolutore risponde; agli altri risponde «rifiutato» (REFUSED), o niente.
>
> **Perché conta.** Un risolutore senza suggerimenti giusti non trova niente; uno senza controllo di accesso risponde a chiunque.

**Compito.** `p1.sh` comincia con `bash dati/gerarchia.sh`, che costruisce la gerarchia del kit (con `auth` e la zona di `azienda.lab.`) e lascia `ris` vuoto ma già collegato, con l'indirizzo `10.X.53.4`. Poi accende in `ris` un `unbound` che:

- ascolta su `10.X.53.4`, solo IPv4;
- conosce la radice finta del kit (`ns.radice.`, `10.X.53.1`) e nessun'altra;
- risponde solo a `cli` (`10.X.53.10`) e rifiuta gli altri.

Il correttore chiede da `cli` alcuni nomi della zona e controlla le risposte e i flag. Poi chiede da `radice`, che deve essere rifiutato, e infine controlla che la seconda domanda per lo stesso nome non arrivi più ad `auth`.

**Verifica.** `sudo ../../../verifica.sh 15 2 1`

<details><summary>Indizio 1</summary>

All'avvio un risolutore sa solo dove sta la radice. Dove lo legge, e in che formato? Cerca *root-hints* in `man unbound.conf`.

</details>

<details><summary>Indizio 2</summary>

unbound non parte, o non risponde? Cosa dice `unbound-checkconf`? E se lo lanci in primo piano, con più messaggi?

</details>

**Dopo.** Quante domande ha fatto il tuo risolutore per la prima risposta, e quante per la seconda? Cosa succede alla cache se riavvii unbound? Perché un risolutore aperto è pericoloso anche se non contiene niente di segreto?

---

## Problema 2 — La risoluzione che non arriva in fondo

**Situazione.** Accendi la rete del guasto con il comando di `dati/variante.txt`: la gerarchia completa del kit, con il risolutore. Da `cli` i nomi di `azienda.lab.` non si risolvono più. Rispetto alla documentazione (la gerarchia della lezione 1, il risolutore del problema 1 che risponde a tutta la rete `10.X.53.0/24`) sono cambiate **due** cose.

> [!info] Il contesto
> **Lo scenario.** Un guasto del DNS si vede quasi sempre allo stesso modo, una risposta SERVFAIL o niente del tutto, ma può stare a ogni livello: nel risolutore, nella radice, nella delega, nel server autoritativo.
> - **Delega zoppa** (*lame delegation*): la zona di sopra delega a un server che per quella zona non è autoritativo, perché non la conosce o non c'è più.
>
> **Perché conta.** Il messaggio di errore è lo stesso per tutte le cause: per trovarle bisogna rifare il giro del risolutore a mano, con `dig` e `+norecurse`, un livello alla volta.

**Compito.**

1. Trova le due cose cambiate e scrivile in `risposte.txt` con la chiave `cause:`, separate da uno spazio. Scegli fra:
   - `accesso`: il risolutore non risponde a tutti quelli a cui dovrebbe;
   - `suggerimenti`: il risolutore non trova la radice;
   - `colla`: la colla della delega di `azienda.lab.` è sbagliata;
   - `zoppo`: `azienda.lab.` è delegata a un server che non è autoritativo.
2. Riparale sul posto, senza rifare la rete. I file dei server sono nelle cartelle `/run/lab-dns/NOME/`.

Il correttore controlla le cause e che la rete sia ancora quella del kit. Poi controlla la delega di `azienda.lab.` nella zona `lab.` (server e colla) e che `cli` risolva i nomi della zona attraverso il risolutore.

**Verifica.** `sudo ../../../verifica.sh 15 2 2`

<details><summary>Indizio 1</summary>

Cosa risponde il risolutore a `cli`, e con quale esito? Poi rifai il giro della lezione 1 a mano, livello per livello, con `+norecurse`: dove si rompe?

</details>

<details><summary>Indizio 2</summary>

Quando il giro a mano funziona e il risolutore no, il guasto è nel risolutore: cosa c'è nella sua configurazione e nei suoi suggerimenti?

</details>

**Dopo.** Dopo la riparazione, il risolutore dà subito la risposta giusta, o ricorda ancora l'errore? Per quanto? Quale dei quattro guasti si vede anche da internet, e quale solo da dentro la rete?

---

## Diario

Domande numerate, risposte e correzioni di questa lezione.


---

← [Lezione 1](l1-laGerarchia.md) · ↑ [Modulo 15](README.md) · → [Lezione 3](l3-dnssec.md)
