---
tags:
  - lezione
  - reti
aliases:
  - Reti 05.2 — Servizi e intestazioni
---
# Reti 05.2 — Servizi e intestazioni

Dopo aver visto le connessioni dall'esterno, le guardi da dentro: un'intestazione TCP e una UDP decifrate a mano, servizi messi in piedi dietro un router, una riga che conta solo le connessioni giuste, e un servizio che non risponde per un motivo che può stare in qualunque strato.

```sh
cd ~/formazione_sou/studio/lab/reti
sudo ./prepara.sh 05 2 && cd palestra/m05/l2
cat dati/variante.txt
```

> [!info] Le ipotesi di tutta la lezione
> - Hai fatto la lezione 1.
> - `prepara.sh` lascia accesa la rete del problema 3; quella del Guasto (problema 4) si accende con il comando di `dati/variante.txt`. I problemi 2 e 3 cancellano le reti accese.
> - I servizi che lanci in uno script devono restare vivi dopo la fine dello script. Un programma lanciato in **sottofondo** (*background*) non viene aspettato dalla shell: lo script passa alla riga dopo e può finire, mentre il programma continua. Come si chiede a bash, lo trovi in `man bash`, sezione *Lists*. Alcuni server, come `dnsmasq`, vanno in sottofondo da soli (sono **demoni**, modulo 04); `ncat` no.

## La mappa

| # | Problema | Tipo | Stato |
|---|---|---|---|
| 1 | `risposte.txt` — un SYN e un datagramma, byte a byte | Byte a byte | — |
| 2 | `p2.sh` — un servizio TCP e un'eco UDP dietro un router | Costruisci | — |
| 3 | `p3.sh` — contare solo le connessioni stabilite | Riga | — |
| 4 | Il servizio che non risponde (strato qualsiasi) | Guasto | — |

---

## Problema 1 — `risposte.txt`: un SYN e un datagramma, byte a byte

**Situazione.** In `dati/tcp.txt` c'è l'intestazione TCP del primo segmento di una connessione; in `dati/udp.txt` un datagramma UDP con i suoi dati. Entrambi partono dal primo byte dello strato di trasporto.

> [!info] Il contesto
> **Lo scenario.** Le intestazioni di trasporto sono quelle che firewall, bilanciatori e NAT leggono e riscrivono. Saperle leggere a mano serve quando un apparato fa qualcosa di strano a un campo preciso.
> - **Numero di sequenza**: il numero del primo byte di dati del segmento; nel SYN è il punto di partenza scelto a caso.
> - **Finestra** (*window*): quanti byte chi scrive è pronto a ricevere.
> - **Opzioni TCP**: campi facoltativi dopo i primi 20 byte, per esempio la **MSS** (*Maximum Segment Size*, la dimensione massima dei dati che chi scrive vuole ricevere in un segmento). Per questo l'intestazione TCP ha una lunghezza scritta dentro di sé.
>
> **Perché conta.** Chi prende la lunghezza dell'intestazione per 20 fissi legge le opzioni come se fossero dati.

**Compito.** Aggiungi a `risposte.txt`:

| Chiave | Domanda |
|---|---|
| `tcp_porta_sorgente`, `tcp_porta_destinazione` | Le due porte, in decimale |
| `tcp_numero_sequenza` | Il numero di sequenza, in decimale |
| `tcp_lunghezza_intestazione` | La lunghezza dell'intestazione TCP, in byte |
| `tcp_flag` | I flag accesi, come nella lezione 1 |
| `tcp_finestra` | La finestra, in decimale |
| `udp_porta_sorgente`, `udp_porta_destinazione` | Le due porte UDP |
| `udp_lunghezza` | Il campo lunghezza di UDP |
| `udp_dati` | I dati, come testo |

La disposizione dei campi è nella RFC 9293 (sezione 3.1) e nella RFC 768.

**Verifica.** `sudo ../../../verifica.sh 05 2 1`

