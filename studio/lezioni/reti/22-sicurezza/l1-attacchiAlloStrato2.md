---
tags:
  - lezione
  - reti
aliases:
  - Reti 22.1 — Attacchi allo strato 2
---
# Reti 22.1 — Attacchi allo strato 2

ARP e DHCP sono nati per reti in cui tutti si fidano di tutti: chi risponde per primo ha ragione. Qui fai due attacchi classici a una LAN, le risposte ARP false e il server DHCP abusivo, poi costruisci sullo switch le difese che hanno gli switch aziendali; il correttore rifà l'attacco e controlla che fallisca.

```sh
cd ~/formazione_sou/studio/lab/reti
sudo ./prepara.sh 22 1 && cd palestra/m22/l1
cat dati/variante.txt
```

> [!warning] Solo nel lab
> Gli attacchi di questo modulo si fanno solo nei namespace del lab. Fatti su una rete altrui senza un permesso scritto sono reati: in Italia l'accesso abusivo a un sistema informatico e l'intercettazione di comunicazioni (articoli 615-ter e 617-quater del codice penale). Il kit li rifiuta se non trova i namespace del lab.

> [!info] Le ipotesi di tutta la lezione
> - Hai fatto i moduli 02 (Ethernet, ARP, ponti), 06 (DHCP) e 14 (nftables).
> - **La rete** (`bash dati/rete.sh` la costruisce): lo switch `sw` è un namespace con un ponte, `br0`, e una porta per macchina (`p-vittima`, `p-gateway`, `p-attaccante`, `p-nuovo`). `vittima` (`10.X.22.10`), `gateway` (`10.X.22.1`, che porta a internet con un masquerade) e `attaccante` (`10.X.22.66`) hanno indirizzi fissi; `nuovo` è un portatile appena collegato, che chiede l'indirizzo con DHCP. Gli indirizzi fisici (MAC) di tutti sono in `dati/variante.txt`. Su internet (`inet`) c'è il sito `203.0.113.80`.
> - **Gli attacchi** sono programmi del kit: `sudo bash dati/attacco.sh arp SECONDI` e `sudo bash dati/attacco.sh dhcp SECONDI`, sempre da `attaccante`. In testa al file c'è come si usano.
> - **nftables sui ponti**: la famiglia `bridge` di nftables filtra i frame che attraversano un ponte, con gli stessi ganci del routing (*prerouting*, *input*, *forward*, *output*, *postrouting*) e le espressioni per guardare le intestazioni ARP (`arp`) ed Ethernet (`ether`). Le trovi in `nft(8)`.

## La mappa

| # | Problema | Tipo | Stato |
|---|---|---|---|
| 0 | Previsioni — due attacchi a una LAN | Previsioni | — |
| 1 | `p1.sh` — le risposte ARP false | Attacco e difesa | — |
| 2 | `p2.sh` — il server DHCP abusivo | Attacco e difesa | — |

---

## Problema 0 — Previsioni

**Situazione.** Accendi la rete delle Previsioni con il comando di `dati/variante.txt`: la LAN del disegno, con il server DHCP vero sul gateway. Fai i due attacchi e guardi cosa succede alle vittime. Al posto di `X` metti il numero della variante.

> [!info] Il contesto
> **Lo scenario.** Un portatile infetto o un dispositivo lasciato in una sala riunioni: dalla LAN, senza password, può mettersi in mezzo fra gli altri e il router, o dare a chi arriva un router e un DNS suoi.
> - **ARP falso** (*ARP spoofing*, o *ARP poisoning*, «avvelenamento»): l'attaccante manda risposte ARP che nessuno ha chiesto, dicendo alla vittima «l'indirizzo del gateway è il mio MAC» e al gateway «l'indirizzo della vittima è il mio MAC». Linux, come quasi tutti, aggiorna la sua tabella dei vicini; da lì in poi i due si parlano attraverso l'attaccante, che inoltra e legge tutto: è un **uomo nel mezzo** (*man in the middle*).
> - **DHCP abusivo** (*rogue DHCP*): un secondo server DHCP nella LAN, che risponde prima di quello vero e dà come router e come DNS l'attaccante.
>
> **Perché conta.** Il CCNA chiede le difese dello strato 2 degli switch (*DHCP snooping*, *Dynamic ARP Inspection*, *port security*), e sono la prima linea di una rete aziendale: chi conosce l'attacco sa perché ogni porta di uno switch va trattata come non fidata.

**Compito.** Per ogni riga scrivi **prima** cosa ti aspetti, poi lanciala.

```sh
sudo ip -n vittima neigh                                       # chi è il gateway, per vittima?
sudo ip netns exec attaccante timeout 8 tcpdump -nn -i eth0 icmp & sleep 1
sudo ip netns exec vittima ping -c 5 -i 0.5 203.0.113.80 & sudo bash dati/attacco.sh arp 4; wait
                                                               # cosa vede attaccante? il ping di vittima va a buon fine?
sudo ip -n vittima neigh; sudo ip -n gateway neigh             # e adesso, chi è chi?
L=/var/lib/dhclient/lab-reti-nuovo.leases                       # non in /tmp: SELinux non lascia che dhclient lo usi (modulo 06)
sudo ip netns exec nuovo dhclient -1 -v -lf $L eth0 2>&1 | grep -E 'DHCPOFFER|bound'   # nuovo, senza attacchi: da chi, quale indirizzo?
sudo ip netns exec nuovo dhclient -r -lf $L eth0
sudo bash dati/attacco.sh dhcp 30 &
sleep 2; sudo ip netns exec nuovo dhclient -1 -v -lf $L eth0 2>&1 | grep -E 'DHCPOFFER|bound'   # e con il server abusivo acceso?
sudo ip -n nuovo route; sudo ip netns exec nuovo cat /etc/resolv.conf      # quale router, quale DNS?
```

