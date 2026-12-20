---
tags:
  - lezione
  - reti
aliases:
  - Reti 18.1 — HTTP a mano
---
# Reti 18.1 — HTTP a mano

HTTP è testo sopra TCP: il client manda una richiesta (metodo, percorso, versione, intestazioni, a volte un corpo), il server manda una risposta (versione, codice, intestazioni, corpo). Qui guardi cosa passa davvero: scrivi richieste a mano, prevedi quante connessioni TCP apre un giro di comandi `curl` e scrivi in una riga la richiesta a un'API.

```sh
cd ~/formazione_sou/studio/lab/reti
sudo ./prepara.sh 18 1 && cd palestra/m18/l1
cat dati/variante.txt
```

> [!info] Le ipotesi di tutta la lezione
> - Hai fatto il modulo 05 (TCP: apertura, dati, chiusura). Qui HTTP viaggia in chiaro, sulla porta 80, per vederlo; con TLS (modulo 16) sarebbe lo stesso, solo cifrato.
> - **La rete**: `cli` (`10.X.18.20`) e `web` (`10.X.18.10`) collegati da un cavo. In `web` gira il sito del kit, un piccolo server HTTP/1.1 in Python sulla porta 80, che risponde per due nomi: `www.lab` e `api.lab`. Il server chiude una connessione rimasta ferma per 10 secondi.
> - In `cli` il nome `www.lab` sta in `/etc/hosts` (il file `/etc/netns/cli/hosts`, che `ip netns exec` monta al posto di `/etc/hosts`); `api.lab` no, e un DNS non c'è.
> - Gli strumenti sono `curl` (pagina `curl(1)`), `ncat` (`ncat(1)`) per scrivere una richiesta a mano, e `tcpdump`. Le regole di HTTP sono nella RFC 9110 (il significato: metodi, codici, intestazioni) e nella RFC 9112 (il formato di HTTP/1.1).

## La mappa

| # | Problema | Tipo | Stato |
|---|---|---|---|
| 0 | Previsioni — richieste scritte a mano | Previsioni | — |
| 1 | `previsione.txt` — le connessioni di un giro di comandi | Previsione del filo | — |
| 2 | `p2.sh` — una riga per l'API | Riga | — |

---

## Problema 0 — Previsioni

**Situazione.** La rete è accesa da `prepara.sh`. Scrivi alcune richieste a mano, poi guardi come le scrive `curl`. Al posto di `X` metti il numero della variante, al posto di `UTENTE` e `PAROLA` l'utente e la parola d'ordine di `dati/variante.txt`.

> [!info] Il contesto
> **Lo scenario.** Ogni API, ogni controllo di salute, ogni proxy parla HTTP. Quando qualcosa non va, la prima cosa da fare è guardare la richiesta e la risposta così come sono: `curl -v` le mostra.
> - **HTTP** (*HyperText Transfer Protocol*, «protocollo per trasferire ipertesti»): nato per le pagine web, oggi porta di tutto. Una richiesta è una riga `METODO PERCORSO VERSIONE`, poi le intestazioni `Nome: valore`, una riga vuota e, se serve, un corpo. Una risposta è una riga `VERSIONE CODICE FRASE`, le intestazioni, una riga vuota e il corpo. Le righe finiscono con i due caratteri *CR LF* (`\r\n`).
> - **Metodo**: cosa vuoi fare. `GET` legge, `HEAD` legge solo le intestazioni (niente corpo), `POST` manda dati, `PUT` e `DELETE` scrivono e cancellano.
> - **Codice di stato**: tre cifre, e la prima dice la classe: `2xx` tutto bene, `3xx` vai altrove (o «non è cambiato niente»), `4xx` errore del client, `5xx` errore del server.
> - **Host**: l'intestazione con il nome del sito. Uno stesso indirizzo IP può ospitare molti siti (*virtual hosting*, «ospitalità virtuale»): il server li distingue da qui. In HTTP/1.1 è obbligatoria.
> - **Connessione persistente** (*keep-alive*): in HTTP/1.1 la connessione TCP resta aperta per altre richieste, a meno che qualcuno scriva `Connection: close`; in HTTP/1.0 si chiude dopo ogni risposta. Perché si possa riusare, il client deve sapere dove finisce il corpo: lo dice `Content-Length`, la sua lunghezza in byte.
>
> **Perché conta.** Leggere uno scambio HTTP così com'è vale più di qualunque programma che lo interpreta per te: i codici, le intestazioni e la connessione che resta o non resta aperta spiegano quasi tutti i guasti.

