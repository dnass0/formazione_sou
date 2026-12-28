# Resoconto – 2026-12-28 – Ripasso quotidiano, lab track1Vagrant

## Di cosa abbiamo parlato

1. Ripasso quotidiano sul 24/12, con la domanda a distanza (21/12, `git merge`) e tre extra scaduti (parametri speciali, rimozione delle virgolette, `x=5 cmd`): 6 ✅, 4 ◐, 2 ❌. Dettaglio nel [diario di dicembre](../ripasso/2026-12.md).
2. Ripreso il lab track1Vagrant, lezione 01, problema 3 (provisioner).
3. Problema 3: `dnf` in uno script senza tastiera e l'opzione che risponde di sì in anticipo; poi `provision.sh`, provisioner e inoltro nel `Vagrantfile`, prova che la pagina la scrive lo script. Correttore 9/9: problema 3 concluso.
4. Problema 4 (da zero): elenco del lavoro fatto a mano, box `bento/rockylinux-9` al posto di `openlogic`, pagina bloccata dal firewall della box nuova. Correttore 16/16: lezione 01 conclusa.
5. Lezione 02 (`devops_everywhere`): idea scelta, `formazione_sou` sfogliabile con gitweb. `Vagrantfile` e `provision.sh` scritti, la pagina funziona dal browser del Mac. `README.md` scritto da Claude su richiesta. Correttore passato per i problemi 1 e 2, anche dopo l'aggiunta di `set -e`.
6. Lezione 03 (Docker), problema 1: Docker Engine dal provisioner, correttore 7/7; problema 0 (previsioni su `docker run`); problema 2: container `eco` raggiungibile dal Mac, correttore 4/4; problema 3: regola di riavvio, correttore 5/5. Lezione 03 conclusa.
7. Lezione 04 (due nodi): problema 1 (due macchine con Docker che si vedono per nome) e problema 2 (`eco` acceso su `node2` dal Mac); problema 3 (`eco` spostato su `node1`). Correttori passati, lezione 04 conclusa.

## Concetti spiegati

- Un numero HTTP (200, 403, 404) vuol dire che un server web ha risposto; con `httpd` fermo il kernel risponde RST: `Connection refused`.
- `authorized_keys` contiene chiavi pubbliche in chiaro: servono a verificare, per entrare serve la privata ([Capitolo 26](../libro/26-ssh.md)).
- Lanciare un file (`x`) e scrivere in una directory (`w`) sono due controlli separati. Uno script esce con il codice dell'ultimo comando, che può nascondere un errore precedente.
- `Vagrantfile`: le proprietà si assegnano con `=`; le azioni no, e si possono ripetere.
- Merge a tre vie: per ogni riga Git guarda chi l'ha cambiata rispetto alla base. Conflitto solo se entrambi i rami la cambiano in modo diverso (o se le righe cambiate sono attaccate); le date non contano. Nel fast-forward si sposta solo l'etichetta.
- Ogni lancio di uno script è un processo nuovo, con un PID nuovo; `source` resta nella shell corrente. Rimozione delle virgolette e `nome=valore comando`: [Capitolo 09](../libro/09-scripting-bash.md).
- `dnf install` senza nessuno alla tastiera: l'input è finito (EOF), vale la risposta predefinita `N` e l'installazione è annullata. Con `-y` (`--assumeyes`) la domanda non viene fatta.
- Provisioner, quando parte, idempotenza, strada dell'inoltro, prova dall'esterno: [Capitolo 34, §11](../libro/34-vagrant-docker.md#11-il-provisioner-e-linoltro-di-porta).
- Ordine dei passi di `vagrant up`, box pronte contro `vagrant package`: [Capitolo 34, §12](../libro/34-vagrant-docker.md#12-rendere-portabile-una-macchina). Regola runtime e permanente, rifiuto visto dal Mac: [Capitolo 25](../libro/25-firewalld.md).
- CGI, gitweb, `Alias`, etichetta SELinux e `restorecon`: [Capitolo 34, §13](../libro/34-vagrant-docker.md#13-pagine-create-al-momento-cgi-e-gitweb).

## Decisioni prese

- Progetto del contest: gitweb su `formazione_sou`, clonato via HTTPS dal provisioner; solo inoltro di porta, `/vagrant` spenta.
- La box del lab è ora `bento/rockylinux-9`, che ha già le Guest Additions. La VM vecchia è stata distrutta.
- Settimanale (21–24/12), mensile e recupero rimandati: dopo il quotidiano si passa al lab.

## File creati o modificati

- `docs/ripasso/2026-12.md`, `docs/ripasso/argomenti.md`: quotidiano del 28/12.
- `studio/lezioni/track1Vagrant/01-vagrant.md`: problemi 3 e 4 conclusi, diario e indizio 2 corretto (`dnf` rinuncia, non aspetta).
- `studio/lezioni/track1Vagrant/00-percorso.md`: lezioni 01, 02, 03 e 04 concluse; `02-devops-everywhere.md`: diario.
- `docs/libro/34-vagrant-docker.md` (§11–16), `docs/libro/25-firewalld.md` (§3), `docs/libro/glossario.md` (CGI, gitweb, provisioner, restorecon).
- `docs/resoconti-chat/2026-12-28-ripasso-lab-vagrant.md`, `docs/README.md`: questo resoconto e l'indice.

## Cose che devo fare io

- [x] Ripasso quotidiano del 28/12
- [ ] Ripasso settimanale (21–24/12), mensile e recupero
- [x] Lab track1Vagrant, lezione 01, problema 3
- [x] Lab track1Vagrant, lezione 01, problema 4
- [x] Lab track1Vagrant, lezione 02, problemi 1 e 2
- [ ] Lezione 02: domande del «Dopo»; rileggere il `README.md`; consegna del progetto (repository o link)
- [x] Lab track1Vagrant, lezione 03, problema 1
- [x] Lezione 03, problemi 0 e 2
- [x] Lezione 03, problema 3
- [x] Lab track1Vagrant, lezione 04, problemi 1 e 2
- [x] Lezione 04, problema 3
- [ ] Lezione 04: domande del «Dopo»; poi lezione 05 (`ping_pong`)
- [ ] Le altre voci ancora aperte del [resoconto del 22/12](2026-12-22-ripasso.md)

## Domande aperte / da riprendere

- Libro: il merge (fast-forward, tre vie, conflitti) non è ancora in nessun capitolo.
- Restano quelle del [resoconto del 22/12](2026-12-22-ripasso.md).
