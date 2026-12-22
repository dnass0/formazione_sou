---
tags:
  - lezione
  - reti
aliases:
  - Reti 13.1 — La sessione
---
# Reti 13.1 — La sessione

OSPF lavora dentro una sola organizzazione, dove tutti i router si fidano l'uno dell'altro. Fra organizzazioni diverse serve altro: ognuno decide cosa annunciare e cosa accettare, e le strade si scelgono per accordi, non per costo. È il lavoro di **BGP**, il protocollo che tiene insieme internet. Qui apri la prima sessione fra due sistemi autonomi, prevedi i messaggi che si scambiano, costruisci una catena di tre organizzazioni e ripari le sessioni che non si aprono.

```sh
cd ~/formazione_sou/studio/lab/reti
sudo ./prepara.sh 13 1 && cd palestra/m13/l1
cat dati/variante.txt
```

> [!info] Le ipotesi di tutta la lezione
> - Hai fatto il modulo 12: sai accendere FRRouting in un namespace e usare `vtysh`. Qui il demone è `bgpd`: `sudo ./frr.sh avvia NOME bgpd` dalla cartella del kit.
> - I numeri dei sistemi autonomi delle lezioni sono **privati** (RFC 6996, da 64512 a 65534) o riservati alla documentazione (RFC 5398, da 64496 a 64511), come gli indirizzi dei blocchi di documentazione.
> - **I tempi della lezione**: un keepalive ogni 3 secondi, vicino dato per morto dopo 9 (`hold`), e un nuovo tentativo di connessione dopo 1 secondo, invece di 60, 180 e 120. Il correttore controlla il tempo di hold scritto nei messaggi.
> - **FRR e la RFC 8212**: FRR segue la regola per cui una sessione con un altro sistema autonomo non scambia rotte finché non ha una politica, cioè finché qualcuno non ha deciso cosa annunciare e cosa accettare. Nelle Previsioni la regola si spegne con una riga; nella lezione 2 la sostituisci con le politiche vere.
> - Le pagine sono `frr-bgpd(8)` (così si chiama su Rocky) e il manuale di FRR (capitolo BGP); il protocollo è nella RFC 4271.

## La mappa

| # | Problema | Tipo | Stato |
|---|---|---|---|
| 0 | Previsioni — la prima sessione | Previsioni | — |
| 1 | `previsione.txt` — i messaggi fra due sistemi autonomi | Previsione del filo | — |
| 2 | `p2.sh` — tre organizzazioni in fila | Costruisci | — |
| 3 | Le sessioni che non si aprono (due guasti) | Guasto | — |

---

## Problema 0 — Previsioni

**Situazione.** Due router di due organizzazioni diverse, collegati da un cavo. Ognuno ha una rete sua su `lo` e la annuncia all'altro.

> [!info] Il contesto
> **Lo scenario.** Un'azienda che si collega a internet con un indirizzamento suo, un collegamento dedicato verso il cloud (AWS Direct Connect, una VPN con Azure), il cluster Kubernetes che annuncia gli indirizzi dei servizi ai router del data center: sotto c'è sempre una sessione BGP.
> - **BGP** (*Border Gateway Protocol*, «protocollo dei router di confine», RFC 4271): il protocollo con cui sistemi autonomi diversi si scambiano le strade. Non calcola la strada più corta: ogni router sceglie fra le strade che riceve secondo regole e politiche.
> - **Sistema autonomo** (*Autonomous System*, AS) e il suo numero (**ASN**): l'insieme delle reti di un'organizzazione, con un numero che lo identifica su internet. Una sessione fra due AS diversi si chiama **eBGP** (*external BGP*); fra due router dello stesso AS, **iBGP**.
> - **Sessione**: due router BGP parlano su una connessione TCP alla porta 179, configurata a mano da tutte e due le parti. Il primo messaggio è **OPEN** (chi sono, il mio AS, i miei tempi), poi **KEEPALIVE** («ci sono ancora»), **UPDATE** (le strade nuove e quelle ritirate), **NOTIFICATION** (un errore, e la sessione si chiude). Gli stati della sessione vanno da *Idle* a *Established*.
> - **AS path** («strada degli AS»): l'elenco degli AS che una strada ha attraversato, aggiornato da ogni AS che la passa avanti. Serve a scegliere, e a scartare le strade che contengono il proprio AS, cioè gli anelli.
> - **Next hop** («prossimo salto»): l'indirizzo a cui mandare i pacchetti per quella strada.
>
> **Perché conta.** Una sessione BGP che non si apre, o che si apre ma non porta rotte, è il guasto più comune verso un fornitore o verso il cloud. Si legge nello stato della sessione e nei messaggi.

