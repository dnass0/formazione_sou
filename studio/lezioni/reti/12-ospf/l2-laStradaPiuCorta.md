---
tags:
  - lezione
  - reti
aliases:
  - Reti 12.2 — La strada più corta
---
# Reti 12.2 — La strada più corta

Due router vicini si scambiano la loro mappa. Ora i router sono tanti, e ognuno calcola da solo, sulla stessa mappa, la strada più corta verso ogni rete. Qui guardi come cambiano le rotte quando un collegamento cade, prevedi le strade che OSPF sceglierà su una rete con i costi della tua variante, scegli tu i costi perché il traffico passi da dove vuoi, e ripari una rete che non passa più dalla strada documentata.

```sh
cd ~/formazione_sou/studio/lab/reti
sudo ./prepara.sh 12 2 && cd palestra/m12/l2
cat dati/variante.txt
```

> [!info] Le ipotesi di tutta la lezione
> - Hai fatto la lezione 1: sai accendere FRR in un namespace, configurare OSPF con `vtysh` e leggere lo stato dei vicini.
> - **Collegamenti punto-punto**: fra due router il kit (e tu) usa il tipo di rete OSPF *point-to-point* («punto-punto»), che si imposta per interfaccia. Su un cavo con due soli router il DR non serve: i due diventano adiacenti senza elezione e senza aspettare.
> - **I nomi**: in `rI` l'interfaccia verso `rJ` si chiama `rJ`; il transito fra `rI` e `rJ` (con I minore di J) è `10.X.IJ.0/30`, con `.1` su `rI` e `.2` su `rJ`. L'identificativo di `rN` è `N.N.N.N`.
> - **I costi si scrivono a mano**, su ogni interfaccia, uguali ai due capi di un collegamento salvo dove il problema dice altro. La LAN costa 10. Restano i tempi della lezione 1.

## La mappa

| # | Problema | Tipo | Stato |
|---|---|---|---|
| 0 | Previsioni — le rotte quando un cavo cade | Previsioni | — |
| 1 | `risposte.txt` — le strade che OSPF sceglierà | Risposte | — |
| 2 | `p2.sh` — i costi li scegli tu | Costruisci | — |
| 3 | Il traffico che sbaglia strada (due guasti) | Guasto | — |

---

## Problema 0 — Previsioni

**Situazione.** Accendi la rete delle Previsioni con il comando di `dati/variante.txt`: quattro router in quadrato, con una diagonale lunga, e una LAN su `r1` e una su `r4`. I costi sono scritti nel file `dati/LEGGIMI`. Al posto di `X` metti il numero della variante.

```text
            r1 ------------------ r2
            |  \                   |
            |     \  diagonale     |
            |        \             |
            r3 ------------------ r4
```

> [!info] Il contesto
> **Lo scenario.** Un'azienda ha due strade fra due sedi, una veloce e una di riserva. Con OSPF non serve dire al router «se cade questa, usa quella»: basta dare a ogni collegamento un costo, e il router sceglie sempre la strada che costa meno fra quelle che funzionano.
> - **Costo** (*cost*): un numero da 1 a 65535 scritto su ogni interfaccia OSPF. Il costo di una strada è la somma dei costi delle interfacce da cui il pacchetto **esce**, fino alla rete di destinazione compresa. Se non lo scrivi, FRR lo ricava dalla velocità dell'interfaccia (lo vedi nel «Dopo»).
> - **LSA** (*Link State Advertisement*, «annuncio dello stato dei collegamenti»): il messaggio con cui un router descrive i suoi collegamenti e i loro costi. Tutti gli LSA insieme sono il **database** (*LSDB*, *Link State DataBase*), cioè la mappa, uguale in tutti i router di un'area.
> - **SPF** (*Shortest Path First*): il calcolo che ogni router fa sul database per trovare la strada più corta verso ogni rete. È l'algoritmo di Dijkstra, quello dei navigatori stradali.
> - **ECMP** (*Equal-Cost Multi-Path*, «più strade di pari costo»): quando due strade costano uguale, il router le usa tutte e due e divide il traffico.
>
> **Perché conta.** Le rotte di OSPF cambiano da sole quando cambia la rete. Chi gestisce una rete OSPF non scrive le strade: scrive i costi, e deve saper prevedere cosa ne verrà fuori.

**Compito.** Per ogni riga scrivi **prima** cosa ti aspetti, poi lanciala.

