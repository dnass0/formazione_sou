---
tags:
  - lezione
  - reti
aliases:
  - Reti 06.1 — Un indirizzo a chi lo chiede
---
# Reti 06.1 — Un indirizzo a chi lo chiede

Una macchina appena accesa non ha indirizzo IP, non sa chi è il router e non sa a chi chiedere. Eppure in pochi secondi è in rete: glielo dà un server **DHCP**, con una conversazione di quattro messaggi che parte senza indirizzi. Qui la prevedi, metti in piedi un server con una prenotazione, porti il servizio oltre un router con un **relay**, e ripari un DHCP rotto.

```sh
cd ~/formazione_sou/studio/lab/reti
sudo ./prepara.sh 06 1 && cd palestra/m06/l1
cat dati/variante.txt dati/LEGGIMI
```

> [!info] Le ipotesi di tutta la lezione
> - Hai fatto i moduli 02, 03 e 05: broadcast, router, UDP.
> - Il server è `dnsmasq` (lo hai usato nel modulo 04 per gli annunci IPv6; pagina `dnsmasq(8)`), il client è `dhclient` (*DHCP client*, pacchetto `dhcp-client`, pagina `dhclient(8)`). Tutti e due, appena hanno fatto il loro lavoro iniziale, diventano demoni: il comando torna e il programma resta in sottofondo. Su Rocky NetworkManager usa un client DHCP suo, ma nei namespace si usa `dhclient`.
> - **Regola di sicurezza del lab:** prima di lanciare `dhclient` nel namespace `NOME`, crea il file `/etc/netns/NOME/resolv.conf` (anche vuoto). `ip netns exec` lo monta al posto di `/etc/resolv.conf` solo dentro il namespace; senza, `dhclient` riscrive il `resolv.conf` della VM. Il perché lo vedrai nel modulo 07.
> - `dnsmasq` prima di offrire un indirizzo controlla con un ping che nessuno lo usi: ogni richiesta dura qualche secondo.

## La mappa

| # | Problema | Tipo | Stato |
|---|---|---|---|
| 0 | Previsioni — chi parla senza indirizzo | Previsioni | — |
| 1 | `previsione.txt` — i messaggi DHCP | Previsione del filo | — |
| 2 | `p2.sh` — un server con una prenotazione | Costruisci | — |
| 3 | `p3.sh` — il server sta oltre il router | Costruisci | — |
| 4 | Il DHCP che non risponde (strato qualsiasi) | Guasto | — |

---

## Problema 0 — Previsioni

**Situazione.** Prima del DHCP, guardi cosa può fare una macchina senza indirizzo.

> [!info] Il contesto
> **Lo scenario.** Portatili, telefoni, VM nel cloud e container prendono l'indirizzo da un server DHCP. Le VM di Vagrant lo prendono dal DHCP interno di VirtualBox.
> - **DHCP** (*Dynamic Host Configuration Protocol*, RFC 2131): dà a chi lo chiede un indirizzo, la maschera, il gateway, i DNS e altro, per un tempo limitato. Viaggia su UDP: il server ascolta sulla porta 67, il client sulla 68.
> - **Concessione** (*lease*, «affitto»): l'indirizzo dato per un tempo. Prima che scada, il client chiede di rinnovarla.
>
> **Perché conta.** Se il DHCP non risponde, la macchina resta senza indirizzo (o con uno di ripiego `169.254.x.x`) e niente funziona, ma il cavo e la scheda sono a posto.

**Compito.** Per ogni riga scrivi **prima** cosa ti aspetti, poi lanciala.

```sh
sudo ip netns add d1; sudo ip netns add d2
sudo ip link add e1 netns d1 type veth peer name e2 netns d2
sudo ip -n d1 link set e1 up; sudo ip -n d2 link set e2 up
sudo ip netns exec d1 ping -c1 -W1 255.255.255.255
sudo ip netns exec d1 ip route
grep -w -e 67/udp -e 68/udp /etc/services
sudo ip netns del d1; sudo ip netns del d2
```

**Verifica.** A mano, con Claude.

**Dopo.** Una macchina senza indirizzo può mandare un pacchetto IP? Con quale indirizzo sorgente? E a chi, se non sa chi è il server?

---

## Problema 1 — `previsione.txt`: i messaggi DHCP

**Situazione.** Il kit mette `srv` (con `dnsmasq`) e `cli` su un cavo. `cli` chiede un indirizzo. `dati/variante.txt` dice se `cli` è nuovo o se aveva già un indirizzo e lo ricorda. Prima di guardare, scrivi i messaggi DHCP che passeranno.

