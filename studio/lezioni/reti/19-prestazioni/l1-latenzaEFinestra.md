---
tags:
  - lezione
  - reti
aliases:
  - Reti 19.1 — Latenza e finestra
---
# Reti 19.1 — Latenza e finestra

Su una rete lontana un trasferimento va piano anche se la banda c'è: TCP non manda tutto subito, parte piano e aspetta le conferme. Qui misuri lo stesso trasferimento su una rete vicina e su una lontana, prevedi i giri della partenza lenta di TCP e calcoli quanta finestra serve per riempire un collegamento.

```sh
cd ~/formazione_sou/studio/lab/reti
sudo ./prepara.sh 19 1 && cd palestra/m19/l1
cat dati/variante.txt
```

> [!info] Le ipotesi di tutta la lezione
> - Hai fatto il modulo 05 (TCP: apertura, finestra, conferme) e il modulo 11 (MTU, MSS e le *offload* delle schede, lezione 1).
> - **La rete**: `cli` (`10.X.19.10`) – `r` (router, `10.X.19.1` e `10.X.91.1`) – `srv` (`10.X.91.10`). Nel kit `r` simula un collegamento lontano con **netem** (*Network Emulator*, «emulatore di rete»): una coda di `tc` (*traffic control*, il controllo del traffico del kernel) che ritarda, perde o limita i pacchetti che escono da un'interfaccia. Qui ritarda di 50 ms in ogni senso: il giro di andata e ritorno (**RTT**, *Round-Trip Time*) è di 100 ms.
> - netem su Rocky sta nel pacchetto `kernel-modules-extra`, che installa il provisioning.
> - Le schede della rete del kit non fanno offload: ogni segmento TCP è un pacchetto sul filo. Con MTU 1500 e l'opzione *timestamp* di TCP, che Linux usa sempre, ogni segmento porta 1448 byte di dati.
> - Gli strumenti sono `tc` (pagine `tc(8)` e `tc-netem(8)`), `iperf3` (`iperf3(1)`), `ss` (`ss(8)`) e `ping`.

## La mappa

| # | Problema | Tipo | Stato |
|---|---|---|---|
| 0 | Previsioni — vicino e lontano | Previsioni | — |
| 1 | `previsione.txt` — i giri della partenza lenta | Previsione del filo | — |
| 2 | `risposte.txt` — banda, ritardo e finestra | Risposte | — |

---

## Problema 0 — Previsioni

**Situazione.** Accendi la rete delle Previsioni con il comando di `dati/variante.txt`: `cli`, `r` e `srv`, con `r` che ritarda di 50 ms in ogni senso. Misuri un trasferimento da `srv` a `cli`, poi togli il ritardo e rimisuri. Al posto di `X` metti il numero della variante.

> [!info] Il contesto
> **Lo scenario.** «Fra Milano e Milano il backup va a 900 Mbit/s, fra Milano e Singapore a 20, e la linea è la stessa»: è il caso più comune di lentezza che non è colpa della banda.
> - **Banda** e **ritardo**: la banda dice quanti bit al secondo entrano nel collegamento, il ritardo quanto ci mette un bit ad arrivare dall'altra parte. Sono due cose diverse: un camion pieno di dischi ha tanta banda e tanto ritardo.
> - **Finestra di ricezione** (*receive window*, `rwnd`): quanti byte il ricevitore è pronto a ricevere senza averli ancora confermati (modulo 05). **Finestra di congestione** (*congestion window*, `cwnd`): quanti byte il mittente si concede in volo, per non intasare la rete. In volo, al massimo, c'è la più piccola delle due.
> - **`iperf3`**: misura la banda fra un client e un server; con `-R` (*reverse*, «al contrario») è il server a mandare.
> - **`ss -ti`**: per ogni connessione TCP, le variabili del kernel, fra cui `rtt` (in millisecondi) e `cwnd` (in segmenti).
>
> **Perché conta.** Chi conosce il legame fra finestra, RTT e velocità capisce subito se un trasferimento è limitato dalla banda, dalla finestra o dal ritardo, e non compra una linea più grossa che non servirebbe.

**Compito.** Per ogni riga scrivi **prima** cosa ti aspetti, poi lanciala.

```sh
sudo ip netns exec cli ping -c3 10.X.91.10                  # che RTT?
sudo ip netns exec srv iperf3 -s -D                         # il server di iperf3, in sottofondo
sudo ip netns exec cli iperf3 -c 10.X.91.10 -R -t 5         # quanto va un trasferimento da srv a cli?
sudo ip netns exec cli iperf3 -c 10.X.91.10 -R -t 5 -w 64K  # e con una finestra di 64 KB?
sudo ip netns exec cli iperf3 -c 10.X.91.10 -R -t 10 >/dev/null & sleep 5; sudo ip netns exec srv ss -tin sport = :5201; wait
                                                            # durante il trasferimento: che rtt e che cwnd ha srv?
sudo ip netns exec r tc qdisc del dev cli root; sudo ip netns exec r tc qdisc del dev srv root
sudo ip netns exec cli ping -c3 10.X.91.10                  # senza netem: che RTT?
sudo ip netns exec cli iperf3 -c 10.X.91.10 -R -t 5 -w 64K  # e la stessa finestra di 64 KB, quanto va adesso?
```

**Verifica.** A mano, con Claude.

**Dopo.** Perché con la finestra di 64 KB il trasferimento lontano va intorno ai 5 Mbit/s, e quello vicino molto di più? Durante il trasferimento lungo, quanto vale `cwnd` × 1448 / RTT, e quanto ha misurato `iperf3`? Senza `-w`, cosa limita il trasferimento lontano?

