---
tags:
  - lezione
  - reti
aliases:
  - Reti 07.2 — Le traduzioni
---
# Reti 07.2 — Le traduzioni

Le reti private (`10.0.0.0/8`, `192.168.0.0/16`...) non esistono su internet: nessun router di internet sa dove stanno. Eppure da casa navighi. Al confine c'è un router che **traduce** gli indirizzi: il NAT. Qui lo vedi al lavoro, lo costruisci per uscire e per entrare, e ripari una rete in cui nomi e traduzioni si mescolano.

```sh
cd ~/formazione_sou/studio/lab/reti
sudo ./prepara.sh 07 2 && cd palestra/m07/l2
cat dati/variante.txt
```

> [!info] Le ipotesi di tutta la lezione
> - Hai fatto la lezione 1 e il modulo 05.
> - «Internet» qui è la rete `203.0.113.0/24`, un blocco riservato alla documentazione (RFC 5737), con la macchina `esterno`. **`esterno` non ha mai rotte verso le reti private**, come un server vero su internet.
> - Le regole si scrivono con `nft` (pacchetto `nftables`, pagina `nft(8)`), lo strumento che sta sotto firewalld. Qui basta la parte NAT; il resto è il modulo 14.

> [!info] Il viaggio di un pacchetto in un router Linux
> Il kernel fa passare ogni pacchetto da alcuni punti fissi, i **ganci** (*hook*). In ogni gancio possono essere appese delle regole.
>
> ```text
>   entra da un'interfaccia
>        |
>   [prerouting] --> decisione di instradamento --> [forward] --> [postrouting] --> esce
>                         |                                             ^
>                         v                                             |
>                     [input] --> processo locale --> [output] ---------+
> ```
>
> - **netfilter** (*net*, rete, e *filter*, filtro): la parte del kernel che offre i ganci. **nftables** (*netfilter tables*) è il modo di oggi per scriverci regole, con il comando `nft`.
> - **Tabella** (*table*): un contenitore di catene, con un nome e una famiglia (`ip` per IPv4, `ip6`, `inet` per tutte e due).
> - **Catena** (*chain*): un elenco di regole, in ordine. Una catena **base** è legata a un gancio, ha un **tipo** (`filter` per filtrare, `nat` per tradurre) e una **priorità** (un numero: in uno stesso gancio, le catene con il numero più basso passano prima).
> - **Regola** (*rule*): una condizione sul pacchetto (per esempio l'interfaccia d'uscita) e un'azione da fare se è vera.
> - La **decisione di instradamento** è il momento in cui il kernel guarda la tabella delle rotte e sceglie l'interfaccia d'uscita (modulo 03): prima di lì l'uscita non si conosce ancora, dopo sì.

## La mappa

| # | Problema | Tipo | Stato |
|---|---|---|---|
| 1 | `previsione-*.txt` — l'indirizzo che cambia al confine | Previsione del filo | — |
| 2 | `p2.sh` — tutta la LAN esce con un solo indirizzo | Costruisci | — |
| 3 | `p3.sh` — entrare da fuori su una porta | Costruisci | — |
| 4 | Il sito che non si apre (strato qualsiasi) | Guasto | — |

---

## Problema 1 — L'indirizzo che cambia al confine

**Situazione.** Il kit costruisce `pc` – `nat` – `esterno`, con `nat` che fa *masquerade* verso fuori. `pc` manda un ping a `esterno`. Prima di guardare, scrivi cosa passa sul cavo interno e cosa su quello esterno.

> [!info] Il contesto
> **Lo scenario.** È ciò che fa ogni router di casa, ogni NAT gateway del cloud e Docker per i container.
> - **NAT** (*Network Address Translation*, RFC 3022): il router riscrive gli indirizzi (e le porte) dei pacchetti che lo attraversano, e si ricorda la traduzione per riscrivere al contrario le risposte.
> - **SNAT** e **masquerade** («mascheramento»): si riscrive l'indirizzo **sorgente** con quello del router; *masquerade* usa l'indirizzo che l'interfaccia d'uscita ha in quel momento.
> - **conntrack** (*connection tracking*): la tabella del kernel che ricorda le traduzioni. Si vede con `conntrack -L`.
>
> **Perché conta.** Dietro un NAT il server vede un solo indirizzo per cento client: log, limiti e regole lato server devono saperlo.

