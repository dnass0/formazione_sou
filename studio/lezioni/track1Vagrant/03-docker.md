---
tags:
  - lezione
  - docker
aliases:
  - Track1 Vagrant 03 — Docker
---
# Track1 Vagrant 03 — Docker

Una VM porta con sé un sistema operativo intero: kernel, servizi, disco. Un container porta solo un'applicazione e ciò che le serve, e usa il kernel della macchina su cui gira. Per questo parte in un secondo e si sposta facilmente: è quello che farà il container del ping pong.

Docker non gira sul Mac in questo lab: lo installi **dentro** una macchina di Vagrant.

```sh
./prepara.sh 03 && cd palestra/l03
```

## La mappa

| # | Problema | Tipo | Stato |
|---|---|---|---|
| 1 | Docker nella macchina | Progetto | ✅ |
| 0 | Previsioni — cosa fa `docker run` | Previsioni, Sulla VM | ✅ |
| 2 | L'eco | Progetto | ✅ |
| 3 | Chi lo riaccende? | Progetto | ✅ |

Il problema 0 viene dopo l'1: servono una macchina con Docker per lanciare le righe.

---

## Problema 1 — Docker nella macchina

**Situazione.** Ti serve una macchina con Docker pronto all'uso, configurata solo dal provisioner.

> [!info] Il contesto
> **Lo scenario.** Ogni nodo del ping pong dovrà avere Docker: conviene saperlo installare in modo ripetibile su una macchina sola.
> - **Docker** (inglese, «scaricatore di porto», da *dock*, «banchina»): il programma, uscito nel 2013, che ha reso i container facili da usare. Il simbolo è una balena che trasporta container, come una nave cargo.
> - **Container** (inglese, «contenitore»): il nome viene dai container delle navi, scatole di misura standard che si caricano su qualsiasi nave o camion senza sapere cosa contengono. Qui è un processo Linux isolato, con un suo file system, una sua rete e i suoi limiti di risorse.
> - **Docker Engine**: la parte che lavora davvero, il servizio `dockerd` (*docker daemon*). Il comando `docker` è solo un cliente che gli parla attraverso un socket, il file `/var/run/docker.sock`. Chi può scrivere su quel socket comanda Docker, cioè di fatto è root: per questo di base ci vuole `sudo`, a meno di entrare nel gruppo `docker`.
> - **Repository di Docker**: le distribuzioni hanno un loro pacchetto (spesso vecchio, a volte assente: Rocky propone Podman al suo posto); Docker pubblica un repository suo, `docker-ce` (*Community Edition*), con le istruzioni per ogni distribuzione sul sito `docs.docker.com/engine/install`.
>
> **Perché conta.** Un'installazione fatta a mano «una volta» non è nel provisioner: al ping pong le macchine sono due, e al collaudo nuove.

**Compito.** In `palestra/l03` un nuovo `Vagrantfile`, una macchina:

- hostname `docker1`, indirizzo `192.168.56.20`;
- il servizio Docker attivo e abilitato all'avvio;
- l'utente `vagrant` usa `docker` **senza** `sudo`.

Tutto dal provisioner.

**Verifica.** `../../verifica.sh 03 1`

> [!question]- Indizio 1
> Sulla pagina di installazione di Docker Engine scegli la tua distribuzione: i passi sono comandi di shell, quindi diventano un provisioner shell quasi così come sono. Quale dei passi chiede una conferma da tastiera?

> [!question]- Indizio 2
> `docker` funziona con `sudo` ma non senza, anche dopo averti messo nel gruppo giusto? Il gruppo è scritto in `/etc/group`, ma la tua sessione SSH lo ha letto quando è nata. Cosa devi fare perché la sessione lo rilegga?

**Dopo.** Chi gira come processo dopo l'installazione (`ps -ef | grep -E 'dockerd|containerd'`)? Di chi è il file `/var/run/docker.sock` e con quali permessi? Perché entrare nel gruppo `docker` è quasi come avere `sudo`?

---

## Problema 0 — Previsioni

**Situazione.** Prima di far girare un container vero, conviene sapere cosa succede quando lo si lancia.

