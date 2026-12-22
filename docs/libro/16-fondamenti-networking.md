# Capitolo 16 – Fondamenti di networking: TCP/IP, porte, HTTP

> Capitolo **in corso**: nasce il 2026-12-10 dalle esercitazioni dello Step 5 (due VM in rete, Apache, `curl`). Subnetting e DNS sono ancora da scrivere.

## Obiettivi

Alla fine del capitolo (per ora) saprai:

- leggere l'output di `ip address show` riga per riga e trovare l'indirizzo IP di una macchina;
- dire quale parte di un indirizzo IPv4 è la rete e quale la macchina, con una maschera `/24`;
- descrivere come si apre una connessione TCP (SYN, SYN-ACK, RST);
- distinguere, dall'errore del client, `Connection refused`, `No route to host` e timeout, e dire chi ha risposto;
- spiegare cosa fa `curl` passo per passo, dalla URL alla pagina stampata;
- dire perché una porta in ascolto può non risultare aperta dall'esterno, e verificarlo con `ss`;
- descrivere il modello di funzionamento di `nc` e le sue diverse versioni.

## Prerequisiti

- Capitolo 03 (stdout e stderr, `man` e `less`).
- Capitolo 09 (codice di uscita, `$?`).
- Appendice B (rete tra le VM in VirtualBox): ancora da scrivere, per ora vedi il paragrafo 1.

---

## Teoria

### 1. Il laboratorio di partenza

Tutti gli esempi del capitolo si riferiscono a questa configurazione:

- due VM in VirtualBox, collegate alla **stessa «Rete con NAT»** (*NAT Network*): VirtualBox fa da router per entrambe, le VM si vedono tra loro ed escono su internet;
- VM **Rocky** con indirizzo `10.0.2.15`, VM **Debian** con indirizzo `10.0.2.3`, entrambe assegnate dal server DHCP di VirtualBox;
- sulla Rocky gira Apache (`httpd`), sulla Debian c'è `curl`.

Con il **NAT semplice** di VirtualBox (il default) ogni VM ha invece un router privato tutto suo: le VM escono su internet ma non si vedono tra loro.

### 2. Interfacce e indirizzi: `ip address show`

Il comando `ip` (pacchetto `iproute2`) ha la sintassi `ip OGGETTO COMANDO`: l'**oggetto** è la cosa di rete su cui si lavora (`address` = indirizzi, `link` = interfacce, `route` = rotte), il **comando** è cosa farne (`show` = mostra, il default). Gli oggetti si possono abbreviare: `ip address show`, `ip addr`, `ip a` sono lo stesso comando. Il vecchio `ifconfig` (pacchetto `net-tools`) è deprecato e spesso non installato; `ipconfig` è un comando di Windows.

Attenzione alla pagina di manuale: il comando è `ip(8)`. Se non è installata, `man ip` apre `ip(7)`, che descrive il protocollo IPv4 nel kernel; sul Mac apre `ip(4)`, perché macOS non ha il comando `ip`.

Output reale sulla Rocky:

```
1: lo: <LOOPBACK,UP,LOWER_UP> mtu 65536 qdisc noqueue state UNKNOWN group default qlen 1000
    link/loopback 00:00:00:00:00:00 brd 00:00:00:00:00:00
    inet 127.0.0.1/8 scope host lo
       valid_lft forever preferred_lft forever
    inet6 ::1/128 scope host
       valid_lft forever preferred_lft forever
2: enp0s3: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1500 qdisc fq_codel state UP group default qlen 1000
    link/ether 08:00:27:b0:c2:7b brd ff:ff:ff:ff:ff:ff
    inet 10.0.2.15/24 brd 10.0.2.255 scope global dynamic noprefixroute enp0s3
       valid_lft 534sec preferred_lft 534sec
    inet6 fe80::a00:27ff:feb0:c27b/64 scope link noprefixroute
       valid_lft forever preferred_lft forever
```

