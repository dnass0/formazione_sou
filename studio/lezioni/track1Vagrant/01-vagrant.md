---
tags:
  - lezione
  - vagrant
aliases:
  - Track1 Vagrant 01 — Vagrant
---
# Track1 Vagrant 01 — Vagrant

Finora la VM `lab-rocky` l'hai costruita a mano: ISO, installazione, pacchetti, configurazione. Se si rompe, la rifai a mano. Vagrant serve a non farlo più: la macchina si descrive in un file di testo, e da quel file chiunque la ricrea uguale con un solo comando.

Lezione **Progetto**: tutto si fa sul Mac, nella cartella `palestra/l01`.

```sh
./prepara.sh 01 && cd palestra/l01
```

## La mappa

| # | Problema | Tipo | Stato |
|---|---|---|---|
| 0 | Previsioni — cosa fa `vagrant up` | Previsioni | ✅ |
| 1 | La prima macchina | Progetto | ✅ |
| 2 | Un indirizzo e una cartella in comune | Progetto | ✅ |
| 3 | Il provisioner | Progetto | ✅ |
| 4 | Da zero | Progetto (lungo) | ✅ |

---

## Problema 0 — Previsioni

**Situazione.** Prima di scrivere un `Vagrantfile` conviene sapere cosa succede, nell'ordine, quando lo si usa.

> [!info] Il contesto
> **Lo scenario.** Un collega ti passa una cartella con dentro un file `Vagrantfile`. Tu lanci `vagrant up` e dopo qualche minuto hai la sua stessa macchina.
> - **Vagrant** (inglese, «vagabondo», dal francese antico *vagant*, «che vaga»): il programma, scritto in Ruby da Mitchell Hashimoto nel 2010, poi base dell'azienda HashiCorp. Il nome richiama macchine che vanno da un computer all'altro.
> - **Vagrantfile**: il file che descrive le macchine. È un programma **Ruby**: per questo ha blocchi `do ... end` e assegnamenti con il punto (`config.vm.box = "..."`). Non serve conoscere Ruby: si usano poche forme sempre uguali.
> - **Box** (inglese, «scatola»): un'immagine di disco già installata (Rocky, Debian, Ubuntu...), scaricata una volta e riusata come stampo. Si chiama con `organizzazione/nome`. Non è una VM: è da lei che Vagrant crea le VM.
> - **Provider** (inglese, «fornitore»): il programma che fa girare davvero la VM. Qui è VirtualBox; Vagrant lo comanda come faresti tu con `VBoxManage`.
> - **Provisioner** (da *to provision*, «rifornire», latino *providere*, «provvedere»): ciò che configura la macchina dopo l'avvio: uno script di shell, Ansible, Puppet...
>
> **Cosa fa `vagrant up`, nell'ordine.**
> 1. Cerca il `Vagrantfile` nella cartella corrente (o in quelle sopra) e lo esegue come programma Ruby: il risultato è una descrizione delle macchine.
> 2. Per ogni macchina guarda in `.vagrant/` (una cartella nascosta accanto al `Vagrantfile`) se l'ha già creata. Se sì, la accende e basta.
> 3. Se no, cerca la box in `~/.vagrant.d/boxes`; se manca la scarica.
> 4. Chiede a VirtualBox di importare la box come VM nuova (una copia del disco) e scrive l'identificativo della VM in `.vagrant/`.
> 5. Configura la prima scheda di rete in **NAT** (la VM esce su internet attraverso il Mac) e un **port forwarding**: la porta 2222 del Mac porta alla porta 22 della VM. È così che Vagrant ci entra con SSH.
> 6. Accende la VM, aspetta che SSH risponda, entra come utente `vagrant` con una chiave nota a tutti e la sostituisce con una nuova, generata solo per questa macchina.
> 7. Applica ciò che il `Vagrantfile` chiede: nome della macchina, altre schede di rete, cartelle condivise.
> 8. Lancia i provisioner, **ma solo alla prima creazione**. Alle accensioni successive li salta, a meno che tu non lo chieda.
>
> **Perché conta.** Se sai in che passo sei, sai dove cercare quando qualcosa si rompe: box (3), VirtualBox (4), rete e SSH (5–6), il tuo script (8).

