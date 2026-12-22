---
tags:
  - lezione
  - reti
aliases:
  - Reti 20.1 — Dai namespace a Docker
---
# Reti 20.1 — Dai namespace a Docker

Un container, per la rete, è un processo dentro un namespace di rete: proprio ciò che costruisci dal modulo 01. Docker aggiunge un ponte, un cavo virtuale per container, un NAT verso fuori e una traduzione per ogni porta pubblicata. Qui guardi la rete di un container vero, la rifai a mano con i namespace e rispondi su quella che Docker ha costruito.

```sh
cd ~/formazione_sou/studio/lab/reti
sudo ./prepara.sh 20 1 && cd palestra/m20/l1
cat dati/variante.txt
```

> [!info] Le ipotesi di tutta la lezione
> - Hai fatto i moduli 01-07 (namespace, veth, ponti, NAT con nftables) e il 14 (nftables e conntrack).
> - I problemi 0 e 2 si fanno nella VM `reti-docker` (`vagrant up reti-docker`, poi `vagrant ssh reti-docker`), che ha Docker. Il problema 1 si fa in tutte e due le VM: usa solo i namespace.
> - **Docker** fa partire i container dalle **immagini** (un sistema di file pronto, scaricato da un registro come Docker Hub). Il demone `dockerd` crea per ogni container i suoi namespace, fra cui quello di rete. I pacchetti di Docker per Rocky non portano pagine di manuale: ci sono `docker run --help`, `docker network --help`, `docker inspect --help` e la documentazione di Docker sulle reti (*Networking overview*, su docs.docker.com).
> - **`nsenter`** (*namespace enter*, «entra nei namespace», pagina `nsenter(1)`): lancia un comando dentro i namespace di un processo già acceso; con il numero del processo di un container, si guarda la sua rete con gli strumenti dell'host.
> - Sulla Rocky 9 della VM, Docker scrive le sue regole con `iptables`, che su Rocky è la variante che scrive in nftables (*iptables-nft*): le regole si leggono anche con `nft list ruleset`.

## La mappa

| # | Problema | Tipo | Stato |
|---|---|---|---|
| 0 | Previsioni — la rete di un container | Previsioni | — |
| 1 | `p1.sh` — la rete di Docker, a mano | Costruisci | — |
| 2 | `risposte.txt` — la rete che ha costruito Docker | Risposte | — |

---

## Problema 0 — Previsioni

**Situazione.** Nella VM `reti-docker` accendi un container `nginx` con la porta 80 pubblicata sulla 8080 dell'host, e guardi la sua rete da fuori e da dentro.

> [!info] Il contesto
> **Lo scenario.** «Il container è acceso ma il servizio non si raggiunge»: per capire dove si ferma una richiesta bisogna sapere cosa ha costruito Docker, e in che ordine la attraversa un pacchetto.
> - **La rete `bridge`**: la rete predefinita di Docker. Un ponte Linux sull'host, `docker0`, con un indirizzo che fa da router per i container; ogni container ha una coppia veth, un capo nel container (`eth0`) e uno sull'host, attaccato al ponte.
> - **Porta pubblicata** (`-p 8080:80`): una regola di NAT sull'host che traduce le connessioni alla porta 8080 dell'host verso la porta 80 del container. Verso fuori, i container escono con un masquerade, come la LAN di casa del modulo 07.
> - **Le reti definite dall'utente** (`docker network create`): ponti in più, con un servizio DNS di Docker dentro, così i container si trovano per nome.
>
> **Perché conta.** Docker, Podman, Kubernetes: sotto, è sempre la stessa rete di namespace, veth, ponti e regole di NAT. Chi la sa leggere ripara i guasti senza riavviare a caso.

**Compito.** Per ogni riga scrivi **prima** cosa ti aspetti, poi lanciala.

```sh
docker run -d --name web -p 8080:80 docker.io/library/nginx:alpine
ip -br addr show docker0                                   # il ponte di Docker: che indirizzo ha?
docker network inspect bridge | grep -E '"Subnet"|"Gateway"|"IPv4Address"'   # la rete e chi c'è dentro
P=$(docker inspect -f '{{.State.Pid}}' web); echo $P       # il processo del container, visto dall'host
sudo nsenter -t $P -n ip -br addr                          # la rete vista da dentro: quali interfacce?
sudo nsenter -t $P -n ip route                             # e da dove esce il container?
ip -br link | grep veth                                    # e il capo della veth sull'host?
sudo nft list ruleset | grep -n 8080                       # chi traduce la porta 8080?
curl -s localhost:8080 | head -n 4                         # dall'host
docker run --rm docker.io/library/busybox wget -qO- http://web/ 2>&1 | head -n 2   # da un altro container, per nome?
docker rm -f web
```

**Verifica.** A mano, con Claude.

**Dopo.** Il processo del container ha un numero anche sull'host: cosa vuol dire, per l'isolamento? Perché l'altro container non trova `web` per nome sulla rete `bridge`, e su una rete definita dall'utente sì? Da quale catena di nftables passa una connessione alla porta 8080 che arriva da fuori della VM, e da quale una che parte dall'host stesso?

---

## Problema 1 — `p1.sh`: la rete di Docker, a mano

**Situazione.** Prima di fidarti di Docker, rifai la sua rete con i namespace: un host, due «container» sul ponte dell'host, un client fuori. Il container `c1` ha un servizio sulla porta 80, pubblicato su una porta dell'host.

