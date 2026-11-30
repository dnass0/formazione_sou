---
tags:
  - lezione
  - adminlinux
aliases:
  - AdminLinux 09 — Processi
---
# AdminLinux 09 — Processi

Un processo è un programma in esecuzione: ha un numero (PID), un genitore (PPID), un utente, una priorità e una tabella di segnali che decide come reagisce quando qualcuno gli scrive. Guida: capitolo 9, 5.4 (`psmisc`), 5.5 (`watch`).

`prepara.sh 09` avvia quattro processi di prova (tre `ribelle.sh` e un `lab-genitore`). Rilanciarlo chiude quelli vecchi e ne avvia di nuovi.

```sh
./prepara.sh 09 && cd palestra/l09
```

## La mappa

| # | Problema | Tipo | Stato |
|---|---|---|---|
| 0 | Previsioni — vedere e governare i processi | Previsioni | — |
| 1 | Il calcolo lungo | Sistema (senza sudo) | — |
| 2 | I tre ribelli | Sistema (senza sudo) | — |
| 3 | Lo zombie | Sulla VM | — |

---

## Problema 0 — Previsioni

**Situazione.** Prima di intervenire su un processo bisogna saperlo trovare e leggere ciò che `ps` dice di lui.

> [!info] Il contesto
> **Lo scenario.** Un server lento, un programma bloccato, un lavoro da lasciare acceso dopo essersi scollegati: tutto passa da `ps`, dai segnali e dai job della shell.
> - **`ps`** (*process status*): una fotografia dei processi in quel momento. **`top`** (*table of processes*): la stessa cosa, aggiornata di continuo.
> - **Segnale**: un messaggio numerato che il kernel consegna a un processo. Il processo può gestirlo, ignorarlo o morire; SIGKILL e SIGSTOP non si possono né gestire né ignorare.
> - **Job** (inglese, «lavoro»): un comando lanciato dalla shell corrente, numerato da lei (`%1`, `%2`). Il PID è del kernel, il numero di job della shell.
> - **nice** (inglese, «gentile»): un processo con niceness alta è gentile con gli altri, chiede meno CPU. Va da -20 a 19.
>
> **Perché conta.** Un `kill -9` dato per primo non lascia al programma il tempo di salvare e chiudere i file: si comincia sempre con le buone.

**Compito.** Per ogni riga scrivi **prima** cosa ti aspetti, poi lanciala.

```sh
ps
ps -o pid,ppid,ni,stat,cmd -p $$
ps -ef | head -n 3
sleep 300 &
jobs
kill %1; jobs
kill -l 15
nice
nice -n 5 nice
pstree -p $$
top -b -n 1 | head -n 5
watch -n 1 date
```

(`watch` si chiude con `Ctrl`+`c`.)

**Verifica.** A mano, con Claude.

**Dopo.** Che differenza c'è fra `kill 1234` e `kill %1`? Perché `nice -n 5 nice` stampa quel numero? Cosa manda `Ctrl`+`c`, e cosa `Ctrl`+`z`?

---

## Problema 1 — Il calcolo lungo

**Situazione.** `dati/macina.sh` è un calcolo che dura ore. Lo vuoi lanciare adesso, chiudere il terminale e tornare domani, senza che rallenti il resto della macchina.

> [!info] Il contesto
> **Lo scenario.** Backup, compilazioni, conversioni: lavori lunghi lanciati via ssh, con la connessione che può cadere in ogni momento.
> - **SIGHUP** (*hang up*, «riagganciare»): il segnale mandato ai processi di un terminale quando il terminale si chiude. Il nome viene dai terminali collegati via modem.
> - **`nohup`** (*no hang up*): lancia un comando che ignora SIGHUP.
> - **Primo piano / secondo piano** (*foreground / background*): un comando in primo piano tiene occupato il terminale; con `&` va in secondo piano e restituisce subito il prompt.
>
> **Perché conta.** Un lavoro di tre ore che muore alla caduta della connessione va rifatto da capo, e magari ha lasciato dati a metà.

**Compito.** Dalla cartella della lezione, lancia `dati/macina.sh` in modo che:

- giri in secondo piano, lasciandoti il prompt;
- abbia niceness 15;
- sopravviva alla chiusura del terminale;
- scriva il suo output in `dati/macina.out` (non in `nohup.out`).

**Verifica.** `../../verifica.sh 09 1` (cerca il processo, legge la sua niceness, i segnali ignorati e dove finisce il suo stdout).

> [!question]- Indizio 1
> Ti servono tre ingredienti: `nohup`, `nice` e `&`. In che ordine si annidano su una riga sola?