| Pezzo | Significato |
|---|---|
| `1:` `2:` | numero d'ordine dell'interfaccia nel kernel |
| `lo` | *loopback*: interfaccia finta, interna al kernel; i pacchetti non escono dalla macchina |
| `enp0s3` | scheda Ethernet virtuale: `en` = Ethernet, `p0` = bus PCI 0, `s3` = slot 3. Il nome viene dalla posizione hardware, quindi non cambia tra un avvio e l'altro |
| `UP`, `LOWER_UP` | l'interfaccia è accesa; il collegamento sottostante («il cavo») funziona |
| `BROADCAST`, `MULTICAST` | sa inviare a tutta la rete / a un gruppo di macchine |
| `mtu` | *Maximum Transmission Unit*: dimensione massima di un pacchetto in byte (1500 = standard Ethernet) |
| `qdisc` | *queueing discipline*: come il kernel accoda i pacchetti in uscita (`fq_codel` = *Fair Queuing, Controlled Delay*) |
| `state UP` | stato operativo; `UNKNOWN` è normale per `lo` |
| `link/ether 08:00:27:…` | indirizzo **MAC** (*Media Access Control*), l'indirizzo hardware. `08:00:27` è il prefisso delle schede di VirtualBox |
| `brd` | indirizzo di *broadcast*, «a tutti» |
| `inet 10.0.2.15/24` | indirizzo **IPv4** con la sua maschera |
| `inet6` | indirizzo **IPv6**; `fe80::…` è *link-local*, valido solo sul collegamento diretto, ricavato dal MAC |
| `scope host` / `scope global` / `scope link` | ambito di validità: solo la macchina / anche fuori / solo il collegamento diretto |
| `dynamic` | indirizzo assegnato da un server **DHCP** |
| `noprefixroute` | la rotta verso la sottorete non la crea il kernel ma NetworkManager |
| `valid_lft`, `preferred_lft` | durata dell'indirizzo (*lifetime*); per un indirizzo DHCP è il **lease**, il «prestito» da rinnovare |

### 3. Rete e macchina: la maschera `/24`

Un indirizzo IPv4 sono 32 bit, scritti come quattro numeri da 0 a 255. La **maschera** dice quanti bit, da sinistra, identificano la **rete**: con `/24` i primi 24 bit, cioè i primi tre numeri. Le macchine della stessa sottorete hanno quindi uguali i primi tre numeri e diverso l'ultimo: `10.0.2.15` e `10.0.2.3` stanno entrambe in `10.0.2.0/24`. L'indirizzo `10.0.2.255` (tutti i bit della parte macchina a 1) è il broadcast della sottorete. Con una maschera diversa il confine cade altrove: il calcolo completo (subnetting) sarà un paragrafo a parte.

### 4. Porte e connessione TCP

