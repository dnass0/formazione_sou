---
tags:
  - lezione
  - reti
aliases:
  - Reti 18.2 — Proxy e bilanciatori
---
# Reti 18.2 — Proxy e bilanciatori

Davanti ai server di un sito vero c'è quasi sempre qualcuno: un proxy che riceve le connessioni al posto loro, le distribuisce, controlla chi è vivo e tiene ogni visitatore sullo stesso server. Qui lo fai con HAProxy: guardi un bilanciatore acceso, ne costruisci uno di strato 4 e uno di strato 7, e ripari quello di un collega.

```sh
cd ~/formazione_sou/studio/lab/reti
sudo ./prepara.sh 18 2 && cd palestra/m18/l2
cat dati/variante.txt
```

> [!info] Le ipotesi di tutta la lezione
> - Hai fatto la lezione 1 (HTTP) e il modulo 16 (TLS, certificati, CA).
> - **La rete** è quella del disegno: `cli` non ha rotte verso `10.X.80.0/24` e `lb` non inoltra pacchetti, quindi `cli` raggiunge i server solo attraverso il programma che gira in `lb`. In `cli` il nome `www.lab` porta a `lb` (`/etc/netns/cli/hosts`).
> - **I server sono del kit**: `bash dati/servizi.sh accendi` li accende tutti e tre, ognuno sulla porta 8080 in chiaro e sulla 8443 in HTTPS, con un certificato per `www.lab` suo, firmato dalla CA del kit (`dati/ca.crt`). Le loro pagine: `/` risponde con il nome del server; `/eco` dice chi gli ha parlato e quali intestazioni ha ricevuto; `/salute` risponde `200`, oppure `503` dopo `bash dati/servizi.sh malato NOME` (il resto del server funziona ancora); `/rapporto` risponde dopo due secondi di lavoro; `/api/...` c'è solo su `web3`, in JSON, gli altri rispondono `404`. In testa a `dati/servizi.sh` ci sono gli altri comandi.
> - **HAProxy** (pacchetto `haproxy`, dal provisioning) legge un file di configurazione diviso in sezioni (`global`, `defaults`, `frontend`, `backend`). Si accende dentro `lb` con `ip netns exec`; come lanciarlo in sottofondo come demone, e come controllare un file senza accendere niente, è in `haproxy(1)`. Il manuale di configurazione sta in `/usr/share/doc/haproxy/`. Una configurazione cambiata vale solo dopo aver riacceso HAProxy.

```text
  10.X.18.0/24                              10.X.80.0/24
 +-----+ eth0      front +----+ back    plb +----+ p1     eth0 +------+
 | cli |-----------------| lb |-------------| sw |-------------| web1 | .11
 +-----+ .20          .1 +----+ .1          |    | p2     eth0 +------+
                                            |    |-------------| web2 | .12
                                            |    | p3     eth0 +------+
                                            |    |-------------| web3 | .13
                                            +----+             +------+
```

`sw` è uno switch: un namespace con un ponte (`br0`) a cui sono attaccate le porte `plb`, `p1`, `p2` e `p3`.

## La mappa

| # | Problema | Tipo | Stato |
|---|---|---|---|
| 0 | Previsioni — un bilanciatore acceso | Previsioni | — |
| 1 | `p1.sh` — strato 4: HTTPS senza aprirlo | Costruisci | — |
| 2 | `p2.sh` — strato 7: percorsi, cookie, salute | Costruisci | — |
| 3 | Il bilanciatore del collega (due guasti) | Guasto | — |

---

## Problema 0 — Previsioni

**Situazione.** Accendi la rete delle Previsioni con il comando di `dati/variante.txt`: la rete del disegno, i tre server e HAProxy in `lb`, con la configurazione in `/run/lab-lb/haproxy.cfg`. Al posto di `X` metti il numero della variante.

