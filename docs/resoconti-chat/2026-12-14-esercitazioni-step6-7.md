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

## Concetti spiegati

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
- [ ] Step 7: `foo.log`, permessi, gruppo `foobar`
- [ ] Step 7: esercizi di `shell_linux.pdf` e `15-soluzioni.pdf`

## Domande aperte / da riprendere

- Ripasso: restano il settimanale, il mensile e il recupero generale.