Un indirizzo IP identifica una macchina; una **porta** (numero da 1 a 65535) identifica, su quella macchina, il programma a cui consegnare i dati. Un servizio «ascolta» su una porta: `sshd` di solito sulla 22, Apache sulla 80. Il client usa invece una **porta effimera**, scelta a caso dal suo kernel (nell'output di `curl -v`: `from 10.0.2.3 port 60362`), che serve a far tornare le risposte al processo giusto.

**TCP** (*Transmission Control Protocol*) apre una connessione con una «stretta di mano» (*handshake*) fatta di pacchetti:

1. il client invia **SYN** (*synchronize*): «voglio aprire una connessione sulla porta 80»;
2. il kernel della destinazione guarda se c'è un processo in ascolto su quella porta:
   - sì → risponde **SYN-ACK** (*acknowledge*, «ricevuto»), il client conferma con ACK e la connessione è aperta;
   - no → risponde **RST** (*reset*): «qui non c'è nessuno».

### 5. Leggere gli errori di connessione: chi ha risposto?

| Cosa vede il client | Cosa è successo | Chi ha risposto |
|---|---|---|
| connessione aperta | qualcuno ascolta sulla porta | il servizio |
| `Connection refused`, subito | è tornato un **RST** | il kernel della destinazione: il pacchetto è arrivato, ma sulla porta non ascolta nessuno |
| `No route to host`, subito | è tornato un messaggio **ICMP** «destinazione irraggiungibile» | spesso un **firewall** che rifiuta (capitolo 25); oppure davvero nessuna strada |
| timeout, dopo molti secondi | non è tornato niente | nessuno: pacchetto scartato in silenzio o perso |

Due casi reali del 10/12/2026:

- `ssh drocky@127.0.0.1 -p 3333` dal Mac → `Connection refused`. `127.0.0.1` è il loopback del **Mac**: sul Mac nessun processo ascoltava sulla porta 3333, perché la regola di inoltro di VirtualBox non era attiva.
- `curl http://10.0.2.15` dalla Debian, con Apache attivo e `firewalld` di default sulla Rocky → `Nessun instradamento per l'host` (*No route to host*, in italiano perché la Debian ha il locale italiano). La strada c'era (il `ping` funzionava): `firewalld` ha rifiutato il pacchetto con un ICMP *administratively prohibited* e il kernel della Debian l'ha tradotto in quell'errore. Il messaggio inganna: «nessuna strada» qui vuol dire «qualcuno mi ha detto di no prima di arrivare al servizio».

**ICMP** (*Internet Control Message Protocol*) è il protocollo dei messaggi di servizio della rete: lo usa `ping` (richiesta *echo* e risposta) e lo usano router e firewall per dire «non ci arrivi».

### 6. HTTP e `curl`

#### Il nome

`curl` si legge come *see URL*, «vedi la URL», ed è anche *Client URL*: un **client**, cioè il lato che fa la richiesta, per le **URL** (*Uniform Resource Locator*, «localizzatore uniforme di risorse»: l'indirizzo completo di una risorsa, come `http://10.0.2.15/index.html`). Lo ha scritto lo svedese Daniel Stenberg: nato nel 1996 come `httpget`, poi `urlget`, dal 1998 si chiama `curl`. Il lavoro vero lo fa la libreria **libcurl**, usata da moltissimi altri programmi.

#### Cosa fa

Parla con un server in uno dei tanti protocolli che conosce (HTTP, HTTPS, FTP, SFTP, SMTP…), gli manda una richiesta e scrive la risposta su **stdout**. Non apre una pagina come un browser: non interpreta l'HTML, non esegue JavaScript, non mostra immagini. Stampa i byte che il server manda.

#### Come lavora, passo per passo: `curl http://10.0.2.15`

1. **Scompone la URL.** Schema `http` (quindi protocollo HTTP e porta di default 80), host `10.0.2.15`, percorso `/` (sottinteso).
2. **Trova l'indirizzo.** Qui l'host è già un IP; se fosse un nome (`www.esempio.it`) lo risolverebbe con il DNS.
3. **Apre la connessione TCP** (paragrafo 4): chiede al kernel un *socket* e una `connect()` verso `10.0.2.15:80`. È qui che possono nascere gli errori del paragrafo 5.
4. **Invia la richiesta HTTP**, che è testo semplice, una riga dopo l'altra, chiuso da una riga vuota:

   ```
   GET / HTTP/1.1
   Host: 10.0.2.15
   User-Agent: curl/8.x
   Accept: */*
   ```

   - `GET` è il **metodo**: «dammi questa risorsa»;
   - `/` è il percorso richiesto;
   - `HTTP/1.1` è la versione del protocollo;
   - le righe seguenti sono **intestazioni** (*header*): `Host` dice quale sito si vuole, `User-Agent` quale programma chiede, `Accept` quali tipi di contenuto accetta.
5. **Il server risponde.** Apache traduce `/` nella sua *DocumentRoot* (su Rocky `/var/www/html`) e, essendo una cartella, cerca il file indicato da `DirectoryIndex` (di default `index.html`). Risponde con una riga di stato, le intestazioni, una riga vuota e il **corpo**:

   ```
   HTTP/1.1 200 OK
   Server: Apache/2.4… (Rocky Linux)
   Content-Length: 19
   Content-Type: text/html; charset=UTF-8

   Hello DevOpsTribe!
   ```

   `200 OK` è il **codice di stato**: le centinaia dicono la famiglia (2xx successo, 3xx redirezione, 4xx errore del client come `404 Not Found`, 5xx errore del server).
6. **Scrive il corpo su stdout** e chiude la connessione. Riga di stato e intestazioni non le mostra, a meno di chiederlo.

#### Codici di uscita: attenzione negli script

`curl` restituisce `0` se lo **scambio** è riuscito, **anche se la risposta è un errore HTTP** come `404`. Esempi di codici diversi da zero: `6` = nome non risolto, `7` = connessione fallita, `28` = timeout. Con l'opzione `-f` (*fail*) un errore HTTP diventa codice `22`. L'elenco completo è in `man curl`, sezione EXIT CODES.

#### La sintassi

`curl [opzioni] URL`. Le opzioni brevi hanno anche una forma lunga (`-v` = `--verbose`).

| Opzione | Cosa fa |
|---|---|
| `-v` (*verbose*) | racconta ogni passo su stderr: righe `*` = commenti di `curl` (connessione, errori come `connect … failed: No route to host`), `>` = richiesta inviata, `<` = risposta ricevuta |
| `-i` (*include*) | stampa anche riga di stato e intestazioni della risposta |
| `-I` (*head*) | usa il metodo `HEAD`: chiede **solo** le intestazioni |
| `-o file` / `-O` | salva il corpo nel file indicato / con il nome che ha sul server |
| `-L` (*location*) | segue le redirezioni (3xx) |
| `-s` (*silent*) | niente barra di avanzamento né messaggi d'errore; `-S` rimette gli errori |
| `-f` (*fail*) | errore HTTP → codice di uscita 22, senza stampare la pagina d'errore |
| `-w '%{http_code}'` (*write-out*) | stampa dati sulla richiesta, per esempio il codice di stato |
| `-H 'Nome: valore'` | aggiunge un'intestazione |
| `-X METODO`, `-d dati` | sceglie il metodo / invia dati nel corpo (con `-d` il metodo diventa `POST`) |

#### `curl` e `wget`

`wget` (*World Wide Web get*) nasce per **scaricare file su disco**, anche ricorsivamente un intero sito, e riprendere download interrotti. `curl` scrive su stdout e controlla ogni dettaglio della richiesta: è lo strumento per **interrogare e provare** un servizio, ed entra bene in una pipe o in uno script.

### 7. Il modello a strati

Quando un programma manda dati in rete, ogni livello del sistema aggiunge la sua «busta» (*incapsulamento*) e quello corrispondente dall'altra parte la toglie. Il modello TCP/IP ha quattro strati:

| Strato | Cosa risolve | Indirizzo che usa | Esempi |
|---|---|---|---|
| Applicazione | cosa si dicono i programmi | URL, nomi | HTTP, SSH, DNS |
| Trasporto | a **quale programma** consegnare, in modo affidabile o no | **porta** | TCP, UDP |
| Rete (Internet) | a **quale macchina**, anche attraverso più reti | **indirizzo IP** | IP, ICMP |
| Collegamento | al prossimo dispositivo sullo stesso «cavo» | **MAC** | Ethernet |

Un port scanner lavora allo strato di **trasporto**: chiede, porta per porta, «c'è qualcuno qui?». `ping` lavora allo strato di **rete** (ICMP) e non sa niente delle porte: che il `ping` funzioni dice solo che la macchina è raggiungibile.

### 8. Le porte in dettaglio

- Il numero di porta occupa **16 bit** nell'intestazione TCP: quindi va da 0 a 65535. La porta 0 è riservata e non si usa come destinazione: le porte valide vanno da **1 a 65535**.
- Fasce convenzionali (assegnate dall'IANA, *Internet Assigned Numbers Authority*): **1–1023** porte note (*well-known*: 22 SSH, 80 HTTP, 443 HTTPS), per le quali su Linux serve root per mettersi in ascolto; **1024–49151** registrate; **49152–65535** dinamiche. Le porte effimere che Linux dà ai client stanno in `/proc/sys/net/ipv4/ip_local_port_range` (di default 32768–60999).
- Una porta vale **per protocollo**: la porta TCP 53 e la porta UDP 53 sono due cose diverse. Il nome dei servizi corrispondenti a una porta è in `/etc/services`.

### 9. Socket, ascolto e indirizzo di ascolto

Un **socket** («presa») è l'oggetto del kernel attraverso cui un processo usa la rete: un capo di una connessione, identificato da protocollo, indirizzo IP e porta. Un server:

1. crea un socket;
2. lo **lega** (`bind`) a una porta e a un indirizzo;
3. si mette **in ascolto** (`listen`): da qui il kernel risponde SYN-ACK ai SYN per quella porta;
4. accetta (`accept`) le connessioni una per una.

L'**indirizzo di ascolto** decide da dove il servizio è raggiungibile:

| Ascolta su | Raggiungibile da |
|---|---|
| `0.0.0.0` (IPv4) o `[::]` / `*` (tutti) | ogni interfaccia: anche dall'altra VM |
| `127.0.0.1` | solo dalla macchina stessa: dall'altra VM la porta risulta chiusa |
| `10.0.2.15` | solo da chi arriva su quell'indirizzo |

Per vedere i socket in ascolto **dalla macchina stessa** si usa `ss` (*socket statistics*, pacchetto `iproute2`, sostituisce il vecchio `netstat`): `-t` = TCP, `-l` = solo in ascolto (*listening*), `-n` = numeri invece dei nomi di `/etc/services`, `-p` = mostra il processo (serve root per vederli tutti). Le colonne principali: `State` (`LISTEN`), `Local Address:Port` (indirizzo e porta di ascolto), `Peer Address:Port` (l'altro capo; `*` per un socket in ascolto).

### 10. In ascolto non vuol dire raggiungibile

Visto dall'esterno, una porta può trovarsi in tre stati (sono i termini usati da `nmap`):

| Stato | Cosa succede al SYN | Cosa vede il client | Quando |
|---|---|---|---|
| **aperta** (*open*) | SYN-ACK | connessione riuscita | un processo ascolta e il firewall lascia passare |
| **chiusa** (*closed*) | RST | `Connection refused`, subito | nessuno ascolta e il firewall lascia passare |
| **filtrata** (*filtered*) | ICMP di rifiuto, o niente | `No route to host` subito, oppure timeout | un firewall si mette in mezzo |

Conseguenze per un port scanner:

- trova le porte **aperte dal suo punto di vista**: un servizio in ascolto ma bloccato dal firewall, o in ascolto solo su `127.0.0.1`, non compare. Il confronto giusto è con `ss -tln` sulla macchina bersaglio **più** le regole del firewall;
- se il firewall **scarta** i pacchetti, ogni porta costa un timeout: senza un tempo massimo per tentativo, una scansione di mille porte può durare ore.

Solo TCP ha l'handshake. Con **UDP** (*User Datagram Protocol*, senza connessione) una porta aperta spesso non risponde affatto, quindi «nessuna risposta» non distingue aperta da filtrata: per questo la scansione UDP è difficile e l'esercizio chiede solo TCP.

### 11. Nomi e indirizzi

Un bersaglio si può indicare con un IP o con un **nome** (*hostname*). Prima di connettersi, il nome va tradotto in IP: Linux guarda prima `/etc/hosts` (righe `IP nome`) e poi il **DNS** (*Domain Name System*), nell'ordine scritto nella riga `hosts:` di `/etc/nsswitch.conf`. `getent hosts nome` (*get entries*) fa la stessa ricerca dei programmi e stampa l'IP, oppure niente con codice di uscita diverso da zero se il nome non si risolve.

### 12. `nc` (netcat)

#### Il nome

*net* + *cat*: come `cat` legge da file e scrive su stdout, `nc` legge e scrive attraverso **connessioni di rete**. L'originale è del 1995 (autore noto come *Hobbit*); oggi ne esistono più versioni con opzioni diverse:

| Sistema | Programma dietro `nc` | Pacchetto |
|---|---|---|
| Rocky | `ncat`, del progetto Nmap | `nmap-ncat` |
| Debian | `nc.traditional` (netcat 1.10 originale con le patch Debian, come nella VM del lab) oppure `nc.openbsd` | `netcat-traditional` / `netcat-openbsd` |

Per questo la pagina da leggere è `man nc` **sulla macchina da cui si lancia lo script**.

Su Debian `/usr/bin/nc` è un link al sistema delle **alternative** (*alternatives*): `/usr/bin/nc -> /etc/alternatives/nc -> /usr/bin/nc.traditional`. I due link li crea `update-alternatives`, non il pacchetto, quindi `dpkg -S /usr/bin/nc` risponde «nessun percorso corrispondente»: va interrogato il file finale, trovato con `readlink -f`. Sulla VM del lab `nc -h` stampa `[v1.10-50]`: netcat 1.10, revisione Debian 50.

#### Il modello

- **Modo client** (default): `nc HOST PORTA` apre una connessione TCP verso HOST:PORTA, poi copia stdin nella connessione e la connessione su stdout, finché uno dei due capi chiude.
- **Modo ascolto** (opzione `-l`, *listen*): `nc` diventa un server su una porta e aspetta un client. Utile per creare al volo una porta aperta da usare come prova.
- **Codice di uscita**: riflette l'esito della connessione (0 = riuscita). È l'informazione su cui si costruisce un ciclo di scansione.
- Opzioni che contano per una scansione (i nomi esatti vanno verificati in `man nc`): una per **non scambiare dati** e chiudere appena la connessione è aperta (*zero-I/O*), una per un **tempo massimo** di attesa (*timeout*), una per non tradurre nomi e porte.
- Alcune versioni accettano un **intervallo di porte** (`HOST 20-80`) e lo scandiscono da sole: è la «funzione apposita» da non usare nell'esercizio.

---

## Comandi e file di riferimento

| Comando / file | A cosa serve | Man page |
|---|---|---|
| `ip address show` (`ip a`) | indirizzi delle interfacce | `ip-address(8)`, `ip(8)` |
| `ip link show` | interfacce e loro stato, senza indirizzi | `ip-link(8)` |
| `ping` | prova la raggiungibilità con ICMP echo | `ping(8)` |
| `curl` | client per URL: richieste HTTP e altro | `curl(1)` |
| `ss -tlnp` | socket TCP in ascolto, con il processo | `ss(8)` |
| `nc` | connessioni TCP/UDP da riga di comando, client o server | `nc(1)`, `ncat(1)` |
| `getent hosts nome` | risolve un nome come fanno i programmi | `getent(1)` |
| `/etc/services`, `/etc/hosts`, `/etc/nsswitch.conf` | nomi delle porte; nomi locali; ordine di risoluzione | `services(5)`, `hosts(5)`, `nsswitch.conf(5)` |
| `ssh -p PORTA utente@host` | shell remota su una porta diversa dalla 22 | `ssh(1)` |
| `/var/www/html` | DocumentRoot di Apache su Rocky | `httpd.conf(5)` |

## Errori comuni e troubleshooting

- Usare `ipconfig` (Windows) o `ifconfig` (deprecato, spesso assente): su Linux si usa `ip`.
- Leggere `man ip` sul Mac o la pagina della sezione sbagliata: controlla la prima riga, deve essere `IP(8)`.
- Scambiare `No route to host` per un problema di rotte quando il `ping` funziona: di solito è un firewall che rifiuta.
- Credere che `Connection refused` voglia dire «non raggiungibile»: vuol dire il contrario, il pacchetto è arrivato e la porta è chiusa.
- In uno script, fidarsi del codice `0` di `curl` senza `-f`: una pagina `404` risulta «riuscita».

## Collegamento con l'esame EX200

- *Configure networking and hostname resolution statically or dynamically*: leggere gli indirizzi con `ip` è il primo passo (la configurazione con `nmcli` sarà nel capitolo 24).
- *Manage basic networking* e *Restrict network access using firewall-cmd/firewall*: distinguere un servizio spento da un firewall che blocca (capitolo 25).
- `curl` non è un obiettivo in sé, ma all'esame serve per verificare che un servizio web risponda.

## Esercizi

1. Su ciascuna VM trova indirizzo IP, maschera, MAC e nome della scheda principale. Le due VM sono nella stessa sottorete? Da cosa lo deduci?
2. Dalla Debian, con `curl -v`, interroga la Rocky e copia le righe `>` e `<`: individua metodo, percorso, codice di stato e lunghezza del corpo.
3. Ferma `httpd` sulla Rocky (il firewall resta aperto per l'HTTP). Prima di lanciare `curl` dalla Debian, prevedi l'errore; poi verifica. Riavvia `httpd`.
4. Chiedi con `curl` una pagina che non esiste. Prevedi il codice di uscita senza e con `-f`, poi controlla con `echo $?`.
5. Ottieni dalla Debian solo il codice di stato HTTP della pagina principale della Rocky, senza la pagina.

## Domande di autoverifica

1. Perché `ping` funziona ma `curl` risponde `No route to host`?
2. Che differenza c'è, a livello di pacchetti, tra `Connection refused` e un timeout?
3. A cosa serve la porta effimera del client?
4. Perché `127.0.0.1` sul Mac non porta alla VM, se non c'è una regola di inoltro?
5. Cosa manda `curl` al server, esattamente, quando lanci `curl http://host`?
6. Perché in uno script `curl` senza `-f` può nascondere un errore?

## Fonti

- `man ip`, `man ip-address`, `man curl` (OPTIONS, EXIT CODES), `man ssh`.
- *Rocky Linux Admin Guide*, capitolo sulla rete.
- Documentazione di VirtualBox, capitolo *Virtual Networking*.
- curl: <https://curl.se/docs/> (storia del progetto in *History*).

## Cronologia

- 2026-12-18: aggiornati i rimandi ai capitoli rinumerati (firewalld ora 25, NetworkManager 24) per la riorganizzazione della Parte I.
- 2026-12-10: paragrafi 7–12 (strati, porte, socket e indirizzo di ascolto, `ss`, porte aperte/chiuse/filtrate, UDP, nomi, `nc`) come introduzione all'esercizio PORTSCANNER.
- 2026-12-10: capitolo creato durante lo Step 5 delle esercitazioni: `ip address show` letto riga per riga, maschera `/24`, handshake TCP, i tre esiti di una connessione con due casi reali (`ssh` rifiutato sul Mac, `curl` bloccato da `firewalld`), `curl` spiegato passo per passo.