> [!info] Il contesto
> **Lo scenario.** Un sito con più di un server ha davanti un bilanciatore: in AWS un ALB o un NLB, in Kubernetes un *Ingress controller*, in un data center HAProxy, nginx o Envoy. I codici `502`, `503` e `504` che vedi su internet nascono quasi sempre lì.
> - **Proxy inverso** (*reverse proxy*): un server che riceve le richieste al posto di altri e le gira a loro; il client parla solo con lui. Il proxy «diretto» (*forward proxy*) sta invece dalla parte dei client, come quello di un'azienda verso internet.
> - **Bilanciatore** (*load balancer*, «bilanciatore del carico»): un proxy inverso che distribuisce il lavoro fra più server uguali. **Di strato 4** distribuisce connessioni TCP senza leggere cosa portano; **di strato 7** legge le richieste HTTP e decide per ognuna.
> - **Frontend** e **backend**, nel linguaggio di HAProxy: il frontend è dove si ascolta (indirizzo e porta), il backend è il gruppo di server a cui va il traffico.
> - **Controllo di salute** (*health check*): il bilanciatore prova ogni tanto ogni server; chi non risponde come deve esce dal giro finché non torna.
> - **Statistiche di HAProxy**: nella sezione `global` c'è un *socket* di amministrazione (un file speciale per parlare con un programma); il comando `show stat` mandato lì risponde con una riga per server, in formato CSV (*Comma-Separated Values*, «valori separati da virgole»). I campi 1, 2 e 18 sono il backend, il server e il suo stato.
>
> **Perché conta.** Un bilanciatore lavora in silenzio finché tutto va bene; quando un server sta male, è lui a deciderne il destino. Sapere cosa controlla, e cosa non vede, è la differenza fra un sito che regge un guasto e uno che lo mostra ai clienti.

**Compito.** Per ogni riga scrivi **prima** cosa ti aspetti, poi lanciala.

```sh
sudo cat /run/lab-lb/haproxy.cfg                               # chi ascolta dove? verso quali server? con quale controllo?
for i in 1 2 3 4 5 6; do sudo ip netns exec cli curl -s http://www.lab/; done   # chi risponde, in che ordine?
sudo ip netns exec cli curl -s http://www.lab/eco              # chi parla a web, secondo lui? ci sono intestazioni aggiunte?
for i in 1 2 3; do sudo ip netns exec cli curl -s http://www.lab/api/stato; done   # l'API ce l'ha solo web3: cosa succede?
echo "show stat" | sudo socat stdio unix-connect:/run/lab-lb/lb.sock | cut -d, -f1,2,18   # cosa sa HAProxy dei server?
sudo bash dati/servizi.sh ferma web2; sleep 3
for i in 1 2 3 4; do sudo ip netns exec cli curl -s http://www.lab/; done   # web2 è spento: e adesso?
sudo bash dati/servizi.sh accendi web2; sudo bash dati/servizi.sh malato web1; sleep 3
for i in 1 2 3 4 5 6; do sudo ip netns exec cli curl -s http://www.lab/; done   # web1 è malato: esce dal giro?
echo "show stat" | sudo socat stdio unix-connect:/run/lab-lb/lb.sock | cut -d, -f1,2,18
sudo bash dati/servizi.sh guarisci web1
```

**Verifica.** A mano, con Claude.

**Dopo.** Che indirizzo vede `web` come mittente, e cosa gli manca per sapere chi è il client vero? Perché `/api/stato` funziona una volta su tre? Perché `web1` malato resta nel giro, e cosa avrebbe dovuto controllare HAProxy per accorgersene? Se avessi chiesto una pagina appena spento `web2`, prima dei tre secondi, cosa sarebbe successo?

---

## Problema 1 — `p1.sh`: strato 4, HTTPS senza aprirlo

**Situazione.** Il sito HTTPS `www.lab` gira sui tre server, ognuno con il suo certificato e la sua chiave. La regola della sicurezza dell'azienda: le chiavi non escono dai server. Davanti serve un bilanciatore che distribuisca le connessioni senza aprire il TLS.

> [!info] Il contesto
> **Lo scenario.** È il lavoro di un NLB in AWS, del modo *passthrough* di un Ingress controller, di un bilanciatore davanti a un database: il bilanciatore non sa, e non deve sapere, cosa passa.
> - **Passaggio del TLS** (*TLS passthrough*): il bilanciatore di strato 4 gira i byte della connessione così come sono, e la stretta di mano TLS la fanno il client e il server. Il contrario è la **terminazione del TLS**, che vedrai nella lezione 3.
>
> **Perché conta.** Le chiavi restano dove devono stare e il bilanciatore non vede niente del contenuto; in cambio non può scegliere in base al percorso, né aggiungere intestazioni.

