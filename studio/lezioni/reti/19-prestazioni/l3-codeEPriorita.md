---
tags:
  - lezione
  - reti
aliases:
  - Reti 19.3 — Code e priorità
---
# Reti 19.3 — Code e priorità

Quando un collegamento è pieno, i pacchetti aspettano in una coda. Una coda lunga fa arrivare tardi tutti i pacchetti (*bufferbloat*); una coda sola fa aspettare la videochiamata dietro il backup. La **QoS** (*Quality of Service*, «qualità del servizio») mette ordine: riconosce il traffico, lo marca, gli dà una banda garantita. Qui con HTB e DSCP.

```sh
cd ~/formazione_sou/studio/lab/reti
sudo ./prepara.sh 19 3 && cd palestra/m19/l3
cat dati/variante.txt
```

> [!info] Le ipotesi di tutta la lezione
> - Hai fatto la lezione 1 e il modulo 14 (nftables). La rete è la stessa (`cli` – `r` – `srv`); fra `r` e `cli` c'è un collegamento da 10 Mbit/s, che `r` simula sulla sua interfaccia `cli`.
> - **HTB** (*Hierarchy Token Bucket*, «secchio di gettoni gerarchico»): una coda di `tc` con un albero di **classi**. Ogni classe ha una banda garantita (`rate`) e un tetto (`ceil`); la banda che una classe non usa viene prestata alle altre, prima a quelle con il numero di priorità più basso. Ogni classe foglia ha la sua coda. Le pagine sono `tc-htb(8)` e `tc-u32(8)` (il filtro che sceglie la classe di un pacchetto guardando i suoi byte).
> - **Burst** («raffica») e **cburst** (la `c` sta per `ceil`): quanti byte una classe può mandare tutti insieme prima di dover aspettare. HTB riempie il secchio di gettoni di ogni classe alla velocità `rate` (e un secondo secchio alla velocità `ceil`); un pacchetto esce solo se ci sono gettoni per i suoi byte, e i gettoni che non entrano nel secchio sono persi. `burst` e `cburst` sono la grandezza dei due secchi. Quando il secchio è vuoto, HTB si fa svegliare da un timer: in una VM il timer può arrivare in ritardo di 10-20 ms, e con i secchi predefiniti (poco più di un pacchetto) la classe non riesce a dare la sua banda. In 20 ms, a 10 Mbit/s, passano 25 KB: per questo qui tutte le classi hanno `burst 32k cburst 32k`.
> - **DSCP** (*Differentiated Services Code Point*, «punto di codice dei servizi differenziati», RFC 2474): sei bit dell'intestazione IP, nel byte che una volta si chiamava TOS (*Type of Service*), che dicono come trattare un pacchetto. I sei bit sono i più alti del byte; i due più bassi servono ad altro. **EF** (*Expedited Forwarding*, «inoltro accelerato», RFC 3246) vale 46 ed è il valore della voce e del video.
> - `dati/prova.sh` è la prova del correttore: il backup (otto connessioni TCP da `srv` a `cli`, per 9 secondi) e, nel mezzo, per 5 secondi, due flussi UDP da 2 Mbit/s verso `cli`: la videochiamata sulla porta 5004, che parte senza marcatura, e un flusso sulla porta 5006 già marcato EF da chi lo manda. Stampa i Mbit/s del backup e, per le due porte, le perdite (in pacchetti per mille) e il ritardo sotto cui arriva il 95% dei pacchetti, in millisecondi. Una prova sola, in una VM, può uscire male per caso: il correttore la ripete fino a tre volte e tiene la migliore.

## La mappa

| # | Problema | Tipo | Stato |
|---|---|---|---|
| 0 | Previsioni — la coda che si allunga | Previsioni | — |
| 1 | `p1.sh` — la videochiamata davanti al backup | Costruisci | — |
| 2 | La QoS del collega (due guasti) | Guasto | — |

---

## Problema 0 — Previsioni

**Situazione.** Accendi la rete delle Previsioni con il comando di `dati/variante.txt`: il collegamento da 10 Mbit/s fra `r` e `cli` è una classe HTB sola, con la coda che HTB dà a ogni classe (lunga quanto quella della scheda, mille pacchetti). Guardi il ritardo a collegamento vuoto e pieno. Al posto di `X` metti il numero della variante.