> [!question]- Indizio 2
> `man nohup`: dove scrive se lo stdout è il terminale? Come glielo eviti, con ciò che sai sulle redirezioni?

> [!question]- Indizio 3
> Se l'hai già lanciato con la niceness sbagliata, non serve ucciderlo: quale comando cambia la priorità di un processo che gira?

**Dopo.** Chiudi davvero il terminale (o la sessione ssh), rientra e cerca il processo: chi è diventato il suo genitore? Da utente normale, puoi riportarlo a niceness 0? Perché?

---

## Problema 2 — I tre ribelli

**Situazione.** Tre copie di `dati/ribelle.sh` girano da quando hai preparato la lezione. Vanno chiuse tutte. Due sanno chiudere bene, se glielo chiedi con le buone; una ignora le buone maniere.

> [!info] Il contesto
> **Lo scenario.** Spegni un servizio rimasto appeso: prima chiedi di terminare, aspetti, e solo chi non risponde viene ucciso.
> - **SIGTERM** (*terminate*, 15): «per favore, termina». Il programma può intercettarlo per chiudere bene. È il segnale predefinito di `kill`.
> - **SIGKILL** (*kill*, 9): il kernel elimina il processo senza avvisarlo. Niente pulizia.
> - **`pkill` e `killall`**: mandano un segnale ai processi scelti per nome invece che per PID.
>
> **Perché conta.** Un processo ucciso con SIGKILL non scrive ciò che aveva in memoria e può lasciare file a metà o blocchi (*lock*) che impediscono di ripartire.

**Compito.** Chiudi tutti i processi `ribelle.sh`:

- prima chiedi a tutti di terminare, con il segnale gentile;
- solo chi resiste viene ucciso con la forza;
- alla fine nessun `ribelle.sh` deve girare, e `dati/chiusure.log` deve contenere la chiusura pulita dei due gentili.

**Verifica.** `../../verifica.sh 09 2`. Se sbagli, `../../prepara.sh 09` li riavvia.

> [!question]- Indizio 1
> Come li trovi tutti con il loro PID e la riga di comando completa? Prova `pgrep` con le opzioni `-a` o `-l`.

> [!question]- Indizio 2
> Dopo il primo segnale, rilancia la ricerca: chi è rimasto? Cosa dice `cat dati/chiusure.log`?

**Dopo.** Cosa fa esattamente `ribelle.sh` quando riceve SIGTERM? Leggilo (`cat dati/ribelle.sh`) e cerca `trap` in `help trap`. Perché il testardo non può ignorare anche SIGKILL? Infine: `pkill -f` confronta il modello con l'intera riga di comando di ogni processo. Cosa succede se lo lanci con `bash -c 'pkill -f ribelle'`, o da uno script che ha `ribelle` negli argomenti?

---

## Problema 3 — Lo zombie

**Situazione.** `prepara.sh` ha avviato anche un processo chiamato `lab-genitore`. Da qualche parte, accanto a lui, c'è un processo che non fa niente e non se ne va.

> [!info] Il contesto
> **Lo scenario.** Un programma scritto male crea figli e non raccoglie mai il loro stato di uscita. I figli morti restano nella tabella dei processi.
> - **Zombie** (probabilmente da una lingua bantu dell'Africa centrale, come il kikongo *nzambi*, «dio», o *zumbi*, «feticcio»; arrivato all'inglese attraverso il vudù di Haiti. L'origine esatta è incerta): un processo terminato il cui genitore non ha ancora letto il codice di uscita con `wait`. Non usa CPU né memoria, solo un posto nella tabella dei processi.
> - **Orfano**: un processo il cui genitore è morto. Viene adottato da systemd (PID 1), che raccoglie i figli morti.
>
> **Perché conta.** Uno zombie non si uccide: è già morto. Chi prova `kill -9` sullo zombie perde tempo; il problema è il genitore.

**Compito.** Senza leggere `prepara.sh`:

1. trova lo zombie: PID, stato, comando;
2. trova il suo genitore: PID e comando;
3. disegna la parentela con `pstree`;
4. fai sparire lo zombie e spiega perché il modo che hai scelto funziona.

**Verifica.** A mano, con Claude: raccontami i quattro passi.

**Dopo.** Quale lettera mostra `ps` nella colonna STAT per uno zombie? E per un processo sospeso con `Ctrl`+`z`? Cosa succederebbe con milioni di zombie?

---

## Diario

Domande numerate, risposte e correzioni di questa lezione.

## Sintesi

Da scrivere a lezione finita, con le tue parole.

---

← [Lezione 08](08-dischi-lvm.md) · ↑ [Il percorso](00-percorso.md) · → [Lezione 10](10-backup.md)
