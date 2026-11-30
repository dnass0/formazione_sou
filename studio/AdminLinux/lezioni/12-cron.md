---
tags:
  - lezione
  - adminlinux
aliases:
  - AdminLinux 12 — Pianificare con cron
---
# AdminLinux 12 — Pianificare con cron

Il demone `crond` si sveglia ogni minuto, legge le tabelle dei lavori e lancia quelli il cui orario corrisponde a quel minuto. Guida: capitolo 12.

Il problema 3 usa gli utenti della [lezione 06](06-utenti-gruppi.md).

```sh
./prepara.sh 12 && cd palestra/l12
```

## La mappa

| # | Problema | Tipo | Stato |
|---|---|---|---|
| 0 | Previsioni — leggere una crontab | Previsioni | — |
| 1 | Il battito | Sistema (senza sudo) | — |
| 2 | `p2.cron` — cinque orari | Riga | — |
| 3 | Chi può usare cron | Sistema | — |

---

## Problema 0 — Previsioni

**Situazione.** Una riga di crontab si legge in cinque campi di tempo più un comando. Prima di scriverne una, sapere leggere quelle che ci sono.

> [!info] Il contesto
> **Lo scenario.** Backup notturni, pulizie settimanali, rapporti a fine mese: tutto ciò che si ripete con un orario fisso.
> - **cron** (greco *chrónos*, «tempo»): il servizio che esegue i lavori a orari stabiliti. Su Rocky il pacchetto è `cronie` e il demone `crond`.
> - **crontab** (*cron table*): la tabella dei lavori di un utente. Si modifica con `crontab -e`, mai a mano in `/var/spool/cron`.
> - **I cinque campi**: minuto, ora, giorno del mese, mese, giorno della settimana (0 e 7 = domenica).
>
> **Perché conta.** Un asterisco al posto di uno zero fa partire un backup ogni minuto di un'ora intera invece che una volta.

**Compito.** Per ogni riga di crontab scrivi **in italiano** quando scatta; poi controlla in `man 5 crontab`.

```text
0 3 * * *       /usr/local/bin/backup
*/15 9-18 * * 1-5   /usr/local/bin/controllo
0 0 1 1 *       /usr/local/bin/auguri
30 23 * * 0     /usr/local/bin/settimanale
* * * * *       /usr/local/bin/battito
@reboot         /usr/local/bin/avvio
```

Poi, sulla VM, prevedi e lancia:

```sh
crontab -l
cat /etc/crontab
ls /etc/cron.d /etc/cron.daily
ls -l /etc/cron.allow /etc/cron.deny
```

**Verifica.** A mano, con Claude.

**Dopo.** Perché le righe di `/etc/crontab` hanno un campo in più rispetto a quelle di `crontab -e`? Dove finisce l'output di un lavoro di cron, se non lo redirigi?

---

## Problema 1 — Il battito

**Situazione.** Vuoi la prova che cron lavora per te: un segno lasciato ogni due minuti.

> [!info] Il contesto
> **Lo scenario.** Prima di affidare a cron un lavoro importante, si controlla che parta davvero, con l'ambiente che ha cron e non con il tuo.
> - **Ambiente di cron**: cron lancia i lavori con un PATH minimo e senza la tua cartella corrente. Per questo nei lavori si scrivono percorsi assoluti.
>
> **Perché conta.** «A mano funziona, da cron no» è uno dei guasti più comuni: quasi sempre è un percorso relativo o un PATH diverso.

**Compito.** Nella **tua** crontab (non in quella di root) aggiungi un lavoro che lancia `dati/battito.sh` di questa lezione ogni due minuti. Lo script scrive l'ora in `dati/battito.txt`.

**Verifica.** Aspetta qualche minuto, poi `../../verifica.sh 12 1`.

> [!question]- Indizio 1
> Qual è il percorso assoluto di `dati/battito.sh`? `pwd` ti aiuta.

> [!question]- Indizio 2
> «Ogni due minuti» nel campo dei minuti: come si scrive un passo, secondo `man 5 crontab`?

**Dopo.** In quale file è finita la tua riga, e perché non puoi modificarlo direttamente? Come vedi nel journal che cron l'ha lanciata? Togli il lavoro alla fine della lezione: con quale comando?

---

## Problema 2 — `p2.cron`

**Situazione.** Ti mandano cinque richieste di pianificazione. Le scrivi in un file di prova prima di installarle.

> [!info] Il contesto
> **Lo scenario.** Le richieste arrivano a parole («nei giorni feriali alle sei») e vanno tradotte in campi senza ambiguità.
> - **Intervallo, elenco, passo**: `1-5`, `1,3,5`, `*/10`. Si possono combinare: `0-30/10`.
>
> **Perché conta.** Un lavoro che scatta anche il sabato, o mai, si scopre settimane dopo.

**Compito.** Crea `p2.cron` nella cartella della lezione con cinque righe, nell'ordine, ognuna con i cinque campi e un comando qualsiasi (per esempio `true`):

1. ogni giorno alle 02:30;
2. dal lunedì al venerdì alle 18:00;
3. ogni 10 minuti;
4. il primo giorno di ogni mese a mezzanotte;
5. ogni ora in punto dalle 8 alle 20 comprese, solo il sabato e la domenica.

Il correttore accetta tutte le scritture equivalenti (`1-5` o `mon-fri`, `@monthly`...). Non installare `p2.cron` come crontab.

**Verifica.** `../../verifica.sh 12 2`

> [!question]- Indizio 1
> `man 5 crontab` ha esempi per ognuna di queste forme. Quale numero è la domenica?

> [!question]- Indizio 2
> Nella riga 5, «dalle 8 alle 20 comprese» e «in punto» stanno in due campi diversi: quali?

**Dopo.** `0 0 13 * 5` scatta il venerdì 13 o ogni venerdì e ogni 13? Leggi in `man 5 crontab` la nota sui due campi dei giorni.

---

## Problema 3 — Chi può usare cron

**Situazione.** `fabio` è un account tecnico: non deve poter programmare lavori. Gli altri utenti sì.

> [!info] Il contesto
> **Lo scenario.** Un account di servizio compromesso che può usare cron è un attaccante che lascia dietro di sé un lavoro che si riattiva ogni notte.
> - **`/etc/cron.allow` e `/etc/cron.deny`**: se esiste `cron.allow`, possono usare `crontab` solo gli utenti elencati; altrimenti tutti tranne quelli di `cron.deny`. Root può sempre.
>
> **Perché conta.** Creare `cron.allow` vuoto per sbaglio toglie cron a tutti in un colpo.

**Compito.** Con `sudo`, fai in modo che `fabio` non possa usare `crontab`, mentre `elena` continua a poterlo usare.

**Verifica.** `sudo ../../verifica.sh 12 3`

> [!question]- Indizio 1
> Sulla VM esiste già uno dei due file? Cosa c'è dentro? Quale dei due ti conviene, per vietare a una sola persona?

**Dopo.** Se aggiungessi `fabio` anche a `cron.allow`, chi vincerebbe? Prova a dirlo, poi controlla in `man crontab`.

---

## Diario

Domande numerate, risposte e correzioni di questa lezione.

## Sintesi

Da scrivere a lezione finita, con le tue parole.

---

← [Lezione 11](11-systemd.md) · ↑ [Il percorso](00-percorso.md) · → [Lezione 13](13-rete.md)
