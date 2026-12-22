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

---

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
- **Chiamare il `Vagrantfile` «registro delle macchine installate»**: quelle create stanno in `.vagrant/`.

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

## Fonti

- `vagrant help` e `vagrant COMANDO -h` (Vagrant 2.4.9).
- Documentazione di Vagrant: developer.hashicorp.com/vagrant/docs (Boxes, Vagrantfile, CLI).
- Lab [track1Vagrant](../../studio/lezioni/track1Vagrant/00-percorso.md), lezione 01.

## Cronologia

- 2026-12-22: §9–10 dal problema 2: rete privata, i due `Vagrantfile`, `vboxsf` e Guest Additions, cosa resta in una macchina nuova.
- 2026-12-18: rinumerato da capitolo 27 a capitolo 34 (file `27-…md` → `34-…md`) con la riorganizzazione della Parte I per il lab di reti: dopo il 16 vengono i capitoli base della pila, poi i servizi EX200, poi gli altri.
- 2026-12-17: §5–8 dal problema 1: scelta della box, `vagrant init`, il primo `vagrant up` riga per riga, `vagrant ssh`, `default` contro hostname, `id` e UUID, `halt`/`suspend`/`destroy`, i due difetti di Vagrant e VirtualBox sul Mac.
- 2026-12-17: capitolo creato dal problema 0 della lezione 01 del lab track1Vagrant: Vagrant e provider, box, `Vagrantfile`, ambiente, dove stanno le cose, `status` contro `global-status`.
