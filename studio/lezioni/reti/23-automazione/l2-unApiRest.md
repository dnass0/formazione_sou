---
tags:
  - lezione
  - reti
aliases:
  - Reti 23.2 — Un'API REST
---
# Reti 23.2 — Un'API REST

Gli switch e i router recenti, i firewall, i bilanciatori e tutti i servizi cloud si comandano anche con un'API: richieste HTTP che leggono e cambiano la configurazione, con i dati in JSON. Qui esplori l'API di un controller finto che gestisce un dispositivo, poi scrivi il programma che lo porta nello stato voluto, e che la seconda volta non tocca niente.

```sh
cd ~/formazione_sou/studio/lab/reti
sudo ./prepara.sh 23 2 && cd palestra/m23/l2
cat dati/variante.txt
```

> [!info] Le ipotesi di tutta la lezione
> - Hai fatto la lezione 18.1 (HTTP scritto a mano, `curl`) e la lezione 1 di questo modulo (Python).
> - **La rete**: `cli` (`10.X.25.20`) e `ctrl` (`10.X.25.10`), collegati da un cavo. In `ctrl` gira il controller del kit, un piccolo server HTTP in Python sulla porta 8080. `curl` e i tuoi programmi girano in `cli`.
> - **Il dispositivo gestito** ha da 21 a 29 interfacce (`porta1`, `porta2`, …), ognuna con uno stato (`su` o `giu`) e una descrizione, e una tabella di rotte statiche. Sette interfacce sono giù; due di queste hanno la descrizione `riserva` e devono restare giù.
> - **Le credenziali** sono in `dati/credenziali.json`, leggibile solo da te: l'indirizzo dell'API, l'utente e la parola d'ordine.
> - **Il registro del controller**: ogni richiesta che arriva finisce in `/run/lab-api/registro.log`, una riga «metodo, percorso, codice» (si legge con `sudo`).
> - **La documentazione del fornitore** è scarna, come spesso succede. Dice solo questo:
>
>   | Percorso | Cosa rappresenta |
>   |---|---|
>   | `/api/v1/sessione` | l'accesso: in cambio di utente e parola, un token |
>   | `/api/v1/interfacce` | l'elenco delle interfacce, a pagine |
>   | `/api/v1/interfacce/NOME` | un'interfaccia |
>   | `/api/v1/rotte` | l'elenco delle rotte statiche |
>   | `/api/v1/rotte/ID` | una rotta |

## La mappa

| # | Problema | Tipo | Stato |
|---|---|---|---|
| 0 | Previsioni — accesso, elenchi, troppe richieste | Previsioni | — |
| 1 | `risposte.txt` — come risponde l'API | Risposte | — |
| 2 | `p2.py` — lo stato voluto, una volta sola | Costruisci | — |

---

## Problema 0 — Previsioni

**Situazione.** La rete è accesa da `prepara.sh`. Al posto di `X` metti il numero della variante, al posto di `UTENTE` e `PAROLA` quelli di `dati/credenziali.json`.