> [!info] Il contesto
> **Lo scenario.** Quando «il DHCP non va», si cattura sulla porta 67 e si guarda a quale messaggio si ferma la conversazione.
> - **DORA**: le iniziali dei quattro messaggi della prima richiesta: *Discover* (cerco un server), *Offer* (ti offro questo indirizzo), *Request* (lo prendo), *Ack* (confermato).
> - Un client che **ricorda** una concessione ancora valida non ricomincia da capo: chiede di riavere lo stesso indirizzo.
>
> **Perché conta.** Il messaggio che manca dice chi ha il problema: senza Offer è il server (o il filtro davanti), senza Request è il client.

**Compito.** In `previsione.txt` una riga per messaggio, nell'ordine:

```text
TIPO DA A
```

- `TIPO` è il tipo di messaggio DHCP, minuscolo: `discover`, `offer`, `request`, `ack` (o `nak`).
- `DA` e `A` sono gli indirizzi IP del pacchetto, scritti con il nome del namespace che li possiede (`srv`, `cli`), oppure `0.0.0.0`, oppure `tutti` per `255.255.255.255`. L'indirizzo che `cli` riceve conta come `cli`.

**Verifica.** `sudo ../../../verifica.sh 06 1 1`

<details><summary>Indizio 1</summary>

Con quale indirizzo sorgente manda `cli` il suo primo messaggio, e a quale destinazione, se non conosce il server?

</details>

<details><summary>Indizio 2</summary>

Il server, quando risponde, sa già quale indirizzo darà al client: può mandargli il pacchetto direttamente? Cosa gli serve, a livello Ethernet, per farlo? E il Request: perché il client lo manda ancora a tutti, anche se conosce il server?

</details>

**Dopo.** Leggi un messaggio con `tcpdump -v`: dove stanno l'indirizzo offerto, la maschera, il router, la durata? Perché il Request va a tutti anche quando c'è un solo server?

---

## Problema 2 — `p2.sh`: un server con una prenotazione

**Situazione.** Un ufficio con uno switch: il server `srv` dà gli indirizzi, i portatili li prendono. La stampante di rete `cli2` deve avere sempre lo stesso indirizzo, ma senza configurarlo a mano sulla stampante.

> [!info] Il contesto
> **Lo scenario.** Le **prenotazioni** (*reservation*) servono per stampanti, telecamere, server: l'indirizzo resta fisso, la configurazione resta in un posto solo.
> - **Intervallo** (*range*, *pool*): gli indirizzi che il server può dare.
> - **Prenotazione**: un indirizzo legato a un MAC, dato sempre a quella scheda.
> - **Opzione router**: l'opzione DHCP che dice al client il suo gateway.
>
> **Perché conta.** Una prenotazione dentro l'intervallo può essere già data a un altro; un'opzione router dimenticata dà macchine che vedono la LAN e niente altro.

**Compito.** `p2.sh` costruisce da zero (valori in `dati/variante.txt`):

```text
                     namespace sw (ponte br0)
        +---------------------------------------------+
        |    sw-srv            sw-cli1        sw-cli2 |
        +------+------------------+--------------+----+
               |                  |              |
        +------+------+    +------+------+ +-----+-------+
        | srv         |    | cli1        | | cli2        |
        | eth0 .1/24  |    | eth0 (DHCP) | | eth0 (DHCP) |
        | dnsmasq     |    |             | | MAC fisso   |
        +-------------+    +-------------+ +-------------+
```

- Lo switch `sw` con il ponte `br0` e le porte `sw-srv`, `sw-cli1`, `sw-cli2`; ogni macchina ha `eth0`.
- `srv` ha l'indirizzo statico `.1` e fa da server DHCP: intervallo e durata (10 minuti) della variante, opzione router verso se stesso, prenotazione per il MAC di `cli2`.
- `cli1` e `cli2` prendono l'indirizzo con `dhclient`, lanciato dallo script (rispetta la regola di sicurezza).
- Il correttore controlla gli indirizzi, la prenotazione, le rotte di default ricevute, la durata.

**Verifica.** `sudo ../../../verifica.sh 06 1 2`

<details><summary>Indizio 1</summary>

Prima il server da solo: lancia `dnsmasq` in `srv` con il minimo che ti sembra necessario e guarda cosa dice e su quali porte ascolta (`ss`). Fa anche cose che non gli hai chiesto? Ascolta anche dove non dovrebbe?

</details>

<details><summary>Indizio 2</summary>