```sh
sudo vtysh -N r1 -c 'show ip ospf neighbor'              # quanti vicini, in quale stato, e il DR?
sudo vtysh -N r1 -c 'show ip ospf route'                 # quanto costa la LAN di r4, e da dove si passa?
sudo ip -n r1 route show 10.X.4.0/24                     # quante strade?
sudo vtysh -N r1 -c 'show ip ospf database router 4.4.4.4'   # cosa racconta r4 di sé?
sudo ip -n r1 link set dev r2 down; sleep 2
sudo ip -n r1 route show 10.X.4.0/24                     # e adesso?
sudo ip -n r1 link set dev r3 down; sleep 2
sudo ip -n r1 route show 10.X.4.0/24; sudo vtysh -N r1 -c 'show ip ospf route'   # e adesso, quanto costa?
```

**Verifica.** A mano, con Claude.

**Dopo.** Nello stato dei vicini c'è un trattino al posto del ruolo: perché? Con le due strade di pari costo, come decide il kernel quale usare per un pacchetto? Quanto tempo è servito a OSPF per cambiare strada dopo il cavo spento, e perché così poco, se il vicino morto si dichiara dopo 4 secondi? Togli il costo scritto a mano da un'interfaccia: quale costo ci mette FRR, e da dove lo ricava?

---

## Problema 1 — Le strade che OSPF sceglierà

**Situazione.** Cinque router, sette collegamenti, i costi in `dati/variante.txt` (uguali ai due capi). Ogni router `rN` ha l'indirizzo `10.X.255.N/32` su `lo`. Prima che la rete esista, prevedi la strada che OSPF sceglierà da `r1` verso ogni altro router.

```text
              r2 ----------------- r4
            /  |  \                 |
          /    |     \              |
        r1     |        \           |
          \    |           \        |
            \  |              \     |
              r3 ----------------- r5
```

I collegamenti sono `r1-r2`, `r1-r3`, `r2-r3`, `r2-r4`, `r2-r5`, `r3-r5` e `r4-r5`.

> [!info] Il contesto
> **Lo scenario.** Prima di cambiare un costo in produzione si fa il conto su carta: quali strade cambieranno, e quanto traffico finirà su quale collegamento. Sbagliarlo vuol dire mandare tutto il traffico su una linea di riserva da pochi megabit.
>
> **Perché conta.** È lo stesso calcolo che fa ogni router: chi lo sa fare a mano capisce in un minuto una tabella delle rotte che sembra sbagliata.

**Compito.** In `risposte.txt` scrivi le righe `strada_r2:`, `strada_r3:`, `strada_r4:` e `strada_r5:`. Ognuna contiene i router che il pacchetto attraversa dopo `r1`, fino alla destinazione compresa, separati da spazi (per esempio `strada_r9: r7 r9`). Nessuna destinazione ha due strade dello stesso costo.

Il correttore costruisce la rete con i costi della variante, aspetta che OSPF abbia finito e segue la strada vera da `r1` verso l'indirizzo di ogni router, con pacchetti a TTL crescente come `tracepath`.

**Verifica.** `sudo ../../../verifica.sh 12 2 1`

<details><summary>Indizio 1</summary>

Comincia dal router più vicino a `r1`: qual è, e quanto costa arrivarci? Da lì, quali altri router puoi raggiungere, e con quale costo totale?

</details>

<details><summary>Indizio 2</summary>

Il metodo di Dijkstra tiene due liste: i router di cui conosci già la strada più corta, e quelli di cui conosci solo una strada possibile. A ogni passo, quale router passa dalla seconda lista alla prima?

</details>

**Dopo.** I costi della variante sono tutti potenze di due: perché questo garantisce che due strade diverse non costino mai uguale? La strada da `r4` verso `r1` è per forza la stessa dell'andata, al contrario? Quando lo è sempre, e quando no?

---

## Problema 2 — `p2.sh`: i costi li scegli tu

**Situazione.** Il quadrato delle Previsioni. Fra la LAN di `r1` e quella di `r4` il traffico deve passare da `r2`, la strada veloce. Se cade il collegamento `r1-r2`, deve passare dalla diagonale, un collegamento di riserva; se cade anche la diagonale, da `r3`.

```text
     h1 --- r1 ------------------ r2
            |  \                   |
            |     \  diagonale     |
            |        \             |
            r3 ------------------ r4 --- h4
```

> [!info] Il contesto
> **Lo scenario.** È il lavoro quotidiano di chi gestisce una rete OSPF: decidere quale collegamento porta il traffico e in quale ordine si usano le riserve, solo con i costi.
>
> **Perché conta.** I costi di OSPF valgono per il senso di uscita. Con i costi diversi ai due capi di un collegamento, l'andata e il ritorno prendono strade diverse, e i firewall con lo stato delle connessioni (modulo 14) scartano metà dei pacchetti.

