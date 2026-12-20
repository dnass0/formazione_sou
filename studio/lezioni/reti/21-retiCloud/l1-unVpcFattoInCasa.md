---
tags:
  - lezione
  - reti
aliases:
  - Reti 21.1 — Un VPC fatto in casa
---
# Reti 21.1 — Un VPC fatto in casa

Un **VPC** (*Virtual Private Cloud*, «nuvola privata virtuale») di AWS è una rete come quelle del lab, con altri nomi: sottoreti, tabelle di instradamento, internet gateway, NAT gateway. Qui lo ricostruisci con i namespace, pezzo per pezzo, per vedere cosa fa davvero ogni nome della console di AWS; poi ripari il VPC di un collega.

```sh
cd ~/formazione_sou/studio/lab/reti
sudo ./prepara.sh 21 1 && cd palestra/m21/l1
cat dati/variante.txt
```

> [!info] Le ipotesi di tutta la lezione
> - Hai fatto i moduli 03 (instradamento), 07 (NAT) e 14 (nftables).
> - Il VPC è `10.X.0.0/16`, con una **sottorete pubblica** (`10.X.1.0/24`: l'istanza `web` e il NAT gateway) e una **privata** (`10.X.2.0/24`: l'istanza `db`). In AWS ogni sottorete vive in una zona di disponibilità (*Availability Zone*, un data center); qui ce n'è una sola.
> - **Il router del VPC** (`vpc`): in AWS non si vede, ma c'è. Risponde al primo indirizzo di ogni sottorete (`.1`) e sceglie la strada con la **tabella di instradamento** associata alla sottorete da cui arriva il pacchetto. In Linux questa scelta si fa con le **regole di instradamento** (`ip rule`, pagina `ip-rule(8)`): una regola dice «per i pacchetti che vengono da questa rete, usa quella tabella».
> - **Internet gateway** (`igw`): la porta del VPC verso internet. Un'istanza con un indirizzo pubblico (in AWS un **Elastic IP**) non lo vede sulla sua scheda: ha solo l'indirizzo privato, e l'internet gateway traduce uno a uno, in entrata e in uscita.
> - **NAT gateway** (`natgw`): sta nella sottorete pubblica, con un suo Elastic IP; fa uscire su internet le istanze private, come il router di casa del modulo 07, ma non le rende raggiungibili da fuori.
> - Su internet (`inet`) c'è un sito, `203.0.113.80`, e un utente, `utente` (`203.0.113.50`). Gli Elastic IP della variante sono nel blocco `198.51.100.0/24`, che `inet` manda all'internet gateway.
> - In `web` e su `inet` gira il servizio del kit (`dati/servizio.sh`): risponde con il nome del namespace e con l'indirizzo di chi gli parla.

```text
                         +------+   utente 203.0.113.50
                         | inet |-- sito   203.0.113.80
                         +--+---+
                            | 100.64.0.0/30
                         +--+--+  Elastic IP: web, natgw
                         | igw |  (traduzione uno a uno)
                         +--+--+
                            | 10.X.255.0/30
   VPC 10.X.0.0/16       +--+--+
  .......................| vpc |..........................
  :  pubblica           +-+---+-+          privata      :
  :  10.X.1.0/24          |     |          10.X.2.0/24   :
  :  +-----+  +-------+   |     |          +----+        :
  :  | web |  | natgw |---+     +----------| db |        :
  :  +-----+  +-------+   (ponti pub e priv dentro vpc)  :
  :  .10       .20                          .10          :
  :.......................................................:
```

## La mappa

| # | Problema | Tipo | Stato |
|---|---|---|---|
| 0 | Previsioni — il VPC delle Previsioni | Previsioni | — |
| 1 | `p1.sh` — il VPC | Costruisci | — |
| 2 | Il VPC del collega (due guasti) | Guasto | — |

---

## Problema 0 — Previsioni

