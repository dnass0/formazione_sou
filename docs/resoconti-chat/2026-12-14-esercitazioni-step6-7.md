# Resoconto – 2026-12-14 – Esercitazioni Step 6 e 7

## Di cosa abbiamo parlato

1. Ripresa della Track 1: Step 6 (scadenze, cinque utenti, chiavi RSA, accesso ssh con chiave) e Step 7 (permessi, gruppo `foobar`, due PDF di esercizi).
2. PDF `shell_linux.pdf` e `15-soluzioni.pdf` copiati in `~/Desktop/Academy#8/docs`, la cartella del materiale dell'Academy che esisteva già.
3. Macchina scelta dall'utente: la VM Rocky 9.8 del lab di scripting, utente `dnasso` (non una delle VM dello Step 5).
4. `/etc/login.defs`: trovate `PASS_MAX_DAYS` e `PASS_WARN_AGE` ✅. `PASS_MAX_DAYS` portato a 90; al controllo delle 12:23 `PASS_WARN_AGE` era ancora 7.
5. Previsione «la password di un utente già esistente ora scade dopo 90 giorni?»: «no, conta 90 giorni da quando è stata impostata» ◐ (conclusione giusta, motivo no). Nella riga di `dnasso` in `/etc/shadow` l'età massima è ancora 99999. Conclusione dell'utente: il valore «viene letto quando crei l'utente e finisce in /etc/shadow» ✅.
6. Creato `test1` con `PASS_WARN_AGE` ancora a 7; corretto il file a 5, previsione «in `test1` resta uguale a prima» ✅. Domanda «posso modificare direttamente `/etc/shadow`?»: possibile da root, ma senza controlli né blocco.
7. `chage -d 5 test1` al posto di `-W 5` (errore riconosciuto dall'utente): ultimo cambio al 6/1/1970. Effetto previsto: «gli chiede di cambiarla, è scaduta dal 1970» ✅. Corretto con `-W 5` e `-d 20801`.
8. Creati `test2`–`test5` (primo tentativo con `newusers test2 …`, che vuole un file). Campo 2 = `!!`: «forse non c'è nessuna password impostata» ✅.
9. Stessa password per i cinque utenti con `sudo chpasswd`, letta dalla tastiera (prima proposta `awk | chpasswd` ❌; capito con `wc -l` senza input). Verificato con `su - test3`.
10. Previsione «password uguale, campo 2 uguale» ❌; dopo l'indizio sulle tre parti del campo: «è il sale, diverso per ogni utente» ◐.
11. Chiave RSA da 3072 bit creata sul Mac (`id_rsa`, con passphrase). «Va copiata quella pubblica» ✅. Copia sul server: prima proposta `scp`, poi `ssh-copy-id` e `~/.ssh/authorized_keys` ✅; opzione `-i` trovata dopo l'indizio su `identity_file` e un esempio su un caso diverso.
    Verificato nel log di `sshd`: `Accepted publickey for test1` alle 14:48. **Step 6 completo.**
12. Domanda: come non farsi chiedere la passphrase a ogni accesso.
13. `ssh-agent` e `ssh-add`: cosa succede dopo un riavvio del Mac? «Non lo so» → con la domanda su RAM e disco: «la RAM si svuota, il disco resta, quindi la richiede» ✅.
14. Step 7: `~/test/foo.log` creato con `touch`; `chmod +x` ha dato la `x` a tutti. Dopo l'indizio su `[chi][operazione][permessi]`: «avrei dovuto usare `chmod u+x`» ✅.
15. `groupadd` e `chgrp` ✅. Senza `sudo` il cambio di gruppo non riesce: «serve essere nel gruppo» ✅; fatto poi con `sudo`.
16. Previsione: `test1` non legge `/home/dnasso/test/foo.log` ✅, ma motivato con la lettura sulla directory ◐: manca la `x` (attraversamento) su `/home/dnasso`.
17. Domanda: come aggiungere `dnasso` a un gruppo (`usermod -aG`, rischio di `-G` senza `-a`).
18. Previsione con la sola `x` sulla home per gli altri: «`ls` riesce, `cat` fallisce», poi «riesce tutto» ❌; con la tabella dei permessi oggetto per oggetto: `ls /home/dnasso` fallisce, `cat` del file e `ls` di `~/test` riescono ◐.
19. `shell_linux.pdf`, esercizi (slide 34): es. 1 `ls /bin | grep ^c | wc -l` ✅ (68); es. 2 ✅ (`~/test/elenconomi.txt`); es. 3 svolto. Previsione su `lss /etc > prova.txt`: «esiste ed è vuoto, quindi è la shell che crea il file» ✅.
20. Es. 4 ✅ `ls -tu /usr/bin | head -n 10 > accessi.txt`, ma `-t` da sola letta come «data di creazione» ❌ (è la mtime: `man ls`, voce `--time`). Verificato l'ordine con le atime; `ls` assente dall'elenco per via di `relatime`.
21. Es. 5: «posso separare o una pipe sola?» → due righe, `>` nella prima e `>>` nella seconda ✅ (`primi_ultimi.txt`).
22. Domanda: perché il `;` prima di `}` in un gruppo `{ …; }` (parola riservata, riconosciuta solo all'inizio di un comando).
23. Es. 6 ✅ `ls -t /usr/sbin | head -n 8 > modifiche.txt`: `-t` ordina per modifica, non per accesso. **`shell_linux.pdf` completo.**
24. `15-soluzioni.pdf`, es. 1 (`stat` su quattro tipi di file; `X0` non esiste sulla VM, sostituito con `/run/udev/control`). Previsione sulla dimensione di `/dev/sda1`: «0, è solo un file che rappresenta il dispositivo» ✅; ma «la dimensione del dispositivo si controlla con `du`» ❌ (è `lsblk`).
25. Tipi di file riconosciuti da `stat`: `d`, `s`, `b`, `c` ✅.
26. Es. 2 (`touch` con data 1/1/1970): «la btime non si può cambiare» ✅, «la ctime cambia perché le date stanno nell'inode» ✅; spiegato il formato `[[CC]YY]MMDDhhmm[.ss]`.
27. Es. 2 ✅ `touch -t 197001010000 nullo`; la slide 12 dice che la ctime «non varia»: impreciso, prende l'ora attuale.
28. Es. 3 ✅ `mkdir -p` (primo tentativo con `-r`). Es. 4 ✅ `rm -f` su un file con permessi `000`.
29. Perché si può cancellare un file altrui: prima «root ignora i permessi» 🟨, poi «il permesso di scrittura sulla directory, che è di dnasso» ✅. Accennato lo sticky bit.
30. Es. 5 (`cp -a` contro `--preserve=all`): `-R` trovata subito; `-d` prima «non lavora sui link simbolici» 🟨, poi «con `-d` copia il link simbolico, senza copia il file a cui punta» ✅.
31. Es. 6 ✅ `tac`. Es. 7: `ls -l | head -n 5`, poi `ls -ltu | head -n6 | head -n5` ❌ (la voce `-u` di `man ls` letta come «`-lt` ordina per nome»; la riga `totale` contata come file); dopo la riduzione con `seq`: `ls -lt | head -n6 | tail -n5` ✅.

## Concetti spiegati

- Permessi: `chmod [chi][operazione][permessi]`, `r`/`w`/`x` sulle directory, chi può cambiare il gruppo di un file, cancellazione e `w` sulla directory.
- SSH: coppia di chiavi, `ssh-copy-id`, `authorized_keys`, passphrase, `ssh-agent`.
- `ls -t`, `-u`, `-l` combinate; atime, mtime, ctime, btime; tipi di file `d`, `s`, `b`, `c`; `cp -a`.
- `chage` (`-d`, `-W`, `-l`), `vipw -s`, `!!` nel campo 2 di `/etc/shadow`: [Capitolo 08](../libro/08-utenti-gruppi-password.md), paragrafo 5.

- `login.defs`, scadenza e preavviso, campi di `/etc/shadow`, scadenza della password contro scadenza dell'account: [Capitolo 08](../libro/08-utenti-gruppi-password.md), paragrafo 4.

## Decisioni prese

- Step 6 sulla VM del lab di scripting, con l'utente `dnasso`.
- Il materiale dell'Academy sta in `~/Desktop/Academy#8/docs`, fuori dal repo.

## File creati o modificati

- `docs/resoconti-chat/2026-12-14-esercitazioni-step6-7.md`: questo resoconto; aggiunto a `docs/README.md`.
- `docs/libro/08-utenti-gruppi-password.md`: paragrafi 4 e 5.
- `docs/ripasso/argomenti.md`: nuovi argomenti su `login.defs` e `chage`.

## Cose che devo fare io

- [ ] Snapshot della VM
- [x] `PASS_MAX_DAYS` a 90 e `PASS_WARN_AGE` a 5
- [x] Step 6: cinque utenti (`test1`–`test5`)
- [x] Step 6: stessa password per tutti
- [x] Step 6: coppia di chiavi RSA e accesso ssh con chiave
- [x] Step 7: `foo.log`, permessi, gruppo `foobar`
- [x] Step 7: esercizi di `shell_linux.pdf`
- [~] Step 7: esercizi di `15-soluzioni.pdf`: fatti 1–7, restano 9–16 (l'8 non esiste)
- [ ] Spuntare in `PIANO_STUDIO.md` lo Step 6

## Domande aperte / da riprendere

- **Si riparte da:** es. 9 di `15-soluzioni.pdf` (`cut` su `/etc/passwd`, separatore e campi 1 e 7, in `~/test/utenti-shell.txt`, 33 righe attese), con la domanda «cosa stampa `cut` senza separatore?». Poi 10 (`sort` per GID), 11–13 (`find`), 14 (top ten), 15 (`find -exec`, solo in una directory di prova), 16 (`grep` ricorsivo).
- Facoltativo: passphrase nel Portachiavi (`~/.ssh/config`); la stessa chiave RSA sulla VM Debian.
- Da scrivere nel libro: chiavi SSH e agente, permessi su file e directory, `find` e gli strumenti dei due PDF.

- Ripasso: restano il settimanale, il mensile e il recupero generale.
