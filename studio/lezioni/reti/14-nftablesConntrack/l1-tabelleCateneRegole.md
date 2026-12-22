---
tags:
  - lezione
  - reti
aliases:
  - Reti 14.1 — Tabelle, catene, regole
---
# Reti 14.1 — Tabelle, catene, regole

Nel modulo 07 hai scritto con nftables le regole del NAT, e nel modulo 08 hai usato firewalld, che le regole le scrive per te. Qui le scrivi a mano per filtrare: guardi come il kernel legge una catena di regole, costruisci il firewall di un server e ripari quello che ha scritto un collega.

```sh
cd ~/formazione_sou/studio/lab/reti
sudo ./prepara.sh 14 1 && cd palestra/m14/l1
cat dati/variante.txt
```

> [!info] Le ipotesi di tutta la lezione
> - Hai fatto il modulo 07, con il viaggio di un pacchetto attraverso i ganci di netfilter, e il modulo 08.
> - Le macchine sono namespace della VM «reti», con IPv6 spento. Le regole di ogni namespace sono solo sue: quelle di `srv` non toccano quelle della VM.
> - I servizi di `srv` (ssh sulla porta 22, il web sulla 80, il database sulla porta della variante) li accende il correttore: sono piccoli programmi che rispondono con il loro nome.
> - Le pagine sono `nft(8)`, alle sezioni sulle tabelle, sulle catene, sulle regole e sulle istruzioni (*statements*), e il wiki di nftables (wiki.nftables.org).

## La mappa

| # | Problema | Tipo | Stato |
|---|---|---|---|
| 0 | Previsioni — come si legge una catena | Previsioni | — |
| 1 | `p1.sh` — il firewall di un server | Costruisci | — |
| 2 | Il firewall del collega (due guasti) | Guasto | — |

---

## Problema 0 — Previsioni

**Situazione.** Un namespace vuoto, una tabella, una catena sul gancio `input` e due regole che dicono il contrario l'una dell'altra. Guardi chi vince e cosa contano i contatori.

> [!info] Il contesto
> **Lo scenario.** Le regole di un firewall si leggono dall'alto in basso, e l'ordine conta quanto il contenuto. La maggior parte dei firewall «che non funzionano» ha la regola giusta, ma nel posto sbagliato.
> - **nftables** (da *netfilter tables*, «le tabelle di netfilter»): il sistema con cui si scrivono le regole di netfilter nel kernel, al posto del vecchio `iptables`. Il comando è `nft`.
> - **Tabella** (*table*): un contenitore di catene, con una **famiglia** che dice quali pacchetti vede: `ip` (IPv4), `ip6` (IPv6), `inet` (tutti e due), più `arp`, `bridge` e `netdev` per casi particolari.
> - **Catena base** (*base chain*): una catena attaccata a un gancio (*hook*) di netfilter, con un **tipo** (`filter`, `nat`, `route`), una **priorità** (lezione 3) e una **politica** (*policy*): cosa succede al pacchetto se nessuna regola decide. Una catena senza gancio, invece, la raggiunge solo una regola che ci salta dentro (`jump`).
> - **Regola** (*rule*): delle condizioni (per esempio `tcp dport 22`, «porta TCP di destinazione 22») e delle istruzioni. Le istruzioni che decidono si chiamano **verdetti** (*verdict*): `accept` (lascia passare), `drop` (scarta in silenzio), `reject` (scarta e avvisa il mittente). `counter` invece non decide niente: conta i pacchetti e i byte che arrivano fin lì.
> - **Maniglia** (*handle*): il numero con cui nftables identifica ogni regola, per poterla cancellare o inserire una regola accanto.
>
> **Perché conta.** Il primo verdetto che decide chiude la catena per quel pacchetto: le regole che vengono dopo, per lui, non esistono.

**Compito.** Per ogni riga scrivi **prima** cosa ti aspetti, poi lanciala.

```sh
sudo ip netns add f; sudo ip -n f link set lo up
sudo ip netns exec f nft add table inet prova
sudo ip netns exec f nft add chain inet prova entrata '{ type filter hook input priority 0; policy accept; }'
sudo ip netns exec f nft add rule inet prova entrata icmp type echo-request counter drop
sudo ip netns exec f nft add rule inet prova entrata icmp type echo-request counter accept
sudo ip netns exec f ping -c2 -W1 127.0.0.1                 # passa?
sudo ip netns exec f nft list ruleset                        # cosa dicono i due contatori?
sudo ip netns exec f nft -a list chain inet prova entrata    # cosa sono i numeri «handle»?
sudo ip netns exec f nft insert rule inet prova entrata icmp type echo-request counter accept
sudo ip netns exec f ping -c2 -W1 127.0.0.1                 # e adesso?
sudo ip netns exec f nft chain inet prova entrata '{ policy drop; }'
sudo ip netns exec f nft flush chain inet prova entrata
sudo ip netns exec f ping -c1 -W1 127.0.0.1                 # catena vuota, politica drop: e adesso?
sudo ip netns del f
```

**Verifica.** A mano, con Claude.

**Dopo.** Perché un ping a `127.0.0.1` passa dal gancio `input`, se non esce nemmeno dal namespace? Che differenza c'è fra `add` e `insert`, e dove finisce la regola nuova in tutti e due i casi? Con la catena vuota e la politica drop, cosa vede chi fa il ping, e cosa vedrebbe con `reject`?

---

## Problema 1 — `p1.sh`: il firewall di un server

**Situazione.** `srv` ha tre servizi: il web, per tutti; ssh, per chi lo amministra; il database, che serve solo a programmi che girano su `srv` stesso. Oggi sono aperti a chiunque.

