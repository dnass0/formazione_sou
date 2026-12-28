# Resoconto – 2026-12-28 – Creazione del manuale dei comandi

## Di cosa abbiamo parlato

1. L'utente ha chiesto un terzo «libro», accanto al libro di testo e al glossario: un manuale di tutti i comandi affrontati dall'inizio del corso, con esempi utili e tutte le opzioni usate, in ordine di importanza. La forma l'ha lasciata scegliere a Claude.
2. Comandi e opzioni raccolti da capitoli, glossario, lezioni, script, resoconti e registri del terminale. Scritto [`docs/libro/comandi.md`](../libro/comandi.md).
3. Esempi eseguiti su una VM Rocky Linux 9.8 creata apposta e poi cancellata; righe del `man` lette sulla stessa VM.
4. Durante la stesura sono state concluse le lezioni 03 e 04 di track1Vagrant: opzioni ed errori di quelle lezioni sono entrati nel manuale (`docker run`, `vagrant ssh -c`, `if` con un comando).
5. Aggiunto il manuale ai due script dei PDF (Typst e LaTeX).

## Concetti spiegati

Nessuno nuovo: ogni voce rimanda al capitolo del libro che spiega il meccanismo.

## Decisioni prese

- Tre modi di cercare: per obiettivo («Cosa voglio fare»), per nome (indice alfabetico), per tema (le sezioni).
- Ogni voce: nome sciolto, forma, opzioni in ordine di utilità, esempio con output vero, errori da non rifare, riga del `man`, capitolo.
- Il segno ° indica comandi e opzioni visti in una spiegazione ma mai lanciati. Si toglie al primo uso.
- Le opzioni che rispondono a un esercizio ancora aperto restano fuori finché l'esercizio non è concluso.
- Regola in `CLAUDE.md`: il manuale si aggiorna a ogni sessione, come il glossario.
- `genera-pdf.sh` e `genera-latex.sh` accettano i nomi di ciò che serve (`libro`, `glossario`, `comandi`); senza nomi generano tutto.

## File creati o modificati

- `docs/libro/comandi.md`: il manuale.
- `docs/libro/pdf/comandi.pdf`, `comandi.lua`, `stile-comandi.typ`: PDF Typst, con i numeri di pagina nei rimandi. Il filtro avvisa se una voce manca dall'indice alfabetico.
- `docs/libro/latex/comandi.pdf`, `comandi.tex`, `stile-comandi.tex`: versione LaTeX di prova.
- `docs/libro/pdf/genera-pdf.sh`, `docs/libro/latex/genera-latex.sh`: terzo documento e scelta di cosa generare.
- `README.md`, `docs/README.md`, `docs/libro/README.md`, `PIANO_STUDIO.md`: rimandi al manuale.
- `CLAUDE.md`: la regola sul manuale.

## Cose che devo fare io

- [ ] Sfogliare il manuale e segnalare i comandi mancanti, soprattutto delle prime cinque settimane: di quelle resta poca traccia scritta
- [ ] Scegliere fra PDF Typst e PDF LaTeX (in sospeso dal 16/12)
- [ ] Prima di usare di nuovo `esercizi/extras/bash/sh/delete-30.sh`: prevedere che cosa fa a un file modificato ieri, poi rileggere il commento in cima
- [ ] Commit e push

## Domande aperte / da riprendere

- `genera-pdf.sh` chiede margini di 2,2 × 2,5 cm, ma con la versione di pandoc installata l'opzione non ha effetto: libro e glossario escono con margini di circa 3,2 cm. Nel manuale è corretto; per gli altri due è da decidere.
