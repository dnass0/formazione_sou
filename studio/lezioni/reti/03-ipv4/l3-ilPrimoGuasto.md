---
tags:
  - lezione
  - reti
aliases:
  - Reti 03.3 — Il primo guasto
---
# Reti 03.3 — Il primo guasto

Finora hai costruito reti che funzionano. Il lavoro vero, però, comincia quando una rete non funziona e non sai perché. Prima impari a leggere i messaggi d'errore che ICMP manda indietro, poi ripari lo script di un collega, infine la prima rete rotta: il guasto è nello strato 3, il punto non te lo dice nessuno.

```sh
cd ~/formazione_sou/studio/lab/reti
sudo ./prepara.sh 03 3 && cd palestra/m03/l3
cat dati/variante.txt
```

> [!info] Le ipotesi di tutta la lezione
> - Hai fatto le lezioni 1 e 2.
> - `prepara.sh` accende la rete del problema 1. La rete del problema 3 si accende con il comando scritto in `dati/variante.txt` (stesso seme, più `--guasto`), e cancella quella del problema 1. Il correttore del problema 2 cancella tutte e due.
> - Per ripulire la VM da tutti i namespace (per esempio prima di rilanciare uno script che li crea): `sudo ip -all netns delete`.
> - Nel problema 3 **non rifai la rete da capo**: la ripari dove sta. Il correttore se ne accorge.

## La mappa

| # | Problema | Tipo | Stato |
|---|---|---|---|
| 1 | `risposte.txt` — quattro destinazioni, quattro silenzi diversi | Risposte | — |
| 2 | `p2.sh` — lo script del collega | Ripara | — |
| 3 | La rete che non va (strato 3) | Guasto | — |

---

## Problema 1 — Quattro destinazioni, quattro silenzi diversi

**Situazione.** Da `a` provi a raggiungere quattro indirizzi (in `dati/variante.txt`). Nessuno risponde, ma non tutti nello stesso modo: a volte torna un messaggio d'errore, a volte niente. Devi dire, per ognuno, cosa torna.

> [!info] Il contesto
> **Lo scenario.** «Non risponde» non è una diagnosi. Il tipo di errore dice chi ha rifiutato il pacchetto e perché, e quindi dove guardare.
> - **ICMP Destination Unreachable** (tipo 3, «destinazione irraggiungibile»): il messaggio di un router o di una macchina che non può consegnare. Il **codice** dice perché: rete irraggiungibile, macchina irraggiungibile, porta irraggiungibile, comunicazione vietata dall'amministratore, e altri (RFC 792, RFC 1812).
> - **Buco nero** (*blackhole*): una rotta che scarta i pacchetti senza dire niente a nessuno.
>
> **Perché conta.** Un errore immediato, uno dopo tre secondi e un silenzio totale portano a guasti diversi: una rotta che manca, una macchina spenta, un filtro.

**Compito.** Per ognuna delle quattro destinazioni aggiungi a `risposte.txt` una riga `destinazione_K: TIPO/CODICE` con il tipo e il codice ICMP del messaggio che torna ad `a` (per esempio `3/2`), oppure `destinazione_K: nessuna` se non torna niente.

Non leggere la configurazione di `r`: il punto è capirlo dal filo, come quando il router non è tuo.

**Verifica.** `sudo ../../../verifica.sh 03 3 1`

<details><summary>Indizio 1</summary>

Cosa stampa `ping` per ognuna? I messaggi sono a parole: come trovi il tipo e il codice veri? Cattura su `a` mentre provi, e fai stampare a `tcpdump` più dettagli.

</details>

<details><summary>Indizio 2</summary>

Una delle quattro risposte arriva dopo qualche secondo, le altre subito. Cosa sta aspettando `r` in quei secondi? Guarda la sua porta verso la LAN 2 mentre provi quella destinazione.

</details>

**Dopo.** Chi ha mandato ogni messaggio: `r` o la destinazione? Perché il caso «nessuna» è il più difficile da diagnosticare? Quale dei quattro casi assomiglia a un firewall che scarta, e quale a uno che rifiuta?

---

## Problema 2 — `p2.sh`: lo script del collega

**Situazione.** Un collega ha scritto lo script che costruisce la catena `a` – `r1` – `r2` – `b` (lo trovi in `dati/rete-collega.sh`), poi è andato in ferie. Ti ha lasciato un biglietto: «funziona quasi, `a` non arriva a `b`». Lo devi rimettere a posto, cambiando il meno possibile.

```text
 +---+  LAN 1   +----+  transito /30  +----+  LAN 2   +---+
 | a |----------| r1 |----------------| r2 |----------| b |
 +---+          +----+                +----+          +---+
```

> [!info] Il contesto
> **Lo scenario.** Si eredita spesso la configurazione scritta da altri: script, file di Ansible, Terraform. Riscriverla da capo costa e cancella le scelte che non capisci ancora; ripararla obbliga a leggerla.
> - **Ripara** (la forma di problema): un programma rotto da capire prima di correggerlo, come nella lezione 01 di scripting.
> - **Uscita d'errore** (*standard error*, stderr): il canale su cui i comandi scrivono gli errori. Uno script bash, se non gli si dice altro, dopo un comando fallito **va avanti** con il successivo: l'errore resta solo sullo schermo.
>
> **Perché conta.** Non tutti gli sbagli producono un errore. Un comando che il kernel accetta ma che non fa ciò che serve è il più difficile da trovare: lo si scopre solo provando la rete.

