---
tags:
  - lezione
  - reti
aliases:
  - Reti 04.1 — Indirizzi che si costruiscono da soli
---
# Reti 04.1 — Indirizzi che si costruiscono da soli

IPv6 ha indirizzi di 128 bit invece di 32, ma la differenza vera è un'altra: una macchina IPv6 si dà da sola un indirizzo appena accende la scheda, scopre i vicini senza ARP e, se c'è un router che annuncia la rete, si costruisce anche l'indirizzo globale. Qui impari a scrivere gli indirizzi, configuri un router statico, poi lasci che le macchine facciano da sole, e ripari un guasto che può stare in qualunque strato.

```sh
cd ~/formazione_sou/studio/lab/reti
sudo ./prepara.sh 04 1 && cd palestra/m04/l1
cat dati/variante.txt
```

> [!info] Le ipotesi di tutta la lezione
> - Hai fatto il modulo 03: sai costruire router, rotte e catture.
> - Nelle reti di questa lezione IPv6 è **acceso** (nei moduli precedenti il kit lo spegneva per non avere rumore nelle catture), e IPv4 non serve.
> - Un indirizzo IPv6 appena dato a un'interfaccia resta per uno o due secondi «in prova» (*tentative*): il kernel controlla che nessun altro lo usi. Il correttore aspetta qualche secondo prima di provare la rete.

## La mappa

| # | Problema | Tipo | Stato |
|---|---|---|---|
| 0 | Previsioni — l'indirizzo che nessuno ha dato | Previsioni | — |
| 1 | `risposte.txt` — scrivere gli indirizzi | Risposte | — |
| 2 | `p2.sh` — un router IPv6 statico | Costruisci | — |
| 3 | `p3.sh` — le macchine si arrangiano (SLAAC) | Costruisci | — |
| 4 | La rete IPv6 che non va (strato qualsiasi) | Guasto | — |

---

## Problema 0 — Previsioni

**Situazione.** Prima di dare indirizzi, guardi cosa fa una scheda IPv6 da sola.

> [!info] Il contesto
> **Lo scenario.** Gli indirizzi IPv4 sono finiti da anni; i grandi fornitori, il cloud e le reti mobili usano già IPv6. L'EX200 chiede di configurarlo, il CCNA di capirlo.
> - **IPv6** (*Internet Protocol version 6*, RFC 8200): 128 bit scritti come otto gruppi di quattro cifre esadecimali separati da `:`.
> - **Link-local** («locale al collegamento»): un indirizzo che comincia con `fe80::`, valido solo sul cavo a cui appartiene. Ogni scheda IPv6 se ne dà uno da sola, e i router non lo inoltrano.
> - **NDP** (*Neighbor Discovery Protocol*, RFC 4861): il protocollo che in IPv6 fa il lavoro di ARP, con messaggi ICMPv6 (*Neighbor Solicitation*, «sollecitazione del vicino», e *Neighbor Advertisement*, «annuncio del vicino») e annunci dei router.
> - **Multicast** (inglese, «trasmissione a molti»): un indirizzo che non indica una macchina ma un **gruppo**; chi fa parte del gruppo riceve. In IPv6 cominciano con `ff`; `ff02::1` è il gruppo di tutte le macchine IPv6 dello stesso collegamento. IPv6 non ha il broadcast: usa gruppi multicast.
>
> **Perché conta.** Chi cerca in IPv6 le abitudini di IPv4 (ARP, broadcast, indirizzi tutti dati a mano) non capisce perché una macchina ha tre indirizzi che nessuno ha configurato.

**Compito.** Per ogni riga scrivi **prima** cosa ti aspetti, poi lanciala.

```sh
sudo ip netns add s1; sudo ip netns add s2
sudo ip link add e1 netns s1 type veth peer name e2 netns s2
sudo ip -n s1 -6 addr
sudo ip -n s1 link set e1 up; sudo ip -n s2 link set e2 up
sleep 3; sudo ip -n s1 -6 addr
sudo ip -n s1 link show e1
sudo ip netns exec s1 ping -c2 ff02::1%e1
sudo ip -n s1 -6 neigh
sudo ip netns exec s1 sysctl net.ipv6.conf.e1.forwarding net.ipv6.conf.e1.accept_ra
sudo ip netns del s1; sudo ip netns del s2
```

