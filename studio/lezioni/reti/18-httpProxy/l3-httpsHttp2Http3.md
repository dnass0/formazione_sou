---
tags:
  - lezione
  - reti
aliases:
  - Reti 18.3 — HTTPS, HTTP/2 e HTTP/3
---
# Reti 18.3 — HTTPS, HTTP/2 e HTTP/3

Il bilanciatore di strato 7 della lezione 2 parla in chiaro. Qui apre il TLS al posto dei server, parla HTTP/2 con i client e HTTP/1.1 con i server. HTTP/2 porta più richieste insieme su una sola connessione; HTTP/3 porta HTTP sopra QUIC, cioè su UDP. Guardi il bilanciatore delle Previsioni, prevedi quante connessioni aprono tre comandi, passi il tuo bilanciatore a HTTPS e HTTP/2 e studi HTTP/3 su una cattura.

```sh
cd ~/formazione_sou/studio/lab/reti
sudo ./prepara.sh 18 3 && cd palestra/m18/l3
cat dati/variante.txt
```

> [!info] Le ipotesi di tutta la lezione
> - Hai fatto la lezione 2 (il tuo bilanciatore di strato 7 del problema 2) e il modulo 16 (TLS).
> - **La rete** è quella della lezione 2, con gli stessi server del kit (`dati/servizi.sh`). Per `lb` c'è un certificato per `www.lab` firmato dalla CA del kit: `dati/lb.pem` contiene il certificato e la chiave nello stesso file, come li vuole HAProxy.
> - Il `curl` di Rocky 9 parla HTTP/1.1 e HTTP/2, non HTTP/3. HTTP/3 lo studi su una cattura, `dati/quic.pcap`, costruita dal kit: le intestazioni dei pacchetti sono quelle vere di QUIC, il contenuto cifrato è sostituito da byte casuali.
> - Le regole sono nelle RFC 9113 (HTTP/2), 9114 (HTTP/3), 9000 (QUIC), 7301 (ALPN) e 7838 (l'intestazione `Alt-Svc`).

## La mappa

| # | Problema | Tipo | Stato |
|---|---|---|---|
| 0 | Previsioni — HTTPS e HTTP/2 sul bilanciatore | Previsioni | — |
| 1 | `previsione.txt` — quante connessioni | Previsione del filo | — |
| 2 | `p2.sh` — il tuo bilanciatore in HTTPS e HTTP/2 | Costruisci | — |
| 3 | `risposte.txt` — HTTP/3 da una cattura | Risposte | — |

---

## Problema 0 — Previsioni

**Situazione.** Accendi la rete delle Previsioni con il comando di `dati/variante.txt`: il bilanciatore di strato 7 del kit, con HTTPS sulla porta 443 e HTTP/2, davanti ai tre server. La configurazione è in `/run/lab-lb/haproxy.cfg`.

> [!info] Il contesto
> **Lo scenario.** Quasi tutti i siti terminano il TLS sul bilanciatore: un solo posto per i certificati, server più semplici dietro, e il bilanciatore che può leggere le richieste per decidere.
> - **Terminazione del TLS**: il bilanciatore fa la stretta di mano TLS con il client, con il suo certificato, e dietro parla con i server in chiaro (o con un altro TLS). È il contrario del passaggio del problema 1 della lezione 2.
> - **ALPN** (*Application-Layer Protocol Negotiation*, «negoziazione del protocollo applicativo»): nella stretta di mano TLS il client elenca i protocolli che sa parlare, per esempio `h2` (HTTP/2) e `http/1.1`, e il server ne sceglie uno. Così si decide il protocollo prima ancora della prima richiesta.
> - **HTTP/2**: le stesse richieste e risposte di HTTP/1.1, ma divise in *frame* binari, con le intestazioni compresse e più **flussi** (*stream*) contemporanei sulla stessa connessione, uno per richiesta. Le intestazioni si scrivono minuscole, e la riga della richiesta diventa un gruppo di pseudo-intestazioni (`:method`, `:path`, `:status`).
> - **`X-Forwarded-Proto`**: l'intestazione con cui un proxy dice al server se il client ha usato `http` o `https`.
>
> **Perché conta.** Il client parla HTTP/2 con il bilanciatore, il bilanciatore parla HTTP/1.1 con i server: in mezzo c'è una traduzione, e chi non lo sa cerca i guasti nel posto sbagliato.

**Compito.** Per ogni riga scrivi **prima** cosa ti aspetti, poi lanciala.

```sh
sudo ip netns exec cli curl -sv --cacert dati/ca.crt -o /dev/null https://www.lab/ 2>&1 | grep -iE 'ALPN|^> GET|^< HTTP'
                                                         # chi offre cosa, chi sceglie, che versione si parla?
sudo ip netns exec cli curl -sv --http1.1 --cacert dati/ca.crt -o /dev/null https://www.lab/ 2>&1 | grep -iE 'ALPN|^< HTTP'
                                                         # e se il client offre solo HTTP/1.1?
sudo ip netns exec cli curl -sI --cacert dati/ca.crt https://www.lab/   # maiuscole o minuscole? cosa annuncia alt-svc?
sudo ip netns exec cli curl -s --cacert dati/ca.crt https://www.lab/eco   # con che versione arriva la richiesta al server?
sudo ip netns exec cli curl -sI http://www.lab/eco      # e chi viene in chiaro?
```

**Verifica.** A mano, con Claude.

**Dopo.** Chi ha scelto `h2`, il client o il server? Il server parla solo HTTP/1.1: chi traduce, e dove lo vedi? Cosa annuncia l'intestazione `alt-svc`, e a chi serve? (Lo riprende il problema 3.)

---

## Problema 1 — Quante connessioni

**Situazione.** Il correttore accende la rete delle Previsioni, lancia da `cli` i tre comandi di `dati/casi.txt` (i casi `uno`, `due` e `tre`) e cattura su `lb`, dalla parte di `cli`, le connessioni TCP verso le porte 80 e 443. Per ogni connessione legge la porta e i protocolli che il client offre con ALPN. Prima di guardare, scrivi cosa passerà.

> [!info] Il contesto
> **Lo scenario.** Una pagina vera chiede decine di oggetti insieme. Con HTTP/1.1 il browser apre più connessioni allo stesso sito per non metterli in fila; con HTTP/2 li porta tutti su una.
> - **Multiplazione** (*multiplexing*): più richieste in volo nello stesso momento sulla stessa connessione, ognuna nel suo flusso. HTTP/2 la fa; una connessione HTTP/1.1 porta una richiesta alla volta.
> - **Le opzioni dei comandi** sono tutte in `curl(1)`: leggile prima di prevedere.
>
> **Perché conta.** Ogni connessione in più è una stretta di mano TCP e una TLS: per un sito lontano, centinaia di millisecondi. Contarle dice subito se un client e un server si sono accordati su HTTP/2.

**Compito.** In `previsione.txt` scrivi una riga per ogni connessione, nell'ordine in cui si aprono:

```text
CASO cN porta=P alpn=ELENCO
```

- `CASO` è `uno`, `due` o `tre`; `cN` è la connessione dentro il suo caso (`c1` la prima che si apre);
- `P` è 80 o 443;
- `ELENCO` sono i protocolli che il client offre, nell'ordine in cui li offre, separati da virgole senza spazi; per una connessione in chiaro `alpn=-`.

**Verifica.** `sudo ../../../verifica.sh 18 3 1`

<details><summary>Indizio 1</summary>

Una connessione HTTP/1.1 può portare due richieste nello stesso momento? E una HTTP/2?

</details>

<details><summary>Indizio 2</summary>

Quando `curl` deve fare più richieste in parallelo e non sa ancora se il server parla HTTP/2, apre subito una connessione per richiesta, o aspetta? Cerca in `curl(1)`, vicino all'opzione che fa partire le richieste insieme.

</details>

<details><summary>Indizio 3</summary>

Nel terzo caso c'è un rinvio: verso quale porta? E cosa offre `curl` con ALPN quando nessuno gli ha detto quale versione usare?

</details>

**Dopo.** Quante strette di mano TLS ha risparmiato HTTP/2 nei tuoi casi? Se una delle risposte fosse lenta, in HTTP/2 farebbe aspettare le altre? E se si perdesse un pacchetto TCP? (È il motivo per cui esiste HTTP/3.)

---

## Problema 2 — `p2.sh`: il tuo bilanciatore in HTTPS e HTTP/2

**Situazione.** Il bilanciatore di strato 7 che hai costruito nel problema 2 della lezione 2 deve passare a HTTPS, con HTTP/2 per i client che lo sanno parlare. Chi arriva in chiaro va rimandato alla stessa pagina in HTTPS.

> [!info] Il contesto
> **Lo scenario.** È il primo lavoro su ogni sito che va in produzione: il certificato sul bilanciatore, HTTP rimandato a HTTPS, HTTP/2 acceso.
> - **Rinvio permanente**: `301 Moved Permanently` o `308 Permanent Redirect`; il browser lo ricorda. Con `308` il client deve ripetere la richiesta con lo stesso metodo (un `POST` resta un `POST`).
>
> **Perché conta.** Un rinvio sbagliato fa un giro infinito fra HTTP e HTTPS; un ALPN che non offre `h2` lascia tutti i client su HTTP/1.1 senza che nessuno se ne accorga. HAProxy dalla versione 2.8, se sul `bind` HTTPS non scrivi `alpn`, offre da solo `h2,http/1.1` (`/usr/share/doc/haproxy/configuration.txt`, parola chiave `alpn`); molti altri server, e le versioni più vecchie, no.

**Compito.** `p2.sh` fa tutto quello che faceva il tuo `p2.sh` della lezione 2 (rete, server, bilanciatore di strato 7 con le stesse regole), e in più:

- ascolta in HTTPS sulla porta 443 di `10.X.18.1`, con il certificato e la chiave di `dati/lb.pem`, offrendo HTTP/2 e HTTP/1.1;
- rimanda ogni indirizzo `http://` allo stesso indirizzo in `https://`, con un rinvio permanente;
- fa sapere ai server che il client ha usato HTTPS, con `X-Forwarded-Proto: https`.

Il correttore controlla che si parli HTTP/2 con un `curl` che lo offre e HTTP/1.1 con uno che offre solo quello, che il certificato ricevuto sia quello di `lb`, il rinvio di `http://www.lab/eco` e `X-Forwarded-Proto`; poi rifà in HTTPS i controlli del problema 2 della lezione 2 (tranne il cookie).

**Verifica.** `sudo ../../../verifica.sh 18 3 2`

<details><summary>Indizio 1</summary>

Dove, nella configurazione, si dice a HAProxy su quale indirizzo e porta ascoltare? E come si aggiunge il TLS a quell'ascolto? Il manuale di configurazione ha un capitolo sulle opzioni di ascolto.

</details>

<details><summary>Indizio 2</summary>

Il client offre `h2` ma si parla HTTP/1.1? Chi sceglie il protocollo nella stretta di mano, e cosa deve sapere offrire il server?

</details>

<details><summary>Indizio 3</summary>

Il rinvio: una regola per le richieste che arrivano senza TLS. Come fa una condizione di HAProxy a sapere se una richiesta è arrivata con il TLS?

</details>

**Dopo.** Il bilanciatore apre il TLS: cosa vede adesso, che nel problema 1 della lezione 2 non vedeva? Chi deve custodire la chiave? E se i server dietro dovessero ricevere anche loro il traffico cifrato, cosa cambieresti?

---

## Problema 3 — HTTP/3 da una cattura

**Situazione.** Il sito annuncia HTTP/3 con l'intestazione `alt-svc` che hai visto nelle Previsioni (riaccendi la loro rete per rileggerla). Un collega ha catturato l'inizio di una connessione HTTP/3 fra `cli` e `lb`: è in `dati/quic.pcap`. Il firewall dell'azienda va aggiornato prima di accendere HTTP/3: servono alcune risposte.

> [!info] Il contesto
> **Lo scenario.** I browser provano HTTP/3 da soli quando un sito lo annuncia; se il firewall lo blocca, tornano indietro senza dire niente. Chi gestisce la rete deve sapere cosa passa, e cosa succede se non passa.
> - **QUIC** (non è una sigla, si legge come *quick*, «veloce»; RFC 9000): un trasporto sopra UDP, con il TLS 1.3 dentro, connessioni, flussi indipendenti e ritrasmissioni come TCP, ma realizzato nel programma invece che nel kernel.
> - **HTTP/3** (RFC 9114): HTTP sopra QUIC. Un pacchetto perso ferma solo il flusso che lo conteneva, non tutti.
> - **`Alt-Svc`** (*Alternative Services*, «servizi alternativi», RFC 7838): l'intestazione con cui un server dice «puoi raggiungermi anche così», con il protocollo, la porta e per quanto tempo vale l'annuncio.
>
> **Perché conta.** HTTP/3 cambia le regole del firewall (non più solo TCP 443) e quello che vede chi sta in mezzo: quasi niente, nemmeno i numeri di sequenza.

**Compito.** In `risposte.txt`, una riga per chiave:

```text
trasporto: ...
porta: ...
secondi_di_validita: ...
byte_del_primo_datagramma: ...
byte_minimi_del_primo_datagramma: ...
nome_alpn: ...
ripiego: ...
```

- `trasporto`: il protocollo di trasporto su cui viaggia HTTP/3, in una parola;
- `porta`: la porta annunciata da `alt-svc` nella tua variante;
- `secondi_di_validita`: per quanti secondi il client può ricordare l'annuncio;
- `byte_del_primo_datagramma`: quanti byte di dati UDP porta il primo datagramma di `cli` nella cattura;
- `byte_minimi_del_primo_datagramma`: il minimo che QUIC impone al primo datagramma di un client;
- `nome_alpn`: il nome con cui HTTP/3 si presenta, nell'`alt-svc` e nell'ALPN;
- `ripiego`: se il firewall scarta questi datagrammi, il trasporto su cui torna il client, in una parola.

**Verifica.** `sudo ../../../verifica.sh 18 3 3`

<details><summary>Indizio 1</summary>

Leggi la cattura con `tcpdump`: cosa vedi, e cosa non vedi? Se c'è `tshark`, prova anche lui: cosa riconosce?

</details>

<details><summary>Indizio 2</summary>

Il minimo di byte: perché un server dovrebbe pretendere che il primo pacchetto di un client sia grande? Pensa a chi potrebbe mandare un pacchetto piccolo con l'indirizzo di un altro. Cerca nella RFC 9000 il capitolo sulla dimensione dei datagrammi.

</details>

**Dopo.** Cosa deve permettere il firewall per HTTP/3, e cosa succede se non lo fa? Perché il server annuncia HTTP/3 in una risposta, invece di usarlo dalla prima richiesta? Cosa resta in chiaro, in un pacchetto QUIC, per chi sta in mezzo?

---

## Diario

Domande numerate, risposte e correzioni di questa lezione.


---

← [Lezione 2](l2-proxyEBilanciatori.md) · ↑ [Modulo 18](README.md) · → [Modulo 19](../19-prestazioni/README.md)