**Compito.** Per ogni riga scrivi **prima** cosa ti aspetti, poi lanciala.

```sh
printf 'GET / HTTP/1.1\r\nHost: www.lab\r\n\r\n' | sudo ip netns exec cli ncat 10.X.18.10 80
                                                             # cosa torna, riga per riga?
time (printf 'GET / HTTP/1.1\r\nHost: www.lab\r\n\r\n' | sudo ip netns exec cli ncat --no-shutdown 10.X.18.10 80)
                                                             # se il client non chiude, quanto dura la connessione?
time (printf 'GET / HTTP/1.0\r\n\r\n' | sudo ip netns exec cli ncat --no-shutdown 10.X.18.10 80)
                                                             # e in HTTP/1.0?
printf 'GET / HTTP/1.1\r\n\r\n' | sudo ip netns exec cli ncat 10.X.18.10 80    # e in HTTP/1.1 senza Host?
sudo ip netns exec cli curl -v http://www.lab/vecchia        # quali righe manda curl? cosa risponde il server?
sudo ip netns exec cli curl -sI http://www.lab/listino       # quali intestazioni? c'è un corpo?
sudo ip netns exec cli curl -s -o /dev/null -w '%{http_code}\n' http://www.lab/riservato   # e qui?
sudo ip netns exec cli curl -sv -u UTENTE:PAROLA http://www.lab/riservato 2>&1 | grep -E '^[<>]'
                                                             # con utente e parola: cosa aggiunge curl alla richiesta?
sudo ip netns exec cli curl -s -H 'Host: api.lab' http://10.X.18.10/rapporti/1   # stesso indirizzo, un altro sito
```

**Verifica.** A mano, con Claude.

**Dopo.** Perché senza `Host` il server risponde `400` in HTTP/1.1, e in HTTP/1.0 no? Da cosa capisce `curl` dove finisce il corpo? Cosa ha fatto `curl` con il `301`, e perché? Cosa c'è davvero nell'intestazione `Authorization` che manda `curl`? Prova a decodificarla con `base64 -d`: cosa vuol dire, per una parola d'ordine che viaggia su HTTP in chiaro?

---

## Problema 1 — Le connessioni di un giro di comandi

**Situazione.** Il correttore accende la rete, lancia da `cli` i quattro comandi di `dati/giro.txt`, uno dopo l'altro, e cattura su `web` i pacchetti TCP della porta 80. Prima di guardare, scrivi cosa passerà: per ogni richiesta, in quale connessione TCP viaggia, con quale metodo e percorso, e con quale codice torna la risposta.