> [!info] Il contesto
> - **Immagine** (*image*): lo stampo del container, un file system a strati (*layer*) in sola lettura, più qualche metadato (il comando da lanciare, le porte usate). È per i container quello che la box è per Vagrant.
> - **Registry** (inglese, «registro»): il magazzino delle immagini. Quello predefinito è Docker Hub. Il nome completo di un'immagine è `registry/utente/nome:tag`; `ealen/echo-server` vuol dire Docker Hub, utente `ealen`, nome `echo-server`, tag `latest`.
> - **Tag** (inglese, «etichetta»): la versione dell'immagine. Se non lo scrivi è `latest`, che vuol dire solo «quella senza etichetta», non per forza la più recente.
>
> **Cosa fa `docker run`, nell'ordine.**
> 1. Il comando `docker` manda la richiesta a `dockerd` attraverso il socket.
> 2. `dockerd` cerca l'immagine fra quelle scaricate; se manca, la scarica dal registry, strato per strato (*pull*).
> 3. Crea il container: sopra gli strati dell'immagine aggiunge uno strato scrivibile, tutto suo. È qui che finiscono i file che il container scrive.
> 4. Lo avvia (attraverso `containerd` e `runc`): il kernel crea un processo in **namespace** separati (una sua vista dei processi, della rete, dei mount, del nome della macchina) e lo mette in un **cgroup** che ne limita le risorse. Il processo vede il file system del container come `/`.
> 5. Se hai chiesto di **pubblicare** una porta, `dockerd` aggiunge una regola al firewall del kernel: ciò che arriva a quella porta della macchina va alla porta del container.
> 6. Il container vive finché vive il suo processo principale. Quando quel processo finisce, il container si ferma ma **non sparisce**: resta, fermo, con il suo strato scrivibile, finché non lo rimuovi.
>
> **Perché conta.** Un container fermo occupa ancora il suo nome: lanciarne un altro con lo stesso nome fallisce. Succederà nel ping pong.

**Compito.** Entra nella macchina (`vagrant ssh`). Per ogni riga scrivi **prima** cosa ti aspetti, poi lanciala.

```sh
docker version
docker images
docker run hello-world
docker images
docker ps
docker ps -a
docker run hello-world
docker ps -a
docker run --rm hello-world
docker ps -a
```

**Verifica.** A mano, con Claude.

**Dopo.** Perché la seconda `docker run hello-world` è più veloce della prima? Quanti container ci sono alla fine, e perché non tre? Che differenza c'è fra `docker ps` e `docker ps -a`?

---

## Problema 2 — L'eco

**Situazione.** `ealen/echo-server` è un piccolo server web che risponde a ogni richiesta descrivendola: chi l'ha fatta, con quali intestazioni, su quale macchina gira. È il container del ping pong.

> [!info] Il contesto
> **Lo scenario.** Un servizio web in un container, raggiungibile da fuori.
> - **Echo server** (inglese, «server eco»): un server che rimanda indietro ciò che riceve. Serve a provare reti, proxy e bilanciatori.
> - **Porta del container e porta della macchina**: il server ascolta su una porta *dentro* il container, nel suo namespace di rete. Da fuori non si vede finché non la pubblichi su una porta della macchina, e le due porte possono essere diverse. Quale porta usa il server dentro il container lo dice la pagina dell'immagine su Docker Hub.
> - **Detached** (inglese, «staccato»): un container lanciato in modo da non occupare il terminale, come un processo in background.
>
> **Perché conta.** Il correttore e il revisore del ping pong vedono solo la porta pubblicata. Un container acceso ma non pubblicato, per loro, non esiste.

**Compito.** Sulla macchina `docker1`, a mano con `vagrant ssh` (non serve il provisioner, per ora):

- un container di nome `eco`, dall'immagine `ealen/echo-server`, in esecuzione staccato dal terminale;
- dal Mac, `http://192.168.56.20:8080/` risponde con la descrizione della richiesta.

**Verifica.** `../../verifica.sh 03 2`

> [!question]- Indizio 1
> `docker run --help`: quali opzioni danno un nome, staccano il container dal terminale e pubblicano una porta? La forma della pubblicazione è `porta della macchina:porta del container`.

> [!question]- Indizio 2
> «The container name "/eco" is already in use»? Rileggi il passo 6 del problema 0.

**Dopo.** Apri `http://192.168.56.20:8080/` nel browser del Mac: quale `hostname` ti dice? È il nome della VM? Che cos'è, allora? Guarda il processo del server da *fuori* del container, con `ps -ef` sulla VM: chi è il suo genitore?

---

## Problema 3 — Chi lo riaccende?

**Situazione.** La macchina si riavvia. Il container torna su da solo?

