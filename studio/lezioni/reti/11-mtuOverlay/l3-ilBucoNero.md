---
tags:
  - lezione
  - reti
aliases:
  - Reti 11.3 — Il buco nero
---
# Reti 11.3 — Il buco nero

Nella lezione 1 hai riparato un buco nero togliendo il filtro che scartava gli ICMP. Spesso però non si può, perché il filtro è di un fornitore o di un cliente. Qui impari il rimedio dei router di confine, cioè correggere l'MSS, poi ripari un buco nero dentro una rete sovrapposta, dove nessun router può avvisare, e fai il conto dell'MSS giusto per i collegamenti più comuni.

```sh
cd ~/formazione_sou/studio/lab/reti
sudo ./prepara.sh 11 3 && cd palestra/m11/l3
cat dati/variante.txt
```

> [!info] Le ipotesi di tutta la lezione
> - Hai fatto le lezioni 1 e 2 e il modulo 05 (TCP: l'apertura a tre vie e le opzioni del SYN).
> - Le regole di nftables le hai già scritte nel modulo 07. Le pagine sono `nft(8)` e, per ciò che TCP fa con l'MTU, `tcp(7)` e `ip(7)`.
> - Il servizio di download del kit, sulla porta 5000, manda 200000 byte a ogni connessione e chiude. Per scaricare a mano usi `ncat`, con `timeout` davanti, perché in un buco nero il download non finisce mai.

## La mappa

| # | Problema | Tipo | Stato |
|---|---|---|---|
| 0 | Previsioni — l'MSS e la PMTU | Previsioni | — |
| 1 | `p1.sh` — i download senza gli ICMP | Costruisci | — |
| 2 | Il buco nero nella rete sovrapposta (due guasti) | Guasto | — |
| 3 | `risposte.txt` — l'MSS giusto | Risposte | — |

---

## Problema 0 — Previsioni

**Situazione.** Accendi la rete delle Previsioni con il comando di `dati/variante.txt`: `client` – `r1` – `r2` – `server`, con il transito a MTU 1000 e il servizio di download sul server. Guardi cosa si dicono client e server sulla dimensione dei segmenti, e cosa impara il server quando un router lo avvisa. Nelle righe qui sotto, al posto di `X` metti il numero della variante.

> [!info] Il contesto
> **Lo scenario.** Un sito che non si apre solo da certe reti, una VPN in cui SSH funziona ma la copia dei file si ferma: dietro c'è quasi sempre un ICMP che non arriva. Chi gestisce un router di confine non aspetta che il resto del mondo ripari i suoi firewall, e corregge i pacchetti che vede passare.
> - **MSS** (*Maximum Segment Size*, «dimensione massima del segmento»): il numero più grande di byte di dati che un lato di una connessione TCP accetta in un segmento. Ogni lato lo annuncia nel suo SYN, come opzione di TCP (modulo 05), e lo ricava dall'MTU della sua interfaccia. L'altro lato non gli manderà mai segmenti più grandi.
> - **La PMTU nella cache delle rotte**: quando riceve un ICMP «frammentazione necessaria», Linux scrive l'MTU ricevuta in una voce temporanea della cache delle rotte. `ip route get` mostra quella voce con la sua scadenza.
> - **Le righe qui sotto**: il filtro di `tcpdump` tiene solo i segmenti con il flag SYN. In `ncat ... </dev/null` lo standard input viene da `/dev/null`, quindi `ncat` non ha niente da mandare e riceve soltanto; `wc -c` conta i byte ricevuti.
>
> **Perché conta.** L'MSS lo annunciano i due capi, che non sanno niente dei collegamenti in mezzo. Se uno di quei collegamenti è più stretto, solo PMTUD può salvare la connessione.

**Compito.** Per ogni riga scrivi **prima** cosa ti aspetti, poi lanciala.

```sh
sudo ip netns exec r1 timeout 5 tcpdump -nn -i lan1 'tcp[tcpflags] & tcp-syn != 0' &
sleep 1; sudo ip netns exec client ncat 10.X.2.10 5000 </dev/null | wc -c   # quanti byte? quale mss nei due SYN?
sudo ip netns exec server ip route get 10.X.1.10       # c'è un'MTU? da dove viene?
sudo ip netns exec r2 nft add table inet prova
sudo ip netns exec r2 nft add chain inet prova uscita '{ type filter hook output priority 0; }'
sudo ip netns exec r2 nft add rule inet prova uscita icmp type destination-unreachable drop
sudo ip netns exec server ip route flush cache
sudo ip netns exec client timeout 10 ncat 10.X.2.10 5000 </dev/null | wc -c  # e adesso?
sudo ip netns exec server ip route get 10.X.1.10       # e la cache del server?
sudo ip netns exec client tracepath -n 10.X.2.10      # e tracepath, dal client?
```

Il correttore del problema 1 cancella questa rete prima di provare la tua.

**Verifica.** A mano, con Claude.

**Dopo.** Il server annuncia lo stesso MSS del client anche se il transito è a 1000: perché? Dopo il secondo download, perché nella cache del server non c'è più un'MTU? `tracepath` dal client trova ancora 1000: chi gli manda l'ICMP in quella direzione, e perché il filtro di `r2` non lo ferma? Cosa succederebbe a un *upload*, cioè ai dati mandati dal client al server?

---

## Problema 1 — `p1.sh`: i download senza gli ICMP

**Situazione.** La catena è quella delle Previsioni, con il transito a MTU 1000. `r2` è del fornitore, che scarta gli ICMP «frammentazione necessaria» e non cambierà idea. `r1` è tuo. Il client deve poter scaricare dal server.

```text
 +--------+   LAN 1   +----+   transito, MTU 1000   +----+   LAN 2   +--------+
 | client |-----------| r1 |------------------------| r2 |-----------| server |
 +--------+           +----+                        +----+           +--------+
                        tuo                 del fornitore: scarta gli ICMP
```

> [!info] Il contesto
> **Lo scenario.** Lo fanno senza dirlo i router di casa con una linea PPPoE, i concentratori VPN (gli apparati che chiudono le VPN di molti utenti) e i firewall delle sedi: correggono l'MSS dei SYN che li attraversano, così i due capi si accordano fin dall'inizio su segmenti che passano. Nel mondo Cisco il comando si chiama `ip tcp adjust-mss`.
> - **Blocco dell'MSS** (*MSS clamping*, da *clamp*, «morsa»): un router che inoltra un SYN ne riscrive l'opzione MSS, abbassandola al valore che entra nel collegamento da cui il SYN esce.
>
> **Perché conta.** Il blocco dell'MSS ripara TCP senza bisogno degli ICMP. Non ripara UDP, né i pacchetti con il bit DF degli altri protocolli: per loro il buco nero resta.

**Compito.** `p1.sh` costruisce da zero la rete del disegno, con gli indirizzi e i nomi del problema 2 della lezione 1 e il numero `X` di `dati/variante.txt`. Il transito ha MTU 1000 ai due capi. I download devono funzionare anche quando `r2` scarta gli ICMP «frammentazione necessaria». Puoi cambiare solo `r1`:

- client e server restano a MTU 1500, senza MTU né MSS scritti nelle loro rotte;
- su `r2` non metti regole.

Il correttore lancia `p1.sh` e controlla le MTU e le rotte di client e server e che su `r2` non ci siano regole. Poi aggiunge su `r2` il filtro del fornitore e accende il servizio sul server. Infine controlla che un ping con il bit DF da 1400 byte, dal server al client, non torni (cioè che PMTUD non possa funzionare) e che il client scarichi tutti i 200000 byte.

**Verifica.** `sudo ../../../verifica.sh 11 3 1`

<details><summary>Indizio 1</summary>

In un download, chi manda i segmenti grandi, e chi ha deciso quanto potevano essere grandi? Riguarda i due SYN delle Previsioni.

</details>

<details><summary>Indizio 2</summary>

`r1` vede passare tutti e due i SYN. Nel modulo 07 nftables cambiava gli indirizzi dei pacchetti che attraversavano un router: può cambiare anche un campo di TCP?

</details>

<details><summary>Indizio 3</summary>

In `man nft` cerca come si legge e si cambia un'opzione di TCP, e come si chiede al router l'MTU della strada che un pacchetto sta per prendere.

</details>

**Dopo.** Cattura su `tr` mentre il client scarica: su quale dei due SYN ha agito la tua regola, e con quale valore? Perché basta correggere un SYN solo perché il download funzioni? Cosa succede a un'applicazione UDP che manda pacchetti da 1400 byte con il bit DF? Se dietro `r1` ci fosse anche una sede raggiunta da un collegamento a MTU 1400, la tua regola andrebbe ancora bene, o andrebbe cambiata? Perché?

---

## Problema 2 — Il buco nero nella rete sovrapposta

**Situazione.** Accendi la rete del guasto con il comando di `dati/variante.txt`. Due sedi sono unite da un VXLAN come nel problema 2 della lezione 2, ma con due macchine per sede: `a1` e `a2` nella sede A, `b1` e `b2` nella sede B. Sono tutte nella rete `192.168.X.0/24`: `a1` .11, `a2` .12, `b1` .13, `b2` .14. Su ogni macchina, porta 5000, c'è il servizio di download. Gli utenti dicono: «il ping va fra tutti, ma alcuni download si bloccano». Due macchine, una per sede, non hanno l'MTU giusta per il VXLAN.

> [!info] Il contesto
> **Lo scenario.** In un cluster di container il nodo aggiunto ieri ha l'MTU di fabbrica. I suoi container parlano con tutti tranne che con quelli di un altro nodo sbagliato, e solo per i trasferimenti grandi. È un guasto che si vede a coppie.
> - **Nessuno avvisa**: in una rete sovrapposta le macchine sono sullo stesso strato 2. Fra loro non c'è un router che possa mandare un ICMP, e un frame troppo grande per il VTEP lo scarta il ponte, in silenzio.
> - **Offload** («scarico»): funzioni con cui la scheda di rete, invece del kernel, spezza in segmenti un blocco grande di dati quando lo manda, o riunisce i segmenti quando li riceve. Le schede virtuali di Linux le hanno, e possono far passare blocchi più grandi dell'MTU dove una scheda vera non lo farebbe. Per questo nelle macchine di questa rete il kit le ha spente: ogni segmento TCP viaggia come un pacchetto a sé.
>
> **Perché conta.** Il sintomo dipende dalla coppia di macchine. Chi prova da una macchina sola vede «a volte funziona», e il guasto sembra casuale.

**Compito.**

1. Trova le due macchine con l'MTU sbagliata e scrivile in `risposte.txt` con la chiave `macchine:`, separate da uno spazio (per esempio `macchine: a9 b9`).
2. Riparale sul posto, senza rifare la rete e senza toccare i gateway.

Il correttore controlla le due macchine, che la rete sia ancora quella del kit e che i VTEP siano rimasti com'erano. Poi controlla che ognuna delle macchine della sede A scarichi i 200000 byte da ognuna di quelle della sede B.

**Verifica.** `sudo ../../../verifica.sh 11 3 2`

<details><summary>Indizio 1</summary>

Prova il download per tutte le coppie fra le due sedi: sono quattro. Quali si bloccano? Cosa hanno in comune?

</details>

<details><summary>Indizio 2</summary>

Cattura i SYN di una coppia che funziona e di una che si blocca. Quale MSS annunciano i due lati? Chi manda i segmenti più grandi, e quanto sono grandi?

</details>

<details><summary>Indizio 3</summary>

Quanto può essere grande un frame per entrare nel VTEP (lezione 2)? E quanto è grande quello che manda una macchina con l'MTU di fabbrica?

</details>

**Dopo.** Perché le coppie con una sola macchina sbagliata funzionavano? Chi decide la dimensione dei segmenti, in ognuno dei due sensi? Fra le due macchine sbagliate, cosa succede a un ping da 1500 byte senza DF, e chi lo frammenta? In un download che si bloccava, riaccendi le offload sulla macchina che manda i dati (pagina `ethtool(8)`) e rifallo: cosa cambia? Perché questo è un pericolo quando provi una rete nei namespace?

---

## Problema 3 — `risposte.txt`: l'MSS giusto

**Situazione.** Per configurare il blocco dell'MSS su un router, o per capire al volo una cattura, devi sapere quale MSS aspettarti su un collegamento. L'MTU del collegamento è in `dati/variante.txt`.

> [!info] Il contesto
> **Lo scenario.** Nei firewall e nei concentratori VPN l'MSS si scrive spesso a mano, come un numero. Se è troppo alto il buco nero resta, se è troppo basso si spreca banda a ogni segmento.
> - **Le ipotesi del conto**: intestazioni senza opzioni (IPv4 20 byte, IPv6 40, TCP 20), GRE senza campi facoltativi, VXLAN e GRE su IPv4.
>
> **Perché conta.** Chi ricorda i conti riconosce in una cattura l'MSS di un collegamento con un tunnel: è il segno che il tunnel c'è, anche quando nessuno l'ha documentato.

**Compito.** Aggiungi a `risposte.txt` i valori in byte, in decimale:

| Chiave | Domanda |
|---|---|
| `mss_ethernet` | L'MSS che annuncia una macchina IPv4 con questa MTU |
| `mss_dentro_vxlan` | L'MSS giusto per una macchina IPv4 dentro un VXLAN che viaggia su questo collegamento |
| `mss_dentro_gre` | L'MSS giusto per una macchina IPv4 dentro un GRE che viaggia su questo collegamento |
| `mss_ipv6` | L'MSS che annuncia una macchina IPv6 con questa MTU |

**Verifica.** `sudo ../../../verifica.sh 11 3 3`

<details><summary>Indizio 1</summary>

L'MSS conta solo i dati di TCP. In un pacchetto grande quanto l'MTU, quali intestazioni ci sono prima dei dati?

</details>

**Dopo.** Nelle catture vere l'MSS annunciato è spesso quello di Ethernet, ma i segmenti pieni portano 12 byte di dati in meno. Quale opzione di TCP del modulo 05 viaggia in ogni segmento, e perché l'MSS non la conta?

---

## Diario

Domande numerate, risposte e correzioni di questa lezione.


---

← [Lezione 2](l2-iTunnel.md) · ↑ [Modulo 11](README.md) · → [Modulo 12](../12-ospf/README.md)
