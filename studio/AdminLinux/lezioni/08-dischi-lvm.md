---
tags:
  - lezione
  - adminlinux
aliases:
  - AdminLinux 08 — Dischi, LVM e file system
---
# AdminLinux 08 — Dischi, LVM e file system

Un disco nuovo non serve a niente finché non lo dividi, ci crei un file system e lo agganci all'albero. Con LVM, in mezzo, c'è uno strato che permette di ingrandire i volumi senza fermare nulla. Guida: 8.1–8.4. Teoria già vista: [Capitolo 14](../../../docs/libro/14-storage-dischi-partizioni-lvm.md).

Lezione **Sistema**: serve il secondo disco da 2 GiB descritto in [Preparare la macchina](00-percorso.md#preparare-la-macchina). Qui sotto si dà per scontato che si chiami `/dev/sdb`; se il tuo nome è diverso, usalo al suo posto e lancia il correttore con `DISCO=`. **Non toccare mai il disco del sistema** (di solito `/dev/sda`).

```sh
./prepara.sh 08 && cd palestra/l08
```

## La mappa

| # | Problema | Tipo | Stato |
|---|---|---|---|
| 0 | Previsioni — com'è fatta la VM | Previsioni | — |
| 1 | Partizioni e un file system semplice | Sistema | — |
| 2 | Un volume logico | Sistema | — |
| 3 | Il volume che cresce | Sistema | — |

---

## Problema 0 — Previsioni

**Situazione.** Prima di toccare un disco si guarda com'è fatta la macchina: quali dischi ci sono, come sono divisi, cosa è montato e dove.

> [!info] Il contesto
> **Lo scenario.** Sei davanti a un server con più dischi. Sbagliare nome di dispositivo significa formattare il disco sbagliato.
> - **Dispositivo a blocchi** (*block device*): un file speciale in `/dev` che rappresenta un disco o una partizione. `sda` = primo disco SCSI/SATA, `sda1` = sua prima partizione; i dischi NVMe si chiamano `nvme0n1`, con partizioni `nvme0n1p1`.
> - **Montare** (francese *monter*, «salire, mettere sopra»): agganciare il file system di un dispositivo a una cartella dell'albero.
> - **UUID** (*Universally Unique IDentifier*): il numero che `mkfs` scrive nel file system. Non cambia se il disco cambia nome.
>
> **Perché conta.** I nomi `sdX` dipendono dall'ordine in cui il kernel trova i dischi: dopo un riavvio `sdb` può diventare `sdc`. L'UUID no.

**Compito.** Per ogni riga scrivi **prima** cosa ti aspetti (quanti dischi, quali partizioni, dove è montata la radice, che file system), poi lanciala.

```sh
lsblk
lsblk -f
df -hT
findmnt /
cat /etc/fstab
sudo blkid
sudo parted -l
sudo pvs; sudo vgs; sudo lvs
```

**Verifica.** A mano, con Claude.

**Dopo.** La radice della VM sta su LVM? Come lo capisci da `lsblk`? Perché `/boot` invece no?

---

## Problema 1 — Partizioni e un file system semplice

**Situazione.** Il disco nuovo va diviso in due: una parte grande destinata a LVM e una piccola per un archivio, con un file system classico, montato in modo permanente.

> [!info] Il contesto
> **Lo scenario.** È il primo passo di ogni disco nuovo, all'esame come in produzione.
> - **GPT** (*GUID Partition Table*): lo schema di partizionamento moderno, che supera i limiti di MBR (quattro primarie, 2 TiB).
> - **Tipo di partizione**: un'etichetta che dice a cosa serve la partizione (Linux, LVM, swap...). Non cambia il contenuto, ma aiuta strumenti e persone.
> - **`/etc/fstab`** (*file systems table*): l'elenco di ciò che il sistema monta all'avvio. Sei colonne: cosa, dove, tipo, opzioni, dump, ordine di controllo.
>
> **Perché conta.** Una riga sbagliata in `fstab` può fermare l'avvio della macchina in modalità di emergenza. Si prova **sempre** prima di riavviare.

**Compito.** Con `sudo`, su `/dev/sdb`:

- tabella delle partizioni GPT;
- partizione 1: circa 1 GiB, tipo Linux LVM;
- partizione 2: circa 300 MiB, file system ext4;
- la partizione 2 è montata su `/mnt/archivio` e lo resta dopo un riavvio, indicata in `fstab` con il suo UUID.

**Verifica.** `sudo ../../verifica.sh 08 1`

> [!question]- Indizio 1
> `parted`, `fdisk` e `gdisk` sanno fare tutto. Con `parted` la tabella si crea con `mklabel` e le partizioni con `mkpart`; con `fdisk` si lavora a menu (`m` per l'aiuto). Quale comando del menu cambia il tipo?

> [!question]- Indizio 2
> Dopo aver scritto la riga in `fstab`, quale comando monta tutto ciò che c'è in `fstab` e ti dice subito se hai sbagliato? E `findmnt --verify`?

> [!question]- Indizio 3
> L'UUID da scrivere in `fstab` lo stampano `blkid` e `lsblk -f`: è quello della partizione o quello del disco?

**Dopo.** Cosa succede se l'UUID in `fstab` è sbagliato e riavvii? Quale opzione di mount evita che un disco mancante blocchi l'avvio?

---

## Problema 2 — Un volume logico

**Situazione.** La partizione LVM diventa la base di un volume per i dati, che vuoi poter ingrandire in futuro senza smontarlo.

> [!info] Il contesto
> **Lo scenario.** Con LVM i dischi diventano una riserva di spazio da cui ritagli volumi della misura che serve, e che puoi allungare dopo.
> - **PV, VG, LV** (*Physical Volume, Volume Group, Logical Volume*): il disco o la partizione preparati per LVM; il gruppo che li riunisce in una riserva; il volume ritagliato dalla riserva, che si usa come una partizione.
> - **Extent** (latino *extendere*, «estendere»): l'unità in cui LVM divide lo spazio. Ogni LV è fatto di un numero intero di extent.
> - **XFS**: il file system predefinito di Rocky. Si ingrandisce anche montato, ma non si rimpicciolisce.
>
> **Perché conta.** La dimensione degli extent si sceglie quando nasce il VG: ogni LV sarà un multiplo di quella misura.

**Compito.** Con `sudo`:

| Cosa | Valori |
|---|---|
| PV | la partizione 1 di `/dev/sdb` |
| VG `vglab` | extent da 8 MiB |
| LV `lvdati` | 400 MiB in `vglab`, file system XFS |
| montaggio | su `/srv/dati`, permanente |

**Verifica.** `sudo ../../verifica.sh 08 2`

> [!question]- Indizio 1
> I comandi hanno tutti la forma `pv...`, `vg...`, `lv...` + verbo: quale verbo crea? E con quale opzione di `vgcreate` scegli la misura degli extent?

> [!question]- Indizio 2
> 400 MiB si possono chiedere in megabyte (`-L`) o in extent (`-l`): quanti extent da 8 MiB fanno 400 MiB?

> [!question]- Indizio 3
> In `fstab` un LV si può indicare con l'UUID o con il percorso `/dev/vglab/lvdati`: perché per un LV il percorso è stabile, a differenza di `/dev/sdb2`?

**Dopo.** Quanti extent liberi restano in `vglab`? Leggilo con `vgdisplay` e confrontalo con `vgs`.

---

## Problema 3 — Il volume che cresce

**Situazione.** I dati crescono: `lvdati` deve passare a 600 MiB, senza smontarlo e senza fermare nessuno.

> [!info] Il contesto
> **Lo scenario.** È la ragione per cui esiste LVM, ed è una domanda frequente all'esame.
> - **Due livelli**: allungare il volume non basta. Il file system dentro va allungato a sua volta, altrimenti `df` continua a vedere la dimensione vecchia.
>
> **Perché conta.** Un volume allungato con il file system rimasto piccolo è spazio pagato e non usato, e un `df` che sembra non funzionare.

**Compito.** Con `sudo`, porta `lvdati` a **esattamente** 600 MiB e fai crescere anche il file system, con `/srv/dati` sempre montato.

**Verifica.** `sudo ../../verifica.sh 08 3` (il problema 2 ora controlla solo «almeno 400 MiB»).

> [!question]- Indizio 1
> `man lvextend`: che differenza c'è fra `-L 600M` e `-L +600M`? E c'è un'opzione che allunga anche il file system?

> [!question]- Indizio 2
> Se l'hai già allungato senza quell'opzione: quale comando fa crescere un XFS montato? Vuole il dispositivo o la cartella?

**Dopo.** Perché XFS non si può rimpicciolire, e come faresti se un giorno servisse? Cosa cambierebbe con ext4?

---

## Diario

Domande numerate, risposte e correzioni di questa lezione.

## Sintesi

Da scrivere a lezione finita, con le tue parole.

---

← [Lezione 07](07-permessi.md) · ↑ [Il percorso](00-percorso.md) · → [Lezione 09](09-processi.md)
