# Resoconto – 2026-12-18 – Ripresa di trap e wait (Step 8, script 7)

## Di cosa abbiamo parlato
1. Rispiegato lo script `07-progress-bar2.sh` di `scmirroring` partendo dal resoconto del 16/12: sintassi di `trap`, i due processi (A = script, B = blocco `{ … } &`), linea del tempo dei puntini.
2. Percorso completo: avvio con lo shebang, `fork` del blocco, `$!`, le due trappole, stop normale con `kill -USR1` e `wait`, percorso con Ctrl+C (B ignora `SIGINT` perché comando asincrono senza job control; senza la trappola su EXIT resterebbe orfano), codice 130.
3. `wait $pid` nel dettaglio: builtin, chiamata `waitpid()`, zombie, codice d'uscita del figlio, solo figli propri (altrimenti 127).
4. Domanda dell'utente: `wait` blocca anche B? No: ferma solo A; B scrive sul terminale col suo descrittore 1, senza passare da A. L'utente ha individuato da solo che a fermare i puntini è `trap "exit" SIGUSR1` in B.
5. Commento «Stop the progress bar» su `wait`: descrive la coppia `kill` + `wait` (chiedere lo stop e assicurarsi che sia avvenuto). Ipotesi dell’utente: `wait` serve a togliere la trappola di A solo dopo la morte di B, per evitare errori con Ctrl+C; messa alla prova con un caso (Ctrl+C subito dopo `trap EXIT`, senza `wait`). Risposta giusta: B muore comunque (USR1 già in attesa), quindi Ctrl+C non è il motivo. Se B si bloccasse, `wait` farebbe solo restare appeso A. Scopo vero: lo script finisce solo quando B non esiste più (niente orfano, codice di B raccolto). Proposto esperimento con `ps` su una copia senza `wait`.
6. `exit $?` finale: ridondante (`trap EXIT` vale 0, e a fine file bash esce comunque col codice dell’ultimo comando: `man bash` › *ARGUMENTS*, riga 129; `help exit`). Probabile intento: restituire il codice di B, che però `trap EXIT` sovrascrive.

## Concetti spiegati
- Il gestore di una trappola parte quando finisce il comando esterno in corso (`man bash` › *SIGNALS*, riga 2875).
- I comandi asincroni ignorano `SIGINT` e `SIGQUIT` senza job control (`man bash` › *SIGNALS*, riga 2859).
- `wait` (`help wait`; `man bash` riga 6128; `man 2 wait` riga 36 per gli zombie).
- Libro: capitolo su segnali e `trap` ancora da aggiungere (vedi sotto).

## Decisioni prese
- Nessuna.

## File creati o modificati
- `docs/resoconti-chat/2026-12-18-trap-scmirroring.md`, `docs/README.md`.

## Cose che devo fare io
- [ ] (facoltativo) Aggiungere a `spiegazioni/07.md` il motivo della trappola su EXIT: B ignora Ctrl+C.

## Domande aperte / da riprendere
- Esperimento `ps` su `/tmp/senza-wait.sh`: c’è la riga di B? Con quale PPID? (in attesa)
- Come far uscire lo script con il codice di B? (in attesa)
- Libro: scrivere la parte su segnali, `trap`, `kill`, `wait`.