> [!info] Il contesto
> **Lo scenario.** Al ping pong conta sapere esattamente chi accende e chi spegne il container. Se lo riaccende Docker da solo dopo un riavvio, mentre l'altro nodo lo sta già facendo girare, i container diventano due.
> - **Restart policy** (inglese, «regola di riavvio»): ciò che `dockerd` fa con un container quando si ferma, o quando `dockerd` stesso riparte all'avvio della macchina. Si decide quando si crea il container.
>
> **Perché conta.** È la stessa domanda di systemd (`Restart=` e servizio abilitato, lezione 11 di AdminLinux), con un attore in più: Docker riaccende i container solo se Docker stesso parte all'avvio.

**Compito.** Dopo un riavvio della macchina (`vagrant reload`), il container `eco` risponde ancora a `http://192.168.56.20:8080/`, senza che nessuno entri a riaccenderlo.

**Verifica.** `../../verifica.sh 03 3` (riavvia la macchina con `vagrant reload` e controlla).

> [!question]- Indizio 1
> In `docker run --help` cerca la parola `restart`. Quali valori accetta? Nel manuale di Docker (`docs.docker.com`, pagina *Start containers automatically*) c'è la differenza fra i quattro.

**Dopo.** Che differenza c'è fra `always` e `unless-stopped` se fermi tu il container con `docker stop` e poi riavvii la macchina? Per il ping pong, quale regola di riavvio vorresti, e perché forse nessuna?

---

## Diario

Domande numerate, risposte e correzioni di questa lezione.

### Problema 1 — 28/12/2026

Docker Engine installato dal provisioner con il repository di Docker per Rocky; correttore 7/7. La teoria è nel [Capitolo 34, §14](../../../docs/libro/34-vagrant-docker.md#14-docker-engine).

Errori e cosa me li ha fatti capire:

- Claude aveva detto che Rocky non è nell'elenco della documentazione: corretto dall'utente, la pagina c'è.
- Installazione dei pacchetti senza la risposta automatica: vista confrontandola con la prima riga.
- `$USER` nello script: lì è l'utente che lancia, cioè `root`, non `vagrant`.
- Regola del firewall per `docker`: tolta, il comando parla con il servizio attraverso un socket locale, non dalla rete.
- `NO la macchina default è accesa` letto come «la macchina è accesa»: interrotto `vagrant up` e spenta la macchina. Il testo dice ciò che il correttore vuole trovare, il `NO` che non è così.

### Problema 0 — 28/12/2026

> **D1.** Dopo un `docker run hello-world`, cosa mostrano `docker ps` e `docker ps -a`?
> **R.** Il primo niente, il secondo il container `Exited`. ✅

> **D2.** Altri due lanci, uno con `--rm`: quanti container in `docker ps -a`?
> **R.** «0 se riutilizza quello di prima, 1 se non lo riusa» ❌: sono 2, `run` ne crea sempre uno nuovo e `--rm` cancella solo il proprio.

> **D3.** Due volte `docker run --name eco`, con il primo container fermo?
> **R.** «Riparte il container fermo» ❌: errore, il nome è occupato.

### Problema 2 — 28/12/2026

Correttore 4/4. Errori e cosa me li ha fatti capire:

- Porta del server cercata in `docker run --help`: lì ci sono le opzioni, la porta la dice la pagina dell'immagine.
- `-h` per il nome del container: è l'hostname visto da dentro.
- Nome dell'immagine usato come nome del container; poi forma giusta, con nome e porta diversi da quelli del compito.

> **D1.** Quale `hostname` mostra la pagina?
> **R.** `192.168.56.20` ✅: è l'indirizzo chiesto dal browser. Il nome del container sta sotto `environment`.

> **D2.** Che cos'è il codice sotto `environment`?
> **R.** L'ID del container. ✅

### Problema 3 — 28/12/2026

Correttore 5/5. Regola scelta: `always`.

- Valore `yes` per la regola di riavvio: non esiste, scelto dopo la tabella dei quattro valori.
- `--restart` senza valore: Docker ha preso il nome dell'immagine come valore e ha detto che mancava l'immagine.

> **D1.** Dopo `vagrant reload` il container risponde ancora?
> **R.** No ✅, «perché è un comando e va riavviato» ❌: il container esiste ancora, ma la sua regola è `no`.

> **D2.** Un valore scritto male nella regola viene salvato? (domanda sua)
> **R.** No: `dockerd` lo rifiuta ed elenca i quattro validi. Provato con `alwais`.

> **D3.** Quale regola per il ping pong?
> **R.** Non `always`: al riavvio partirebbero tutti e due, e il momento lo vogliamo decidere noi. ✅


---

← [Lezione 02](02-devops-everywhere.md) · ↑ [Il percorso](00-percorso.md) · → [Lezione 04](04-due-nodi.md)
