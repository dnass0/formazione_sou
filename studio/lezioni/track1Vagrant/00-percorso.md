---
tags:
  - lezione
  - vagrant
  - docker
aliases:
  - Track1 Vagrant — Il percorso
---
# Track1 Vagrant — Il percorso

Un mini lab per imparare Vagrant e Docker quanto basta per i due esercizi del DevOps Contest (`devops_everywhere` e `ping_pong`, in `PIANO_STUDIO.md`). Funziona come il [lab AdminLinux](../adminLinux/00-percorso.md): ogni problema descrive una situazione e il risultato atteso, non i comandi per ottenerlo.

La differenza: qui si lavora **sul Mac**. Vagrant è un programma che gira sul Mac e comanda VirtualBox; le macchine Linux le crea lui. Anche il correttore gira sul Mac e guarda le macchine dall'esterno, come farebbe chi riceve il tuo progetto ed esegue `vagrant up`.

## La mappa

| # | Lezione | Il caso pratico | Tipo | Durata | Stato |
|---|---|---|---|---|---|
| 01 | [Vagrant](01-vagrant.md) | Una macchina usa e getta, uguale ogni volta | Progetto | 90' | — |
| 02 | [`devops_everywhere`](02-devops-everywhere.md) | **Esercizio del contest** | Progetto | libera | — |
| 03 | [Docker](03-docker.md) | Un'applicazione in una scatola | Progetto, Sulla VM | 60' | — |
| 04 | [Due nodi](04-due-nodi.md) | Due macchine che si vedono, un container spostato a mano | Progetto, Riga | 60' | — |
| 05 | [`ping_pong`](05-ping-pong.md) | **Esercizio del contest** | Progetto | libera | — |

Stati: ✅ fatto · ⏳ in corso · — da fare. Le lezioni 01, 03 e 04 servono solo ad arrivare preparati alla 02 e alla 05: se una cosa la sai già, passa oltre.

## I tipi di problema

| Tipo | Cosa consegni | Come si controlla |
|---|---|---|
| **Previsioni** (problema 0) | Prima di lanciare ogni riga scrivi cosa farà | A mano, con Claude |
| **Progetto** | Un `Vagrantfile` (e i file che gli servono) nella cartella della lezione; le macchine accese | `../../verifica.sh NN P` guarda le macchine dal Mac: stato, rete, pagine, servizi |
| **Riga** | Un file `pN.sh` con **una sola riga di comando**, lanciata dal Mac | `verifica.sh` la lancia e guarda cosa è cambiato sulle macchine |
| **Sulla VM** | Osservi qualcosa che un correttore non può giudicare | A mano, con Claude |

```sh
cd ~/Git/sourcesense/formazione_sou/studio/lab/track1Vagrant
./prepara.sh 01          # crea palestra/l01
cd palestra/l01
vim Vagrantfile          # il tuo progetto
vagrant up
../../verifica.sh 01 1   # il correttore
../../verifica.sh stato  # quali macchine del lab sono accese
```

Alcune prove sono lunghe e lo dicono prima: il collaudo da zero distrugge e ricrea le macchine (qualche minuto), il ping pong si osserva per 200 secondi.

**Non leggere `verifica.sh`:** contiene i controlli, e i controlli dicono troppo.

## Come funziona un problema

1. **Situazione:** cosa succede e perché serve intervenire. Il riquadro **Il contesto** spiega le parole del mestiere.
2. **Compito:** cosa deve risultare, con nomi, indirizzi e porte esatti.
3. **Il tuo tentativo:** la documentazione locale prima di tutto: `vagrant help`, `vagrant <comando> --help`, `docker <comando> --help`, `man docker-run` (se installato) sulle macchine. Per Vagrant la documentazione vera è il sito (`developer.hashicorp.com/vagrant/docs`): qui internet è ammesso, Vagrant non è materia d'esame.
4. **Indizi:** domande chiuse nei riquadri, da aprire una alla volta. Nessuna contiene la soluzione.
5. **Verifica:** il correttore, oppure Claude.
6. **Dopo:** le domande finali, a cui rispondi spiegando ciò che hai fatto.

Le regole per lavorarci con Claude sono in [`CLAUDE.md`](../../../CLAUDE.md): le stesse del lab AdminLinux, con i comandi lanciati sul Mac invece che sulla VM.

## Preparare il Mac

Si parte da questa situazione, controllata il 16/12/2026: Mac Intel (`x86_64`), 16 GiB di RAM, VirtualBox 7.2 installato, Vagrant e Homebrew assenti.

**1. Installare Vagrant.** Dal sito ufficiale (`developer.hashicorp.com/vagrant/install`) si scarica il pacchetto per macOS e lo si installa. Poi, in un terminale nuovo:

```sh
vagrant --version
```

Ogni versione di Vagrant sa comandare solo le versioni di VirtualBox uscite prima di lei. Se `vagrant up` risponde che la versione di VirtualBox non è supportata, la soluzione è installare l'ultima versione di Vagrant.

**2. La memoria.** Ogni macchina di Vagrant è una VM di VirtualBox con la sua RAM. Tieni accese solo le macchine della lezione che stai facendo: `vagrant halt` nella cartella delle altre. `../../verifica.sh stato` ti dice quali sono accese.

**3. La rete.** Le lezioni usano indirizzi della rete `192.168.56.0/24`, la rete privata fra Mac e VM che VirtualBox accetta senza configurazioni speciali. Le macchine `lab-rocky` e le altre VM tue non devono usare gli stessi indirizzi.

**4. Registrare la sessione.** Come sulla VM, Claude legge il registro invece di aspettare che tu incolli l'output. Sul Mac il comando `script` ha opzioni diverse da Linux (`-F` invece di `-f`):

```sh
script -q -a -F ~/lab-vagrant.log
```

## Le fonti

| Fonte | Cosa ho preso |
|---|---|
| Testo degli esercizi `devops_everywhere` e `ping_pong` (DevOps Contest, Sourcesense) | Gli obiettivi delle lezioni 02 e 05 |
| [Documentazione di Vagrant](https://developer.hashicorp.com/vagrant/docs) | Concetti: box, provider, provisioner, rete, multi-machine |
| [`ealen/echo-server`](https://hub.docker.com/r/ealen/echo-server) | Il container del ping pong |
| [Lab AdminLinux](../adminLinux/00-percorso.md) | Struttura dei problemi e del kit |

---

↑ [Studio](../../README.md) · → [Lezione 01](01-vagrant.md)