---

## Problema 1 — I giri della partenza lenta

**Situazione.** Il correttore accende la rete delle Previsioni, con l'RTT di 100 ms, e dà a `srv`, sulla rotta verso `cli`, la finestra iniziale di congestione della variante. Poi `cli` si collega a `srv` sulla porta 9000, e `srv` gli manda subito i byte della variante e chiude. Il correttore cattura su `cli` e raggruppa i segmenti di dati in **giri**: un giro finisce quando per 40 ms non arriva niente.

> [!info] Il contesto
> **Lo scenario.** La maggior parte delle connessioni del web è corta: una pagina, un'immagine, una risposta di un'API. Finiscono prima che TCP abbia trovato la velocità della rete, e il loro tempo dipende quasi solo da quanti giri servono.
> - **Partenza lenta** (*slow start*, RFC 5681): la fase in cui TCP, all'inizio, non conosce la rete e allarga la finestra di congestione a ogni conferma che riceve. Di quanto, lo dice la RFC.
> - **Finestra iniziale di congestione** (*initial congestion window*): quanti segmenti TCP manda prima della prima conferma. In Linux è 10 (RFC 6928), e si può cambiare per una rotta (`ip-route(8)`).
> - **Giro** (*round*): i segmenti mandati in un RTT. Con 100 ms di RTT e una rete veloce, i segmenti di un giro passano tutti insieme, poi non passa niente finché non tornano le conferme.
>
> **Perché conta.** Il numero di giri è il tempo minimo di un trasferimento corto, qualunque sia la banda. Per questo i CDN avvicinano i server agli utenti e i server tengono aperte le connessioni.

**Compito.** In `previsione.txt` scrivi una riga per ogni giro, nell'ordine:

```text
giro N segmenti=S
```

`N` è il numero del giro (da 1), `S` il numero di segmenti di dati che `srv` manda in quel giro. Il correttore confronta con i giri della cattura.

**Verifica.** `sudo ../../../verifica.sh 19 1 1`

<details><summary>Indizio 1</summary>

Il primo giro: quanti segmenti può mandare `srv` prima di ricevere una conferma?

</details>

<details><summary>Indizio 2</summary>

In partenza lenta, di quanto cresce la finestra per ogni segmento confermato? E quanti segmenti nuovi può mandare `srv` per ogni conferma che riceve? Cerca nella RFC 5681, paragrafo 3.1.

</details>

<details><summary>Indizio 3</summary>

Quanti segmenti servono per tutti i byte della variante, con 1448 byte di dati per segmento? L'ultimo giro porta quello che resta.

</details>

**Dopo.** Quanti giri servono per mandare 1 MB partendo da 10 segmenti, se la finestra di ricezione non limita? Quanto tempo, con un RTT di 300 ms (un satellite)? E perché la finestra di ricezione iniziale di `cli` potrebbe fermare la crescita prima?

---

## Problema 2 — Banda, ritardo e finestra

**Situazione.** `dati/variante.txt` descrive un collegamento (la sua banda e il suo RTT) e una finestra. Prima di comprare una linea più grossa, il responsabile vuole sapere cosa può fare TCP su quella che c'è.

> [!info] Il contesto
> **Lo scenario.** Sono i conti che si fanno prima di spostare un backup fra due sedi lontane, o di scegliere i buffer di un server che manda video.
> - **Prodotto banda per ritardo** (*bandwidth-delay product*, BDP): quanti byte stanno «nel tubo» in un RTT, cioè banda per RTT. Per riempire un collegamento, in volo ci devono essere almeno tanti byte.
> - **Scala della finestra** (*window scale*, RFC 7323): il campo finestra dell'intestazione TCP ha 16 bit, quindi vale al massimo 65535 byte. L'opzione di scala, scambiata all'apertura, dice che quel valore va moltiplicato per 2 alla `S`.
> - **Le unità**: 1 Mbit è 1 000 000 bit, 1 KB è 1024 byte, un byte è 8 bit.
>
> **Perché conta.** Un conto sbagliato di un fattore otto (bit e byte) o mille (milli e secondi) porta a comprare la cosa sbagliata.

**Compito.** In `risposte.txt`, una riga per chiave:

```text
byte_in_volo: ...
finestra_minima_kb: ...
mbit_con_la_finestra: ...
scala_minima: ...
```

- `byte_in_volo`: il prodotto banda per ritardo del collegamento della variante, in byte;
- `finestra_minima_kb`: la finestra più piccola che riempie il collegamento, in KB interi, arrotondando per eccesso;
- `mbit_con_la_finestra`: quanto va al massimo un trasferimento con la finestra della variante su quel collegamento, in Mbit/s arrotondati all'intero più vicino;
- `scala_minima`: il fattore di scala `S` più piccolo per cui la finestra più grande che TCP può annunciare arriva al prodotto banda per ritardo.

**Verifica.** `sudo ../../../verifica.sh 19 1 2`

<details><summary>Indizio 1</summary>

Con una finestra di `W` byte, quanti byte manda TCP in un RTT, al massimo? E se quel conto supera la banda del collegamento?

</details>

**Dopo.** Quanta memoria servirebbe a un server con mille connessioni su quel collegamento, tutte piene? Linux fa crescere da solo i buffer delle connessioni: fino a dove, e dove si legge il limite (`tcp_rmem` e `tcp_wmem`, nella pagina `tcp(7)`)?

---

## Diario

Domande numerate, risposte e correzioni di questa lezione.


---

↑ [Modulo 19](README.md) · → [Lezione 2](l2-congestione.md)