```text
                          host
          +-------------------------------------+
 +----+   |  ponte0 172.17.0.1/16               |   eth0          +-------+
 | c1 |---|--+                                  |-----------------| fuori |
 +----+   |  |                       10.X.20.1  |      10.X.20.100 +-------+
 +----+   |  |                                  |
 | c2 |---|--+                                  |
 +----+   +-------------------------------------+
 c1 172.17.0.2/16, c2 172.17.0.3/16, eth0 in tutti e due
```

> [!info] Il contesto
> **Lo scenario.** È la rete che Docker costruisce per ogni host; Podman e il plugin `bridge` delle reti di Kubernetes fanno quasi lo stesso.
>
> **Perché conta.** Un ponte, due veth, due regole di NAT: quando li hai scritti tu, nessun comando di Docker è più una scatola chiusa.

**Compito.** `p1.sh` costruisce da zero la rete del disegno, con il prefisso `10.X` della variante:

- in `host` il ponte `ponte0` con `172.17.0.1/16`; `c1` e `c2` attaccati al ponte con una veth ciascuno, con gli indirizzi del disegno e l'uscita verso `172.17.0.1`;
- `host` inoltra i pacchetti; `c1` e `c2` escono verso `fuori` con l'indirizzo di `host`;
- la porta della variante di `10.X.20.1` porta alla porta 80 di `c1`;
- in `c1` il servizio del kit sulla porta 80: `bash dati/servizio.sh c1 80` (risponde con il nome del namespace e con l'indirizzo di chi gli parla).

Il correttore controlla il ponte, che `c1` raggiunga `c2` e `fuori`, che `fuori` non raggiunga `c1` direttamente; poi accende il servizio del kit in `fuori` e controlla che `fuori` veda `c1` con l'indirizzo di `host`, e che la porta pubblicata porti al servizio di `c1`.

**Verifica.** `sudo ../../../verifica.sh 20 1 1`

<details><summary>Indizio 1</summary>

Comincia dal ponte e dai due container: si parlano? Poi `fuori`: perché non risponde a `c1`, anche se i pacchetti gli arrivano?

</details>

<details><summary>Indizio 2</summary>

Le due traduzioni del modulo 07: una cambia la sorgente di chi esce, l'altra la destinazione di chi entra. In quale gancio di nftables va ognuna, e su quale interfaccia di `host`?

</details>

**Dopo.** Docker pubblica la porta anche per chi la chiama dall'host stesso (`curl localhost:8080`): il tuo `host` ci riesce? Cosa servirebbe (pensa al gancio *output*)? E se `c2` chiama `10.X.20.1` sulla porta pubblicata?

---

## Problema 2 — La rete che ha costruito Docker

**Situazione.** Nella VM `reti-docker`, `prepara.sh` ha acceso il container `lab-web` (nginx), con la porta 80 pubblicata sulla porta della variante, e lo ha collegato anche a una rete definita dall'utente, `lab-rete`. Rispondi leggendo il sistema.

> [!info] Il contesto
> **Lo scenario.** Davanti a un container che non risponde, le prime domande sono sempre queste: in che rete sta, con che indirizzo, quale interfaccia dell'host è la sua, quale regola traduce la sua porta.
>
> **Perché conta.** Le stesse domande valgono per un pod di Kubernetes (lezione 2), dove gli strumenti di Docker non ci sono più e resta solo la rete di Linux.

**Compito.** In `risposte.txt`, una riga per chiave:

```text
rete_dei_container: ...
porta_del_ponte: ...
indirizzo_di_lab_web: ...
interfaccia_di_lab_web_sull_host: ...
destinazione_riscritta: ...
interfacce_di_lab_web: ...
chi_risponde_al_dns_su_lab_rete: ...
```

- `rete_dei_container`: la rete della rete `bridge`, nella forma indirizzo/prefisso;
- `porta_del_ponte`: l'indirizzo con cui i container della rete `bridge` escono (il loro router);
- `indirizzo_di_lab_web`: l'indirizzo di `lab-web` sulla rete `bridge`;
- `interfaccia_di_lab_web_sull_host`: il nome del capo della veth di `lab-web` (quella della rete `bridge`) che sta sull'host;
- `destinazione_riscritta`: dove la regola di Docker manda le connessioni alla porta pubblicata, nella forma indirizzo:porta;
- `interfacce_di_lab_web`: quante interfacce di rete ha `lab-web`, senza contare `lo`;
- `chi_risponde_al_dns_su_lab_rete`: l'indirizzo a cui un container di `lab-rete` manda le domande DNS.

Il correttore legge le risposte vere da Docker, nel momento in cui controlla.

**Verifica.** `sudo ../../../verifica.sh 20 1 2`

<details><summary>Indizio 1</summary>

Il capo della veth sull'host: dentro il container, un file in `/sys/class/net/eth0/` dice il numero dell'interfaccia dall'altra parte del cavo. Dove trovi, sull'host, l'interfaccia con quel numero?

</details>

<details><summary>Indizio 2</summary>

Il DNS di una rete definita dall'utente: guarda `/etc/resolv.conf` dentro `lab-web`, e cerca nella documentazione di Docker cosa dice del server DNS incorporato (*embedded DNS server*).

</details>

**Dopo.** Perché il DNS di Docker risponde a un indirizzo di `lo` dentro il container, e non a uno della rete? Cosa cambia per `lab-web` se il demone di Docker si riavvia?

---

## Diario

Domande numerate, risposte e correzioni di questa lezione.


---

↑ [Modulo 20](README.md) · → [Lezione 2](l2-kubernetesConKind.md)
