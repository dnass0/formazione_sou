---
tags:
  - lezione
  - adminlinux
aliases:
  - AdminLinux 14 — Software
---
# AdminLinux 14 — Software

`rpm` conosce i pacchetti installati, uno per uno; `dnf` sa dove trovarne di nuovi nei repository e risolve le dipendenze. Un repository, alla fine, è solo una cartella di pacchetti con un indice. Guida: capitolo 14 e 5.3. Teoria già vista: [Capitolo 07](../../../docs/libro/07-gestione-pacchetti.md).

```sh
./prepara.sh 14 && cd palestra/l14
```

## La mappa

| # | Problema | Tipo | Stato |
|---|---|---|---|
| 0 | Previsioni — interrogare i pacchetti | Previsioni | — |
| 1 | `risposte.txt` — di chi è questo file? | Risposte | — |
| 2 | Due pacchetti dal nome nascosto | Sistema | — |
| 3 | Un repository fatto in casa | Sistema | — |

---

## Problema 0 — Previsioni

**Situazione.** Prima di installare qualcosa conviene sapere cosa c'è già e da dove viene.

> [!info] Il contesto
> **Lo scenario.** Un file di configurazione sconosciuto, un comando che manca, un aggiornamento da annullare: tutte domande per `rpm` e `dnf`.
> - **RPM** (*RPM Package Manager*, in origine *Red Hat Package Manager*): il formato dei pacchetti e il programma che li installa e li interroga, uno alla volta.
> - **DNF** (*Dandified YUM*, «YUM agghindato»): il successore di YUM (*Yellowdog Updater, Modified*). Scarica dai repository e risolve le dipendenze.
> - **Repository** (latino *repositorium*, «ripostiglio, deposito»): un deposito di pacchetti con un indice (i *metadati*) che `dnf` scarica.
>
> **Perché conta.** Installare con `rpm` un pacchetto con dipendenze ti lascia a inseguirle a mano una per una.

**Compito.** Per ogni riga scrivi **prima** cosa ti aspetti, poi lanciala.

```sh
rpm -q bash
rpm -q tree
rpm -qf /etc/passwd
rpm -qi bash | head -n 5
rpm -qc openssh-server
rpm -qa | wc -l
dnf repolist
dnf info tree
dnf history | head -n 5
dnf module list | head
```

**Verifica.** A mano, con Claude.

**Dopo.** Perché `rpm -q tree` e `dnf info tree` danno risposte diverse se `tree` non è installato? Cosa sono i moduli, e quanti ne vedi su Rocky 9?

---

## Problema 1 — `risposte.txt`

**Situazione.** Quattro domande sui pacchetti della VM, a cui si risponde solo interrogando `rpm` e `dnf`.

> [!info] Il contesto
> **Lo scenario.** «Chi ha messo qui questo file?» e «quale pacchetto mi dà questo comando?» sono le due domande più frequenti sul software.
> - **Provides** (inglese, «fornisce»): ciò che un pacchetto mette a disposizione, file e capacità. `dnf provides` cerca il pacchetto che fornisce qualcosa, anche fra quelli non installati.
>
> **Perché conta.** Installare il pacchetto sbagliato «perché ha un nome simile» riempie la macchina di software inutile.

**Compito.** Aggiungi a `risposte.txt` (nella cartella della lezione), solo il **nome** del pacchetto, senza versione:

| Chiave | Domanda |
|---|---|
| `pacchetto_di_ss` | Il pacchetto che ha installato il comando `ss` |
| `pacchetto_di_semanage` | Il pacchetto che fornisce il comando `semanage` (anche se non è installato) |
| `config_di_chrony` | Il percorso del file di configurazione principale del pacchetto `chrony` |
| `pacchetto_di_etc_passwd` | Il pacchetto a cui appartiene `/etc/passwd` |

**Verifica.** `../../verifica.sh 14 1`

> [!question]- Indizio 1
> Per un file che c'è, `rpm` ha un'opzione di interrogazione per file. Ti serve il percorso completo del comando: `which` o `type -P`.

> [!question]- Indizio 2
> Per un comando che non c'è, `dnf provides` accetta anche modelli come `*/semanage`. Come togli la versione dal nome che stampa? `rpm -q --qf '%{NAME}\n'` sui pacchetti installati.

