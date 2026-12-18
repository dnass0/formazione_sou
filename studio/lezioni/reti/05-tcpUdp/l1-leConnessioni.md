---
tags:
  - lezione
  - reti
aliases:
  - Reti 05.1 — Le connessioni
---
# Reti 05.1 — Le connessioni

IP porta i pacchetti da una macchina all'altra; il **trasporto** li porta da un programma all'altro. Qui guardi una connessione TCP dall'apertura alla chiusura, leggi chi ascolta e chi è collegato con `ss`, e distingui una porta aperta, una chiusa e una filtrata dal solo comportamento sul filo.

```sh
cd ~/formazione_sou/studio/lab/reti
sudo ./prepara.sh 05 1 && cd palestra/m05/l1
cat dati/variante.txt
```

> [!info] Le ipotesi di tutta la lezione
> - Hai fatto i moduli 01-03; il [Capitolo 16](../../../../docs/libro/16-fondamenti-networking.md) spiega porte, socket e indirizzo di ascolto.
> - `prepara.sh` lascia accesa una coppia `client` – `server` con alcuni servizi, per i problemi 2 e 3. Il problema 1 la cancella: rilancia `prepara.sh` con lo stesso seme.
> - `ncat` (dal pacchetto `nmap-ncat`) è il `nc` di Rocky: apre connessioni e ascolta su porte. Pagina `ncat(1)`.

## La mappa

| # | Problema | Tipo | Stato |
|---|---|---|---|
| 0 | Previsioni — chi ascolta, chi è collegato | Previsioni | — |
| 1 | `previsione.txt` — una connessione dall'inizio alla fine | Previsione del filo | — |
| 2 | `risposte.txt` — leggere i socket | Risposte | — |
| 3 | `risposte.txt` — aperta, chiusa, scartata, rifiutata | Risposte | — |

---

## Problema 0 — Previsioni

**Situazione.** Prima di guardare i segmenti, guardi i socket: chi aspetta connessioni e chi ne ha una aperta.

> [!info] Il contesto
> **Lo scenario.** «Il servizio è partito ma non risponde»: la prima domanda è se sta davvero ascoltando, e su quale indirizzo.
> - **Socket** (inglese, «presa»): l'oggetto del kernel con cui un programma usa la rete; ha un indirizzo e una porta locali e, se è collegato, quelli dell'altra parte.
> - **`ss`** (*socket statistics*): mostra i socket del kernel. Pagina `ss(8)`.
> - **TCP** (*Transmission Control Protocol*, RFC 9293): consegna in ordine e senza perdite, dopo aver aperto una connessione. **UDP** (*User Datagram Protocol*, RFC 768): manda messaggi singoli, senza connessione e senza garanzie.
>
> **Perché conta.** Un servizio in ascolto su `127.0.0.1` funziona dalla macchina stessa e da nessun'altra: con `curl` in locale sembra tutto a posto.

**Compito.** Per ogni riga scrivi **prima** cosa ti aspetti, poi lanciala. Le due righe con `sleep 300 |` tengono aperto per cinque minuti lo standard input di `ncat` (così non si chiude da solo) e lo lanciano in sottofondo (`&`): la shell torna subito al prompt mentre `ncat` resta vivo.

```sh
sudo ip netns add t; sudo ip -n t link set lo up
sudo ip netns exec t ss -tln
sleep 300 | sudo ip netns exec t ncat -l 127.0.0.1 7000 &
sudo ip netns exec t ss -tlnp
sleep 300 | sudo ip netns exec t ncat 127.0.0.1 7000 &
sudo ip netns exec t ss -tn
sudo ip netns exec t ncat 127.0.0.1 7001 </dev/null; echo $?
sudo ip netns exec t ss -uln
sudo ip netns pids t
sudo ip netns pids t | sudo xargs kill; sudo ip netns del t
```

**Verifica.** A mano, con Claude.

**Dopo.** Che porta ha il client, e chi l'ha scelta? Nell'uscita di `ss -tn` la connessione compare due volte: perché? Perché il socket in ascolto e quello collegato del server hanno la stessa porta locale ma sono due socket diversi? Che errore dà la connessione a `7001`, e chi lo produce? Cosa elenca `ip netns pids`, e perché i processi vanno fermati prima di cancellare il namespace?

---

## Problema 1 — `previsione.txt`: una connessione dall'inizio alla fine

**Situazione.** Il kit mette `client` e `server` su un cavo. Il client apre una connessione TCP alla porta del servizio, manda `ciao` e una riga nuova, aspetta un attimo, chiude il suo verso di scrittura e legge finché il server non chiude; il server, quando vede che il client ha finito, aspetta un attimo e chiude anche lui. Poi il client prova la porta chiusa (porte in `dati/variante.txt`). Prima di guardare, scrivi ogni segmento TCP che passerà.

> [!info] Il contesto
> **Lo scenario.** Capire l'apertura e la chiusura di TCP serve a leggere ogni problema di connessione: timeout, connessioni appese, server che rifiutano, socket in `TIME-WAIT` a migliaia.
> - **Segmento**: l'unità di TCP, dentro un pacchetto IP.
> - **Flag** («bandierine»): bit dell'intestazione TCP che dicono cosa fa il segmento: **SYN** (*synchronize*, apro e annuncio il mio numero di sequenza), **ACK** (*acknowledgement*, «ricevuta»), **PSH** (*push*, consegna subito questi dati), **FIN** (*finish*, ho finito di scrivere), **RST** (*reset*, rifiuto o interrompo).
> - **Handshake a tre vie** («stretta di mano»): i tre segmenti con cui si apre una connessione.
>
> **Perché conta.** Chi sa quali segmenti devono passare riconosce subito quello che manca: un SYN senza risposta è un filtro, un RST è un rifiuto.