**Compito.** Copia lo script in `p2.sh` e correggilo:

- costruisce da zero la rete del disegno, con gli indirizzi scritti nei commenti dello script;
- finisce con codice 0 e **non stampa errori**;
- il correttore controlla che `r1` e `r2` stiano sulla stessa rete di transito, che `a` e `b` si raggiungano e le strade: `r1 r2 b` all'andata, `r2 r1 a` al ritorno.

Prima di lanciarlo, leggilo tutto e scrivi su carta quali righe pensi che falliranno, e perché. Poi lancialo su una VM pulita e confronta.

**Verifica.** `sudo ../../../verifica.sh 03 3 2`

<details><summary>Indizio 1</summary>

Lancia lo script del collega così com'è e conta le righe d'errore. Per ognuna: quale comando l'ha prodotta? Cosa mancava al kernel, in quel momento, per accettarlo?

</details>

<details><summary>Indizio 2</summary>

Un errore dice dove il kernel ha rifiutato un comando, non per forza dove sta lo sbaglio. Il comando rifiutato parla di un indirizzo: chi dovrebbe averlo, e ce l'ha davvero, con quel prefisso?

</details>

<details><summary>Indizio 3</summary>

Niente più errori, ma il ping non passa ancora? Segui il pacchetto salto per salto: fin dove arriva? Confronta ciò che lo script fa a `r1` con ciò che fa a `r2`.

</details>

**Dopo.** Quanti sbagli c'erano, e quanti davano un errore? Perché il comando sbagliato su `r1` non ha dato errore? Come avrebbe potuto il collega far fermare lo script al primo errore, e perché a volte non conviene?

---

## Problema 3 — La rete che non va

**Situazione.** Accendi la rete del guasto con il comando di `dati/variante.txt`. È una catena `a` – `r1` – `r2` – `b` (LAN 1, transito `/30`, LAN 2) che ieri funzionava; oggi `a` non raggiunge più `b`. Qualcuno ha cambiato **una sola cosa**, nello strato 3: un indirizzo, una rotta, un gateway, o l'inoltro di un router.

```text
 +---+  LAN 1   +----+  transito /30  +----+  LAN 2   +---+
 | a |----------| r1 |----------------| r2 |----------| b |
 +---+          +----+                +----+          +---+
```

> [!info] Il contesto
> **Lo scenario.** Una chiamata all'helpdesk: «dall'ufficio non arrivo al server». Si procede per strati e per salti, dal più vicino al più lontano, e ogni prova divide in due lo spazio dove può stare il guasto.
> - **Diagnosi per metà** (in inglese *divide and conquer*): una prova che dice «il guasto è prima di qui» oppure «dopo di qui».
> - **Riparare sul posto**: correggere il punto rotto senza ricostruire tutto. Su una rete in produzione è l'unico modo: rifare da capo vuol dire interrompere chi funziona.
>
> **Perché conta.** Chi cambia cose a caso finché funziona spesso rompe altro, e non sa mai cosa era successo.

**Compito.**

1. Trova il guasto e scrivi in `risposte.txt`:
   - `namespace: NOME` (il namespace dove sta il guasto);
   - `causa: X` dove `X` è uno fra `indirizzo`, `rotta`, `gateway`, `inoltro`.
2. Riparalo sul posto, con una correzione nel punto rotto. Non cancellare né ricreare namespace e interfacce.

Il correttore controlla la diagnosi, che la rete sia la stessa che ha acceso `prepara.sh`, che `a` raggiunga `b` e che le strade siano `r1 r2 b` all'andata e `r2 r1 a` al ritorno.

**Verifica.** `sudo ../../../verifica.sh 03 3 3`. Per ricominciare: lo stesso comando di `prepara.sh` con `--guasto`.

<details><summary>Indizio 1</summary>

Da `a`: fin dove arrivi? Il primo router risponde? E quello dopo? Cosa ti dice la strada misurata a TTL crescente, e cosa dice l'eventuale messaggio d'errore?

</details>

<details><summary>Indizio 2</summary>

Il guasto può stare sull'andata o sul ritorno. Prova da tutte e due le parti, e guarda dove un pacchetto arriva ma la risposta no: cattura sul router di quel tratto.

</details>

<details><summary>Indizio 3</summary>

Hai trovato il namespace? Confronta indirizzi, rotte e inoltro con ciò che servirebbe secondo il disegno. Quale delle quattro cause spiega *tutti* i sintomi che hai visto?

</details>

**Dopo.** Racconta il percorso della tua diagnosi: quali prove hai fatto, in che ordine, cosa ti ha detto ognuna. Quale prova, fatta per prima, ti avrebbe portato al guasto più in fretta? Prova anche le altre varianti del guasto con un altro seme.

---

## Diario

Domande numerate, risposte e correzioni di questa lezione.


---

← [Lezione 2](l2-instradare.md) · ↑ [Modulo 03](README.md) · → [Modulo 04](../04-ipv6/README.md)
