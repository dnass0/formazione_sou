---
tags:
  - lezione
  - reti
aliases:
  - Reti 20.2 — Kubernetes con kind
---
# Reti 20.2 — Kubernetes con kind

Kubernetes mette i container in **pod** sparsi su più macchine, e promette tre cose: ogni pod ha un indirizzo suo, ogni pod raggiunge ogni altro pod senza NAT, e un **Service** dà a un gruppo di pod un nome e un indirizzo stabili. Qui guardi come lo mantiene un cluster vero, prevedi chi parla con chi sul filo e pubblichi un servizio tuo.

```sh
cd ~/formazione_sou/studio/lab/reti
sudo ./prepara.sh 20 2 && cd palestra/m20/l2
cat dati/variante.txt
```

> [!info] Le ipotesi di tutta la lezione
> - Hai fatto la lezione 1. Si lavora nella VM `reti-docker`.
> - **kind** (*Kubernetes IN Docker*): un cluster Kubernetes i cui nodi sono container Docker. `prepara.sh` crea il cluster `lab`, con un nodo di controllo (`lab-control-plane`) e due di lavoro (`lab-worker`, `lab-worker2`), se non c'è già (la prima volta ci vogliono un paio di minuti), e dà la configurazione di `kubectl` all'utente `vagrant`. I nodi stanno sulla rete Docker `kind`; la VM è il loro router.
> - **kubectl** è il client di Kubernetes: `kubectl get`, `describe`, `apply`, `exec`. La documentazione è su kubernetes.io (*Concepts*, *Services, Load Balancing, and Networking*); `kubectl explain RISORSA` la dà anche senza rete.
> - I pod del kit usano **agnhost**, l'immagine dei test di Kubernetes: `agnhost netexec` è un piccolo server HTTP (la pagina `/hostname` risponde con il nome del pod, `/clientip` con l'indirizzo di chi chiama), `agnhost connect HOST:PORTA` prova ad aprire una connessione TCP ed esce con 0 se ci riesce.
> - Nel namespace Kubernetes `lab` ci sono il pod `client`, il Deployment `web` (una replica) e i Service `web` e `web-np`: sono descritti in `dati/lab.yaml`. Su quali nodi stanno, e il NodePort, è in `dati/variante.txt`.

## La mappa

| # | Problema | Tipo | Stato |
|---|---|---|---|
| 0 | Previsioni — la rete di un cluster | Previsioni | — |
| 1 | `previsione.txt` — chi arriva al nodo di web | Previsione del filo | — |
| 2 | `p2.sh` — un servizio con due repliche | Costruisci | — |

---

## Problema 0 — Previsioni

**Situazione.** Il cluster `lab` è acceso da `prepara.sh`. Guardi nodi, pod, Service e le regole che li tengono insieme.

> [!info] Il contesto
> **Lo scenario.** «Il pod risponde, il Service no», «da un nodo va, dall'altro no»: in Kubernetes i guasti di rete stanno quasi sempre in uno di tre posti, la rete dei pod, le regole dei Service, il DNS del cluster.
> - **Pod**: uno o più container che condividono lo stesso namespace di rete, quindi lo stesso indirizzo.
> - **CNI** (*Container Network Interface*): lo standard con cui Kubernetes chiede a un programma di dare la rete a un pod. In kind il programma è **kindnet**: una veth per pod e, su ogni nodo, una rotta verso la rete dei pod di ogni altro nodo.
> - **Service**: un nome e un indirizzo virtuale (*ClusterIP*) per un gruppo di pod scelti per etichetta. Nessuna interfaccia ha quell'indirizzo: su ogni nodo **kube-proxy** scrive regole di NAT che traducono l'indirizzo del Service in quello di un pod. Le **EndpointSlice** sono l'elenco dei pod dietro un Service.
> - **NodePort**: un Service raggiungibile anche dalla stessa porta (fra 30000 e 32767) di ogni nodo.
> - **CoreDNS**: il DNS del cluster. Un Service `web` del namespace `lab` si chiama `web.lab.svc.cluster.local`.
>
> **Perché conta.** Il CKA chiede proprio questo: la connettività fra i pod, i tipi di Service, CoreDNS. Saperlo leggere sul cluster vale più di qualunque schema.