**Compito.** `p2.sh` costruisce da zero il quadrato, con il prefisso `10.X` della variante:

- i router `r1`...`r4` e i transiti con i nomi e gli indirizzi delle ipotesi della lezione, compresa la diagonale `r1-r4` (`10.X.14.0/30`); OSPF in area 0 su tutti i transiti, di tipo punto-punto, con i tempi della lezione;
- `h1` sulla LAN di `r1` (`10.X.1.0/24`: `r1` ha `.1` su `lan`, `h1` ha `.10` su `eth0`), `h4` su quella di `r4` (`10.X.4.0/24`), tutte e due con la rotta di default verso il loro router; le due LAN in OSPF, con le interfacce passive;
- i costi, scelti da te, che danno le strade richieste, in tutti e due i sensi.

Il correttore aspetta le rotte e segue la strada da `h1` a `h4` e da `h4` a `h1`. Poi spegne `r1-r2` e la segue di nuovo, poi spegne anche la diagonale e la segue un'ultima volta. Ogni volta lascia a OSPF qualche secondo per ricalcolare.

**Verifica.** `sudo ../../../verifica.sh 12 2 2`

<details><summary>Indizio 1</summary>

Scrivi le tre strade con i loro costi come somme di lettere. Quali disuguaglianze devono valere fra quelle somme?

</details>

<details><summary>Indizio 2</summary>

Il ritorno da `h4` a `h1` usa i costi di quali interfacce? Li hai scritti?

</details>

**Dopo.** Con i tuoi costi, quanto traffico passa sulla diagonale quando tutto funziona? Dai alla diagonale lo stesso costo della strada da `r2`: cosa vedi nella tabella delle rotte di `r1`, e cosa succede ai pacchetti? Perché nei router veri si usa spesso un costo «di riferimento» per tutta la rete, invece di numeri scelti a mano?

---

## Problema 3 — Il traffico che sbaglia strada

**Situazione.** Accendi la rete del guasto con il comando di `dati/variante.txt`: è il quadrato del problema 2, costruito dal kit. La documentazione dice: costi `r1-r2` 10, `r2-r4` 10, `r1-r3` 30, `r3-r4` 30, diagonale `r1-r4` 40, uguali ai due capi, LAN 10; il traffico fra `h1` e `h4` passa da `r2`, e se cade `r1-r2` passa dalla diagonale. Ma ieri, durante una manutenzione di `r1-r2`, le cose non sono andate così. Sono cambiate **due** cose.

> [!info] Il contesto
> **Lo scenario.** Un guasto di OSPF spesso non toglie la connettività: la sposta. Il traffico arriva lo stesso, ma per la strada sbagliata, e nessuno se ne accorge finché la strada di riserva non viene chiamata a lavorare.
> - **Riserva che non c'è**: un collegamento di riserva su cui OSPF non ha un'adiacenza non è una riserva. Lo si scopre solo quando serve, a meno di guardare i vicini ogni giorno.
>
> **Perché conta.** Le prove di una rete OSPF si fanno spegnendo i collegamenti, una volta ogni tanto, prima che lo faccia un guasto.

**Compito.**

1. Trova le due cose cambiate e scrivile in `risposte.txt` con la chiave `cause:`, separate da uno spazio. Scegli fra:
   - `costo`: un costo diverso da quello della documentazione;
   - `passiva`: OSPF che non parla su un collegamento;
   - `tempi`: tempi diversi ai due capi di un collegamento.
2. Riparale sul posto, senza rifare la rete.

Il correttore controlla le cause e che la rete sia ancora quella del kit. Poi segue la strada fra `h1` e `h4` nei due sensi, spegne `r1-r2` e la segue di nuovo.

**Verifica.** `sudo ../../../verifica.sh 12 2 3`

<details><summary>Indizio 1</summary>

Segui con `tracepath` la strada da `h1` a `h4` e quella da `h4` a `h1`: sono quelle della documentazione? Poi spegni `r1-r2`, come ha fatto la manutenzione: dove passa il traffico?

</details>

<details><summary>Indizio 2</summary>

Ogni router ha tutti i vicini che la documentazione gli dà? E i costi che vede `r1` nel database sono quelli documentati?

</details>

**Dopo.** Il guasto `costo` cambiava una strada sola: quale, e perché solo quella? Per i due guasti che colpivano la diagonale, quale comando di controllo li avrebbe scoperti senza spegnere niente? Come lo metteresti in uno script che gira ogni notte?

---

## Diario

Domande numerate, risposte e correzioni di questa lezione.


---

← [Lezione 1](l1-iVicini.md) · ↑ [Modulo 12](README.md) · → [Lezione 3](l3-areeEAnnunci.md)
