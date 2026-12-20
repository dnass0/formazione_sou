---
tags:
  - lezione
  - reti
aliases:
  - Reti 17.2 — IPsec
---
# Reti 17.2 — IPsec

IPsec è la VPN che parlano i router di tutti i produttori, i firewall e il cloud: le VPN di sito di AWS, di Azure e di Google sono IPsec. Di solito un programma (IKE) negozia le chiavi da solo; qui le scrivi a mano, per vedere cosa c'è sotto: le **associazioni di sicurezza**, che dicono come cifrare, e le **politiche**, che dicono cosa cifrare. Poi costruisci il tunnel e ripari un tunnel che non va.

```sh
cd ~/formazione_sou/studio/lab/reti
sudo ./prepara.sh 17 2 && cd palestra/m17/l2
cat dati/variante.txt
```

> [!info] Le ipotesi di tutta la lezione
> - Hai fatto la lezione 1: la rete è la stessa.
> - IPsec è nel kernel di Linux; si configura con `ip xfrm` (pagina `ip-xfrm(8)`; *xfrm* sta per *transform*, «trasformazione»). Nella vita vera le chiavi le negozia un programma IKE (*Internet Key Exchange*), come Libreswan su Rocky o strongSwan, che scrive nel kernel esattamente ciò che qui scrivi tu.
> - Il cifrario della lezione è **AES-GCM** (*Advanced Encryption Standard* in *Galois/Counter Mode*): cifra e autentica ogni pacchetto con un solo passaggio. Nel kernel si chiama `rfc4106(gcm(aes))`, dalla RFC 4106 che lo adatta a ESP. La chiave è di 160 bit: 128 per AES più 32 di **sale** (*salt*), un valore fisso che, unito al numero di ogni pacchetto, rende diverso per ogni pacchetto il punto di partenza della cifratura. Il codice di controllo (*ICV*, *Integrity Check Value*) che chiude ogni pacchetto è di 128 bit.

## La mappa

| # | Problema | Tipo | Stato |
|---|---|---|---|
| 0 | Previsioni — le associazioni e le politiche | Previsioni | — |
| 1 | `p1.sh` — il tunnel ESP con le chiavi scritte a mano | Costruisci | — |
| 2 | Il tunnel che non va (due guasti) | Guasto | — |

---

## Problema 0 — Previsioni

**Situazione.** Accendi la rete delle Previsioni con il comando di `dati/variante.txt`: le due sedi unite da un tunnel IPsec fra `gwA` e `gwB`. Leggi cosa c'è nel kernel e cosa passa su internet. Al posto di `X` metti il numero della variante.

> [!info] Il contesto
> **Lo scenario.** Quando una VPN IPsec «è su ma non passa niente», il tecnico guarda proprio queste due tabelle: le associazioni ci sono? Le politiche prendono il traffico giusto?
> - **ESP** (*Encapsulating Security Payload*, RFC 4303): il protocollo IP numero 50, che porta i pacchetti cifrati. In **modo tunnel** cifra il pacchetto intero e gli mette davanti un'intestazione IP nuova, fra i due gateway.
> - **SA** (*Security Association*, «associazione di sicurezza»): un senso del tunnel, con i due indirizzi, il cifrario, la chiave e un numero, lo **SPI** (*Security Parameter Index*), che viaggia in chiaro in ogni pacchetto ESP e dice a chi lo riceve quale chiave usare. Per i due sensi servono due SA.
> - **Politica** (*Security Policy*): una regola che dice quali pacchetti vanno protetti (un **selettore**: sorgente e destinazione) e con quale SA. Ha una direzione: `out` per i pacchetti che escono, `in` per quelli destinati al gateway stesso, `fwd` per quelli che il gateway inoltra dopo averli decifrati.
>
> **Perché conta.** In IPsec il routing non decide niente: è la politica a prendere un pacchetto e a mandarlo nel tunnel. Chi la scrive male cifra troppo, troppo poco, o lascia uscire in chiaro ciò che doveva essere protetto.

**Compito.** Per ogni riga scrivi **prima** cosa ti aspetti, poi lanciala.

```sh
sudo ip -n gwA xfrm state                       # quante SA? quali SPI, in quale senso?
sudo ip -n gwA xfrm policy                      # quali politiche, con quali direzioni?
sudo ip netns exec inet timeout 6 tcpdump -nn -i sede-a & sleep 1
sudo ip netns exec a ping -c2 10.X.2.10         # cosa vede inet?
sleep 5; sudo ip -n gwA -s xfrm state           # cosa contano le SA?
sudo ip -n gwA route get 10.X.2.10              # che strada prende il pacchetto, per il routing?
```

**Verifica.** A mano, con Claude.

