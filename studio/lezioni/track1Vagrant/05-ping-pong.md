---
tags:
  - lezione
  - vagrant
  - docker
aliases:
  - Track1 Vagrant 05 — ping_pong
---
# Track1 Vagrant 05 — `ping_pong`

Il secondo esercizio del contest. Il testo originale:

> Creare un progetto Vagrant a due nodi Linux con dentro Docker. Solamente un nodo alla volta deve girare il container `ealen/echo-server`. Ogni 60 secondi, il container deve migrare sul nodo "scarico". Questo significa che il container è come se facesse ping pong da un nodo all'altro. Potete utilizzare quello che volete, soluzioni particolari con Bash, orchestratori di container, Jenkins, linguaggi vari. Lo scopo dell'attività non è puramente tecnico. Si vuole testare la capacità di trovare soluzione anche temporanee ma funzionanti.

Dalla lezione 04 hai i due nodi e sai spostare il container a mano. Manca la parte difficile: **chi** lo sposta, ogni 60 secondi, senza di te.

```sh
./prepara.sh 05 && cd palestra/l05
```

Come per la lezione 02, il progetto può stare in un repository tuo: `PROGETTO=~/percorso ../../verifica.sh 05`. Spegni le macchine della lezione 04 prima di accendere queste: usano gli stessi indirizzi.

## La mappa

| # | Problema | Tipo | Stato |
|---|---|---|---|
| 1 | La partita | Progetto (lungo) | ✅ |
| 2 | Il collaudo | Progetto (lungo) | ✅ |

---

## Problema 1 — La partita

**Situazione.** Il container deve rimbalzare da un nodo all'altro ogni minuto, da solo, dal momento in cui il revisore lancia `vagrant up`.

