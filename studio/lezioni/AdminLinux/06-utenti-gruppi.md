---
tags:
  - lezione
  - adminlinux
aliases:
  - AdminLinux 06 — Utenti e gruppi
---
# AdminLinux 06 — Utenti e gruppi

Un utente, per il kernel, è un numero: l'UID. Nomi, home, shell e password stanno in quattro file di testo che i comandi `user*` e `group*` modificano al posto tuo. Guida: capitolo 7. Teoria già vista: [Capitolo 08](../../../docs/libro/08-utenti-gruppi-password.md).

Questa è una lezione **Sistema**: cambi davvero la VM. Gli utenti creati qui servono alle lezioni 07, 12 e 15: non cancellarli alla fine.

```sh
./prepara.sh 06 && cd palestra/l06
```

## La mappa

| # | Problema | Tipo | Stato |
|---|---|---|---|
| 0 | Previsioni — leggere i quattro file | Previsioni | — |
| 1 | L'ufficio contabilità | Sistema | — |
| 2 | La revisora a tempo | Sistema | — |
| 3 | `su` e `newgrp` | Sulla VM | — |

---

## Problema 0 — Previsioni

**Situazione.** Prima di creare utenti conviene saper leggere i file in cui finiscono.

> [!info] Il contesto
> **Lo scenario.** Ogni comando di gestione utenti scrive in `/etc/passwd`, `/etc/shadow`, `/etc/group` e `/etc/gshadow`, e prende i valori predefiniti da `/etc/login.defs` e `/etc/default/useradd`.
> - **UID / GID** (*User / Group IDentifier*): il numero dell'utente e del gruppo. Il kernel conosce solo i numeri.
> - **GECOS** (*General Electric Comprehensive Operating System*): il quinto campo di `/etc/passwd`, quello del nome completo. Si chiama così perché nei primi Unix dei Bell Labs serviva a contenere i dati per mandare lavori al sistema GECOS della General Electric.
> - **Gruppo primario e secondari**: il primario (in `/etc/passwd`) è quello dei file che crei; i secondari (in `/etc/group`) aggiungono permessi.
>
> **Perché conta.** Un campo letto male fa pensare che un utente abbia accesso a qualcosa che non ha, o viceversa.

**Compito.** Per ogni riga scrivi **prima** cosa ti aspetti, poi lanciala.

```sh
getent passwd root
id
id -Gn
getent group wheel
sudo getent shadow "$USER" | cut -d: -f1-5
grep -E '^(PASS_MAX_DAYS|UID_MIN|CREATE_HOME)' /etc/login.defs
useradd -D
ls -a /etc/skel
```

**Verifica.** A mano, con Claude.

**Dopo.** Perché le password non stanno più in `/etc/passwd`? Cosa significa una `x` nel secondo campo di `/etc/passwd`?

---

## Problema 1 — L'ufficio contabilità

**Situazione.** Arriva un nuovo ufficio: contabilità, con una revisione interna. Servono gruppi, utenti e un file di benvenuto in ogni home nuova. In più l'azienda decide che da oggi le password nuove valgono al massimo 90 giorni.

> [!info] Il contesto
> **Lo scenario.** È il primo giorno di due colleghi. Uno lavorerà alla macchina; l'altro è un account tecnico di un programma, che non deve poter entrare con una shell.
> - **`/etc/skel`** (da *skeleton*, «scheletro»): il modello di home. `useradd` lo copia in ogni home nuova.
> - **`/sbin/nologin`**: una «shell» che rifiuta l'accesso con un messaggio. L'account esiste, ma nessuno può entrarci col terminale.
> - **`/etc/login.defs`** (*login definitions*): i valori predefiniti per gli account nuovi.
>
> **Perché conta.** Le regole predefinite valgono per gli account creati **dopo** averle cambiate. L'ordine dei passi decide il risultato.

**Compito.** Sulla VM, con `sudo`:

| Cosa | Valori |
|---|---|
| gruppo `contabili` | GID 3000 |
| gruppo `revisori` | GID libero |
| `/etc/skel/LEGGIMI` | un file qualsiasi, che ogni utente nuovo deve ritrovarsi nella home |
| `/etc/login.defs` | le password nuove valgono al massimo 90 giorni |
| utente `elena` | UID 3001, gruppo primario `contabili`, secondario `revisori`, commento `Elena Neri`, shell `/bin/bash`, home creata, una password a tua scelta |
| utente `fabio` | gruppo secondario `contabili`, shell `/sbin/nologin`, password valida al massimo 90 giorni |

