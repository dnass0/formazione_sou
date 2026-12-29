# Capitolo 34 – Vagrant e Docker

> Capitolo **in corso**: nasce il 2026-12-17 dal lab `track1Vagrant` (lezione 01, problema 0), che prepara i due esercizi del DevOps Contest. Vagrant e Docker non sono materia dell'EX200: qui c'è solo ciò che serve al contest, scoperto nel lab.

## Obiettivi

Alla fine del capitolo (per ora) saprai:

- spiegare cosa sono Vagrant, una box, un provider e un `Vagrantfile`;
- dire dove Vagrant tiene le box, le macchine di un progetto e l'elenco di tutte le tue macchine;
- prevedere cosa rispondono `vagrant status` e `vagrant global-status`, e perché.

## Prerequisiti

- Capitolo 16 (rete, NAT, inoltro di porta).
- Capitolo 26 (SSH e chiavi).
- Saper creare una VM a mano in VirtualBox (laboratorio).

---

## Teoria

### 1. Il problema: macchine fatte a mano

La VM `lab-rocky` l'hai costruita a mano: ISO, installazione, pacchetti, configurazione. Se si rompe, la rifai a mano, e nessun altro può ricrearla uguale. **Vagrant** (inglese, «vagabondo», dal francese antico *vagant*, «che vaga») risolve questo problema: le macchine si descrivono in un file di testo, e da quel file chiunque le ricrea uguali con un comando, `vagrant up`. L'ha scritto Mitchell Hashimoto nel 2010, in Ruby; è diventato poi la base dell'azienda HashiCorp.

Vagrant non fa girare le macchine: comanda un **provider** (inglese, «fornitore»), il programma che le fa girare davvero. Nel lab è VirtualBox: Vagrant gli dà gli stessi ordini che daresti tu con `VBoxManage`.

### 2. Box, `Vagrantfile`, ambiente

- **Box** (inglese, «scatola»): il disco di una macchina Linux **già installata**, impacchettato con un piccolo file di descrizione e scaricato una volta sola. Si chiama `organizzazione/nome` (per esempio `bento/rockylinux-9`). Non è una VM e non è una configurazione: è uno **stampo**. Ogni macchina creata da una box riceve una **copia** del disco.
- **`Vagrantfile`**: il file che **descrive le macchine che devono esistere**: quale box, che nome, quali schede di rete, quale provisioner. È un programma Ruby, ma si usano poche forme sempre uguali. Vale anche prima che le macchine esistano: è una ricetta, non un registro.
- **Ambiente** (*Vagrant environment*): una cartella con un `Vagrantfile`, insieme alle macchine che descrive. È l'unità su cui lavorano quasi tutti i comandi.

### 3. Dove tiene le cose

| Dove | Cosa | Di chi |
|---|---|---|
| `Vagrantfile` | la descrizione delle macchine | del progetto |
| `.vagrant/`, accanto al `Vagrantfile` | le macchine **create davvero**: per ognuna l'UUID della VM di VirtualBox | del progetto |
| `~/.vagrant.d/boxes/` | le box scaricate | dell'utente, condivise da tutti i progetti |
| `~/.vagrant.d/data/machine-index/` | l'indice di tutte le macchine create dall'utente, con la cartella del loro `Vagrantfile` | dell'utente |

Le box stanno nella home e non nel progetto perché una stessa box serve a molti progetti e pesa centinaia di MB: si scarica una volta. La cartella `~/.vagrant.d` la crea il primo comando `vagrant` lanciato (sul Mac del lab, il 17/12 alle 12:45).

Un **UUID** (*Universally Unique IDentifier*) è il codice di 128 bit, scritto in esadecimale, con cui VirtualBox identifica una VM (`VBoxManage list vms` lo mostra fra graffe). È ciò che Vagrant salva in `.vagrant/` per ricordare quale VM è sua.

### 4. `vagrant status` e `vagrant global-status`

`vagrant status`, nell'ordine:

1. cerca un `Vagrantfile` nella cartella corrente e, se manca, in quelle sopra fino alla radice;
2. lo esegue e ne ricava l'elenco delle macchine;
3. per ognuna guarda in `.vagrant/` se c'è un UUID: se no, la macchina è *not created*;
4. se c'è, chiede a VirtualBox lo stato di quella VM (`running`, `poweroff`, `saved`…).

Non guarda i processi né lo «stato di Vagrant». In una cartella senza `Vagrantfile` il passo 1 fallisce (prova del 17/12 in `palestra/l01` vuota):

```
A Vagrant environment or target machine is required to run this
command. Run `vagrant init` to create a new Vagrant environment. Or,
get an ID of a target machine from `vagrant global-status` to run
this command on. A final option is to change to a directory with a
Vagrantfile and to try again.
```

`vagrant global-status` invece legge l'indice dell'utente in `~/.vagrant.d/data/machine-index/`: mostra le macchine di **tutti** i tuoi progetti e funziona da qualunque cartella. Il 17/12, senza macchine create, stampava solo l'intestazione della tabella e *There are no active Vagrant environments on this computer!*. L'indice non viene ricontrollato a ogni lettura: se cancelli a mano un progetto o una VM, la voce resta finché non lanci `vagrant global-status --prune`.