**Verifica.** A mano, con Claude.

**Dopo.** Da dove viene la seconda metà dell'indirizzo `fe80::`? Chi ha risposto a `ff02::1`, e perché IPv6 non ha bisogno del broadcast? Cosa vuol dire `%e1` dopo l'indirizzo, e perché con un link-local serve sempre?

---

## Problema 1 — `risposte.txt`: scrivere gli indirizzi

**Situazione.** Gli indirizzi IPv6 si scrivono in forma abbreviata, e la stessa macchina può comparire in tre forme diverse in tre file di log. Ti servono le regole per passare dall'una all'altra, e per ricavare a mano gli indirizzi che il kernel costruisce da solo.

> [!info] Il contesto
> **Lo scenario.** Regole di firewall, record DNS e configurazioni confrontano indirizzi come testo: se uno è scritto lungo e l'altro corto, un confronto a occhio sbaglia.
> - **Forma canonica** (RFC 5952): minuscole, niente zeri in testa a ogni gruppo, e la corsa più lunga di gruppi a zero (almeno due) sostituita da `::`, una sola volta; a parità, la prima.
> - **EUI-64 modificato** (*Extended Unique Identifier*): un modo di costruire gli ultimi 64 bit di un indirizzo dal MAC: si spezza il MAC a metà, si infila `ff:fe` in mezzo e si inverte un bit del primo byte (RFC 4291, appendice A).
> - **Multicast del nodo sollecitato** (*solicited-node multicast*): l'indirizzo di gruppo `ff02::1:ffXX:XXXX` a cui NDP manda le domande «chi ha questo indirizzo?»; le ultime sei cifre sono le ultime 24 bit dell'indirizzo cercato.
>
> **Perché conta.** Un `::` messo due volte rende l'indirizzo ambiguo; un bit sbagliato nell'EUI-64 dà un indirizzo che nessuno ha.

**Compito.** Con i dati di `dati/variante.txt`, aggiungi a `risposte.txt`:

| Chiave | Domanda |
|---|---|
| `abbreviato` | L'«indirizzo lungo» nella forma canonica |
| `esteso` | L'«indirizzo corto» scritto per intero: otto gruppi di quattro cifre |
| `link_local` | L'indirizzo link-local che una scheda con quel MAC si costruisce con EUI-64, in forma canonica |
| `multicast_sollecitato` | L'indirizzo multicast del nodo sollecitato per l'«indirizzo lungo», in forma canonica |

**Verifica.** `sudo ../../../verifica.sh 04 1 1`

<details><summary>Indizio 1</summary>

Nell'indirizzo corto, quanti gruppi ci sono prima e dopo `::`? Quanti ne mancano per arrivare a otto?

</details>

<details><summary>Indizio 2</summary>

Per l'EUI-64: quale bit del primo byte si inverte, e cosa voleva dire in un MAC? Scrivi il primo byte in binario prima e dopo.

</details>

**Dopo.** Controlla il link-local con la previsione del problema 0: il kernel l'ha costruito così? Perché oggi molti sistemi (anche NetworkManager su Rocky) non usano più l'EUI-64 per gli indirizzi globali? Cerca *stable privacy* in `man nm-settings`.

---

## Problema 2 — `p2.sh`: un router IPv6 statico

**Situazione.** Due reti IPv6 e un router in mezzo, tutto scritto a mano. È la stessa rete del problema 3 del modulo 03, in IPv6.

