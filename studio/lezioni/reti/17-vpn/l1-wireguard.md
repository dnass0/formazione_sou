---
tags:
  - lezione
  - reti
aliases:
  - Reti 17.1 — WireGuard
---
# Reti 17.1 — WireGuard

Il tunnel GRE del modulo 11 univa due sedi, ma chiunque stesse in mezzo leggeva tutto. Una **VPN** fa lo stesso lavoro cifrando e autenticando ogni pacchetto. WireGuard è la più semplice: una coppia di chiavi per lato, un'interfaccia, poche righe. Qui guardi cosa vede chi sta su internet, prevedi la stretta di mano sul filo, costruisci il tunnel fra le due sedi e ripari un tunnel che non porta più il traffico.

```sh
cd ~/formazione_sou/studio/lab/reti
sudo ./prepara.sh 17 1 && cd palestra/m17/l1
cat dati/variante.txt
```

> [!info] Le ipotesi di tutta la lezione
> - Hai fatto il modulo 11 (il tunnel GRE fra le due sedi): la rete è la stessa, con `a` dietro `gwA`, `b` dietro `gwB` e `inet` in mezzo, che non conosce le reti delle sedi. Le interfacce e gli indirizzi sono quelli del problema 1 della lezione 2 del modulo 11.
> - **WireGuard** è nel kernel di Rocky 9 (il modulo `wireguard`); il comando `wg` sta nel pacchetto `wireguard-tools`, installato dal provisioning. La pagina è `wg(8)`; l'interfaccia si crea con `ip link add`, con il tipo `wireguard`, che `ip-link(8)` di Rocky non elenca. Il protocollo è descritto nel documento del suo autore, *WireGuard: Next Generation Kernel Network Tunnel* (J. A. Donenfeld), gratuito sul sito di WireGuard.
> - L'interfaccia WireGuard si crea nel namespace del gateway: lì nasce anche il suo socket UDP, sulla porta 51820.
> - Il tunnel del kit manda pacchetti solo quando ha qualcosa da portare: niente pacchetti periodici (li vedrai nella lezione 3).

## La mappa

| # | Problema | Tipo | Stato |
|---|---|---|---|
| 0 | Previsioni — cosa vede chi sta in mezzo | Previsioni | — |
| 1 | `previsione.txt` — la stretta di mano sul filo | Previsione del filo | — |
| 2 | `p2.sh` — due sedi unite da WireGuard | Costruisci | — |
| 3 | Il tunnel che non porta il traffico (due guasti) | Guasto | — |

---

## Problema 0 — Previsioni

**Situazione.** Accendi la rete delle Previsioni con il comando di `dati/variante.txt`: le due sedi unite da un tunnel WireGuard fra `gwA` e `gwB`, appena acceso. Guardi lo stato del tunnel e cosa passa su internet. Al posto di `X` metti il numero della variante.