> [!info] Il contesto
> **Lo scenario.** Aprire una connessione TCP costa una stretta di mano (e, con TLS, un'altra): un sito che ne apre una per ogni oggetto della pagina è lento. Sapere quando una connessione si riusa è la base per capire le prestazioni di un sito e quello che fa un proxy.
> - **Le connessioni di `curl`**: un comando `curl` tiene da parte le connessioni che ha aperto finché il programma gira, e per un altro indirizzo dello stesso server può riusarne una, se è ancora aperta. Un comando nuovo parte sempre senza connessioni.
> - **Le opzioni dei comandi del giro** sono tutte in `curl(1)`: leggile prima di prevedere.
>
> **Perché conta.** Il riuso dipende da regole precise di HTTP (la versione, le intestazioni, il tipo di risposta): chi le conosce prevede il traffico prima di guardarlo, e riconosce subito un client o un server che non le rispetta.

**Compito.** In `previsione.txt` scrivi una riga per ogni richiesta, nell'ordine in cui passano:

```text
cN METODO PERCORSO CODICE
```

- `cN` è la connessione TCP: `c1` la prima che si apre, `c2` la seconda, e così via;
- `METODO` e `PERCORSO` sono quelli della riga della richiesta (per esempio `GET /nuova`);
- `CODICE` è il codice della risposta.

Il correttore legge le richieste e le risposte dalla cattura e le confronta con la tua previsione.

**Verifica.** `sudo ../../../verifica.sh 18 1 1`

<details><summary>Indizio 1</summary>

Dentro lo stesso comando, cosa decide se la connessione resta aperta dopo una risposta? Ripensa alle Previsioni: HTTP/1.0, `Connection: close`, e chi dei due lo scrive.

</details>

<details><summary>Indizio 2</summary>

Quando `curl` segue un rinvio, la richiesta nuova va allo stesso server: perché dovrebbe aprire un'altra connessione, o perché no?

</details>

<details><summary>Indizio 3</summary>

Quali codici hai visto nelle Previsioni per una pagina protetta, per una spostata, per una che non esiste? Per un metodo che il sito non permette, per una pagina che il client ha già, per un modulo spedito con `POST`? La RFC 9110, nel capitolo 15 (*Status Codes*), li descrive tutti.

</details>

**Dopo.** Quante strette di mano TCP ha risparmiato il riuso delle connessioni nel tuo giro? Una pagina vera ha decine di oggetti: cosa vuol dire, con HTTP/1.1? (Lo riprende la lezione 3, con HTTP/2.) Perché un `304` non ha corpo, e cosa ci guadagna il client? Prova con `--seme` un giro diverso dal tuo.

---

## Problema 2 — `p2.sh`: una riga per l'API

**Situazione.** Il servizio `api.lab` dà i rapporti dell'azienda, in JSON, a chi si autentica. Sta sullo stesso server di `www.lab` (`10.X.18.10`), ma il suo nome non è ancora né nel DNS né in `/etc/hosts` di `cli`. Lo script di controllo che gira dopo ogni rilascio vuole sapere solo una cosa: il codice della risposta.

> [!info] Il contesto
> **Lo scenario.** Le righe come questa sono ovunque: nei controlli dopo un rilascio (*smoke test*, «prova del fumo»), negli script di monitoraggio, nelle pipeline di CI/CD. Devono stampare poco e uscire sempre.
> - **API** (*Application Programming Interface*, «interfaccia per i programmi») **REST** (*REpresentational State Transfer*): un servizio che dà le sue risorse a indirizzi come `/rapporti/42`, in un formato che un programma sa leggere, di solito **JSON** (*JavaScript Object Notation*: testo con oggetti `{"chiave": valore}`).
> - **Negoziazione del contenuto**: il client dice quali formati accetta con l'intestazione `Accept`; un server che non sa dare nessuno di quei formati risponde `406 Not Acceptable` («non accettabile»).
> - **Autenticazione *Basic***: utente e parola d'ordine, uniti da due punti e scritti in base64 nell'intestazione `Authorization`. Il server che la vuole e non la trova risponde `401` e dice come autenticarsi in `WWW-Authenticate`.
>
> **Perché conta.** Un controllo che stampa anche il corpo, o che parla con il sito sbagliato, dà risultati sbagliati senza errori: lo script legge `404` dove doveva esserci `200`, o viceversa.

**Compito.** `p2.sh` contiene **una sola riga di comando** (pipe, `;` e `&&` vanno bene) che, da `cli`, chiede al sito `api.lab` il rapporto della variante, al percorso `/rapporti/N`, autenticandosi con l'utente e la parola d'ordine della variante e chiedendo la risposta in JSON, e stampa **solo** il codice della risposta. Il correttore accende la rete e lancia `p2.sh` come root dalla cartella della lezione: l'uscita deve essere `200`, e il sito `api.lab` deve aver ricevuto la richiesta del rapporto, autenticata, con JSON fra i formati accettati.

`prepara.sh` lascia accesa la rete, così puoi provare la riga a mano; il correttore la ricostruisce da sé.

**Verifica.** `sudo ../../../verifica.sh 18 1 2`

<details><summary>Indizio 1</summary>

Senza DNS, ci sono due strade: dire a `curl` quale indirizzo ha `api.lab`, oppure dire al server quale sito vuoi, parlando con il suo indirizzo. Quale delle due hai già visto nell'ultima riga delle Previsioni? E l'altra, dove la trovi in `curl(1)`?

</details>

<details><summary>Indizio 2</summary>

Il server risponde `406`? Cosa dice il client al server sui formati che accetta, e cosa dice `curl` se non glielo chiedi?

</details>

<details><summary>Indizio 3</summary>

Stampa anche il corpo? `curl` sa scrivere il corpo da un'altra parte e stampare, alla fine, solo alcune informazioni sul trasferimento: cercale in `curl(1)`.

</details>

**Dopo.** Cosa stampa la tua riga se la parola d'ordine è sbagliata, e se il server è spento? Come lo userebbe uno script che deve decidere se il rilascio è andato bene? Cattura la tua richiesta: chi sta in mezzo cosa legge?

---

## Diario

Domande numerate, risposte e correzioni di questa lezione.


---

↑ [Modulo 18](README.md) · → [Lezione 2](l2-proxyEBilanciatori.md)
