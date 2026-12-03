# Resoconto – 2026-12-01 – Esercitazioni Step 5–7

## Di cosa abbiamo parlato

1. Cambio di programma: esercitazioni Step 5 (due VM da ISO, Rocky 9 e Debian, senza desktop, partizioni custom, ping tra le VM, Apache con «Hello DevOpsTribe!» chiamato con `curl`), Step 6 (scadenze password con `/etc/login.defs`, cinque utenti, chiavi RSA, accesso ssh con chiave) e Step 7 (`touch`, permessi, gruppo `foobar`, PDF di esercizi). Un passo alla volta, con la scala di aiuto.
2. Host: Mac Intel (x86_64) con VirtualBox, quindi ISO `x86_64` / `amd64`.
3. Step 5b, controllo della VM Rocky attuale: previsto «`lsblk`, schema predefinito» ✅. Output: `sda1` 600M `/boot/efi`, `sda2` 1G `/boot`, `sda3` → LVM `rlm-root` 16,4G `/` e `rlm-swap` 2G. Solo `/` oltre a boot e swap: è lo schema predefinito.
4. Schema della nuova VM Rocky: «`/home` e `/var`, così se si riempiono non bloccano `/`» ✅.
5. Scelta della ISO: «minimal, perché non ha il desktop ed è più leggera» ✅ sulla scelta, 🟨 sul motivo → il desktop si sceglie nell'installer (Software Selection); la ISO decide quali pacchetti sono disponibili senza rete.
6. ISO Debian `debian-13.7.0-amd64-netinst.iso`: va bene. «Somiglia alla boot, ha bisogno della rete per scaricare i pacchetti» ✅ (sfumatura: netinst contiene anche il sistema base, quindi sta tra boot e minimal). Attenzione: in `tasksel` il desktop è spuntato di default.
7. Integrità della ISO: file `CHECKSUM` (SHA256) → «l'impronta non può stare dentro la ISO perché cambia aggiungendo un file» ✅; limite dell'hash senza firma GPG. Per cercare il comando sul Mac: `man -k sha` ✅ (da provare a download finito).
8. Domanda dell'utente: «l'installazione manuale come si fa partire?» → in VirtualBox 7 va saltata l'Unattended Installation (kickstart/preseed generati da VirtualBox, partizionamento automatico). Menu di avvio della ISO: «Install» perché l'integrità è già verificata ✅.
9. Creazione della VM: «installazione non presidiata» spuntata di default → «installerebbe da solo con partizioni automatiche, il 5b fallisce» ✅. VM creata con EFI. Il menu di GRUB della ISO, allo scadere del timeout, ha avviato la voce predefinita «Test this media & install» (controllo MD5 interno), quindi il checksum SHA256 sul Mac non è stato fatto.
10. Hub di Anaconda: software «Installazione minima» (5a ok), `enp0s3` (nomi di rete prevedibili), KDUMP, nome host diverso per le due VM. Root abilitato con password corta e «Permetti login di root via SSH con password» spuntato (`PermitRootLogin`, predefinito `prohibit-password`). Utente amministratore: «nel gruppo wheel, la regola è in /etc/sudoers» ✅ (`%wheel ALL=(ALL) ALL`, `visudo`; su Debian il gruppo è `sudo`).
11. Partizionamento manuale: «capacità vuota → tutto lo spazio libero, per gli altri non resta niente» ✅. Schema (proposto da Claude su richiesta): `/boot/efi` 600 MiB e `/boot` 1 GiB come partizioni (`sda1`, `sda2`), LVM `rlm`: swap 2, `/` 8, `/var` 4, `/home` 3 GiB. I 1,41 GiB «non sono nel gruppo» ✅: Anaconda dimensiona `sda3` (PV) sullo stretto necessario; resta spazio non partizionato su `sda`.
12. Riepilogo delle modifiche di Anaconda: «dispositivo = partizione, formato = fs» 🟨 → formato = firma scritta nel contenitore (tabella GPT, PV LVM, swap, fs); `fdisk` crea dispositivi, `mkfs`/`mkswap`/`pvcreate` formati.
13. VM Rocky installata (host `rocky`, utente `drocky`). Previsione sui 1,41 GiB: «non li vedo, ma sda è 20G, quindi stanno dentro sda» ✅ (`lsblk` elenca solo dispositivi; lo spazio libero lo mostrano `fdisk`/`parted`). `lsblk`: `sda3` 17G con `rlm-root` 8G, `rlm-swap` 2G, `rlm-var` 4G, `rlm-home` 3G. **Step 5a e 5b per Rocky: fatti.**
14. VM Debian (avvio BIOS, tabella MBR). Primo schema senza LVM: logiche n° 5–7 (`/`, `/home`, `/var` ext4) e 1,5 GB liberi. Confusione «partizione logica» (MBR) / «volume logico» (LVM) → spiegate primarie (4 voci nel settore 0), estesa (contenitore), logiche (EBR in catena, numeri da 5); GPT senza distinzione. L'utente ha scelto di rifare lo schema con LVM.
15. Nuovo schema Debian: `sda1` primaria 1 GB ext4 `/boot`, `sda2` primaria 19 GB «volume fisico per LVM» (spiegazione di livello 3 su primaria/logica con disegno), 1,47 GB liberi. Un PV non ha punto di mount (non è un file system). Prima di configurare LVM l'installer scrive la tabella: punto di non ritorno.
16. Previsione sull'elenco dei device per il VG: «`sda` e `sda1`» → reale: `sda1`, `sda2`, `sda free #1` (scorciatoia dell'installer). Scelta: «solo sda2» ✅; motivo su `sda1` 🟨 (non contiene la tabella delle partizioni, che sta nel settore 0: contiene kernel, initramfs e GRUB); spazio libero lasciato per l'esercizio ✅.