> [!info] Il contesto
> **Lo scenario.** «Quando parte il backup, le telefonate gracchiano»: in un ufficio con una linea sola, è la lamentela più comune.
> - **Coda** e **qdisc** (*queueing discipline*, «disciplina della coda»): i pacchetti che aspettano di uscire da un'interfaccia, e le regole con cui il kernel li ordina e li scarta.
> - **Bufferbloat** («gonfiore dei buffer»): code troppo lunghe che, sotto carico, aggiungono centinaia di millisecondi a ogni pacchetto. TCP le riempie sempre, perché rallenta solo quando perde.
> - **fq_codel** (*Fair Queuing with Controlled Delay*, RFC 8290): una coda per flusso, servite a turno, e scarti quando un pacchetto aspetta troppo. È la coda predefinita di Rocky 9.
>
> **Perché conta.** Il ritardo sotto carico, non la banda, decide se una videochiamata funziona. Misurarlo è il primo passo di ogni lavoro sulla QoS.

**Compito.** Per ogni riga scrivi **prima** cosa ti aspetti, poi lanciala.

```sh
sudo ip netns exec r tc -s class show dev cli              # quale classe? quanti byte, quanti pacchetti in coda?
sudo ip netns exec cli ping -c3 10.X.91.10                 # che RTT, a collegamento vuoto?
sudo ip netns exec srv iperf3 -s -D
sudo ip netns exec cli iperf3 -c 10.X.91.10 -R -P 8 -t 15 >/dev/null & sleep 5; sudo ip netns exec cli ping -c3 10.X.91.10; sudo ip netns exec r tc -s qdisc show dev cli; wait
                                                           # durante il backup: che RTT? quanti pacchetti aspettano (backlog)?
sudo bash dati/prova.sh                                    # la prova del correttore: come va la videochiamata?
sudo ip netns exec r tc qdisc add dev cli parent 1:1 handle 10: fq_codel
sudo bash dati/prova.sh                                    # e con una coda per flusso?
```

**Verifica.** A mano, con Claude.

**Dopo.** Quanto ritardo aggiunge una coda di mille pacchetti da 1500 byte su 10 Mbit/s? Con fq_codel la videochiamata non aspetta più: cosa perde, e perché? (Quanti flussi si dividono i 10 Mbit/s, e quanto chiede la videochiamata?) Cosa serve in più?

---

## Problema 1 — `p1.sh`: la videochiamata davanti al backup

**Situazione.** L'ufficio dietro `cli` fa videochiamate (UDP verso la porta 5004) mentre `srv` gli manda il backup. La videochiamata deve passare sempre, senza perdite e senza ritardo; il backup deve usare tutto il resto. Anche altri apparecchi della rete marcano già EF il loro traffico in tempo reale, e devono passare come la videochiamata.

> [!info] Il contesto
> **Lo scenario.** È la QoS di quasi ogni azienda: chi manda marca (o il primo router marca per lui), e i router lungo la strada si fidano della marcatura invece di guardare porte e indirizzi.
> - **Marcatura**: scrivere il DSCP nei pacchetti; in Linux lo fa nftables, nel namespace di chi manda.
> - **Classificazione**: decidere in quale classe va un pacchetto; con HTB lo fa un filtro di `tc`, che può guardare qualunque byte dell'intestazione.
> - **Classe predefinita**: dove HTB mette i pacchetti che nessun filtro ha preso.
>
> **Perché conta.** Una QoS che riconosce il traffico dalla porta va rifatta a ogni applicazione nuova; una che legge il DSCP vale per tutte.

**Compito.** `p1.sh` costruisce da zero la rete della lezione 1, con il prefisso `10.X` della variante, e:

- in `srv`, marca EF i pacchetti UDP verso la porta 5004;
- in `r`, sull'interfaccia `cli`, un albero HTB con una classe radice da 10 Mbit/s (garantiti e tetto), e sotto di lei una classe per il traffico EF, con 5 Mbit/s garantiti fino a 10 e la priorità sull'altra, e una classe predefinita per tutto il resto, con 5 Mbit/s garantiti fino a 10; tutte e tre con `burst` e `cburst` di 32 KB;
- sotto la classe predefinita, una coda `fq_codel` al posto di quella che HTB dà da sé;
- in `r`, il traffico va nella classe EF se il suo DSCP è EF, qualunque sia la porta.

