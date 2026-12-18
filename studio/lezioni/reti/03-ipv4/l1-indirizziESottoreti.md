---
tags:
  - lezione
  - reti
aliases:
  - Reti 03.1 — Indirizzi e sottoreti
---
# Reti 03.1 — Indirizzi e sottoreti

Nel modulo 01 `alfa` e `beta` non si parlavano perché stavano in due reti diverse. Qui impari a calcolare dove comincia e dove finisce una rete, leggi a mano un'intestazione IPv4 (con il suo controllo d'errore) e metti fra due reti il primo **router**.

```sh
cd ~/formazione_sou/studio/lab/reti
sudo ./prepara.sh 03 1 && cd palestra/m03/l1
cat dati/variante.txt
```

> [!info] Le ipotesi di tutta la lezione
> - Hai fatto i moduli 01 e 02; il [Capitolo 16](../../../../docs/libro/16-fondamenti-networking.md) spiega il prefisso `/24` e come si legge un indirizzo.
> - I calcoli dei problemi 1 e 2 si fanno **a mano**, su carta; `ipcalc` serve solo a controllare il problema 1 dopo.

## La mappa

| # | Problema | Tipo | Stato |
|---|---|---|---|
| 0 | Previsioni — la tabella delle rotte | Previsioni | — |
| 1 | `risposte.txt` — dove comincia e dove finisce una rete | Risposte | — |
| 2 | `risposte.txt` — un'intestazione IPv4 byte a byte | Byte a byte | — |
| 3 | `p3.sh` — il primo router | Costruisci | — |

---

## Problema 0 — Previsioni

**Situazione.** Ogni pacchetto che esce da una macchina passa da una decisione del kernel: da quale interfaccia esce, e a chi lo consegna. La decisione sta nella **tabella delle rotte**.

> [!info] Il contesto
> **Lo scenario.** «Non raggiungo il server» si risolve spesso leggendo la tabella delle rotte della macchina da cui parti.
> - **Rotta** (dal latino *rupta*, «via aperta rompendo»): una riga «per la rete X, esci da questa interfaccia, eventualmente passando da questo vicino».
> - **Rotta connessa**: quella che il kernel aggiunge da solo quando dai un indirizzo con prefisso a un'interfaccia.
> - **Gateway** («cancello») o **next hop** («prossimo salto»): il router vicino a cui consegnare i pacchetti per una rete lontana. La **rotta di default** (`default`, `0.0.0.0/0`) vale per tutto ciò che non ha una rotta più precisa.
> - **Interfaccia `dummy`** (inglese, «fantoccio»): un'interfaccia finta, senza cavo, che serve solo a portare un indirizzo. Qui la usi per vedere cosa fa il kernel quando dai un indirizzo con prefisso.
> - **`ipcalc`** (*IP calculator*, «calcolatrice IP»): fa i conti delle sottoreti. Pagina `ipcalc(1)`.
>
> **Perché conta.** Il kernel non «cerca» la destinazione: guarda la tabella e sceglie la riga più precisa che la contiene. Se la riga manca, il pacchetto non parte nemmeno.

**Compito.** Per ogni riga scrivi **prima** cosa ti aspetti, poi lanciala.

```sh
sudo ip netns add r
sudo ip netns exec r ip route
sudo ip -n r link add x type dummy
sudo ip -n r addr add 10.9.8.7/22 dev x
sudo ip -n r link set x up
sudo ip netns exec r ip route
sudo ip netns exec r ip route get 10.9.11.1
sudo ip netns exec r ip route get 10.9.12.1
sudo ip netns exec r sysctl net.ipv4.ip_forward
ipcalc 10.9.8.7/22
sudo ip netns del r
```

**Verifica.** A mano, con Claude.

**Dopo.** Quale rete ha scritto il kernel nella rotta connessa, e perché non `10.9.8.7`? Perché `10.9.11.1` ha una strada e `10.9.12.1` no? Cos'è un'interfaccia `dummy` («fantoccio»)? Cosa vuol dire `ip_forward = 0`?

---

## Problema 1 — `risposte.txt`: dove comincia e dove finisce una rete

**Situazione.** Ti danno un indirizzo con il suo prefisso e una rete `/24` da dividere fra quattro uffici di grandezza diversa. Sono i conti che si fanno prima di ogni configurazione statica e a ogni esame di reti.

