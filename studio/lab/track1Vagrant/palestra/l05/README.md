# ping_pong

Due macchine Rocky Linux con Docker. Il container `ealen/echo-server` gira su una sola alla volta.
Ogni 60 secondi si spegne su una e si accende sull'altra.

## Cosa serve

- Vagrant e VirtualBox
- un computer con processore Intel o AMD
- 6 GB di RAM liberi, 3 per macchina
- internet
- gli indirizzi 192.168.56.11 e 192.168.56.12 liberi

## Come si usa

Dalla cartella del progetto:

```sh
vagrant up
```

La prima volta ci mette qualche minuto. Quando ha finito, la partita è già iniziata. Apri:

- http://192.168.56.11:8080/ (node1)
- http://192.168.56.12:8080/ (node2)

Risponde una pagina sola. L'altra dà errore, ed è giusto così. Aspetta un minuto e ricarica: si scambiano.

Mentre `vagrant up` lavora ancora su node2, node1 gioca da solo: in quel momento nei minuti dispari non risponde nessuno.

## Come funziona

Su tutti e due i nodi gira lo stesso script, `pingpong.sh`. Ogni secondo guarda l'ora:

- minuto pari: tocca a node1
- minuto dispari: tocca a node2

Se tocca a lui accende il container, se no lo spegne. I due nodi non si parlano: guardano solo l'orologio.

I file:

- `Vagrantfile`: crea le due macchine e ci copia dentro i file
- `provision.sh`: installa Docker, crea il container spento e installa il servizio
- `pingpong.sh`: decide di chi è il turno
- `pingpong.service`: tiene acceso lo script e lo fa ripartire a ogni avvio

## Limiti

- Se un nodo si spegne, l'altro non prende il suo posto. Continua a fare solo i suoi minuti, e negli altri non risponde nessuno.
- Gli orologi devono essere d'accordo. Se si sfasano, per un po' i container sono due oppure nessuno.
- Il primo turno può durare meno di 60 secondi, perché il cambio segue l'orologio e non il momento in cui si parte.
- Nel passaggio può esserci un attimo in cui non risponde nessuno.
- La regola pari e dispari va bene per due nodi. Con tre va cambiata.

## Come si spegne

```sh
vagrant halt       # le spegne
vagrant destroy    # le cancella
```