Il correttore controlla il tetto di 10 Mbit/s fra `r` e `cli` e i burst delle classi, poi lancia la prova di `dati/prova.sh`, fino a tre volte, tenendo la migliore: il backup deve fare almeno 5 Mbit/s, e tutti e due i flussi video al massimo 10 pacchetti persi su mille, con il 95% dei pacchetti sotto i 30 ms.

**Verifica.** `sudo ../../../verifica.sh 19 3 1`

<details><summary>Indizio 1</summary>

Nelle Previsioni la videochiamata aspettava dietro il backup: in quale coda? Quante code servono, e chi decide in quale va un pacchetto?

</details>

<details><summary>Indizio 2</summary>

`srv` marca, `r` riconosce. In quale byte dell'intestazione IP sta il DSCP, e quanto vale quel byte per EF, con i due bit bassi a zero? Come lo guarda un filtro `u32`?

</details>

<details><summary>Indizio 3</summary>

Il video perde ancora, e `tc -s class show` dice che i suoi pacchetti sono nella classe giusta? Quanto chiede, in tutto, il traffico marcato EF, e quanto gli è garantito? La priorità di HTB, esattamente, a cosa serve?

</details>

**Dopo.** Cosa succede se un utente marca EF il suo backup? (Per questo i router di confine riscrivono il DSCP di chi arriva da fuori.) Perché la classe EF ha un tetto, se ha già la priorità? Togli `fq_codel` dalla classe del backup e rifai la prova: `tc -s class show` dice che il collegamento è ancora pieno, ma quanto fa il backup? Dove finiscono gli altri byte?

---

## Problema 2 — La QoS del collega

**Situazione.** Accendi la rete del guasto con il comando di `dati/variante.txt`: la QoS di un collega, che doveva fare come la tua del problema 1 (marcatura in `srv`; in `r` l'albero HTB, con `burst` e `cburst` di 32 KB in ogni classe e `fq_codel` sotto quella predefinita). Le videochiamate gracchiano ancora. Sono cambiate **due** cose.

> [!info] Il contesto
> **Lo scenario.** Una QoS si rompe in silenzio: niente errori, solo una classe che non riceve niente o un filtro che non prende niente. I contatori di `tc` e di nftables dicono dove passano davvero i pacchetti.
>
> **Perché conta.** Chi legge i contatori trova il guasto in un minuto; chi rilegge la configurazione a occhio, di solito, no.

**Compito.**

1. Trova le due cose cambiate e scrivile in `risposte.txt` con la chiave `cause:`, separate da uno spazio. Scegli fra:
   - `marcatura`: `srv` marca la videochiamata con un valore diverso da EF;
   - `filtro`: il filtro di `r` cerca un valore diverso da EF;
   - `garanzia`: la classe EF ha troppa poca banda;
   - `predefinita`: il traffico che nessun filtro prende finisce nella classe sbagliata.
2. Riparale sul posto, senza rifare la rete: si possono cambiare le regole e le code di `srv` e di `r`.

Il correttore controlla le cause e che la rete sia ancora quella del kit, poi lancia la prova di `dati/prova.sh` con le stesse soglie del problema 1.

**Verifica.** `sudo ../../../verifica.sh 19 3 2`

<details><summary>Indizio 1</summary>

`dati/prova.sh`: soffrono tutti e due i flussi video, o solo la videochiamata della porta 5004? Poi i contatori: `tc -s class show` e `tc -s filter show` in `r`, `nft list ruleset` in `srv`. Dove passano i byte?

</details>

<details><summary>Indizio 2</summary>

Una modifica a una coda di `tc` viene rifiutata? Non tutto si può cambiare al volo: cosa puoi cancellare e rifare, senza toccare la rete?

</details>

**Dopo.** Quale guasto colpisce solo la videochiamata di `srv` e non il flusso già marcato? Come lo vedresti con `tcpdump -v` sul cavo fra `r` e `cli`?

---

## Diario

Domande numerate, risposte e correzioni di questa lezione.


---

← [Lezione 2](l2-congestione.md) · ↑ [Modulo 19](README.md) · → [Modulo 20](../20-containerKubernetes/README.md)