<details><summary>Indizio 1</summary>

La lunghezza dell'intestazione TCP sta in 4 bit, come quella di IPv4. In quale byte, e in quale metà del byte? In che unità conta?

</details>

<details><summary>Indizio 2</summary>

Il campo lunghezza di UDP conta solo i dati o anche l'intestazione? Quanti byte di dati vedi? Per trasformare i byte in testo: quale tabella fa corrispondere `70` a una lettera? `man ascii`.

</details>

**Dopo.** Cosa c'è dopo i primi 20 byte del SYN? Cerca il numero `02 04` all'inizio delle opzioni: cosa annuncia? Perché UDP ha un campo lunghezza e TCP no?

---

## Problema 2 — `p2.sh`: un servizio TCP e un'eco UDP dietro un router

**Situazione.** Un piccolo servizio di benvenuto su TCP e un servizio di eco su UDP, su un server dietro un router. Il servizio TCP deve essere raggiungibile solo sull'indirizzo della rete dei server, non su tutti gli indirizzi della macchina.

> [!info] Il contesto
> **Lo scenario.** Si mettono in piedi servizi finti per provare firewall, bilanciatori e monitoraggio prima del servizio vero.
> - **Eco** (*echo*): un servizio che rimanda indietro tutto ciò che riceve; storicamente la porta 7 (RFC 862).
> - **Ascoltare su un indirizzo preciso** (*bind*): il socket accetta solo connessioni dirette a quell'indirizzo.
>
> **Perché conta.** Un servizio interno in ascolto su tutti gli indirizzi finisce esposto anche sull'interfaccia sbagliata, magari quella verso internet.

**Compito.** `p2.sh` costruisce da zero questa rete e i due servizi (indirizzi, porte e riga di benvenuto in `dati/variante.txt`):

```text
  LAN 1                                   LAN 2
 +-----------+      +-----------+      +--------------------------+
 | client    |      | r         |      | server                   |
 | eth0 .10  +------+ lan1 .1   |      |  TCP: «benvenuto N»      |
 +-----------+      |   lan2 .1 +------+  eth0 .10  UDP: eco      |
                    +-----------+      +--------------------------+
```

- Namespace `client`, `r`, `server`; `client` e `server` hanno una rotta di default verso `r`.
- Sul server, sulla porta TCP della variante, un servizio che a ogni connessione manda la riga di benvenuto e chiude; ascolta solo sull'indirizzo della LAN 2. Sulla porta UDP della variante, un servizio di eco. Tutti e due restano attivi per più connessioni.
- Il correttore controlla la strada, due connessioni di fila al servizio TCP, l'indirizzo di ascolto e l'eco.

**Verifica.** `sudo ../../../verifica.sh 05 2 2`

<details><summary>Indizio 1</summary>

Comincia a mano, nel namespace `server`, con `ncat` in ascolto, e collegati dal client due volte di fila. Cosa succede alla seconda connessione? E cosa riceve il client, se nessuno scrive dalla parte del server?

</details>

<details><summary>Indizio 2</summary>

Ti servono tre cose da `ncat`: che non esca dopo la prima connessione, che a ogni connessione lanci un comando il cui output va al client, e che ascolti su un solo indirizzo. In `man ncat`, sotto quali sezioni le cercheresti?

</details>

<details><summary>Indizio 3</summary>

Il servizio funziona a mano ma il correttore non lo trova? Cosa fa lo script quando arriva alla riga di `ncat`: aspetta o va avanti? E cosa succede a `ncat` quando lo script finisce?

</details>

**Dopo.** Con `ss -tlnp` sul server, cosa cambia fra ascoltare su un indirizzo e su tutti? Come proveresti l'eco UDP a mano, e perché il client UDP deve aspettare un attimo prima di chiudere?

---

## Problema 3 — `p3.sh`: contare solo le connessioni stabilite