**Compito.** Per ogni riga scrivi **prima** cosa ti aspetti, poi lanciala, dalla cartella del kit.

```sh
cd ~/formazione_sou/studio/lab/reti
sudo ip netns add o1; sudo ip netns add o2
sudo ip link add v netns o1 type veth peer name v netns o2
for n in o1 o2; do sudo ip -n $n link set lo up; sudo ip -n $n link set dev v up; done
sudo ip -n o1 addr add 10.0.0.1/30 dev v; sudo ip -n o2 addr add 10.0.0.2/30 dev v
sudo ip -n o1 addr add 10.1.1.1/24 dev lo; sudo ip -n o2 addr add 10.2.2.1/24 dev lo
sudo ./frr.sh avvia o1 bgpd; sudo ./frr.sh avvia o2 bgpd
sudo ip netns exec o1 timeout 15 tcpdump -nn -v -i v tcp port 179 > /tmp/bgp.txt &
sudo vtysh -N o1 -c 'configure terminal' -c 'router bgp 64501' -c 'no bgp ebgp-requires-policy' -c 'timers bgp 3 9' \
     -c 'neighbor 10.0.0.2 remote-as 64502' -c 'address-family ipv4 unicast' -c 'network 10.1.1.0/24'
sudo vtysh -N o2 -c 'configure terminal' -c 'router bgp 64502' -c 'no bgp ebgp-requires-policy' -c 'timers bgp 3 9' \
     -c 'neighbor 10.0.0.1 remote-as 64501' -c 'address-family ipv4 unicast' -c 'network 10.2.2.0/24'
sleep 15; less /tmp/bgp.txt                          # quali messaggi, in che ordine, verso quale porta?
sudo vtysh -N o1 -c 'show bgp summary'               # lo stato della sessione? quanti prefissi ricevuti?
sudo vtysh -N o1 -c 'show bgp ipv4 unicast'          # quale AS path e quale next hop per 10.2.2.0/24?
sudo ip -n o1 route                                  # con quale «proto»?
sudo vtysh -N o2 -c 'configure terminal' -c 'router bgp 64502' -c 'neighbor 10.0.0.1 remote-as 64599'
sleep 5; sudo vtysh -N o1 -c 'show bgp summary'      # e adesso?
sudo ./frr.sh ferma o1; sudo ./frr.sh ferma o2; sudo ip netns del o1; sudo ip netns del o2
```

**Verifica.** A mano, con Claude.

**Dopo.** Chi dei due ha aperto la connessione TCP, e da quale porta? Cosa c'è nell'OPEN oltre all'AS e ai tempi (le *capability*)? Perché il next hop di `10.2.2.0/24` è proprio `10.0.0.2`? Dopo il cambio di AS, quale messaggio è passato sul filo, e in quale stato è rimasta la sessione? Cosa succede togliendo la riga `no bgp ebgp-requires-policy`?

---

## Problema 1 — I messaggi fra due sistemi autonomi

**Situazione.** Il kit costruisce una catena di tre organizzazioni, `r1` – `r2` – `r3`, con gli AS di `dati/variante.txt`. Ogni router annuncia la sua LAN, `10.X.N.0/24`. Il kit cattura sul cavo fra `r1` e `r2` da prima che le sessioni si aprano fino a quando ogni router conosce le LAN degli altri. Prima di guardare, scrivi cosa passerà.

```text
  AS della variante       AS della variante       AS della variante
 +-----------------+     +-----------------+     +-----------------+
 |       r1        |-----|       r2        |-----|       r3        |
 |   10.X.1.0/24   |  ^  |   10.X.2.0/24   |     |   10.X.3.0/24   |
 +-----------------+  |  +-----------------+     +-----------------+
             10.X.12.0/30 (cattura qui)    10.X.23.0/30
```

I transiti hanno `.1` sul router con il numero più basso e `.2` sull'altro; gli identificativi sono `1.1.1.1`, `2.2.2.2` e `3.3.3.3`; il tempo di hold è quello della lezione.

