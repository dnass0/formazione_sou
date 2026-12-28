---
tags:
  - lezione
  - vagrant
aliases:
  - Track1 Vagrant 02 — devops_everywhere
---
# Track1 Vagrant 02 — `devops_everywhere`

Il primo esercizio del contest. Il testo originale:

> Creare un progetto Vagrant. Tramite un provisioner a vostra scelta (shell scripting, Puppet, Ansible, Chef, ecc...) configurate una macchina Linux (nessuna preferenza sulla distribuzione). Sarete liberi di decidere cosa far fare alla macchina. L'importante è che sia portabile. Colui che analizzerà il vostro progetto dovrà eseguire `vagrant up` e utilizzarla. [...] Il progetto deve veramente essere di base. Date spazio alla fantasia, potete configurare anche una web radio per quanto mi riguarda. L'aspetto fantasioso sarà un dato preferenziale.

Hai già tutto quello che serve dalla lezione 01. Qui conta l'idea, e la cura con cui la consegni.

```sh
./prepara.sh 02 && cd palestra/l02
```

Se preferisci tenere il progetto in un repository tuo (per consegnarlo con un link), lavora lì e indica al correttore dove si trova: `PROGETTO=~/percorso/del/progetto ../../verifica.sh 02`.

## La mappa

| # | Problema | Tipo | Stato |
|---|---|---|---|
| 1 | Il progetto | Progetto | ✅ |
| 2 | Il collaudo | Progetto (lungo) | ✅ |

---

## Problema 1 — Il progetto

**Situazione.** Devi consegnare una macchina che fa qualcosa di tuo, che il revisore accende con `vagrant up` e sa usare senza chiederti niente.

> [!info] Il contesto
> **Lo scenario.** Il revisore apre la cartella, legge il `README.md`, lancia `vagrant up`, prova la macchina. Ha pochi minuti e nessuna voglia di indovinare.
> - **README** (inglese, «leggimi»): il file che spiega cosa fa il progetto e come usarlo. È la prima cosa che si legge, e l'unica che il revisore legge per intero.
> - **Prova**: un comando che il revisore lancia **dal Mac** per vedere che la macchina fa ciò che promette (aprire una pagina, collegarsi a una porta, ascoltare un flusso...). Esce con 0 se funziona.
>
> **Perché conta.** «Funziona sul mio computer» è la frase che Vagrant è nato per eliminare. E una macchina che funziona ma che nessuno sa usare per il revisore non funziona.

**Compito.** Nella cartella del progetto:

- un `Vagrantfile` e tutti i file che servono al provisioner (quello che vuoi: shell, Ansible, Puppet...);
- un `README.md` che spiega cosa fa la macchina e come usarla, con **una** riga che comincia con `Prova:` seguita dal comando di prova, per esempio `Prova: curl -fsS http://localhost:8000/`;
- nessun percorso assoluto del tuo Mac, nessun file preso da fuori della cartella;
- la macchina accesa, e il comando di prova che esce con 0.

Cosa far fare alla macchina lo decidi tu. Una web radio, un gioco nel terminale, una pagina che cambia ogni minuto, un servizio che risponde in modo strano: la fantasia è un punto a favore.

**Verifica.** `../../verifica.sh 02 1`

> [!question]- Indizio 1
> Non hai idee? Pensa a cosa hai già fatto nel percorso (script, servizi di systemd, cron, pagine web) e chiediti cosa sarebbe divertente vedere da un browser o da un terminale del Mac.

> [!question]- Indizio 2
> Un provisioner lungo dentro il `Vagrantfile` diventa illeggibile. Il provisioner shell può anche lanciare un file del progetto: dove si trova quel file, rispetto al `Vagrantfile`, perché funzioni anche sul computer del revisore?

**Dopo.** Perché hai scelto quel provisioner? Cosa vede il revisore se lancia `vagrant up` senza internet? Quale parte del progetto dipende da qualcosa che fra un anno potrebbe non esistere più (la box, un pacchetto, un indirizzo)?

---

## Problema 2 — Il collaudo

**Situazione.** Prima di consegnare, fai quello che farà il revisore: il progetto in una cartella nuova, su macchine che non sono mai esistite.

