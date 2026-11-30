---
tags:
  - lezione
  - adminlinux
aliases:
  - AdminLinux 07 — Permessi
---
# AdminLinux 07 — Permessi

Ogni volta che un processo apre un file, il kernel confronta l'UID e i GID del processo con il proprietario, il gruppo e i bit dell'inode, poi con le ACL. Questa lezione ripassa tutta la catena: permessi di base, umask, bit speciali, ACL, attributi e `sudo`. Guida: 8.6, 8.7 e capitolo 15.

Lezione **Sistema**: servono gli utenti e i gruppi della [lezione 06](06-utenti-gruppi.md).

```sh
./prepara.sh 07 && cd palestra/l07
```

## La mappa

| # | Problema | Tipo | Stato |
|---|---|---|---|
| 0 | Previsioni — leggere e calcolare i permessi | Previsioni | — |
| 1 | La cartella condivisa | Sistema | — |
| 2 | Il bilancio riservato | Sistema | — |
| 3 | Registro, umask e sudo | Sistema | — |

---

## Problema 0 — Previsioni

**Situazione.** I permessi si leggono in due forme, simbolica (`rwxr-x---`) e ottale (`750`), e su file e cartelle non significano la stessa cosa.

> [!info] Il contesto
> **Lo scenario.** «Permesso negato» è l'errore più comune su un server. Capire da quale bit viene è metà della soluzione.
> - **Ottale** (latino *octo*, «otto»): numerazione in base 8. Ogni cifra da 0 a 7 rappresenta tre bit: lettura 4, scrittura 2, esecuzione 1.
> - **umask** (*user mask*, «maschera»): i bit da **togliere** ai permessi di ogni file e cartella nuovi.
> - **SUID** (*Set User ID*): un programma con questo bit gira con l'identità del proprietario del file, non di chi lo lancia.
>
> **Perché conta.** Su una cartella, lettura senza esecuzione permette di vedere i nomi ma non di aprire i file: un caso che confonde chiunque non lo conosca.

**Compito.** Per ogni riga scrivi **prima** cosa ti aspetti, poi lanciala.

```sh
ls -l /etc/passwd /etc/shadow /usr/bin/passwd
ls -ld /tmp /root
umask
(umask 027; touch /tmp/u1; mkdir /tmp/u2; ls -ld /tmp/u1 /tmp/u2)
chmod u=rwx,g=rx,o= /tmp/u1; stat -c %a /tmp/u1
chmod 4755 /tmp/u1; ls -l /tmp/u1
chmod 4644 /tmp/u1; ls -l /tmp/u1
mkdir /tmp/u3; touch /tmp/u3/x; chmod 600 /tmp/u3; ls /tmp/u3; cat /tmp/u3/x
rm -r /tmp/u1 /tmp/u2 /tmp/u3
```

**Verifica.** A mano, con Claude.

**Dopo.** Perché una umask 027 dà 640 ai file e 750 alle cartelle? Cosa vuol dire la `S` maiuscola al posto della `s`? Perché `/tmp` finisce con una `t`?

---

## Problema 1 — La cartella condivisa

**Situazione.** La contabilità vuole una cartella comune. Tutti i membri del gruppo ci lavorano, nessun altro deve nemmeno entrarci, e nessuno deve poter cancellare i file dei colleghi.

> [!info] Il contesto
> **Lo scenario.** È il caso classico delle cartelle di reparto, e una domanda quasi sicura all'esame.
> - **SGID su una cartella** (*Set Group ID*): i file creati dentro prendono il gruppo della cartella, invece del gruppo primario di chi li crea.
> - **Sticky bit** (inglese *sticky*, «appiccicoso»): su una cartella, solo il proprietario di un file (o della cartella, o root) può cancellarlo o rinominarlo. Il nome viene dal significato antico: su un programma teneva il codice «attaccato» alla memoria.
>
> **Perché conta.** Senza SGID ogni file prende il gruppo personale di chi lo crea e i colleghi non lo possono aprire. Senza sticky chiunque nel gruppo può cancellare il lavoro degli altri.

**Compito.** Con `sudo`:

- crea `/srv/adminlab/contabilita`, proprietario `root`, gruppo `contabili`;
- proprietario e gruppo hanno tutti i permessi, gli altri nessuno;
- i file creati dentro prendono il gruppo `contabili`;
- nessuno può cancellare i file degli altri.

**Verifica.** `sudo ../../verifica.sh 07 1` (crea e cancella un file di prova come `elena` e come `fabio`).

> [!question]- Indizio 1
> Quanti bit speciali ci sono, e quale cifra ottale li raccoglie? Che valore vale ognuno?

> [!question]- Indizio 2
> Prova a creare un file come `elena` (`sudo -u elena touch ...`) prima e dopo aver messo il bit SGID: quale gruppo prende?

**Dopo.** `fabio` è nel gruppo e ha scrittura sulla cartella: perché non riesce a cancellare il file di `elena`? Cosa gli serve per poterlo fare?

