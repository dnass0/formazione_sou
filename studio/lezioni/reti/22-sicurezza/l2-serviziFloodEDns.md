---
tags:
  - lezione
  - reti
aliases:
  - Reti 22.2 — Servizi esposti, SYN flood e DNS falso
---
# Reti 22.2 — Servizi esposti, SYN flood e DNS falso

Un server su internet viene scansionato dopo pochi minuti dall'accensione: chi lo fa cerca servizi lasciati aperti per sbaglio, e quando non trova niente prova a sommergerlo di richieste. Qui chiudi i servizi esposti di un server, lo fai reggere a un SYN flood e a chi tiene occupate le connessioni, e leggi in una cattura come si inganna un client con una risposta DNS falsa.

```sh
cd ~/formazione_sou/studio/lab/reti
sudo ./prepara.sh 22 2 && cd palestra/m22/l2
cat dati/variante.txt
```

> [!warning] Solo nel lab
> Come nella lezione 1: gli attacchi del kit si fanno solo nei namespace del lab. Una scansione o un flood verso sistemi altrui, senza permesso, è un reato, e un flood può fermare servizi di persone che non c'entrano.

> [!info] Le ipotesi di tutta la lezione
> - Hai fatto la lezione 1, i moduli 05 (TCP: apertura, code, `ss`) e 14 (nftables e conntrack), e il modulo 15 per il problema 3.
> - **La rete** (`bash dati/rete.sh`): una DMZ (*demilitarized zone*, «zona smilitarizzata»: la rete dei server raggiungibili da internet) dietro il router `gw`, con `srv` (`192.0.2.10`) e `mon` (`192.0.2.30`, la macchina del monitoraggio); su internet `attaccante` (`198.51.100.66`) e un cliente, `cli` (`203.0.113.50`).
> - **I servizi di `srv`**, del kit: il sito sulla porta 443 (serve cinquanta clienti alla volta, e aspetta un minuto chi apre una connessione e non chiede niente, come molti server veri), SSH sulla 22, le metriche sulla 9100, e Redis sulla 6379, un database in memoria, acceso su tutti gli indirizzi come per sbaglio: risponde a `PING` e a `GET segreto`. `bash dati/rete.sh redis-locale` riaccende i servizi con Redis solo su `127.0.0.1`.
> - **La configurazione di partenza di `srv`**: i SYN cookie sono spenti e la coda delle connessioni a metà è corta, come su certi sistemi lasciati con impostazioni vecchie.
> - **Gli attacchi**: `sudo bash dati/attacco.sh scansione 192.0.2.10` e `sudo bash dati/attacco.sh syn 192.0.2.10 443 SECONDI`, da `attaccante`.
- **Il provider non filtra**: il router di internet (`inet`) inoltra anche i pacchetti con una sorgente falsa. È un'ipotesi del lab: `rp_filter` lì è spento apposta. Molti provider veri li scartano (*ingress filtering*, BCP 38), e un flood con sorgenti false da quelle reti non parte nemmeno.

## La mappa

| # | Problema | Tipo | Stato |
|---|---|---|---|
| 0 | Previsioni — scansione, Redis, SYN flood | Previsioni | — |
| 1 | `p1.sh` — i servizi esposti | Attacco e difesa | — |
| 2 | `p2.sh` — il SYN flood e le connessioni tenute ferme | Attacco e difesa | — |
| 3 | `risposte.txt` — una risposta DNS falsa | Risposte | — |

---

## Problema 0 — Previsioni

**Situazione.** Accendi la rete delle Previsioni con il comando di `dati/variante.txt` e attacca `srv` dall'esterno.

> [!info] Il contesto
> **Lo scenario.** Le scansioni di tutto internet sono continue: in poche ore un Redis aperto viene trovato e svuotato, o usato per prendere la macchina.
> - **Scansione delle porte** (*port scan*): provare a collegarsi a molte porte per vedere quali rispondono. Una porta chiusa risponde con un RST; una filtrata non risponde.
> - **SYN flood**: tanti SYN con sorgenti false; il server risponde con un SYN-ACK a ognuno e tiene da parte la connessione a metà, finché la coda è piena e i clienti veri restano fuori.
> - **SYN cookie** (RFC 4987): quando la coda è piena, il server non tiene niente da parte e scrive lo stato della connessione nel numero di sequenza del SYN-ACK; se il client risponde davvero, la ricostruisce.
>
> **Perché conta.** Chiudere ciò che non serve e reggere un flood sono le prime due cose che si chiedono a un server esposto, prima di qualunque protezione più fine.