**Compito.** Per ogni riga scrivi **prima** cosa ti aspetti, poi lanciala. Al posto di `NODO` metti il nodo di `client`.

```sh
kubectl get nodes -o wide                                      # quanti nodi, con quali indirizzi?
kubectl get pods -A -o wide | grep -E 'kindnet|coredns|kube-proxy'   # chi fa la rete del cluster, e dove gira?
kubectl -n lab get pods -o wide                                # su quali nodi, con quali indirizzi?
docker exec NODO ip route                                      # come arriva quel nodo ai pod degli altri nodi?
kubectl -n lab get svc -o wide                                 # che indirizzi e porte hanno i Service?
kubectl -n lab get endpointslices                              # chi c'è dietro ogni Service?
docker exec NODO iptables -t nat -S KUBE-SERVICES | grep lab/web   # cosa ha scritto kube-proxy per i Service?
kubectl -n lab exec client -- /agnhost connect web:80 --timeout=3s; echo $?   # client raggiunge web per nome?
kubectl -n lab exec client -- cat /etc/resolv.conf             # chi risolve i nomi nel pod, con quali domini di ricerca?
curl -s http://$(docker inspect -f '{{.NetworkSettings.Networks.kind.IPAddress}}' NODO):NP/clientip   # dalla VM, al NodePort (NP della variante)
```

**Verifica.** A mano, con Claude.

**Dopo.** Perché `ip route` di un nodo non parla del ClusterIP del Service? Chi traduce, e in quale nodo, una connessione di `client` verso `web`? Perché `client` trova `web` con il solo nome? Con quale indirizzo ti vede `web` quando chiami il NodePort dalla VM, e perché?

---

## Problema 1 — Chi arriva al nodo di web

**Situazione.** Il correttore cattura sul cavo del nodo di `web` (la sua `eth0` sulla rete `kind`) le aperture di connessione (i SYN) verso le porte 8080 e del NodePort, in tre casi, uno alla volta:

1. **uno**: `client` apre una connessione verso il Service `web`, sulla porta 80;
2. **due**: dalla VM, una richiesta al NodePort del nodo **senza** `web`;
3. **tre**: dalla VM, una richiesta al NodePort del nodo **con** `web`.

I comandi esatti sono in `dati/casi.txt`. Prima di guardare, scrivi chi apre ogni connessione che passa, verso chi e su quale porta.

> [!info] Il contesto
> **Lo scenario.** È la domanda di ogni guasto di rete in un cluster: «il pacchetto arriva? Da chi sembra venire?». Le regole di kube-proxy cambiano destinazione e a volte anche sorgente: chi lo sa, sa anche dove catturare.
> - **I nomi nelle righe**: `client` e `web` sono i pod; `lab-control-plane`, `lab-worker`, `lab-worker2` i nodi; `host` la VM.
>
> **Perché conta.** Un server che vede l'indirizzo di un nodo invece di quello del client vero registra il chiamante sbagliato, e le regole di sicurezza basate sull'indirizzo smettono di funzionare.

**Compito.** In `previsione.txt` scrivi una riga per ogni SYN che passa sul cavo del nodo di `web`, nell'ordine:

```text
CASO da=NOME a=NOME porta=P
```

`CASO` è `uno`, `due` o `tre`; `P` è la porta di destinazione del SYN.

**Verifica.** `sudo ../../../verifica.sh 20 2 1`

<details><summary>Indizio 1</summary>

Nel caso uno: chi traduce l'indirizzo del Service, e prima o dopo che il pacchetto lasci il nodo di `client`? Il pacchetto che arriva al nodo di `web` porta ancora il ClusterIP?

