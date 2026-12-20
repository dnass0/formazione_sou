---
tags:
  - lezione
  - reti
aliases:
  - Reti 24.1 — Flussi e contatori
---
# Reti 24.1 — Flussi e contatori

Stanotte la banda verso internet è finita, e stamattina tutti chiedono chi è stato. Per rispondere servono due tipi di dati: i **flussi**, che dicono chi ha parlato con chi e quanto, e i **contatori** delle interfacce, che dicono quanto è passato da ogni porta. Qui leggi una notte di flow log di una VPC, poi scrivi il programma che espone i contatori di un router a un sistema di monitoraggio.

```sh
cd ~/formazione_sou/studio/lab/reti
sudo ./prepara.sh 24 1 && cd palestra/m24/l1
cat dati/variante.txt
```

> [!info] Le ipotesi di tutta la lezione
> - Hai fatto i moduli 19 (contatori di `ss` e `nstat`), 21 (la VPC di AWS) e 23 (Python, HTTP con `urllib`), e il lab di scripting (`awk`, `sort`).
> - **La rete** (accesa da `--prova` per le Previsioni, dal correttore per il problema 2): `cli` (`10.X.24.20`) - `r` - `srv` (`10.X.25.10`); `r` è il router, con le interfacce `lan` (verso `cli`), `dmz` (verso `srv`) e `gest` (verso `mon`, `10.X.26.20`, la macchina del monitoraggio).
> - **`dati/flussi.log`**: i flow log di una VPC di AWS (`10.0.0.0/16`) dalle 00:00 alle 06:00 UTC del 19/12/2026, nel formato predefinito (versione 2), con la riga dei nomi delle colonne in cima.
> - Tutte le ore sono UTC (*Coordinated Universal Time*, il tempo coordinato universale, senza fuso).

## La mappa

| # | Problema | Tipo | Stato |
|---|---|---|---|
| 0 | Previsioni — contatori del kernel, un record di flusso | Previsioni | — |
| 1 | `risposte.txt` — chi ha consumato la banda stanotte | Risposte | — |
| 2 | `p2.py` — un esportatore di metriche | Costruisci | — |

---

## Problema 0 — Previsioni

**Situazione.** Accendi la rete delle Previsioni con il comando di `dati/variante.txt`. Al posto di `X` metti il numero della variante.

> [!info] Il contesto
> **Lo scenario.** Ogni interfaccia di rete conta, dall'accensione, i pacchetti e i byte che riceve (*RX*, *receive*) e che trasmette (*TX*, *transmit*), e quelli che scarta. Sono i numeri più vecchi e più affidabili del monitoraggio: da trent'anni i sistemi li leggono a intervalli e ne ricavano i grafici del traffico.
> - **Contatore** (*counter*): un numero che cresce e basta, e torna a zero solo quando la macchina si riavvia o quando arriva al massimo che può contenere (fa «il giro»). La velocità si ricava da due letture: la differenza divisa per il tempo.
> - **SNMP** (*Simple Network Management Protocol*, «protocollo semplice di gestione della rete»): il modo classico di leggere i contatori dei dispositivi di rete. I suoi contatori di interfaccia della prima ora sono di 32 bit (`ifInOctets`, *octet* è il nome preciso del byte di 8 bit); quelli di 64 bit (`ifHCInOctets`, *high capacity*) arrivarono quando le reti diventarono veloci.
>
> **Perché conta.** Chi legge un contatore deve sapere da dove viene il numero (quale interfaccia, quale verso, quali byte contati), quando torna a zero, e che una velocità è sempre una media fra due letture.

**Compito.** Per ogni riga scrivi **prima** cosa ti aspetti, poi lanciala.

```sh
sudo ip netns exec r ip -s link show dev lan              # quali contatori ci sono? RX e TX, visti da chi?
sudo ip netns exec cli ping -q -c 1000 -i 0.002 -s 972 10.X.25.10
sudo ip netns exec r ip -s link show dev lan              # di quanti pacchetti e byte sono cresciuti RX e TX? perché proprio quei byte?
sudo ip netns exec r ip -s link show dev dmz              # e sull'altra interfaccia di r?
sudo ip netns exec r cat /proc/net/dev                    # gli stessi numeri: dove?
sudo ip netns exec r nstat -az IpForwDatagrams            # quanti pacchetti ha inoltrato r?
python3 -c 'print(2**32 * 8 / 10**9)'                     # un contatore di byte di 32 bit, a 1 Gbit/s pieno: dopo quanti secondi fa il giro?
head -n 3 dati/flussi.log                                 # come è fatto un record di flusso?
```

**Verifica.** A mano, con Claude.

**Dopo.** Quanti byte conta un'interfaccia per un pacchetto IP di 1000 byte, e perché non 1000? Perché i contatori di `cli` e quelli di `r` sullo stesso cavo sono «incrociati» (l'RX di uno è il TX dell'altro)? Se un sistema legge un contatore di 32 bit ogni cinque minuti, a che velocità il contatore può fare più di un giro fra due letture, e cosa crederebbe il sistema?

