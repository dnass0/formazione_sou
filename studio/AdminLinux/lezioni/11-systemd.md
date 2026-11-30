---
tags:
  - lezione
  - adminlinux
aliases:
  - AdminLinux 11 — Avvio, systemd e journal
---
# AdminLinux 11 — Avvio, systemd e journal

Dall'accensione al prompt: il firmware trova il disco, il bootloader GRUB2 carica il kernel, il kernel avvia il primo processo, systemd, che accende tutto il resto e raccoglie i messaggi di tutti nel journal. Guida: capitolo 11.

Lezione **Sistema**: crei un servizio vero.

```sh
./prepara.sh 11 && cd palestra/l11
```

## La mappa

| # | Problema | Tipo | Stato |
|---|---|---|---|
| 0 | Previsioni — chi accende cosa | Previsioni | — |
| 1 | Il tuo primo servizio | Sistema | — |
| 2 | `p2.sh` — solo gli allarmi gravi | Riga (con sudo) | — |
| 3 | Dopo il riavvio | Sulla VM | — |

---

## Problema 0 — Previsioni

**Situazione.** Prima di scrivere un servizio conviene leggere come sono fatti quelli che ci sono.

> [!info] Il contesto
> **Lo scenario.** Un servizio non parte dopo un riavvio: si guarda se è abilitato, se è attivo, cosa dice il journal.
> - **systemd** (*system daemon*): il processo con PID 1, che avvia e sorveglia tutti gli altri. **Daemon** (greco *daímōn*, «spirito, divinità minore»): nei primi sistemi del MIT un processo che lavora in disparte, senza terminale, come il demone di Maxwell.
> - **Unit** (inglese, «unità»): ciò che systemd gestisce, descritto in un file: `.service`, `.target`, `.mount`...
> - **Target** (inglese, «bersaglio»): un gruppo di unit che rappresenta uno stato del sistema, come `multi-user.target` (tutti i servizi, senza grafica). Sostituisce i vecchi *runlevel*.
> - **Abilitato / attivo** (*enabled / active*): parte all'avvio / sta girando adesso. Sono indipendenti.
>
> **Perché conta.** Un servizio avviato ma non abilitato funziona fino al primo riavvio, poi sparisce. Succede spesso all'esame.

**Compito.** Per ogni riga scrivi **prima** cosa ti aspetti, poi lanciala.

```sh
ps -p 1 -o pid,comm
systemctl get-default
systemctl is-active sshd; systemctl is-enabled sshd
systemctl status sshd
systemctl cat sshd
systemctl list-units --type=service --state=running | head
journalctl -u sshd -n 5 --no-pager
journalctl -b -p err --no-pager | tail -n 5
systemd-analyze
```

**Verifica.** A mano, con Claude.

**Dopo.** Cosa vuol dire ogni riga di `systemctl status`? Dove sta il file dell'unit di `sshd`, e perché i file tuoi vanno in `/etc/systemd/system` e non lì?

---

## Problema 1 — Il tuo primo servizio

**Situazione.** `dati/lab-orologio.sh` è un piccolo programma che scrive l'ora ogni dieci secondi. Deve diventare un servizio: partire all'avvio, ripartire da solo se muore, scrivere nel journal.

