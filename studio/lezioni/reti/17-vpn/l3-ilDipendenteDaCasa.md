---
tags:
  - lezione
  - reti
aliases:
  - Reti 17.3 — Il dipendente da casa
---
# Reti 17.3 — Il dipendente da casa

Fra due sedi i gateway hanno indirizzi pubblici fissi. Un dipendente da casa no: sta dietro il router del suo fornitore, che fa NAT e dimentica in fretta i flussi UDP, e il suo indirizzo pubblico può cambiare. Qui guardi come WireGuard se la cava, costruisci il collegamento del dipendente e ripari quello di un collega.

```sh
cd ~/formazione_sou/studio/lab/reti
sudo ./prepara.sh 17 3 && cd palestra/m17/l3
cat dati/variante.txt
```

> [!info] Le ipotesi di tutta la lezione
> - Hai fatto la lezione 1 e il NAT del modulo 07.
> - **La rete**: l'ufficio della lezione 1 (`a` dietro `gwA`, con `gwA` su `198.51.100.2`); `casa` (`192.168.1.10`) dietro il router di casa `modem`, che ha `192.0.2.2/24` verso `inet` (`192.0.2.1`) e fa masquerade. Su `inet` c'è anche un sito qualsiasi di internet, `203.0.113.80`.
> - **Il router di casa** dimentica un flusso UDP dopo 10 secondi senza pacchetti: molti router veri lo fanno dopo 30 secondi o pochi minuti. In conntrack (modulo 14) i tempi sono due impostazioni del kernel, che valgono per namespace: `nf_conntrack_udp_timeout` per i flussi che hanno visto pacchetti in un senso solo, `nf_conntrack_udp_timeout_stream` per quelli che hanno avuto risposta. Nel router di casa valgono 10 secondi tutte e due.
> - Sul tunnel `gwA` ha `10.X.99.1/24` e `casa` ha `10.X.99.10`.

## La mappa

| # | Problema | Tipo | Stato |
|---|---|---|---|
| 0 | Previsioni — il NAT di casa | Previsioni | — |
| 1 | `p1.sh` — il collegamento del dipendente | Costruisci | — |
| 2 | Il collegamento del collega (due guasti) | Guasto | — |

---

## Problema 0 — Previsioni

**Situazione.** Accendi la rete delle Previsioni con il comando di `dati/variante.txt`: `casa` collegata a `gwA` con WireGuard, attraverso il NAT di `modem`. Al posto di `X` metti il numero della variante.

> [!info] Il contesto
> **Lo scenario.** È la VPN di ogni dipendente in lavoro agile: un client sul portatile, un server in ufficio. Il client sta dietro uno o più NAT che non controlla.
> - **Il NAT e i flussi UDP**: il router di casa ricorda per un po' a quale macchina interna appartiene una porta pubblica. Finché `casa` manda pacchetti, il ricordo resta; dopo un po' di silenzio sparisce, e un pacchetto che arriva da fuori per quella porta viene scartato.
> - **Tenere vivo** (*PersistentKeepalive*): WireGuard può mandare un pacchetto vuoto ogni tot secondi, solo per tenere aperto il NAT.
> - **Tunnel diviso** (*split tunnel*) o **tutto nel tunnel**: il client manda nel tunnel solo le reti dell'ufficio, oppure tutto il suo traffico. Nel secondo caso anche internet passa dall'ufficio, che deve saperlo portare fuori.
>
> **Perché conta.** Senza il pacchetto che tiene vivo il NAT, l'ufficio non riesce a raggiungere il portatile dopo qualche secondo di silenzio, anche se il portatile raggiunge l'ufficio quando vuole.

**Compito.** Per ogni riga scrivi **prima** cosa ti aspetti, poi lanciala.

```sh
sudo ip netns exec casa wg show                     # che endpoint, che keepalive?
sudo ip netns exec gwA wg show                      # e gwA, da quale indirizzo e porta vede casa?
sudo ip netns exec modem conntrack -L -p udp        # cosa ricorda il router di casa, e per quanti secondi ancora?
sudo ip netns exec casa ping -c1 10.X.1.10          # casa raggiunge l'ufficio?
sudo ip netns exec casa tracepath -n 203.0.113.80   # e internet, da dove passa?
sudo ip netns exec modem conntrack -D -p udp; sudo ip netns exec a ping -c1 -W1 10.X.99.10
                                                    # il router dimentica tutto: l'ufficio raggiunge casa?
sleep 6; sudo ip netns exec a ping -c1 -W1 10.X.99.10   # e sei secondi dopo?
sudo ip netns exec gwA wg show                      # da quale indirizzo e porta vede casa, adesso?
```

**Verifica.** A mano, con Claude.

**Dopo.** Perché `gwA` vede `casa` con l'indirizzo `192.0.2.2` e non con `192.168.1.10`? Dopo che il router ha dimenticato tutto, chi ha rimesso in piedi il collegamento, e perché `gwA` vede adesso `casa` su una porta diversa? Cosa succederebbe se `casa` non mandasse mai niente da sola? E se `modem` cambiasse indirizzo pubblico mentre il tunnel è su?

---

## Problema 1 — `p1.sh`: il collegamento del dipendente

**Situazione.** Un dipendente lavora da casa: deve raggiungere le macchine dell'ufficio e, viceversa, l'assistenza dell'ufficio deve poter raggiungere il suo portatile in qualunque momento. La sua navigazione su internet non deve passare dall'ufficio.