### 5. Scegliere una box

Prima di scrivere il `Vagrantfile` si sceglie la box, controllando nel catalogo (`portal.cloud.hashicorp.com/vagrant/discover`) tre cose: che esista per il **provider** (virtualbox) e per l'**architettura** del computer (amd64 su un Mac Intel), e che non sia **abbandonata**. Molte box scrivono la data nella versione (`openlogic/rockylinux-9` → `9.8.20260817`: Rocky 9.8, 17/08/2026); altre no (`generic/rocky9` → `4.3.12`, ferma al 16/01/2024). Dal terminale:

```sh
vagrant cloud search rockylinux-9 --provider virtualbox --limit 5
vagrant cloud box show openlogic/rockylinux-9 --versions 9.8.20260817
```

La seconda stampa `Status` e `Created` della versione. Una ricerca troppo generica (`vagrant cloud search linux`) fallisce con `received message larger than max`: la risposta supera i 4 MB che Vagrant accetta.

Nell'elenco dei provider di una box può comparire `docker`: vuol dire che Vagrant può usare Docker *come provider*, non che la box contenga Docker.

### 6. Il primo `Vagrantfile` e il primo `vagrant up`

`vagrant init BOX` scrive nella cartella corrente un `Vagrantfile` di partenza, pieno di commenti (copia in [`docs/vagrant/vagrantfile-di-partenza.md`](../vagrant/vagrantfile-di-partenza.md)); `--output -` lo scrive a schermo. Il file è Ruby: tutto sta dentro il blocco

```ruby
Vagrant.configure("2") do |config|
  config.vm.box = "openlogic/rockylinux-9"
  config.vm.hostname = "palestra"
end
```

`"2"` è la versione del formato; `config` è l'oggetto su cui si impostano le opzioni. Dentro il blocco l'ordine delle impostazioni semplici non conta; fanno eccezione i sotto-blocchi (`config.vm.provider "virtualbox" do |vb| … end`, `config.vm.define`) e le impostazioni ripetibili (reti, cartelle, provisioner), che girano nell'ordine scritto. L'elenco completo delle impostazioni `config.vm.*` è in `developer.hashicorp.com/vagrant/docs/vagrantfile/machine_settings`.

Il primo `vagrant up` (17/12, output reale), passo per passo:

| Righe | Cosa succede |
|---|---|
| `Box … could not be found`, `Downloading`, `Successfully added box` | la box non è in `~/.vagrant.d/boxes`: la scarica (il passo più lento) |
| `Importing base box`, `Setting the name of the VM: l01_default_1797518963921_57552` | copia la box in una VM nuova; nome = cartella, macchina, istante in ms, numero casuale |
| `Adapter 1: nat`, `22 (guest) => 2250 (host)` | scheda NAT e inoltro di una porta del Mac verso la 22 della VM |
| `Fixed port collision for 22 => 2222. Now on port 2250.` | la 2222 sembrava occupata: ne sceglie un'altra (ma vedi §8) |
| `Booting VM`, `SSH username: rocky` | accende; l'utente lo dice la box (`openlogic` usa `rocky`, molte altre `vagrant`) |
| `insecure key detected`, `Key inserted!` | entra con la chiave pubblica «insicura», uguale per tutti, poi la sostituisce con una coppia nuova: pubblica in `~rocky/.ssh/authorized_keys`, privata in `.vagrant/…/private_key` |
| `No guest additions were detected` | mancano i programmi di VirtualBox dentro la VM (servono alle cartelle condivise): non è un errore |
| `Setting hostname...` | applica il `Vagrantfile` |

`vagrant ssh [nome|id]` entra nella macchina: è un normale `ssh -p PORTA -i .vagrant/…/private_key rocky@127.0.0.1` con i dati che Vagrant conosce. Con `-c "comando"` esegue un solo comando e torna: è così che un correttore legge lo **stato vero** (per esempio `hostname`), non il `Vagrantfile`.

Due nomi da non confondere: **`default`** è il nome della macchina *per Vagrant* (`vagrant status`, nome della VM); **`palestra`** è l'**hostname**, il nome che la macchina dà a se stessa (prompt, `hostname`).

In `.vagrant/machines/default/virtualbox/` il file **`id`** contiene l'UUID della VM: lo stesso che `VBoxManage list vms` mostra fra graffe. Il nome della VM si può cambiare, l'UUID no: è così che Vagrant ritrova la sua VM. Se si cancella `.vagrant/`, Vagrant «dimentica» la macchina, che resta orfana in VirtualBox; per lo stesso motivo (e per `private_key`) `.vagrant/` va nel `.gitignore`.

### 7. Fermare una macchina: `halt`, `suspend`, `destroy`

| Comando | VM | Cosa resta sul Mac | `vagrant up` dopo | Stato |
|---|---|---|---|---|
| `halt` | spegnimento ordinato (forzato se non risponde, o con `-f`) | VM e disco | boot completo | `poweroff` |
| `suspend` | RAM copiata su disco, VM ferma | VM, disco e immagine della RAM | ripresa dal punto esatto (`vagrant resume` o `up`) | `saved` |
| `destroy` | VM cancellata, `.vagrant/` svuotata | `Vagrantfile` e box | import della box (senza riscaricarla) e boot | `not created` |

