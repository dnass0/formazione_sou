---
tags:
  - lezione
  - reti
aliases:
  - Reti 15.3 — DNSSEC
---
# Reti 15.3 — DNSSEC

Un risolutore crede a ogni risposta che arriva dall'indirizzo giusto con il numero giusto: chi riesce a infilarne una falsa prima di quella vera manda gli utenti dove vuole. **DNSSEC** aggiunge le firme: ogni risposta porta la prova di chi l'ha scritta, e il risolutore la controlla. Qui guardi una zona firmata e una risposta falsificata, firmi la zona dell'azienda e ripari le firme che non tornano.

```sh
cd ~/formazione_sou/studio/lab/reti
sudo ./prepara.sh 15 3 && cd palestra/m15/l3
cat dati/variante.txt
```

> [!info] Le ipotesi di tutta la lezione
> - Hai fatto le lezioni 1 e 2: la gerarchia del kit, named e unbound.
> - **La catena del kit**: la zona `lab.` è firmata dal kit, e il risolutore `ris` si fida della sua chiave, scritta nel file della sua ancora (lo vedi nel problema 0). Su internet l'ancora dei risolutori è la chiave della radice; qui, per semplicità, la radice finta non è firmata.
> - Gli strumenti sono quelli di BIND: `dnssec-keygen(8)`, `dnssec-signzone(8)` e `dnssec-dsfromkey(8)` (pacchetto `bind-dnssec-utils`). Il registro di `lab.` è lo script `dati/registro.sh`, che pubblica nella zona `lab.` i DS che gli dai.

## La mappa

| # | Problema | Tipo | Stato |
|---|---|---|---|
| 0 | Previsioni — una zona firmata, una risposta falsa | Previsioni | — |
| 1 | `p1.sh` — firmare la zona dell'azienda | Costruisci | — |
| 2 | Le firme che non tornano (due guasti) | Guasto | — |

---

## Problema 0 — Previsioni

**Situazione.** Accendi la rete delle Previsioni con il comando di `dati/variante.txt`: la gerarchia del kit con `lab.` e `azienda.lab.` firmate, e il risolutore che controlla le firme. Guardi cosa c'è in più nelle risposte, poi falsifichi un record. Al posto di `X` e di `P` metti i numeri della variante (`P` è l'ultimo numero dell'indirizzo di `posta`).