> [!info] Il contesto
> **Lo scenario.** Chi automatizza una rete passa la prima ora con `curl` e la documentazione, a capire come risponde davvero l'API, prima di scrivere una riga di codice.
> - **API** (*Application Programming Interface*, «interfaccia per programmare applicazioni»): il modo in cui un programma ne comanda un altro.
> - **REST** (*REpresentational State Transfer*, «trasferimento di una rappresentazione dello stato»): lo stile delle API web. Ogni cosa gestita è una **risorsa** con il suo percorso (un'interfaccia, una rotta); i metodi HTTP dicono cosa farne: `GET` legge, `POST` crea una risorsa nuova in un elenco, `PUT` sostituisce una risorsa intera, `PATCH` ne cambia solo alcuni campi, `DELETE` la cancella. I codici di stato dicono com'è andata.
> - **JSON** (*JavaScript Object Notation*, «notazione a oggetti di JavaScript»; RFC 8259): il formato dei dati. Un oggetto è fra graffe, `{"nome": "porta1", "stato": "su"}`; un elenco fra quadre, `[1, 2, 3]`. `python3 -m json.tool` lo stampa in colonna, leggibile.
> - **Token** (in inglese «gettone»): una stringa che il server dà in cambio delle credenziali; dopo si manda quella, in ogni richiesta, nell'intestazione `Authorization: Bearer TOKEN` (*bearer*, «portatore»: vale per chiunque lo porti; RFC 6750).
> - **Paginazione**: un elenco lungo non arriva tutto insieme, ma a pagine; ogni pagina dice come chiedere la successiva.
>
> **Perché conta.** Un programma che legge solo la prima pagina, che non si accorge di un errore, o che corre più veloce di quanto l'API permette, funziona nelle prove e sbaglia in produzione.

**Compito.** Per ogni riga scrivi **prima** cosa ti aspetti, poi lanciala.

```sh
API=http://10.X.25.10:8080/api/v1
sudo ip netns exec cli curl -si -X POST -H 'Content-Type: application/json' \
     -d '{"utente": "UTENTE", "parola": "PAROLA"}' $API/sessione
                                                   # quale codice, quali intestazioni, quale corpo?
TOKEN=...                                          # il token che è tornato
sudo ip netns exec cli curl -s -H "Authorization: Bearer $TOKEN" $API/interfacce | python3 -m json.tool
                                                   # quante interfacce ci sono in questa pagina, e in tutto?
sudo ip netns exec cli curl -s -H "Authorization: Bearer $TOKEN" $API/rotte | python3 -m json.tool
sudo ip netns exec cli curl -si -H "Authorization: Bearer $TOKEN" $API/qualcosa   # e una risorsa che non c'è?
for i in 1 2 3 4 5 6 7 8; do
    sudo ip netns exec cli curl -s -o /dev/null -w '%{http_code} ' -H "Authorization: Bearer $TOKEN" $API/rotte
done; echo                                         # otto richieste di fila: tutte uguali?
sudo tail -n 12 /run/lab-api/registro.log          # cosa ha visto il controller?
```

**Verifica.** A mano, con Claude.

**Dopo.** Cosa vuol dire il codice delle ultime richieste del ciclo? Rifai una di quelle richieste con `curl -si`, subito: quale intestazione dice quanto aspettare? Perché un'API mette un limite alle richieste al secondo? Perché la parola d'ordine si manda una volta sola, e dopo si usa il token?

---

## Problema 1 — `risposte.txt`: come risponde l'API

**Situazione.** Prima di scrivere il programma vuoi sapere come reagisce l'API ai casi che il programma dovrà gestire. La documentazione non lo dice: lo scopri provando.

> [!info] Il contesto
> **Lo scenario.** È il lavoro di ogni integrazione: si provano a mano le strade sbagliate (niente token, un valore non ammesso, un doppione) per sapere quale codice aspettarsi, e il programma decide in base al codice.
> - **I codici che contano qui**: la classe `2xx` dice che è andata (e ognuno dice come: letto, creato, niente da restituire); `4xx` dice che l'errore è del client, e ogni codice dice quale; le intestazioni della risposta aggiungono i dettagli. L'elenco completo, con il significato di ognuno, è nella RFC 9110, sezione 15.
> - **Un metodo che la risorsa non accetta** riceve `405 Method Not Allowed`, e una risposta `405` deve dire quali metodi la risorsa accetta, in un'intestazione.
>
> **Perché conta.** Un programma che tratta allo stesso modo «non c'è» e «non hai il permesso», o «c'è già» e «valore sbagliato», fa la cosa sbagliata nel momento peggiore.

**Compito.** In `risposte.txt`, una riga per chiave:

```text
codice_senza_token: ...
codice_rotta_doppia: ...
codice_stato_non_valido: ...
metodo_per_cambiare_lo_stato: ...
intestazione_della_nuova_rotta: ...
pagine_di_interfacce: ...
interfacce_giu: ...
```

- `codice_senza_token`: il codice che torna se chiedi l'elenco delle interfacce senza token;
- `codice_rotta_doppia`: il codice che torna se crei una rotta per una destinazione che ha già una rotta;
- `codice_stato_non_valido`: il codice che torna se metti lo stato di un'interfaccia a un valore che non è né `su` né `giu`;
- `metodo_per_cambiare_lo_stato`: il metodo HTTP che l'API accetta per cambiare solo lo stato di un'interfaccia;
- `intestazione_della_nuova_rotta`: il nome dell'intestazione della risposta che dice dove si trova una rotta appena creata;
- `pagine_di_interfacce`: quante pagine ha l'elenco delle interfacce;
- `interfacce_giu`: quante interfacce sono giù, contando tutte le pagine.

Conta le interfacce giù **prima** di cambiarne qualcuna; se hai già cambiato qualcosa, rilancia `prepara.sh` con lo stesso seme.

**Verifica.** `sudo ../../../verifica.sh 23 2 1`

<details><summary>Indizio 1</summary>

Per sapere quali metodi accetta una risorsa, prova con un metodo che non accetta, e leggi le intestazioni della risposta: `curl -si`.

</details>

<details><summary>Indizio 2</summary>

Il codice di una rotta doppia: prima creane una nuova (quale codice torna, e con quali intestazioni?), poi rimanda la stessa richiesta.

</details>

**Dopo.** Che differenza c'è fra `PUT` e `PATCH`, se mandi solo il campo `stato`? Quale codice tornerebbe se il token fosse giusto ma l'utente non avesse il permesso di cambiare le rotte (cerca `403` nella RFC 9110)? Perché `DELETE` di una rotta non restituisce un corpo, e con quale codice lo dice?

---

## Problema 2 — `p2.py`: lo stato voluto, una volta sola

**Situazione.** Ogni mattina qualcuno spegne interfacce per prova e si dimentica di riaccenderle, e la rotta verso la rete nuova va e viene. Vuoi un programma da lanciare quando serve (o ogni ora) che porti il dispositivo nello stato voluto e dica cosa ha fatto; e che, se è già tutto a posto, non tocchi niente.

> [!info] Il contesto
> **Lo scenario.** È l'idea dietro Ansible, Terraform e i controller di Kubernetes: si descrive lo **stato voluto**, e il programma confronta lo stato vero con quello voluto e cambia solo la differenza.
> - **Idempotente** (dal latino *idem*, «lo stesso», e *potens*, «che ha effetto»): un'operazione che, fatta due volte, lascia le cose come fatta una volta. La seconda esecuzione di un programma idempotente non cambia niente, e quindi non manda nessuna richiesta che cambia qualcosa.
> - **`429 Too Many Requests`** («troppe richieste», RFC 6585): l'API rifiuta la richiesta per ora; l'intestazione `Retry-After` dice dopo quanti secondi riprovare. Il controller di questa lezione risponde `429` a chi va più veloce di cinque richieste al secondo e, quando è carico, anche a chi va piano: durante le prove del correttore è sempre carico.
> - **Le credenziali fuori dal codice**: la parola d'ordine non si scrive nel programma, perché il programma finisce in un repository e viene letto da tutti; si legge da un file protetto, da una variabile d'ambiente o da un gestore di segreti.
>
> **Perché conta.** Un programma che cambia sempre tutto, anche quando non serve, genera allarmi e interruzioni a ogni giro, e nasconde nel rumore il cambiamento vero; uno che cade al primo `429` lascia il dispositivo a metà.

**Compito.** `p2.py DESTINAZIONE VIA` (per esempio `p2.py 172.20.0.0/24 10.X.26.7`; la tua coppia è in `dati/variante.txt`):

1. legge indirizzo dell'API, utente e parola d'ordine da `dati/credenziali.json` (il percorso è relativo alla cartella della lezione, da cui il correttore lo lancia); la parola d'ordine non compare nel programma;
2. se l'API rifiuta le credenziali, esce con codice 2 senza fare altre richieste;
3. riaccende (stato `su`) tutte le interfacce giù, tranne quelle con descrizione `riserva`;
4. fa in modo che per `DESTINAZIONE` ci sia una rotta sola, via `VIA`: se non c'è la crea, se c'è già uguale non fa niente, se c'è ma passa da un altro indirizzo la sostituisce;
5. quando l'API risponde `429`, aspetta i secondi di `Retry-After` e rifà la stessa richiesta;
6. stampa una riga sola di JSON con cosa ha fatto, ed esce con 0:

```text
{"riaccese": ["porta3", "porta17"], "rotta": "aggiunta"}
```

dove `riaccese` è l'elenco delle interfacce riaccese in questo giro (vuoto se nessuna) e `rotta` è `aggiunta`, `presente` o `sostituita`. Basta la libreria standard di Python (`urllib.request`, `json`).

Il correttore riaccende il controller, con il dispositivo com'era all'inizio, e lancia `p2.py` in `cli` quattro volte, al massimo novanta secondi ciascuna: la prima volta controlla la riga stampata, le interfacce, la rotta, e che dopo ogni `429` la stessa richiesta sia tornata; la seconda volta controlla che stampi `[]` e `presente` e che nel registro non ci siano richieste che cambiano qualcosa (`PATCH`, `POST`, `PUT`, `DELETE`; quella della sessione non conta); poi cambia la rotta come farebbe un collega, a mano, verso un altro indirizzo, e la terza volta si aspetta `sostituita` e la rotta di nuovo giusta; la quarta volta mette una parola d'ordine sbagliata nel file e si aspetta il codice 2, senza altre richieste. Alla fine rimette il file com'era.

**Verifica.** `sudo ../../../verifica.sh 23 2 2`

<details><summary>Indizio 1</summary>

Comincia da un programma che prende il token e stampa la prima pagina delle interfacce. Cosa fa `urllib.request.urlopen` quando la risposta è `401` o `429`: restituisce la risposta, o fa qualcos'altro? Cerca `HTTPError` in `pydoc3 urllib.error`.

</details>

<details><summary>Indizio 2</summary>

Il correttore dice che sono rimaste interfacce giù, ma il tuo programma le ha riaccese tutte? Quante ne ha lette? Guarda l'ultimo campo di ogni pagina dell'elenco.

</details>

<details><summary>Indizio 3</summary>

La seconda volta il registro mostra un `POST` o un `PATCH`? Cosa sa già il tuo programma, prima di cambiare una cosa, dello stato di quella cosa?

</details>

**Dopo.** Cosa succede se due copie di `p2.py` girano nello stesso momento? Fra il momento in cui leggi le rotte e quello in cui sostituisci la tua, cosa potrebbe cambiare, e come se ne accorgerebbe un'API che lo prevede (cerca `If-Match` e `412` nella RFC 9110)? Ansible e Terraform fanno lo stesso lavoro per molti dispositivi: quale parte del tuo programma è quella che loro chiamano «piano»?

---

## Diario

Domande numerate, risposte e correzioni di questa lezione.


---

← [Lezione 1](l1-socketEScapy.md) · ↑ [Modulo 23](README.md) · → [Lezione 3](l3-ansible.md)