> [!info] Il contesto
> **Lo scenario.** Quando un fornitore dice «non riceviamo il vostro prefisso», la prova che conta è una cattura degli UPDATE sul collegamento: cosa è stato annunciato davvero, con quale AS path e quale next hop.
> - **Cosa ripete BGP**: a differenza di OSPF, BGP non rimanda periodicamente le strade. Le manda una volta, all'apertura della sessione o quando cambiano; poi passano solo keepalive.
> - **Una strada passata avanti**: un router eBGP che annuncia una strada imparata da un altro AS aggiunge davanti all'AS path il proprio numero, e scrive come next hop il proprio indirizzo sul cavo.
> - **A chi la passa**: a tutti i vicini eBGP. La RFC 4271 non vieta di rimandarla anche al vicino da cui l'ha imparata, e FRR lo fa. Chi la riceve trova il proprio AS nell'AS path e la scarta: è il controllo degli anelli.
>
> **Perché conta.** Chi sa prevedere un UPDATE sa anche leggerlo, e trova al primo colpo l'annuncio sbagliato.

**Compito.** In `previsione.txt` scrivi una riga per ogni messaggio diverso che passerà sul cavo `r1`–`r2`, senza i keepalive e senza gli UPDATE vuoti:

```text
open NOME as=N hold=N id=ID
update NOME prefisso=P aspath=A,B nexthop=IP
```

- `NOME` è chi manda il messaggio (`r1` o `r2`); un messaggio uguale ripetuto conta una volta.
- Prima le righe `open` (prima `r1`, poi `r2`), poi le righe `update`, in ordine di mittente e poi di prefisso.
- `aspath` è l'elenco degli AS, separati da virgole, nell'ordine in cui il messaggio li porta.

**Verifica.** `sudo ../../../verifica.sh 13 1 1`

<details><summary>Indizio 1</summary>

Nelle Previsioni, quali messaggi hai visto passare e quali campi aveva l'OPEN? Quali valori di quei campi cambiano qui?

</details>

<details><summary>Indizio 2</summary>

`r2` conosce tre LAN: quali annuncia a `r1`? E `r1`, che da `r2` ha imparato due LAN, quali annuncia a `r2`, e con quale AS path? Cosa ne fa `r2`?

</details>

**Dopo.** Se la sessione fra `r2` e `r3` si aprisse dopo quella fra `r1` e `r2`, cosa vedresti in più sul cavo, e quando? Spegni la LAN di `r3` (la sua `lan`): quale messaggio arriva a `r1`, e cosa contiene? Perché BGP può permettersi di non ripetere mai le strade, e cosa lo protegge se un messaggio si perde?

---

## Problema 2 — `p2.sh`: tre organizzazioni in fila

**Situazione.** Tre organizzazioni in fila, come nel problema 1. Quella in mezzo fa da **transito**: porta le strade e il traffico fra le altre due.

```text
 +----+     +----+          +----+          +----+     +----+
 | h1 |-----| r1 |----------| r2 |----------| r3 |-----| h3 |
 +----+     +----+          +----+          +----+     +----+
          AS1, 1.1.1.1    AS2, 2.2.2.2    AS3, 3.3.3.3
                             |
                           +----+
                           | h2 |
                           +----+
```

> [!info] Il contesto
> **Lo scenario.** È la forma più semplice di internet: un piccolo fornitore (`r2`) che porta il traffico di due clienti, e annuncia a ognuno le strade dell'altro.
> - **Transito** (*transit*): il servizio di un AS che porta il traffico di altri AS; di solito lo si paga. Un AS che non deve fare da transito, come un'azienda con due fornitori, deve impedirlo (lezione 2).
>
> **Perché conta.** In una catena eBGP ogni sessione è indipendente: se una sola non si apre, metà della catena non vede l'altra metà.

**Compito.** `p2.sh` costruisce da zero la catena del disegno, con il prefisso `10.X` e gli AS di `dati/variante.txt`:

- in `rN` l'interfaccia verso `rM` si chiama `rM`, quella verso la LAN si chiama `lan`; i transiti e le LAN hanno gli indirizzi del problema 1, con `rN` a `.1` sulla LAN e `hN` a `.10`, con la rotta di default verso il suo router;
- BGP su ogni router, con l'AS della variante, l'identificativo del disegno e i tempi della lezione; ogni router annuncia la sua LAN;
- la politica di ogni sessione la scegli tu, purché passino tutte le strade.

