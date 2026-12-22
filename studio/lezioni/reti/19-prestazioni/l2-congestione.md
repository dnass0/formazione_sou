---
tags:
  - lezione
  - reti
aliases:
  - Reti 19.2 — Congestione
---
# Reti 19.2 — Congestione

Quando la rete perde pacchetti, TCP rallenta: CUBIC, l'algoritmo predefinito di Linux, legge ogni perdita come un segno che la rete è piena; BBR misura invece la banda e il ritardo. Qui guardi la differenza, costruisci un backup che regge una linea che perde e ripari un backup lento.

```sh
cd ~/formazione_sou/studio/lab/reti
sudo ./prepara.sh 19 2 && cd palestra/m19/l2
cat dati/variante.txt
```

> [!info] Le ipotesi di tutta la lezione
> - Hai fatto la lezione 1: la rete è la stessa (`cli` – `r` – `srv`), e `r` simula il collegamento con netem.
> - L'algoritmo di controllo della congestione si sceglie con l'impostazione del kernel `net.ipv4.tcp_congestion_control`, che vale per namespace, oppure per una sola rotta (`ip-route(8)`); quelli disponibili sono in `net.ipv4.tcp_available_congestion_control`. BBR è il modulo `tcp_bbr`, che il kernel carica quando qualcuno lo chiede.
> - Conta l'algoritmo di chi **manda**: nei trasferimenti della lezione manda `srv`.
> - Le pagine sono `tcp(7)` (le impostazioni `tcp_*`), `ss(8)`, `iperf3(1)`, `tc-netem(8)` e `tc-fq(8)`.
> - **Le misure in una VM ballano.** netem, `fq` e BBR si appoggiano ai timer del kernel, e in una VM un timer può arrivare in ritardo di 10-20 ms, a tratti. Una misura sola può uscire molto più bassa del vero: ripetila tre volte e tieni la migliore. Il correttore fa lo stesso.

## La mappa

| # | Problema | Tipo | Stato |
|---|---|---|---|
| 0 | Previsioni — CUBIC e BBR su una linea che perde | Previsioni | — |
| 1 | `p1.sh` — il backup su una linea che perde | Costruisci | — |
| 2 | Il backup lento (due guasti) | Guasto | — |

---

## Problema 0 — Previsioni

**Situazione.** Accendi la rete delle Previsioni con il comando di `dati/variante.txt`: `r` ritarda di 50 ms in ogni senso e limita a 50 Mbit/s i pacchetti verso `cli`. Misuri un trasferimento da `srv` a `cli` senza perdite, con l'1% di perdite, con CUBIC e con BBR. Al posto di `X` metti il numero della variante.

> [!info] Il contesto
> **Lo scenario.** Sulle linee intercontinentali, sul Wi-Fi e sulle reti mobili si perdono pacchetti anche quando la rete non è piena. Un backup con CUBIC su una linea così può andare dieci volte più piano della linea.
> - **Controllo della congestione** (*congestion control*): l'algoritmo con cui il mittente decide quanto allargare o stringere la finestra di congestione.
> - **CUBIC** (RFC 9438): il predefinito di Linux. A ogni perdita pensa che la rete sia piena e riduce la finestra, poi la riallarga seguendo una curva cubica nel tempo.
> - **BBR** (*Bottleneck Bandwidth and Round-trip propagation time*, «banda del collo di bottiglia e tempo di propagazione», di Google): misura la banda del tratto più lento e l'RTT più basso, e manda a quel ritmo. Una perdita isolata non lo rallenta.
> - ***Pacing*** (da *pace*, «passo», «andatura»): distanziare i pacchetti nel tempo invece di mandarli tutti insieme appena la finestra lo permette. A BBR serve, perché «mandare a quel ritmo» vuol dire proprio questo.
> - **fq** (*Fair Queue*, «coda equa»): una coda di `tc` per i pacchetti che nascono sulla macchina. Tiene una coda per connessione, le serve a turno e fa uscire ogni pacchetto all'ora che TCP gli ha scritto sopra: è lei che fa il pacing. Senza `fq` lo fa TCP da solo, con un timer per ogni connessione. Non è `fq_codel`, che non guarda l'ora di partenza.
> - **Collo di bottiglia** (*bottleneck*): il tratto più lento del percorso; qui è `r` verso `cli`, a 50 Mbit/s.
> - In `ss -ti`, `ssthresh` (*slow start threshold*) è la soglia a cui finisce la partenza lenta, e `retrans` conta le ritrasmissioni.
>
> **Perché conta.** Scegliere l'algoritmo giusto per i server che mandano dati lontano è una riga di configurazione, e può valere più di una linea nuova.

