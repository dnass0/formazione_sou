---
tags:
  - lezione
  - reti
aliases:
  - Reti 14.3 — Chi scrive le regole
---
# Reti 14.3 — Chi scrive le regole

Sui server veri le regole di netfilter le scrivono in tanti: firewalld, Docker, Kubernetes, gli script di chi c'era prima. Ognuno ha le sue tabelle, e un pacchetto deve sopravvivere a tutte. Qui guardi cosa succede quando due tabelle lavorano sullo stesso gancio, leggi le regole che scrivono firewalld e Docker e ripari un server su cui qualcuno ha lasciato tabelle in più.

```sh
cd ~/formazione_sou/studio/lab/reti
sudo ./prepara.sh 14 3 && cd palestra/m14/l3
cat dati/variante.txt
```

> [!info] Le ipotesi di tutta la lezione
> - Hai fatto le lezioni 1 e 2 e il modulo 08 (firewalld e le sue zone).
> - La rete del problema 2 è quella della lezione 1: `admin`, `utente`, il router `r` e `srv`.
> - Nel problema 1 guardi le regole vere della VM «reti», dove firewalld è acceso, e della VM «reti-docker», dove c'è Docker. Su «reti-docker» lancia almeno un container con una porta pubblicata, per esempio `sudo docker run -d -p 8080:80 nginx`.
> - Le pagine sono `nft(8)` (la sezione sulle catene, alla voce sulla priorità), `firewalld.conf(5)` (la voce `FirewallBackend`) e la documentazione di Docker sul filtro dei pacchetti (*Packet filtering and firewalls*, su docs.docker.com).

## La mappa

| # | Problema | Tipo | Stato |
|---|---|---|---|
| 0 | Previsioni — due tabelle sullo stesso gancio | Previsioni | — |
| 1 | `risposte.txt` — le regole di firewalld e di Docker | Risposte | — |
| 2 | Le tabelle in più (due guasti) | Guasto | — |

---

## Problema 0 — Previsioni

**Situazione.** Un namespace con due tabelle, ognuna con una catena sul gancio `input`, che non sono d'accordo fra loro.

> [!info] Il contesto
> **Lo scenario.** Hai aperto una porta con firewalld e il servizio resta irraggiungibile; o Docker pubblica la porta di un container e firewalld sembra non accorgersene. Quasi sempre il motivo è un'altra tabella sullo stesso gancio.
> - **Priorità** (*priority*) di una catena base: un numero che dice in che ordine il kernel percorre le catene attaccate allo stesso gancio. Le catene con il numero più basso vengono prima. nftables dà dei nomi ad alcuni valori, per esempio `filter` per 0 e `dstnat` per -100.
> - **Tutte le catene di un gancio**: un pacchetto passa da tutte le catene base attaccate al gancio, una dopo l'altra. `accept` chiude solo la catena in cui è scritto, e il pacchetto passa alla successiva; `drop` invece lo scarta per sempre.
>
> **Perché conta.** Per sapere se un pacchetto passa non basta leggere una tabella: bisogna leggere tutte quelle che hanno una catena sul suo gancio, nell'ordine delle priorità.

**Compito.** Per ogni riga scrivi **prima** cosa ti aspetti, poi lanciala.

```sh
sudo ip netns add d; sudo ip -n d link set lo up
sudo ip netns exec d nft add table inet a
sudo ip netns exec d nft add chain inet a c '{ type filter hook input priority 0; policy accept; }'
sudo ip netns exec d nft add rule inet a c icmp type echo-request counter accept
sudo ip netns exec d nft add table inet b
sudo ip netns exec d nft add chain inet b c '{ type filter hook input priority 10; policy accept; }'
sudo ip netns exec d nft add rule inet b c icmp type echo-request counter drop
sudo ip netns exec d ping -c1 -W1 127.0.0.1           # passa? e quale contatore sale?
sudo ip netns exec d nft list ruleset
sudo ip netns exec d nft delete table inet b
sudo ip netns exec d nft add table inet b
sudo ip netns exec d nft add chain inet b c '{ type filter hook input priority -10; policy accept; }'
sudo ip netns exec d nft add rule inet b c icmp type echo-request counter accept
sudo ip netns exec d nft flush chain inet a c
sudo ip netns exec d nft chain inet a c '{ policy drop; }'
sudo ip netns exec d ping -c1 -W1 127.0.0.1           # e adesso? quale contatore sale?
sudo ip netns del d
```

**Verifica.** A mano, con Claude.

**Dopo.** Nel secondo caso il primo `accept` arriva prima di tutto: perché il ping non passa lo stesso? Come scriveresti, allora, una regola che faccia passare un pacchetto qualunque cosa dicano le altre tabelle? Si può?

---

## Problema 1 — `risposte.txt`: le regole di firewalld e di Docker

