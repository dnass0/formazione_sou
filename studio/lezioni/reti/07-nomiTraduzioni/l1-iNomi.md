---
tags:
  - lezione
  - reti
aliases:
  - Reti 07.1 — I nomi
---
# Reti 07.1 — I nomi

Nessuno scrive `10.4.7.80` in un browser: si scrive un nome, e qualcuno lo traduce. Su Linux la traduzione passa da più fonti, in un ordine deciso da un file, e una di queste fonti è il **DNS**. Qui guardi una domanda DNS sul filo, costruisci il server dei nomi di una rete interna e scopri chi risponde per primo quando le fonti non sono d'accordo.

```sh
cd ~/formazione_sou/studio/lab/reti
sudo ./prepara.sh 07 1 && cd palestra/m07/l1
cat dati/variante.txt
```

> [!info] Le ipotesi di tutta la lezione
> - Hai fatto i moduli 03 e 05: indirizzi, rotte, UDP.
> - **File per namespace:** `ip netns exec NOME` monta ogni file di `/etc/netns/NOME/` al posto del file con lo stesso nome in `/etc/`, solo per i comandi lanciati in quel namespace (`man ip-netns`). Così ogni macchina finta ha i suoi `resolv.conf`, `hosts` e `nsswitch.conf`, e quelli della VM non si toccano.
> - Il server dei nomi è ancora `dnsmasq`, questa volta come DNS. Per fare domande si usa `dig` (*domain information groper*, «chi tasta le informazioni dei domini»; pacchetto `bind-utils`, pagina `dig(1)`), che chiede **solo** al DNS.

## La mappa

| # | Problema | Tipo | Stato |
|---|---|---|---|
| 0 | Previsioni — chi traduce i nomi | Previsioni | — |
| 1 | `previsione.txt` — tre domande al DNS | Previsione del filo | — |
| 2 | `p2.sh` — il DNS della rete interna | Costruisci | — |
| 3 | `risposte.txt` — chi risponde per primo | Risposte | — |

---

## Problema 0 — Previsioni

**Situazione.** Prima di costruire un DNS, guardi come la VM traduce i nomi oggi.

> [!info] Il contesto
> **Lo scenario.** «Il sito non va» e il sito è acceso: spesso è il nome che si traduce male, o non si traduce. All'EX200 si chiede di configurare la risoluzione dei nomi.
> - **DNS** (*Domain Name System*, RFC 1034 e 1035): il sistema distribuito che traduce i nomi in indirizzi (e altro). Le domande viaggiano di solito su UDP, porta 53.
> - **Risolutore** (*resolver*): la parte della libreria C che fa le domande per conto dei programmi; legge `/etc/resolv.conf` per sapere a quale server chiedere.
> - **`nsswitch.conf`** (*Name Service Switch*, «commutatore dei servizi di nomi»): dice in che ordine cercare (per esempio prima `files`, cioè `/etc/hosts`, poi `dns`). `getent` (*get entries*, «prendi le voci») interroga esattamente come i programmi, seguendo quell'ordine; `dig` invece chiede solo al DNS.
>
> **Perché conta.** `ping nome` e `dig nome` possono dare risposte diverse: chi non lo sa conclude che il DNS è guasto quando è il file `hosts`, o il contrario.

**Compito.** Per ogni riga scrivi **prima** cosa ti aspetti, poi lanciala.

```sh
cat /etc/resolv.conf
grep '^hosts' /etc/nsswitch.conf
getent hosts localhost
dig +short localhost
getent hosts reti
dig rockylinux.org
dig -x 8.8.8.8 +short
sudo mkdir -p /etc/netns/prova; echo '192.0.2.99 prova.lab' | sudo tee /etc/netns/prova/hosts
sudo ip netns add prova
sudo ip netns exec prova getent hosts prova.lab
getent hosts prova.lab
sudo ip netns del prova; sudo rm -r /etc/netns/prova
```

**Verifica.** A mano, con Claude.

**Dopo.** Perché `getent hosts reti` risponde e `dig reti` no? Leggi l'uscita completa di `dig`: cosa sono le sezioni *QUESTION* e *ANSWER*, il TTL, il flag `aa`? Cosa fa il server scritto in `resolv.conf` quando non conosce un nome?