In `man dnsmasq` ogni scelta ha una forma lunga e spesso una corta. Cerca le parole *range*, *host* e *router* (l'opzione router è una delle *dhcp-option*): che forma hanno le scelte che le contengono, e cosa vuole ognuna?

</details>

<details><summary>Indizio 3</summary>

`dnsmasq` parte ma i client non ricevono niente? Lancia `dhclient` a mano in modo che racconti cosa fa, e cattura su `sw-srv`: dove si ferma la conversazione?

</details>

**Dopo.** Dove tiene `dnsmasq` le concessioni date? Cosa succede se rilanci `dhclient` su `cli1`: stesso indirizzo o un altro? Cosa contiene il file delle concessioni del client?

---

## Problema 3 — `p3.sh`: il server sta oltre il router

**Situazione.** L'azienda ha un solo server DHCP, in sala macchine (LAN 2). I client della LAN 1 devono prendere l'indirizzo da lui, ma il broadcast non attraversa i router.

> [!info] Il contesto
> **Lo scenario.** Nelle reti con più sottoreti (e nel CCNA, con il comando `ip helper-address`) il router fa da **relay**.
> - **Relay DHCP** (o *DHCP helper*): il router riceve il broadcast del client, lo rimanda al server come pacchetto unicast e scrive nel campo **giaddr** (*gateway IP address*) il proprio indirizzo sulla LAN del client. Dal giaddr il server capisce da quale intervallo dare l'indirizzo e a chi rispondere.
>
> **Perché conta.** Il relay funziona solo se il server sa tornare al router: la rotta di ritorno torna a mancare, come nel modulo 03.

**Compito.** `p3.sh` costruisce da zero (valori in `dati/variante.txt`):

```text
  LAN 1 (client)                         LAN 2 (server)
 +-----------+      +----------------+      +----------------+
 | cli       |      | r              |      | srv            |
 | eth0 DHCP +------+ lan1 .1 relay  |      | dnsmasq        |
 +-----------+      |        lan2 .1 +------+ eth0 .10       |
                    +----------------+      +----------------+
```

- `r` inoltra i pacchetti e fa da relay DHCP (con `dnsmasq`) verso `srv`.
- `srv` dà indirizzi della LAN 1 (intervallo della variante, 10 minuti, router `r`) e **non** ha indirizzi nella LAN 1.
- `cli` prende l'indirizzo con `dhclient`.
- Il correttore controlla l'indirizzo di `cli`, la sua rotta di default, che raggiunga `srv` passando da `r`.

**Verifica.** `sudo ../../../verifica.sh 06 1 3`

<details><summary>Indizio 1</summary>

`man dnsmasq`: cerca la scelta del relay. Quali due indirizzi vuole, e in che ordine? Sul server, come scrivi un intervallo per una rete su cui il server non ha interfacce?

</details>

<details><summary>Indizio 2</summary>

Cattura su `lan2`: il relay rimanda la richiesta? Il server risponde? A quale indirizzo, e lo sa raggiungere?

</details>

**Dopo.** Da quale porta UDP a quale porta parla il relay con il server? Cosa c'è nel campo giaddr? Perché il server non ha bisogno di un indirizzo nella LAN 1?

---

## Problema 4 — Il DHCP che non risponde

**Situazione.** Accendi la rete del guasto con il comando di `dati/variante.txt`: è la rete del problema 3, fatta dal kit. `cli` non riceve più un indirizzo. È cambiata **una sola cosa**.

> [!info] Il contesto
> **Lo scenario.** Lunedì mattina nessuno nella LAN 1 ha la rete. Il server DHCP «è acceso», il router «funziona».
>
> **Perché conta.** Con DHCP ogni pezzo (client, relay, server, filtro, rotta) può fermare la conversazione, e il client vede sempre lo stesso sintomo.

**Compito.**

1. Prova con `dhclient` da `cli` (rispetta la regola di sicurezza) e trova il guasto. Scrivi in `risposte.txt`:
   - `namespace: NOME`;
   - `causa: X`, con `X` uno fra `intervallo` (il server non ha indirizzi per quella rete), `filtro` (un filtro scarta), `relay` (il relay manda al posto sbagliato), `rotta` (manca una strada).
2. Riparalo sul posto. Se devi rilanciare `dnsmasq`, guarda come era stato lanciato (`ps`) e correggi solo ciò che serve.

Il correttore controlla diagnosi, che la rete sia quella del kit, e chiede lui un indirizzo da zero per `cli`.

**Verifica.** `sudo ../../../verifica.sh 06 1 4`

<details><summary>Indizio 1</summary>

Cattura in due punti: su `lan1` di `r` e su `eth0` di `srv`. Il Discover arriva al relay? Il relay lo rimanda? A chi? Arriva al server? Il server risponde?

</details>

**Dopo.** Per ogni causa, in quale punto della catena si fermava la conversazione? Quale delle quattro si vede solo dai log del server?

---

## Diario

Domande numerate, risposte e correzioni di questa lezione.


---

↑ [Modulo 06](README.md) · → [Modulo 07](../07-nomiTraduzioni/README.md)