**Compito.** Scrivi due file, una riga per pacchetto ICMP, con lo stesso formato del modulo 03 (`TIPO DA A ttl=N`, con `DA` e `A` i namespace che possiedono gli indirizzi scritti nel pacchetto):

- `previsione-dentro.txt`: il cavo fra `pc` e `nat`;
- `previsione-fuori.txt`: il cavo fra `nat` ed `esterno`.

**Verifica.** `sudo ../../../verifica.sh 07 2 1`

<details><summary>Indizio 1</summary>

Sul cavo esterno, che indirizzo sorgente ha la richiesta? A chi risponde `esterno`, e perché non potrebbe rispondere a `pc` direttamente?

</details>

**Dopo.** Lancia `conntrack -L` in `nat` subito dopo un ping: cosa c'è scritto? Con ICMP non ci sono porte: cosa usa `nat` per distinguere due `pc` che fanno ping allo stesso server?

---

## Problema 2 — `p2.sh`: tutta la LAN esce con un solo indirizzo

**Situazione.** Un ufficio con due computer e un solo indirizzo pubblico. Devono uscire tutti e due, e da fuori nessuno deve poter entrare.

> [!info] Il contesto
> **Lo scenario.** La rete di casa, il NAT gateway di un VPC, la rete `bridge` di Docker: tutti fanno questo.
> - **Uscita** (*egress*) e **entrata** (*ingress*): il traffico che esce dalla rete e quello che arriva da fuori.
>
> **Perché conta.** Senza NAT le richieste escono ma le risposte non tornano (internet non sa dove sono i `10.x`), e il sintomo è identico a un firewall.

**Compito.** `p2.sh` costruisce da zero (valori in `dati/variante.txt`):

```text
     LAN 10.V.1.0/24                                    «internet» 203.0.113.0/24
 +-----------+
 | pc1 .11   +--+
 +-----------+  |   +----+     +---------------------------+     +--------------+
                +---+ sw +-----+ dentro .1 nat  fuori .1   +-----+ eth0 .E      |
 +-----------+  |   +----+     |      (masquerade)         |     | esterno      |
 | pc2 .12   +--+              +---------------------------+     +--------------+
 +-----------+                        203.0.113.1
```

- Lo switch `sw` (un ponte) unisce `pc1`, `pc2` e `nat`; `pc1` e `pc2` hanno `nat` come gateway.
- `nat` inoltra e traduce verso `fuori` con *masquerade*, scritto con `nft`.
- `esterno` ha solo l'indirizzo `203.0.113.E/24` della variante, **nessuna rotta** verso la LAN.
- Il correttore controlla che `pc1` e `pc2` raggiungano `esterno`, che `esterno` li veda come `203.0.113.1` (con un servizio che glielo dice), e che `esterno` non raggiunga la LAN.

**Verifica.** `sudo ../../../verifica.sh 07 2 2`

<details><summary>Indizio 1</summary>

La regola deve dire «se il pacchetto esce da `fuori`, cambiagli la sorgente». In quale punto del viaggio (riquadro qui sopra) l'interfaccia d'uscita è già decisa?

</details>

<details><summary>Indizio 2</summary>

`man nft`: le sezioni su tabelle (*TABLES*), catene (*CHAINS*) e regole (*RULES*) dicono come crearle; poi cerca la parola *masquerade*. Scrivi un comando alla volta e dopo ognuno guarda il risultato con l'elenco di tutte le regole.

</details>

<details><summary>Indizio 3</summary>

Il ping esce ma non torna? Cattura su `fuori`: che sorgente ha la richiesta? Se è ancora `10.V.1.x`, la regola non scatta: su quale interfaccia l'hai legata?

</details>

**Dopo.** Cosa succederebbe se due `pc` usassero la stessa porta sorgente verso lo stesso server? Guarda `conntrack -L` durante due connessioni. Perché il NAT non è un firewall, anche se «da fuori non si entra»?

---

## Problema 3 — `p3.sh`: entrare da fuori su una porta

**Situazione.** Il server `web` della LAN deve essere raggiungibile da internet, ma l'unico indirizzo pubblico è quello di `nat`. Chi si collega a `203.0.113.1` sulla porta della variante deve arrivare alla porta 80 di `web`, e `web` deve vedere il vero indirizzo di chi si collega.