**Situazione.** Accendi la rete delle Previsioni con il comando di `dati/variante.txt`: il VPC del disegno, con i servizi accesi in `web` e su `inet`. Al posto di `X`, `EIPW` ed `EIPN` metti i valori della variante.

> [!info] Il contesto
> **Lo scenario.** «L'istanza nella sottorete privata non scarica gli aggiornamenti», «il sito non si raggiunge da fuori»: in un VPC la risposta è quasi sempre in una tabella di instradamento, in un'associazione o in un gateway.
> - **Tabella di instradamento** (*route table*) e **associazione** (*association*): una sottorete usa la tabella a cui è associata. Una sottorete è «pubblica» solo perché la sua tabella manda `0.0.0.0/0` all'internet gateway, non per un'impostazione sua.
> - **Elastic IP**: un indirizzo pubblico fisso, che il conto tiene finché non lo rilascia e che si assegna a un'istanza o a un NAT gateway.
>
> **Perché conta.** L'esame ANS-C01 di AWS e il lavoro di tutti i giorni nel cloud chiedono di leggere un VPC come una rete: da dove esce un pacchetto, con quale indirizzo, chi lo può raggiungere.

**Compito.** Per ogni riga scrivi **prima** cosa ti aspetti, poi lanciala.

```sh
sudo ip -n vpc rule                                    # quali regole sceglie il router del VPC?
sudo ip -n vpc route show table 101; sudo ip -n vpc route show table 102   # le due tabelle: dove manda internet ognuna?
sudo ip -n web addr show dev eth0                      # web ha il suo Elastic IP?
sudo ip netns exec web curl -s http://203.0.113.80/    # il sito con quale indirizzo vede web?
sudo ip netns exec db curl -s http://203.0.113.80/     # e db?
sudo ip netns exec utente curl -s http://EIPW/         # l'utente raggiunge web?
sudo ip netns exec utente ping -c1 -W1 10.X.2.10       # e db?
sudo ip netns exec igw nft list ruleset                # chi traduce, e cosa?
sudo ip netns exec natgw nft list ruleset
```

**Verifica.** A mano, con Claude.

**Dopo.** Perché `web` non vede il suo Elastic IP sulla scheda, e cosa vuol dire per un programma che deve sapere il proprio indirizzo pubblico? Il NAT gateway sta nella sottorete pubblica: perché non potrebbe stare in quella privata? Perché l'utente non può raggiungere `db` nemmeno conoscendone l'indirizzo?

---

## Problema 1 — `p1.sh`: il VPC

**Situazione.** Costruisci il VPC del disegno da zero, come lo descriverebbe la console di AWS: due sottoreti, due tabelle di instradamento, un internet gateway, un NAT gateway, due Elastic IP.

> [!info] Il contesto
> **Lo scenario.** È il primo VPC di ogni progetto nel cloud: un livello pubblico con i bilanciatori e le macchine raggiungibili, uno privato con i database, che escono solo per gli aggiornamenti.
>
> **Perché conta.** Scritto con i namespace, ogni pezzo del VPC diventa una regola che conosci: quando la console di AWS dice «Blackhole» o «Local», sai cosa c'è sotto.

**Compito.** `p1.sh` costruisce da zero la rete del disegno, con il prefisso `10.X` e gli Elastic IP della variante:

- in `vpc` i ponti delle due sottoreti, con `10.X.1.1/24` e `10.X.2.1/24`; `web` (`10.X.1.10`), `natgw` (`10.X.1.20`) e `db` (`10.X.2.10`) attaccati alla loro sottorete, con l'uscita verso il `.1`;
- una tabella di instradamento per sottorete, scelta con una regola dalla sottorete di partenza: la pubblica manda internet all'internet gateway, la privata al NAT gateway; tutte e due conoscono le due sottoreti;
- l'internet gateway: traduce uno a uno l'Elastic IP di `web` e quello di `natgw`, in entrata e in uscita;
- il NAT gateway: fa uscire con il suo indirizzo le connessioni della sottorete privata;
- `inet` con il sito `203.0.113.80` e l'utente `203.0.113.50` come nel disegno; `inet` conosce solo il blocco degli Elastic IP, non il VPC.