---

## Problema 1 — `previsione.txt`: tre domande al DNS

**Situazione.** Il kit mette `cli` e il server `dns` su un cavo; `dns` conosce i nomi di `lab.interno`. Da `cli` partono tre domande, una dopo l'altra, con `dig` (dettagli in `dati/variante.txt`): un nome che esiste, uno che non esiste, e il nome di un indirizzo. Prima di guardare, scrivi cosa passerà sul filo.

> [!info] Il contesto
> **Lo scenario.** Una cattura sulla porta 53 dice subito se il problema è la domanda (nome sbagliato, tipo sbagliato) o la risposta (server che dice «non esiste»).
> - **Record** e **tipo**: il DNS non conserva solo indirizzi. **A** (*address*) è un indirizzo IPv4; **AAAA** un IPv6 (quattro volte A: 128 bit invece di 32); **PTR** (*pointer*, «puntatore») un nome a partire da un indirizzo; **CNAME** (*canonical name*, «nome canonico») un alias che rimanda al nome vero; **MX** (*mail exchanger*) il server di posta di un dominio.
> - **Risoluzione inversa**: per sapere il nome di `a.b.c.d` si chiede un PTR per il nome `d.c.b.a.in-addr.arpa`, con i numeri al contrario. `in-addr` sta per *Internet address*; `arpa` è il dominio riservato all'infrastruttura di internet, e il nome viene da ARPANET, la rete da cui internet è nata.
> - **Esito** (*RCODE*): `NOERROR` (tutto bene, anche se le risposte sono zero), `NXDOMAIN` (*non-existent domain*, il nome non esiste), `SERVFAIL`, `REFUSED`.
>
> **Perché conta.** «Il nome non esiste» e «il server non risponde» sono guasti diversi: il primo è un errore nei dati, il secondo nella rete o nel servizio.

**Compito.** In `previsione.txt` una riga per pacchetto DNS, nell'ordine:

```text
domanda DA A TIPO NOME
risposta DA A ESITO NUMERO
```

- `DA` e `A` sono `cli` o `dns`.
- `TIPO` è il tipo di record chiesto (`a`, `ptr`, ...); `NOME` il nome chiesto, senza il punto finale.
- `ESITO` è `noerror`, `nxdomain`, `servfail` o `refused`; `NUMERO` quante risposte contiene la sezione *ANSWER*.

**Verifica.** `sudo ../../../verifica.sh 07 1 1`

<details><summary>Indizio 1</summary>

Per la terza domanda: quale nome chiede davvero `dig -x`? Scrivilo cifra per cifra.

</details>

<details><summary>Indizio 2</summary>

Un nome che non esiste: quante risposte ha la sezione *ANSWER*? E l'esito?

</details>

**Dopo.** Da quale porta parte la domanda di `cli`? Cambia ogni volta? Perché? Cosa c'è nella sezione *AUTHORITY* della risposta `nxdomain`?

---

## Problema 2 — `p2.sh`: il DNS della rete interna

**Situazione.** La rete interna ha un server web, un database e un server di posta, e vuoi chiamarli per nome. Il server dei nomi lo fai con `dnsmasq`, la macchina di prova è `cli`.

> [!info] Il contesto
> **Lo scenario.** Ogni azienda ha un DNS interno, con nomi che fuori non esistono (`lab.interno`). In laboratorio e nei piccoli uffici lo fa spesso proprio `dnsmasq`.
> - **Zona**: l'insieme dei nomi di cui un server è responsabile (qui `lab.interno`, e la zona inversa della rete).
> - **Dominio di ricerca** (`search` in `resolv.conf`): il suffisso che il risolutore aggiunge ai nomi corti: con `search lab.interno`, `web` diventa `web.lab.interno`.
> - **Autoritativo per un dominio**: un server che, per i nomi di quel dominio, risponde da sé (anche «non esiste») invece di girare la domanda ad altri.
>
> **Perché conta.** Un DNS interno che non si dichiara responsabile del suo dominio rimanda le domande fuori: nomi interni che finiscono su internet, e risposte lente o sbagliate.