Gli stati li dà il provider: Vagrant riporta la parola di VirtualBox (`saved` = *Save State*). Altri: `aborted` (spenta di colpo), `aborted-saved` (stato salvato non ripristinabile). `vagrant reload` = `halt` + `up`: serve a rileggere un `Vagrantfile` modificato.

### 8. Due difetti incontrati sul Mac del lab (17/12/2026)

1. **Ogni porta sembra occupata.** Vagrant 2.4.9 controlla una porta collegandosi con un tempo massimo di 0,1 s (`lib/vagrant/util/is_port_open.rb`). Con il suo Ruby 3.3.8 su macOS 15, dopo un rifiuto il secondo tentativo di connessione risponde `EISCONN` («già connesso») e Ruby lo prende per un successo, anche se l'errore vero (`SO_ERROR` = 61, `ECONNREFUSED`) è registrato. Effetti: al primo `up` la porta finisce sull'ultima dell'intervallo 2200–2250; dopo `suspend`, che non permette di cambiare l'inoltro, `up` e `resume` si fermano con *The forwarded port to 2250 is already in use*. Correzione locale: dopo la connessione chiedere `remote_address` (`getpeername`), che su un socket rifiutato dà `EINVAL`. Il file originale è salvato accanto come `is_port_open.rb.orig`; un aggiornamento di Vagrant cancella la correzione.
2. **Stato salvato illeggibile.** VirtualBox 7.2.20 non ha riletto lo stato della scheda video `vmsvga` (`Failed to load unit 'vga' (VERR_SSM_DATA_UNIT_FORMAT_CHANGED)`): VM in `aborted-saved`, non modificabile (`The machine is not mutable`), quindi anche `reload` fallisce. Si sblocca scartando lo stato: `VBoxManage discardstate UUID`, poi `vagrant up`.

Conclusione pratica: con queste versioni si usa `vagrant halt`, non `suspend`.

### 9. Rete privata e cartella condivisa

#### Una scheda in più

Vagrant crea sempre, senza che lo si scriva, una scheda **NAT** (`Adapter 1: nat`) con un inoltro verso la porta 22: gli serve per entrare. Per dare alla VM un indirizzo raggiungibile dal Mac se ne dichiara una seconda:

```ruby
config.vm.network "private_network", ip: "192.168.56.10"
```

`network` è un'**azione** (un metodo) con due argomenti, quindi senza `=`: con l'`=` Ruby risponde `syntax error, unexpected label`. `config.vm.box = "…"` invece assegna un valore. Una scheda è hardware: la aggiunge VirtualBox prima dell'accensione; poi Vagrant entra via SSH e le assegna l'indirizzo.

| Interfaccia della VM | Rete | Indirizzo |
|---|---|---|
| `lo` | la VM con se stessa | `127.0.0.1` |
| `eth0` | NAT: uscita verso internet, `vagrant ssh` | `10.0.2.15` |
| `eth1` | host-only: il Mac e le sue VM | `192.168.56.10` |

Anche il Mac entra nella rete host-only, con un'interfaccia sua (nel lab `bridge100`, `192.168.56.1`). Per ogni pacchetto sceglie l'interfaccia che sta nella rete di destinazione: `route -n get 192.168.56.10` lo mostra (su Linux `ip route get`).

#### Due `Vagrantfile`

Anche la box può contenere un `Vagrantfile`. Vagrant legge prima quello della box, poi quello del progetto, che vince. Quello di `openlogic/rockylinux-9` spegne la condivisione, perché la box non ha le Guest Additions:

```ruby
config.vm.synced_folder ".", "/vagrant", disabled: true
```

Primo argomento: la cartella sul Mac. Secondo: dove compare nella VM. Con `disabled: false` nel progetto si riaccende; `vagrant reload` riavvia rileggendo il file.

#### `vboxsf` e le Guest Additions

Con VirtualBox la cartella è un file system di tipo **`vboxsf`**, che Vagrant monta a ogni avvio:

```
mount -t vboxsf -o uid=1000,gid=1000,_netdev vagrant /vagrant
```

`vagrant` è il nome con cui VirtualBox offre la cartella. A leggerla deve essere il **kernel della VM**: senza il modulo, `unknown filesystem type 'vboxsf'`. Vagrant non ripiega da solo su `rsync`: resta la cartella `/vagrant` vuota, creata prima del `mount` fallito.

Il modulo arriva con le **Guest Additions**, che lo compilano nella VM per il kernel **in esecuzione**. Servono:

1. `gcc`, `make`, `elfutils-libelf-devel`;
2. `kernel-devel` della stessa versione di `uname -r`. La box era ferma a Rocky 9.8 (`687`) e i repository offrivano solo la 9.9 (`741`): si aggiorna `kernel` e si riavvia. `dnf` installa il kernel nuovo accanto al vecchio, e fino al riavvio gira quello vecchio;
3. la ISO `VBoxGuestAdditions.iso`, che sul Mac è dentro VirtualBox. `vagrant upload SORGENTE DESTINAZIONE` la copia nella VM; `mount` su un file crea da solo un **loop device** e la monta in sola lettura (`iso9660`);
4. l'installatore per la giusta architettura (`uname -m`), lanciato come `root`.

L'installatore carica i moduli subito, ma non monta `/vagrant`: lo fa Vagrant al prossimo avvio, oppure il `mount` qui sopra a mano, che dura fino allo spegnimento.

### 10. Cosa resta in una macchina nuova

Una VM nuova (dopo `vagrant destroy`, o sul computer di un altro) contiene solo ciò che sta **nella box** o che è scritto **nel `Vagrantfile`**. La box mancante si scarica da sola. Il lavoro fatto a mano con `vagrant ssh` era sul disco cancellato: nel lab sopravvive la rete privata, non sopravvivono il kernel aggiornato e le Guest Additions, quindi `/vagrant` torna a fallire. Ciò che si fa a mano va descritto nel progetto.

### 11. Il provisioner e l'inoltro di porta

Il **provisioner** (da *to provision*, «rifornire») configura la macchina dopo l'avvio. Quello di tipo `shell` copia uno script nella VM e lo lancia come **root**: dentro lo script `sudo` non serve. Lo script può stare nel `Vagrantfile` (`inline`) o in un file del progetto (`path`); il percorso si conta dalla cartella del `Vagrantfile` e il file si cerca **sul Mac**:

```ruby
config.vm.provision "shell", path: "prepara-strumenti.sh"
config.vm.network "forwarded_port", guest: 5000, host: 5001
```

#### Quando parte

| Comando | Rilegge il `Vagrantfile` | Lancia lo script |
|---|---|---|
| `vagrant up` su una macchina da creare | sì | sì |
| `vagrant up`, `vagrant reload` su una macchina già creata | sì | no (`Machine already provisioned`) |
| `vagrant provision` a macchina accesa | sì, ma non cambia schede e porte | sì |

Conta la **creazione**, non il riavvio. Vagrant la ricorda nel file `action_provision` in `.vagrant/machines/NOME/virtualbox/`.

#### Nessuno alla tastiera

Uno script di provisioning non può fare domande né aprire un editor. `dnf install` chiede `Is this ok [y/N]`; l'input è finito (EOF), quindi vale la risposta predefinita, la lettera maiuscola `N`, e l'installazione è annullata. Con `-y` (`--assumeyes`, «dai per scontato il sì») la domanda non viene fatta. In questa box manca `man dnf`: l'opzione si trova in `dnf install --help`, *General DNF options*.

#### Ripetere senza danni

Il provisioner si rilancia a ogni correzione, quindi deve essere **idempotente**. `dnf install -y` su un pacchetto presente non fa niente, oppure lo aggiorna se c'è una versione nuova; `systemctl enable` e `start` non fanno niente se il servizio è già abilitato e acceso; `>` svuota e riscrive il file. Un `if` che salta tutto lo script quando la pagina esiste sarebbe un errore: controlla che il file **ci sia**, non che sia quello giusto, e le correzioni non arriverebbero mai.

#### La strada dell'inoltro

*Guest* («ospite», chi è ospitato) è la VM, *host* («chi ospita») è il Mac. Sulla porta `host` del Mac ascolta VirtualBox, che passa la connessione alla porta `guest` della VM attraverso la scheda 1, quella in NAT. L'indirizzo della rete privata passa invece dalla scheda 2, senza inoltro:

```
        Mac                                VM
 localhost:5001 ──── NAT, scheda 1 ────> porta 5000 ──┐
                                                      ├──> programma
 192.168.56.10:5000 ─ privata, scheda 2 > porta 5000 ─┘
```

#### Dimostrare che lo script funziona

Se il lavoro era già stato fatto a mano, il risultato è uguale con o senza lo script, e la prova non dice niente. Serve qualcosa che **cambi**: un testo diverso prima e dopo, oppure una macchina nuova. Un `echo "fatto"` in fondo non basta: Bash, dopo un comando fallito, passa alla riga successiva e lo stampa lo stesso. Anche il codice di uscita è quello dell'ultimo comando ([Capitolo 09](09-scripting-bash.md)), quindi un errore in mezzo può restare nascosto a Vagrant.

### 12. Rendere portabile una macchina

Chi riceve il progetto ha solo la cartella: niente box personali, niente comandi lanciati a mano. Vagrant lavora in fila (hostname, rete, cartelle condivise, provisioner) e **si ferma al primo passo che fallisce**. Una mancanza va quindi riparata **prima** del passo che ne ha bisogno: installare le Guest Additions nel provisioner è inutile, perché il montaggio di `/vagrant` viene prima.

```
box ──> hostname ──> rete ──> /vagrant ──> provisioner
 │                              │
 └── le Guest Additions vanno   └── qui servono già
     messe qui
```

Lo script del provisioner non passa da `/vagrant`: Vagrant lo copia via SSH in `/tmp/vagrant-shell`.

