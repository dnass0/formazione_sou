---
tags:
  - ripasso
aliases:
  - Registro del ripasso
---
# Registro degli argomenti

Il metodo è in [README](README.md). Esiti: ✅ al primo colpo, ◐ giusta dopo uno o più indizi, ❌ risposta chiesta o lasciata. La fonte `lezione` indica un errore registrato durante una lezione, un problema, un esercizio, un test o un'interrogazione.

Il registro è diviso in **aree** (`## Linux`, `## Scripting`, `## Reti`) e, dentro ogni area, per **argomento** (`###`). L'area dipende dall'argomento, non dal lab in cui è nato l'errore: `/dev/null` incontrato nel lab di scripting sta in Linux.

Popolato il 2026-12-07 dagli errori di tutti i resoconti e i test dal 16/11 al 07/12. Gli altri argomenti entrano man mano.

## Schemi ricorrenti

| Schema | Area | Volte | Dove |
|---|---|---|---|
| Confondere il lavoro della shell con quello del comando (virgolette, espansioni, redirezioni; e al contrario, file argomento «aperti da bash») | Scripting | 7 | test 16/11 D1 (`sort f > f`); 01 P0 D2, D6, D13; quotidiano 10/12 (`tr … < f > f`); quotidiano 14/12 (`cat a.txt manca.txt`); quotidiano 24/12 (`echo ciao > sudo /tmp/pagina.html`) |
| Spazi e caratteri invisibili che cambiano un confronto | Scripting | 3 | 01 P1 (spazi in testa di `df`, spazio in coda di `printf`); quotidiano 24/12 (di nuovo lo spazio in coda di `printf`) |
| Simboli o nomi simili confusi (apice/backtick, `b`/`c`, maiuscole, partizione logica/volume logico, ctime/creazione, mtime/creazione, bit/byte, `r`=4/`x`=1, campo/riga in `awk`, `IFS`/`FS`) | Entrambe | 12 | 01 P0 D12, D14; 01 P1 `grep mem`; 01/12 logiche; 16/11 e 03/12 ctime; quotidiano 17/12 (byte, ottale, `$2` come riga); quotidiano 18/12 (`$1` della shell per i campi di `awk`, `IFS` per `FS`) |
| Collocare un dato nel posto sbagliato (nome nell'inode, percorso del link nella directory, tabella delle partizioni in `fstab` o in `sda1`) | Linux | 5 | 18/11 (due volte); 25/11; 01/12; 03/12 D1 |
| Hard link tra file system diversi | Linux | 2 | 18/11; 03/12 D2 |

## Linux

### Shell: redirezioni, pipe, grep

#### `sort f > f` svuota il file (bash apre e tronca prima di lanciare il comando)
- **Fonte:** [test d'ingresso](../test/2026-11-16-test-ingresso-settimana-6.md) D1 · [resoconto 16/11](../resoconti-chat/2026-11-16-test-ingresso-2.md)
- **Livello:** 0 · **Prossima:** 2026-12-17
- **Esiti:** 2026-11-16 ❌ lezione · 2026-12-10 ◐ quotidiano (previsto «tutto in maiuscolo», `tr` che sovrascrive)
- **Forme usate:** aperta, `sort elenco.txt > elenco.txt` (2026-11-16); previsione, `tr a-z A-Z < nomi.txt > nomi.txt` (2026-12-10)

#### La redirezione prende una sola parola dopo `>`; le altre restano argomenti del comando, ovunque siano
- **Fonte:** [ripasso 24/12](2026-12.md) D6
- **Livello:** 1 · **Prossima:** 2027-01-11
- **Esiti:** 2026-12-24 ❌ quotidiano (`echo ciao > sudo /tmp/pagina.html`: `ls` «vuoto», poi `sudo` ✅; contenuto «ciao», `/tmp/pagina.html` pensato come programma da avviare; `echo ciao /etc/hosts` previsto giusto; risposta chiesta) · 2026-12-28 ✅ quotidiano
- **Forme usate:** previsione, `echo ciao > sudo /tmp/pagina.html`, codice, `ls` e contenuto (2026-12-24); crocette, `echo uno > a.txt due` (2026-12-28)

#### Cosa fa la pipe e cosa conta `cat /etc/passwd | grep bash | wc -l`
- **Fonte:** [test d'ingresso](../test/2026-11-16-test-ingresso-settimana-6.md) D3
- **Livello:** 1 · **Prossima:** 2027-01-05
- **Esiti:** 2026-11-16 ◐ lezione · 2026-12-14 ◐ quotidiano (file argomento pensati aperti da bash; numero e stderr fuori dalla pipe solo dopo l'indizio sui canali 0, 1, 2) · 2026-12-22 ✅ settimanale (e rimedio giusto: stderr in `/dev/null`)
- **Forme usate:** aperta, utente `bashful` (2026-11-16); previsione, `cat a.txt manca.txt | wc -l` (2026-12-14); trova l'errore, `find / … | grep -v "Permission denied"` (2026-12-22)

#### Ancore di `grep` (`^`, `$`)
- **Fonte:** [test d'ingresso](../test/2026-11-16-test-ingresso-settimana-6.md) D4
- **Livello:** 1 · **Prossima:** 2026-12-28
- **Esiti:** 2026-11-16 ◐ lezione · 2026-12-14 ✅ quotidiano
- **Forme usate:** solo gli utenti con shell bash, `grep 'bash$'` (attenzione a `rbash`) (2026-11-16); previsione, `grep -c` con `^bash`, `bash$`, `:/bin/bash$` su 4 righe con `rbash` e `bashful` (2026-12-14)

### File, inode, link e directory

#### Cos'è un inode (struttura contro numero; cosa contiene; blocchi, non settori)
- **Fonte:** [test d'ingresso](../test/2026-11-16-test-ingresso-settimana-6.md) D6 · [resoconto 03/12](../resoconti-chat/2026-12-03-ripasso-admin-guide.md) D1
- **Livello:** 1 · **Prossima:** 2027-01-05
- **Esiti:** 2026-11-16 ◐ lezione · 2026-12-03 ◐ lezione · 2026-12-22 ✅ quotidiano
- **Forme usate:** aperta (2026-11-16), aperta orale (2026-12-03); crocette, cosa non sta nell'inode e dove si trova (2026-12-22)

#### Date dell'inode (atime, mtime, ctime, btime) e `relatime`
- **Fonte:** [test d'ingresso](../test/2026-11-16-test-ingresso-settimana-6.md) D6 · [resoconto 18/11](../resoconti-chat/2026-11-18-file-system-directory.md) · [resoconto 03/12](../resoconti-chat/2026-12-03-ripasso-admin-guide.md)
- **Livello:** 1 · **Prossima:** 2027-01-05
- **Esiti:** 2026-11-16 ❌ lezione (`>>` e atime) · 2026-11-18 ❌ lezione (`relatime` confronta anche la ctime) · 2026-12-03 ❌ lezione (ctime letta come creazione) · 2026-12-14 ❌ lezione (`ls -t` letto come ordine di creazione) · 2026-12-22 ✅ settimanale
- **Forme usate:** esercizio 04-5 con `stat`, `chmod`, `cat`, `>>` (2026-11-18); crocette, data cambiata da `chmod` (2026-12-22)

#### Hard link e contatore dei link
- **Fonte:** [test d'ingresso](../test/2026-11-16-test-ingresso-settimana-6.md) D5 · [resoconto 17/11](../resoconti-chat/2026-11-17-esercizi-cap04.md)
- **Livello:** 2 · **Prossima:** 2027-01-17
- **Esiti:** 2026-11-16 ◐ lezione · 2026-11-17 ✅ lezione · 2026-12-18 ✅ quotidiano (2 per `b` e `c`, `cat c` stampa il contenuto; imprecisione: «tutti i file puntano agli stessi blocchi», l'inode è uno solo)
- **Forme usate:** aperta (2026-11-16), esercizio 04-1 con `ls -li` (2026-11-17); previsione, `ln a b; ln a c; rm a; ls -l b c` (2026-12-18)

#### Hard link tra file system diversi (`EXDEV`)
- **Fonte:** [resoconto 18/11](../resoconti-chat/2026-11-18-file-system-directory.md) · [resoconto 03/12](../resoconti-chat/2026-12-03-ripasso-admin-guide.md) D2
- **Livello:** 0 · **Prossima:** 2026-12-29
- **Esiti:** 2026-11-18 ❌ lezione · 2026-12-03 ❌ lezione · 2026-12-22 ◐ quotidiano (stesso inode e link simbolico giusti subito; il perché del rifiuto dopo l'esempio delle due tabelle di inode)
- **Forme usate:** esercizio 04-6 con `stat` e `Device:` (2026-11-18), previsione `ln` da `/home` a `/tmp` (2026-12-03); aperta, `ln` e `ln -s` da `/home` a `/srv`: cosa si scrive nella directory (2026-12-22)

#### Link simbolico: contiene esattamente il percorso scritto; il relativo si risolve dalla cartella del link; il percorso sta nell'inode del link
- **Fonte:** [resoconto 17/11](../resoconti-chat/2026-11-17-esercizi-cap04.md) · [resoconto 18/11](../resoconti-chat/2026-11-18-file-system-directory.md)
- **Livello:** 0 · **Prossima:** 2026-12-24
- **Esiti:** 2026-11-17 ❌ lezione · 2026-11-18 ❌ lezione · 2026-12-17 ◐ quotidiano (errore e dimensione giusti ma «3 bit»; percorso risolto «dalla cartella corrente», poi «dalla radice»; ricavato da `readlink -m`: dalla cartella del link)
- **Forme usate:** esercizio 04-3 (2026-11-17), `stat` e `Blocchi: 0` (2026-11-18); previsione, `ln -s a/f b/l` e `cat b/l`, poi esperimento `readlink -m` (2026-12-17)

#### Directory: i nomi stanno nel contenuto; creare o cancellare un nome cambia mtime e ctime
- **Fonte:** [resoconto 18/11](../resoconti-chat/2026-11-18-file-system-directory.md)
- **Livello:** 1 · **Prossima:** 2026-12-31
- **Esiti:** 2026-11-18 ❌ lezione · 2026-12-17 ✅ quotidiano
- **Forme usate:** `touch link/1`, `rm link/1` e dimensione della cartella (2026-11-18); previsione, `touch` di un file nuovo contro `>>` su un file esistente (2026-12-17)

#### Tabella degli inode: caselle fisse, riusate, non scorrono
- **Fonte:** [resoconto 17/11](../resoconti-chat/2026-11-17-esercizi-cap04.md)
- **Livello:** 1 · **Prossima:** 2026-12-29
- **Esiti:** 2026-11-17 ❌ lezione · 2026-12-15 ✅ quotidiano
- **Forme usate:** esercizio 04-4, inode riusato (2026-11-17); aperta, inode 500 riusato e totale di `df -i` su ext4 (2026-12-15)

#### Cartella corrente ≠ file aperto
- **Fonte:** [resoconto 17/11](../resoconti-chat/2026-11-17-esercizi-cap04.md)
- **Livello:** 1 · **Prossima:** 2026-12-29
- **Esiti:** 2026-11-17 ❌ lezione · 2026-12-15 ✅ quotidiano
- **Forme usate:** esercizio 04-2 (2026-11-17); aperta, `rm` di un file da 500 MB restando nella sua directory (2026-12-15)

#### `df` contro `du` (file cancellato ma ancora aperto)
- **Fonte:** [resoconto 03/12](../resoconti-chat/2026-12-03-ripasso-admin-guide.md) D4
- **Livello:** 0 · **Prossima:** 2026-12-17
- **Esiti:** 2026-12-03 ◐ lezione · 2026-12-10 ◐ quotidiano (prima «lo spazio è scrivibile ma i dati restano»; poi dopo l'indizio su `rm` e contatore: giusto)
- **Forme usate:** aperta, `df` 9 GiB e `du` 2 GiB dopo `rm` di un log aperto (2026-12-03); aperta, collega che dice «df sbaglia» (2026-12-10)

#### Superblocco in posizione fissa dentro la partizione
- **Fonte:** [resoconto 26/11](../resoconti-chat/2026-11-26-confronto-admin-guide.md)
- **Livello:** 1 · **Prossima:** 2027-01-04
- **Esiti:** 2026-11-26 ◐ lezione · 2026-12-21 ✅ quotidiano
- **Forme usate:** aperta (2026-11-26); crocette, `mount` di ext4: inode 2, offset fisso, `fstab`, tabella delle partizioni (2026-12-21)

#### File di dispositivo: `/dev/null` a caratteri, major e minor
- **Fonte:** [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), P0 D12 · [resoconto 30/11](../resoconti-chat/2026-11-30-lab-scripting-01-2.md)
- **Livello:** 0 · **Prossima:** 2027-01-05
- **Esiti:** 2026-11-30 ❌ lezione · 2026-12-29 ◐ quotidiano («una sorta di reindirizzazione»; dopo il confronto fra `null`, `zero` e `tty`: driver e dispositivo ✅)
- **Forme usate:** previsione, `ls -l /dev/null` (2026-11-30); aperta, confronto con la riga di `/etc/hosts` (2026-12-29)

### Dischi, partizioni, LVM

#### Campo `Device:` di `stat`: major e minor in esadecimale e in decimale
- **Fonte:** [resoconto 25/11](../resoconti-chat/2026-11-25-partizioni.md)
- **Livello:** 0 · **Prossima:** 2026-12-28
- **Esiti:** 2026-11-25 ❌ lezione (`802×256`) · 2026-12-21 ◐ quotidiano («29h» a caso; dopo l'indizio su `0802`: divisione `fd`|`00` giusta; `fd` convertito con `f`=10, poi `f`=16; con «la cifra più alta di base 10 è 9»: 253, verifica 253 × 256 = 64768 ✅)
- **Forme usate:** calcolo per `sda2` 8:2 (2026-11-25); calcolo inverso da `fd00h/64768d` (LVM) a major e minor (2026-12-21)

#### Dove sta la tabella delle partizioni (settore 0, non file system né `fstab`)
- **Fonte:** [resoconto 25/11](../resoconti-chat/2026-11-25-partizioni.md)
- **Livello:** 1 · **Prossima:** 2027-01-01
- **Esiti:** 2026-11-25 ❌ lezione · 2026-12-18 ✅ quotidiano
- **Forme usate:** aperta, poi a passi su `sda1` dal settore 0 (2026-11-25); crocette, MBR: `fstab`, superblocco di `sda1`, settore 0, `/boot` (2026-12-18)

#### Partizione: intervallo contiguo, inizio per tradurre e dimensione per i confini
- **Fonte:** [resoconto 25/11](../resoconti-chat/2026-11-25-partizioni.md)
- **Livello:** 0 · **Prossima:** 2026-12-28
- **Esiti:** 2026-11-25 ◐ lezione · 2026-12-21 ◐ quotidiano (2048 + 100 ✅, «lo fa il file system» invece del kernel; contiguità e controllo dei limiti esplicitati dopo l'indizio, già accennati nella prima risposta)
- **Forme usate:** blocco 100 di `sda2` (2026-11-25); aperta, perché bastano inizio e dimensione e a cosa serve ciascuno per il settore 100 di `sda1` (2026-12-21)

#### Allineamento a 1 MiB (inizio al settore 2048)
- **Fonte:** [resoconto 25/11](../resoconti-chat/2026-11-25-partizioni.md)
- **Livello:** 0 · **Prossima:** 2026-12-25
- **Esiti:** 2026-11-25 ❌ lezione · 2026-12-18 ◐ quotidiano (settore 1: «il sistema non riconosce il fs»; con il disegno: blocco sui settori 1–8, a cavallo di due pezzi ✅; read-modify-write con l'esempio del quaderno; 2048 × 512 = 1048576 ✅, ma non riconosciuto come 1 MiB né il perché, spiegato)
- **Forme usate:** verifica in `/sys` (2026-11-25); aperta, partizione al settore 1 contro 2048 e conto 2048 × 512, con disegno dei pezzi fisici (2026-12-18)

#### Dispositivo contro formato (`fdisk` contro `mkfs`, `mkswap`, `pvcreate`)
- **Fonte:** [resoconto 01/12](../resoconti-chat/2026-12-01-esercitazioni-step5-7.md)
- **Livello:** 0 · **Prossima:** 2026-12-08
- **Esiti:** 2026-12-01 ◐ lezione
- **Forme usate:** riepilogo di Anaconda (2026-12-01)

#### Partizioni primarie, estese e logiche (MBR) contro volumi logici (LVM)
- **Fonte:** [resoconto 01/12](../resoconti-chat/2026-12-01-esercitazioni-step5-7.md)
- **Livello:** 0 · **Prossima:** 2026-12-08
- **Esiti:** 2026-12-01 ❌ lezione
- **Forme usate:** installer Debian (2026-12-01)

#### Cosa contiene `/boot` (kernel, initramfs, GRUB) e cosa no (la tabella delle partizioni)
- **Fonte:** [resoconto 01/12](../resoconti-chat/2026-12-01-esercitazioni-step5-7.md)
- **Livello:** 0 · **Prossima:** 2026-12-08
- **Esiti:** 2026-12-01 ◐ lezione
- **Forme usate:** scelta dei PV nell'installer Debian (2026-12-01)

### Installazione, pacchetti, documentazione

#### ISO minimal/netinst e scelta del software nell'installer
- **Fonte:** [resoconto 01/12](../resoconti-chat/2026-12-01-esercitazioni-step5-7.md)
- **Livello:** 0 · **Prossima:** 2026-12-08
- **Esiti:** 2026-12-01 ◐ lezione
- **Forme usate:** scelta della ISO (2026-12-01)

#### `dnf provides` (quale pacchetto fornisce un file)
- **Fonte:** [test d'ingresso](../test/2026-11-16-test-ingresso-settimana-6.md) D10
- **Livello:** 0 · **Prossima:** 2026-12-17
- **Esiti:** 2026-11-16 ◐ lezione · 2026-12-10 ◐ quotidiano («non so»; poi `dnf check --provides`; dopo due indizi `dnf provides semanage`)
- **Forme usate:** `/usr/share/man/man7/inode.7.gz` (2026-11-16); aperta, `semanage` con `command not found` (2026-12-10)

#### `rpm -qc` e `rpm -qf`: Apache diviso in più pacchetti (`httpd.conf` sta in `httpd-core`)
- **Fonte:** [resoconto 10/12](../resoconti-chat/2026-12-10-esercitazioni-step5.md)
- **Livello:** 1 · **Prossima:** 2026-12-28
- **Esiti:** 2026-12-10 ❌ lezione (previsto `httpd.conf` nell'elenco di `rpm -qc httpd`) · 2026-12-14 ✅ quotidiano
- **Forme usate:** previsione dell'elenco di `rpm -qc httpd` (2026-12-10); crocette, perché `httpd.conf` non compare (2026-12-14)

#### Sezioni del manuale; `-S`/`MANSECT` contro `-M`/`MANPATH`
- **Fonte:** [test d'ingresso](../test/2026-11-16-test-ingresso-settimana-6.md) D9 · [resoconto 07/12](../resoconti-chat/2026-12-07-lab-scripting-01.md)
- **Livello:** 0 · **Prossima:** 2026-12-22
- **Esiti:** 2026-11-16 ◐ lezione · 2026-12-15 ◐ quotidiano (ordine «in `man bash`» e comando `passwd` «in sezione 8»; dopo l'indizio su `man man`: `man 5 passwd`)
- **Forme usate:** aperta (2026-11-16); sezioni dei risultati di `apropos hostname` (2026-12-07); aperta, aprire `passwd(5)` e perché `man passwd` dà la 1 (2026-12-15)

#### `apropos`: cerca nelle descrizioni, non vede i builtin, con più parole ne basta una
- **Fonte:** [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), P0 D7 e P1 · [resoconto 27/11](../resoconti-chat/2026-11-27-lab-scripting-01.md) · [resoconto 07/12](../resoconti-chat/2026-12-07-lab-scripting-01.md)
- **Livello:** 2 · **Prossima:** 2027-01-27
- **Esiti:** 2026-11-27 ❌ lezione · 2026-12-07 ❌ lezione · 2026-12-24 ✅ quotidiano · 2026-12-28 ✅ quotidiano
- **Forme usate:** ricerca di `export` (2026-11-27), `apropos cpu core | grep cpu` (2026-12-07); aperta, risultati di `apropos partition table` e parola presente solo nel testo della pagina (2026-12-24); crocette, pagine con entrambe le parole (`-a`) (2026-12-28)

#### Ricerca in `less` (`/` in avanti, `?` all'indietro, `n`)
- **Fonte:** [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), P1 D24
- **Livello:** 0 · **Prossima:** 2026-12-14
- **Esiti:** 2026-12-07 ❌ lezione
- **Forme usate:** cercare `FIELD_LIST` in `man df` (2026-12-07)

#### Archivi e compressione (compressione ≠ crittografia; `tar` copia i metadati, non gli inode)
- **Fonte:** [test d'ingresso](../test/2026-11-16-test-ingresso-settimana-6.md) D7
- **Livello:** 1 · **Prossima:** 2026-12-24
- **Esiti:** 2026-11-16 ❌ lezione · 2026-12-10 ✅ quotidiano
- **Forme usate:** aperta su `backup.tar.gz` (2026-11-16); crocette, cosa fanno `tar` e `gzip` in `tar -czf` (2026-12-10)

### Utenti e password

#### `/etc/shadow` contiene hash, non password cifrate; `passwd` contro `chpasswd`
- **Fonte:** [test d'ingresso](../test/2026-11-16-test-ingresso-settimana-6.md) D8
- **Livello:** 1 · **Prossima:** 2026-12-28
- **Esiti:** 2026-11-16 ◐ lezione · 2026-12-14 ✅ quotidiano
- **Forme usate:** aperta (2026-11-16); crocette, «leggi la password di mario dal secondo campo» (2026-12-14)

#### `/etc/login.defs` vale solo per gli utenti creati dopo (`PASS_MAX_DAYS`, `PASS_WARN_AGE`)
- **Fonte:** [resoconto 14/12](../resoconti-chat/2026-12-14-esercitazioni-step6-7.md)
- **Livello:** 1 · **Prossima:** 2026-12-29
- **Esiti:** 2026-12-14 ◐ lezione («no» giusto, ma motivato con il conteggio dei giorni; capito vedendo 99999 in `/etc/shadow`) · 2026-12-15 ✅ quotidiano
- **Forme usate:** previsione, utente già esistente dopo la modifica del file (2026-12-14); crocette, `mario` con 99999 e `PASS_MAX_DAYS 60` (2026-12-15)

#### `chage`: `-d` (ultimo cambio) contro `-W` (preavviso)
- **Fonte:** [resoconto 14/12](../resoconti-chat/2026-12-14-esercitazioni-step6-7.md)
- **Livello:** 0 · **Prossima:** 2026-12-28
- **Esiti:** 2026-12-14 ❌ lezione (`chage -d 5` per impostare 5 giorni di preavviso; errore notato da solo, effetto previsto giusto) · 2026-12-15 ❌ quotidiano (scelto di nuovo `-d 10` per il preavviso) · 2026-12-21 ◐ quotidiano (`-d` = ultimo cambio ✅, `-W` ✅; «non potrà più entrare», dopo l'indizio su `-I`: entra e deve cambiarla)
- **Forme usate:** pratica su `test1`; aperta, effetto di `-d 5` con età massima 90 (2026-12-14); crocette, avviso 10 giorni prima per `luigi` (2026-12-15); trova l'errore, collega che lancia `chage -d 7 marco` per l'avviso (2026-12-21)

#### Il sale: stessa password, hash diversi
- **Fonte:** [resoconto 14/12](../resoconti-chat/2026-12-14-esercitazioni-step6-7.md)
- **Livello:** 0 · **Prossima:** 2026-12-29
- **Esiti:** 2026-12-14 ◐ lezione (previsto campo 2 uguale per password uguali; dopo l'indizio: il sale) · 2026-12-15 ◐ quotidiano («calcola l'hash con il sale», poi dopo l'indizio: sale preso dalla riga di `anna`, confronto con l'hash nel file) · 2026-12-22 ◐ settimanale (il sale leggibile risparmia all'attaccante di indovinarlo ✅; «se lo legge non serve a niente»; con il conto: 1 hash senza sale, 1000 con il sale ✅)
- **Forme usate:** previsione su cinque utenti con la stessa password (2026-12-14); aperta, i passi del login di `anna` con hash diverso da `bruno` (2026-12-15); aperta, lavoro di chi ruba `/etc/shadow` con 1000 utenti (2026-12-22)

#### Standard input di un comando senza pipe né `<`: il terminale
- **Fonte:** [resoconto 14/12](../resoconti-chat/2026-12-14-esercitazioni-step6-7.md)
- **Livello:** 0 · **Prossima:** 2026-12-22
- **Esiti:** 2026-12-14 ◐ lezione (proposto `awk | chpasswd`; capito con `wc -l` da solo e `Ctrl+D`) · 2026-12-15 ◐ quotidiano (stdin dal terminale giusto; password del modo `echo … |` «nei file temporanei», poi dopo l'indizio: nella cronologia, `~/.bash_history`)
- **Forme usate:** pratica con `chpasswd` (2026-12-14); aperta, `echo 'anna:…' | sudo chpasswd` contro `sudo chpasswd` da tastiera (2026-12-15)

#### `ssh-agent`: chiave sbloccata in memoria, non sul disco
- **Fonte:** [resoconto 14/12](../resoconti-chat/2026-12-14-esercitazioni-step6-7.md)
- **Livello:** 0 · **Prossima:** 2026-12-29
- **Esiti:** 2026-12-14 ❌ lezione («non lo so» su cosa succede dopo il riavvio) · 2026-12-22 ◐ settimanale (scelto «la chiave privata è persa»; errore di lettura, avrebbe detto la giusta: contata a metà su richiesta)
- **Forme usate:** previsione, `ssh` dopo `ssh-add` e riavvio del Mac (2026-12-14); crocette, riavvio dopo `ssh-add` (2026-12-22)

#### `chmod +x` contro `chmod u+x` (chi riceve il permesso)
- **Fonte:** [resoconto 14/12](../resoconti-chat/2026-12-14-esercitazioni-step6-7.md)
- **Livello:** 0 · **Prossima:** 2026-12-22
- **Esiti:** 2026-12-14 ◐ lezione (`+x` per dare l'esecuzione al solo proprietario; errore spiegato bene dopo l'indizio) · 2026-12-15 ❌ quotidiano (scelto `-rwxr--r--`; dubbio su cosa toglie la `umask`)
- **Forme usate:** pratica su `foo.log` (2026-12-14); crocette, `chmod +x` con `umask 0022` (2026-12-15)

#### Directory: la `x` serve per attraversare, la `r` per elencare
- **Fonte:** [resoconto 14/12](../resoconti-chat/2026-12-14-esercitazioni-step6-7.md)
- **Livello:** 1 · **Prossima:** 2026-12-29
- **Esiti:** 2026-12-14 ◐ lezione (previsione giusta, motivata con la `r` mancante sulla home invece della `x`; poi, con la sola `x`, invertiti `ls` e `cat`, giusto dopo la tabella) · 2026-12-15 ✅ quotidiano
- **Forme usate:** previsione, `cat` di un file leggibile dentro una home `drwx------` (2026-12-14); crocette, `/srv/dati` con `drwxr-x--x` (2026-12-15)

#### Dimensione di un dispositivo: `lsblk`, non `du`
- **Fonte:** [resoconto 14/12](../resoconti-chat/2026-12-14-esercitazioni-step6-7.md)
- **Livello:** 1 · **Prossima:** 2027-01-05
- **Esiti:** 2026-12-14 ❌ lezione (`/dev/sda1` di 0 byte previsto giusto; «la memoria del dispositivo si controlla con `du`») · 2026-12-22 ✅ settimanale
- **Forme usate:** previsione, `stat /dev/sda1` (2026-12-14); crocette, quale comando per la dimensione di `/dev/sda1` (2026-12-22)

#### Cancellare un file dipende dalla `w` (e `x`) sulla directory, non dai permessi del file
- **Fonte:** [resoconto 14/12](../resoconti-chat/2026-12-14-esercitazioni-step6-7.md)
- **Livello:** 1 · **Prossima:** 2027-01-05
- **Esiti:** 2026-12-14 ◐ lezione (caso giusto, ma «perché root ignora i permessi»: confuso il proprietario del file con chi esegue `rm`) · 2026-12-22 ✅ settimanale
- **Forme usate:** confronto, file di root in directory propria contro file proprio in directory senza `w` (2026-12-14); crocette, chi cancella `nota.txt` di root in una directory di `anna` (2026-12-22)

#### `ls -lt`, `-lu`, `-ltu` e la riga `totale`
- **Fonte:** [resoconto 14/12](../resoconti-chat/2026-12-14-esercitazioni-step6-7.md)
- **Livello:** 1 · **Prossima:** 2026-12-29
- **Esiti:** 2026-12-14 ◐ lezione («`-lt` ordina per nome»: è `-lu`; `head -n 5` conta anche `totale`; giusto dopo l'esempio con `seq`) · 2026-12-15 ✅ quotidiano
- **Forme usate:** pratica, i 5 file più recenti (2026-12-14); crocette, data usata da `ls -t` (2026-12-15)

#### Git conserva solo «eseguibile sì o no» (`100644`/`100755`); al `clone` decide la `umask`
- **Fonte:** [resoconto 16/12](../resoconti-chat/2026-12-16-step8-scmirroring.md) · ripasso 2026-12-17
- **Livello:** 1 · **Prossima:** 2027-01-01
- **Esiti:** 2026-12-17 ◐ quotidiano (previsto che arrivasse il `700` del Mac, poi `400` e `100`; ricavato `755` dopo gli indizi su `100755` e sulla `umask`) · 2026-12-18 ✅ quotidiano
- **Forme usate:** aperta, `chmod 700` sul Mac e `git clone` sulla VM (2026-12-17); crocette, file `640` sul Mac e `umask 0002` sulla VM (2026-12-18)

#### Permessi in ottale: `r` = 4, `w` = 2, `x` = 1
- **Fonte:** ripasso 2026-12-17
- **Livello:** 0 · **Prossima:** 2026-12-24
- **Esiti:** 2026-12-17 ❌ quotidiano («solo la `x` al proprietario» scritto `400`, pensando che 4 fosse la `x`)
- **Forme usate:** dentro l'aperta su Git e `umask` (2026-12-17)

#### `find`: punti di partenza prima dell'espressione, apici sul modello, `-o` tra due test
- **Fonte:** [resoconto 15/12](../resoconti-chat/2026-12-15-esercitazioni-step7.md)
- **Livello:** 0 · **Prossima:** 2026-12-22
- **Esiti:** 2026-12-15 ❌ lezione (`find / *.log` senza test; `-iname` prima del percorso; `-o *.html` senza test; `'*.htm[l]+'` come regex)
- **Forme usate:** es. 11 e 12 di `15-soluzioni.pdf` (2026-12-15)

#### `find -size`: unità in MiB, arrotondamento per eccesso, `c` e `b`
- **Fonte:** [resoconto 15/12](../resoconti-chat/2026-12-15-esercitazioni-step7.md)
- **Livello:** 0 · **Prossima:** 2026-12-29
- **Esiti:** 2026-12-15 ❌ lezione (`-1Mb`; previsto che `-size 1M` non trovasse un file da 500 KiB) · 2026-12-22 ◐ quotidiano (arrotondamento sì, ma «al più vicino»; con le scatole da 1 MiB: per eccesso, 1)
- **Forme usate:** previsione con `truncate` 500K e 5M (2026-12-15); aperta, perché `-size -1M` non trova un file da 500 KiB (2026-12-22)

#### `awk`: `NR` (righe) contro `NF` (campi); `sort` crescente di default
- **Fonte:** [resoconto 15/12](../resoconti-chat/2026-12-15-esercitazioni-step7.md)
- **Livello:** 1 · **Prossima:** 2027-01-05
- **Esiti:** 2026-12-15 ❌ lezione (`$NR` per l'ultimo campo; `sort -g` senza `-r` per la top ten) · 2026-12-22 ✅ settimanale
- **Forme usate:** es. 14 di `15-soluzioni.pdf` (2026-12-15); previsione, `NR, NF`, `$NF` e `$NR` su due righe (2026-12-22)

#### `/proc` è un file system virtuale (`/proc/kcore` non occupa disco)
- **Fonte:** [resoconto 15/12](../resoconti-chat/2026-12-15-esercitazioni-step7.md)
- **Livello:** 0 · **Prossima:** 2026-12-22
- **Esiti:** 2026-12-15 ◐ lezione («è un processo»; poi FSTYPE `proc` con `findmnt`)
- **Forme usate:** aperta su `/proc/kcore` da 128 TiB (2026-12-15)

### Hardware e unità

#### CPU logiche (socket × core × thread)
- **Fonte:** [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), P1 D21
- **Livello:** 1 · **Prossima:** 2026-12-29
- **Esiti:** 2026-12-07 ❌ lezione · 2026-12-15 ✅ quotidiano
- **Forme usate:** aperta su `lscpu`; calcolo 2 × 12 × 2 (2026-12-07); calcolo 1 × 6 × 2 (2026-12-15)

#### Prefissi binari e decimali (KiB/MiB contro kB/MB)
- **Fonte:** [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), P1 D22
- **Livello:** 0 · **Prossima:** 2026-12-29
- **Esiti:** 2026-12-07 ❌ lezione · 2026-12-14 ❌ quotidiano (differenza attribuita al file system su disco vuoto; unità invertite; 1 GB = «1000 byte»; calcolo chiesto) · 2026-12-22 ◐ settimanale (fattori 1000 e 1024 e confronto giusti, scritti come numero di byte; con la scala delle unità: 1 GB = 10^9)
- **Forme usate:** aperta «perché /1024 e non /1000» (2026-12-07); aperta, disco «500 GB» che `lsblk` mostra 465,8G (2026-12-14); aperta, byte in 1 GB e in 1 GiB (2026-12-22)

### Rete

#### Vedere l'indirizzo IP su Linux (`ip`, non `ipconfig` di Windows)
- **Fonte:** [resoconto 10/12](../resoconti-chat/2026-12-10-esercitazioni-step5.md)
- **Livello:** 0 · **Prossima:** 2026-12-17
- **Esiti:** 2026-12-10 ❌ lezione (proposto `ipconfig`)
- **Forme usate:** aperta «come scopri l'IP che la rete con NAT ha dato alla VM» (2026-12-10)

#### Firewall che rifiuta: `No route to host`, non `Connection refused`
- **Fonte:** [resoconto 10/12](../resoconti-chat/2026-12-10-esercitazioni-step5.md)
- **Livello:** 0 · **Prossima:** 2027-01-04
- **Esiti:** 2026-12-10 ❌ lezione (previsto `Connection refused` con `httpd` in ascolto e `firewalld` di default; vero: `Nessun instradamento per l'host`) · 2026-12-14 ✅ quotidiano · 2026-12-28 ❌ lezione (pagina irraggiungibile dal Mac con `httpd` attivo: «`index.html` nella posizione sbagliata?»; dal Mac il rifiuto appare come `Connection refused`)
- **Forme usate:** previsione, `curl http://10.0.2.15` dalla Debian prima di aprire la porta 80 (2026-12-10); crocette, porta 8080 senza processo né regola: il firewall decide prima del socket (2026-12-14); diagnosi, `curl` dal Mac e da dentro la VM (2026-12-28)

#### VirtualBox: NAT (un router per VM) contro Rete con NAT (router condiviso); inoltro di porta = voce fissa nella tabella NAT
- **Fonte:** [resoconto 10/12](../resoconti-chat/2026-12-10-esercitazioni-step5.md)
- **Livello:** 1 · **Prossima:** 2027-01-04
- **Esiti:** 2026-12-14 ◐ quotidiano (prima «in NAT semplice non escono su internet»; dopo l'indizio su `10.0.2.15` uguale per tutte: un router per VM; inoltro: «non so», poi dopo la spiegazione della tabella NAT: nessuna voce per le connessioni da fuori) · 2026-12-18 ❌ lezione («la VM esce su internet con il port forwarding») · 2026-12-21 ✅ quotidiano (uscita per traduzione, inoltro solo in entrata)
- **Forme usate:** aperta, perché le VM non si vedono in NAT e perché dal Mac serve l'inoltro (2026-12-14); crocette, `curl` dalla VM e regola «Mac 2222 → VM 22» (2026-12-21)

#### Rete NAT di VirtualBox irraggiungibile dal Mac (non ne è membro); host-only: Mac (`vboxnet0`) e VM nella stessa rete
- **Fonte:** [resoconto 18/12](../resoconti-chat/2026-12-18-lab-track1vagrant.md)
- **Livello:** 0 · **Prossima:** 2026-12-28
- **Esiti:** 2026-12-21 ◐ quotidiano (prima «servono le tabelle NAT configurate» e «con host-only cambia protocollo»; dopo l'indizio del router di casa: il Mac non è nella rete; membri della host-only «Mac e vbox», precisato: Mac e VM)
- **Forme usate:** aperta, `ping 10.0.2.15` dal Mac e cosa cambia con la host-only (2026-12-21)

#### Porta chiusa (SYN → RST, subito) contro filtrata con DROP (nessuna risposta, timeout)
- **Fonte:** [resoconto 10/12](../resoconti-chat/2026-12-10-esercitazioni-step5.md) · [Capitolo 16](../libro/16-fondamenti-networking.md)
- **Livello:** 0 · **Prossima:** 2027-01-05
- **Esiti:** 2026-12-14 ◐ quotidiano (prima solo «A dà errore, B niente»; «non so i termini» SYN/ACK/RST; poi SYN → RST, timeout, conto delle 65535 porte giusto) · 2026-12-22 ❌ settimanale (scelto DROP per un `Connection refused` immediato; indeciso con la giusta) · 2026-12-29 ◐ quotidiano (B, nessuna risposta: ✅; A «blocco firewall», poi «nessun servizio in ascolto»; che risponda il kernel con RST detto da Claude)
- **Forme usate:** aperta, bersaglio senza processo contro bersaglio con DROP e tempo dello scanner (2026-12-14); crocette, spiegare un `Connection refused` immediato (2026-12-22); aperta, due `curl`, uno rifiutato subito e uno in timeout (2026-12-29)

#### Leggere `inet 10.0.2.15/24 … dynamic` in `ip address` (maschera, DHCP e lease)
- **Fonte:** [resoconto 10/12](../resoconti-chat/2026-12-10-esercitazioni-step5.md)
- **Livello:** 1 · **Prossima:** 2026-12-28
- **Esiti:** 2026-12-14 ✅ quotidiano
- **Forme usate:** crocette, significato di `/24` e `dynamic` (2026-12-14)

#### `firewalld`: aprire un servizio (`--add-service`) contro inoltrare una porta (`--add-forward-port`)
- **Fonte:** [resoconto 10/12](../resoconti-chat/2026-12-10-esercitazioni-step5.md)
- **Livello:** 0 · **Prossima:** 2027-01-04
- **Esiti:** 2026-12-10 ❌ lezione (scelto `--add-forward-port` per aprire l'HTTP) · 2026-12-17 ◐ quotidiano (cosa aggiungere giusto; il perché dopo l'indizio sulla 2222 → 22) · 2026-12-28 ❌ lezione (`--permanent httpd`, poi `--newservice=httpd`; giusta dopo gli indizi; effetto del solo `--permanent` ✅)
- **Forme usate:** aperta «quale servizio aggiungi e come lo rendi permanente» (2026-12-10); aperta a distanza, perché non `--add-forward-port=port=80…:toport=80` (2026-12-17); pratica, aprire il web nel provisioner (2026-12-28)

#### `firewall-cmd --list-services` non mostra le porte aperte con `--add-port`
- **Fonte:** [resoconto 10/12](../resoconti-chat/2026-12-10-esercitazioni-step5.md)
- **Livello:** 1 · **Prossima:** 2026-12-28
- **Esiti:** 2026-12-10 ❌ lezione (spiegato con «qui vediamo solo UDP»: `ssh` e `cockpit` sono TCP; le porte stanno in `--list-ports`) · 2026-12-14 ✅ quotidiano
- **Forme usate:** aperta «perché la 80 passa se `http` non è nell'elenco» (2026-12-10); crocette, `--add-port=80/tcp` poi `--list-services` (2026-12-14)

### Servizi (systemd)

#### `systemctl enable` non avvia il servizio (abilitare ≠ avviare)
- **Fonte:** [resoconto 10/12](../resoconti-chat/2026-12-10-esercitazioni-step5.md)
- **Livello:** 1 · **Prossima:** 2027-01-07
- **Esiti:** 2026-12-10 ✅ lezione (previsto «inactive») · 2026-12-14 ❌ quotidiano (scelto `active`, `enabled` dopo il solo `enable`) · 2026-12-18 ◐ quotidiano («cambia la porta 80»; boot «controlla i servizi abilitati»; previsti file di configurazione in `.wants/`, sono link simbolici; poi verso invertito: `enable` «crea l'unit file e aggiunge `WantedBy`», invece lo legge e crea il link) · 2026-12-24 ✅ quotidiano (segnata d per errore di lettura, intendeva b: contata giusta su richiesta)
- **Forme usate:** previsione di `systemctl status` dopo `enable` (2026-12-10); crocette, `is-active` e `is-enabled` dopo il solo `enable` (2026-12-14); aperta, cosa cambia sul disco con `enable` ed esperimento `ls -l multi-user.target.wants/` con `sshd` (2026-12-18); crocette, `curl` prima e dopo un riavvio con il solo `enable` (2026-12-24)

### Vagrant

#### Il provisioner deve finire: un programma che resta acceso è un servizio di systemd
- **Fonte:** [track1Vagrant 05](../../studio/lezioni/track1Vagrant/05-ping-pong.md), P1
- **Livello:** 0 · **Prossima:** 2027-01-05
- **Esiti:** 2026-12-29 ❌ lezione (ciclo infinito nel provisioner: «da zero funziona»; poi `bash ~/pingpong.sh` in fondo allo script; il motivo spiegato giusto alla seconda domanda)
- **Forme usate:** previsione, `while true` in `provision.sh` (2026-12-29)

#### Provisioner `file`: percorso completo di destinazione, utente `vagrant`, ordine dei provisioner
- **Fonte:** [track1Vagrant 05](../../studio/lezioni/track1Vagrant/05-ping-pong.md), P1
- **Livello:** 0 · **Prossima:** 2027-01-05
- **Esiti:** 2026-12-29 ❌ lezione (destinazione `~`; destinazione in `/etc/systemd/system`; `file` scritto dopo `shell`)
- **Forme usate:** pratica, portare script e servizio nei nodi (2026-12-29)

#### Etichetta SELinux dopo `mv` dalla home: il servizio non legge il file, `restorecon` la ripristina
- **Fonte:** [track1Vagrant 05](../../studio/lezioni/track1Vagrant/05-ping-pong.md), P1
- **Livello:** 0 · **Prossima:** 2027-01-05
- **Esiti:** 2026-12-29 ❌ lezione (`Unit file does not exist` attribuito alla mancanza del file; «dimmi tu»)
- **Forme usate:** diagnosi di `systemctl enable` (2026-12-29)

#### `docker run` crea sempre un container nuovo; un container fermo resta e occupa il suo nome (`docker start` per riaccenderlo)
- **Fonte:** [track1Vagrant 03](../../studio/lezioni/track1Vagrant/03-docker.md), P0
- **Livello:** 1 · **Prossima:** 2027-01-12
- **Esiti:** 2026-12-28 ❌ lezione (previsti 0 o 1 container invece di 2; con `--name` uguale «riparte il container fermo») · 2026-12-29 ✅ quotidiano
- **Forme usate:** previsione, `docker ps -a` dopo `run` e `run --rm`; previsione, `run --name eco` due volte (2026-12-28); crocette, `run --name web` dopo `stop` (2026-12-29)

#### `$USER` in uno script lanciato da `root` è `root`, non l'utente della macchina
- **Fonte:** [track1Vagrant 03](../../studio/lezioni/track1Vagrant/03-docker.md), P1
- **Livello:** 1 · **Prossima:** 2027-01-12
- **Esiti:** 2026-12-28 ❌ lezione (`usermod -aG docker $USER` nel provisioner, anche dopo la domanda) · 2026-12-29 ✅ quotidiano
- **Forme usate:** pratica, aggiungere l'utente al gruppo `docker` (2026-12-28); crocette, `usermod` nel provisioner e `docker ps` (2026-12-29)

#### NAT (collegamento), HTTP (protocollo), `httpd` (programma): tre piani diversi
- **Fonte:** [track1Vagrant 02](../../studio/lezioni/track1Vagrant/02-devops-everywhere.md), P1
- **Livello:** 0 · **Prossima:** 2027-01-04
- **Esiti:** 2026-12-28 ❌ lezione («non avevamo detto che bastava il NAT?» davanti a `localhost:8080/git/`; poi distinto da solo «la scheda di rete» da «il protocollo»)
- **Forme usate:** discussione sull'indirizzo della pagina (2026-12-28)

#### Il provisioner parte alla creazione della macchina (o su richiesta), non a ogni riavvio
- **Fonte:** [track1Vagrant 01](../../studio/lezioni/track1Vagrant/01-vagrant.md), P3 D7
- **Livello:** 0 · **Prossima:** 2027-01-05
- **Esiti:** 2026-12-28 ◐ lezione (`reload`: inoltro sì, script no ✅; «magari solo al restart totale della macchina») · 2026-12-29 ❌ quotidiano (scelto «lo script gira, perché il file è cambiato»)
- **Forme usate:** previsione, `vagrant reload` con inoltro e provisioner nuovi (2026-12-28); crocette, `provision.sh` modificato e `vagrant up` a VM spenta (2026-12-29)

#### Vagrant si ferma al primo passo che fallisce: il rimedio va prima (box), non nel provisioner
- **Fonte:** [track1Vagrant 01](../../studio/lezioni/track1Vagrant/01-vagrant.md), P4 D1–D2
- **Livello:** 1 · **Prossima:** 2027-01-12
- **Esiti:** 2026-12-28 ❌ lezione (passo del guasto ✅; «installare le Guest Additions in `provision.sh` funzionerebbe»; «lo script non parte perché manca la cartella condivisa») · 2026-12-29 ✅ quotidiano
- **Forme usate:** previsione, `destroy` e `up` senza Guest Additions; aperta, dove mettere il rimedio (2026-12-28); aperta, box senza Guest Additions con `/vagrant` spenta (2026-12-29)

#### Una prova vale solo se dà un risultato diverso quando lo script non funziona (un `echo` finale non basta)
- **Fonte:** [track1Vagrant 01](../../studio/lezioni/track1Vagrant/01-vagrant.md), P3 D9
- **Livello:** 0 · **Prossima:** 2027-01-04
- **Esiti:** 2026-12-28 ◐ lezione (proposto un `echo` in fondo allo script; previsto che esce anche se la scrittura fallisce ✅; pagina diversa prima e dopo con gli indizi)
- **Forme usate:** aperta, dimostrare chi ha scritto la pagina; previsione, `echo` dopo una redirezione fallita (2026-12-28)

#### `sudo comando > file`: la redirezione la apre la shell, non `sudo`
- **Fonte:** [track1Vagrant 01](../../studio/lezioni/track1Vagrant/01-vagrant.md), P3
- **Livello:** 1 · **Prossima:** 2027-01-07
- **Esiti:** 2026-12-22 ❌ lezione (`sudo echo … >`: permesso negato; poi `> sudo /var/…`, file chiamato `sudo`; previsto giusto che nel provisioner funziona) · 2026-12-24 ✅ quotidiano
- **Forme usate:** pratica, creare `/var/www/html/index.html` (2026-12-22); crocette, perché `sudo echo … >` dà `Permission denied` (2026-12-24)

#### Servizio acceso senza pagina: `403` da `httpd`, non `Connection refused`
- **Fonte:** [track1Vagrant 01](../../studio/lezioni/track1Vagrant/01-vagrant.md), P3
- **Livello:** 0 · **Prossima:** 2027-01-05
- **Esiti:** 2026-12-22 ❌ lezione («non risponde, non c'è nessun servizio»; smentito da `curl -I`) · 2026-12-24 ❌ quotidiano (scelto «`httpd` è fermo, risponde il kernel») · 2026-12-28 ❌ quotidiano (servizio fermo: scelto `403`; giusta: `Connection refused`) · 2026-12-28 ❌ lezione (`httpd` non installato per mancanza di rete: previsto `403`) · 2026-12-29 ❌ quotidiano (container fermo dopo il riavvio: scelto `404`; giusta: `Connection refused`)
- **Forme usate:** previsione, `curl -I` con `httpd` attivo e cartella vuota (2026-12-22); crocette, cosa si conclude da un `403` (2026-12-24); crocette, `curl` dal Mac dopo `systemctl stop httpd` con la pagina sul disco (2026-12-28); aperta, `vagrant up` senza internet: cosa risponde la prova (2026-12-28); crocette, `curl` a un container non riacceso (2026-12-29)

#### Una VM nuova ha solo ciò che sta nella box o nel `Vagrantfile` (il lavoro a mano si perde con `destroy`)
- **Fonte:** [track1Vagrant 01](../../studio/lezioni/track1Vagrant/01-vagrant.md), P2 D7
- **Livello:** 1 · **Prossima:** 2027-01-04
- **Esiti:** 2026-12-22 ❌ lezione («non funziona niente, manca la box»; poi anche il ping «no»; giusto dopo lo schema) · 2026-12-24 ✅ quotidiano · 2026-12-28 ◐ lezione (elenco del lavoro a mano incompleto, completato con la cronologia; al collega con una box impacchettata in casa «non mancherebbe niente»)
- **Forme usate:** aperta, cosa funziona dopo `destroy` e `up` o sul Mac di un collega (2026-12-22); crocette, indirizzo e `httpd` dopo `destroy` e `up` (2026-12-24); pratica, elencare ciò che il progetto non descrive (2026-12-28)

#### `/vagrant`: il modulo `vboxsf` nel kernel della VM (Guest Additions) e il `mount` fatto da Vagrant sono due passi
- **Fonte:** [track1Vagrant 01](../../studio/lezioni/track1Vagrant/01-vagrant.md), P2 D3, D5
- **Livello:** 1 · **Prossima:** 2027-01-07
- **Esiti:** 2026-12-22 ❌ lezione («andavano avviate, c'entrano kernel e RAM»: i moduli erano già caricati, mancava il `mount`) · 2026-12-24 ✅ quotidiano
- **Forme usate:** aperta, perché è servito il `reload` (2026-12-22); crocette, `lsmod` mostra `vboxsf` e `findmnt` è vuoto (2026-12-24)

#### `kernel-devel` deve combaciare con `uname -r`: versioni a confronto, si aggiorna il kernel e si riavvia
- **Fonte:** [track1Vagrant 01](../../studio/lezioni/track1Vagrant/01-vagrant.md), P2, D4
- **Livello:** 1 · **Prossima:** 2027-01-07
- **Esiti:** 2026-12-22 ❌ lezione («abbassare la versione del kernel»; poi giusto, e previsto che serve il riavvio) · 2026-12-24 ✅ quotidiano (riavvio non detto nella prima risposta, domanda letta di fretta; detto dopo l'indizio su `uname -r`: contata giusta su richiesta)
- **Forme usate:** confronto fra `uname -r` e `dnf list --showduplicates` (2026-12-22); aperta, perché non bastava `kernel-devel` 741 con il kernel 687 in esecuzione e quali passi prima di compilare (2026-12-24)

#### `Vagrantfile`: `=` per assegnare (`box`), niente `=` per un'azione (`network`, `synced_folder`)
- **Fonte:** [track1Vagrant 01](../../studio/lezioni/track1Vagrant/01-vagrant.md), P2
- **Livello:** 1 · **Prossima:** 2027-01-11
- **Esiti:** 2026-12-22 ❌ lezione (`config.vm.network = …`: `unexpected label`; corretto da solo) · 2026-12-28 ✅ quotidiano (imprecisione: «perché ci sono più argomenti»; conta che è un'azione, non il numero)
- **Forme usate:** pratica (2026-12-22); trova l'errore, `synced_folder =` (2026-12-28)

#### Architettura: `x86_64`/`amd64` contro `aarch64`/`arm64` (entrambe a 64 bit)
- **Fonte:** [track1Vagrant 01](../../studio/lezioni/track1Vagrant/01-vagrant.md), P2
- **Livello:** 1 · **Prossima:** 2027-01-11
- **Esiti:** 2026-12-22 ◐ lezione (scelto l'installatore `arm64`; poi giusto, ma motivato con «64 bit») · 2026-12-24 ◐ quotidiano (serve il chip giusto, il nome è il tipo ✅; 64 bit = «potenza»; con il paragone parole/lingua: 64 bit è la lunghezza, il nome la lingua ✅) · 2026-12-28 ✅ quotidiano
- **Forme usate:** scelta fra i due installatori delle Guest Additions (2026-12-22); aperta, perché l'installatore `arm64` non va su `x86_64` e cosa dicono «64 bit» e il nome (2026-12-24); crocette, programma `x86_64` in una VM `aarch64` (2026-12-28)

#### La `x` fa partire un programma; ciò che può scrivere dipende dall'utente (`sudo`)
- **Fonte:** [track1Vagrant 01](../../studio/lezioni/track1Vagrant/01-vagrant.md), P2
- **Livello:** 1 · **Prossima:** 2027-01-11
- **Esiti:** 2026-12-22 ◐ lezione («i permessi ci sono, c'è la `x`»; l'installatore si è fermato senza root) · 2026-12-28 ✅ quotidiano (anche il codice di uscita diverso da 0)
- **Forme usate:** pratica, `VBoxLinuxAdditions.run` (2026-12-22); aperta, `installa.sh` lanciato da `rocky` che scrive in `/usr/local` (2026-12-28)

#### `vagrant status` legge il `Vagrantfile` (e `.vagrant/`); `global-status` l'indice in `~/.vagrant.d`
- **Fonte:** [track1Vagrant 01](../../studio/lezioni/track1Vagrant/01-vagrant.md), P0 D2–D3
- **Livello:** 1 · **Prossima:** 2027-01-01
- **Esiti:** 2026-12-17 ❌ lezione («se Vagrant è attivo»; «cerca nei processi»; `global-status` «da `.vagrant/`») · 2026-12-18 ✅ quotidiano
- **Forme usate:** previsione dei sette comandi in una cartella vuota (2026-12-17); crocette, `vagrant status` in una cartella senza `Vagrantfile` (2026-12-18)

#### `.vagrant/` collega il progetto alla VM con l'UUID (file `id`); senza, `not created` e `vagrant up` crea una VM nuova (la vecchia resta orfana)
- **Fonte:** [track1Vagrant 01](../../studio/lezioni/track1Vagrant/01-vagrant.md), P1 D6 · [ripasso 18/12](2026-12.md) D7
- **Livello:** 0 · **Prossima:** 2026-12-25
- **Esiti:** 2026-12-18 ◐ quotidiano (`status` «errore», poi «spento»; `up` «ricrea i metadati»; 2 VM ✅; in `.vagrant/` solo «la chiave ssh»; con gli indizi: ambiente sì, VM no, `up` ne crea un'altra; file `id` e UUID spiegati su richiesta; esperimento con l'UUID modificato non lanciato: previsto `not created` ✅, e dal codice di Vagrant 2.4.9 un UUID scaduto fa cancellare `id`, la voce dell'indice e tutta `.vagrant/machines/default/virtualbox/`, chiave privata compresa)
- **Forme usate:** aperta, `.vagrant/` cancellata con la VM spenta: `status`, `up`, `VBoxManage list vms` (2026-12-18)

#### Box: disco già installato, stampo da copiare (non configurazione); salvata in `~/.vagrant.d/boxes`
- **Fonte:** [track1Vagrant 01](../../studio/lezioni/track1Vagrant/01-vagrant.md), P0 D1–D4
- **Livello:** 1 · **Prossima:** 2027-01-01
- **Esiti:** 2026-12-17 ◐ lezione («configurazione per installare più macchine con lo stesso disco»; perché in `~/.vagrant.d` ✅) · 2026-12-18 ✅ quotidiano
- **Forme usate:** previsione di `vagrant box list`; aperta, perché non nel progetto (2026-12-17); crocette, cos'è una box (contro configurazione, VM, `.vagrant/`) (2026-12-18)

#### `default` (nome della macchina per Vagrant) contro hostname (`config.vm.hostname`, quello del prompt)
- **Fonte:** [track1Vagrant 01](../../studio/lezioni/track1Vagrant/01-vagrant.md), P1 D4
- **Livello:** 1 · **Prossima:** 2027-01-01
- **Esiti:** 2026-12-17 ❌ lezione (previsto `default` nel prompt) · 2026-12-18 ✅ quotidiano
- **Forme usate:** previsione del prompt dopo `vagrant ssh` (2026-12-17); crocette, prompt dopo `vagrant ssh` con `config.vm.hostname` (2026-12-18)

#### `vagrant ssh` per entrare (non `login`/`powershell`); il correttore usa `vagrant ssh -c`
- **Fonte:** [track1Vagrant 01](../../studio/lezioni/track1Vagrant/01-vagrant.md), P1 D4–D5
- **Livello:** 0 · **Prossima:** 2027-01-04
- **Esiti:** 2026-12-17 ❌ lezione (`vagrant login`, `vagrant powershell`; hostname letto «dai metadati») · 2026-12-24 ◐ quotidiano (utente `rocky`, `127.0.0.1`, inoltro 2222 → 22 ✅; chiave SSH ✅ ma «criptata, impostata da noi»; pubblica nella VM e privata sul Mac ✅ dopo gli indizi, perché non detto) · 2026-12-28 ❌ quotidiano (`authorized_keys` creduto cifrato; giusta: contiene chiavi pubbliche, servono solo a verificare)
- **Forme usate:** quale comando; esperimento mentale con `hostnamectl` (2026-12-17); aperta, utente, indirizzo, porta e chiave usati da `vagrant ssh` (2026-12-24); crocette, un collega copia solo `authorized_keys` (2026-12-28)

#### `halt` (poweroff) / `suspend` (`saved`, RAM su disco, solo questo progetto) / `destroy` (resta la box)
- **Fonte:** [track1Vagrant 01](../../studio/lezioni/track1Vagrant/01-vagrant.md), P1 D7
- **Livello:** 1 · **Prossima:** 2027-01-01
- **Esiti:** 2026-12-17 ◐ lezione («`suspend` le spegne tutte»; stato `suspended` invece di `saved`) · 2026-12-18 ✅ quotidiano
- **Forme usate:** previsione dei tre comandi e del `vagrant up` dopo (2026-12-17); crocette, stato dopo `vagrant suspend` (2026-12-18)

### Git

#### `git clone` in una directory già piena dà errore: va eseguito solo se manca
- **Fonte:** [track1Vagrant 02](../../studio/lezioni/track1Vagrant/02-devops-everywhere.md), P1
- **Livello:** 0 · **Prossima:** 2027-01-05
- **Esiti:** 2026-12-28 ❌ lezione («non succede niente», «crea una nuova cartella»; rimedio con il controllo ✅) · 2026-12-29 ◐ quotidiano (stato dopo `halt` e `up` ✅; «con `vagrant provision` `httpd` riparte»; dopo l'indizio: `clone` dà errore e `set -e` ferma tutto ✅)
- **Forme usate:** previsione, secondo `vagrant provision` (2026-12-28); aperta, `set -e`, `clone` e `systemctl start` senza `enable` (2026-12-29)

#### `git branch` crea l'etichetta ma non sposta; le modifiche non committate seguono `git switch`
- **Fonte:** [Lezione gitPractice 01](../../studio/lezioni/gitPractice/01-merge-conflitti-storia.md), P1
- **Livello:** 1 · **Prossima:** 2027-01-05
- **Esiti:** 2026-12-21 ❌ lezione (modifica fatta «su `test1`» rimasta non committata su `master`; capito da solo con `git status` e il log) · 2026-12-22 ✅ quotidiano
- **Forme usate:** crocette, commit dopo `git branch prova` senza `switch` (2026-12-22)

#### Fast-forward: senza un commit su entrambi i rami non c'è biforcazione, né merge a tre vie, né conflitto
- **Fonte:** [Lezione gitPractice 01](../../studio/lezioni/gitPractice/01-merge-conflitti-storia.md), P1
- **Livello:** 0 · **Prossima:** 2027-01-04
- **Esiti:** 2026-12-21 ❌ lezione (due volte: commit solo su `test1`; poi `git commit` senza modifiche su `master`) · 2026-12-22 ❌ quotidiano (scelto «commit di merge con due genitori» con commit solo su `test`) · 2026-12-28 ◐ quotidiano (caso lineare: nessun conflitto ✅, `master` su `C` ✅; commit di merge nel caso biforcato ✅, ma solo dopo gli indizi sul conflitto)
- **Forme usate:** crocette, due commit su `test` e nessuno su `master` (2026-12-22); aperta, due grafi a confronto, lineare e biforcato (2026-12-28)

#### Merge a tre vie: riga per riga rispetto alla base; conflitto solo se entrambi i rami cambiano la stessa riga in modo diverso
- **Fonte:** [ripasso 28/12](2026-12.md) D9
- **Livello:** 0 · **Prossima:** 2027-01-04
- **Esiti:** 2026-12-28 ◐ quotidiano (rami biforcati = conflitto, anche con file diversi; poi `a.txt` «uno», come se vincesse `test`; `UNO` dopo la tabella, ma «perché è l'ultima modifica»: le date non contano)
- **Forme usate:** aperta, `D` e `C` su file diversi e tabella base/`master`/`test` (2026-12-28)

#### `HEAD` è la posizione attuale (il ramo corrente), non la base; marcatori: sopra il ramo corrente, sotto quello unito
- **Fonte:** [Lezione gitPractice 01](../../studio/lezioni/gitPractice/01-merge-conflitti-storia.md), P1, D1
- **Livello:** 1 · **Prossima:** 2027-01-05
- **Esiti:** 2026-12-21 ❌ lezione («`HEAD` è dove si trovava prima della biforcazione»; spiegato su richiesta) · 2026-12-22 ✅ quotidiano
- **Forme usate:** aperta, metà dei marcatori e perché `HEAD` (2026-12-21); crocette, provenienza di `porta=80` con merge da `devel` (2026-12-22)

#### Annullare un merge a metà: `git merge --abort` (non `git reset` da solo, che lascia i marcatori)
- **Fonte:** [Lezione gitPractice 01](../../studio/lezioni/gitPractice/01-merge-conflitti-storia.md), P1 D3
- **Livello:** 0 · **Prossima:** 2026-12-29
- **Esiti:** 2026-12-21 ◐ lezione («`git reset`», senza `--hard`; il comando era nell'output di `git status`) · 2026-12-22 ◐ quotidiano («un branch», «un `restore`»; con la domanda ridotta: marcatori nel file e nel commit; `--abort` con l'indizio sul nome)
- **Forme usate:** aperta, cambiare idea durante il conflitto (2026-12-21); aperta, stato di `note.txt` dopo `git reset` senza opzioni (2026-12-22)

#### `push --mirror` manda i riferimenti di chi lo lancia: dal clone porta i `refs/remotes/`; sorgente giusta un `clone --mirror`
- **Fonte:** [Lezione gitPractice 01](../../studio/lezioni/gitPractice/01-merge-conflitti-storia.md), PBonus
- **Livello:** 0 · **Prossima:** 2026-12-29
- **Esiti:** 2026-12-21 ❌ lezione (previsto «`devel` arriva come ramo, niente in più»; visto con `git ls-remote`) · 2026-12-22 ❌ quotidiano (scelto «solo `main`, senza traccia di `devel`»)
- **Forme usate:** previsione, `git push --mirror backup` da `pBonus` (2026-12-21); crocette, `push --mirror` da un clone normale (2026-12-22)

#### `fetch` va dal remote verso di me e sposta solo i promemoria `origin/…`
- **Fonte:** [Lezione gitPractice 01](../../studio/lezioni/gitPractice/01-merge-conflitti-storia.md), PBonus, D1 · `man git-remote` (`--mirror=fetch`)
- **Livello:** 1 · **Prossima:** 2027-01-05
- **Esiti:** 2026-12-21 ❌ lezione (`--mirror=fetch` pensato da `pBonus` verso il server) · 2026-12-21 ◐ lezione (`fetch` «cancellerebbe i nuovi dati») · 2026-12-22 ✅ quotidiano
- **Forme usate:** aperta, direzione di `--mirror=fetch`; aperta, commit nuovo sul server senza `fetch` (2026-12-21); crocette, `git fetch origin` dopo un commit del collega (2026-12-22)

#### Specchio: niente di più e niente di meno (rami cancellati e commit fatti solo sullo specchio spariscono)
- **Fonte:** [Lezione gitPractice 01](../../studio/lezioni/gitPractice/01-merge-conflitti-storia.md), PBonus, D2, D3
- **Livello:** 0 · **Prossima:** 2026-12-28
- **Esiti:** 2026-12-21 ◐ lezione (ramo cancellato: «rimane», poi con le righe `[deleted]`: cancellato; commit solo sullo specchio: si perde)
- **Forme usate:** aperta, ramo cancellato sul primo server; aperta, commit fatto solo sul secondo (2026-12-21)

#### Leggere la `SYNOPSIS`: `[ ]` facoltativo, `< >` segnaposto, `( | )` alternative
- **Fonte:** [Lezione gitPractice 01](../../studio/lezioni/gitPractice/01-merge-conflitti-storia.md), PBonus
- **Livello:** 0 · **Prossima:** 2026-12-28
- **Esiti:** 2026-12-21 ❌ lezione (`git remote add` con tutte le opzioni facoltative copiate)
- **Forme usate:** —

#### Commit che cambiano un file (`git log -- file`) contro commit che lo contengono (fotografia completa)
- **Fonte:** [Lezione gitPractice 01](../../studio/lezioni/gitPractice/01-merge-conflitti-storia.md), P2
- **Livello:** 0 · **Prossima:** 2026-12-29
- **Esiti:** 2026-12-21 ◐ lezione (prima solo i commit di `git log -- file`; con la domanda su `ca2d374`: cinque) · 2026-12-22 ◐ quotidiano (`git log -- a.txt`: «solo l'ultimo»; `git show HEAD:b.txt`: il messaggio `due`; giuste dopo l'indizio)
- **Forme usate:** aperta, quali commit contengono `credenziali.env` (2026-12-21); previsione, `git log --format=%s -- a.txt` e `git show HEAD:b.txt` (2026-12-22)

#### Riscrivere la storia: `filter-branch --index-filter … --tag-name-filter cat -- --all`, poi `refs/original`, reflog, `gc --prune=now`
- **Fonte:** [Lezione gitPractice 01](../../studio/lezioni/gitPractice/01-merge-conflitti-storia.md), P2
- **Livello:** 1 · **Prossima:** 2027-01-05
- **Esiti:** 2026-12-21 ❌ lezione (`refs/original` letti come nuovi; pulizia data su richiesta; `--tag-name-filter` senza comando) · 2026-12-22 ✅ quotidiano (ref vecchie e oggetti in `.git`; reflog aggiunto da Claude)
- **Forme usate:** aperta, perché `git show` stampa ancora la password dopo `filter-branch` (2026-12-22)

#### Hash a catena: il commit dipende da albero e genitore; riscrittura e push forzato
- **Fonte:** [Lezione gitPractice 01](../../studio/lezioni/gitPractice/01-merge-conflitti-storia.md), P2, D1–D3
- **Livello:** 0 · **Prossima:** 2026-12-28
- **Esiti:** 2026-12-21 ◐ lezione (genitore sì, albero no; `pull` di un clone vecchio; `--force` non trovato)
- **Forme usate:** aperta, perché cambia `ca2d374`; aperta, `pull` del collega; aperta, sostituire la storia su GitHub (2026-12-21)

#### Strategia (`-s`) contro opzione della strategia (`-X`): `-X theirs` vince solo nei conflitti, `-s ours` butta tutto l'altro ramo
- **Fonte:** [Lezione gitPractice 01](../../studio/lezioni/gitPractice/01-merge-conflitti-storia.md), P3
- **Livello:** 0 · **Prossima:** 2026-12-28
- **Esiti:** 2026-12-21 ❌ lezione (`-s ort` pensato per dare priorità; «strategia `theirs`»; ramo da unire dimenticato, poi `--into-name`)
- **Forme usate:** —

## Scripting

### Variabili, virgolette ed espansioni

#### Chi toglie le virgolette (*quote removal*)
- **Fonte:** [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), P0 D2
- **Livello:** 0 · **Prossima:** 2027-01-04
- **Esiti:** 2026-11-27 ❌ lezione · 2026-12-28 ◐ quotidiano (le toglie bash ✅, due argomenti ✅; virgolette con `\` pensate tolte anche loro, giusto dopo l'indizio)
- **Forme usate:** previsione, `echo \"ciao      mondo\"` (2026-11-27); previsione, `printf '[%s]\n' "ciao   mondo" \"ciao   mondo\"` (2026-12-28)

#### Espansione delle graffe: si combina solo dentro una parola; `{x..y..incr}` con il passo
- **Fonte:** [Lezione 13](../../studio/lezioni/scripting/13-espansioni.md), P0 D2
- **Livello:** 1 · **Prossima:** 2027-01-05
- **Esiti:** 2026-12-14 ❌ lezione (gruppi separati da spazio combinati come se fossero attaccati; `..3` letto come «torna indietro fino a 3») · 2026-12-22 ✅ settimanale
- **Forme usate:** previsione, `echo {1..10..3} {e..a}` (2026-12-14); previsione, `echo file{1..7..2} {a..c}x` (2026-12-22)

#### Dove finisce il nome di una variabile; variabile non impostata
- **Fonte:** [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), P0 D4
- **Livello:** 1 · **Prossima:** 2026-12-24
- **Esiti:** 2026-11-27 ❌ lezione; 2026-12-09 ❌ lezione (P3 D43: `$nome_$data` previsto errore; `_` è valido nel nome, bash legge `nome_` vuota) · 2026-12-10 ✅ quotidiano
- **Forme usate:** previsione, `"ciao $nomeX"`, `"[$nome.txt]"` (2026-11-27); previsione, `"[$nome_$data]"` e `$?` (2026-12-10)

#### Spazi nell'assegnazione (`nome = mario`)
- **Fonte:** [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), P0 D5 e D15
- **Livello:** 1 · **Prossima:** 2026-12-17
- **Esiti:** 2026-11-27 ❌ lezione · 2026-12-03 ✅ lezione; 2026-12-09 ◐ lezione (P4 D49: visto subito il word splitting, l'assegnazione mancata solo con `bash -x`)
- **Forme usate:** previsione (2026-11-27), aperta «perché dà errore» (2026-12-03)

#### Assegnazione davanti a un comando (`x=5 cmd`)
- **Fonte:** [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), P0 D6
- **Livello:** 0 · **Prossima:** 2027-01-04
- **Esiti:** 2026-11-27 ❌ lezione · 2026-12-28 ◐ quotidiano (previsto `ciao ` e `[ ]`; poi `[mario]` anche nel terminale; giusto dopo lo schema dell'ambiente e `printenv`)
- **Forme usate:** previsione, `x=5 echo "[$x]"`, `x=5 printenv x` (2026-11-27); previsione, `nome=mario ./saluta.sh` e poi `echo "[$nome]"`, con `printenv nome` (2026-12-28)

#### Parametri speciali `$0`, `$$`, `$#`
- **Fonte:** [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), P0 D9
- **Livello:** 0 · **Prossima:** 2027-01-04
- **Esiti:** 2026-11-27 ❌ lezione; 2026-12-07 ◐ lezione (P2 D29: `$#` chiamato «parametro posizionale») · 2026-12-28 ◐ quotidiano (`$#` e `$1` ✅; `$0` «info.sh», poi `./info.sh` ✅; `$$` della shell che esegue lo script ✅, ma previsto uguale nei due lanci: due PID diversi visti con `bash -c 'echo $$'`)
- **Forme usate:** previsione, `echo $0 $$ $#` (2026-11-27); scomposizione dell'output di `argomenti.sh` (2026-12-07); previsione, `./info.sh "mele rosse" pere` lanciato due volte (2026-12-28)

#### Sostituzione di comando `$( )`
- **Fonte:** [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), P0 D13
- **Livello:** 1 · **Prossima:** 2027-01-05
- **Esiti:** 2026-12-03 ❌ lezione · 2026-12-22 ✅ quotidiano
- **Forme usate:** previsione, `echo "$(date +%Y)"` (2026-12-03); previsione, `$(echo ciao)` fra virgolette doppie e singole (2026-12-22)

#### Backtick contro apice singolo
- **Fonte:** [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), P0 D14
- **Livello:** 1 · **Prossima:** 2027-01-07
- **Esiti:** 2026-12-03 ❌ lezione · 2026-12-24 ✅ quotidiano (corretto subito con `"$(date +%Y)"`; stampa e perché detti alla richiesta di completare, senza indizi)
- **Forme usate:** previsione, ``echo "$(date +%Y)" e `date +%Y` `` (2026-12-03); trova l'errore, `anno='date +%Y'` (2026-12-24)

#### `"$*"` contro `"$@"`
- **Fonte:** [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), P2 Dopo D34
- **Livello:** 1 · **Prossima:** 2026-12-24
- **Esiti:** 2026-12-09 ❌ lezione (previsti uguali con IFS standard: `"$*"` invece è una parola sola; `$@` senza virgolette previsto come `"$@"`, invece subisce il word splitting) · 2026-12-10 ✅ quotidiano
- **Forme usate:** previsione con `printf '[%s]\n'` dopo `set --` (2026-12-09); crocette, righe di `printf` con `"$*"` (2026-12-10)

#### `cp -r` non crea le cartelle di destinazione
- **Fonte:** [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), P3 D38
- **Livello:** 1 · **Prossima:** 2026-12-24
- **Esiti:** 2026-12-09 ❌ lezione (previsto che `-r` creasse le cartelle mancanti: agisce sulla sorgente) · 2026-12-10 ✅ quotidiano
- **Forme usate:** previsione su `cp -r` verso un percorso inesistente (2026-12-09); crocette, `cp -r` verso `/tmp/arch/dicembre/` (2026-12-10)

#### Virgolette intorno a `$1` passato a un comando (`basename $1`)
- **Fonte:** [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), P3 D39–D40
- **Livello:** 0 · **Prossima:** 2026-12-16
- **Esiti:** 2026-12-09 ❌ lezione (`basename $1` con spazi nel nome: «operando in più»; `{nome}` senza `$` resta testo)
- **Forme usate:** lettura di un messaggio d'errore, conteggio degli argomenti (2026-12-09)

#### I codici di uscita dipendono dal comando (`cp` 1, `ls` 2)
- **Fonte:** [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), P3 D45
- **Livello:** 1 · **Prossima:** 2026-12-31
- **Esiti:** 2026-12-09 ❌ lezione (previsto 2 per `cp` su file mancante, come `ls`: è 1) · 2026-12-10 ❌ quotidiano (di nuovo 2 come `ls`) · 2026-12-17 ✅ quotidiano (127 per comando non trovato)
- **Forme usate:** previsione di `$?` dopo uno script fallito (2026-12-09); crocette, `echo $?` dopo `cp` fallito (2026-12-10); crocette, `comandoinesistente; echo $?` (2026-12-17)

#### `&&` contro `||`; `\` a fine riga e `\n` fuori dalle virgolette
- **Fonte:** [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), P3 D46
- **Livello:** 0 · **Prossima:** 2027-01-05
- **Esiti:** 2026-12-09 ❌ lezione (`||` scelto per «solo se riesce»; `\` finale unisce le righe; `\n` in shell è la lettera `n`) · 2026-12-10 ✅ quotidiano · 2026-12-29 ◐ lezione (`p3.sh` lanciato due volte: previsto l'errore del terzo comando; dopo l'indizio, la riga si ferma al primo ✅)
- **Forme usate:** prove con `true`/`false` al prompt (2026-12-09); crocette, `mkdir -p` poi `cp` (2026-12-10); previsione, `stop && rm && run` ripetuto (2026-12-29)

#### Codice di uscita di una lista `&&`, di un `for` e di uno script senza `exit` (ultimo comando eseguito)
- **Fonte:** [resoconto 10/12](../resoconti-chat/2026-12-10-esercitazioni-step5.md) · `esercizi/extras/bash/portscanner.sh`
- **Livello:** 1 · **Prossima:** 2026-12-31
- **Esiti:** 2026-12-14 ◐ quotidiano (previsto 0 «perché lo script è riuscito»; dopo l'indizio su `man bash` *Lists* e *Compound Commands*: 1, l'ultimo `ncat` fallisce) · 2026-12-17 ✅ quotidiano (redirezione negata, lo script prosegue: `rc=0`)
- **Forme usate:** previsione, `./portscanner.sh 10.0.2.3 20 23; echo $?` (2026-12-14); crocette, `bash c.sh` con due redirezioni negate (2026-12-17)

#### Nessun word splitting nel valore di un'assegnazione (`file=$1`)
- **Fonte:** [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), P4 D50
- **Livello:** 0 · **Prossima:** 2026-12-17
- **Esiti:** 2026-12-09 ❌ lezione (previsto che `file=$1` tenesse solo `dati/nome`) · 2026-12-10 ◐ quotidiano (prima «$file unico argomento»; word splitting attribuito al parser; *undergo* letto «ignorano»)
- **Forme usate:** previsione verificata con `bash -x` (2026-12-09); aperta, `file=$1` contro `cat $file` con la frase di PARAMETERS (2026-12-10)

#### Virgolette accoppiate da sinistra: `"…"$*""` lascia `$*` fuori
- **Fonte:** [resoconto 16/12](../resoconti-chat/2026-12-16-step8-scmirroring.md)
- **Livello:** 1 · **Prossima:** 2026-12-31
- **Esiti:** 2026-12-16 ❌ lezione (previsti i tre spazi mantenuti; poi pensato che `$*` li tolga sempre; capito con `echo "$*"` contro `echo $*`) · 2026-12-17 ✅ quotidiano
- **Forme usate:** previsione su `03-positional-parameters.sh "uno   due" tre`; esperimento con `set --` (2026-12-16); crocette, `echo "Args: "$*""` con `set --` (2026-12-17)

### Comandi, processi ed esecuzione

#### Numeri con lo zero davanti in `$(( ))`: Bash li legge in base 8 (`08` è un errore)
- **Fonte:** [track1Vagrant 05](../../studio/lezioni/track1Vagrant/05-ping-pong.md), P1
- **Livello:** 0 · **Prossima:** 2027-01-05
- **Esiti:** 2026-12-29 ❌ lezione («a me pare che funziona»; poi cifre da 0 a 7 e rimedio trovati da solo ✅)
- **Forme usate:** esperimento, `$(( 08 % 2 ))` (2026-12-29)

#### `[ N ]` è vero anche con `0`: serve un confronto (`-eq`)
- **Fonte:** [track1Vagrant 05](../../studio/lezioni/track1Vagrant/05-ping-pong.md), P1
- **Livello:** 0 · **Prossima:** 2027-01-05
- **Esiti:** 2026-12-29 ❌ lezione (`[ $(( … % 2 )) ]` senza confronto; prima `if $(( … ))`)
- **Forme usate:** pratica, minuto pari o dispari (2026-12-29)

#### Un'opzione che vuole un valore prende la parola successiva (`--restart`, `-c`, `-h`)
- **Fonte:** [track1Vagrant 04](../../studio/lezioni/track1Vagrant/04-due-nodi.md), P2 · lezione 03, P3
- **Livello:** 1 · **Prossima:** 2027-01-12
- **Esiti:** 2026-12-28 ❌ lezione (`--restart ealen/echo-server`; `vagrant ssh -c node2 '…'`; `-h ealen/echo-server`; `-c docker stop eco` senza virgolette) · 2026-12-29 ✅ quotidiano
- **Forme usate:** pratica (2026-12-28); crocette, `bash -c echo ciao` (2026-12-29)

#### `if` guarda il codice di uscita di un comando: `if ! grep -q TESTO FILE`, non `[[ $(grep -q …) ]]`
- **Fonte:** [track1Vagrant 04](../../studio/lezioni/track1Vagrant/04-due-nodi.md), P1
- **Livello:** 1 · **Prossima:** 2027-01-12
- **Esiti:** 2026-12-28 ❌ lezione (`[[ $(grep -Eq '…') -nq 0 ]]`, senza file; giusto dopo la forma generale) · 2026-12-29 ✅ quotidiano
- **Forme usate:** pratica, righe in `/etc/hosts` senza doppioni (2026-12-28); previsione, controllo che cerca una parola e ne scrive un'altra, due lanci (2026-12-29)

#### Forma dell'`if`: spazi attorno a `[ ]`, `; then`, `fi`; `[ ! -a F ]` è sempre vero, si usa `-d` o `-e`
- **Fonte:** [track1Vagrant 02](../../studio/lezioni/track1Vagrant/02-devops-everywhere.md), P1
- **Livello:** 0 · **Prossima:** 2027-01-04
- **Esiti:** 2026-12-28 ❌ lezione (`if [! -a …] git clone …`; giusto dopo la forma generale)
- **Forme usate:** pratica, clone solo se la directory manca (2026-12-28)

#### `type`: alias, builtin, programma
- **Fonte:** [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), P0 D10
- **Livello:** 0 · **Prossima:** 2027-01-05
- **Esiti:** 2026-11-27 ❌ lezione · 2026-12-29 ◐ quotidiano (`cd` e `mkdir` ✅; «`ls` è un builtin, solo che è un alias»; che non lo sia detto da Claude, poi la sostituzione dell'alias ✅)
- **Forme usate:** previsione, `type echo cd ls` (2026-11-27); aperta, quali fra `cd`, `ls` e `mkdir` avviano un programma dal disco (2026-12-29)

#### Builtin contro programma su disco (`fork`, `execve`, `exec`)
- **Fonte:** [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), P0 D17
- **Livello:** 0 · **Prossima:** 2026-12-24
- **Esiti:** 2026-12-07 ❌ lezione · 2026-12-10 ◐ quotidiano (nomi di `fork`/`execve` dimenticati; `$?` pensato dentro il vettore di `execve`) · 2026-12-17 ◐ quotidiano (script senza shebang: «il kernel avvia la shell predefinita», poi «il kernel lo tratta come script»; è Bash a ripiegare dopo `ENOEXEC`; spiegata su richiesta la reinizializzazione del figlio e la tabella hash)
- **Forme usate:** aperta; esperimento `bash`, `echo $$`, `exec ps -o pid,comm` (2026-12-07); aperta, passi di `ls` dalla bash 2000 e `exec ls` (2026-12-10); aperta, chi esegue `./senza.sh` senza shebang (2026-12-17)

#### Shebang ed `env`: chi diventa chi (`execve` senza nuovo processo)
- **Fonte:** [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), P1 D27
- **Livello:** 2 · **Prossima:** 2027-01-04
- **Esiti:** 2026-12-07 ❌ lezione · 2026-12-10 ✅ quotidiano · 2026-12-10 ◐ lezione (scritto `#!usr/bin/env bash` nello scanner; capito con la previsione) · 2026-12-17 ✅ quotidiano (`#!/bin/bash4`: `./` errore, `bash s.sh` funziona) · 2026-12-28 ◐ lezione (scritto `!#` in `provision.sh`; corretto dopo l'indizio sui primi due byte)
- **Forme usate:** previsione con `ps -o pid,ppid,args` in `/tmp/p.sh`, con `./` e con `bash` (2026-12-07); crocette, quanti processi con `#!/usr/bin/env bash` (2026-12-10); previsione su `./scanner.sh` con shebang senza `/` (2026-12-10); crocette, shebang con interprete inesistente (2026-12-17)

#### Script senza shebang: `ENOEXEC`, Bash ripiega nel figlio (sottoshell, `$$` del padre); `bash prova` è un processo nuovo
- **Fonte:** [ripasso 17/12](2026-12.md) D8 · [Capitolo 09, §8.1](../libro/09-scripting-bash.md)
- **Livello:** 0 · **Prossima:** 2026-12-25
- **Esiti:** 2026-12-17 ◐ quotidiano («il kernel usa la shell predefinita») · 2026-12-18 ◐ quotidiano (`./prova` «dà errore»; poi «numero diverso»; con l'esperimento `( echo $$ )` sul Mac: `PID: 1000`; `bash prova` prima giusto, poi «anche lui il padre», infine processo nuovo dopo l'indizio su `execve`)
- **Forme usate:** aperta, chi esegue uno script senza shebang (2026-12-17); previsione, `echo "PID: $$"` con `./prova` e `bash prova`, esperimento `( echo $$ )` (2026-12-18)

#### `bash -x`: livelli `+`, `++`, `+++` e ordine delle sostituzioni
- **Fonte:** [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), P4 D53–D54
- **Livello:** 1 · **Prossima:** 2026-12-24
- **Esiti:** 2026-12-09 ❌ lezione (`++` letto come «due espansioni»; annidate non previste; sostituzioni affiancate previste da destra) · 2026-12-10 ✅ quotidiano
- **Forme usate:** traccia di `conta-righe.sh`, `bash -x -c` con sostituzioni annidate e affiancate (2026-12-09); crocette, significato di `++` (2026-12-10)

#### `test`: `-eq` solo con interi, codice 2 per errore
- **Fonte:** [resoconto 16/12](../resoconti-chat/2026-12-16-step8-scmirroring.md)
- **Livello:** 0 · **Prossima:** 2026-12-23
- **Esiti:** 2026-12-16 ◐ lezione (`[ root -eq 0 ]` previsto con 0; errore e codice 2 trovati dopo l'indizio su *EXIT STATUS*)
- **Forme usate:** previsione, `[ 007 -eq 7 ]`, `[ 007 = 7 ]`, `[ root -eq 0 ]` (2026-12-16)

#### `$UID`: impostata da Bash all'avvio (dal kernel), sola lettura
- **Fonte:** [resoconto 16/12](../resoconti-chat/2026-12-16-step8-scmirroring.md)
- **Livello:** 1 · **Prossima:** 2026-12-31
- **Esiti:** 2026-12-17 ✅ quotidiano
- **Forme usate:** crocette, da dove viene `$UID` e cosa fa `UID=0` (2026-12-17)

#### `for` lascia l'ultimo valore; `let` calcola, l'assegnamento normale no
- **Fonte:** [resoconto 16/12](../resoconti-chat/2026-12-16-step8-scmirroring.md)
- **Livello:** 1 · **Prossima:** 2026-12-31
- **Esiti:** 2026-12-17 ✅ quotidiano
- **Forme usate:** previsione, `for i in 1 2 3`, `let n=2+3`, `m=2+3` (2026-12-17)


#### Directory corrente per processo: `cd` nella shell figlia di `script` non cambia la madre
- **Fonte:** [Lezione gitPractice 01](../../studio/lezioni/gitPractice/01-merge-conflitti-storia.md), P1
- **Livello:** 0 · **Prossima:** 2026-12-28
- **Esiti:** 2026-12-21 ❌ lezione (`../../verifica.sh` da `p1` dentro `script`: «il correttore non va con `script` attivo»)
- **Forme usate:** —

#### Gestore di `trap`: parte quando finisce il comando esterno in corso
- **Fonte:** [resoconto 18/12](../resoconti-chat/2026-12-18-trap-scmirroring.md)
- **Livello:** 1 · **Prossima:** 2027-01-04
- **Esiti:** 2026-12-21 ✅ quotidiano
- **Forme usate:** crocette, `SIGUSR1` durante `sleep 30` (2026-12-21)

#### Trappola su EXIT: la lancia `exit`, il codice d'uscita resta quello già scelto
- **Fonte:** [resoconto 18/12](../resoconti-chat/2026-12-18-trap-scmirroring.md)
- **Livello:** 0 · **Prossima:** 2026-12-28
- **Esiti:** 2026-12-21 ◐ quotidiano (righe stampate giuste; previsto `echo $?` = 0 perché «l'`echo` della trappola riscrive il codice»; dopo l'indizio su chi lancia il gestore: 3)
- **Forme usate:** previsione, `trap 'echo "trappola: $?"' EXIT`, `false`, `exit 3` (2026-12-21)

#### `kill` + `wait`: `kill` solo consegna, `wait` fa finire A dopo B (niente orfano adottato da PID 1, codice raccolto)
- **Fonte:** [resoconto 18/12](../resoconti-chat/2026-12-18-trap-scmirroring.md)
- **Livello:** 0 · **Prossima:** 2026-12-28
- **Esiti:** 2026-12-21 ◐ quotidiano (`kill` non garantisce la fine ✅; «con `wait` ce ne accorgeremmo»; dopo gli indizi: A finisce prima, punto in più dopo il prompt; orfano «padre di se stesso», poi PID 1)
- **Forme usate:** aperta, collega che toglie `wait $pid` dallo script 07 (2026-12-21)

#### `wait`: solo figli propri (altrimenti 127), raccoglie lo zombie e il codice
- **Fonte:** [resoconto 18/12](../resoconti-chat/2026-12-18-trap-scmirroring.md)
- **Livello:** 1 · **Prossima:** 2027-01-04
- **Esiti:** 2026-12-21 ✅ quotidiano
- **Forme usate:** crocette, `wait` su un PID non figlio (2026-12-21)

#### Comandi asincroni senza job control ignorano `SIGINT` e `SIGQUIT`
- **Fonte:** [resoconto 18/12](../resoconti-chat/2026-12-18-trap-scmirroring.md)
- **Livello:** 1 · **Prossima:** 2027-01-04
- **Esiti:** 2026-12-21 ✅ quotidiano
- **Forme usate:** crocette, Ctrl+C con un blocco `{ …; } &` (2026-12-21)

### Testo e byte

#### Formato di `od` (16 byte per riga, offset in ottale)
- **Fonte:** [resoconto 30/11](../resoconti-chat/2026-11-30-lab-scripting-01-2.md)
- **Livello:** 0 · **Prossima:** 2027-01-05
- **Esiti:** 2026-11-30 ❌ lezione · 2026-12-29 ◐ quotidiano (25 byte ✅; offset «in base 12», poi base 8 con 2 × ? = 16 ✅)
- **Forme usate:** previsione, `od -c` su 20 byte (2026-11-30); lettura di un output con offset finale `0000031` (2026-12-29)

#### Byte di valore 0 (NUL) e righe in `od`
- **Fonte:** [resoconto 30/11](../resoconti-chat/2026-11-30-lab-scripting-01-2.md)
- **Livello:** 0 · **Prossima:** 2026-12-07
- **Esiti:** 2026-11-30 ❌ lezione
- **Forme usate:** previsione, `head -c 5 /dev/zero | od -c` (2026-11-30)

#### `awk`: campi contro righe, `NR`, pattern, `-F`
- **Fonte:** [resoconto 19/11](../resoconti-chat/2026-11-19-lezione-file-system.md)
- **Livello:** 0 · **Prossima:** 2026-12-25
- **Esiti:** 2026-11-19 ❌ lezione (`$1` come prima riga, pattern `/bin/bash`, `[1-3]` invece di `NR <= 3`, `F:` senza trattino) · 2026-12-18 ◐ quotidiano (campi chiamati «variabili posizionali», `NR` «le righe», separatore dei campi «IFS»; record tagliati «con lo spazio» confuso con i campi; conclusione giusta: `-F` cambia `FS`, i record dipendono dagli a capo; `RS` dato da Claude)
- **Forme usate:** esercizi su `/etc/passwd` 1–4 (2026-11-19); previsione su `t.txt` di tre righe, `print NR, NF` e `$2 { print $1 }` (2026-12-17); aperta, record e campi, `RS` e `FS`, perché `-F` non cambia `NR` (2026-12-18)
- **Esiti (segue):** 2026-12-07 ❌ lezione (P2 D31–D32: `awk` senza input nello script, resta sul terminale; `{ $NF }` senza `print` non stampa niente) · 2026-12-17 ◐ quotidiano (`print NR, NF` letto come totali, poi `NR` sempre 1; `$2` «sarebbe la riga»; stampati i `$2` invece dei `$1`; ci è arrivato con la scomposizione della riga 1)

#### `grep` distingue maiuscole e minuscole
- **Fonte:** [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), P1 D23
- **Livello:** 0 · **Prossima:** 2026-12-14
- **Esiti:** 2026-12-07 ❌ lezione
- **Forme usate:** pipeline `free -m | grep mem | awk '{ print $2 }'` (2026-12-07)

#### Spazi invisibili nell'output (allineamento di `df`)
- **Fonte:** [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), P1 D24
- **Livello:** 0 · **Prossima:** 2026-12-14
- **Esiti:** 2026-12-07 ❌ lezione
- **Forme usate:** previsione `df -h --output=avail / | tail -n 1` controllata con `od -c` (2026-12-07)

#### `printf`: il formato si copia tale e quale (spazio in coda)
- **Fonte:** [Lezione 01](../../studio/lezioni/scripting/01-primo-script.md), P1 D25
- **Livello:** 1 · **Prossima:** 2027-01-11
- **Esiti:** 2026-12-07 ❌ lezione · 2026-12-24 ◐ quotidiano («diversi» ✅, ma «c'è un a capo»; lo spazio in coda dopo l'indizio) · 2026-12-28 ✅ quotidiano
- **Forme usate:** `printf "%s \n" "host: $host" …` e correttore (2026-12-07); previsione, `x=$(printf '%s \n' ciao)` e confronto con `ciao` (2026-12-24); previsione, valore fra parentesi quadre e `$?` del confronto con `rocky` (2026-12-28)

## Reti

Gli argomenti del [lab di reti](../../studio/lezioni/reti/00-percorso.md) e dei capitoli di rete del libro. Entrano man mano, dagli errori nei Diari delle lezioni e dai ripassi.
