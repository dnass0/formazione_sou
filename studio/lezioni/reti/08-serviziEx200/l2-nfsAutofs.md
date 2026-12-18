---
tags:
  - lezione
  - reti
aliases:
  - Reti 08.2 — NFS e autofs
---
# Reti 08.2 — NFS e autofs

Una cartella su un'altra macchina, usata come se fosse locale: è **NFS**. Qui la condividi da `reti-b`, la monti su `reti` in modo che ci sia anche dopo un riavvio, poi fai montare le cartelle degli utenti solo quando qualcuno ci entra, con **autofs**. Sono due obiettivi dell'EX200.

```sh
# su tutte e due le VM:
cd ~/formazione_sou/studio/lab/reti
sudo ./prepara.sh 08 2 && cd palestra/m08/l2
```

> [!info] Le ipotesi di tutta la lezione
> - Hai fatto la lezione 1; le ipotesi sulle due macchine sono le stesse.
> - Su `reti-b` il kit ha creato `/srv/condivisa` e `/srv/ospiti/anna`, `/srv/ospiti/bruno`.
> - I pacchetti `nfs-utils` e `autofs` sono installati dal provisioning; i servizi no: li accendi tu.

## La mappa

| # | Problema | Tipo | Stato |
|---|---|---|---|
| 1 | Una cartella condivisa, montata all'avvio | Sistema | — |
| 2 | Le cartelle degli utenti, montate quando servono | Sistema | — |

---

## Problema 1 — Una cartella condivisa, montata all'avvio

**Situazione.** `reti-b` condivide `/srv/condivisa` con tutta la rete del lab; `reti` la usa in `/mnt/condivisa`, anche dopo ogni riavvio.

> [!info] Il contesto
> **Lo scenario.** Cartelle di progetto, dati di applicazioni, archivi: in molte aziende stanno su un server NFS. Anche Kubernetes monta volumi NFS.
> - **NFS** (*Network File System*, la versione 4 è la RFC 7530): il server **esporta** cartelle, i client le **montano**. NFSv4 usa una sola porta, la TCP 2049.
> - **`/etc/exports`**: le righe `cartella client(opzioni)` del server; `exportfs` le applica. Pagina `exports(5)`.
> - **`root_squash`** («schiacciare root»): il root del client diventa un utente qualunque (`nobody`) sul server. È il comportamento predefinito.
> - **`_netdev`**: un'opzione di `fstab` che dice «questo file system ha bisogno della rete»: il sistema lo monta dopo averla accesa.
>
> **Perché conta.** Un montaggio NFS in `fstab` senza le opzioni giuste blocca l'avvio quando il server non risponde: la macchina non riparte.

**Compito.**

- Su `reti-b`: `/srv/condivisa` esportata alla rete `192.168.56.0/24` in lettura e scrittura, scritta in un file di esportazione; il server NFS attivo e abilitato; firewalld permette NFS in modo permanente.
- Su `reti`: `reti-b:/srv/condivisa` montata su `/mnt/condivisa` con NFS 4, adesso e da `fstab`, con l'opzione che aspetta la rete.

Il correttore controlla esportazione, servizi e firewall su `reti-b`; montaggio, `fstab` e `root_squash` su `reti`.

**Verifica.** `sudo ../../../verifica.sh 08 2 1`, su tutte e due. Poi riavvia `reti` (`sudo systemctl reboot`) e rilancialo.

<details><summary>Indizio 1</summary>

Sul server: `man exports` per la riga, `man exportfs` per applicarla senza riavviare. Quale servizio di systemd è il server NFS? Da `reti`, quale comando mostra cosa esporta un server (`showmount` funziona solo se passa anche il vecchio protocollo: perché?).

</details>

<details><summary>Indizio 2</summary>

Prima di scrivere `fstab`, monta a mano e controlla con `findmnt`. Poi scrivi la riga e prova con `mount -a`, che legge `fstab` come al riavvio: se dà errore, al riavvio darebbe lo stesso errore.

</details>

**Dopo.** Chi possiede su `reti-b` un file creato da root su `reti`? E uno creato da `vagrant`? Perché i due utenti devono avere lo stesso UID sulle due macchine perché i permessi tornino?

---

## Problema 2 — Le cartelle degli utenti, montate quando servono

**Situazione.** Ogni utente ha la sua cartella su `reti-b` in `/srv/ospiti/NOME`. Su `reti` deve comparire in `/rete/ospiti/NOME` appena qualcuno ci entra, e smontarsi da sola quando nessuno la usa. Gli utenti cambiano: la configurazione non deve elencarli uno per uno.

> [!info] Il contesto
> **Lo scenario.** Le home degli utenti su un server centrale, montate solo sulla macchina dove l'utente entra: è l'esempio classico dell'EX200.
> - **autofs**: un servizio che sorveglia alcune cartelle e monta il file system giusto nel momento in cui qualcuno ci accede. Pagine `auto.master(5)` e `autofs(5)`.
> - **Mappa principale** (`/etc/auto.master` e i file `.autofs` in `/etc/auto.master.d/`): dice quale cartella sorvegliare e con quale mappa. **Mappa indiretta**: le chiavi sono i nomi delle sottocartelle.
> - **Carattere jolly** `*` e **`&`**: in una mappa indiretta, «qualsiasi nome» e «il nome che è stato chiesto».
>
> **Perché conta.** Cento righe di `fstab`, una per utente, vanno cambiate a ogni assunzione; e montano tutto all'avvio, anche ciò che nessuno usa.

**Compito.**

- Su `reti-b`: `/srv/ospiti` esportata alla rete `192.168.56.0/24`.
- Su `reti`: autofs attivo e abilitato; `/rete/ospiti/NOME` monta `reti-b:/srv/ospiti/NOME` per qualsiasi `NOME`, con una sola riga nella mappa.

**Verifica.** `sudo ../../../verifica.sh 08 2 2`, su tutte e due.

<details><summary>Indizio 1</summary>

`man 5 auto.master`: come si scrive una riga che lega una cartella a un file di mappa? `man 5 autofs`: com'è fatta una riga di mappa, e dove vanno le opzioni di montaggio? Cerca gli esempi con `*` e `&`.

</details>

**Dopo.** Cosa vedi con `ls /rete/ospiti` prima di entrare in una cartella? E con `findmnt` prima e dopo? Che differenza c'è fra una mappa indiretta e una diretta (`/-`)? La userai nella prova di tappa.

---

## Diario

Domande numerate, risposte e correzioni di questa lezione.


---

← [Lezione 1](l1-ssh.md) · ↑ [Modulo 08](README.md) · → [Lezione 3](l3-chronyZone.md)
