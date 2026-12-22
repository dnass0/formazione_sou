---
tags:
  - lezione
  - reti
aliases:
  - Reti 08.1 — SSH
---
# Reti 08.1 — SSH

Da qui si lavora su **due macchine vere**: `reti` (il client) e `reti-b` (il server). SSH lo conosci già come utente ([Capitolo 26](../../../../docs/libro/26-ssh.md)); qui lo guardi da amministratore del server: porte, chiavi, chi può entrare e come, e la copia di una cartella che conserva tutto.

```sh
# sul Mac, una volta:   vagrant up reti-b
# su tutte e due le VM:
cd ~/formazione_sou/studio/lab/reti
sudo ./prepara.sh 08 1 && cd palestra/m08/l1
```

> [!info] Le ipotesi di tutta la lezione
> - `reti` ha l'indirizzo `192.168.56.10`, `reti-b` il `192.168.56.11`, sulla rete solo-host di VirtualBox; ci entri con `vagrant ssh reti` e `vagrant ssh reti-b`, che passano dalla scheda NAT: **non toccarla**.
> - Sulle due VM girano SELinux (in modo *enforcing*) e firewalld, come su un RHEL vero e all'EX200.
> - I problemi sono «Sistema»: cambi le macchine con `sudo`, il correttore guarda lo stato, anche dopo un riavvio. **Lancialo su tutte e due**: ognuna controlla la sua parte (`sudo ../../../verifica.sh 08 1 1`).
> - Prima di cominciare, una fotografia delle due VM: sul Mac, `vagrant snapshot save reti prima-di-08` e lo stesso per `reti-b`.

## La mappa

| # | Problema | Tipo | Stato |
|---|---|---|---|
| 0 | Previsioni — il server SSH visto da dentro | Previsioni | — |
| 1 | Una porta in più, solo con la chiave | Sistema | — |
| 2 | Una copia che conserva tutto | Sistema | — |

---

## Problema 0 — Previsioni

**Situazione.** Prima di cambiare `sshd`, guardi cosa fa adesso.

> [!info] Il contesto
> **Lo scenario.** Spostare SSH su un'altra porta, togliere le password, dare accesso a un fornitore solo con la sua chiave: lavori di ogni settimana su un server, e compiti tipici dell'EX200.
> - **`sshd`** (*SSH daemon*): il servizio che accetta le connessioni SSH. La sua configurazione è `/etc/ssh/sshd_config`, più i file di `/etc/ssh/sshd_config.d/`.
> - **SELinux** (*Security-Enhanced Linux*, «Linux con sicurezza rafforzata»): un controllo in più sopra i permessi, che dà a ogni processo, file e porta un'**etichetta** e permette solo le combinazioni previste. A `sshd` sono permesse solo le porte con l'etichetta `ssh_port_t`.
> - **`semanage`** (*SELinux manage*, «gestisci SELinux»): il comando che vede e cambia queste etichette, per esempio quelle delle porte (`semanage port`). Pacchetto `policycoreutils-python-utils`.
>
> **Perché conta.** Cambiare la porta solo in `sshd_config` fa fallire l'avvio di `sshd` (SELinux) o lo rende irraggiungibile (firewalld): e se era l'unico modo per entrare, sei fuori.

**Compito.** Su `reti-b`, per ogni riga scrivi **prima** cosa ti aspetti, poi lanciala.

```sh
sudo ss -tlnp | grep sshd
sudo sshd -T | grep -E '^(port|passwordauthentication|pubkeyauthentication|permitrootlogin) '
sudo ls /etc/ssh/sshd_config.d/
sudo semanage port -l | grep ssh
sudo firewall-cmd --get-active-zones
sudo firewall-cmd --list-all
getenforce
```

**Verifica.** A mano, con Claude.

**Dopo.** Cosa fa `sshd -T`, e perché è meglio che leggere il file? In che ordine legge `sshd` il file principale e quelli della cartella, e quale valore vince se lo stesso parametro compare due volte?

---

## Problema 1 — Una porta in più, solo con la chiave

**Situazione.** Un fornitore, con l'utente `ospite`, deve entrare su `reti-b` da `reti`, sulla porta 2222 (la 22 resta per voi), e solo con la sua chiave: niente password.