**Situazione.** Sul server `srv` gira un servizio sulla porta della variante, con molti client collegati; alcuni se ne sono andati ma il servizio non ha chiuso la sua parte. Ti chiedono quante connessioni **stabilite** ci sono su quella porta, e solo su quella.

> [!info] Il contesto
> **Lo scenario.** Le metriche di un servizio («quanti utenti collegati?») spesso partono da un conto dei socket.
> - **Stati di TCP**: `ESTAB` (stabilita), `CLOSE-WAIT` (l'altro ha chiuso, il programma locale non ancora), `TIME-WAIT`, `LISTEN` e altri.
> - **Filtro di `ss`**: `ss` sa filtrare da sé per stato e per porta, senza `grep`. Pagina `ss(8)`, sezioni *STATE-FILTER* ed *EXPRESSION*.
>
> **Perché conta.** Un `grep` su `:80` conta anche la porta 8080, e un conto senza stato conta anche le connessioni morte.

**Compito.** `p3.sh` contiene **una sola riga di comando** che stampa solo il numero di connessioni TCP in stato stabilito la cui porta **locale** è quella della variante, nel namespace `srv`. Deve usare `ss`. Il correttore accende la rete, lancia la riga e confronta.

`prepara.sh` lascia accesa questa rete (senza `--guasto`), così puoi provare la riga a mano; il correttore la ricostruisce da sé.

**Verifica.** `sudo ../../../verifica.sh 05 2 3`

<details><summary>Indizio 1</summary>

Scrivi prima la riga con `grep` e chiediti, guardando l'uscita completa di `ss -tan`, quali righe conta che non dovrebbe. Poi cerca in `man ss` come chiedere solo uno stato e solo una porta sorgente.

</details>

**Dopo.** Cosa vuol dire, per un servizio, avere molte connessioni in `CLOSE-WAIT`? Di chi è la colpa: del client o del server?

---

## Problema 4 — Il servizio che non risponde

**Situazione.** Accendi la rete del guasto con il comando di `dati/variante.txt`: `client` – `r` – `server`, con il servizio di benvenuto. Il client non riceve più il benvenuto. È cambiata **una sola cosa**, in uno strato qualsiasi.

> [!info] Il contesto
> **Lo scenario.** «L'applicazione non risponde» è la chiamata più comune. Si risale la pila: la rete arriva? il pacchetto entra? qualcuno ascolta? su quale indirizzo?
> - **Strato qualsiasi**: il guasto può essere nell'instradamento, in un filtro, nel servizio stesso o in come ascolta.
>
> **Perché conta.** Riavviare il servizio a caso a volte «ripara» e nasconde la causa vera, che torna.

**Compito.**

1. Scrivi in `risposte.txt`:
   - `namespace: NOME`;
   - `causa: X`, con `X` uno fra `rotta` (manca una strada), `filtro` (un filtro scarta), `servizio` (il servizio non c'è), `ascolto` (il servizio ascolta sull'indirizzo sbagliato).
2. Riparalo sul posto, senza rifare la rete. Se devi rilanciare il servizio, deve rispondere con la stessa riga di benvenuto.

**Verifica.** `sudo ../../../verifica.sh 05 2 4`

<details><summary>Indizio 1</summary>

Il ping fra client e server funziona in tutti e due i versi? Se sì, lo strato 3 è a posto e il guasto è più in alto. E la connessione: cosa torna, un RST, un errore ICMP o niente?

</details>

<details><summary>Indizio 2</summary>

Sul server: cosa dice `ss` sui socket in ascolto? Ci sono regole di `nft`? `man nft`, come si elencano tutte.

</details>

**Dopo.** Per ogni causa, quale sintomo avresti visto dal client? Quali due cause danno lo stesso sintomo, e come le distingui?

---

## Diario

Domande numerate, risposte e correzioni di questa lezione.


---

← [Lezione 1](l1-leConnessioni.md) · ↑ [Modulo 05](README.md) · → [Modulo 06](../06-dhcp/README.md)