> [!info] Il contesto
> **Lo scenario.** È un caso piccolo di un problema vero: decidere dove gira un servizio in un gruppo di macchine. Lo fanno gli **orchestratori** (inglese *orchestrator*, «chi dirige l'orchestra»), come Kubernetes o Docker Swarm. Qui puoi usarne uno, o costruire una soluzione tua, anche «temporanea ma funzionante», come chiede il testo.
> - **Il punto difficile è il coordinamento**: due nodi devono essere d'accordo su chi tiene il container *adesso*. Se si sbagliano, i container sono due o nessuno.
> - **Chi decide** può stare in posti diversi: su un nodo che comanda l'altro, su entrambi i nodi con una regola comune, su una terza macchina, in un orchestratore. Ogni scelta ha un punto debole diverso: cosa succede se quel «chi» si spegne?
> - **Strumenti per «ogni N secondi»** li conosci già dal lab AdminLinux: un ciclo con `sleep` in un servizio di systemd, cron, i timer di systemd. Attento: cron ha la risoluzione di un minuto.
> - **Nodo scarico**: quello che in quel momento non fa girare il container.
>
> **Perché conta.** È l'esercizio «difficile» del contest, e il testo dice cosa valuta: trovare una soluzione che funzioni, e saperne spiegare i limiti.

**Compito.** Nella cartella del progetto un `Vagrantfile` (e i file che servono) con due nodi, come nella lezione 04:

| Nome per Vagrant | Hostname | Indirizzo |
|---|---|---|
| `node1` | `node1` | `192.168.56.11` |
| `node2` | `node2` | `192.168.56.12` |

- su entrambi Docker; il container dall'immagine `ealen/echo-server` risponde sulla porta `8080` del nodo che lo fa girare;
- **un solo** nodo alla volta fa girare il container: mai due insieme;
- ogni 60 secondi (con qualche secondo di tolleranza) il container passa sull'altro nodo; il buco senza risposta durante il passaggio dura pochi secondi;
- tutto parte da solo dopo `vagrant up`: nessun comando a mano, nessuno script lasciato acceso sul Mac;
- un `README.md` che spiega come funziona la tua soluzione e quali sono i suoi limiti.

**Verifica.** `../../verifica.sh 05 1`: guarda i due indirizzi ogni 2 secondi per 200 secondi (con `OSSERVA=300` davanti, più a lungo) e disegna la partita: `1` risponde il nodo 1, `2` il nodo 2, `.` nessuno, `X` tutti e due.

> [!question]- Indizio 1
> Scomponi prima di scrivere. Quali sono i pezzi? Qualcosa che *misura il tempo*, qualcosa che *sa dove sta il container adesso*, qualcosa che *lo sposta*. Per ogni pezzo: dove gira? Lo spostamento a mano lo sai già fare (lezione 04, problema 3).

> [!question]- Indizio 2
> Se un nodo deve comandare l'altro, gli serve un modo per entrarci senza password: quale meccanismo hai usato negli Step 6 e 7 fra due VM? E chi genera le chiavi, se tutto deve nascere dal provisioner?

> [!question]- Indizio 3
> E se nessun nodo comandasse l'altro? Se tutti e due guardassero lo stesso orologio, cosa potrebbe dire l'orologio a ciascun nodo su chi tocca adesso? Cosa succede se gli orologi dei due nodi non sono d'accordo?

> [!question]- Indizio 4
> La partita mostra `X`? Pensa all'ordine dello spostamento (lezione 04, problema 3) e alla regola di riavvio del container (lezione 03, problema 3). Mostra buchi lunghi? Guarda quanto ci mette ad accendersi il container: l'immagine c'è già su quel nodo, o la scarica ogni volta?

**Dopo.** Cosa succede alla partita se spegni `node1` con `vagrant halt node1`? E se lo riaccendi? Se ci fosse un terzo nodo, la tua soluzione andrebbe riscritta o solo allargata? Quale soluzione «da grandi» useresti in produzione al posto della tua?

---

## Problema 2 — Il collaudo

**Situazione.** Come per `devops_everywhere`: il revisore parte da una cartella nuova e da macchine mai esistite.

> [!info] Il contesto
> **Lo scenario.** Al primo `vagrant up` i nodi nascono, installano Docker, scaricano l'immagine: la partita comincia solo dopo. Il revisore deve vederla partire da sola.
>
> **Perché conta.** Le soluzioni che funzionano «dopo un po' di mani» si scoprono qui: chiavi copiate a mano, un servizio avviato con `vagrant ssh`, un'immagine scaricata una volta e mai più.

**Compito.** Nessun cambiamento nuovo: il problema 1 deve passare anche con il progetto copiato in una cartella nuova e acceso da zero.

**Verifica.** Spegni prima i tuoi nodi (`vagrant halt`: la copia usa gli stessi indirizzi), poi `../../verifica.sh 05 2`. Il correttore copia il progetto, lancia `vagrant up`, aspetta fino a due minuti la prima risposta, osserva la partita e alla fine distrugge la copia. Una decina di minuti.

**Dopo.** Quanto ci mette la partita a cominciare dopo `vagrant up`, e perché? Cosa scriveresti nel README perché il revisore non pensi che sia rotta in quel tempo?

---

## Diario

Domande numerate, risposte e correzioni di questa lezione.

### Problema 1 — 29/12/2026

**La mia idea:** uno script per nodo. Tutti e due guardano l'ora: minuto pari a `node1`, dispari a `node2`. Non si parlano.

> **D1.** Chi sposta il container, se il ciclo sta nel provisioner?
> **R.** Non può: `vagrant up` aspetterebbe per sempre su `node1`, e dopo un riavvio non ripartirebbe. Il provisioner prepara, un servizio gioca.

> **D2.** Come fanno i due script a sapere di chi è il turno?
> **R.** Prima «un timer», che si sfasa perché i nodi nascono in momenti diversi; poi l'ora, con i minuti pari e dispari. ✅

> **D3.** Non sarebbe meglio usare i `ping`? (domanda sua)
> **R.** Il `ping` dice se la macchina è accesa, non se `eco` è acceso. Come controllo in più servirebbe `curl` sulla porta 8080.

> **D4.** `run` e `rm`, oppure `start` e `stop`?
> **R.** `start` e `stop`: si possono ripetere senza errori. `eco` lo crea il provisioner. ✅

Errori e cosa me li ha fatti capire:

- `08` e `09` in `$(( ))`: Bash li legge in base 8. Rimedio mio: togliere lo zero.
- `if $(( … ))` e `[ $(( … )) ]`: il primo esegue il numero come comando, il secondo è sempre vero.
- `$HOST` esiste in zsh, non in Bash.
- `if docker inspect` senza `!`: capito con il caso del primo `vagrant up`.
- `2>&1 /dev/null` senza `>`: `/dev/null` diventa un argomento di `inspect`. Capito stampando gli argomenti con `echo`.
- Provisioner `"file"` con destinazione `~`: vuole il percorso completo, nome compreso.
- `ExecStart=$(bash …)`: `$( )` la interpreta una shell, e quel file lo legge systemd.
- `file` dopo `shell`: i provisioner girano nell'ordine in cui sono scritti.
- `~` dentro `provision.sh` è `/root`.
- «Unit file does not exist» con il file al suo posto: etichetta SELinux `user_home_t` rimasta dopo `mv`. Risolto con `restorecon`.

> **D5.** Come avrei capito da solo che serviva un servizio? (domanda sua)
> **R.** Dal bisogno: resta acceso, riparte, si avvia con la macchina. È quello che fanno già `httpd`, `sshd` e `docker`.

> **D6.** Che cosa succede se `node1` si spegne?
> **R.** `node2` fa solo i suoi minuti dispari; nei pari non risponde nessuno. Scritto nei limiti del README.

> **D7.** Il primo turno può essere corto: e se ogni nodo cambiasse al secondo in cui è partito?
> **R.** Si sovrapporrebbero, perché partono in secondi diversi. ✅ Resta l'orologio, con una riga nei limiti del README. Dopo il collaudo, una seconda versione con le attese.

### Problema 2 — 29/12/2026

Passato al primo colpo, da macchine nuove: `vagrant up` in 204 s, partita già iniziata alla fine, 4 passaggi (59, 60, 61 s), mai due container insieme.

### Rifinitura — 29/12/2026

- **`start.sh`** sul Mac: accende i nodi, dà il via e mostra dove gira il container con i puntini. Non serve per far funzionare il progetto.
- Il contatore non bastava per accorgersi del cambio: serve ricordare **chi** girava al giro prima.
- La riga vuota ogni tanto: per un istante non risponde nessuno, e il nome vuoto sembrava un cambio.
- **Il via:** `start.sh` scrive la stessa ora (`date +%s`) su tutti e due i nodi, e `pingpong.sh` conta i minuti da lì. Senza il file vale `0`, cioè l'orologio normale.
- `contatore+=1` attacca un testo (`0111`), non somma. Previsto giusto.
- `vagrant up` su macchine che esistono già non porta i file nuovi: serve `vagrant provision`, e il servizio va riavviato (`restart`).

- **Due container insieme**, in un controllo del collaudo con 1 GiB di RAM: al cambio un nodo accende mentre l'altro sta ancora spegnendo. Rimedio: prima di accendere, il nodo controlla con `curl` che l'altro non risponda più. Se l'altro è spento, `curl -m 1` rinuncia dopo un secondo e si accende lo stesso.

Collaudo finale da macchine nuove, 1 GiB per nodo, 320 secondi di osservazione: 8 su 8. Passaggi a 62, 60, 60, 60 secondi, mai due insieme, buco più lungo 4 secondi.

La teoria è nel [Capitolo 34, §17](../../../docs/libro/34-vagrant-docker.md#17-un-proprio-script-come-servizio).


---

← [Lezione 04](04-due-nodi.md) · ↑ [Il percorso](00-percorso.md)
