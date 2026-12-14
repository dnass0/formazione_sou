# Capitolo 08 – Utenti, gruppi, password e sudo

> Capitolo **in corso**: per ora contiene solo le basi emerse dal test d'ingresso della settimana 6. Verrà completato quando affronteremo l'argomento.

## Obiettivi

Alla fine del capitolo (per ora) saprai:

- distinguere i comandi `passwd` e `chpasswd`;
- spiegare come sono salvate le password in `/etc/shadow` e perché non si modificano a mano;
- distinguere **hash** e **cifratura**.

## Prerequisiti

- Capitolo 03, paragrafo 7 (documentazione locale: `passwd(1)` e `passwd(5)`).
- Capitolo 04, paragrafo 3 (l'inode contiene UID e GID come numeri).

---

## Teoria

### 1. Cambiare una password: `passwd` e `chpasswd`

- **`passwd`** cambia la password di **un** utente in modo interattivo: senza argomenti la tua, con il nome di un utente (da root) quella di quell'utente.
- **`chpasswd`** legge righe `nome:password` dallo **standard input** e aggiorna **molti utenti insieme**. È pensato per gli script, e si usa con una redirezione o una pipe (capitolo 03).

### 2. Dove stanno le password: `/etc/shadow`

`/etc/passwd` contiene l'elenco degli utenti ed è leggibile da tutti. Le password stanno invece in `/etc/shadow`, leggibile solo da root. Il secondo campo di ogni riga ha questa forma:

```
$6$<sale>$<hash>
```

- `6` indica l'algoritmo usato (SHA-512).
- Il **sale** (*salt*) è una stringa casuale diversa per ogni utente, mescolata alla password prima del calcolo. Così due utenti con la stessa password hanno valori diversi nel file.
- L'**hash** è il risultato del calcolo.

### 3. Hash e cifratura

| | Cifratura | Hash |
|---|---|---|
| Reversibile? | sì, con la chiave | **no**, è a senso unico |
| Scopo | nascondere dati per poterli rileggere | verificare un dato senza conservarlo |

Al login il sistema **non** "decifra" la password salvata. Calcola l'hash di quello che hai digitato, con lo stesso sale, e lo **confronta** con quello nel file. Se coincidono, la password è giusta.

Conseguenze:
- se scrivessi una password **in chiaro** in `/etc/shadow`, il confronto fallirebbe sempre, perché il sistema confronterebbe l'hash di quello che digiti con il testo in chiaro: l'utente non riuscirebbe ad accedere. Per questo il file si modifica solo con gli strumenti appositi;
- nemmeno **root** può leggere la tua password: la può solo **reimpostare**.

### 4. La scadenza delle password: `/etc/login.defs` e `/etc/shadow`

**`login.defs`** (*login definitions*, «definizioni per il login») è un file di configurazione con una regola per riga, nella forma `NOME valore`; le righe che iniziano con `#` sono commenti. Due regole riguardano la scadenza (*password aging*, «invecchiamento»):

- `PASS_MAX_DAYS`: età massima della password, in giorni;
- `PASS_WARN_AGE`: giorni di preavviso prima della scadenza.

Questi valori sono solo **predefiniti per gli utenti nuovi**. Quando si crea un utente, vengono letti e copiati nella sua riga di `/etc/shadow`; da quel momento conta ciò che è scritto lì. Modificare `login.defs` quindi non cambia gli utenti già esistenti: per questo va fatto **prima** di crearli.

I campi di `/etc/shadow`, separati da `:`:

| Campo | Contenuto |
|---|---|
| 1 | nome utente |
| 2 | hash della password |
| 3 | ultimo cambio, in giorni dal 1° gennaio 1970 |
| 4 | età minima: giorni da aspettare prima di poter cambiare di nuovo la password |
| 5 | età massima (`99999`, circa 273 anni: in pratica non scade mai) |
| 6 | giorni di preavviso |
| 7 | giorni di tolleranza dopo la scadenza |
| 8 | data di scadenza dell'account, in giorni dal 1° gennaio 1970 |
| 9 | riservato |

Il conteggio parte dall'ultimo cambio (campo 3). La scadenza della **password** (campo 5) obbliga a sceglierne una nuova; quella dell'**account** (campo 8) impedisce l'accesso anche con la password giusta.

Nel campo 2 può comparire `rounds=100000` tra l'algoritmo e il sale: è il numero di ripetizioni del calcolo, che rallenta chi prova molte password.

### 5. Cambiare le scadenze di un utente esistente: `chage`

**`chage`** (*change age*, «cambia l'età») modifica i campi di scadenza nella riga di un utente in `/etc/shadow`. Forma generale: `chage [opzioni] utente`.

| Opzione | Nome lungo | Campo |
|---|---|---|
| `-d` | `--lastday` | 3, ultimo cambio: giorni dal 1° gennaio 1970 oppure `AAAA-MM-GG` |
| `-M` | `--maxdays` | 5, età massima |
| `-W` | `--warndays` | 6, preavviso |
| `-l` | `--list` | nessuno: elenca le regole in forma leggibile |

Esempio di errore: `chage -d 5 utente` non imposta 5 giorni di preavviso, ma sposta l'ultimo cambio al 6 gennaio 1970. Con età massima 90 la password risulta scaduta dal 6 aprile 1970, e al primo accesso va cambiata.

Modificare `/etc/shadow` con un editor è possibile da root, ma non c'è controllo sugli errori né blocco contro le scritture di altri programmi. `vipw -s` mette almeno il blocco.

**`!!` nel campo 2.** È ciò che si trova dopo `useradd`, prima di impostare una password. Nessun hash può valere `!!`, quindi nessuna password digitata può coincidere: l'accesso con password è impossibile, ma altri metodi (per esempio una chiave SSH) non passano da questo confronto.

---

## Comandi e file di riferimento

| Comando / file | A cosa serve | Documentazione |
|---|---|---|
| `passwd` | Cambia la password di un utente | `man 1 passwd` |
| `chpasswd` | Cambia le password di molti utenti da stdin | `man 8 chpasswd` |
| `/etc/passwd` | Elenco degli utenti | `man 5 passwd` |
| `/etc/shadow` | Hash delle password e scadenze | `man 5 shadow` |
| `chage` | Cambia le scadenze della password di un utente | `man 1 chage` |
| `/etc/login.defs` | Valori predefiniti per gli utenti nuovi | `man 5 login.defs` |

## Errori comuni e troubleshooting

- **Dire che le password in `/etc/shadow` sono "cifrate":** sono hash.
- **Modificare `/etc/shadow` a mano** per cambiare una password.
- **Usare `chpasswd` per un solo utente in modo interattivo:** è pensato per l'uso da script.

## Collegamento con l'esame EX200

Obiettivo *"Manage users and groups"*: *Create, delete, and modify local user accounts*; *Change passwords and adjust password aging for local user accounts*.

## Esercizi

1. Apri `/etc/shadow` in sola lettura e individua, per il tuo utente, l'algoritmo e il sale. Perché il comando per aprirlo richiede i privilegi di root?
2. Crea due utenti di prova con la stessa password. Confronta i loro campi in `/etc/shadow`. Cosa noti, e perché?
3. Usando `chpasswd` e una redirezione, cambia la password dei due utenti di prova in un solo comando, leggendo da un file. Poi cancella quel file: perché è importante farlo?

## Domande di autoverifica

1. Che differenza c'è tra `passwd(1)` e `passwd(5)`?
2. Perché root non può leggere la tua password?
3. A cosa serve il sale?
4. Cosa succede al login se nel campo della password c'è la password in chiaro?

## Fonti

- `man 1 passwd`, `man 8 chpasswd`, `man 5 passwd`, `man 5 shadow`, `man 3 crypt`

## Cronologia

- 2026-11-16: capitolo iniziato dal test d'ingresso della settimana 6 (domanda 8): `passwd` e `chpasswd`, formato di `/etc/shadow`, hash e cifratura.
- 2026-12-14: paragrafo 4, scadenza delle password, `/etc/login.defs` e campi di `/etc/shadow` (Step 6 dell'Academy); paragrafo 5, `chage` e `!!`.