Due modi di avere una box già pronta:

| Strada | Pro | Contro |
|---|---|---|
| box pubblica con le Guest Additions (per esempio quelle di Bento) | basta il nome nel `Vagrantfile` | si dipende da chi la mantiene |
| `vagrant package` sulla propria VM | contiene ciò che si vuole | fotografa anche gli avanzi; il file va distribuito e rifatto |

La box è lo stampo: cambiarla nel `Vagrantfile` non tocca una VM già creata. Servono `vagrant destroy` e `vagrant up`.

Una box nuova può differire in altro. `bento/rockylinux-9` entra come utente `vagrant` e ha `firewalld` attivo, `openlogic/rockylinux-9` entra come `rocky` e non ha `firewalld`: lo stesso script dà una pagina raggiungibile in una e non nell'altra. Per trovare il punto si prova lo stesso indirizzo **da dentro** la VM e poi dal Mac: se dentro risponde e fuori no, il problema è all'ingresso ([Capitolo 25](25-firewalld.md)).

### 13. Pagine create al momento: CGI e gitweb

Un server web può spedire un file già scritto oppure **eseguire un programma** e spedirne l'output. Il modo più semplice è **CGI** (*Common Gateway Interface*): a ogni richiesta `httpd` avvia il programma, gli passa l'indirizzo chiesto e manda al browser ciò che stampa.

**gitweb**, del progetto Git, è un programma CGI che mostra i repository: commit, file, differenze.

```
browser ──> httpd ──(Alias /git)──> gitweb.cgi ──(projectroot)──> repository
```

| File | Chi lo legge | Che cosa decide |
|---|---|---|
| `/etc/httpd/conf.d/gitweb.conf` | `httpd`, quando parte o con `reload` | l'indirizzo `/git` corrisponde a `/var/www/git`, e lì i `.cgi` si eseguono |
| `/etc/gitweb.conf` | gitweb, a ogni richiesta | la directory dei repository (`$projectroot`) |

`httpd` cerca di base in `/var/www/html`; `Alias` associa a un indirizzo un'altra directory. Se si installa un pacchetto che aggiunge regole mentre `httpd` è acceso, serve un `reload`.

Nel pacchetto di Rocky 9 la riga commentata `#our $projectroot = "/var/lib/git";` **non** è il valore in uso: quello predefinito, scritto nel programma, è `/pub/git`. Un commento in un file di configurazione può essere solo un esempio.

#### L'etichetta SELinux

SELinux è un secondo controllo dopo i permessi `rwx`: programmi e file hanno un'etichetta, e le regole dicono chi può toccare che cosa. Un file nuovo eredita l'etichetta dalla directory in cui nasce: un repository clonato in `/var/lib/git` appena creata riceve `var_lib_t`, mentre gitweb può leggere `git_sys_content_t`. I permessi sono giusti e l'accesso è negato lo stesso.

```sh
ls -Z PERCORSO              # etichetta attuale
matchpathcon PERCORSO       # etichetta prevista dalle regole
restorecon -R PERCORSO      # rimette quella prevista
```

Il rifiuto si legge in `/var/log/audit/audit.log` (`avc: denied`) o con `journalctl`. Un programma lanciato a mano può funzionare e fallire sotto `httpd`, perché nei due casi SELinux gli dà un'etichetta diversa.

### 14. Docker Engine

Un **container** è un processo isolato che usa il kernel della macchina su cui gira; una VM ha un kernel suo. Per questo il container parte quasi subito e pesa poco.

```
comando docker ──> /var/run/docker.sock ──> dockerd ──> containerd ──> container
 (docker-ce-cli)     (file, non rete)      (docker-ce)  (containerd.io)
```

Rocky nei suoi repository propone Podman; Docker pubblica un repository suo, con le istruzioni in docs.docker.com/engine/install/rockylinux.

Il socket appartiene a `root` e al gruppo `docker`, con permessi `srw-rw----`: gli altri utenti non possono usarlo. L'installazione crea il gruppo ma non ci mette nessuno; si aggiunge l'utente con `usermod -aG`. Il gruppo vale dalle sessioni aperte **dopo** la modifica.

`dockerd` non ascolta sulla rete, quindi per usarlo dalla macchina stessa non serve aprire niente nel firewall.

In uno script di provisioning `$USER` non è l'utente della macchina: lo script lo lancia `root`, quindi il nome va scritto.

### 15. Immagini e container

L'**immagine** è lo stampo, in sola lettura, scaricato una volta da un registry; il **container** è la copia in esecuzione. È lo stesso rapporto fra box e VM.

| Comando | Cosa fa |
|---|---|
| `docker run IMMAGINE` | crea **sempre** un container nuovo e lo avvia |
| `docker start NOME` | riaccende un container che esiste già |
| `docker ps`, `docker ps -a` | container accesi; tutti, anche quelli fermi |
| `docker rm NOME` | cancella un container fermo e libera il nome |

Un container vive finché vive il suo programma principale; poi si ferma ma non sparisce, a meno di averlo creato con `--rm`. Un container fermo occupa ancora il suo nome: un secondo `docker run --name` uguale dà `Conflict`.