**Compito.** Per ogni riga scrivi **prima** cosa ti aspetti, poi lanciala.

```sh
sudo ip netns exec srv iperf3 -s -D
sudo ip netns exec srv sysctl net.ipv4.tcp_congestion_control net.ipv4.tcp_available_congestion_control
                                                            # quale algoritmo usa srv, e quali ci sono?
sudo ip netns exec cli iperf3 -c 10.X.91.10 -R -t 10        # senza perdite, quanto va?
sudo ip netns exec r tc qdisc change dev cli root netem delay 50ms loss 1% rate 50mbit
sudo ip netns exec cli iperf3 -c 10.X.91.10 -R -t 10        # con l'1% di perdite?
sudo ip netns exec cli iperf3 -c 10.X.91.10 -R -t 10 >/dev/null & sleep 5; sudo ip netns exec srv ss -tin sport = :5201; wait
                                                            # cwnd, ssthresh, retrans: cosa dicono?
sudo ip netns exec srv sysctl -w net.ipv4.tcp_congestion_control=bbr
sudo ip netns exec cli iperf3 -c 10.X.91.10 -R -t 10        # e con BBR?
sudo ip netns exec srv tc qdisc show dev eth0               # che coda ha la scheda di srv?
sudo ip netns exec srv tc qdisc replace dev eth0 root fq
sudo ip netns exec cli iperf3 -c 10.X.91.10 -R -t 10        # BBR, con fq che distanzia i pacchetti?
sudo ip netns exec cli iperf3 -c 10.X.91.10 -R -t 10 -C cubic   # -C chiede un algoritmo solo per questa prova: CUBIC con fq?
sudo ip netns exec cli iperf3 -c 10.X.91.10 -R -t 15 >/dev/null & sleep 5; sudo ip netns exec cli ping -c5 10.X.91.10; wait
                                                            # durante il trasferimento, quanto vale l'RTT?
```

**Verifica.** A mano, con Claude.

**Dopo.** Con l'1% di perdite, quante perdite al secondo vede CUBIC a quella velocità, e cosa fa a ognuna? Perché BBR quasi non se ne accorge? Perché `fq` cambia tanto per BBR e quasi niente per CUBIC? Rifai l'ultima riga con CUBIC (e senza perdite): perché l'RTT durante il trasferimento sale tanto, e con BBR no?

---

## Problema 1 — `p1.sh`: il backup su una linea che perde

**Situazione.** Il backup notturno va da `srv` a `cli` attraverso una linea lontana che perde pacchetti: i valori sono in `dati/variante.txt`. La linea non è tua: puoi cambiare solo `srv`. Il backup deve stare nella notte.

> [!info] Il contesto
> **Lo scenario.** È il caso di un fornitore di servizi che manda backup in un altro continente, o di un server video con utenti sul mobile. La rete non si aggiusta: si sceglie come trasmetterci sopra.
>
> **Perché conta.** Con un algoritmo che non distingue le perdite casuali dalla congestione, la stessa linea rende una frazione di ciò che potrebbe.

**Compito.** `p1.sh` costruisce da zero la rete della lezione 1, con il prefisso `10.X` della variante, e:

- in `r`, con netem come nelle Previsioni, il ritardo della variante in tutti e due i sensi; verso `cli` anche le perdite della variante e il limite di 50 Mbit/s;
- in `srv`, sulla scheda `eth0`, la coda `fq`;
- `srv` configurato in modo che il backup, da `srv` a `cli`, vada almeno il **triplo** di quanto andrebbe con CUBIC sulla stessa linea, e almeno a 10 Mbit/s.