```text
 +--------+  uff, 10.X.1.0/24
 | admin  |-----------------+
 +--------+                 |
                         +--+--+     srv, 10.X.2.0/24     +-----+
                         |  r  |--------------------------| srv |
                         +--+--+                          +-----+
 +--------+                 |                          ssh 22, web 80,
 | utente |-----------------+                          database (variante)
 +--------+  ospiti, 10.X.3.0/24
```

> [!info] Il contesto
> **Lo scenario.** Ogni server esposto, anche solo nella rete interna, ha il suo firewall: è la seconda difesa quando la prima, quella del router, lascia passare troppo. Il database aperto a tutta la rete è uno degli errori più comuni nei rapporti dei test di sicurezza.
> - **Lista bianca** (*allow list*): si scartano tutti i pacchetti tranne quelli che hai deciso di lasciar passare. È il contrario di una lista nera, che scarta solo ciò che conosci come pericoloso.
> - **Scartare in silenzio** (*drop*) o **rifiutare** (*reject*): con drop chi prova una porta non riceve niente e aspetta; con reject riceve subito un rifiuto. Il silenzio rallenta chi esplora la rete alla ricerca di porte aperte.
>
> **Perché conta.** In un firewall a lista bianca dimenticare un servizio lo spegne, e te ne accorgi subito; dimenticare un divieto, in una lista nera, lascia aperta una porta, e te ne accorgi quando è tardi.

**Compito.** `p1.sh` costruisce da zero la rete del disegno, con il prefisso `10.X` della variante. `admin` ha `10.X.1.10` su `eth0`, `utente` ha `10.X.3.10`, `srv` ha `10.X.2.10`, e il router `r` ha `.1` su ogni rete, con interfacce `uff`, `ospiti` e `srv`. Su `srv` il firewall:

- lascia arrivare il web (porta 80) da tutti, e il ping da tutti;
- lascia arrivare ssh (porta 22) solo dalla rete di `admin`;
- lascia raggiungere il database solo da `srv` stesso;
- scarta in silenzio tutto il resto.

Il correttore lancia `p1.sh` e accende i servizi su `srv`. Poi prova ogni servizio da `admin`, da `utente` e da `srv` stesso, prova una porta chiusa e controlla che le catene sul gancio `input` di `srv` abbiano la politica drop.

**Verifica.** `sudo ../../../verifica.sh 14 1 1`

<details><summary>Indizio 1</summary>

Comincia dalla rete senza firewall: da `admin` e da `utente`, quali servizi rispondono? Poi la catena con la politica drop e nessuna regola: cosa smette di funzionare, anche su `srv` stesso?

</details>

<details><summary>Indizio 2</summary>

Il database chiamato da `srv` stesso arriva da quale interfaccia? Con quale condizione di `nft` si riconosce un pacchetto che arriva da lì? Cerca fra le espressioni *meta* in `man nft`.

</details>

**Dopo.** Prova da `utente` la porta 22 con `ncat` e conta quanto tempo aspetta. Cambia drop in reject: cosa vede adesso, e cosa passa sul filo? Perché nel tuo firewall i pacchetti di risposta di `srv` escono, se non hai scritto niente per loro? E se `srv` dovesse scaricare un aggiornamento da internet, la risposta tornerebbe indietro? È la lezione 2.

---

## Problema 2 — Il firewall del collega

**Situazione.** Accendi la rete del guasto con il comando di `dati/variante.txt`: è la rete del problema 1, con il firewall che un collega ha scritto per `srv`, nella tabella `inet filtro`. Dovrebbe fare esattamente quello che chiedeva il problema 1, ma gli utenti segnalano problemi, e una verifica di sicurezza ne ha trovati altri. Ci sono **due** errori.

> [!info] Il contesto
> **Lo scenario.** Un firewall scritto in fretta passa sempre la prova «il web funziona». Gli errori si vedono solo provando tutto: quello che deve passare e quello che non deve, da ogni rete.
> - **I contatori come strumento**: una regola con `counter` ti dice quanti pacchetti sono arrivati fin lì. Una regola che non conta mai niente o è inutile, o è nascosta da una regola che viene prima.
>
> **Perché conta.** Un firewall sbagliato in un senso blocca il lavoro; sbagliato nell'altro, apre la porta a chi non deve entrare. I due errori si cercano allo stesso modo.

**Compito.**

1. Trova i due errori e scrivili in `risposte.txt` con la chiave `cause:`, separati da uno spazio. Scegli fra:
   - `ordine`: una regola che scarta prima di quella che dovrebbe lasciar passare;
   - `politica`: la politica della catena che lascia passare;
   - `lo`: niente regola per i pacchetti di `srv` a sé stesso;
   - `porta`: una porta scritta sbagliata.
2. Riparali sul posto, nella tabella del collega, senza cancellarla e rifarla.

Il correttore controlla le cause e che la tabella sia ancora quella del collega. Poi rifà le prove del problema 1.

**Verifica.** `sudo ../../../verifica.sh 14 1 2`

<details><summary>Indizio 1</summary>

Prova ogni servizio da ogni macchina, come il correttore del problema 1: cosa passa che non dovrebbe, e cosa non passa che dovrebbe?

</details>

<details><summary>Indizio 2</summary>

Leggi le regole con le maniglie, e immagina un pacchetto per ognuna delle prove che falliscono: quale regola lo decide per prima?

</details>

**Dopo.** Quale dei quattro errori non si vede finché non provi dalla rete sbagliata? Come scriveresti una prova automatica che lo scopre ogni notte? Perché «senza cancellarla e rifarla» è importante su un server vero, mentre lo ripari?

---

## Diario

Domande numerate, risposte e correzioni di questa lezione.


---

↑ [Modulo 14](README.md) · → [Lezione 2](l2-loStatoDelleConnessioni.md)