</details>

<details><summary>Indizio 2</summary>

Nel caso due il nodo che riceve la richiesta non ha `web`: la deve girare all'altro nodo. Se lasciasse la sorgente com'è, da dove partirebbe la risposta di `web`, e dove arriverebbe? Cerca nella documentazione dei Service `externalTrafficPolicy`.

</details>

<details><summary>Indizio 3</summary>

Nel caso tre, il cavo del nodo vede il pacchetto prima o dopo la traduzione? E dopo, il pacchetto verso il pod passa ancora da `eth0`?

</details>

**Dopo.** Con `externalTrafficPolicy: Local`, cosa cambierebbe nei casi due e tre? Perché un pod non ha bisogno di NAT per parlare con un pod di un altro nodo, e cosa dovrebbe fare un cluster i cui nodi non possono instradare le reti dei pod (pensa al VXLAN del modulo 11)?

---

## Problema 2 — `p2.sh`: un servizio con due repliche

**Situazione.** Nel namespace `lab` serve un servizio nuovo, `api`, con due repliche, raggiungibile per nome dai pod del cluster e dalla VM attraverso un NodePort.

> [!info] Il contesto
> **Lo scenario.** È la prima cosa che si fa con ogni applicazione nuova in un cluster: un Deployment e uno o due Service. Il manifest YAML che la descrive finisce poi in un repository, e lo applica una pipeline.
> - **Deployment**: chiede a Kubernetes di tenere accese N copie (repliche) di un pod, rifacendole se muoiono.
> - **Etichette** (*labels*) e **selettore** (*selector*): il Service sceglie i suoi pod per etichetta; un errore di una lettera lascia il Service senza nessuno dietro, senza errori.
>
> **Perché conta.** Un Service senza endpoint, o con la porta di destinazione sbagliata, accetta il nome e rifiuta le connessioni: il guasto più comune dopo un rilascio.

**Compito.** `p2.sh` applica nel cluster, con `kubectl`, nel namespace `lab`:

- un Deployment `api` con due repliche di `agnhost netexec` sulla porta 8080 (l'immagine è quella di `dati/lab.yaml`);
- un Service `api` (ClusterIP) che porta la sua porta 80 alla porta 8080 dei pod di `api`;
- un Service `api-np` di tipo NodePort, con il NodePort della variante, verso la stessa porta dei pod.

Il correttore cancella `api` e `api-np` se ci sono, lancia `p2.sh`, aspetta le due repliche e controlla le EndpointSlice di `api`, che `client` raggiunga `api` sulla porta 80 per nome breve e per nome completo, e che dieci richieste dalla VM al NodePort di `lab-worker` arrivino a tutte e due le repliche.

**Verifica.** `sudo ../../../verifica.sh 20 2 2`

<details><summary>Indizio 1</summary>

`dati/lab.yaml` ha già un Deployment e due Service: quali campi cambiano per `api`? `kubectl` sa anche dire se il cluster accetterebbe un manifest senza applicarlo: cerca la prova a secco (*dry run*) in `kubectl apply --help`.

</details>

<details><summary>Indizio 2</summary>

Il Service c'è ma non porta a niente? Le EndpointSlice di `api` sono vuote? Confronta, lettera per lettera, il selettore del Service con le etichette dei pod (`kubectl get pods --show-labels`).

</details>

**Dopo.** Cosa succede alle connessioni in corso se una replica muore? Perché il NodePort risponde anche sul nodo dove non c'è nessuna replica di `api`? Quale tipo di Service useresti in un cloud vero, e chi gli darebbe un indirizzo?

---

## Diario

Domande numerate, risposte e correzioni di questa lezione.


---

← [Lezione 1](l1-daiNamespaceADocker.md) · ↑ [Modulo 20](README.md) · → [Lezione 3](l3-entrareEChiudere.md)