> [!info] Il contesto
> **Lo scenario.** Nel 2008 Dan Kaminsky mostrò come avvelenare la cache di quasi tutti i risolutori di internet in pochi secondi. Le difese immediate resero l'attacco più difficile; DNSSEC lo rende inutile, perché una risposta falsa non ha una firma valida.
> - **DNSSEC** (*DNS Security Extensions*, RFC 4033-4035): ogni insieme di record della zona ha la sua firma, un record **RRSIG**; le chiavi pubbliche della zona sono record **DNSKEY**. Di solito le chiavi sono due: la **ZSK** (*Zone Signing Key*) firma i record, la **KSK** (*Key Signing Key*) firma le chiavi.
> - **DS** (*Delegation Signer*): l'impronta della KSK di una zona, pubblicata dalla zona di sopra, accanto alla delega. È l'anello che lega le due zone: la zona di sopra garantisce quale chiave è quella giusta per la zona di sotto.
> - **Catena di fiducia** e **ancora** (*trust anchor*): il risolutore parte da una chiave di cui si fida (l'ancora) e scende, controllando a ogni livello il DS e le firme. Se tutto torna risponde con il flag **ad** (*authenticated data*); se una firma non torna risponde SERVFAIL. Il flag **cd** (*checking disabled*) in una domanda gli chiede di non controllare.
>
> **Perché conta.** Con DNSSEC un errore di firma spegne la zona per tutti i risolutori che controllano, proprio come farebbe un attacco. Le firme scadute sono uno dei guasti DNS più comuni dei grandi siti.

**Compito.** Per ogni riga scrivi **prima** cosa ti aspetti, poi lanciala.

```sh
sudo ip netns exec cli dig @10.X.53.3 www.azienda.lab +dnssec +norecurse   # cosa c'è in più nella risposta?
sudo ip netns exec cli dig @10.X.53.3 azienda.lab DNSKEY +norecurse         # quante chiavi? cosa dicono i numeri 256 e 257?
sudo ip netns exec cli dig @10.X.53.2 azienda.lab DS +norecurse             # chi pubblica il DS di azienda.lab.?
sudo cat /run/lab-dns/ris/ancora-lab                                         # l'ancora del risolutore: una copia del DS di lab.
sudo ip netns exec cli dig www.azienda.lab                                   # c'è il flag ad?
sudo sed -i 's/80\.P$/80.250/' /run/lab-dns/auth/azienda.zona.signed         # posta ha un indirizzo falso, con la firma vecchia
sudo kill -HUP $(sudo cat /run/lab-dns/auth/named.pid)
sudo ip netns exec cli dig @10.X.53.3 posta.azienda.lab +norecurse          # cosa risponde auth?
sudo ip netns exec cli dig posta.azienda.lab                                 # e il risolutore?
sudo ip netns exec cli dig posta.azienda.lab +cd                             # e senza controllo?
```

**Verifica.** A mano, con Claude.

**Dopo.** Perché il kit ha falsificato `posta` e non `www`? Pensa alla cache, e a cosa hai chiesto prima. Il server autoritativo si accorge della falsificazione? E chi se ne accorge? Perché la radice di internet ha un'ancora sola per tutto il mondo?

---

## Problema 1 — `p1.sh`: firmare la zona dell'azienda

**Situazione.** Il registro di `lab.` firma la sua zona, e il risolutore controlla. La zona di `azienda.lab.` deve diventare firmata anche lei: chiavi, firme e il DS consegnato al registro.

> [!info] Il contesto
> **Lo scenario.** Firmare un dominio vuol dire due lavori: firmare la zona sul proprio server e consegnare il DS al registro (o al fornitore del dominio), che lo pubblica nella zona di sopra. Con uno solo dei due il dominio non è protetto, o peggio, smette di funzionare.
> - **Validità delle firme**: ogni RRSIG ha un inizio e una fine. Una zona firmata va rifirmata prima che le firme scadano, e dopo ogni modifica.
>
> **Perché conta.** Il DS al registro è la parte che si dimentica: senza, la zona è firmata ma nessuno controlla; con un DS sbagliato, la zona sparisce.

**Compito.** `p1.sh` comincia con `bash dati/gerarchia.sh`, che costruisce la gerarchia del kit con `lab.` firmata e il risolutore che controlla, e lascia `auth` vuoto ma già collegato, con l'indirizzo `10.X.53.3`. Poi:

- in `auth`, la zona `azienda.lab.` del problema 2 della lezione 1, con gli stessi nomi della variante, firmata con DNSSEC e servita da named, autoritativo e senza ricorsione;
- il DS della zona consegnato al registro, con `bash dati/registro.sh FILE`, dove `FILE` contiene i record DS.

Il correttore lancia `p1.sh` e fa i controlli della zona del problema 2 della lezione 1. Poi controlla che `cli` riceva `www.azienda.lab` dal risolutore con il flag `ad`, che `lab.` pubblichi il DS di `azienda.lab.` e che `auth` risponda con le firme.

**Verifica.** `sudo ../../../verifica.sh 15 3 1`

<details><summary>Indizio 1</summary>

Comincia dalla zona senza firme, come nella lezione 1: funziona? Poi le chiavi: quante, di che tipo, e dove finiscono i file? Cosa ti dà `dnssec-signzone`, oltre alla zona firmata?

</details>

<details><summary>Indizio 2</summary>

named serve la zona firmata o quella senza firme? Chiedi a `auth` con `+dnssec`: ci sono gli RRSIG?

</details>

<details><summary>Indizio 3</summary>

La zona è firmata ma `ad` non c'è? Rifai il giro della catena: l'ancora, la DNSKEY di `lab.`, il DS di `azienda.lab.` in `lab.`, la DNSKEY di `azienda.lab.`. Dove si interrompe?

</details>

**Dopo.** Togli il DS dal registro (dagli un file vuoto): cosa risponde il risolutore, e con quali flag? Perché una zona firmata senza DS non è un errore, ma una zona con un DS sbagliato sì? Ogni quanto rifirmeresti questa zona, e come lo faresti senza dimenticartene?

---

## Problema 2 — Le firme che non tornano

**Situazione.** Accendi la rete del guasto con il comando di `dati/variante.txt`: la gerarchia del kit con `lab.` e `azienda.lab.` firmate, e il risolutore che controlla. Da ieri `cli` riceve SERVFAIL per i nomi di `azienda.lab.`. Sono cambiate **due** cose.

> [!info] Il contesto
> **Lo scenario.** Ogni anno qualche grande dominio sparisce per qualche ora per un problema di DNSSEC: firme scadute nel fine settimana, una chiave cambiata senza aggiornare il DS, una modifica fatta a mano nel file firmato.
>
> **Perché conta.** Il sintomo è sempre SERVFAIL. La causa si trova controllando la catena anello per anello, con `dig +dnssec` e `+cd`, e confrontando date, chiavi e impronte.

**Compito.**

1. Trova le due cose cambiate e scrivile in `risposte.txt` con la chiave `cause:`, separate da uno spazio. Scegli fra:
   - `scaduta`: le firme della zona `azienda.lab.` sono scadute;
   - `modificata`: un record della zona firmata è stato cambiato dopo la firma;
   - `ds`: il DS pubblicato in `lab.` non corrisponde alla chiave di `azienda.lab.`;
   - `ancora`: l'ancora del risolutore non corrisponde alla chiave di `lab.`.
2. Riparale sul posto, senza rifare la rete. I file dei server sono nelle cartelle `/run/lab-dns/NOME/`; il registro di `lab.` è `dati/registro.sh`.

Il correttore controlla le cause e che la rete sia ancora quella del kit. Poi controlla che `cli` riceva `www.azienda.lab` con il flag `ad`, il DS in `lab.` e le firme di `auth`.

**Verifica.** `sudo ../../../verifica.sh 15 3 2`

<details><summary>Indizio 1</summary>

Con `+cd` la risposta arriva? Allora il problema è nella catena. Controlla gli anelli dall'ancora in giù: quale è il primo che non torna?

</details>

<details><summary>Indizio 2</summary>

In un RRSIG ci sono due date: quali? E le impronte di un DS, come si confrontano con una DNSKEY?

</details>

**Dopo.** Quale dei quattro guasti avrebbe colpito anche tutti gli altri domini sotto `lab.`? Come si accorgono i grandi siti che le firme stanno per scadere, prima che scadano? Dopo la riparazione, il risolutore risponde subito bene o ricorda il SERVFAIL per un po'?

---

## Diario

Domande numerate, risposte e correzioni di questa lezione.


---

← [Lezione 2](l2-ricorsioneECache.md) · ↑ [Modulo 15](README.md) · → [Modulo 16](../16-tlsPki/README.md)
