# Capitolo 26 – SSH e trasferimento sicuro dei file

> Capitolo **in corso**: nasce il 2026-12-16 dallo Step 6 delle esercitazioni (14/12: coppia di chiavi RSA sul Mac, accesso con chiave all'utente `test1` della VM, passphrase e `ssh-agent`). Configurazione di `sshd`, `scp`/`sftp` e inoltro di porte verranno dopo.

## Obiettivi

Alla fine del capitolo (per ora) saprai:

- spiegare cosa sono una chiave privata e una pubblica, e quale delle due si copia;
- spiegare cosa succede, nell'ordine, quando entri in un server con una chiave;
- installare la tua chiave pubblica sul server e sapere in quale file finisce;
- spiegare a cosa serve la passphrase e cosa fa `ssh-agent`;
- capire perché, dopo un riavvio, la passphrase viene chiesta di nuovo.

## Prerequisiti

- Capitolo 05 (permessi: `sshd` controlla quelli di `~/.ssh`).
- Capitolo 08 (utenti e home).
- Capitolo 16 (porte; l'inoltro di porta 2222 → 22 di VirtualBox).

---

## Teoria

### 1. Cos'è SSH

**Il nome**: *Secure SHell*, «shell sicura». Nato nel 1995 (Tatu Ylönen, Università di Helsinki) per sostituire `telnet` e `rsh`, che mandavano tutto in chiaro, password comprese. Su Linux e sul Mac si usa **OpenSSH**: sulla VM la versione 9.9p1, sul Mac 9.9p2.

Due programmi distinti:

- `ssh`, il **client**, che lanci tu (sul Mac);
- `sshd`, il **server** (*SSH daemon*), un servizio di systemd sempre in ascolto sulla porta TCP 22 della VM.

Il client apre una connessione TCP verso la porta 22, i due si accordano su una cifratura e da lì in poi tutto viaggia cifrato. Solo dopo il server chiede: «chi sei, e come lo dimostri?». È l'**autenticazione**, e i modi principali sono due: la password dell'utente sul server, oppure una **chiave**.

Nel lab il Mac raggiunge la VM con `ssh -p 2222 dnasso@127.0.0.1`: la porta 2222 del Mac è inoltrata da VirtualBox alla porta 22 della VM (capitolo 16).

### 2. La coppia di chiavi

La crittografia **a chiave pubblica** (o asimmetrica) usa due chiavi legate matematicamente:

- la **chiave privata** resta solo a te, sul tuo computer, e non si copia mai;
- la **chiave pubblica** si ricava dalla privata e si può dare a chiunque.

Con la privata si **firma** un dato; con la pubblica chiunque verifica che quella firma l'ha fatta proprio quella privata. Dalla pubblica non si risale alla privata in un tempo ragionevole.

La coppia si crea con `ssh-keygen` (*SSH key generator*). L'algoritmo si sceglie con `-t` (*type*: `rsa`, `ed25519`, `ecdsa`…) e, per RSA, la lunghezza con `-b` (*bits*). Lo Step 6 chiedeva RSA a 3072 bit. Sul Mac, il 16/12:

```
-rw-------  1 dnasso  staff  2675 14 Dic 14:37 id_rsa
-rw-r--r--  1 dnasso  staff   590 14 Dic 14:37 id_rsa.pub
```

- `id_rsa`: la privata. Permessi `600`, solo il proprietario la legge (capitolo 05). `ssh` rifiuta di usare una privata leggibile da altri.
- `id_rsa.pub`: la pubblica, una sola riga di testo (tipo, chiave in base64, commento). Permessi `644`: non è un segreto.

Nella stessa cartella c'è anche `id_ed25519`, una coppia di tipo Ed25519 creata il 10/11.

### 3. Installare la chiave pubblica sul server

Perché il server ti riconosca, la tua chiave **pubblica** deve stare in un file della home dell'utente con cui entri, **sul server**:

```
~/.ssh/authorized_keys
```

Il nome dice cosa contiene: le chiavi «autorizzate» a entrare come quell'utente, una per riga. Se entri come `test1`, conta `/home/test1/.ssh/authorized_keys`, non quello di `dnasso`.

Il file si può scrivere a mano, ma lo strumento fatto apposta è `ssh-copy-id`: entra nel server con la password, crea `~/.ssh` e `authorized_keys` se mancano, con i permessi giusti, e **aggiunge in fondo** la tua chiave pubblica. Con `-i` (*identity*) si sceglie quale chiave installare (`man ssh-copy-id` › *DESCRIPTION*, opzione `-i`). Il 14/12 la prima idea è stata `scp`, che copia il file ma non lo aggiunge ad `authorized_keys` e non sistema i permessi.

**I permessi contano.** Con l'opzione `StrictModes` (attiva di default, `man sshd_config`) `sshd` ignora `authorized_keys` se la home, `~/.ssh` o il file stesso sono scrivibili da altri: chi potesse scriverci potrebbe aggiungere la propria chiave. Sulla VM, il 16/12:

```
drwx------. 2 dnasso dnasso   29 10 nov 10.00 .ssh
-rw-------. 1 dnasso dnasso  112 10 nov 10.00 authorized_keys
```

### 4. Cosa succede quando entri con la chiave

Nell'ordine:

1. `ssh` apre la connessione TCP e si accorda con `sshd` sulla cifratura (paragrafo 6 per la verifica del server).
2. `ssh` dice al server: «sono `test1` e vorrei usare questa chiave pubblica».
3. `sshd` cerca quella chiave in `/home/test1/.ssh/authorized_keys`. Se non c'è, passa ad altri metodi (per esempio la password).
4. Se c'è, il server chiede una prova: il client **firma**, con la privata, dei dati legati a quella sola connessione. La privata non lascia mai il Mac.
5. `sshd` verifica la firma con la chiave pubblica. Se torna, l'utente è autenticato e `sshd` gli avvia una shell.

Nel registro di `sshd` sulla VM, il 14/12 alle 14:48: `Accepted publickey for test1`. Per vedere i passi dal lato client: `ssh -v`.

> Manuale: `man ssh` › *AUTHENTICATION*, il paragrafo che inizia con *The file ~/.ssh/authorized_keys lists the public keys*.

### 5. Passphrase e `ssh-agent`

**La passphrase** (*pass phrase*, «frase d'accesso»: come una password, ma può essere una frase intera) **cifra la chiave privata sul disco**. Se qualcuno copia `id_rsa`, senza passphrase non lo può usare. Il prezzo: ogni volta che `ssh` deve firmare, deve prima decifrare la privata, e quindi chiede la passphrase.

**L'agente.** `ssh-agent` è un processo che tiene in **memoria (RAM)** le chiavi private già decifrate. Con `ssh-add` gli passi una chiave: chiede la passphrase **una volta**, decifra la chiave e la consegna all'agente. Da lì in poi `ssh` non legge più il file: chiede all'agente di firmare, attraverso un socket il cui percorso sta nella variabile d'ambiente `SSH_AUTH_SOCK`. Sul Mac l'agente lo avvia il sistema (launchd) a ogni login. `ssh-add -l` elenca le chiavi caricate; il 16/12 sul Mac rispondeva `The agent has no identities.`

**Dopo un riavvio.** Il 14/12, alla domanda «cosa succede dopo un riavvio del Mac?», la risposta ragionata è stata: la RAM si svuota, il disco resta. L'agente e le chiavi decifrate spariscono; sul disco c'è solo `id_rsa`, ancora cifrata. Quindi la passphrase viene chiesta di nuovo, al primo `ssh` o al prossimo `ssh-add`.

Sul Mac si può far ricordare la passphrase al **Portachiavi** di macOS (opzioni `UseKeychain` e `AddKeysToAgent` in `~/.ssh/config`): è facoltativo e lo affronteremo se servirà.

> Manuale: `man ssh-agent` › *DESCRIPTION*; `man ssh-add` › *DESCRIPTION*.

### 6. Il server si presenta: `known_hosts`

Anche il **server** ha una coppia di chiavi (in `/etc/ssh/ssh_host_*_key`). Alla prima connessione `ssh` mostra l'impronta (*fingerprint*) della chiave del server e chiede se fidarsi. Se rispondi `yes`, la salva in `~/.ssh/known_hosts` sul client. Alle connessioni successive la confronta: se cambia, `ssh` si rifiuta di proseguire, perché potrebbe esserci qualcuno in mezzo che si finge il server. Succede anche, legittimamente, quando reinstalli una VM con lo stesso indirizzo e la stessa porta.

> Manuale: `man ssh` › *VERIFYING HOST KEYS*.

---

## Comandi e file di riferimento

| Comando / file | A cosa serve | Man page |
|---|---|---|
| `ssh [-p porta] utente@host` | entrare in un server | `ssh(1)` |
| `ssh -v` | vedere i passi dell'autenticazione | `ssh(1)` |
| `ssh-keygen -t … -b …` | creare una coppia di chiavi | `ssh-keygen(1)` |
| `ssh-copy-id -i` | installare una chiave pubblica sul server | `ssh-copy-id(1)` |
| `ssh-agent`, `ssh-add`, `ssh-add -l` | tenere le chiavi decifrate in memoria | `ssh-agent(1)`, `ssh-add(1)` |
| `~/.ssh/id_*`, `~/.ssh/id_*.pub` | chiave privata e pubblica (client) | `ssh(1)` › *FILES* |
| `~/.ssh/authorized_keys` | chiavi pubbliche ammesse (server) | `sshd(8)`, `ssh(1)` › *AUTHENTICATION* |
| `~/.ssh/known_hosts` | chiavi dei server già visti (client) | `ssh(1)` › *VERIFYING HOST KEYS* |
| `/etc/ssh/sshd_config` | configurazione del server (`PubkeyAuthentication`, `PasswordAuthentication`, `StrictModes`) | `sshd_config(5)` |

## Errori comuni e troubleshooting

- **Copiare la chiave privata sul server**: si copia solo la `.pub`.
- **Usare `scp` per installare la chiave**: il file arriva, ma non viene aggiunto ad `authorized_keys`.
- **Chiave installata nell'utente sbagliato**: conta la home dell'utente con cui entri.
- **Permessi troppo larghi su home, `~/.ssh` o `authorized_keys`**: `sshd` ignora la chiave e chiede la password.
- **Confondere passphrase e password**: la passphrase sblocca la chiave sul tuo computer, la password è quella dell'utente sul server.
- **Aspettarsi che l'agente ricordi la chiave dopo il riavvio**: la memoria si svuota.
- **`REMOTE HOST IDENTIFICATION HAS CHANGED`** dopo aver ricreato una VM: la vecchia chiave del server è in `known_hosts` (si toglie con `ssh-keygen -R`).

## Collegamento con l'esame EX200

- *Understand and use essential tools* › *Access remote systems using SSH*.
- *Manage security* › *Configure key-based authentication for SSH*.
- *Securely transfer files between systems* (da completare con `scp` e `sftp`).

## Esercizi

1. Con `ssh -v`, entra nella VM e trova nell'output la riga in cui il server accetta la tua chiave. Quale chiave è stata provata per prima?
2. Prevedi cosa succede se dai la scrittura al gruppo su `~/.ssh/authorized_keys` di `test1`. Verifica, poi rimetti i permessi a posto.
3. Carica `id_rsa` nell'agente, entra due volte nella VM e conta quante volte ti viene chiesta la passphrase. Poi svuota l'agente (cerca l'opzione in `man ssh-add`) e riprova.
4. Installa la chiave `id_ed25519` per `test2` e verifica che entri senza password.
5. Trova sulla VM le chiavi del server e confronta la loro impronta con quella salvata in `known_hosts` sul Mac.

## Domande di autoverifica

1. Perché la chiave pubblica si può dare a chiunque e la privata no?
2. In quale file e in quale home deve finire la chiave pubblica per entrare come `test1`?
3. Durante il login con chiave, la chiave privata viaggia sulla rete? Cosa viaggia invece?
4. Cosa protegge la passphrase, e da chi?
5. Dove tiene le chiavi `ssh-agent`, e perché dopo un riavvio la passphrase viene chiesta di nuovo?
6. Perché `sshd` controlla i permessi di `~/.ssh`?
7. A cosa serve `known_hosts`, e perché non è lo stesso file di `authorized_keys`?

## Fonti

- `man ssh` (*AUTHENTICATION*, *VERIFYING HOST KEYS*, *FILES*), `man ssh-keygen`, `man ssh-copy-id`, `man ssh-agent`, `man ssh-add`, `man sshd_config`.
- *Rocky Linux Admin Guide*, capitolo su SSH.
- Prove sul Mac e sulla VM Rocky 9.8 del lab, 14 e 16/12/2026.

## Cronologia

- 2026-12-18: rinumerato da capitolo 19 a capitolo 26 (file `19-…md` → `26-…md`) con la riorganizzazione della Parte I per il lab di reti: dopo il 16 vengono i capitoli base della pila, poi i servizi EX200, poi gli altri.
- 2026-12-16: capitolo creato dallo Step 6 (14/12): client e server, coppia di chiavi, `authorized_keys` e `ssh-copy-id`, `StrictModes`, i passi dell'autenticazione con chiave, passphrase, `ssh-agent` e il riavvio, `known_hosts`.