> [!info] Il contesto
> **Lo scenario.** Il revisore non ha la tua cartella `.vagrant/`, né le tue box già scaricate in cache con quel nome, né i file che hai dimenticato di consegnare.
> - **Collaudo** (da *collaudare*, «approvare dopo una prova»): la prova finale prima della consegna, fatta nelle condizioni di chi riceve.
> - Se il progetto sta in un repository git, il correttore copia **solo i file che git conosce** (tracciati, o nuovi ma non ignorati): sono quelli che il revisore avrà con `git clone`.
>
> **Perché conta.** È il controllo che il revisore fa per primo. Se fallisce, il resto del progetto non lo guarda nessuno.

**Compito.** Nessun cambiamento nuovo: il progetto deve funzionare, comando di prova compreso, anche copiato in una cartella nuova e acceso da zero.

**Verifica.** Spegni prima la tua macchina (`vagrant halt`: la copia userebbe gli stessi indirizzi e le stesse porte), poi `../../verifica.sh 02 2`. Il correttore copia il progetto, lancia `vagrant up`, la prova, e alla fine distrugge la copia. Qualche minuto.

**Dopo.** Cosa manca ancora per consegnarlo (un repository, un link, una riga nel README su quanta RAM serve)? Cosa cambieresti se il revisore usasse un Mac con processore Apple (ARM)?

---

## Diario

Domande numerate, risposte e correzioni di questa lezione.

### Problemi 1 e 2 — 28/12/2026

Idea: una pagina web per sfogliare il repository `formazione_sou`, con gitweb e `httpd`. Correttore passato per entrambi i problemi, collaudo da zero compreso. Il `README.md` l'ha scritto Claude su richiesta; la riga `Prova:` l'ha fatta semplificare lui («serve per forza il `grep`?»: no, basta `curl -f`). La teoria è nel [Capitolo 34, §13](../../../docs/libro/34-vagrant-docker.md#13-pagine-create-al-momento-cgi-e-gitweb).

Errori e cosa me li ha fatti capire:

- `validate` fallito: la riga del provisioner c'era, il file no.
- «Non avevamo detto che bastava il NAT?»: confusi collegamento di rete, protocollo e programma; chiarito con il paragone della telefonata.
- `if` scritto senza spazi attorno alle parentesi, senza `then` e `fi`, con `! -a` (sempre vero): riscritto giusto dopo la forma generale.
- `404 - No projects found`: errore di Claude, che aveva dato per predefinito il valore commentato in `/etc/gitweb.conf`; quello vero sta nel programma.
- Pagina ancora vuota con la configurazione giusta: etichetta SELinux sbagliata sul clone, trovata nei registri. Le righe con `sed`, `git clone` e `restorecon` le ha date Claude, le prime due su richiesta.

> **D1.** Come arriva il repository nella VM del revisore?
> **R.** Prima «nella box», scartata da solo perché andrebbe distribuita ✅; poi durante il provisioner, «dato che non serve prima» ✅.

> **D2.** Quale indirizzo per il clone, SSH o HTTPS?
> **R.** HTTPS. ✅ Precisato: SSH chiede una chiave anche per un repository pubblico.

> **D3.** Quali impostazioni della lezione 01 si possono togliere?
> **R.** La cartella condivisa ✅ (va spenta, non solo tolta) e la rete privata ✅.

> **D4.** Dopo l'installazione di gitweb, `/git/` risponde `404`: cosa fare?
> **R.** `reload` ✅; nello script, gitweb va installato prima di avviare `httpd` ✅.

> **D5.** Cosa succede al secondo `git clone` nella stessa directory?
> **R.** «Niente, o crea una nuova cartella» ❌: dà errore. Il rimedio, controllare se c'è già, era giusto ✅.

> **D6.** Senza internet, `vagrant up` segnala il guasto? E la prova?
> **R.** `vagrant up` no ✅, la prova non passa ✅; «dovrebbe dare 403» ❌: manca anche `httpd`, quindi non arriva nessun numero HTTP.


---

← [Lezione 01](01-vagrant.md) · ↑ [Il percorso](00-percorso.md) · → [Lezione 03](03-docker.md)