**Situazione.** Sulla VM «reti» guardi le regole che scrive firewalld; sulla VM «reti-docker» quelle che scrive Docker per un container con una porta pubblicata. Poi rispondi.

> [!info] Il contesto
> **Lo scenario.** Su un server con firewalld e Docker, chi aggiunge una regola a mano deve sapere dove metterla, o la vedrà cancellata al primo riavvio del servizio, o scavalcata dalle regole degli altri.
> - **firewalld** scrive tutte le sue regole in una sua tabella e la riscrive da capo a ogni `firewall-cmd --reload`.
> - **Docker** scrive le sue regole con `iptables` (che su Rocky 9 è un'interfaccia sopra nftables): per pubblicare una porta mette un DNAT e le regole di filtro per i container, e lascia una catena vuota apposta per le regole dell'amministratore, che non tocca mai.
>
> **Perché conta.** Chi sa dove scrivono gli altri scrive le sue regole nel posto giusto, e capisce al primo sguardo perché una porta pubblicata da Docker è raggiungibile anche se firewalld dice di no.

**Compito.** Aggiungi a `risposte.txt`:

| Chiave | Domanda |
|---|---|
| `tabella_di_firewalld` | La famiglia e il nome della tabella di firewalld, come li scrive `nft list tables` (per esempio `ip prova`) |
| `catena_docker_per_te` | Il nome della catena che Docker lascia per le regole dell'amministratore |
| `chi_vince` | Se una catena base del gancio `input` fa `accept` e un'altra dello stesso gancio fa `drop`, il pacchetto è `accept` o `drop`? |
| `chi_vede_prima` | Due catene base sullo stesso gancio, con priorità -10 e 10: quale vede il pacchetto per prima? Scrivi la sua priorità |

**Verifica.** `sudo ../../../verifica.sh 14 3 1`

<details><summary>Indizio 1</summary>

`nft list tables` sulla VM «reti», e su «reti-docker» `sudo nft list ruleset`: quali tabelle ci sono, e quali catene hanno un nome che parla di te?

</details>

**Dopo.** Il DNAT di Docker sta su quale gancio, e con quale priorità rispetto alle catene di firewalld? Perché una porta pubblicata da Docker si raggiunge anche se firewalld non l'ha aperta? Dove metteresti una regola per limitare chi può raggiungere il container?

---

## Problema 2 — Le tabelle in più

**Situazione.** Accendi la rete del guasto con il comando di `dati/variante.txt`. Su `srv` la tabella documentata è `inet sistema`, e fa esattamente quello che chiedeva il problema 1 della lezione 1: il web per tutti, ssh solo dalla rete di `admin`, il database solo da `srv`, il ping per tutti, il resto scartato. Ma qualcuno, prima di te, ha lasciato su `srv` altre regole, e due servizi non vanno.

> [!info] Il contesto
> **Lo scenario.** Uno script di avvio di qualche anno fa, una prova lasciata a metà, un programma di monitoraggio: su un server che vive da tempo le tabelle si accumulano, e nessuno se ne ricorda finché qualcosa non smette di funzionare.
>
> **Perché conta.** Una regola in un'altra tabella non si vede guardando la tabella «giusta»: bisogna guardare tutto, con `nft list ruleset`, e pensare a tutti i ganci da cui passa una connessione, compreso quello delle risposte che escono.

**Compito.**

1. Trova le due tabelle che causano i guasti e scrivi cosa fanno in `risposte.txt`, con la chiave `cause:`, separate da uno spazio. Scegli fra:
   - `vecchia`: una tabella che scarta un servizio prima della tabella documentata;
   - `muta`: una tabella che scarta tutto quello che le altre lasciano passare;
   - `uscita`: una tabella che scarta le risposte di un servizio.
2. Riparale, senza toccare la tabella documentata `inet sistema`.

Il correttore controlla le cause e che `inet sistema` sia ancora quella di prima. Poi rifà le prove del problema 1 della lezione 1.

**Verifica.** `sudo ../../../verifica.sh 14 3 2`

<details><summary>Indizio 1</summary>

Quali servizi non vanno, e da dove? Poi `nft list ruleset` su `srv`: quante tabelle ci sono, e su quali ganci?

</details>

<details><summary>Indizio 2</summary>

Per ogni servizio che non va, segui un pacchetto di andata e uno di ritorno: da quali ganci passano, e quali catene li vedono, in quale ordine?

</details>

**Dopo.** Con firewalld acceso, cosa succederebbe alle tabelle in più dopo un `firewall-cmd --reload`? E dopo un riavvio della macchina? Come si rende permanente una tabella di nftables scritta a mano su Rocky, e perché di solito è meglio lasciare tutto a firewalld?

---

## Diario

Domande numerate, risposte e correzioni di questa lezione.


---

← [Lezione 2](l2-loStatoDelleConnessioni.md) · ↑ [Modulo 14](README.md) · → [Modulo 15](../15-dnsAFondo/README.md)
