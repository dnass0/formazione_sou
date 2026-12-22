# Capitolo 05 – Permessi: rwx, ugo, umask, SUID/SGID/sticky bit

> Capitolo **in corso**: nasce il 2026-12-16 dallo Step 7 delle esercitazioni (14/12: `foo.log`, gruppo `foobar`, accesso di `test1` alla home di `dnasso`, cancellazione di un file con permessi `000`) e dal ripasso del 15/12 (`chmod +x` con la `umask`). ACL e SELinux restano fuori, per ora.

## Obiettivi

Alla fine del capitolo saprai:

- leggere i permessi nell'output di `ls -l` e dire dove stanno davvero (nell'inode);
- prevedere, per un utente e un file dati, **quale** terna di permessi controlla il kernel;
- spiegare cosa significano `r`, `w` e `x` su un file e su una directory, e perché sono diversi;
- spiegare perché si può cancellare un file su cui non si ha nessun permesso;
- usare `chmod` in forma simbolica e ottale, e prevedere l'effetto di `chmod` senza «chi»;
- calcolare i permessi di un file nuovo a partire dalla `umask`;
- cambiare proprietario e gruppo di un file, sapendo chi può farlo;
- riconoscere SUID, SGID e sticky bit.

## Prerequisiti

- Capitolo 04, paragrafi 3 e 4 (l'inode, la directory come tabella di nomi).
- Capitolo 08 (utenti, gruppi, UID e GID).
- Il sistema ottale (vedi la voce *ottale* del [glossario](glossario.md)).

---

## Teoria

### 1. Dove stanno i permessi

Ogni file ha un **inode** (capitolo 04, paragrafo 3), e nell'inode ci sono tre informazioni che servono qui:

- l'**UID** del proprietario (un numero, non un nome);
- il **GID** del gruppo del file (anche questo un numero);
- il **mode** (in inglese «modo»), un campo di 16 bit che contiene il **tipo** del file (file normale, directory, link…) e i **12 bit dei permessi**: 9 per lettura, scrittura ed esecuzione (tre per il proprietario, tre per il gruppo, tre per gli altri) e 3 bit speciali (paragrafo 9).

I nomi (`dnasso`, `foobar`) li aggiunge `ls`, traducendo i numeri con `/etc/passwd` e `/etc/group`. Per questo cambiare i permessi di un file (con `chmod`) non tocca il suo contenuto: si riscrive solo l'inode, e cambia la **ctime** (capitolo 04, paragrafo 7).

### 2. Leggere `ls -l`

Il file `foo.log` dello Step 7, sulla VM, il 16/12:

```
-rwxr--r--. 1 dnasso foobar 0 14 dic 15.01 /home/dnasso/test/foo.log
```

Il primo campo, `-rwxr--r--.`, si legge così:

| Posizione | Qui | Significato |
|---|---|---|
| 1 | `-` | tipo: `-` file normale, `d` directory, `l` link simbolico, `b`/`c` dispositivo a blocchi/caratteri, `s` socket, `p` pipe con nome |
| 2–4 | `rwx` | permessi del **proprietario** (*user*, `u`) |
| 5–7 | `r--` | permessi del **gruppo** (*group*, `g`) |
| 8–10 | `r--` | permessi degli **altri** (*others*, `o`) |
| 11 | `.` | il file ha un contesto SELinux (capitolo 31); un `+` indicherebbe una ACL |

Poi: `1` è il numero di hard link (capitolo 04), `dnasso` il proprietario, `foobar` il gruppo.

Le lettere significano *read* (leggere), *write* (scrivere), *execute* (eseguire); il trattino vuol dire «permesso assente».

### 3. Come decide il kernel: una sola terna

Quando un processo apre un file, il kernel guarda chi è il processo (il suo UID e i suoi gruppi, che il processo eredita dalla shell, che li ha ricevuti al login) e sceglie **una sola** delle tre terne, in quest'ordine:

1. se l'UID del processo è quello del proprietario del file → usa la terna `u`;
2. altrimenti, se il GID del file è uno dei gruppi del processo → usa la terna `g`;
3. altrimenti → usa la terna `o`.

Il kernel si ferma alla prima regola che si applica: le terne **non si sommano**. Un proprietario con `---` e il gruppo con `rwx` non legge il suo file, anche se fa parte del gruppo.

L'eccezione è **root** (UID 0): il kernel salta i controlli di lettura e scrittura. Per l'esecuzione di un file normale, però, serve che almeno uno dei tre bit `x` sia acceso.

> Manuale: `man 7 path_resolution` › *Permissions* (la scelta della terna) e *Bypassing permission checks: superuser and capabilities* (root).

### 4. `r`, `w` e `x` sui file e sulle directory

Su un **file normale** il significato è quello intuitivo: `r` leggere il contenuto, `w` modificarlo, `x` eseguirlo come programma.

Su una **directory** no, e qui stanno quasi tutti gli errori. Una directory è una tabella di voci «nome → numero di inode» (capitolo 04, paragrafo 4), e i permessi si applicano a quella tabella:

| Bit | Su una directory permette di… | Senza questo bit |
|---|---|---|
| `r` | **leggere i nomi** della tabella (è ciò che fa `ls`) | `ls dir` → `Permesso negato` |
| `w` | **modificare la tabella**: creare, cancellare, rinominare voci (serve anche `x`) | niente file nuovi, niente `rm` |
| `x` | **attraversarla** (*search*): usare un nome per arrivare all'inode, quindi entrare con `cd` o aprire un file dentro | non si raggiunge nulla al suo interno, neanche conoscendo il nome |

**Il percorso intero.** Per aprire `/home/dnasso/test/foo.log` il kernel attraversa `/`, `home`, `dnasso` e `test`: serve la `x` su **ognuna** di queste directory, e poi la `r` sul file.

Caso reale dello Step 7, 14/12. La home di `dnasso` ha permessi `drwx------` (700), `foo.log` è `-rwxr--r--`. L'utente `test1` prova `cat /home/dnasso/test/foo.log`: fallisce. Non per i permessi del file, che per gli altri sono `r--`, ma perché per `test1` la terna di `/home/dnasso` è `o`, cioè `---`: senza `x` non la attraversa.

Se poi agli altri si dà solo la `x` sulla home (`drwx--x--x`, 711), per `test1` vale:

- `ls /home/dnasso` fallisce: manca la `r`, non può leggere l'elenco dei nomi;
- `cat /home/dnasso/test/foo.log` riesce: il nome `test` lo conosce già, la `x` basta ad attraversare, e su `test` e su `foo.log` ha i permessi che servono.

La stessa cosa provata sulla VM il 16/12, in una cartella temporanea, con `d2` a `-wx` per il proprietario (`chmod 300`):

```
ls: impossibile aprire la directory 'd2': Permesso negato
cat-ok
```

`ls` fallisce (niente `r`), `cat d2/x` riesce (c'è la `x`).

Al contrario, una directory con `r` e senza `x` lascia leggere l'elenco dei nomi, ma non i file né le loro informazioni: `ls -l` mostra i nomi con tanti `?` al posto dei dati dell'inode.

### 5. Cancellare un file: conta la directory

`rm` non tocca il file: toglie **una voce dalla tabella della directory** (capitolo 04, paragrafo 6). Quindi per cancellare un file servono `w` e `x` **sulla directory che lo contiene**, e i permessi del file non contano.

Caso reale del 14/12 (es. 4 di `15-soluzioni.pdf`): un file con permessi `000` nella propria directory si cancella con `rm -f`. Senza `-f`, `rm` chiede conferma (`rimuovere il file regolare protetto da scrittura…?`), ma è solo una cortesia del programma `rm`: il kernel lo permetterebbe comunque.

Ne viene una conseguenza: in una directory in cui tutti hanno la `w`, chiunque potrebbe cancellare i file degli altri. È il problema che risolve lo **sticky bit** (paragrafo 9.3).

### 6. `chmod`: cambiare i permessi

`chmod` = *change mode*, «cambia il mode» (il campo dell'inode del paragrafo 1). Può farlo solo il **proprietario** del file (o root).

#### 6.1 Forma simbolica

La grammatica, da `man chmod` › *DESCRIPTION*:

```
[ugoa...][[-+=][perms...]...]
   chi      operazione  permessi
```

- **chi**: `u` proprietario, `g` gruppo, `o` altri, `a` tutti (*all*). Si possono combinare (`go`).
- **operazione**: `+` aggiunge, `-` toglie, `=` imposta esattamente quelli indicati e toglie gli altri.
- **permessi**: `r`, `w`, `x`, più `X`, `s`, `t` (paragrafo 9).
- Più modifiche si separano con la virgola, senza spazi.

Scomposto: `chmod u+x,go-w foo.log` → al proprietario (`u`) aggiungi (`+`) l'esecuzione (`x`); poi a gruppo e altri (`go`) togli (`-`) la scrittura (`w`). Gli altri bit restano come sono.

#### 6.2 Senza «chi»: come `a`, ma la `umask` non si tocca

Se manca il «chi», `chmod` si comporta come con `a`, **tranne che per i bit accesi nella `umask`** (paragrafo 7), che lascia stare. È l'errore del 14/12 (`chmod +x foo.log` ha dato la `x` a tutti, quando serviva solo al proprietario) e del ripasso del 15/12.

Prova sulla VM, 16/12, `umask` 0022, file di partenza `-rw-r--r--`:

```
chmod +x f   →  -rwxr-xr-x   la x non è nella umask: va a tutti
chmod +w f   →  -rw-r--r--   la w di g e o è nella umask (022): resta spenta
chmod a+w f  →  -rw-rw-rw-   con a esplicito la umask non conta
```

Per dare un permesso a una sola classe si scrive sempre il «chi»: `chmod u+x`.

> Manuale: `man chmod` › *DESCRIPTION*, la frase *If none of these are given, the effect is as if (a) were given, but bits that are set in the umask are not affected.*

#### 6.3 Forma ottale

Ogni terna `rwx` è un numero di 3 bit: `r` = 4, `w` = 2, `x` = 1, e si sommano. Tre terne = tre cifre ottali:

| Permessi | Calcolo | Ottale |
|---|---|---|
| `rw-r--r--` | 4+2 / 4 / 4 | `644` |
| `rwxr-xr-x` | 4+2+1 / 4+1 / 4+1 | `755` |
| `rwx------` | 7 / 0 / 0 | `700` |
| `rwx--x--x` | 7 / 1 / 1 | `711` |

La forma ottale **imposta tutto** (come `=`), quella simbolica modifica solo ciò che nomini. `stat -c '%A %a %n' file` stampa le due forme affiancate.

### 7. La `umask`: i permessi dei file nuovi

**Il nome**: *user file-creation mode mask*, «maschera del modo per i file creati dall'utente».

**Cosa fa**: quando un programma crea un file chiede al kernel dei permessi di partenza, di solito `666` (`rw-rw-rw-`) per i file e `777` per le directory. Il kernel **spegne** i bit che sono accesi nella `umask` del processo. Non è una sottrazione: è «togli questi bit, se ci sono».

Con la `umask` predefinita di Rocky, `0022` (la prima cifra riguarda i bit speciali):

```
file:       666  rw-rw-rw-          directory:  777  rwxrwxrwx
umask:      022  ----w--w-          umask:      022  ----w--w-
risultato:  644  rw-r--r--          risultato:  755  rwxr-xr-x
```

Verificato sulla VM il 16/12: `touch f; mkdir dir` dà `-rw-r--r--` e `drwxr-xr-x`.

Per questo un file nuovo non è mai eseguibile: la `x` non c'è già nella richiesta di partenza, e la `umask` può solo togliere.

**Dove sta**: la `umask` è un attributo del **processo**, ereditato dai figli come la directory corrente. Per questo il comando `umask` è un **builtin** della shell (un programma esterno cambierebbe solo la propria, e poi finirebbe): si documenta con `help umask` o `man bash` › *SHELL BUILTIN COMMANDS* › `umask`. `umask -S` la stampa in forma simbolica. Sulla VM il valore predefinito viene da `/etc/login.defs` (`UMASK 022`, riga 117) e da `/etc/bashrc` (riga 69). Cambiarla in un terminale vale solo per quel terminale e per i processi che lancia.

### 8. Proprietario e gruppo

- `chown` (*change owner*): cambia il proprietario (e, con `utente:gruppo`, anche il gruppo). Solo **root** può regalare un file a un altro utente: altrimenti chiunque potrebbe aggirare le quote disco o far comparire un file come scritto da un altro.
- `chgrp` (*change group*): cambia il gruppo. Il proprietario può farlo, ma **solo verso un gruppo di cui fa parte**; root verso qualunque gruppo.

Caso reale del 14/12: `chgrp foobar foo.log` senza `sudo` non è riuscito finché `dnasso` non faceva parte di `foobar` («serve essere nel gruppo» ✅). Prova sulla VM del 16/12 verso un gruppo estraneo:

```
chgrp: cambiamento del gruppo di '/tmp/tmp.Kj4blHURjS/g': Operazione non permessa
```

**Aggiungere un utente a un gruppo**: `usermod -aG gruppo utente`. L'opzione `-G` da sola **sostituisce** l'elenco dei gruppi supplementari con quello indicato (l'utente esce da tutti gli altri, `wheel` compreso, e perde `sudo`); `-a` (*append*) lo fa aggiungere. L'appartenenza nuova vale per i processi creati **dopo**: la shell già aperta ha ancora i gruppi del login, e `id` lo mostra. Serve un nuovo login. Sulla VM, il 16/12: `gruppi=1000(dnasso),10(wheel),1006(foobar)`.

### 9. I bit speciali

I tre bit in più del mode (la prima cifra di un ottale a quattro cifre, come in `4755`):

#### 9.1 SUID (*set user ID*, 4000)

Su un **programma**: il processo che lo esegue gira con l'UID del **proprietario del file**, non di chi lo lancia. In `ls -l` compare una `s` al posto della `x` del proprietario. L'esempio classico, sulla VM:

```
-rwsr-xr-x 4755 /usr/bin/passwd
```

`passwd` deve scrivere in `/etc/shadow`, che appartiene a root (capitolo 08): grazie al SUID, quando lo lancia `dnasso` il processo è root, e il programma stesso controlla che `dnasso` cambi solo la propria password.

#### 9.2 SGID (*set group ID*, 2000)

Su un programma: come il SUID, ma per il gruppo. Su una **directory**: i file creati dentro prendono il **gruppo della directory** invece del gruppo principale di chi li crea. Serve per le cartelle condivise da un gruppo di lavoro, ed è un classico dell'EX200. In `ls -l` è una `s` al posto della `x` del gruppo.

#### 9.3 Sticky bit (1000)

Su una **directory**: un file si può cancellare o rinominare solo se si è proprietari **del file** (o della directory, o root), anche se si ha la `w` sulla directory. Risolve il problema del paragrafo 5. Sulla VM:

```
drwxrwxrwt 1777 /tmp
```

Tutti scrivono in `/tmp`, ma nessuno cancella i file degli altri. In `ls -l` è una `t` al posto della `x` degli altri. Il nome (*sticky*, «appiccicoso») viene dai vecchi Unix, dove sui programmi teneva il codice in memoria di scambio anche dopo la fine; su Linux, per i file, non ha effetto.

Una `S` o una `T` maiuscola vogliono dire: bit speciale acceso, ma `x` sottostante spenta.

> Manuale: `man chmod` › *SETUID AND SETGID BITS* e *RESTRICTED DELETION FLAG OR STICKY BIT*; `man 7 inode` › *The file type and mode*; `info coreutils "Directory Setuid and Setgid"`.

---

## Comandi e file di riferimento

| Comando / file | A cosa serve | Man page |
|---|---|---|
| `ls -l`, `ls -ld dir` | permessi di un file; di una directory (non del suo contenuto) | `ls(1)` |
| `stat -c '%A %a'` | permessi in forma simbolica e ottale | `stat(1)` |
| `chmod` | cambia i permessi | `chmod(1)`, `info coreutils "Symbolic Modes"` |
| `chown`, `chgrp` | cambia proprietario e gruppo | `chown(1)`, `chgrp(1)` |
| `umask` | maschera dei permessi dei file nuovi (builtin) | `help umask`, `bash(1)` |
| `usermod -aG` | aggiunge un utente a un gruppo | `usermod(8)` |
| `id` | UID e gruppi del processo corrente | `id(1)` |
| `/etc/login.defs` (`UMASK`) | `umask` predefinita | `login.defs(5)` |
| — | come il kernel sceglie la terna | `path_resolution(7)` › *Permissions* |

## Errori comuni e troubleshooting

- **`chmod +x` per dare l'esecuzione al proprietario**: la dà a tutti. Scrivere il «chi»: `chmod u+x`.
- **Credere che la `umask` blocchi `chmod +x`**: la `umask` 022 contiene solo `w`, quindi la `x` passa a tutti.
- **Guardare solo i permessi del file**: manca la `x` su una directory del percorso, e il file è irraggiungibile.
- **Confondere `r` e `x` su una directory**: `r` legge i nomi, `x` li usa.
- **«Root ignora i permessi, per questo ho cancellato il file»**: no, per cancellare conta la `w` sulla directory.
- **Sommare le terne**: il kernel ne usa una sola, la prima che si applica.
- **`usermod -G` senza `-a`**: l'utente perde gli altri gruppi supplementari.
- **Aggiunto al gruppo ma «Permesso negato»**: la shell aperta ha ancora i vecchi gruppi; serve un nuovo login.
- **`ls -l dir` per vedere i permessi di una directory**: mostra il contenuto. Si usa `ls -ld dir`.

## Collegamento con l'esame EX200

- *Understand and use essential tools* › *List, set, and change standard ugo/rwx permissions*.
- *Manage users and groups* (appartenenza ai gruppi con `usermod`).
- *Create and configure file systems* › *Create and configure set-GID directories for collaboration*.
- *Diagnose and correct file permission problems*.

## Esercizi

1. Crea un file e una directory e prevedi i loro permessi prima di guardarli. Poi cambia la `umask` in modo che il gruppo abbia gli stessi permessi del proprietario e gli altri nessuno: prevedi di nuovo e verifica.
2. Prevedi i permessi dopo ciascuno di questi comandi, partendo ogni volta da `rw-r--r--` con `umask 0022`: `chmod +w`, `chmod =x`, `chmod u=rw,go=`, `chmod 640`, `chmod g+s`. Poi verifica.
3. Crea un file che il proprietario non può leggere ma il gruppo sì, con il proprietario dentro il gruppo. Prevedi cosa succede se il proprietario prova a leggerlo, e spiega perché.
4. Prepara una directory in cui un altro utente può aprire un file di cui conosce il nome, ma non può elencare il contenuto. Verifica con `su - test1`.
5. Crea `/srv/progetto` per il gruppo `foobar`: ogni membro deve poterci creare file, i file nuovi devono appartenere a `foobar` e nessuno deve poter cancellare i file degli altri.
6. Cerca sul sistema tre programmi con il SUID acceso (capitolo 03, `find`).

## Domande di autoverifica

1. Dove sono scritti i permessi di un file? Perché `chmod` cambia la ctime e non la mtime?
2. Un utente è sia il proprietario sia nel gruppo del file: quale terna usa il kernel?
3. Cosa permette la `x` su una directory? E la `r` senza la `x`?
4. Perché si può cancellare un file con permessi `000`? Cosa lo impedirebbe?
5. Che differenza c'è fra `chmod +x` e `chmod a+x`? E fra `chmod +w` e `chmod a+w` con `umask 022`?
6. Perché un file creato con `touch` non è mai eseguibile, qualunque sia la `umask`?
7. Perché `umask` è un builtin e non un programma in `/usr/bin`?
8. Perché un utente normale non può usare `chown` per regalare un file a un altro?
9. A cosa serve il SUID su `/usr/bin/passwd`?
10. Cosa vuol dire una `T` maiuscola nell'ultima posizione di `ls -l`?

## Fonti

- `man chmod`, `info coreutils "File permissions"`, `man chown`, `man chgrp`, `man stat`.
- `man 7 path_resolution` › *Permissions*; `man 7 inode` › *The file type and mode*.
- `help umask`, `man login.defs`, `man usermod`.
- *Rocky Linux Admin Guide*, capitolo sui permessi.
- Prove sulla VM Rocky 9.8 del lab, 16/12/2026.

## Cronologia

- 2026-12-16: capitolo creato dallo Step 7 (14/12) e dal ripasso del 15/12: dove stanno i permessi, scelta della terna, `r`/`w`/`x` su file e directory con il caso di `test1`, cancellazione e `w` sulla directory, `chmod` simbolico (anche senza «chi») e ottale, `umask`, `chown`/`chgrp`/`usermod -aG`, SUID, SGID, sticky bit.