`docker run OPZIONI IMMAGINE`: ciò che segue l'immagine va al programma dentro il container. `--name` è il nome usato da fuori, `-h` l'hostname visto da dentro (se manca, è l'ID del container). `-d` stacca dal terminale. `-p PORTA_MACCHINA:PORTA_CONTAINER` pubblica una porta; Docker aggiunge da solo le regole nel firewall del kernel, quindi il servizio è raggiungibile anche senza una regola in firewalld.

#### La regola di riavvio

Quando `dockerd` parte, guarda i container che conosce e decide se riaccenderli in base alla loro regola (`--restart`, scelta alla creazione):

| Valore | Effetto |
|---|---|
| `no` | mai (predefinito) |
| `on-failure` | solo se il programma è uscito con un codice diverso da 0 |
| `always` | sempre, anche dopo un `docker stop` seguito da un riavvio |
| `unless-stopped` | sempre, tranne se era stato fermato a mano |

Serve anche che il servizio `docker` sia abilitato: se `dockerd` non parte, nessuna regola viene letta. Un'opzione che vuole un valore prende la parola successiva, qualunque sia: `--restart` senza valore si mangia il nome dell'immagine.

### 16. Più macchine in un `Vagrantfile`

```ruby
config.vm.box = "una/box"             # config: vale per tutte

config.vm.define "web" do |web|
  web.vm.hostname = "web"             # web: vale solo per questa
end
```

Vagrant crea le macchine nell'ordine in cui sono scritte. I comandi senza nome agiscono su tutte (`up`, `halt`); `vagrant ssh` invece vuole il nome. La porta 2222 del Mac va alla prima macchina; per le altre Vagrant ne sceglie una libera (`Fixed port collision … Now on port 2200`).

`vagrant ssh MACCHINA -c 'COMANDO'` esegue un comando da fuori ed esce con il suo codice.

**I nomi.** Per tradurre un nome in indirizzo Linux guarda prima `/etc/hosts` (`INDIRIZZO NOME`), poi il DNS. Vagrant ci scrive solo il nome della macchina stessa; gli altri nodi vanno aggiunti dal provisioner, in coda e solo se mancano:

```sh
if ! grep -q "TESTO" FILE; then
    echo "RIGA" >> FILE
fi
```

`if` esegue un comando e guarda il suo codice di uscita: `[` è solo uno dei comandi possibili.

**Spazio unificatore.** Sulla tastiera italiana del Mac, Option + spazio scrive un carattere invisibile che Bash non considera uno spazio: `[[ : command not found`.

---

### 17. Un proprio script come servizio

Il provisioner **prepara** e finisce. Un programma che deve restare acceso, ripartire se cade e avviarsi con la macchina è un **servizio**: lo gestisce systemd. Un ciclo infinito dentro il provisioner bloccherebbe `vagrant up` per sempre.

Un servizio è descritto da un file di testo, detto **unit**, con il nome che finisce in `.service`:

```ini
[Unit]
Description=Esempio
Requires=docker.service
After=docker.service

[Service]
ExecStart=bash /percorso/script.sh
Restart=always

[Install]
WantedBy=multi-user.target
```

| Riga | Significato |
|---|---|
| `Requires=` | se parte questo, parte anche l'altro; se l'altro viene fermato, si ferma anche questo. Non dà l'ordine |
| `After=` | se partono tutti e due, questo aspetta l'altro |
| `ExecStart=` | il programma da lanciare. Non lo legge una shell: niente `$( )`, `&&`, `>` |
| `Restart=always` | rilancialo ogni volta che finisce |
| `WantedBy=multi-user.target` | dove lo aggancia `systemctl enable`: l'avvio normale della macchina |

Senza `Type=` systemd considera partito il servizio appena lancia il programma. `Type=notify` aspetta un messaggio «sono pronto», che uno script normale non manda.

**Dove va.** `/usr/lib/systemd/system/` è dei pacchetti, `/etc/systemd/system/` dell'amministratore. Dopo una modifica: `systemctl daemon-reload`, poi `systemctl enable --now NOME`. Per imparare da un esempio vero: `systemctl cat docker --no-pager`. Per controllare un file prima di installarlo: `systemd-analyze verify FILE`.

**Portare un file nella VM.** Il provisioner `"file"` copia senza eseguire. `destination` è il percorso completo, nome compreso. Copia come utente SSH (`vagrant`), quindi non può scrivere in `/etc`: si copia nella home e poi lo script di root lo sposta. I provisioner girano nell'ordine in cui sono scritti.

**L'etichetta dopo `mv`.** `mv` conserva l'etichetta SELinux di partenza (`user_home_t`), e systemd non può leggere il file: `Unit file … does not exist`, anche se c'è. `restorecon FILE` rimette quella prevista per la nuova posizione.

**Due nodi d'accordo senza parlarsi.** Un timer per nodo si sfasa, perché i nodi partono in momenti diversi. L'orologio invece è comune: minuto pari a uno, dispari all'altro. Richiede orologi sincronizzati (`chronyd`), e non copre il caso di un nodo spento. Per decidere da quando si conta, qualcuno che vede tutti i nodi scrive su ognuno lo stesso istante (`date +%s`, secondi dal 1970): i minuti passati sono `(adesso - via) / 60`.

**La gara al momento del cambio.** Allo scoccare del turno un nodo accende e l'altro spegne, ognuno per conto suo: se il primo è più veloce, per un attimo i container sono due. Chi accende deve prima verificare che l'altro abbia smesso di rispondere (`if ! curl -f -m 1 http://ALTRO:8080/`). Il prezzo è un buco di qualche secondo.

**Aggiornare un servizio già acceso.** `systemctl enable --now` lo avvia solo se è fermo: dopo aver cambiato lo script serve `systemctl restart`.

**La RAM.** Se il `Vagrantfile` non dice niente, vale quella scritta nella box. Per cambiarla:

```ruby
config.vm.provider "virtualbox" do |vb|
  vb.memory = 1024      # MiB
end
```

**Numeri con lo zero davanti.** In `$(( ))` Bash legge `08` in base 8 e dà errore. Con `date +%-M` lo zero non c'è.

## Comandi e file di riferimento

| Comando / file | A cosa serve | Documentazione |
|---|---|---|
| `vagrant --version`, `vagrant version` | versione installata (la seconda confronta con l'ultima) | `vagrant help` |
| `vagrant help`, `vagrant COMANDO -h` | elenco dei comandi, aiuto di un comando | — |
| `vagrant box list` | box scaricate | `vagrant box -h` |
| `vagrant status` | stato delle macchine del progetto | `vagrant status -h` |
| `vagrant global-status [--prune]` | stato di tutte le macchine dell'utente | `vagrant global-status -h` |
| `vagrant init` | crea un `Vagrantfile` di partenza | `vagrant init -h` |
| `VBoxManage list vms` | VM registrate in VirtualBox, con UUID | `VBoxManage list -h` |
| `vagrant cloud search`, `vagrant cloud box show` | cercare una box, vedere data e stato di una versione | `vagrant cloud -h` |
| `vagrant up`, `vagrant ssh [-c CMD]` | creare/accendere, entrare o eseguire un comando | `vagrant up -h`, `vagrant ssh -h` |
| `vagrant halt`, `suspend`, `resume`, `reload`, `destroy` | spegnere, sospendere, riprendere, riavviare rileggendo, cancellare | `vagrant COMANDO -h` |
| `vagrant upload SORGENTE [DESTINAZIONE]` | copiare un file dal Mac alla VM | `vagrant upload -h` |
| `vagrant validate` | controllare il `Vagrantfile` senza accendere niente | `vagrant validate -h` |
| `vagrant provision` | rilanciare i provisioner sulla macchina accesa | `vagrant provision -h` |
| `vagrant package` | fare una box da una VM | `vagrant package -h` |
| `vagrant init --output -` | stampare il modello commentato senza scrivere file | `vagrant init -h` |
| `findmnt /vagrant` | dice se la cartella è un mount vero, e di che tipo | `man findmnt` |
| `modinfo vboxsf`, `lsmod` | modulo installato su disco; moduli caricati | `man modinfo`, `man lsmod` |
| `VBoxManage discardstate UUID` | buttare uno stato salvato | `VBoxManage discardstate -h` |
| `.vagrant/machines/NOME/virtualbox/id`, `private_key` | UUID della VM; chiave privata per `vagrant ssh` | — |
| `~/.vagrant.d/` | box, indice delle macchine, chiavi | developer.hashicorp.com/vagrant/docs |

## Errori comuni e troubleshooting

- **Confondere box e macchina**: la box è lo stampo, la macchina è una copia accesa.
- **Confondere `default` e hostname**: il primo è il nome per Vagrant, il secondo quello della macchina.
- **Cercare `vagrant login` o `powershell` per entrare**: si entra con `vagrant ssh` (`login` è per Vagrant Cloud, `powershell` per Windows).
- **`vagrant up` dopo `suspend` che si ferma su una porta «occupata»** o con `VERR_SSM_…`: vedi §8.
- **`Connection reset. Retrying...` durante `vagrant up`**: normale, `sshd` nella VM non è ancora partito.
- **`unknown filesystem type 'vboxsf'`**: mancano le Guest Additions per il kernel in esecuzione (§9).
- **`/vagrant` esiste ma è vuota**: è il punto di mount senza il mount; `findmnt /vagrant` non stampa niente.
- **Indirizzo già usato da un'altra VM**: il `ping` risponde anche con la propria macchina spenta. Provarlo prima di `vagrant up`.
- **Lanciare `vagrant status` fuori dal progetto**: senza `Vagrantfile` nella cartella o sopra, errore.
- **Credere che `global-status` sia sempre vero**: l'indice può avere voci di macchine cancellate a mano (`--prune`).
- **`path` for shell provisioner does not exist on the host system**: il nome dello script nel `Vagrantfile` non corrisponde a un file del progetto sul Mac.
- **Lo script modificato non ha effetto dopo `vagrant reload`**: su una macchina già creata il provisioner non riparte (§11).
- **gitweb: `404 - No projects found`**: `$projectroot` sbagliato o etichetta SELinux che impedisce la lettura (§13).
- **`git clone` al secondo provisioning**: errore, la directory esiste già. Va eseguito solo se manca.
- **Chiamare il `Vagrantfile` «registro delle macchine installate»**: quelle create stanno in `.vagrant/`.
- **`Unit file … does not exist` ma il file c'è**: etichetta SELinux sbagliata dopo un `mv` dalla home (§17).
- **`vagrant up` che non finisce mai**: un comando del provisioner non termina, per esempio un ciclo infinito (§17).

## Collegamento con l'esame EX200

Nessun obiettivo diretto. Utile per ricreare in pochi minuti le macchine di prova per l'esame.

## Esercizi

1. Senza creare macchine, trova quante box hai scaricato e dove stanno sul disco.
2. Crea una cartella vuota con dentro un'altra cartella vuota; prevedi cosa risponde `vagrant status` nella cartella interna se metti un `Vagrantfile` in quella esterna. Verifica.
3. Spiega perché `vagrant global-status` può mostrare una macchina che non esiste più, e come la togli.
4. Dopo un `vagrant destroy`, prevedi quali righe del primo `vagrant up` ricompaiono e quali no. Verifica.

## Domande di autoverifica

1. Che differenza c'è fra una box e una macchina di Vagrant?
2. Che cosa descrive un `Vagrantfile`, e che cosa invece registra `.vagrant/`?
3. Perché le box non stanno nella cartella del progetto?
4. Da dove prende l'elenco `vagrant global-status`?
5. In quale ordine lavora `vagrant status`?
6. Che differenza c'è fra `default` e l'hostname della macchina?
7. Come fa Vagrant a riconoscere la sua VM fra quelle di VirtualBox?
8. Cosa resta sul Mac dopo `halt`, `suspend` e `destroy`?
9. Perché `config.vm.box` vuole l'`=` e `config.vm.network` no?
10. Perché le Guest Additions hanno bisogno di `kernel-devel` della stessa versione di `uname -r`?
11. Chi monta `/vagrant`, e quando?
12. Quali modifiche fatte alla VM sopravvivono a un `vagrant destroy` seguito da `vagrant up`?
13. In quali casi Vagrant lancia il provisioner, e come fa a ricordarsene?
14. Chi ascolta sulla porta `host` di un inoltro, e da quale scheda passa la connessione?
15. Perché un messaggio stampato alla fine dello script non dimostra che lo script abbia funzionato?
16. Perché non serve a niente installare le Guest Additions nel provisioner?
17. Una pagina risponde da dentro la VM ma non dal Mac: che cosa puoi escludere?
18. Che differenza c'è fra un file `.html` e un file `.cgi` per `httpd`?
19. Perché un file con i permessi giusti può essere illeggibile per un servizio?

## Fonti

- `vagrant help` e `vagrant COMANDO -h` (Vagrant 2.4.9).
- Documentazione di Vagrant: developer.hashicorp.com/vagrant/docs (Boxes, Vagrantfile, CLI).
- Lab [track1Vagrant](../../studio/lezioni/track1Vagrant/00-percorso.md), lezione 01.

## Cronologia

- 2026-12-28: §14 dalla lezione 03, problema 1: Docker Engine, socket, gruppo `docker`; §15 dai problemi 0, 2 e 3: immagini, container, nomi, porte, regola di riavvio; §16 dalla lezione 04: più macchine, `/etc/hosts`, spazio unificatore.
- 2026-12-28: §13 dalla lezione 02: CGI, gitweb, `Alias`, `$projectroot`, etichetta SELinux e `restorecon`.
- 2026-12-29: §17 dalla lezione 05: unit di systemd, provisioner `file`, etichetta dopo `mv`, turni con l'orologio.
- 2026-12-28: §12 dal problema 4: ordine dei passi, box pronte contro `vagrant package`, cambio di box, differenze fra box.
- 2026-12-28: §11 dal problema 3: provisioner, quando parte, `dnf -y`, idempotenza, strada dell'inoltro, come dimostrare che lo script funziona.
- 2026-12-22: §9–10 dal problema 2: rete privata, i due `Vagrantfile`, `vboxsf` e Guest Additions, cosa resta in una macchina nuova.
- 2026-12-18: rinumerato da capitolo 27 a capitolo 34 (file `27-…md` → `34-…md`) con la riorganizzazione della Parte I per il lab di reti: dopo il 16 vengono i capitoli base della pila, poi i servizi EX200, poi gli altri.
- 2026-12-17: §5–8 dal problema 1: scelta della box, `vagrant init`, il primo `vagrant up` riga per riga, `vagrant ssh`, `default` contro hostname, `id` e UUID, `halt`/`suspend`/`destroy`, i due difetti di Vagrant e VirtualBox sul Mac.
- 2026-12-17: capitolo creato dal problema 0 della lezione 01 del lab track1Vagrant: Vagrant e provider, box, `Vagrantfile`, ambiente, dove stanno le cose, `status` contro `global-status`.