---

## Problema 1 — Chi ha consumato la banda stanotte

**Situazione.** Fra l'una e le cinque di stanotte la connessione a internet della VPC è stata piena, e i servizi notturni sono andati in errore. Hai i flow log della notte in `dati/flussi.log` e, in `dati/variante.txt`, due letture del contatore dei byte di un'interfaccia.

> [!info] Il contesto
> **Lo scenario.** Un flusso è l'insieme dei pacchetti che hanno in comune sorgente, destinazione, protocollo e porte, in un intervallo di tempo. I router lo riassumono in un record (NetFlow di Cisco, IPFIX, che è lo standard IETF, RFC 7011) e lo mandano a un raccoglitore; i cloud fanno lo stesso con i **flow log**.
> - **Le colonne del flow log di AWS** (versione 2): `version`; `account-id`, il conto; `interface-id`, la scheda virtuale (ENI, *Elastic Network Interface*) che ha visto il flusso; `srcaddr` e `dstaddr`, sorgente e destinazione; `srcport` e `dstport`; `protocol`, il numero del protocollo (6 è TCP, 17 è UDP: `/etc/protocols`, modulo 01); `packets` e `bytes`, quanto è passato nell'intervallo; `start` ed `end`, inizio e fine dell'intervallo, in secondi dall'1/1/1970 UTC (*epoch*); `action`, `ACCEPT` o `REJECT` (scartato da un security group o da una NACL, modulo 21); `log-status`.
> - **Un flusso lungo** occupa un record per ogni intervallo di raccolta: qui uno al minuto. Un record dice quanto è passato in quel minuto, non in tutta la connessione.
> - **Verso internet** vuol dire, qui, con la destinazione fuori dalla VPC (`10.0.0.0/16`).
>
> **Perché conta.** I flussi non dicono cosa c'era dentro i pacchetti, ma dicono chi, verso chi, quanto e quando: è quasi sempre abbastanza per trovare il colpevole di una banda piena, una macchina compromessa che parla con l'esterno, o una scansione.

**Compito.** In `risposte.txt`, una riga per chiave:

```text
host_che_ha_mandato_di_piu: ...
sua_porta_di_destinazione: ...
suoi_megabyte: ...
indirizzo_che_scansiona: ...
porte_provate: ...
minuto_del_picco_in_entrata: ...
byte_dopo_il_giro: ...
```

La finestra è quella dei record con `start` dalle 01:00:00 alle 04:59:59 UTC del 19/12/2026.

- `host_che_ha_mandato_di_piu`: l'indirizzo della VPC che, nella finestra, ha mandato più byte verso internet (i byte dei record in cui è la sorgente);
- `sua_porta_di_destinazione`: la porta di destinazione dei suoi record verso internet che, nella finestra, portano più byte;
- `suoi_megabyte`: i byte della prima risposta, in milioni (megabyte decimali), arrotondati all'intero;
- `indirizzo_che_scansiona`: la sorgente con più record `REJECT`, in tutta la notte;
- `porte_provate`: quante porte di destinazione diverse ha provato quella sorgente;
- `minuto_del_picco_in_entrata`: il minuto, nella forma `HH:MM` UTC, in cui la VPC ha ricevuto più byte da internet (sorgente fuori, destinazione dentro), contando ogni record nel minuto del suo `start`, in tutta la notte;
- `byte_dopo_il_giro`: i byte passati fra le due letture del contatore di `dati/variante.txt`, sapendo che il contatore è di 32 bit e che fra le due letture ha fatto il giro una volta.

**Verifica.** `sudo ../../../verifica.sh 24 1 1`

<details><summary>Indizio 1</summary>

Prima di sommare, scrivi in una frase quali righe contano per ogni domanda: quale sorgente, quale destinazione, quale intervallo di tempo, quale azione. Poi prova il filtro su poche righe e guarda se sono quelle che volevi.

</details>

<details><summary>Indizio 2</summary>

Le colonne `start` ed `end` sono secondi dall'1/1/1970: quale numero corrisponde alle 01:00:00 UTC del 19/12/2026? `date` sa fare il conto in tutti e due i versi: in `date --help` trovi come gli dai una data da leggere e come gli fai stampare i secondi; per il verso contrario, cerca come si scrive un numero di secondi fra le forme delle date in ingresso (`info coreutils 'Date input formats'`).

</details>

<details><summary>Indizio 3</summary>

Un contatore di 32 bit, dopo 4294967295, torna a 0. Quanti byte mancavano al giro alla prima lettura, e quanti ne sono passati dopo il giro?

</details>

**Dopo.** Quali errori avresti fatto contando le righe invece di sommare i byte, o sommando i byte in tutte e due le direzioni, o senza guardare la destinazione, o senza la finestra? Cosa dice il picco in entrata, se la macchina che lo ha ricevuto non è quella che ha mandato di più? Perché i flow log di AWS non bastano a dire cosa c'era dentro quei byte, e cosa servirebbe?