**Compito.** In `previsione.txt` una riga per segmento, nell'ordine:

```text
DA A FLAG
```

- `DA` e `A` sono `client` o `server`.
- `FLAG` è l'insieme dei flag accesi, scritti in quest'ordine e uniti da `-`: `SYN`, `FIN`, `RST`, `PSH`, `ACK`. Per esempio `SYN-ACK` o `PSH-ACK`; un segmento con il solo ACK è `ACK`.

Il correttore cattura sul server e confronta solo chi parla e i flag.

**Verifica.** `sudo ../../../verifica.sh 05 1 1`

<details><summary>Indizio 1</summary>

Ogni dato e ogni FIN «consuma» un numero di sequenza e va confermato con un ACK. Chi conferma i dati del client? Chi conferma il FIN del client, e chi quello del server?

</details>

<details><summary>Indizio 2</summary>

Dopo il primo SYN, quasi ogni segmento ha l'ACK acceso: perché? E alla porta chiusa, cosa risponde il kernel del server se nessun programma ascolta?

</details>

**Dopo.** Perché la chiusura richiede quattro segmenti e l'apertura tre? In quale stato resta il client dopo l'ultimo ACK, e per quanto (`ss -tan`)? Cosa sarebbe cambiato se il server avesse chiuso senza aspettare?

---

## Problema 2 — `risposte.txt`: leggere i socket

**Situazione.** Sul server della rete accesa girano alcuni servizi, e il client ha una connessione aperta con uno di loro. Devi descriverli senza leggere come sono stati lanciati.

> [!info] Il contesto
> **Lo scenario.** Un audit di sicurezza chiede: cosa ascolta questa macchina, su quali indirizzi, e chi è collegato?
> - **Indirizzo di ascolto**: `0.0.0.0` vuol dire «tutti gli indirizzi della macchina», `127.0.0.1` «solo da me stesso».
> - **Coda di ascolto** (*backlog*): quante connessioni già aperte dal kernel possono aspettare che il programma le prenda.
> - **Porta effimera** («di breve durata»): la porta che il kernel sceglie per il lato client di una connessione.
>
> **Perché conta.** Una porta aperta che nessuno sa spiegare è un rischio; una coda di ascolto troppo corta fa perdere connessioni sotto carico.

**Compito.** Aggiungi a `risposte.txt` (il numero `P` della terza chiave è la porta del servizio su cui il client è collegato):

| Chiave | Domanda |
|---|---|
| `porta_solo_locale` | La porta TCP su cui il server ascolta solo per se stesso |
| `porta_udp` | La porta UDP su cui il server ascolta |
| `coda_di_ascolto_P` | La lunghezza massima della coda di ascolto del servizio sulla porta `P` |
| `porta_effimera_client` | La porta locale del client nella connessione stabilita |

**Verifica.** `sudo ../../../verifica.sh 05 1 2`

<details><summary>Indizio 1</summary>

`ss` mostra di default solo una parte dei socket. In `man ss`, quali scelte chiedono quelli in ascolto, solo TCP o solo UDP, e i numeri al posto dei nomi?

</details>

<details><summary>Indizio 2</summary>

Per i socket in ascolto le colonne `Recv-Q` e `Send-Q` non vogliono dire ciò che dice il nome: un socket in ascolto non manda dati. Nelle Previsioni il servizio di `ncat` in ascolto mostrava un numero in `Send-Q`: cosa potrebbe contare? Cerca la parola *backlog* in `man 2 listen`.

</details>

**Dopo.** Cosa vedresti in `Recv-Q` di un socket in ascolto se il programma smettesse di accettare connessioni? Perché dal client `ss` non mostra i servizi del server?

---

## Problema 3 — `risposte.txt`: aperta, chiusa, scartata, rifiutata

**Situazione.** Dal client provi quattro porte TCP del server (in `dati/variante.txt`). Ognuna si comporta in modo diverso: una accetta, una rifiuta con un segmento TCP, una non risponde affatto, una risponde con un messaggio ICMP.

> [!info] Il contesto
> **Lo scenario.** È ciò che fa uno scanner di porte come `nmap` (*Network Mapper*, «cartografo della rete»), e il tuo port scanner dello Step 5: dal comportamento deduce cosa c'è dall'altra parte.
> - **Aperta**: un programma ascolta. **Chiusa**: nessuno ascolta, il kernel risponde con RST. **Scartata** (*drop*): un filtro butta il SYN senza dire niente. **Rifiutata** (*reject*): un filtro risponde con un messaggio ICMP di errore.
>
> **Perché conta.** Un timeout porta a cercare un firewall, un RST un servizio spento: scambiarli fa perdere ore.

**Compito.** Per ogni porta `N` aggiungi a `risposte.txt` una riga `porta_N: X`, con `X` uno fra `aperta`, `chiusa`, `scartata`, `rifiutata`. Misuralo dal client, senza leggere la configurazione del server.

**Verifica.** `sudo ../../../verifica.sh 05 1 3`

<details><summary>Indizio 1</summary>

Prova ogni porta con `ncat` e guarda quanto tempo ci mette e cosa stampa. Poi cattura sul client mentre provi: cosa torna, per ognuna?

</details>

**Dopo.** Perché un attaccante preferisce trovare porte «scartate» invece che «rifiutate»? Come si comporterebbero le stesse quattro porte in UDP? Prova a ragionarci, poi a misurarlo.

---

## Diario

Domande numerate, risposte e correzioni di questa lezione.


---

↑ [Modulo 05](README.md) · → [Lezione 2](l2-serviziEIntestazioni.md)