> [!info] Il contesto
> **Lo scenario.** Un fornitore esterno deve entrare su un server per fare manutenzione. Gli si dà un utente suo, una porta sua (così si può chiudere senza toccare quella dei colleghi) e niente password: solo la chiave, che non si indovina.
> - **Autenticazione con chiave**: il server conserva la chiave pubblica in `~/.ssh/authorized_keys`; il client dimostra di avere la privata. Lo hai fatto nello Step 6 ([Capitolo 26](../../../../docs/libro/26-ssh.md)).
> - **Blocco `Match`** (inglese, «corrispondenza»): una sezione di `sshd_config` che vale solo per gli utenti, i gruppi o gli indirizzi che corrispondono. Pagina `sshd_config(5)`.
> - **`StrictModes`** («modalità severe»): un'impostazione di `sshd`, accesa di default, che rifiuta le chiavi se la cartella `~/.ssh` o i suoi file sono scrivibili da altri.
>
> **Perché conta.** Una porta aperta in un solo dei tre posti che la controllano (`sshd`, SELinux, firewalld) non funziona, e ognuno sbaglia in modo diverso. Una chiave rifiutata per `StrictModes` lascia il messaggio solo nel journal del server.

**Compito.**

- Su `reti-b`: l'utente `ospite`; `sshd` ascolta sulle porte 22 **e** 2222, adesso e dopo un riavvio; SELinux e firewalld (in modo permanente) permettono la 2222; per `ospite` l'autenticazione con password è spenta, per gli altri resta com'è.
- Su `reti`: l'utente del lab (`rocky`) ha una coppia di chiavi e la sua pubblica è fra quelle autorizzate di `ospite`.

Il correttore, su `reti-b`, legge la configurazione effettiva, le porte, SELinux, firewalld e i permessi di `~ospite/.ssh`; su `reti` prova l'accesso con la chiave sulla 2222 e controlla che senza chiave il server non offra la password.

**Verifica.** `sudo ../../../verifica.sh 08 1 1`, su tutte e due le macchine.

<details><summary>Indizio 1</summary>

Tre posti diversi devono sapere della porta 2222. Quali? Per SELinux: `man semanage-port`. Per firewalld: hai già aperto un servizio nello Step 5; come si apre una porta, in modo che resti?

</details>

<details><summary>Indizio 2</summary>

Per spegnere la password solo per un utente: `man sshd_config`, cerca `Match`. Dove conviene scriverlo, perché un aggiornamento del pacchetto non te lo cancelli? Prima di riavviare `sshd`, come controlli che la configurazione sia valida?

</details>

**Dopo.** Cosa succede se riavvii `sshd` con un errore nel file mentre sei collegato con SSH? Cosa dice il journal di `sshd` (`journalctl -u sshd`) quando una chiave viene rifiutata per i permessi?

---

## Problema 2 — Una copia che conserva tutto

**Situazione.** Su `reti` c'è la cartella `/srv/da-copiare` (preparata dal kit): file con permessi diversi, uno nascosto, un collegamento simbolico, date vecchie. Va copiata su `reti-b` in `/srv/copia` (di `ospite`), con la connessione del problema 1, conservando permessi, date e collegamenti.

> [!info] Il contesto
> **Lo scenario.** Spostare il sito su un server nuovo, fare la copia notturna di una cartella, allineare due macchine: `rsync` su SSH è lo strumento di ogni giorno.
> - **`scp`** (*secure copy*): copia file su SSH. **`rsync`** (*remote sync*): sincronizza, copiando solo le differenze, su SSH. Pagine `scp(1)` e `rsync(1)`.
> - **Metadati**: le informazioni su un file che non sono il suo contenuto: permessi, proprietario, date, tipo (lo hai visto con l'inode nel [Capitolo 04](../../../../docs/libro/04-file-system-inode-link.md)).
>
> **Perché conta.** Una copia che perde le date fa sembrare tutto nuovo ai backup; una che segue i collegamenti invece di copiarli duplica dati o esce dalla cartella.

**Compito.** La cartella `/srv/copia` la crei tu su `reti-b`, e appartiene a `ospite`. Alla fine deve contenere esattamente ciò che c'è in `/srv/da-copiare` di `reti`: stessi nomi, tipi, permessi, date di modifica, dimensioni e destinazioni dei collegamenti. Il proprietario non conta. Il correttore confronta da `reti`, passando da SSH come `ospite`.

**Verifica.** `sudo ../../../verifica.sh 08 1 2`, su `reti`.

<details><summary>Indizio 1</summary>

Prova prima con `scp` e confronta con `ls -la --time-style=full-iso` dalle due parti: cosa si è perso? Poi `man rsync`: quale scelta conserva «quasi tutto», e cosa contiene? Come gli dici di usare la porta 2222?

</details>

<details><summary>Indizio 2</summary>

`rsync` tratta in modo diverso `sorgente` e `sorgente/`: cosa cambia nella cartella di arrivo?

</details>

**Dopo.** Rilancia la stessa copia: quanti byte passano la seconda volta, e perché? Cosa servirebbe per togliere da `/srv/copia` un file cancellato dalla sorgente?

---

## Diario

Domande numerate, risposte e correzioni di questa lezione.


---

↑ [Modulo 08](README.md) · → [Lezione 2](l2-nfsAutofs.md)
