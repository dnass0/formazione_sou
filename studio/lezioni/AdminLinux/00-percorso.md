---
tags:
  - lezione
  - adminlinux
aliases:
  - AdminLinux — Il percorso
---
# AdminLinux — Il percorso

Un ripasso veloce e pratico di tutti i comandi e i concetti della *Rocky Linux Admin Guide*, da chiudere in un giorno o due. Funziona come il [lab di scripting](../../lezioni/scripting/00-percorso.md): ogni problema descrive una situazione da sistemista e il risultato atteso, non i comandi per ottenerlo. La differenza è che qui non si scrivono script: si scrivono **comandi**, e si cambia **il sistema**, come all'esame EX200.

## La mappa

Le lezioni seguono l'ordine dei capitoli della guida. Le lezioni «Sistema» si appoggiano alle precedenti: la 07 usa gli utenti della 06, la 12 e la 15 usano la 06, la 08 e la 11.

| # | Lezione | Il caso pratico | Guida | Tipo | Durata | Stato |
|---|---|---|---|---|---|---|
| 01 | [Orientarsi e documentarsi](01-orientarsi.md) | Il manuale al posto di internet | cap. 3, 4.1–4.3 | Riga, Sistema | 40' | — |
| 02 | [L'albero dei file](02-albero-dei-file.md) | Un progetto da creare, una scrivania da riordinare | 4.4, 5.6–5.8, 8.5 | Riga | 50' | — |
| 03 | [Leggere, cercare, filtrare](03-leggere-cercare.md) | Chi bussa al server, i log che pesano | 4.5–4.6, 5.1–5.2 | Riga | 60' | — |
| 04 | [Redirezioni, pipe e alias](04-redirezioni-pipe.md) | Il controllo notturno che non deve sporcare lo schermo | 4.7–4.8 | Riga | 40' | — |
| 05 | [L'editor vi](05-vi.md) | Una configurazione da sistemare senza mouse | cap. 6 | vi | 40' | — |
| 06 | [Utenti e gruppi](06-utenti-gruppi.md) | L'ufficio contabilità | cap. 7 | Sistema | 50' | — |
| 07 | [Permessi](07-permessi.md) | La cartella condivisa della contabilità | 8.6–8.7, cap. 15 | Sistema | 60' | — |
| 08 | [Dischi, LVM e file system](08-dischi-lvm.md) | Un disco nuovo da mettere in servizio | 8.1–8.4 | Sistema | 70' | — |
| 09 | [Processi](09-processi.md) | Un calcolo lungo, tre ribelli e uno zombie | cap. 9, 5.4–5.5 | Sistema, VM | 50' | — |
| 10 | [Backup e compressione](10-backup.md) | Salvare il sito, ripescare un file | cap. 10 | Riga | 40' | — |
| 11 | [Avvio, systemd e journal](11-systemd.md) | Il tuo primo servizio | cap. 11 | Sistema, Riga | 60' | — |
| 12 | [Pianificare con cron](12-cron.md) | Lavori notturni e chi può programmarli | cap. 12 | Sistema | 40' | — |
| 13 | [Rete](13-rete.md) | Nome, indirizzi e porte della macchina | cap. 13 | Riga, Sistema | 50' | — |
| 14 | [Software](14-software.md) | Pacchetti e un repository fatto in casa | cap. 14, 5.3 | Sistema | 50' | — |
| 15 | [Prova finale](15-prova-finale.md) | Una simulazione d'esame | tutta | Sistema | 120' | — |

Stati: ✅ fatto · ⏳ in corso · — da fare. Le durate sono solo un ordine di grandezza per tenere il passo veloce: se un problema apre un dubbio vero, il dubbio viene prima della durata.

## I tipi di problema

| Tipo | Cosa consegni | Come si controlla |
|---|---|---|
| **Previsioni** (problema 0) | Prima di lanciare ogni riga scrivi cosa farà | A mano, con Claude |
| **Riga** | Un file `pN.sh` con **una sola riga di comando**: pipe, `;` e `&&` vanno bene, `if` e `for` no | `verifica.sh` la lancia in una copia di `dati/` e confronta uscita e file prodotti |
| **Risposte** | Righe `chiave: valore` nel file `risposte.txt` | `verifica.sh`, che conosce solo le impronte sha256 delle risposte giuste |
| **Sistema** | Cambi la VM con `sudo`: utenti, permessi, dischi, servizi | `sudo ../../verifica.sh NN` guarda lo stato del sistema, come all'EX200 |
| **vi** | Modifichi un file usando solo `vi` | `verifica.sh` confronta il file |
| **Sulla VM** | Osservi qualcosa che un correttore non può giudicare | A mano, con Claude |

Una riga per volta, si prova prima a mano. Il file `pN.sh` usa percorsi relativi che partono da `dati/`, perché il correttore lo lancia dalla cartella della lezione:

```sh
cd formazione_sou/studio/lab/AdminLinux
./prepara.sh 03          # crea palestra/l03/dati
cd palestra/l03
vim p1.sh                # una riga, per esempio: wc -l dati/accessi.log
bash p1.sh               # la provi tu: attento, lavora sui dati veri
../../verifica.sh 03 1   # il correttore la prova su una copia
../../verifica.sh stato  # riepilogo di tutto
```

Se una tua prova a mano ha rovinato `dati/`, `../../prepara.sh 03` la rigenera. I file `pN.sh`, `p2.cron` e `risposte.txt` stanno fuori da `dati/` e restano.

**Non leggere `verifica.sh` e `prepara.sh`:** contengono i controlli, e i controlli dicono troppo. Le risposte a parole sono salvate solo come impronte, ma il resto si legge.

## Come funziona un problema

È la stessa struttura del lab di scripting:

1. **Situazione:** cosa succede e perché serve intervenire. Il riquadro **Il contesto** spiega le parole del mestiere e cosa va storto se lo si fa male.
2. **Compito:** cosa deve risultare, con i nomi e i valori esatti.
3. **Il tuo tentativo:** `man`, `--help`, `info` e `/usr/share/doc` sono parte del lavoro. All'esame non c'è internet.
4. **Indizi:** domande chiuse nei riquadri, da aprire una alla volta. Nessuna contiene la soluzione.
5. **Verifica:** il correttore, oppure Claude.
6. **Dopo:** le domande finali, a cui rispondi spiegando ciò che hai fatto.

Le regole per lavorarci con Claude sono in [`CLAUDE.md`](../../../CLAUDE.md): le stesse del lab di scripting (sezione «Lezioni di scripting a problemi»), con le aggiunte della sezione «Lab AdminLinux».

## Preparare la macchina

Si lavora sulla VM `lab-rocky`, mai sul Mac: molti comandi su macOS hanno opzioni diverse, e i problemi «Sistema» cambiano davvero la macchina.

**1. Una fotografia prima di cominciare.** Le lezioni 06–15 creano utenti, partizioni e servizi. Con un'istantanea (*snapshot*) della VM si torna indietro in un minuto. Sul Mac, a VM spenta:

```sh
VBoxManage snapshot lab-rocky take prima-di-adminlinux
```

**2. I pacchetti.** La ISO minimal non installa tutto ciò che serve. Sulla VM:

```sh
sudo dnf install -y tree psmisc cronie ipcalc bind-utils lvm2 acl cpio bzip2 \
    tar gzip man-db man-pages vim-enhanced
```

Altri pacchetti (per esempio `createrepo_c`) li installerai tu, nella lezione 14.

**3. Un secondo disco, per le lezioni 08 e 15.** Sul Mac, a VM spenta, si crea un disco virtuale da 2 GiB e lo si collega al controller SATA della VM. Il nome del controller si legge con `VBoxManage showvminfo lab-rocky | grep -i "storage controller name"`: se non è `SATA`, scrivi quello.

```sh
VBoxManage createmedium disk --filename ~/VirtualBox\ VMs/lab-rocky/lab-disco2.vdi --size 2048
VBoxManage storageattach lab-rocky --storagectl SATA --port 1 --device 0 \
    --type hdd --medium ~/VirtualBox\ VMs/lab-rocky/lab-disco2.vdi
```

Riaccesa la VM, il disco nuovo è quello senza partizioni nell'elenco di `lsblk`. Se non si chiama `/dev/sdb`, il correttore va lanciato così: `sudo DISCO=/dev/sdc ../../verifica.sh 08`.

**4. Il kit.** Si aggiorna il clone del repository sulla VM e si parte:

```sh
cd formazione_sou && git pull
cd studio/lab/AdminLinux
./prepara.sh 01
```

`prepara.sh` va lanciato **senza** `sudo`; `verifica.sh` con `sudo` solo nelle lezioni «Sistema».

## Quando leggi la guida

La *Admin Guide* italiana (ed. 2023, tradotta) è la fonte del ripasso, ma ha errori e parti invecchiate. Quelli qui sotto sono stati controllati sul testo; molti erano già emersi nel confronto del 26/11 ([resoconto](../../../docs/resoconti-chat/2026-11-26-confronto-admin-guide.md)).

| Dove | Cosa dice | Come stanno le cose |
|---|---|---|
| 4.6.2 | `find /tmp -name *.txt` | Senza virgolette la shell può espandere `*.txt` prima che `find` lo veda |
| 5.2 | `find ... \| xargs tar cvfP` | Si rompe sui nomi con spazi; con molti file `xargs` lancia `tar` più volte e ogni `c` riscrive l'archivio |
| 5.3 | Pacchetto `yum-utils`, comandi `repoquery` e `yumdownloader` | Su Rocky 9 `yum-utils` è solo un pacchetto di compatibilità: i comandi veri sono `dnf repoquery` e `dnf download`, di `dnf-plugins-core` |
| 7.3.6 | Giorni di `/etc/shadow`: `date +%s` / 86400 + 1 | Vale solo a est di Greenwich; il conto giusto si fa in UTC |
| 8.1.3 | `fdisk` usa solo MBR | Falso da anni: il `fdisk` di util-linux gestisce anche GPT |
| 8.1.3 | `gparted -l` | Si intende `parted -l`; `gparted` è l'interfaccia grafica |
| 8.2 | `lvcreate -l` in percentuale | `-l` vuole un numero di *extent*; la percentuale si scrive `-l 100%FREE` |
| 8.3.4 | La tabella degli inode fissa il numero massimo di file | Vale per ext4. XFS, il file system predefinito di Rocky, crea gli inode quando servono |
| 8.3.4 | ctime = data di creazione | È l'ultimo cambio dei metadati |
| 8.3.6 | `touch /forcefsck`, `shutdown -F` | Metodi superati con systemd (parametro del kernel `fsck.mode=force`); per XFS si usa `xfs_repair` |
| 8.4.2 | `/etc/mtab` da copiare in `fstab` | `/etc/mtab` oggi è un link a `/proc/self/mounts`: non si copia |
| 8.4 | `/run` è `/var/run` | È il contrario: `/var/run` è un link a `/run` |
| 9.6.1 | SIGKILL = `Ctrl`+`d` | `Ctrl`+`d` non manda segnali: chiude l'input (fine file). `Ctrl`+`c` manda SIGINT |
| 9.6.1 | SIGSTOP equivale a `Ctrl`+`z` | `Ctrl`+`z` manda SIGTSTP, che un programma può intercettare; SIGSTOP no |
| 13.9–13.10 | Interfacce configurate con i file `ifcfg-ethX` | Su Rocky 9 NetworkManager salva i profili in `/etc/NetworkManager/system-connections/`; si usa `nmcli` |
| 13.13.5 | `netstat` | Fa parte di `net-tools`, che Rocky 9 non installa: si usa `ss` |

Argomenti d'esame che la guida non tratta e che questo lab tocca comunque: GPT, `nmcli`, `createrepo_c`, `findmnt`. Altri restano fuori dal ripasso e andranno fatti a parte: swap, SELinux, firewall, container, timer di systemd.

## Le fonti

| Fonte | Da dove viene | Cosa ho preso |
|---|---|---|
| *Rocky Linux Admin Guide* (it, ed. 2023) | Rocky Documentation Team, CC BY-SA 4.0 | La sequenza dei capitoli, i comandi, le funzioni `mcd` e l'alias `cmount` (4.8.3), il servizio di esempio (11.3.2) |
| [Obiettivi dell'esame EX200](https://www.redhat.com/en/services/training/ex200-red-hat-certified-system-administrator-rhcsa-exam) | Red Hat | La forma dei problemi «Sistema» e della prova finale |
| [Lab di scripting](../../lezioni/scripting/00-percorso.md) | Questo repository | Struttura dei problemi, kit `prepara.sh` / `verifica.sh` |

I dati sono generati da `prepara.sh`; gli indirizzi IP appartengono ai blocchi riservati alla documentazione, più `10.0.0.5` che è privato.

---

↑ [Studio](../../README.md) · → [Lezione 01](01-orientarsi.md)