**Verifica.** A mano, con Claude.

**Dopo.** Perché la vittima non si accorge di niente, se l'attaccante inoltra? Perché il server abusivo vince quasi sempre (il kit fa rispondere quello vero con un secondo di ritardo, come un server lontano o carico)? Cosa può fare l'attaccante con il DNS che ha dato a `nuovo`?

`nuovo` ha un `resolv.conf` suo, come i client del modulo 06 (`/etc/netns/nuovo/resolv.conf`): `dhclient` scrive lì il DNS ricevuto, senza toccare quello della VM.

---

## Problema 1 — `p1.sh`: le risposte ARP false

**Situazione.** Le risposte ARP false vanno fermate sullo switch, per tutte le macchine della LAN, senza toccarle una per una.

> [!info] Il contesto
> **Lo scenario.** È ciò che fa la *Dynamic ARP Inspection* di uno switch: conosce l'indirizzo IP e il MAC di chi sta dietro ogni porta (di solito li impara dal DHCP) e scarta gli ARP che mentono.
> - **Legame** (*binding*): la coppia indirizzo IP e indirizzo fisico che spetta a una porta. Qui li conosci già tutti: sono in `dati/variante.txt`.
>
> **Perché conta.** Una tabella dei vicini scritta a mano su ogni macchina protegge solo quella macchina, e va rifatta a ogni cambio; la difesa sullo switch protegge tutti.

**Compito.** `p1.sh` lancia `bash dati/rete.sh` e scrive in `sw`, con nftables, una difesa che fa passare dallo switch solo gli ARP che dicono la verità sulla macchina della porta da cui arrivano. `attaccante` resta un utente normale della LAN: deve poter usare ARP per sé e raggiungere il gateway.

Il correttore controlla che `vittima` e `attaccante` raggiungano il sito; poi, mentre `vittima` fa un ping verso il sito, lancia per cinque secondi l'attacco ARP. Dopo, per `vittima` il gateway deve avere ancora il suo indirizzo fisico, e per il gateway `vittima` il suo; durante l'attacco nessun pacchetto di `vittima` deve passare da `attaccante`; `vittima` raggiunge ancora il sito e `attaccante` il gateway.

**Verifica.** `sudo ../../../verifica.sh 22 1 1`

<details><summary>Indizio 1</summary>

Cattura sulla porta `p-attaccante` durante l'attacco: cosa dicono i frame ARP che arrivano da lì? Quali campi dell'ARP mentono, e quali di loro può controllare lo switch?

</details>

<details><summary>Indizio 2</summary>

Da quale gancio della famiglia `bridge` passano i frame che lo switch inoltra da una porta all'altra? E come si dice, in una regola, «arriva dalla porta p-attaccante»?

</details>

**Dopo.** Il tuo legame è scritto a mano: come lo imparerebbe uno switch vero, e perché la *Dynamic ARP Inspection* si appoggia al *DHCP snooping* del problema 2? Cosa resta scoperto con IPv6, dove ARP non c'è (modulo 04)?

---

## Problema 2 — `p2.sh`: il server DHCP abusivo

**Situazione.** Nella LAN deve rispondere al DHCP solo il server del gateway; qualunque altra porta che risponde va zittita, sullo switch.

> [!info] Il contesto
> **Lo scenario.** È il *DHCP snooping* degli switch: le porte verso i server DHCP sono «fidate», le altre no, e da quelle non fidate non passano i messaggi che solo un server manda.
> - **I messaggi di un server DHCP**: le offerte e le conferme (modulo 06) viaggiano in UDP dalla porta 67 alla porta 68; le richieste dei client fanno la strada opposta.
>
> **Perché conta.** Un server DHCP abusivo può nascere anche per errore: un router domestico collegato al contrario in un ufficio basta a lasciare senza rete mezzo piano.

**Compito.** `p2.sh` lancia `bash dati/rete.sh` e scrive in `sw`, con nftables, una difesa per cui i messaggi da server DHCP passano solo dalla porta del gateway, e quelli dei client passano da tutte.

Il correttore accende il server DHCP vero sul gateway (risponde con un secondo di ritardo) e quello abusivo in `attaccante` (risponde subito); poi `nuovo` chiede un indirizzo tre volte: ogni volta deve averne uno del server vero (fra `10.X.22.100` e `10.X.22.150`), con il router vero.

**Verifica.** `sudo ../../../verifica.sh 22 1 2`

<details><summary>Indizio 1</summary>

Quali porte UDP usano i messaggi di un server DHCP, e quali quelli di un client? Bloccare tutto il DHCP che non arriva dal gateway lascerebbe passare le richieste di `nuovo`?

</details>

**Dopo.** Uno switch con il *DHCP snooping* tiene anche una tabella di chi ha preso quale indirizzo, su quale porta: a cosa serve, per la difesa del problema 1? Cosa succederebbe se il gateway stesso fosse compromesso?

---

## Diario

Domande numerate, risposte e correzioni di questa lezione.


---

↑ [Modulo 22](README.md) · → [Lezione 2](l2-serviziFloodEDns.md)