**Compito.** `p1.sh` costruisce da zero la rete del disegno, con il prefisso `10.X` della variante, lancia `bash dati/servizi.sh accendi` e accende in `lb` HAProxy come bilanciatore di strato 4:

- ascolta sulla porta 443 di `10.X.18.1` e gira le connessioni alle porte 8443 dei tre server, a turno;
- controlla ogni secondo che ogni server accetti connessioni, e lo toglie dal giro dopo due controlli falliti;
- `lb` non ha né certificati né chiavi, e non inoltra pacchetti.

Il correttore controlla che `cli` non raggiunga i server direttamente e che `lb` non inoltri pacchetti. Poi fa nove richieste HTTPS con `openssl`, verificando il certificato con la CA del kit: ogni volta il certificato ricevuto deve essere quello del server che risponde, e devono rispondere tutti e tre. Infine spegne `web2`, aspetta quattro secondi e controlla che sei richieste vadano a `web1` e `web3`, senza errori.

**Verifica.** `sudo ../../../verifica.sh 18 2 1`

<details><summary>Indizio 1</summary>

Il bilanciatore delle Previsioni leggeva le richieste HTTP. Dove, nella configurazione, si sceglie se leggerle o no? Cerca nel manuale di configurazione il modo di lavorare di un proxy.

</details>

<details><summary>Indizio 2</summary>

HAProxy non parte, o parte e non risponde? Cosa dice il controllo del file di configurazione, senza accendere niente? E chi ascolta sulla porta 443 di `lb`?

</details>

**Dopo.** In questo modo, il server vede l'indirizzo di `cli`? Come potrebbe saperlo, senza aprire il TLS (cerca *PROXY protocol* nel manuale)? Cosa vede un controllo come il tuo su un server che accetta le connessioni ma risponde `500` a ogni richiesta?

---

## Problema 2 — `p2.sh`: strato 7, percorsi, cookie, salute

**Situazione.** Il sito in chiaro sulla porta 80 ha tre esigenze che il bilanciatore delle Previsioni non soddisfa: l'API (`/api/`) deve arrivare a `web3`, l'unico che ce l'ha; un visitatore deve restare sullo stesso server per tutta la visita; un server malato deve uscire dal giro anche se risponde ancora alle pagine. E i server vogliono sapere l'indirizzo vero dei client.

> [!info] Il contesto
> **Lo scenario.** È la configurazione di quasi ogni sito con più server: un ALB in AWS con le regole per percorso, un Ingress di Kubernetes con più servizi dietro.
> - **ACL** (*Access Control List*; in HAProxy una condizione con un nome): per esempio «il percorso comincia con `/api/`». Una regola la usa per decidere dove mandare la richiesta.
> - **Controllo di salute HTTP**: il bilanciatore chiede una pagina apposta e guarda il codice della risposta. Vede più cose del controllo TCP delle Previsioni, che guarda solo se il server accetta la connessione.
> - **Persistenza con un cookie** (*sticky session*, «sessione appiccicosa»): il bilanciatore aggiunge alla prima risposta un cookie con il nome del server; il browser lo rimanda a ogni richiesta, e il bilanciatore lo legge per scegliere.
> - **`X-Forwarded-For`**: l'intestazione con cui un proxy di strato 7 dice al server l'indirizzo vero del client.
>
> **Perché conta.** Senza persistenza un utente perde il carrello a ogni pagina, se il carrello vive nella memoria di un server; senza un controllo vero un server rotto riceve un terzo dei clienti; senza `X-Forwarded-For` i registri dei server vedono un solo client, il bilanciatore.

**Compito.** `p2.sh` costruisce la rete come nel problema 1, accende i server e accende in `lb` HAProxy come bilanciatore di strato 7 sulla porta 80 di `10.X.18.1`:

- `/api/` e tutto ciò che sta sotto vanno a `web3` (porta 8080); il resto va a `web1` e `web2` (porta 8080), a turno;
- un cookie tiene ogni visitatore sullo stesso server fra `web1` e `web2`;
- il controllo di salute chiede `/salute` ogni secondo e vuole `200`; dopo due controlli falliti il server esce dal giro;
- i server ricevono l'indirizzo del client in `X-Forwarded-For`.

