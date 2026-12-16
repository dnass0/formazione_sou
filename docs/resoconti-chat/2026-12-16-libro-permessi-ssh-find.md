# Resoconto – 2026-12-16 – Libro: permessi, SSH e `find`; avvio del lab track1Vagrant

## Di cosa abbiamo parlato
1. Ripresa: lab `track1Vagrant` pronto ma non iniziato; Vagrant non ancora installato sul Mac (`vagrant: command not found`); ripasso quotidiano del 16/12 non fatto.
2. Domanda «cosa intendi che sul libro mancano le parti?»: permessi, SSH/agente e `find`, trattati il 14 e 15/12, erano rimasti solo nei resoconti come «da scrivere».
3. Richiesta: scriverli subito e da ora tenere il libro aggiornato senza rimandare.

## Concetti spiegati
Nessun concetto nuovo: è stato messo nel libro ciò che era già stato visto il 14 e 15/12.
- Permessi: [Capitolo 05](../libro/05-permessi.md).
- SSH, chiavi, `authorized_keys`, passphrase, `ssh-agent`: [Capitolo 19](../libro/19-ssh.md).
- `find`: [Capitolo 03, paragrafo 10](../libro/03-shell-strumenti-essenziali.md).

## Decisioni prese
- Gli argomenti trattati entrano nel libro nella stessa sessione, senza lasciarli come voce aperta nel resoconto.

## File creati o modificati
- `docs/libro/05-permessi.md`, `docs/libro/19-ssh.md`: capitoli nuovi, con esempi provati sulla VM il 16/12 in una cartella temporanea.
- `docs/libro/03-shell-strumenti-essenziali.md`: paragrafo 10 su `find`, con tabelle, errori, esercizi, domande e cronologia.
- `docs/libro/README.md`: capitoli 05 e 19 «in corso», `find` nel titolo del 03.
- `docs/libro/glossario.md` e PDF: 14 voci nuove; nuovi link in `chmod` e `ssh`.
- `docs/libro/pdf/`: libro e glossario rigenerati.

## Cose che devo fare io
- [ ] Ripasso quotidiano del 16/12 (o «salta»)
- [ ] Installare Vagrant dal sito ufficiale
- [ ] Lab track1Vagrant, lezione 01, problema 0

## Domande aperte / da riprendere
- Ripasso settimanale, mensile e recupero in sospeso.
- Durante le prove sulla VM il gruppo di `~/test` è stato cambiato per errore in `wheel` e subito rimesso a `dnasso` (cambia solo la ctime della cartella).