**Compito.** Nella cartella `palestra/l01`, ancora vuota, per ogni riga scrivi **prima** cosa ti aspetti, poi lanciala.

```sh
vagrant --version
vagrant help
vagrant box list
vagrant status
vagrant global-status
vagrant init --help
VBoxManage list vms
```

**Verifica.** A mano, con Claude.

**Dopo.** Perché `vagrant status` qui risponde in quel modo? Che differenza c'è fra `vagrant status` e `vagrant global-status`? Dove salverà Vagrant le box che scarichi, e perché non nella cartella del progetto?

---

## Problema 1 — La prima macchina

**Situazione.** Vuoi una macchina Linux usa e getta, da accendere e buttare quando vuoi.

> [!info] Il contesto
> **Lo scenario.** È il primo passo di ogni progetto Vagrant: una box, un nome, una macchina accesa in cui entrare.
> - **Vagrant Cloud** (`portal.cloud.hashicorp.com/vagrant/discover`): il catalogo pubblico delle box. Ogni box dice per quali provider e architetture esiste: qui servono **virtualbox** e **amd64** (il Mac è Intel).
> - **Hostname** (*host name*, «nome dell'ospite»): il nome che la macchina dà a se stessa, quello che vedi nel prompt e che stampa il comando `hostname`.
>
> **Perché conta.** Una box sbagliata (architettura, provider, versione abbandonata) è il primo motivo per cui un `vagrant up` fallisce sulla macchina di un altro.

**Compito.** In `palestra/l01`:

- un `Vagrantfile` che descrive **una** macchina Linux (distribuzione a tua scelta);
- la macchina accesa;
- il suo hostname è `palestra`.

Poi entraci, guardati intorno ed esci.

**Verifica.** `../../verifica.sh 01 1`

> [!question]- Indizio 1
> Uno dei comandi del problema 0 crea un `Vagrantfile` di partenza, pieno di commenti. Leggilo: quasi tutto quello che ti serve in questa lezione è lì, commentato.

> [!question]- Indizio 2
> Nei commenti del `Vagrantfile` cerca `config.vm.`: dopo il punto vengono le impostazioni della macchina. Quale sceglie la box? Quale il nome?

> [!question]- Indizio 3
> La box non si scarica? Guarda nel catalogo se esiste davvero per `virtualbox` e `amd64`. Le box delle organizzazioni `bento` e quelle ufficiali delle distribuzioni sono le più curate.

**Dopo.** Che cosa c'è adesso nella cartella `.vagrant/`? E in `VBoxManage list vms`, con che nome? Come sei entrato nella macchina senza scrivere una password? Che differenza c'è fra `vagrant halt`, `vagrant suspend` e `vagrant destroy`?

---

## Problema 2 — Un indirizzo e una cartella in comune

**Situazione.** La macchina deve essere raggiungibile dal Mac con un indirizzo suo, e deve vedere i file del progetto senza copiarli a mano.

> [!info] Il contesto
> **Lo scenario.** Nella macchina girerà un servizio: dal Mac lo vuoi raggiungere a un indirizzo fisso. E gli script di configurazione li scrivi sul Mac, con il tuo editor.
> - **Rete privata** (*private network*, nel linguaggio di Vagrant): una seconda scheda di rete della VM collegata a una rete **host-only** di VirtualBox, che esiste solo fra il Mac e le sue VM. Il Mac ci entra con un'interfaccia virtuale tutta sua. Da internet non si vede.
> - **Cartella condivisa** (*synced folder*): una cartella del Mac che compare dentro la VM. Vagrant ne crea una da solo: la cartella del progetto, montata in `/vagrant`. Con VirtualBox il meccanismo vero dipende dalla box: le *Guest Additions* (moduli del kernel della VM che parlano con VirtualBox), oppure, se la box o il `Vagrantfile` lo chiedono, una copia con `rsync` fatta solo a `vagrant up` e `vagrant reload`. Il ripiego non è automatico: Vagrant prova con le Guest Additions e, se mancano, si ferma con un errore. Alcune box, infine, la condivisione la spengono.
>
> **Perché conta.** Una cartella condivisa che in realtà è una copia fa credere che una modifica sia arrivata nella VM quando non è vero.

**Compito.** La macchina del problema 1:

- risponde al `ping` dal Mac all'indirizzo `192.168.56.10`;
- vede in `/vagrant`, in tempo reale, un file creato sul Mac nella cartella del progetto.

**Verifica.** `../../verifica.sh 01 2` (crea un file nella cartella e lo cerca nella VM).

> [!question]- Indizio 1
> Dopo aver cambiato il `Vagrantfile` la macchina accesa non se ne accorge: quale comando di `vagrant help` la riavvia rileggendo il file?

> [!question]- Indizio 2
> Il file creato sul Mac non compare in `/vagrant`? Dentro la VM, `findmnt /vagrant` ti dice se è un mount vero o una semplice cartella. Che tipo di file system dice?

**Dopo.** Quante schede di rete ha adesso la VM (`ip -br addr`)? A cosa serve ciascuna? Se dal Mac fai `ping 192.168.56.10`, attraverso quale interfaccia del Mac passa il pacchetto (`ifconfig`)?

---

## Problema 3 — Il provisioner

**Situazione.** Una macchina vuota serve a poco: deve configurarsi da sola, senza che nessuno ci entri a lanciare comandi.

> [!info] Il contesto
> **Lo scenario.** È il cuore di `devops_everywhere`: chi riceve il progetto lancia `vagrant up` e trova la macchina già pronta.
> - **Provisioner shell**: uno script di shell che Vagrant copia nella VM e lancia **come root**, alla prima creazione. Può stare dentro il `Vagrantfile` o in un file a parte del progetto.
> - **Port forwarding** (inglese, «inoltro di porta»): una porta del Mac che porta a una porta della VM attraverso il NAT. È lo stesso meccanismo della 2222 → 22.
> - **Idempotente** (latino *idem*, «lo stesso», e *potens*, «che ha potere»): un'operazione che, ripetuta, lascia il sistema come la prima volta. Uno script idempotente si può rilanciare senza fare danni né errori.
>
> **Perché conta.** Il provisioner si rilancia spesso, con `vagrant provision`, mentre lo correggi. Se alla seconda volta fallisce, non lo puoi più correggere senza distruggere la macchina.

**Compito.** La macchina, configurata **solo** dal provisioner:

- serve una pagina web sulla sua porta 80; la pagina contiene la parola `palestra`;
- la pagina si raggiunge dal Mac sia a `http://192.168.56.10/` sia a `http://localhost:8080/`;
- `vagrant provision` si può rilanciare quante volte vuoi, senza errori.

**Verifica.** `../../verifica.sh 01 3` (rilancia il provisioner due volte).

> [!question]- Indizio 1
> Che cosa serve, dentro una macchina Linux, perché una porta 80 risponda con una pagina? Quali pacchetti conosci che lo fanno, e dove tengono la pagina?

> [!question]- Indizio 2
> Nel `Vagrantfile` di partenza cerca `provision` e `forwarded_port`. Lo script del provisioner gira senza terminale: un comando che chiede «Sei sicuro? [y/N]» non riceve nessuna risposta e rinuncia. Come rispondi di sì in anticipo al gestore di pacchetti?

> [!question]- Indizio 3
> La pagina risponde da dentro la VM (`curl localhost`) ma non dal Mac? Fra la VM e il Mac c'è qualcosa che filtra le porte in ingresso: su Rocky è attivo, su Debian e Ubuntu di solito no.

**Dopo.** Cosa succede se cambi lo script e fai solo `vagrant reload`? E con `vagrant reload --provision`? Quale parte del tuo script sarebbe un problema se lo rilanciassi cento volte?

---

## Problema 4 — Da zero

**Situazione.** Una macchina che funziona solo perché ci hai messo le mani dentro non è portabile. La prova vera è distruggerla e ricrearla.

> [!info] Il contesto
> **Lo scenario.** È quello che farà chi valuta `devops_everywhere`: una macchina nuova, il tuo progetto, `vagrant up`, nient'altro.
> - **Portabile**: che funziona su un'altra macchina, con un altro utente, in un'altra cartella. Nemici tipici: percorsi assoluti del tuo Mac (`/Users/...`), file fuori dalla cartella del progetto, comandi lanciati a mano «solo una volta».
> - **Servizio abilitato**: la differenza fra *attivo* (gira adesso) e *abilitato* (parte all'avvio), già vista con systemd nel lab AdminLinux. Qui la si vede al riavvio della VM.
>
> **Perché conta.** Ciò che hai fatto a mano nella VM sparisce al primo `vagrant destroy`, e il revisore non lo ha mai avuto.

**Compito.** Nessun cambiamento nuovo: i problemi 1, 2 e 3 devono passare anche dopo che la macchina è stata distrutta e ricreata, e dopo un riavvio.

**Verifica.** `../../verifica.sh 01 4`: **distrugge la macchina**, la ricrea con `vagrant up`, la riavvia con `vagrant reload` e rifà i controlli. Qualche minuto.

> [!question]- Indizio 1
> Prima di lanciarlo, ripensa a tutto quello che hai fatto *dentro* la VM con `vagrant ssh`. È scritto anche nel provisioner?

**Dopo.** Che cosa resta sul Mac dopo `vagrant destroy` (pensa a `.vagrant/` e a `~/.vagrant.d`)? Perché il secondo `vagrant up` è stato più veloce del primo?

---

## Diario

Domande numerate, risposte e correzioni di questa lezione.

### Problema 0 — 17/12/2026

Vagrant 2.4.9 installato dall'utente; sessione registrata in `~/lab.log` del Mac. Previsioni date per tutti e sette i comandi insieme.

> **D1.** Cosa stampano `vagrant --version`, `vagrant help`, `vagrant box list`, `vagrant init --help`, `VBoxManage list vms`?
> **R.** Versione, comandi base, elenco delle box («non so cosa siano»), aiuto di `init`, VM di VirtualBox. ✅ (box spiegata prima del lancio: elenco vuoto)

> **D2.** Cosa stampa `vagrant status` in `palestra/l01` vuota?
> **R.** «Se Vagrant è attivo». ❌ Errore: serve un ambiente. Poi «non c'è nessuna macchina», «cerca nei processi» ❌; dopo l'indizio sull'ultima frase dell'errore: un file di configurazione con le macchine «installate». Il nome (`Vagrantfile`) l'ha dato Claude; precisato che descrive le macchine **da** creare, mentre `.vagrant/` ricorda quelle create. ◐

> **D3.** Cosa stampa `vagrant global-status`, e da dove prende l'elenco?
> **R.** «Se Vagrant è attivo globalmente su più utenti» ❌; poi «da `.vagrant/`» ❌; dopo l'indizio su *for this user*: `~/.vagrant.d/data/machine-index` ✅. Visto anche `--prune` per le voci rimaste dopo una cancellazione a mano.

> **D4.** Perché le box stanno in `~/.vagrant.d/boxes` e non nel progetto?
> **R.** Per usarle in progetti diversi senza scaricarle ogni volta. ✅

Errori ricorrenti: box confusa con «configurazione»; i comandi di Vagrant pensati come domande sullo stato del programma, invece che sulle macchine descritte da un `Vagrantfile`.

### Problema 1 — 17/12/2026

Box scelta: prima `generic/rocky9` (giusta per virtualbox/amd64, ma ferma al 16/01/2024), poi `openlogic/rockylinux-9` (9.8.20260817). `vagrant init` più `config.vm.hostname`; `vagrant up`; correttore 3/3.

> **D1.** Come scomponi il compito?
> **R.** Studiare il `Vagrantfile`, poi i comandi. ◐ Mancava il primo passo, scegliere la box (trovato con un indizio sul riquadro «Il contesto»).

> **D2.** Come vedi se una box è abbandonata?
> **R.** Non lo trovava sulla pagina. Mostrati la data nel numero di versione e `vagrant cloud box show BOX --versions V` (*Created*). `vagrant cloud search linux` fallisce: risposta troppo grande, va ristretta.

> **D3.** Cosa stampa `vagrant up` e qual è il passo più lento?
> **R.** «Scarica la box, che è il passo più lento, poi avvia.» ✅ ma parziale: confrontato con gli 8 passi dell'output (import, NAT e inoltro, cambio di chiave, `Setting hostname`).

> **D4.** Con quale comando entri e cosa vedi nel prompt?
> **R.** `vagrant login`, poi `vagrant powershell` ❌, poi `vagrant ssh` ✅. Utente `rocky` ✅; nome nel prompt «`default`» ❌: è `palestra`, l'hostname; `default` è il nome della macchina per Vagrant.

> **D5.** Come legge l'hostname il correttore?
> **R.** «Dai metadati di Vagrant» ❌; con l'esperimento mentale (`hostnamectl` a mano) ha capito che entra con `vagrant ssh -c` ✅.

> **D6.** Cosa c'è in `.vagrant/` e come riconosci la VM in `VBoxManage list vms`?
> **R.** Chiavi e altri file; 4 VM ✅, nome «`default`» ◐ (`l01_default_<ms>_<caso>`); la prova è l'UUID del file `id` ✅. Errore: `cat .vagrant/…` lanciato da dentro `.vagrant/…/virtualbox` (percorso relativo).

> **D7.** `halt`, `suspend`, `destroy`?
> **R.** Prima previsione: «`suspend` le spegne tutte» ❌; seconda: `suspend` salva lo stato ✅, `destroy` più lento al nuovo `up` ✅ (ma senza riscaricare la box). Stato dopo `suspend`: previsto `suspended`, è `saved` ❌.

**Imprevisto (non errore suo).** Su questo Mac `vagrant up`/`resume` dopo `suspend` falliscono: (1) il controllo porte di Vagrant 2.4.9 dava ogni porta per occupata (Ruby 3.3 + macOS 15, `EISCONN`), corretto il 17/12 in `/opt/vagrant/…/util/is_port_open.rb` (originale in `is_port_open.rb.orig`); (2) VirtualBox 7.2.20 non rilegge lo stato salvato (`VERR_SSM_DATA_UNIT_FORMAT_CHANGED`), VM in `aborted-saved`, sbloccata con `VBoxManage discardstate`. Decisione: nel lab si usa solo `vagrant halt`.

### Problema 2 — 18 e 22/12/2026

Rete privata nel `Vagrantfile`, condivisione riattivata, kernel aggiornato e Guest Additions installate a mano nella VM; correttore 5/5. Le spiegazioni sono nel [Capitolo 34](../../../docs/libro/34-vagrant-docker.md#9-rete-privata-e-cartella-condivisa).

Errori e cosa me li ha fatti capire:

- «La VM esce su internet con il port forwarding» (18/12): esce con la traduzione del NAT; l'inoltro serve solo in entrata.
- Un `=` di troppo dopo `config.vm.network`: `syntax error, unexpected label`. Corretto da solo dopo il confronto fra una proprietà che si assegna e un'azione che si chiama.
- «Si vedranno entrambi i file» dopo il primo `reload`: nessuno dei due, `unknown filesystem type 'vboxsf'`. La previsione era stata sviata da Claude, che dava per automatico il ripiego su `rsync` (corretto anche nel testo della lezione).
- Kernel da «abbassare» per farlo combaciare con `kernel-devel`: confrontando i numeri (687 contro 741) ha capito che andava aggiornato.
- ISO da far arrivare con la cartella condivisa, che era proprio ciò che mancava; `vagrant upload` non riconosciuto nell'elenco di `vagrant help`.
- Installatore scelto: `arm64`; dopo `uname -m`, quello per `x86_64` (motivato con «64 bit», che vale per entrambi).
- «I permessi ci sono, c'è la `x`»: la `x` fa partire l'installatore, che poi si ferma senza `root`.

> **D1.** La seconda scheda si dichiara dentro la VM o altrove?
> **R.** Nel `Vagrantfile`, «perché è lì che si configura la macchina». ✅

> **D2.** Cosa mostra `ip -br addr`?
> **R.** NAT, la scheda aggiunta e il loopback: tre. ✅ `eth1` riconosciuta dall'indirizzo ✅.

> **D3.** `unknown filesystem type`: sconosciuto a chi?
> **R.** Alla VM, quindi le Guest Additions vanno installate lì. ✅ Precisato: al suo kernel.

> **D4.** Dopo `dnf` sul kernel, cosa mostra `uname -r`?
> **R.** Ancora il vecchio, va riavviato. ✅

> **D5.** Perché è servito il `reload` dopo le Guest Additions?
> **R.** «Andavano avviate, c'entrano kernel e RAM». ❌ I moduli erano già caricati: mancava il `mount`, che fa Vagrant. Poi ha chiesto da solo se si poteva montare a mano: sì.

> **D6.** Da quale interfaccia del Mac esce il ping?
> **R.** Dalla host-only, `bridge100` ✅, dopo aver chiarito che la domanda riguardava il Mac.

> **D7.** Cosa resta dopo `vagrant destroy` e `vagrant up`, o sul Mac di un collega?
> **R.** «Niente, manca la box» ❌; con lo schema box + `Vagrantfile`: kernel, strumenti e `/vagrant` no ✅, ping «no», poi sì. ◐ Il difetto della soluzione: le Guest Additions non sono descritte da nessuna parte.

### Problema 3 — 22 e 28/12/2026

Passi provati a mano nella VM, prima di scrivere lo script: `httpd` installato, avviato e abilitato; pagina creata con `sudo vim`; risponde dalla VM e dal Mac. In questa box `firewalld` non è installato. Il 28/12: script in un file a parte, provisioner e inoltro nel `Vagrantfile`; correttore 9/9. La teoria è nel [Capitolo 34](../../../docs/libro/34-vagrant-docker.md#11-il-provisioner-e-linoltro-di-porta).

Errori e cosa me li ha fatti capire:

- «http» per il server web: HTTP è il protocollo, `httpd` il programma.
- `active` proposto come comando: è lo stato; `start` trovato in `systemctl --help`.
- `sudo echo … > /var/www/html/index.html`: permesso negato, perché il file lo apre la shell. Poi `> sudo /var/…`, che ha creato nella home un file chiamato `sudo`.
- Prima riga dello script scritta `!#` invece di `#!` (28/12): corretta dopo aver ragionato sui primi due byte che legge il kernel. Lo script sarebbe andato avanti lo stesso, con un errore in mezzo.
- `path` del provisioner con un nome di file diverso da quello vero: trovato confrontando l'errore di `vagrant validate` con `ls`.

> **D1.** Con `httpd` acceso e nessuna pagina, `curl` riceve una risposta?
> **R.** «No, non c'è nessun servizio». ❌ Provando: `403 Forbidden`, che è una risposta di `httpd`.

> **D2.** Nel provisioner `echo … > /var/www/html/index.html` funziona?
> **R.** Sì, «perché siamo root». ✅

> **D3.** Su una macchina appena creata, cosa succede quando il provisioner arriva a `dnf install httpd`?
> **R.** «Si blocca, perché chiede la `y` per confermare». ✅ Precisato (28/12): non resta in attesa; l'input è vuoto, `dnf` lo prende per un no e annulla l'installazione.

> **D4.** Cosa cambia se lo script viene lanciato una seconda volta?
> **R.** Il sistema resta uguale, a meno che non ci sia una versione nuova di `httpd`: in quel caso `dnf` aggiorna. ✅ Verificato nella VM con `--assumeno`.

> **D5.** Un `if` che salta lo script quando `httpd` è attivo e la pagina esiste: se domani cambi il testo della pagina nello script, cosa si vede?
> **R.** Il testo vecchio, perché lo script non parte. ✅ L'`if` era una sua proposta: qui i comandi sono già idempotenti e non serve.

> **D6.** Che strada fa una richiesta a `http://localhost:8080/`?
> **R.** Dalla 8080 del Mac alla 80 della VM ✅, attraverso la scheda NAT ✅ (detta in un secondo momento).

> **D7.** Con il solo `vagrant reload`, quali novità vengono applicate?
> **R.** L'inoltro sì, lo script no ✅; «magari solo al restart totale della macchina»: precisato, conta la creazione, `reload` è già un riavvio totale. ◐

> **D8.** Dopo il `reload`, chi ha scritto la pagina che risponde?
> **R.** «Io a mano, non lo script»: lo dice la riga `Machine already provisioned`. ✅

> **D9.** Nella VM la pagina c'è già: come dimostri che la scrive lo script?
> **R.** «Un `echo` alla fine con scritto che il file è creato» ❌: su un esempio con il percorso sbagliato ha previsto che il messaggio esce lo stesso ✅, e ha proposto un `if` sul codice di uscita ✅. La prova dall'esterno (pagina diversa prima e dopo) è arrivata con gli indizi. ◐

> **D10.** Con `>>` al posto di `>` e tre `vagrant provision`, cosa contiene la pagina, e il correttore se ne accorge?
> **R.** Il correttore no, perché `palestra` c'è sempre ✅; tre righe: sono quattro, una c'era già. ◐

### Problema 4 — 28/12/2026

Box cambiata in `bento/rockylinux-9`, script completato; correttore 16/16 con distruzione, ricreazione e riavvio. La teoria è nel [Capitolo 34, §12](../../../docs/libro/34-vagrant-docker.md#12-rendere-portabile-una-macchina).

Errori e cosa me li ha fatti capire:

- Elenco del lavoro fatto a mano: prima solo i quattro pacchetti; ricostruiti con la cronologia della VM e del Mac il `mount` della ISO, l'installatore e `vagrant upload`.
- «Senza cartella condivisa non può lanciare lo script, a meno di scriverlo nel `Vagrantfile`»: lo script arriva via SSH, non da `/vagrant`; non parte perché Vagrant si ferma al passo prima.
- Box impacchettata dalla propria VM: «al collega non mancherebbe niente». Con l'esempio di `mia-rocky` ha visto che gli mancherebbe la box.
- «Funziona tutto» dopo `vagrant up` senza errori: `/vagrant` sì, la pagina dal Mac no. La box nuova ha `firewalld` attivo.
- «`index.html` nella posizione sbagliata?»: escluso con `curl` da dentro la VM, che riceveva la pagina.
- Regola del firewall: prima senza azione e con il nome del programma (`httpd`), poi con un'azione che crea un servizio nuovo; giusta dopo l'aiuto di `firewall-cmd`.

> **D1.** Con il progetto del problema 3, a che passo si ferma `vagrant up` su una macchina nuova?
> **R.** Al montaggio delle cartelle condivise. ✅

> **D2.** Installare le Guest Additions in `provision.sh` funzionerebbe?
> **R.** «Sì» ❌: il provisioner parte dopo il passo che fallisce. La proposta di agire sulla box, invece, era giusta ✅.

> **D3.** Cambiata la box nel `Vagrantfile`, basta `vagrant reload`?
> **R.** «Sì», poi si è corretto da solo: serve `destroy`. ✅

> **D4.** Una regola solo `--permanent` rende subito raggiungibile la pagina?
> **R.** No, serve una riga che la renda effettiva senza aspettare il riavvio. ✅

> **D5.** Perché il secondo `vagrant up` da zero è più veloce?
> **R.** È rimasta la box, nella cartella generale delle box. ✅ (`~/.vagrant.d/boxes`, una per utente)


---

← [Il percorso](00-percorso.md) · ↑ [Il percorso](00-percorso.md) · → [Lezione 02](02-devops-everywhere.md)