> [!info] Il contesto
> **Lo scenario.** Si assegna una sottorete a ogni ufficio, a ogni VLAN, a ogni sottorete di un VPC nel cloud. Sprecare indirizzi costa poco in una rete privata, sovrapporre due sottoreti costa moltissimo.
> - **Maschera** (*netmask*): il prefisso scritto come quattro numeri: `/24` è `255.255.255.0`. I bit a 1 indicano la rete.
> - **Indirizzo di rete**: il primo della rete, con tutti i bit della macchina a 0. **Broadcast**: l'ultimo, con tutti i bit della macchina a 1. Nessuno dei due si dà a una macchina.
> - **VLSM** (*Variable Length Subnet Mask*, «maschera a lunghezza variabile»): dividere una rete in sottoreti di misure diverse, ognuna grande quanto serve.
>
> **Perché conta.** Un errore di un bit mette una macchina fuori dalla sua rete, o due uffici nella stessa.

**Compito.** Con l'indirizzo e la rete di `dati/variante.txt`, aggiungi a `risposte.txt`:

| Chiave | Domanda |
|---|---|
| `rete` | L'indirizzo di rete, con il prefisso (`a.b.c.d/p`) |
| `broadcast` | L'indirizzo di broadcast |
| `maschera` | La maschera in forma puntata |
| `primo_host`, `ultimo_host` | Il primo e l'ultimo indirizzo assegnabili a una macchina |
| `numero_host` | Quanti indirizzi assegnabili ci sono |
| `rete_per_N` (quattro righe, una per ogni numero di macchine della variante) | La sottorete per quell'ufficio, con il prefisso |

Per la divisione: si parte dall'inizio della `/24`, si dà la sottorete alla richiesta più grande, poi alla seguente subito dopo, e così via; ogni sottorete è la più piccola che basta.

**Verifica.** `sudo ../../../verifica.sh 03 1 1`

<details><summary>Indizio 1</summary>

Con un prefisso che non è multiplo di 8, un solo ottetto è «spezzato» fra rete e macchina. Quale? Quanti indirizzi contiene un blocco con quel prefisso, e di quanto salta, in quell'ottetto, da una rete alla successiva?

</details>

<details><summary>Indizio 2</summary>

Per la divisione: quanti indirizzi deve avere la sottorete per 33 macchine, contando rete e broadcast? Qual è la potenza di 2 che basta? Che prefisso corrisponde?

</details>

**Dopo.** Controlla con `ipcalc` dopo, non prima. Perché le sottoreti si assegnano dalla più grande alla più piccola? Cosa succederebbe al confine se assegnassi prima la `/30`? Quanti indirizzi restano liberi nella `/24`?

---

## Problema 2 — `risposte.txt`: un'intestazione IPv4 byte a byte

**Situazione.** In `dati/intestazione.txt` ci sono i 20 byte di un'intestazione IPv4. Una scheda di rete sospetta corrompe i pacchetti: devi leggerli e dire se il controllo d'errore torna.

> [!info] Il contesto
> **Lo scenario.** È l'unica volta del lab in cui il controllo si fa a mano, una volta per sempre, per sapere cosa fanno i router a ogni salto.
> - **Intestazione IPv4** (RFC 791, 1981): almeno 20 byte, con versione, lunghezza, identificazione, frammentazione, TTL, protocollo, checksum, sorgente e destinazione.
> - **TTL** (*Time To Live*, «tempo di vita»): un contatore che ogni router diminuisce di 1; a zero il pacchetto si scarta.
> - **Checksum** («somma di controllo»): un numero calcolato dagli altri byte dell'intestazione. Chi riceve rifà il conto; se non torna, il pacchetto è corrotto e si scarta. Si calcola come **somma in complemento a uno** delle parole di 16 bit (RFC 1071).
>
> **Perché conta.** Ogni router cambia il TTL, quindi deve rifare la checksum a ogni salto. Chi sa farla a mano capisce perché IPv6 l'ha tolta.

**Compito.** Aggiungi a `risposte.txt`:

| Chiave | Domanda |
|---|---|
| `versione` | La versione di IP |
| `lunghezza_intestazione` | La lunghezza dell'intestazione, in **byte** |
| `lunghezza_totale` | La lunghezza totale del pacchetto, in byte |
| `identificazione` | Il campo di identificazione, in decimale |
| `non_frammentare` | `si` se il bit DF (*Don't Fragment*) è a 1, altrimenti `no` |
| `ttl` | Il TTL |
| `protocollo` | Il protocollo trasportato: il numero o il nome |
| `sorgente`, `destinazione` | Gli indirizzi, in forma puntata |
| `checksum_valida` | `si` se la checksum scritta nel pacchetto è giusta, altrimenti `no` |
| `checksum_giusta` | La checksum giusta per questa intestazione, in esadecimale (`0x....`) |

La disposizione dei campi è nella RFC 791, sezione 3.1; il metodo della somma nella RFC 1071.

**Verifica.** `sudo ../../../verifica.sh 03 1 2`

<details><summary>Indizio 1</summary>

Il primo byte contiene due campi di 4 bit. Il secondo dei due non conta in byte: in quale unità conta?

</details>

<details><summary>Indizio 2</summary>

Per la checksum: quali parole di 16 bit sommi, e quale lasci fuori (o metti a zero)? Cosa fai con ciò che «trabocca» oltre i 16 bit? E alla fine, cosa vuol dire complemento a uno?

</details>

**Dopo.** Perché un router deve ricalcolare la checksum a ogni salto? Quali campi cambiano, oltre al TTL, quando un router con NAT (modulo 07) riscrive il pacchetto? Perché IPv6 non ha la checksum?

---

## Problema 3 — `p3.sh`: il primo router

**Situazione.** Due uffici, due reti. Vuoi che si parlino attraverso una macchina in mezzo, come nel problema 4 del modulo 01, ma questa volta davvero.

> [!info] Il contesto
> **Lo scenario.** Ogni rete con più di una sottorete ha almeno un router: nel cloud, in ufficio, sul router di casa.
> - **Router** (dall'inglese *route*, «strada»): una macchina che riceve pacchetti non diretti a lei e li manda avanti secondo la sua tabella delle rotte. Linux lo fa se l'**inoltro** (*forwarding*) è acceso.
> - **Salto** (*hop*): ogni router attraversato.
>
> **Perché conta.** Un router senza inoltro scarta tutto in silenzio; una macchina senza gateway non sa nemmeno a chi consegnare. I due errori si confondono, e si distinguono solo guardando i passi uno per uno.

**Compito.** `p3.sh` costruisce da zero questa rete (prefissi in `dati/variante.txt`):

```text
   LAN 1  10.X.1.0/24                      LAN 2  10.X.2.0/24
 +-----------+          +--------------+          +-----------+
 | a         |          | r1           |          | b         |
 | eth0 .10  +----------+ lan1 .1      |          |           |
 +-----------+          |      lan2 .1 +----------+ eth0 .10  |
                        +--------------+          +-----------+
```

- Namespace `a`, `r1`, `b`, con le interfacce e gli indirizzi del disegno, `lo` accesa.
- Il correttore controlla gli indirizzi, che `a` e `b` si raggiungano, e la **strada**: da `a` a `b` si passa da `r1`, e al ritorno pure. La strada la misura con `ping` a TTL crescente.

**Verifica.** `sudo ../../../verifica.sh 03 1 3`

<details><summary>Indizio 1</summary>

Costruisci e prova un pezzo alla volta: `a` raggiunge `r1`? `r1` raggiunge `b`? Poi il passo intero. Quando fallisce, cattura su `r1`: il pacchetto arriva? riparte?

</details>

<details><summary>Indizio 2</summary>

Due cose diverse in due posti diversi: chi dice ad `a` a chi consegnare i pacchetti per la LAN 2? E chi dice al kernel di `r1` di accettare di rilanciare pacchetti non suoi? Lo hai visto nel problema 0: dove si legge, e dove si cambia, per un solo namespace?

</details>

**Dopo.** `r1` ha bisogno di rotte scritte a mano? Perché? Cosa cambia nel TTL e nei MAC di un pacchetto da `a` a `b` mentre attraversa `r1`? Cattura su `lan1` e `lan2` e confronta.

---

## Diario

Domande numerate, risposte e correzioni di questa lezione.


---

↑ [Modulo 03](README.md) · → [Lezione 2](l2-instradare.md)