**Verifica.** `sudo ../../verifica.sh 06 1`

> [!question]- Indizio 1
> Elenca prima i passi in ordine. Quali vanno fatti prima di creare gli utenti, perché `useradd` li legga?

> [!question]- Indizio 2
> `man useradd`: quali opzioni danno UID, gruppo primario, gruppi secondari, commento e shell? Quale fra `-g` e `-G` è il primario?

> [!question]- Indizio 3
> Se `elena` esiste già e devi correggerla, il comando non è `useradd`. Quale, e cosa succede ai gruppi secondari con `-G` senza `-a`?

**Dopo.** Cosa ha messo `useradd` in `/etc/shadow` per `fabio` prima che gli dessi una password? Perché `fabio` non ha la password di 90 giorni se lo crei prima di cambiare `login.defs`, e come lo ripari?

---

## Problema 2 — La revisora a tempo

**Situazione.** Arriva `giada`, revisora esterna con contratto fino a fine giugno 2027. Le regole sulla sua password sono più severe, e il gruppo `revisori` lo gestirà `elena`, non tu.

> [!info] Il contesto
> **Lo scenario.** Consulenti e contratti a termine hanno account che devono scadere da soli: nessuno si ricorda di chiuderli a mano.
> - **`chage`** (*change age*): cambia l'«età» della password, cioè le regole di scadenza in `/etc/shadow`.
> - **Scadenza della password** e **scadenza dell'account** sono due cose diverse: la prima obbliga a cambiarla, la seconda blocca l'account.
> - **Amministratore di gruppo**: un utente che può aggiungere e togliere membri di quel gruppo con `gpasswd`, senza essere root.
>
> **Perché conta.** Un account di un consulente che non scade resta aperto per anni dopo la fine del contratto.

**Compito.** Sulla VM, con `sudo`:

| Cosa | Valori |
|---|---|
| utente `giada` | una password a tua scelta, che **deve cambiare al primo accesso** |
| | password valida al massimo 60 giorni, preavviso 10 giorni |
| | account che scade il 2027-06-30 |
| gruppo `revisori` | `elena` ne è amministratrice; `giada` ne è membro |

**Verifica.** `sudo ../../verifica.sh 06 2`

> [!question]- Indizio 1
> `chage -l giada` mostra tutto in chiaro. Prova a cambiare un valore alla volta e guarda quale riga si muove.

> [!question]- Indizio 2
> «Deve cambiarla al primo accesso» corrisponde a un valore preciso di un campo di `/etc/shadow`. Quale campo, e cosa gli succede se imposti la password **dopo**?

> [!question]- Indizio 3
> `man gpasswd`: quale opzione nomina gli amministratori? E come può poi `elena`, da sola, aggiungere `giada`?

**Dopo.** Il campo 8 di `/etc/shadow` di `giada` contiene un numero: come lo trasformi in data con quello che hai visto nella lezione 01?

---

## Problema 3 — `su` e `newgrp`

**Situazione.** Diventare un altro utente si può fare in due modi, e il risultato non è lo stesso.

> [!info] Il contesto
> **Lo scenario.** Per provare i permessi di un collega diventi lui per un momento, senza conoscere la sua password, perché sei root.
> - **`su`** (*substitute user*, spesso letto *switch user*): avvia una shell con un'altra identità. Con `-` la shell è di login: ambiente e cartella sono quelli del nuovo utente.
> - **`newgrp`** (*new group*): avvia una shell con un altro gruppo primario, fra quelli dell'utente.
>
> **Perché conta.** Provare un permesso con l'ambiente sbagliato (PATH, umask, cartella) dà un risultato che l'utente vero non vedrà.

**Compito.** Da root (`sudo -i`), prevedi e poi lancia:

```sh
cd /tmp
su elena -c 'pwd; echo $HOME; id -gn'
su - elena -c 'pwd; echo $HOME; id -gn'
su - elena
touch prova-a; newgrp revisori
touch prova-b; ls -l prova-a prova-b
exit; exit
```

**Verifica.** A mano, con Claude.

**Dopo.** Perché `newgrp` funziona per `revisori` ma non per `wheel`? Quante shell hai dovuto chiudere alla fine, e perché?

---

## Diario

Domande numerate, risposte e correzioni di questa lezione.

## Sintesi

Da scrivere a lezione finita, con le tue parole.

---

← [Lezione 05](05-vi.md) · ↑ [Il percorso](00-percorso.md) · → [Lezione 07](07-permessi.md)
