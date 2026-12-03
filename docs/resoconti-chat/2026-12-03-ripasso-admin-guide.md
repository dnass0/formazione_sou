# Resoconto – 2026-12-03 – Ripasso generale sulla Rocky Admin Guide

## Di cosa abbiamo parlato

1. Richiesta: ripasso totale di circa 2 ore sulla *Rocky Linux Admin Guide*, in vista di un'interrogazione one-to-one per capire il livello raggiunto. Formato orale: una domanda alla volta, risposta a parole, poi correzione e collegamenti.
2. Scaletta iniziale in sei blocchi, nell'ordine dei capitoli della guida.
3. Domanda dell'utente: ci sono `ip route`, `ping`, `top`, `ps`, `fg`, `jobs`, `free`, `df`, `du`? Controllo fatto su lab AdminLinux, libro e guida: `ps`, `top`, `jobs`, `ip route`, `ping`, `df` compaiono solo di passaggio nel lab (lezioni 08, 09, 13, non ancora fatte); `fg`, `free`, `du` mancano dal lab; nel libro nessuno di questi è trattato. Nella guida: `ps`, `top`, `jobs`, `fg`, `bg`, `nice`, `kill` al cap. 9; `ip route`, `ping`, `dig` al cap. 13; `du` e `df` solo di passaggio; `free`, `curl`, `scp`, `rsync` assenti.
4. Scaletta rifatta in sette blocchi, puntando sui comandi più usati da un DevOps: (1) file system e spazio su disco: inode, link, `df`, `du`; (2) shell e filtri: redirezioni, pipe, `grep`, `find`, `tar`, `man`; (3) utenti, permessi, `sudo`; (4) dischi, LVM, mount, `lsblk`; (5) processi e risorse: `ps`, `top`, `free`, `uptime`, `jobs`/`fg`/`bg`, `kill`, `nice`; (6) servizi e log: `systemctl`, `journalctl`, `cron`; (7) rete: `ip addr`, `ip route`, `ping`, `ss`, `dig`, `curl`, `ssh`/`scp`.
5. **D1 – inode.** Risposta: «codice univoco che punta ai dati su un settore; la directory contiene nome e inode; nell'inode i metadati: permessi, atime, btime, ctime, mtime» → ✅ nome nella directory e non nell'inode; ✅ metadati, ma mancano UID/GID, dimensione, tipo, contatore dei link, blocchi; 🟨 blocchi del file system, non settori; 🟨 inode (struttura) ≠ numero di inode (indice); ctime = cambio dei metadati, non creazione.
6. **D2 – hard link da `/home` (file system separato) a `/tmp` (sul file system di `/`).** Previsione: «crea il link, due nomi sullo stesso inode; l'inode è univoco a livello dei blocchi» → ❌ sul caso: non è stato considerato che i file system sono due. Esperimento proposto sulla VM `rocky` (`findmnt`, `ln`); l'utente ha scelto di saltare gli inode e passare ai comandi.
7. **D3 – quale comando per «disco pieno».** «Non lo so» → indizio sui nomi: «`df` (*disk free*) e `du` (*disk usage*)» ✅. Spiegato come lavorano: `df` legge i contatori del file system con `statfs()`, `du` percorre l'albero e somma i blocchi con `stat()`; opzioni `-h`, `-T`, `-i`, `-s`, `-d 1`; procedura `df` → `du -d 1 | sort -h`.
8. **D4 – `df` 9 GiB, `du` 2 GiB dopo `rm` di un log aperto.** Prima risposta «sono gli inode» ❌ → problema ridotto a «cosa toglie `rm`?» → «la riga nella directory, quindi `du` non lo trova; i blocchi restano occupati perché il processo lo tiene aperto» ✅.

## Concetti spiegati

- `df` contro `du`: contatori del file system contro somma dei file raggiungibili per nome. File cancellato ma ancora aperto: `rm` = `unlink()`, il kernel libera inode e blocchi solo quando il contatore dei link è 0 **e** nessun processo ha il file aperto. Rimedi: riavviare il servizio, svuotare con `> file` invece di `rm`; trovarli con `lsof +L1` o `ls -l /proc/*/fd | grep deleted`.

## Decisioni prese

- Ripasso orale a domande, senza VM salvo quando serve verificare una previsione.

## File creati o modificati

| File | Motivo |
|---|---|
| `docs/resoconti-chat/2026-12-03-ripasso-admin-guide.md` | Questo resoconto |
| `docs/README.md` | Aggiunto questo resoconto |

## Cose che devo fare io

## Domande aperte / da riprendere

- **Hard link tra file system diversi (D2)**: lanciare l'esperimento sulla VM `rocky` e spiegare l'esito partendo da «in quale tabella degli inode va cercato il numero scritto nella directory?».
- Dai resoconti precedenti: lab di scripting, lezione 01, problema 0, riga 14 (`date +%Y`, `$( … )`, backtick); VM Debian da finire; esercizio MBR con 5 partizioni; cosa mostra `lsblk` per una partizione estesa.