**Dopo.** Cosa c'è in chiaro in un pacchetto ESP, e cosa no? Perché nessuna rotta di `gwA` parla del tunnel? Perché in `gwB` serve una politica `fwd`, e per quali pacchetti? Cosa succederebbe se le chiavi qui scritte a mano non cambiassero mai, e cosa fa IKE per evitarlo?

---

## Problema 1 — `p1.sh`: il tunnel ESP con le chiavi scritte a mano

**Situazione.** Le due sedi, unite questa volta da IPsec in modo tunnel, con gli SPI della variante e le chiavi scritte dallo script.

> [!info] Il contesto
> **Lo scenario.** Le chiavi a mano non si usano in produzione, ma sono il modo migliore per capire IPsec, e ogni tanto per provare un collegamento quando IKE non parte.
>
> **Perché conta.** Un tunnel IPsec funziona solo se i due gateway sono d'accordo su tutto: indirizzi, SPI, chiavi, cifrario e selettori. Un dettaglio diverso basta a fermarlo, in silenzio.

**Compito.** `p1.sh` costruisce da zero la rete della lezione 1, senza WireGuard, e:

- in `gwA` e `gwB`, le due SA ESP in modo tunnel fra gli indirizzi pubblici: da `gwA` a `gwB` con lo SPI della variante per quel senso, da `gwB` a `gwA` con l'altro, con il cifrario della lezione e le chiavi generate dallo script;
- le politiche che proteggono tutto il traffico fra `10.X.1.0/24` e `10.X.2.0/24`, nei due sensi, in ogni gateway.

Il correttore controlla che `inet` non conosca le reti delle sedi, che `a` e `b` si raggiungano nei due sensi e che il primo salto da `a` sia `gwA`. Poi cattura fra `gwA` e `inet`: devono passare pacchetti ESP con gli SPI della variante, nei due sensi, e nessun ping in chiaro.

**Verifica.** `sudo ../../../verifica.sh 17 2 1`

<details><summary>Indizio 1</summary>

Le SA si scrivono uguali in tutti e due i gateway? E le politiche? Pensa a cosa fa ognuno con un pacchetto che esce, con uno che arriva cifrato e con uno decifrato da inoltrare.

</details>

<details><summary>Indizio 2</summary>

Il ping parte, ESP passa su internet, ma non arriva niente a `b`? Guarda in `gwB` i contatori delle SA e delle politiche, come nelle Previsioni: il pacchetto viene decifrato? E poi?

</details>

**Dopo.** Cosa succede se dai la stessa chiave ai due sensi? Perché lo SPI è scelto da chi riceve, nelle VPN vere? Quanto spazio ruba ESP in modo tunnel, rispetto al GRE del modulo 11?

---

## Problema 2 — Il tunnel che non va

**Situazione.** Accendi la rete del guasto con il comando di `dati/variante.txt`: le due sedi unite da IPsec, come nel problema 1, costruite dal kit. `a` e `b` non si raggiungono. Sono cambiate **due** cose.

> [!info] Il contesto
> **Lo scenario.** Con IKE questi guasti si vedono come «la fase 2 non sale» o «il tunnel è su ma non passa niente»; sotto c'è sempre una SA o una politica che non torna.
>
> **Perché conta.** I contatori di IPsec dicono dove si perde un pacchetto: chi li sa leggere non deve provare a caso.

**Compito.**

1. Trova le due cose cambiate e scrivile in `risposte.txt` con la chiave `cause:`, separate da uno spazio. Scegli fra:
   - `spi`: i due lati non sono d'accordo su uno SPI;
   - `chiave`: i due lati non sono d'accordo su una chiave;
   - `fwd`: un gateway non ha la politica per inoltrare i pacchetti decifrati;
   - `selettore`: una politica protegge le reti sbagliate.
2. Riparale sul posto, senza rifare la rete.

Il correttore controlla le cause e che la rete sia ancora quella del kit, poi rifà i controlli del problema 1.

**Verifica.** `sudo ../../../verifica.sh 17 2 2`

<details><summary>Indizio 1</summary>

Cattura su internet: passa ESP? Con quali SPI? Poi i contatori delle SA in `gwB`, come nelle Previsioni, e quelli degli errori di xfrm, nel file `/proc/net/xfrm_stat` letto nel suo namespace: ogni riga ha il nome di un motivo di scarto.

</details>

**Dopo.** Quale dei quattro guasti fa uscire i pacchetti in chiaro verso internet, e perché `inet` li scarta lo stesso? Come lo noteresti se `inet` fosse un vero fornitore?

---

## Diario

Domande numerate, risposte e correzioni di questa lezione.


---

← [Lezione 1](l1-wireguard.md) · ↑ [Modulo 17](README.md) · → [Lezione 3](l3-ilDipendenteDaCasa.md)