---

## Problema 2 — `p2.py`: un esportatore di metriche

**Situazione.** Il gruppo del monitoraggio usa Prometheus e vuole i contatori di rete del router `r`: basta un piccolo servizio su `r` che li esponga in una pagina HTTP, che Prometheus legge da `mon` ogni quindici secondi.

> [!info] Il contesto
> **Lo scenario.** Prometheus è il sistema di monitoraggio più usato nel mondo dei container e di Kubernetes. Non riceve i dati: li va a prendere (*pull*), leggendo a intervalli una pagina di testo esposta da ogni servizio, che si chiama **esportatore** (*exporter*).
> - **Prometheus** (dal titano che rubò il fuoco agli dei, per darlo agli uomini).
> - **Il formato della pagina**: una riga per valore, `nome{etichetta="valore"} numero`; le **etichette** (*label*) distinguono i valori dello stesso tipo, per esempio un'interfaccia dall'altra. Prima dei valori di un nome, una riga `# TYPE nome tipo` dice il tipo, e una `# HELP nome testo`, facoltativa, lo spiega. La documentazione: *Exposition formats* su prometheus.io.
> - **Counter** e **gauge** («contatore» e «indicatore»): il primo cresce e basta, come i contatori del kernel; il secondo sale e scende, come il numero di connessioni aperte adesso. Un esportatore espone i contatori così come sono, non le velocità: le velocità le calcola Prometheus (la funzione `rate`), sull'intervallo che sceglie chi guarda il grafico.
> - **Dove il kernel tiene i numeri**: in file che si leggono come testo, in `/proc` e in `/sys` (pagine `proc(5)` e `sysfs(5)`). Un programma lanciato con `ip netns exec` vede quelli del suo namespace.
>
> **Perché conta.** Un esportatore che manda velocità invece di contatori perde tutto quello che succede fra due letture, e non si può più ricalcolare; uno con i tipi sbagliati fa disegnare a Prometheus grafici senza senso.

**Compito.** `p2.py PORTA` è un server HTTP che ascolta su tutti gli indirizzi, sulla porta che riceve come argomento. A `GET /metrics` risponde `200`, con `Content-Type: text/plain`, e una pagina nel formato di Prometheus con:

| Nome | Tipo | Cosa vale |
|---|---|---|
| `rete_byte_ricevuti_totale{interfaccia="NOME"}` | counter | i byte ricevuti dall'interfaccia, per ogni interfaccia della macchina tranne `lo` |
| `rete_byte_trasmessi_totale{interfaccia="NOME"}` | counter | i byte trasmessi, per ogni interfaccia tranne `lo` |
| `rete_tcp_segmenti_ritrasmessi_totale` | counter | i segmenti TCP ritrasmessi dal kernel della macchina, dall'accensione |
| `rete_connessioni_tcp_aperte` | gauge | le connessioni TCP nello stato `ESTABLISHED`, adesso, IPv4 e IPv6 |

Ogni nome ha la sua riga `# TYPE`. Ogni valore è letto nel momento della richiesta. Qualunque altro percorso risponde `404`.

Il correttore accende la rete, lancia `p2.py` in `r` sulla porta della tua variante e legge la pagina da `mon`: confronta i byte di `lan`, `dmz` e `gest` con quelli veri; manda da `cli` a `srv` 1500 datagrammi da 1200 byte e rilegge; apre tre connessioni da `mon` a `r` e controlla le connessioni aperte (contando anche quella della lettura); confronta le ritrasmissioni con il contatore del kernel di `r`; prova un percorso sbagliato, poi rilegge la pagina.

**Verifica.** `sudo ../../../verifica.sh 24 1 2`

<details><summary>Indizio 1</summary>

Comincia da una pagina con una riga sola, i byte ricevuti da un'interfaccia, e leggila con `curl` da `mon`. Poi manda un `ping` da `cli` a `srv` e rileggila: il numero è cambiato come quello di `ip -s link` in `r`?

</details>

<details><summary>Indizio 2</summary>

Le connessioni aperte non tornano? In `/proc/net/tcp` ogni riga è un socket, non solo una connessione: quale colonna dice lo stato, e quale numero vuol dire `ESTABLISHED`? Cerca `/proc/net/tcp` in `proc(5)`, e confronta con `ss -tan`.

</details>

**Dopo.** Prometheus legge la pagina ogni quindici secondi: cosa perde, di un picco che dura due secondi, e cosa no, grazie al fatto che esporti contatori? Cosa succede ai grafici se `r` si riavvia e i contatori tornano a zero (cerca come `rate` tratta un contatore che scende)? Perché i nomi delle metriche hanno l'unità e `_totale` nel nome?

---

## Diario

Domande numerate, risposte e correzioni di questa lezione.


---

↑ [Modulo 24](README.md) · → [Lezione 2](l2-primoSguardoAEbpf.md)