> [!info] Il contesto
> **Lo scenario.** L'«apertura delle porte» del router di casa, le porte pubblicate di Docker (`-p 8080:80`), i bilanciatori più semplici.
> - **DNAT** (*Destination NAT*) o inoltro di porta (*port forwarding*): si riscrive l'indirizzo (e la porta) di **destinazione** dei pacchetti in arrivo.
>
> **Perché conta.** Un DNAT senza la strada del ritorno fa arrivare le richieste e perdere le risposte; uno messo sulla porta sbagliata espone un servizio che doveva restare chiuso.

**Compito.** `p3.sh` costruisce da zero:

```text
     LAN 10.V.1.0/24                                    «internet» 203.0.113.0/24
 +-------------+     +----------------------------+     +--------------+
 | web         |     | nat                        |     | esterno      |
 | eth0 .80    +-----+ dentro .1        fuori .1  +-----+ eth0 .E      |
 +-------------+     |  203.0.113.1:PF  -->  web:80|     +--------------+
                     +----------------------------+
```

- Namespace `web`, `nat`, `esterno`; `web` ha `nat` come gateway; `esterno` nessuna rotta verso la LAN.
- `nat` inoltra le connessioni TCP per `203.0.113.1` sulla porta `PF` della variante alla porta 80 di `web`, senza cambiare l'indirizzo sorgente. La porta 80 di `nat` non porta a `web`.
- Il servizio su `web` lo accende il correttore: tu costruisci rete e regole.

**Verifica.** `sudo ../../../verifica.sh 07 2 3`

<details><summary>Indizio 1</summary>

Questa volta la traduzione riguarda la destinazione. Se il kernel decidesse la strada guardando ancora `203.0.113.1`, dove manderebbe il pacchetto? Quindi la traduzione va fatta prima o dopo la decisione di instradamento? Poi `man nft`, cerca l'azione per la destinazione.

</details>

**Dopo.** Cattura su `dentro` durante una connessione: quali indirizzi e porte vedi? E su `fuori`? Perché `web` vede l'indirizzo vero di `esterno`, e quando questo è un problema (pensa a `web` che risponde senza passare da `nat`)?

---

## Problema 4 — Il sito che non si apre

**Situazione.** Accendi la rete del guasto con il comando di `dati/variante.txt`: `pc` dietro `nat`, e su «internet» `esterno` (con un servizio sulla porta 80) e un server DNS `dns` (`203.0.113.53`) che conosce `sito.esempio`. Da `pc`, `ncat sito.esempio 80` non risponde. È cambiata **una sola cosa**.

> [!info] Il contesto
> **Lo scenario.** «Non riesco ad aprire il sito»: può essere il nome, la traduzione, l'inoltro, il servizio. La prima prova separa i nomi dal resto.
>
> **Perché conta.** Si perde un'ora sul firewall quando il nome punta all'indirizzo sbagliato, o il contrario.

**Compito.**

1. Scrivi in `risposte.txt`:
   - `namespace: NOME`;
   - `causa: X`, con `X` uno fra `risolutore` (si chiede al server sbagliato), `record` (il server dà l'indirizzo sbagliato), `nat` (manca la traduzione), `inoltro` (un router non inoltra).
2. Riparalo sul posto, senza rifare la rete. Se rilanci `dnsmasq`, guarda come era stato lanciato e correggi solo ciò che serve.

Il correttore controlla diagnosi, che la rete sia quella del kit, che da `pc` `sito.esempio` si risolva nell'indirizzo di `esterno` e che il servizio risponda.

**Verifica.** `sudo ../../../verifica.sh 07 2 4`

<details><summary>Indizio 1</summary>

Prima domanda: il nome. Cosa dice `getent hosts sito.esempio` in `pc`? E cosa dice il server, chiesto direttamente con `dig`? Poi l'indirizzo, senza nome: `pc` raggiunge `esterno`?

</details>

**Dopo.** Per ogni causa possibile, quale delle due prove (nome o indirizzo) avrebbe fallito? Quale guasto poteva colpire una sola macchina della LAN e non le altre?

---

## Diario

Domande numerate, risposte e correzioni di questa lezione.


---

← [Lezione 1](l1-iNomi.md) · ↑ [Modulo 07](README.md) · → [Modulo 08](../08-serviziEx200/README.md)