Il correttore spegne le offload delle schede e controlla i valori di netem su `r` verso `cli` e la coda di `srv`. Poi misura con `iperf3`, alternandoli, trasferimenti da `srv` a `cli` di 6 secondi, dopo 3 secondi di avvio che non contano (`-O 3`): uno chiedendo CUBIC (`-C cubic`), uno con la tua configurazione. Li ripete fino a tre volte e per ciascuno tiene la misura migliore.

**Verifica.** `sudo ../../../verifica.sh 19 2 1`

<details><summary>Indizio 1</summary>

Nelle Previsioni, cosa è cambiato fra la misura con le perdite e quella dopo il cambio su `srv`? Dove si fa quel cambio, e per chi vale?

</details>

<details><summary>Indizio 2</summary>

Il valore di netem non torna? Leggi come lo scrive `tc qdisc show` sulla tua interfaccia e confrontalo con la variante.

</details>

**Dopo.** Perché è `srv` a dover cambiare algoritmo, e non `cli`? BBR va sempre bene? Prova due trasferimenti insieme, uno con CUBIC e uno con BBR, sullo stesso collo di bottiglia: chi prende la banda?

---

## Problema 2 — Il backup lento

**Situazione.** Accendi la rete del guasto con il comando di `dati/variante.txt`: `r` ritarda di 50 ms in ogni senso e limita a 100 Mbit/s verso `cli`, senza perdite. Il backup da `srv` a `cli` dovrebbe arrivare almeno a 40 Mbit/s, ma va a meno di 10. Un collega ha «ottimizzato» le due macchine: sono cambiate **due** cose.

> [!info] Il contesto
> **Lo scenario.** Le impostazioni di rete copiate da un articolo, o lasciate da una prova, sono una causa classica di lentezza: niente errori, solo un trasferimento che non sale mai.
> - **I limiti di `ss -ti`**: oltre a `cwnd`, `ss` dice per quanto tempo una connessione è stata ferma perché la finestra del ricevitore era piena (`rwnd_limited`) o perché il buffer di invio del mittente era pieno (`sndbuf_limited`).
>
> **Perché conta.** Un trasferimento lento è limitato da qualcosa: dalla rete, dalla finestra del ricevitore, dal buffer del mittente. Capire quale, prima di toccare, risparmia ore di prove a caso.

**Compito.**

1. Trova le due cose cambiate e scrivile in `risposte.txt` con la chiave `cause:`, separate da uno spazio. Scegli fra:
   - `scala`: un lato non usa la scala della finestra;
   - `buffer`: `cli` non può far crescere abbastanza il suo buffer di ricezione;
   - `invio`: `srv` non può far crescere abbastanza il suo buffer di invio;
   - `forma`: su `srv` è rimasta una coda che limita la banda in uscita.
2. Riparale sul posto, senza rifare la rete.

Il correttore controlla le cause, che la rete sia ancora quella del kit e che il collegamento sia ancora di 50 ms e 100 Mbit/s verso `cli`; poi misura il backup per 8 secondi, fino a tre volte, e tiene la misura migliore.

**Verifica.** `sudo ../../../verifica.sh 19 2 2`

<details><summary>Indizio 1</summary>

Durante un trasferimento, `ss -tin` in `srv`: quanto vale `cwnd`, e la connessione è limitata dal ricevitore, dal buffer di invio o da niente dei due? Se da niente dei due, chi altro può tenere bassa la velocità?

</details>

<details><summary>Indizio 2</summary>

Le impostazioni che decidono finestra e buffer stanno in `/proc/sys/net/ipv4/`, una per file, e valgono per namespace: confronta quelle di `cli` e di `srv` con quelle di un namespace nuovo.

</details>

**Dopo.** Quale dei quattro guasti si vede da `ss` come limite del ricevitore? Perché un collega potrebbe aver spento la scala della finestra, e cosa succede a una connessione se uno dei due lati non la usa?

---

## Diario

Domande numerate, risposte e correzioni di questa lezione.


---

← [Lezione 1](l1-latenzaEFinestra.md) · ↑ [Modulo 19](README.md) · → [Lezione 3](l3-codeEPriorita.md)