**Compito.** `p2.sh` costruisce da zero la rete `cli` (`.10`) – `dns` (`.53`) sulla rete `10.V.7.0/24` della variante, con:

| Nome | Record |
|---|---|
| `web.lab.interno` | A `10.V.7.80`, e il PTR di `10.V.7.80` torna a `web.lab.interno` |
| `db.lab.interno` | A `10.V.7.81` |
| `www.lab.interno` | alias (CNAME) di `web.lab.interno` |
| `lab.interno` | la posta va a `posta.lab.interno`, priorità 10 |

- `dns` è responsabile di `lab.interno`: a un nome che non c'è risponde `NXDOMAIN`. Non usa il file `hosts` né il `resolv.conf` della VM.
- `cli` chiede a `dns` e ha `lab.interno` come dominio di ricerca (con i file per namespace).
- Il correttore interroga da `cli` con `dig` e con `getent`.

**Verifica.** `sudo ../../../verifica.sh 07 1 2`

<details><summary>Indizio 1</summary>

Comincia da un solo nome: `dnsmasq` in `dns` che risponde per `web.lab.interno`, e `dig` da `cli` che lo chiede direttamente al server. Poi aggiungi un record alla volta, e dopo ognuno chiedilo con `dig` indicando il tipo.

</details>

<details><summary>Indizio 2</summary>

In `man dnsmasq` ogni tipo di record ha la sua scelta: cercale con le sigle dei tipi (`cname`, `mx`) e con la parola *host*. Per il dominio: cosa vuol dire, nel manuale, che un dominio è «locale»?

</details>

<details><summary>Indizio 3</summary>

Il correttore dice che `dns` risponde con il file `hosts` della VM? `dnsmasq` di suo legge due file di sistema: quali, e come gli dici di non farlo?

</details>

**Dopo.** Cosa risponde `dig www.lab.interno`: uno o due record? Perché un CNAME non può stare accanto ad altri record dello stesso nome? Cosa vuol dire il flag `aa` nelle risposte del tuo server?

---

## Problema 3 — `risposte.txt`: chi risponde per primo

**Situazione.** Sulla rete accesa da `prepara.sh`, la macchina `pc` ha un file `hosts` suo, un `nsswitch.conf` suo e chiede al server `dns`. Il file e il server non sono d'accordo su tutti i nomi. Devi dire cosa ottiene ogni comando.

> [!info] Il contesto
> **Lo scenario.** Una voce dimenticata in `/etc/hosts` dopo un trasloco di server fa andare una macchina, una sola, al server vecchio. È un classico, e non si vede con `dig`.
>
> **Perché conta.** Si diagnostica bene solo sapendo quale fonte ha risposto.

**Compito.** Prima **prevedi** leggendo solo i tre file di `pc` (in `/etc/netns/pc/`) e interrogando il server con `dig`; poi controlla con i comandi. Aggiungi a `risposte.txt` (un indirizzo, oppure `nessuno`):

| Chiave | Domanda |
|---|---|
| `getent_nas` | Cosa stampa `getent hosts nas` lanciato in `pc` (solo l'indirizzo) |
| `dig_nas` | Cosa risponde `dig +short nas` lanciato in `pc` |
| `getent_archivio`, `dig_archivio` | Lo stesso per `archivio` |
| `getent_stampante` | `getent hosts stampante` in `pc` |
| `prima_fonte` | La fonte che `pc` consulta per prima: `files` o `dns` |

**Verifica.** `sudo ../../../verifica.sh 07 1 3`

<details><summary>Indizio 1</summary>

Quale riga di `nsswitch.conf` conta per i nomi di macchina? E `dig` la legge?

</details>

**Dopo.** Quale comando usa `ping`: come `getent` o come `dig`? E `curl`? Su Rocky `/etc/nsswitch.conf` lo gestisce `authselect`: cosa succede se lo modifichi a mano?

---

## Diario

Domande numerate, risposte e correzioni di questa lezione.


---

↑ [Modulo 07](README.md) · → [Lezione 2](l2-leTraduzioni.md)