Il correttore controlla che `cli` non raggiunga i server e che `lb` non inoltri pacchetti; che cinque richieste con lo stesso cookie vadano allo stesso server; che otto richieste senza cookie si dividano fra `web1` e `web2`; che tre richieste a `/api/stato` le serva `web3`; che l'eco di un server contenga `X-Forwarded-For` con l'indirizzo di `cli`. Poi ammala `web1` (`/salute` risponde `503`), aspetta quattro secondi e controlla che sei richieste vadano tutte a `web2`.

**Verifica.** `sudo ../../../verifica.sh 18 2 2`

<details><summary>Indizio 1</summary>

Le Previsioni hanno mostrato tre limiti, e il compito ne aggiunge un quarto. Per ognuno: cosa deve leggere, o scrivere, il bilanciatore? Nel manuale di configurazione, quale capitolo parla delle condizioni, quale dei controlli dei server, quale della persistenza?

</details>

<details><summary>Indizio 2</summary>

Il cookie arriva al client ma le richieste cambiano server lo stesso? Cosa c'è nel cookie, e il bilanciatore sa a quale server corrisponde ogni valore?

</details>

**Dopo.** Cosa succede a un visitatore con il cookie di `web1` quando `web1` esce dal giro? Perché il bilanciatore aggiunge `X-Forwarded-For` invece di presentarsi ai server con l'indirizzo del client? Cosa vede un controllo su `/salute` che un controllo su `/` non vede?

---

## Problema 3 — Il bilanciatore del collega

**Situazione.** Accendi la rete del guasto con il comando di `dati/variante.txt`: il bilanciatore di strato 7 di un collega, con la configurazione in `/run/lab-lb/haproxy.cfg`. Doveva fare come il tuo del problema 2, con una regola in più: i server hanno 5 secondi per rispondere (`/rapporto` ne chiede due). Sono cambiate **due** cose.

> [!info] Il contesto
> **Lo scenario.** «Il sito dà `503` a tutti», «la pagina dei rapporti dà `504`», «l'API risponde `404`», «nei registri tutti i clienti hanno lo stesso indirizzo»: quattro telefonate, quattro righe di configurazione.
> - **I tre codici del bilanciatore**: `502 Bad Gateway` («cattivo passaggio»: il server ha dato una risposta non valida, o ha chiuso), `503 Service Unavailable` («servizio non disponibile»: nessun server nel giro), `504 Gateway Timeout` («tempo scaduto al passaggio»: il server non ha risposto in tempo).
>
> **Perché conta.** Ogni codice dice in quale punto del viaggio la richiesta si è fermata: chi li sa leggere cerca nel posto giusto.

**Compito.**

1. Trova le due cose cambiate e scrivile in `risposte.txt` con la chiave `cause:`, separate da uno spazio. Scegli fra:
   - `salute`: il controllo di salute chiede una pagina che i server non hanno;
   - `tempo`: il bilanciatore non aspetta abbastanza i server;
   - `percorso`: la condizione per l'API non prende tutto ciò che sta sotto `/api/`;
   - `inoltro`: i server non ricevono l'indirizzo del client.
2. Riparale sul posto: correggi `/run/lab-lb/haproxy.cfg` e riaccendi HAProxy in `lb`, senza rifare la rete. Il numero del processo di HAProxy acceso dal kit è in `/run/lab-lb/haproxy.pid`.

Il correttore controlla le cause, che la rete sia ancora quella del kit e che HAProxy sia acceso in `lb`; poi rifà i controlli del problema 2 (tranne il cookie) e chiede `/rapporto`, che deve arrivare intero.

**Verifica.** `sudo ../../../verifica.sh 18 2 3`

<details><summary>Indizio 1</summary>

Comincia dai sintomi: che codice danno la radice, `/api/stato` e `/rapporto`? Cosa dice HAProxy dello stato dei server? Poi l'eco di un server: chi vede come client?

</details>

**Dopo.** Quale dei quattro guasti si vede solo dai server, mai dal client? Come lo noteresti in produzione?

---

## Diario

Domande numerate, risposte e correzioni di questa lezione.


---

← [Lezione 1](l1-httpAMano.md) · ↑ [Modulo 18](README.md) · → [Lezione 3](l3-httpsHttp2Http3.md)