## Concetti spiegati

- Lettura di `lsblk`: MAJ:MIN (8 = dischi `sd`, 253 = device-mapper/LVM), TYPE `part`/`lvm`/`rom`, nomi `VG-LV`; la presenza di `/boot/efi` indica avvio in modalità UEFI ([Capitolo 14](../libro/14-storage-dischi-partizioni-lvm.md)).
- File system separati: ogni file system ha i propri blocchi e inode, quindi uno pieno non consuma lo spazio degli altri; altri vantaggi: opzioni di mount diverse (`noexec`), reinstallare senza formattare `/home`.
- ISO di Rocky: boot (solo installer, pacchetti dalla rete), minimal (installer + pacchetti per un sistema base), dvd (repository BaseOS e AppStream completi, desktop compresi).

## Decisioni prese

- Installare una VM Rocky nuova per lo Step 5 e lasciare quella esistente per il lab di scripting.
- Nuova VM Rocky: `/home` e `/var` separati (LVM), ISO minimal.
- Lasciare i 1,41 GiB fuori dal VG: diventeranno un esercizio (partizione `sda4`, `pvcreate`, `vgextend`, `lvextend`).

## File creati o modificati

| File | Motivo |
|---|---|
| `docs/resoconti-chat/2026-12-01-esercitazioni-step5-7.md` | Questo resoconto |
| `docs/README.md` | Aggiunto questo resoconto |

## Cose che devo fare io

- [ ] Verificare l'impronta SHA256 della ISO Rocky sul Mac
- [x] Step 5a/5b: VM Rocky installata e verificata con `lsblk`
- [ ] Step 5a/5b: finire l'installazione della VM Debian (LV `root`, `home`, `var`, `swap`; `tasksel` senza desktop)
- [ ] Esercizio in sospeso: MBR vuoto, 5 partizioni senza LVM → come si riempiono le 4 voci e che nomi hanno le partizioni
- [ ] Domanda in sospeso: su Debian con MBR e logiche, cosa mostrerebbe `lsblk` per la partizione estesa

- [ ] Più avanti: usare i 1,41 GiB liberi di `sda` per allargare un volume logico della VM Rocky

## Domande aperte / da riprendere

- Lab di scripting, lezione 01, problema 0, riga 14 (`date +%Y`, `$( … )`, backtick, domande «Dopo»): sospeso per le esercitazioni.