Il correttore controlla le regole del router del VPC; accende il servizio del kit in `web` e su `inet`; controlla che `web` esca su internet con il suo Elastic IP e `db` con quello del NAT gateway, che l'utente raggiunga `web` dal suo Elastic IP e non raggiunga `db`, e che nessuna istanza abbia un Elastic IP sulle sue schede.

**Verifica.** `sudo ../../../verifica.sh 21 1 1`

<details><summary>Indizio 1</summary>

Comincia dalla sottorete pubblica e dall'internet gateway, senza la privata: `web` raggiunge il sito? Con quale indirizzo lo vede il sito? Poi aggiungi il resto.

</details>

<details><summary>Indizio 2</summary>

Un router Linux ha una tabella sola, la `main`; altre tabelle si creano dando un numero alle rotte. Cosa sceglie quale tabella usare, e in base a cosa? Cerca in `ip-rule(8)`.

</details>

<details><summary>Indizio 3</summary>

Il pacchetto di `db` esce dal NAT gateway e torna nel router del VPC: con quale sorgente, e quindi con quale tabella? E la risposta del sito, che strada fa per tornare a `db`?

</details>

**Dopo.** In AWS il traffico fra due istanze della stessa sottorete passa dal router del VPC? E nel tuo? Cosa costerebbe, in AWS, il NAT gateway di questo problema, acceso un mese intero? (Cerca il prezzo del NAT gateway nella pagina dei prezzi di Amazon VPC.)

---

## Problema 2 — Il VPC del collega

**Situazione.** Accendi la rete del guasto con il comando di `dati/variante.txt`: il VPC di un collega, che doveva essere come il tuo del problema 1. Qualcosa non va. Sono cambiate **due** cose.

> [!info] Il contesto
> **Lo scenario.** Nella console di AWS un VPC si costruisce a colpi di clic: un'associazione dimenticata, una rotta copiata dalla tabella sbagliata, un Elastic IP staccato. Niente errori, solo traffico che non passa.
>
> **Perché conta.** Gli strumenti di AWS (*Reachability Analyzer*, i *flow log*) dicono dove si ferma un pacchetto; qui li sostituisci con `ip rule`, `ip route`, `nft` e le prove a mano.

**Compito.**

1. Trova le due cose cambiate e scrivile in `risposte.txt` con la chiave `cause:`, separate da uno spazio. Scegli fra:
   - `eip`: l'internet gateway non traduce in entrata l'Elastic IP di `web`;
   - `nat`: il NAT gateway non traduce le connessioni della sottorete privata;
   - `rotte`: la tabella della sottorete privata manda internet nel posto sbagliato;
   - `associazione`: una sottorete usa la tabella dell'altra.
2. Riparale sul posto, senza rifare la rete.

Il correttore controlla le cause e che la rete sia ancora quella del kit, poi rifà i controlli del problema 1 sul traffico.

**Verifica.** `sudo ../../../verifica.sh 21 1 2`

<details><summary>Indizio 1</summary>

Prova le tre strade una alla volta: `web` verso il sito, `db` verso il sito, l'utente verso `web`. Per ogni strada che non va, chi è il primo a non fare ciò che dovrebbe? Un ping con il TTL che cresce (modulo 03) dice fin dove arriva un pacchetto.

</details>

**Dopo.** Uno dei guasti può nasconderne un altro: quale coppia, e perché ripararne uno fa comparire l'altro?

---

## Diario

Domande numerate, risposte e correzioni di questa lezione.


---

↑ [Modulo 21](README.md) · → [Lezione 2](l2-securityGroupENacl.md)