> [!info] Il contesto
> **Lo scenario.** I server hanno quasi sempre indirizzi statici, anche in IPv6: un indirizzo che cambia da solo non va bene in un record DNS.
> - **Prefisso `/64`**: in IPv6 una rete locale è quasi sempre una `/64`: 64 bit di rete e 64 bit per le macchine. `2001:db8::/32` è il blocco riservato alla documentazione (RFC 3849).
> - **Inoltro IPv6**: in Linux è un'impostazione separata da quella di IPv4.
>
> **Perché conta.** Un router con l'inoltro IPv4 acceso e quello IPv6 spento fa funzionare metà della rete, e la metà rotta passa inosservata finché un client non preferisce IPv6.

**Compito.** `p2.sh` costruisce da zero questa rete (il gruppo `G` è in `dati/variante.txt`):

```text
  LAN 1 2001:db8:G:1::/64                 LAN 2 2001:db8:G:2::/64
 +-----------+        +----------------+        +-----------+
 | h1        |        | rt             |        | h2        |
 | eth0 ::10 +--------+ lan1 ::1       |        |           |
 +-----------+        |       lan2 ::1 +--------+ eth0 ::10 |
                      +----------------+        +-----------+
```

- Namespace `h1`, `rt`, `h2`; indirizzi IPv6 statici del disegno (`::10` vuol dire `2001:db8:G:1::10`), nessun indirizzo IPv4.
- Il correttore controlla gli indirizzi, il link-local di `h1`, che `h1` e `h2` si raggiungano e che la strada passi da `rt`.

**Verifica.** `sudo ../../../verifica.sh 04 1 2`

<details><summary>Indizio 1</summary>

Le parole di `ip` sono le stesse di IPv4: cosa cambia? Come chiedi a `ip` di mostrarti solo IPv6? `man ip`, cerca la scelta della famiglia di indirizzi.

</details>

<details><summary>Indizio 2</summary>

Il router c'è, gli indirizzi pure, ma il ping non passa? Nel problema 0 hai letto due impostazioni IPv6 del kernel: qual è quella che fa di una macchina un router?

</details>

**Dopo.** Come gateway di `h1` puoi usare l'indirizzo link-local di `rt` invece di quello globale? Prova. Perché i router annunciano proprio il link-local? Cosa stampa `ip -6 neigh` su `rt` dopo i ping?

---

## Problema 3 — `p3.sh`: le macchine si arrangiano (SLAAC)

**Situazione.** Nella LAN 1 arriveranno decine di portatili: nessuno vuole scrivere gli indirizzi a mano. Il router deve **annunciare** la rete e le macchine costruirsi l'indirizzo da sole.

> [!info] Il contesto
> **Lo scenario.** È ciò che succede su ogni rete Wi-Fi IPv6 e in molte reti cloud.
> - **RA** (*Router Advertisement*, «annuncio del router»): un messaggio ICMPv6 che il router manda periodicamente (e su richiesta) con il prefisso della rete e se stesso come gateway.
> - **SLAAC** (*StateLess Address AutoConfiguration*, RFC 4862, «autoconfigurazione senza stato»): la macchina prende il prefisso dall'annuncio e ci aggiunge un identificativo suo. «Senza stato» perché nessun server tiene un elenco di chi ha cosa (a differenza del DHCP, modulo 06).
> - **`dnsmasq`** (da *DNS* e *masquerade*: nacque come piccolo DNS per le reti di casa dietro un router che fa *masquerade*, il NAT che vedrai nel modulo 07): un server leggero che fa DNS, DHCP e annunci dei router. Qui ti serve solo per gli annunci. Pagina `dnsmasq(8)`.
> - **Demone** (*daemon*, dal greco *daimon*, lo spirito che lavora senza farsi vedere; il nome lo scelsero negli anni Sessanta i programmatori del MIT): un programma che lavora in sottofondo, staccato dal terminale. `dnsmasq`, appena parte, diventa da solo un demone: il comando che lo lancia torna subito.
>
> **Perché conta.** Una macchina che non riceve gli annunci resta con il solo link-local: vede i vicini ma non esce dalla sua rete, e nessun messaggio d'errore lo dice.

**Compito.** `p3.sh` costruisce da zero la rete del problema 2, con queste differenze:

- `h1` **non** ha indirizzi globali scritti a mano né rotte scritte a mano;
- `rt` annuncia il prefisso `2001:db8:G:1::/64` sulla LAN 1, con `dnsmasq` lanciato nel suo namespace (in sottofondo: lo script deve finire);
- `h2` resta statico come nel problema 2.

Il correttore aspetta qualche secondo, poi controlla che `h1` abbia un indirizzo nel prefisso costruito da sé, una rotta di default imparata dagli annunci, che `h1` e `h2` si raggiungano e che la strada passi da `rt`.

**Verifica.** `sudo ../../../verifica.sh 04 1 3`

<details><summary>Indizio 1</summary>

Perché `h1` possa costruirsi un indirizzo deve sapere la rete. Chi gliela dice, e con quale messaggio? Lancia una cattura sulla LAN 1 prima di accendere `dnsmasq`: passa qualcosa?

</details>

<details><summary>Indizio 2</summary>

`man dnsmasq`: cerca *Router Advertisement* e il modo di dare un intervallo «solo annuncio», cioè senza DHCP. Poi chiediti: `dnsmasq` di suo fa anche il DNS e ascolta su tutte le interfacce; vuoi che lo faccia, dentro `rt`?

</details>

<details><summary>Indizio 3</summary>

Gli annunci passano ma `h1` non si costruisce niente? Quale impostazione di `h1`, vista nel problema 0, dice al kernel di accettarli?

</details>

**Dopo.** Cattura un RA e leggilo con `tcpdump -v`: cosa contiene, oltre al prefisso? Ogni quanto lo manda `rt`? Cosa succede a `h1` se fermi `dnsmasq` e aspetti?

---

## Problema 4 — La rete IPv6 che non va

**Situazione.** Accendi la rete del guasto con il comando di `dati/variante.txt`: è la rete del problema 3, fatta dal kit. `h1` non raggiunge più `h2`. Qualcuno ha cambiato **una sola cosa**, e questa volta può stare in qualunque strato.

> [!info] Il contesto
> **Lo scenario.** Le reti a doppia pila (IPv4 e IPv6 insieme) hanno guasti che si vedono solo in IPv6: chi controlla solo con `ping` IPv4 non li trova mai.
> - **Strato qualsiasi**: il guasto può essere nel collegamento (un'interfaccia spenta), nella rete (indirizzi, prefissi, inoltro) o nella configurazione di IPv6 stessa (IPv6 spento su un'interfaccia).
>
> **Perché conta.** Si procede per strati dal basso: un'interfaccia spenta fa sembrare sbagliate anche le rotte.

**Compito.**

1. Trova il guasto e scrivi in `risposte.txt`:
   - `namespace: NOME`;
   - `causa: X`, con `X` uno fra `collegamento` (un'interfaccia non trasmette), `disattivato` (IPv6 spento su un'interfaccia), `prefisso` (un prefisso sbagliato), `inoltro` (un router non inoltra).
2. Riparalo sul posto, senza rifare la rete.

Il correttore controlla diagnosi, che la rete sia quella accesa dal kit, che `h1` e `h2` si raggiungano e che `h2` abbia l'indirizzo giusto.

**Verifica.** `sudo ../../../verifica.sh 04 1 4`

<details><summary>Indizio 1</summary>

Comincia dal basso: le interfacce sono tutte accese, da tutte e due le parti di ogni cavo? Poi: ognuno ha gli indirizzi che si aspetta?

</details>

<details><summary>Indizio 2</summary>

`h1` raggiunge il link-local di `rt`? E l'indirizzo globale di `rt` sulla LAN 2? `rt` raggiunge `h2`? Ogni risposta divide in due il campo del guasto.

</details>

**Dopo.** Per ogni causa possibile, quale sarebbe stato il primo sintomo visibile? Prova un altro seme e un'altra causa.

---

## Diario

Domande numerate, risposte e correzioni di questa lezione.


---

↑ [Modulo 04](README.md) · → [Modulo 05](../05-tcpUdp/README.md)