> [!info] Il contesto
> **Lo scenario.** Due uffici, un dipendente in viaggio, un cluster nel cloud che deve raggiungere un database in sede: oggi si usa quasi sempre una VPN, e sempre più spesso WireGuard (Tailscale, i router Linux, Android e i fornitori di VPN per privati).
> - **VPN** (*Virtual Private Network*, «rete privata virtuale»): un tunnel cifrato e autenticato fra due reti, o fra una macchina e una rete, attraverso una rete di cui non ti fidi.
> - **Chiavi di WireGuard**: ogni lato ha una coppia di chiavi (una privata, che non esce mai dalla macchina, e una pubblica, che dai all'altro lato). Un pacchetto è accettato solo se viene da una chiave conosciuta.
> - **Instradamento per chiave** (*cryptokey routing*): per ogni vicino (*peer*), WireGuard tiene l'elenco degli indirizzi che può usare (*AllowedIPs*, «indirizzi consentiti»). Serve in uscita, per scegliere a quale vicino mandare un pacchetto, e in entrata, per scartare i pacchetti che un vicino manda da indirizzi che non gli spettano.
> - **Stretta di mano** (*handshake*): i due lati si scambiano due messaggi per fare le chiavi della sessione, quando serve e poi ogni due minuti. Nell'uscita di `wg show`, *latest handshake* è l'ultima stretta di mano riuscita e *transfer* sono i byte ricevuti e mandati a quel vicino.
>
> **Perché conta.** Chi sta in mezzo vede solo pacchetti UDP fra due indirizzi pubblici, con dimensioni e orari: niente indirizzi interni, niente protocolli, niente contenuto.

**Compito.** Per ogni riga scrivi **prima** cosa ti aspetti, poi lanciala.

```sh
sudo ip netns exec gwA wg show                          # chiavi, endpoint, consentiti: c'è già stata una stretta di mano?
sudo ip netns exec a ping -c1 10.X.2.10                 # il primo ping passa?
sudo ip netns exec gwA wg show                          # e adesso, cosa dicono «latest handshake» e «transfer»?
sudo ip netns exec inet timeout 4 tcpdump -nn -i sede-a & sleep 1
sudo ip netns exec a ping -c2 10.X.2.10                 # cosa vede inet? quanto è lungo ogni pacchetto?
sudo ip -n gwA route                                    # come arriva a 10.X.2.0/24 un pacchetto di a?
sudo ip -n gwA -d link show dev wg0                     # che MTU ha wg0?
sudo ip netns exec gwB wg show wg0 allowed-ips          # da quali indirizzi accetta pacchetti da gwA?
```

**Verifica.** A mano, con Claude.

**Dopo.** Il ping in chiaro è un pacchetto IP di 84 byte; su internet passa un pacchetto UDP che ne porta 128: quanti byte aggiunge WireGuard, e cosa ci possono essere dentro? Perché `inet` non vede né `10.X.1.10` né `10.X.2.10`? Cosa succederebbe a un pacchetto che arriva a `gwB` dal tunnel con sorgente `10.X.5.5`? Confronta l'MTU di `wg0` con quella del GRE del modulo 11: da dove viene la differenza?

---

## Problema 1 — La stretta di mano sul filo

**Situazione.** Il kit costruisce la rete del problema 0, con il tunnel appena acceso: nessuno ha ancora mandato niente. Poi fa tre cose, una dopo l'altra, e ogni volta cattura su `inet`, sul cavo verso `gwA`, i pacchetti UDP della porta 51820. Chi manda il ping nel caso «primo» e nel caso «terzo» è scritto in `dati/variante.txt`.

1. **primo**: una sede manda un ping, uno solo, all'altra.
2. **secondo**: un secondo dopo, l'altra sede manda a sua volta un ping, uno solo, alla prima.
3. **terzo**: il kit cancella le due interfacce `wg0` e rifà il tunnel da capo, con chiavi nuove, ma in `gwB` scrive per `gwA` una chiave pubblica sbagliata. Poi una sede manda un ping, uno solo, all'altra; il kit aspetta tre secondi e smette di catturare.

Prima di guardare, scrivi cosa passerà.

> [!info] Il contesto
> **Lo scenario.** Quando un tunnel «non sale», la prima cosa da guardare è chi manda cosa sul filo: c'è la stretta di mano? Chi la comincia? Qualcuno risponde?
> - **I messaggi di WireGuard**: su UDP ne passano di quattro tipi, scritti nel primo byte del messaggio. L'**iniziazione** della stretta di mano (tipo 1), la **risposta** (tipo 2), il **cookie** (tipo 3: un lato sotto carico lo manda al posto della risposta, per chiedere all'altro di dimostrare che l'indirizzo da cui scrive è davvero il suo) e i **dati** (tipo 4). Un messaggio di dati senza niente dentro è un pacchetto **vuoto**: WireGuard lo usa per dire «ci sono» senza avere niente da portare.
> - **Iniziatore** (*initiator*) e **risponditore** (*responder*): i due ruoli della stretta di mano. L'iniziatore è chi la comincia.
>
> **Perché conta.** I tipi dei messaggi viaggiano in chiaro: anche senza le chiavi, una cattura dice se la stretta di mano parte, chi la comincia e se qualcuno risponde. È il primo passo di ogni diagnosi.

**Compito.** In `previsione.txt` scrivi una riga per ogni messaggio WireGuard che passerà, nell'ordine in cui passa:

```text
CASO DA > A TIPO
```

- `CASO` è `primo`, `secondo` o `terzo`;
- `DA` e `A` sono `gwA` o `gwB`;
- `TIPO` è `iniziazione`, `risposta`, `cookie`, `dati` o `vuoto`.

Un caso in cui non passa niente non ha righe. Il correttore costruisce la rete, fa le tre cose catturando ognuna a parte, legge il tipo di ogni messaggio e confronta con la tua previsione.

**Verifica.** `sudo ../../../verifica.sh 17 1 1`

<details><summary>Indizio 1</summary>

Nelle Previsioni, prima del primo ping `wg show` non diceva niente della stretta di mano, dopo sì. Chi aveva bisogno delle chiavi di sessione, in quel momento? E il ping, mentre aspettava, dove stava?

</details>

<details><summary>Indizio 2</summary>

Una stretta di mano fa le chiavi per un senso solo o per tutti e due?

</details>

<details><summary>Indizio 3</summary>

Nel terzo caso un lato riceve un'iniziazione che non sa a chi attribuire, o che non era scritta per la sua chiave. Risponde? Con che cosa?

</details>

**Dopo.** L'iniziazione è lunga 148 byte e la risposta 92: cosa portano, e perché la risposta è più corta? (Il formato dei messaggi è nel documento di WireGuard.) Nel terzo caso, se il kit avesse aspettato un minuto, cosa avresti visto in più? Chi sta in mezzo, guardando solo i tipi e le dimensioni, capisce che nel terzo caso c'è un guasto?

---

## Problema 2 — `p2.sh`: due sedi unite da WireGuard

**Situazione.** Le due sedi del modulo 11 vogliono smettere di mandarsi il traffico in chiaro: al posto del GRE, un tunnel WireGuard.

> [!info] Il contesto
> **Lo scenario.** È la configurazione più comune per unire due sedi con due router Linux: un'interfaccia per lato, le chiavi scambiate una volta, le rotte delle LAN verso l'interfaccia del tunnel.
> - **Endpoint**: l'indirizzo pubblico e la porta UDP a cui mandare i pacchetti di un vicino. Se un lato ha un indirizzo pubblico fisso, basta che l'altro sappia dov'è: WireGuard impara l'endpoint dall'ultimo pacchetto autenticato.
>
> **Perché conta.** Un errore nelle chiavi o negli indirizzi consentiti non dà messaggi di errore: il tunnel semplicemente non porta niente, e la stretta di mano o non c'è, o c'è ma i pacchetti vengono scartati.

**Compito.** `p2.sh` costruisce da zero la rete del problema 1 della lezione 2 del modulo 11 (sedi, `inet`, indirizzi pubblici), con il prefisso `10.X` della variante, e al posto del GRE:

- un'interfaccia WireGuard `wg0` in `gwA` e in `gwB`, con `10.X.99.1/30` e `10.X.99.2/30`, che si parlano sulla porta UDP 51820 degli indirizzi pubblici;
- le chiavi generate dallo script, una coppia per lato;
- gli indirizzi consentiti e le rotte che servono perché `a` e `b` si raggiungano attraverso il tunnel.

Il correttore controlla che `inet` non conosca le reti delle sedi, che `gwA` abbia un'interfaccia WireGuard, che `a` e `b` si raggiungano in tutti e due i sensi e che il primo salto da `a` sia `gwA`. Poi cattura fra `gwA` e `inet`: devono passare pacchetti UDP fra le porte 51820 degli indirizzi pubblici, e nessun ping in chiaro.

**Verifica.** `sudo ../../../verifica.sh 17 1 2`

<details><summary>Indizio 1</summary>

Comincia dalla rete del modulo 11 senza tunnel: `gwA` raggiunge `gwB` sugli indirizzi pubblici? Poi le chiavi: quali sottocomandi di `wg` le creano, e cosa se ne fa di ognuna?

</details>

<details><summary>Indizio 2</summary>

`wg show` dice che c'è stata la stretta di mano, ma il ping non passa? Quali indirizzi accetta ognuno dei due vicini, e quali rotte mandano i pacchetti delle LAN su `wg0`?

</details>

**Dopo.** Spegni `wg0` in `gwA` e riaccendila con le stesse chiavi: chi rifà la stretta di mano, e quando? Prova una volta con il primo ping da `a` e una volta da `b`. Cosa cambierebbe se `gwB` avesse un indirizzo pubblico che cambia ogni giorno? Perché WireGuard non risponde a chi gli manda pacchetti senza la chiave giusta, nemmeno con un errore?

---

## Problema 3 — Il tunnel che non porta il traffico

**Situazione.** Accendi la rete del guasto con il comando di `dati/variante.txt`: le due sedi unite da WireGuard, come nel problema 2, costruite dal kit. `a` e `b` non si raggiungono più. Sono cambiate **due** cose.

> [!info] Il contesto
> **Lo scenario.** Un vicino aggiunto con la chiave copiata male, una rete nuova in sede dimenticata negli indirizzi consentiti, una rotta tolta durante una manutenzione: WireGuard non si lamenta mai, e il tunnel sembra «su» anche quando non porta niente.
>
> **Perché conta.** `wg show` dice quasi tutto: l'ultima stretta di mano, i byte passati, gli indirizzi consentiti. Chi lo legge bene trova il guasto senza catturare.

**Compito.**

1. Trova le due cose cambiate e scrivile in `risposte.txt` con la chiave `cause:`, separate da uno spazio. Scegli fra:
   - `chiave`: un lato ha la chiave pubblica sbagliata del vicino;
   - `consentiti`: un lato non consente al vicino gli indirizzi della sua LAN;
   - `rotta`: un lato non manda nel tunnel i pacchetti per la LAN dell'altro.
2. Riparale sul posto, senza rifare la rete.

Il correttore controlla le cause e che la rete sia ancora quella del kit, poi rifà i controlli del problema 2.

**Verifica.** `sudo ../../../verifica.sh 17 1 3`

<details><summary>Indizio 1</summary>

In `gwA` e in `gwB`, `wg show`: c'è una stretta di mano recente? I byte ricevuti crescono? Cosa vuol dire, per ognuna delle tre cause, una stretta di mano che c'è o che manca? Il problema 1 ti ha già mostrato una delle tre.

</details>

**Dopo.** Quale dei tre guasti lascia passare il traffico in un senso solo? Come lo vedi nei contatori di `wg show`?

---

## Diario

Domande numerate, risposte e correzioni di questa lezione.


---

↑ [Modulo 17](README.md) · → [Lezione 2](l2-ipsec.md)
