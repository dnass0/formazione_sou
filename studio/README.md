# Studio – lab a problemi

Ogni problema descrive una situazione da sistemista e il risultato atteso, non i comandi per ottenerlo. Lo script o il comando si scrive sulla VM; un correttore lo prova dall'esterno, come all'esame EX200.

| Lab | Lezioni | Kit |
|---|---|---|
| Scripting (24 lezioni) | [`lezioni/scripting/`](lezioni/scripting/00-percorso.md), più gli [allenamenti](lezioni/scripting/allenamenti.md) | [`lab/scripting/`](lab/scripting/) |
| AdminLinux (15 lezioni, comandi sulla *Rocky Linux Admin Guide*) | [`lezioni/adminLinux/`](lezioni/adminLinux/00-percorso.md) | [`lab/adminLinux/`](lab/adminLinux/) |
| gitPractice (1 lezione, cinque esercizi Git, i quattro dell'Academy e il Bonus sui due remote: merge, conflitti, storia riscritta, specchio) | [`lezioni/gitPractice/`](lezioni/gitPractice/00-percorso.md) | [`lab/gitPractice/`](lab/gitPractice/) |
| Reti (25 moduli in due tappe: dal filo Ethernet ai servizi EX200, poi le reti in profondità; si lavora nella VM «reti» creata da Vagrant) | [`lezioni/reti/`](lezioni/reti/00-percorso.md) | [`lab/reti/`](lab/reti/) |
| track1Vagrant (5 lezioni, Vagrant e Docker per `devops_everywhere` e `ping_pong`; si lavora sul Mac) | [`lezioni/track1Vagrant/`](lezioni/track1Vagrant/00-percorso.md) | [`lab/track1Vagrant/`](lab/track1Vagrant/) |

Si parte dal `00-percorso.md` di ciascun lab: mappa, ordine delle lezioni e stato.

## Il kit

| File | A cosa serve |
|---|---|
| `prepara.sh NN` | crea i dati di prova della lezione in `palestra/lNN/dati/` (rilanciabile) |
| `verifica.sh NN [problema]` | prova script e comandi e dice cosa passa |
| `verifica.sh stato` | riepilogo di ciò che è già preparato |
| `palestra/` | i miei script e le mie risposte; `dati/` non va su git |

## Uso (sulla VM)

```sh
cd ~/formazione_sou && git pull
script -f -q -a ~/lab.log              # registra la sessione

cd studio/lab/scripting
./prepara.sh 01 && cd palestra/l01
../../verifica.sh 01 1                 # lezione 01, problema 1
```

AdminLinux si usa allo stesso modo da `studio/lab/adminLinux`; i problemi «Sistema» cambiano la VM e si correggono con `sudo ../../verifica.sh NN P`. Il lab di reti gira nella sua VM «reti» (`vagrant up` da `studio/lab/reti`), sempre con `sudo`: `sudo ./prepara.sh MM L` e `sudo ../../../verifica.sh MM L P`. Il lab track1Vagrant invece si usa **sul Mac**, da `studio/lab/track1Vagrant`, dove girano Vagrant e VirtualBox.

## Regole

- Le regole per lavorarci con Claude sono in [`CLAUDE.md`](../CLAUDE.md), sezioni «Lezioni di scripting a problemi», «Lab AdminLinux» e «Lab di reti».
- Le soluzioni non stanno nel repository, tranne i miei file in `palestra/`.
- La teoria va nel [libro](../docs/libro/README.md), gli errori nel [registro del ripasso](../docs/ripasso/argomenti.md).
- Le parti derivate dalle guide Rocky Linux sono sotto licenza CC BY-SA 4.0 (fonti in ciascun `00-percorso.md`).