> [!info] Il contesto
> **Lo scenario.** Ogni applicazione interna (un'API, un agente di monitoraggio, uno script che sorveglia qualcosa) prima o poi diventa un servizio di systemd.
> - **File di unit**: un file di testo a sezioni, `[Unit]`, `[Service]`, `[Install]`. La guida ne mostra uno in 11.3.2.
> - **`/usr/local/bin`**: la cartella dei programmi installati a mano dall'amministratore, fuori dai pacchetti.
> - **`daemon-reload`**: fa rileggere a systemd i file delle unit dopo una modifica.
>
> **Perché conta.** Un servizio che non si riavvia da solo resta spento dalla prima volta che si blocca, magari di notte.

**Compito.** Con `sudo`:

- il programma sta in `/usr/local/bin/lab-orologio.sh`, di proprietà di root, eseguibile;
- l'unit `lab-orologio.service` lo lancia, parte con `multi-user.target`, si riavvia da sola se il programma muore per un errore o un segnale;
- il servizio è attivo adesso e abilitato all'avvio.

**Verifica.** `sudo ../../verifica.sh 11 1` (alla fine uccide il processo con SIGKILL e controlla che riparta).

> [!question]- Indizio 1
> Nella lezione 02 hai incontrato un comando che copia e imposta i permessi insieme. E `systemctl cat sshd` ti dà un modello da cui partire.

> [!question]- Indizio 2
> `man systemd.service`: quale direttiva dice cosa eseguire, e quale decide quando riavviare? `man systemd.unit`, sezione `[Install]`: quale direttiva collega l'unit a un target?

> [!question]- Indizio 3
> Il servizio non parte e `status` dice «Permission denied», anche se il file è eseguibile? Se lo hai spostato con `mv` dalla tua home, guarda `ls -Z`: SELinux ricorda da dove viene il file. `restorecon` lo rimette a posto.

**Dopo.** Che differenza c'è fra `systemctl enable` e `systemctl enable --now`? Cosa crea davvero `enable` sul disco? Perché `Restart=on-failure` non riavvia il servizio se lo fermi tu con `systemctl stop`?

---

## Problema 2 — `p2.sh`

**Situazione.** `prepara.sh` ha scritto nel journal alcuni messaggi di un programma chiamato `lab-allarme`, di gravità diverse, e uno di un altro programma. Ti interessano solo gli allarmi gravi di `lab-allarme`.

> [!info] Il contesto
> **Lo scenario.** Dopo un guasto si cerca nel journal: un solo programma, solo gli errori, senza il rumore.
> - **journal** (francese *journal*, «giornale», dal latino *diurnalis*, «giornaliero»): il registro binario dei messaggi raccolti da `systemd-journald`. Si legge con `journalctl`.
> - **Priorità** (*priority*): la gravità di un messaggio, da 0 (`emerg`) a 7 (`debug`). Chiedere `err` vuol dire «err e tutto ciò che è più grave».
> - **Identificativo** (*syslog identifier*): il nome con cui un programma firma i suoi messaggi.
>
> **Perché conta.** Un errore vero annegato fra mille messaggi informativi è un errore che nessuno vede.

**Compito.** `p2.sh`, una sola riga, stampa i messaggi di `lab-allarme` con priorità `err` o più grave, **solo il testo** del messaggio (senza data, macchina e nome), uno per riga. Per quest'ultima preparazione l'uscita contiene, fra le altre:

```text
[NNNN] backup fallito
[NNNN] disco al 97%
```

dove `NNNN` è il numero scritto in `dati/id`. Se hai preparato la lezione più volte, compaiono anche i messaggi delle volte prima: va bene.

**Verifica.** `sudo ../../verifica.sh 11 2`

> [!question]- Indizio 1
> `man journalctl`: quale opzione sceglie un identificativo, e quale una priorità?

> [!question]- Indizio 2
> L'opzione `-o` sceglie il formato dell'uscita. Fra i formati elencati in `man journalctl`, quale stampa solo il messaggio?

**Dopo.** Come vedresti gli stessi messaggi solo dall'ultimo avvio? E solo dell'ultima ora? Il journal di Rocky sopravvive a un riavvio? Guarda se esiste `/var/log/journal`.

---

## Problema 3 — Dopo il riavvio

**Situazione.** Un servizio si dice abilitato solo quando lo hai visto ripartire da solo.

> [!info] Il contesto
> **Lo scenario.** All'esame, alla fine, la macchina viene riavviata e i controlli si fanno dopo. Ciò che non sopravvive al riavvio non conta.
> - **GRUB2** (*GRand Unified Bootloader*, versione 2): il programma che il firmware avvia e che carica il kernel. La guida (11.2) mostra come proteggerne il menu con una password.
>
> **Perché conta.** Un mount o un servizio sbagliati si scoprono solo al riavvio, quando è tardi per sistemarli con calma.

**Compito.** Riavvia la VM (`sudo systemctl reboot`), rientra e controlla:

```sh
systemctl is-active lab-orologio
journalctl -b -u lab-orologio -n 3 --no-pager
systemd-analyze blame | head
findmnt /srv/dati /mnt/archivio
```

**Verifica.** A mano, con Claude: prevedi ogni uscita prima di lanciarla.

**Dopo.** Cosa vuol dire `-b`? Quale servizio ha impiegato di più all'avvio? Se un mount di `fstab` non riesce, in quale target si ferma il sistema?

---

## Diario

Domande numerate, risposte e correzioni di questa lezione.

## Sintesi

Da scrivere a lezione finita, con le tue parole.

---

← [Lezione 10](10-backup.md) · ↑ [Il percorso](00-percorso.md) · → [Lezione 12](12-cron.md)