> [!info] Il contesto
> **Lo scenario.** È la richiesta tipica di un'azienda: «la VPN per i dipendenti, ma senza far passare Netflix dalla nostra linea».
>
> **Perché conta.** Ogni scelta della configurazione del client (cosa va nel tunnel, ogni quanto tenere vivo il NAT) si vede in un comportamento preciso, e va decisa apposta.

```text
  ufficio 10.X.1.0/24              internet                    casa 192.168.1.0/24
 +---+      +-----+          +-------------------+          +-------+      +------+
 | a |------| gwA |----------|       inet        |----------| modem |------| casa |
 +---+      +-----+          | 203.0.113.80 (lo) |          +-------+      +------+
                             +-------------------+
              tunnel WireGuard 10.X.99.0/24: gwA .1, casa .10
```

| Macchina | Interfaccia | Indirizzo |
|---|---|---|
| `a` | `eth0` | `10.X.1.10/24` |
| `gwA` | `lan` | `10.X.1.1/24` |
| `gwA` | `wan` | `198.51.100.2/24` |
| `inet` | `sede-a` | `198.51.100.1/24` |
| `inet` | `casa` | `192.0.2.1/24` |
| `inet` | `lo` | `203.0.113.80/32`, il sito qualsiasi |
| `modem` | `inet` | `192.0.2.2/24` |
| `modem` | `lan` | `192.168.1.1/24` |
| `casa` | `eth0` | `192.168.1.10/24` |
| il tunnel | in `gwA` e in `casa` | `10.X.99.1/24` e `10.X.99.10/24` |

**Compito.** `p1.sh` costruisce da zero la rete del disegno, con il prefisso `10.X` della variante: l'ufficio della lezione 1 (`a`, `gwA`, `inet`; `gwB` e `b` possono restare), `modem` con il masquerade verso `inet` e i due tempi di conntrack del router di casa, `casa`. `inet` non conosce né le reti dell'ufficio né quella di casa. Poi:

- `gwA` come server WireGuard sulla porta 51820, con `casa` come vicino;
- `casa` come client, con la sua coppia di chiavi, che manda nel tunnel solo la LAN dell'ufficio e la rete del tunnel;
- il collegamento che resta raggiungibile dall'ufficio anche dopo un silenzio più lungo del tempo del NAT.

Il correttore controlla i due tempi di conntrack di `modem`, che `casa` raggiunga `a` e il sito di internet (con il primo salto in `modem`), poi aspetta 25 secondi senza traffico e controlla che `a` raggiunga `casa`. Perché non bastano 11 secondi lo scopri nel «Dopo».

**Verifica.** `sudo ../../../verifica.sh 17 3 1`

<details><summary>Indizio 1</summary>

Il server non sa dove sta il client finché il client non parla: quale lato deve avere l'endpoint dell'altro?

</details>

<details><summary>Indizio 2</summary>

Dopo 25 secondi `a` non raggiunge più `casa`? Cosa ricorda ancora `modem`? Cerca in `man wg` cosa tiene vivo un NAT.

</details>

**Dopo.** Togli da `casa` ciò che tiene vivo il NAT e misura: dopo quanti secondi di silenzio l'ufficio non raggiunge più `casa`? Sono più di 10: cattura sul cavo fra `casa` e `modem` e guarda chi ha mandato un pacchetto, quando, e di che tipo (il problema 1 della lezione 1 ti dice come riconoscerlo). Metti tutto il traffico di `casa` nel tunnel: cosa serve in più in `gwA` perché `casa` raggiunga ancora internet? Perché il server non ha bisogno di sapere l'indirizzo del client?

---

## Problema 2 — Il collegamento del collega

**Situazione.** Accendi la rete del guasto con il comando di `dati/variante.txt`: il collegamento di un collega, come nel problema 1, ma qualcosa non va. Sono cambiate **due** cose.

> [!info] Il contesto
> **Lo scenario.** «La VPN va, ma da quando la uso non navigo più», «la VPN va, ma l'assistenza non riesce a collegarsi al mio portatile»: due telefonate diverse, due configurazioni diverse.
>
> **Perché conta.** I sintomi di una VPN da casa dipendono da chi prova, e da quando: per trovarli bisogna provare in tutti e due i sensi, e dopo un po' di silenzio.

**Compito.**

1. Trova le due cose cambiate e scrivile in `risposte.txt` con la chiave `cause:`, separate da uno spazio. Scegli fra:
   - `keepalive`: il client non tiene vivo il NAT;
   - `tutto`: il client manda nel tunnel tutto il suo traffico;
   - `consentiti`: il server non consente al client il suo indirizzo nel tunnel.
2. Riparale sul posto, senza rifare la rete.

Il correttore controlla le cause e che la rete sia ancora quella del kit, poi rifà i controlli del problema 1.

**Verifica.** `sudo ../../../verifica.sh 17 3 2`

<details><summary>Indizio 1</summary>

Prova da `casa` verso l'ufficio e verso internet, poi dall'ufficio verso `casa`, subito e dopo 25 secondi di silenzio. Cosa funziona, e cosa no?

</details>

**Dopo.** Quale dei tre guasti avrebbe notato per primo il collega, e quale l'assistenza? Perché il guasto `tutto` è anche un problema di sicurezza per l'ufficio?

---

## Diario

Domande numerate, risposte e correzioni di questa lezione.


---

← [Lezione 2](l2-ipsec.md) · ↑ [Modulo 17](README.md) · → [Modulo 18](../18-httpProxy/README.md)