Il correttore aspetta che ogni router impari da BGP le LAN degli altri. Poi fa ripartire le sessioni di `r2` e guarda le OPEN di tutti e tre (AS e tempo di hold). Infine controlla che le macchine si raggiungano e che il traffico fra `h1` e `h3` passi da `r2`.

**Verifica.** `sudo ../../../verifica.sh 13 1 2`

<details><summary>Indizio 1</summary>

Una sessione alla volta: `r1`–`r2`, poi `r2`–`r3`. Cosa dice `show bgp summary` dopo ognuna?

</details>

<details><summary>Indizio 2</summary>

`r1` impara da BGP la LAN di `r3`, ma `h1` non raggiunge `h3`? Segui il pacchetto e la sua risposta: chi, lungo la strada, non sa dove mandarli?

</details>

**Dopo.** Lancia `tracepath -n` da `h1` verso `h3`: perché il terzo salto non risponde? Da quale indirizzo parte la risposta di `r3`, e `r1` sa dove si trova? Che AS path ha la LAN di `r3` vista da `r1`? Se `r1` e `r3` fossero collegati anche direttamente, quale strada sceglierebbe `r1`, e perché? Cosa impedisce a una strada di girare in tondo fra tre AS collegati ad anello?

---

## Problema 3 — Le sessioni che non si aprono

**Situazione.** Accendi la rete del guasto con il comando di `dati/variante.txt`: è la catena del problema 2, costruita dal kit, con la politica «passa tutto» su ogni sessione. `h1` non raggiunge più `h3`. Rispetto alla documentazione (gli AS e gli indirizzi della variante, ogni router che annuncia la sua LAN, la politica «passa tutto») sono cambiate **due** cose.

> [!info] Il contesto
> **Lo scenario.** Nei primi giorni di un collegamento con un fornitore la sessione non si apre quasi mai al primo colpo: un numero di AS scritto male, un indirizzo sbagliato, un filtro che nessuno ha detto. E una sessione aperta che non porta rotte è ancora più insidiosa.
> - **Gli stati che dicono il guasto**: una sessione ferma in *Active* o in *Connect* non riesce ad aprire la connessione TCP; una che arriva a *OpenSent* e torna indietro ha ricevuto un OPEN che non le piace, e lo dice in una NOTIFICATION; una *Established* senza prefissi ricevuti ha un problema di politica o di annunci.
>
> **Perché conta.** Ogni guasto della sessione lascia una traccia diversa nello stato, nei messaggi e nei contatori: chi le distingue non deve provare le cause a caso.

**Compito.**

1. Trova le due cose cambiate e scrivile in `risposte.txt` con la chiave `cause:`, separate da uno spazio. Scegli fra:
   - `as`: un router che aspetta dal vicino un AS diverso da quello vero;
   - `indirizzo`: un router che cerca il vicino a un indirizzo sbagliato;
   - `politica`: un router che pretende una politica che non c'è;
   - `annuncio`: un router che annuncia una rete che non ha.
2. Riparale sul posto, senza rifare la rete.

Il correttore controlla le cause e che la rete sia ancora quella del kit. Poi controlla che `r1` e `r3` imparino da BGP le LAN degli altri e che `h1` e `h3` si raggiungano.

**Verifica.** `sudo ../../../verifica.sh 13 1 3`

<details><summary>Indizio 1</summary>

In ogni router, `show bgp summary`: in quale stato è ogni sessione, e quanti prefissi ha ricevuto e mandato?

</details>

<details><summary>Indizio 2</summary>

Cattura sul cavo di una sessione che non si apre: arriva il SYN? C'è un OPEN? C'è una NOTIFICATION, e cosa dice? E per una sessione aperta senza rotte, cosa scrive `show bgp summary` al posto del numero di prefissi?

</details>

**Dopo.** Quale dei quattro guasti si vede solo dal router che annuncia, e mai dagli altri? Perché la regola della RFC 8212 è una protezione e non un fastidio? Cosa scriveresti a un fornitore per chiedergli di aprire la sessione, perché la prima volta vada bene?

---

## Diario

Domande numerate, risposte e correzioni di questa lezione.


---

↑ [Modulo 13](README.md) · → [Lezione 2](l2-lePolitiche.md)