---

## Problema 2 — Il bilancio riservato

**Situazione.** `elena` prepara `bilancio.txt` nella cartella condivisa. La revisora `giada`, che non è della contabilità, deve poterlo leggere. `fabio`, che è della contabilità, non deve vederlo affatto. E i file nuovi della cartella devono essere leggibili dai revisori.

> [!info] Il contesto
> **Lo scenario.** Le tre terne (proprietario, gruppo, altri) non bastano quando le eccezioni riguardano persone singole. Le ACL aggiungono voci per utenti e gruppi qualsiasi.
> - **ACL** (*Access Control List*, «lista di controllo degli accessi»): permessi in più, per utente o per gruppo, scritti negli attributi estesi del file. `ls -l` le segnala con un `+`.
> - **Maschera** (*mask*): il massimo che le voci ACL di utenti e gruppi possono concedere.
> - **ACL predefinita** (*default*): su una cartella, l'ACL che ricevono i file creati dentro.
>
> **Perché conta.** Una ACL giusta su un file dentro una cartella che non si può attraversare non serve a niente: il kernel controlla ogni cartella del percorso.

**Compito.** Con `sudo`:

| Cosa | Valori |
|---|---|
| `/srv/adminlab/contabilita/bilancio.txt` | proprietario `elena`, gruppo `contabili`; `elena` legge e scrive |
| `giada` | può leggere `bilancio.txt`, non scriverci |
| `fabio` | non può leggerlo, anche se è in `contabili` |
| file nuovi in `contabilita` | il gruppo `revisori` può leggerli |

**Verifica.** `sudo ../../verifica.sh 07 2` (prova davvero a leggere e scrivere come `elena`, `giada` e `fabio`).

> [!question]- Indizio 1
> `getfacl` e `setfacl`: quale opzione di `setfacl` modifica una voce, e come si scrive una voce per un utente?

> [!question]- Indizio 2
> Se `giada` riceve un «permesso negato» anche con la voce giusta sul file, guarda il percorso: su quali cartelle deve poter **entrare**?

> [!question]- Indizio 3
> Una voce che toglie tutto a un utente si scrive con tre trattini. Vale più la voce di `fabio` o quella del suo gruppo, e perché?

**Dopo.** Cosa succede alla maschera se fai `chmod 640 bilancio.txt`? Leggi `getfacl` prima e dopo.

---

## Problema 3 — Registro, umask e sudo

**Situazione.** Tre richieste piccole. Il registro di contabilità non deve poter essere riscritto, nemmeno da root. `elena` deve creare file che gli «altri» non possono leggere. Il gruppo `contabili` deve poter aggiornare i pacchetti, e nient'altro.

> [!info] Il contesto
> **Lo scenario.** Un registro manomesso non vale più come prova; una umask larga espone ogni file nuovo; un `sudo` per tutto a chi deve fare una cosa sola è una porta aperta.
> - **`chattr`** (*change attributes*): attributi del file system che stanno sopra i permessi. `a` (*append only*) permette solo di aggiungere in fondo.
> - **`sudo`** (*superuser do*, oggi spesso letto *substitute user do*): esegue un comando come un altro utente, secondo le regole di `/etc/sudoers`.
> - **`visudo`**: apre le regole di sudo e ne controlla la sintassi prima di salvarle. Un errore in sudoers può lasciarti senza `sudo`.
>
> **Perché conta.** Un file in `/etc/sudoers.d/` con un errore di sintassi blocca `sudo` per tutti: si scrive solo con `visudo`.

**Compito.** Con `sudo`:

- `/srv/adminlab/registro.log` esiste e si può solo **allungare**: nemmeno root può svuotarlo;
- quando `elena` accede, la sua umask è `027`;
- i membri di `contabili` possono lanciare `/usr/bin/dnf` come root con `sudo`; nessun altro permesso in più.

**Verifica.** `sudo ../../verifica.sh 07 3`

> [!question]- Indizio 1
> `lsattr` mostra gli attributi. Quale lettera, in `man chattr`, permette solo di aggiungere?

> [!question]- Indizio 2
> La umask di `elena` va scritta in uno dei suoi file di avvio. Quale file legge una shell di login?

> [!question]- Indizio 3
> In `/etc/sudoers` c'è già la regola del gruppo `wheel`: leggila con `sudo visudo` (senza salvare). Come si indica un gruppo invece di un utente? Dove si mettono le regole aggiunte, per non toccare il file principale?

**Dopo.** Come si cancella `registro.log`, se un giorno serve? Che differenza c'è fra `sudo -l` e `sudo -l -U elena`?

---

## Diario

Domande numerate, risposte e correzioni di questa lezione.

## Sintesi

Da scrivere a lezione finita, con le tue parole.

---

← [Lezione 06](06-utenti-gruppi.md) · ↑ [Il percorso](00-percorso.md) · → [Lezione 08](08-dischi-lvm.md)