**Compito.** Per ogni riga scrivi **prima** cosa ti aspetti, poi lanciala.

```sh
sudo bash dati/attacco.sh scansione 192.0.2.10                  # quali porte trova attaccante?
sudo ip netns exec attaccante bash -c 'exec 3<>/dev/tcp/192.0.2.10/6379; printf "GET segreto\r\n" >&3; timeout 1 cat <&3'
                                                                # cosa legge attaccante da Redis?
sudo ip netns exec srv ss -tln                                  # su quali indirizzi ascolta ogni servizio?
sudo ip netns exec srv sysctl net.ipv4.tcp_syncookies net.ipv4.tcp_max_syn_backlog
sudo bash dati/attacco.sh syn 192.0.2.10 443 10 &
sleep 2; sudo ip netns exec srv ss -tn state syn-recv | wc -l    # quante connessioni a metà?
sudo ip netns exec cli curl -s -m 3 http://192.0.2.10:443/; echo "codice $?"   # il cliente entra?
wait; sudo ip netns exec srv nstat -az TcpExtListenDrops TcpExtTCPReqQFullDrop   # cosa ha contato il kernel?
```

**Verifica.** A mano, con Claude.

**Dopo.** Perché le connessioni a metà restano lì anche dopo la fine del flood? A chi vanno i SYN-ACK di `srv`, e perché nessuno risponde con un RST? Quale servizio di `srv` non doveva essere raggiungibile nemmeno da `mon`?

---

## Problema 1 — `p1.sh`: i servizi esposti

**Situazione.** Da internet si deve vedere solo il sito. SSH e le metriche servono solo a `mon`. Redis serve solo ai programmi di `srv` stesso.

> [!info] Il contesto
> **Lo scenario.** È la regola del minimo indispensabile: ogni porta aperta è un punto di ingresso, e la difesa si fa in due posti, nel servizio (su quale indirizzo ascolta) e nel firewall (chi può arrivarci).
>
> **Perché conta.** Il firewall protegge anche dai servizi che qualcuno accenderà domani senza pensarci; il servizio che ascolta solo su `127.0.0.1` è protetto anche se un giorno il firewall sparisce.

**Compito.** `p1.sh` lancia `bash dati/rete.sh` e, in `srv`, fa in modo che:

- da internet sia raggiungibile solo la 443;
- `mon` raggiunga la 22 e la 9100, e non la 6379;
- i programmi di `srv` raggiungano ancora Redis su `127.0.0.1`.

Il correttore ripete la scansione da `attaccante` (le porte da 1 a 1024, più la 6379 e la 9100: deve trovare solo la 443), prova le porte da `mon` e da `cli` e chiede `PING` a Redis da dentro `srv`.

**Verifica.** `sudo ../../../verifica.sh 22 2 1`

<details><summary>Indizio 1</summary>

Comincia da una catena di nftables in entrata che non lascia passare niente, poi apri una cosa alla volta, rilanciando la scansione. Cosa serve perché le risposte alle connessioni di `srv` tornino indietro?

</details>

<details><summary>Indizio 2</summary>

Redis non risponde più nemmeno da dentro `srv`? Da quale interfaccia passa una connessione a `127.0.0.1`, e la tua catena la lascia passare?

</details>

**Dopo.** Una porta filtrata e una chiusa: quale dice di più a chi scansiona? Cosa cambierebbe usare `bash dati/rete.sh redis-locale` invece della regola sul firewall, e perché conviene fare tutte e due?

---

## Problema 2 — `p2.sh`: il SYN flood e le connessioni tenute ferme

**Situazione.** Il sito di `srv` deve restare raggiungibile per i clienti veri anche durante due attacchi: un SYN flood con sorgenti false, e un attaccante che apre centinaia di connessioni vere e le lascia ferme.