**Dopo.** Che differenza c'è fra `rpm -ql` e `rpm -qc`? `dnf provides` da cosa ricava la risposta, se il pacchetto non è installato?

---

## Problema 2 — Due pacchetti dal nome nascosto

**Situazione.** Nel problema 3 ti servirà il comando `createrepo`, e un collega ti chiede il dizionario inglese in `/usr/share/dict/words` per uno script. Nessuno dei due pacchetti si chiama come la cosa che cerchi.

> [!info] Il contesto
> **Lo scenario.** Il comando o il file che conosci non sempre ha il nome del pacchetto che lo contiene.
> - **Plugin** (inglese, «da inserire»): un'estensione che aggiunge comandi a un programma. Anche `dnf config-manager` e `dnf download` arrivano da un pacchetto di plugin, `dnf-plugins-core` (guida 14.6), che su Rocky 9 è già installato.
>
> **Perché conta.** All'esame non puoi cercare su internet il nome di un pacchetto: lo chiedi a `dnf`.

**Compito.** Con `sudo`, installa il pacchetto che fornisce il comando `createrepo` e quello che contiene il file `/usr/share/dict/words`.

**Verifica.** `../../verifica.sh 14 2`

> [!question]- Indizio 1
> Nel problema 1 hai chiesto a `dnf` chi fornisce un comando che non c'è. Vale anche per un percorso di file completo?

**Dopo.** Come ritrovi questa installazione in `dnf history`, e come la annulleresti?

---

## Problema 3 — Un repository fatto in casa

**Situazione.** Una macchina senza internet deve poter installare dei pacchetti. Li porti tu su disco e prepari un repository locale.

> [!info] Il contesto
> **Lo scenario.** All'EX200 è quasi certo che ti chiedano di configurare un repository da un indirizzo dato. In produzione, i server isolati usano repository interni.
> - **`createrepo`** (pacchetto `createrepo_c`, installato nel problema 2): costruisce i metadati (la cartella `repodata/`) di una cartella di pacchetti. Non è nella guida.
> - **File `.repo`**: in `/etc/yum.repos.d/`, descrive un repository: un identificativo fra parentesi quadre, un nome, un indirizzo (`baseurl`), se è attivo, se controllare le firme.
> - **GPG**: il sistema di firme con cui si verifica che un pacchetto venga davvero da chi dice. Per un repository di prova fatto da te si può disattivare il controllo; in produzione no.
>
> **Perché conta.** Un `baseurl` sbagliato di un carattere rompe tutti i comandi `dnf`, anche quelli che non usano quel repository.

**Compito.** Con `sudo`:

- la cartella `/srv/adminlab/repo` contiene almeno un pacchetto `.rpm` (per esempio `tree`, scaricato senza installarlo) e i metadati di repository;
- il repository `lab-locale` è configurato in un file di `/etc/yum.repos.d/`, con `baseurl` `file:///srv/adminlab/repo`, abilitato, con `gpgcheck=0`;
- `dnf` lo vede e ne elenca i pacchetti.

**Verifica.** `sudo ../../verifica.sh 14 3`

> [!question]- Indizio 1
> Il pacchetto di plugin di `dnf` ha un comando che scarica un pacchetto senza installarlo. Quale opzione sceglie la cartella di destinazione?

> [!question]- Indizio 2
> Cosa crea `createrepo` nella cartella? Guarda prima e dopo con `ls`.

> [!question]- Indizio 3
> Per il file `.repo` puoi scriverlo con `vi` o usare `dnf config-manager --add-repo`. Nel secondo caso, quale identificativo dà al repository, e cosa devi aggiungere a mano?

**Dopo.** Prova `dnf --disablerepo='*' --enablerepo=lab-locale list available`: cosa vedi? Perché `tree` risulta già installato e non «disponibile»?

---

## Diario

Domande numerate, risposte e correzioni di questa lezione.

## Sintesi

Da scrivere a lezione finita, con le tue parole.

---

← [Lezione 13](13-rete.md) · ↑ [Il percorso](00-percorso.md) · → [Lezione 15](15-prova-finale.md)