> [!info] Il contesto
> **Lo scenario.** Il primo attacco riempie la coda delle connessioni a metà; il secondo (simile a *Slowloris*) riempie i posti del servizio, con connessioni complete. Le difese sono diverse, perché diversi sono i pezzi che si riempiono.
> - **Limite di connessioni per sorgente**: nftables, con conntrack, sa contare quante connessioni ha aperto ogni indirizzo (`nft(8)`, l'espressione `ct count`, dentro un insieme dinamico) e rifiutare le altre.
>
> **Perché conta.** Un attacco con sorgenti false non si ferma per indirizzo, perché gli indirizzi cambiano a ogni pacchetto; uno da un indirizzo vero sì.

**Compito.** `p2.sh` lancia `bash dati/rete.sh` e fa reggere `srv`:

- al SYN flood: i clienti veri entrano anche quando la coda delle connessioni a metà è piena;
- alle connessioni tenute ferme: nessun indirizzo può tenere aperte più di 20 connessioni alla 443 insieme.

Il correttore controlla che il sito risponda tre volte su tre a `cli` prima degli attacchi; poi lancia per dodici secondi un SYN flood con sorgenti false (duemila SYN al secondo) e, durante il flood, chiede il sito tre volte; poi fa aprire ad `attaccante` trecento connessioni alla 443, ferme, e chiede ancora il sito tre volte. Ogni volta deve rispondere.

**Verifica.** `sudo ../../../verifica.sh 22 2 2`

<details><summary>Indizio 1</summary>

Nelle Previsioni `nstat` contava i SYN scartati: quale impostazione del kernel cambia cosa fa `srv` quando la coda è piena? Cerca in `tcp(7)`.

</details>

<details><summary>Indizio 2</summary>

Il flood passa, le connessioni ferme no? Quanti posti ha il sito, e quanti ne prende `attaccante`? Come conta nftables le connessioni di un indirizzo?

</details>

**Dopo.** Perché un firewall con stato davanti a un server può diventare lui il bersaglio di un SYN flood (pensa alla tabella di conntrack)? Cosa fa `synproxy` di nftables, e perché esiste? Contro un flood da migliaia di indirizzi veri (una *botnet*), cosa servirebbe?

---

## Problema 3 — Una risposta DNS falsa

**Situazione.** `dati/dns.pcap` è la cattura di una domanda DNS di `vittima` (`10.X.22.10`) al suo risolutore (`10.X.22.53`), e di quello che è tornato. Qualcuno ha provato a rispondere al posto del risolutore.

> [!info] Il contesto
> **Lo scenario.** Chi riesce a far accettare una risposta falsa a un client, o alla cache di un risolutore, porta tutti gli utenti dove vuole: la banca vera ha un nome, e il nome porta all'indirizzo falso.
> - **Come un client accetta una risposta**: deve arrivare dall'indirizzo e dalla porta a cui ha mandato la domanda, verso la porta da cui l'ha mandata, con lo stesso **ID** (il numero di 16 bit della domanda, modulo 07). Accetta la prima che corrisponde, e scarta le altre.
> - `tcpdump -vvv` mostra anche il TTL di ogni risposta, fra parentesi quadre (per esempio `[1h]`); `tshark -V` mostra ogni campo.
>
> **Perché conta.** Indovinare l'ID e la porta è l'unica cosa che separa una risposta falsa da una vera: per questo i risolutori li scelgono a caso, e per questo esiste DNSSEC.

**Compito.** In `risposte.txt`, una riga per chiave:

```text
indirizzo_usato: ...
ttl_della_risposta_usata: ...
risposte_scartate: ...
combinazioni_da_indovinare: ...
difesa: ...
```

- `indirizzo_usato`: l'indirizzo per `banca.lab` che `vittima` ha accettato;
- `ttl_della_risposta_usata`: per quanti secondi `vittima` lo terrà in cache;
- `risposte_scartate`: quante risposte della cattura `vittima` ha scartato;
- `combinazioni_da_indovinare`: se un risolutore sceglie a caso l'ID e la porta di sorgente fra tutti i 65536 valori possibili ciascuno, quante combinazioni deve provare, al massimo, chi tira a indovinare;
- `difesa`: in una parola, la difesa del modulo 15 che fa scartare una risposta falsa anche quando l'ID e la porta sono giusti.

**Verifica.** `sudo ../../../verifica.sh 22 2 3`

<details><summary>Indizio 1</summary>

Leggi le quattro righe della cattura: per ognuna, da chi a chi, con quale ID, con quale risposta, e in che ordine di tempo.

</details>

**Dopo.** Perché l'attaccante ha messo un TTL così lungo? Se l'attaccante sta sul percorso fra `vittima` e il risolutore (come nella lezione 1), deve ancora indovinare qualcosa?

---

## Diario

Domande numerate, risposte e correzioni di questa lezione.


---

← [Lezione 1](l1-attacchiAlloStrato2.md) · ↑ [Modulo 22](README.md) · → [Lezione 3](l3-vedere.md)
