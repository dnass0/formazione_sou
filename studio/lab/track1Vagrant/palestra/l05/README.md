# ping_pong

Due macchine Rocky Linux con Docker. Il container `ealen/echo-server` gira su una sola alla volta.
Ogni 60 secondi si spegne su una e si accende sull'altra.

## Come si usa

Dalla cartella del progetto:

```sh
vagrant up
```

Tutto il processo necessita di qualche minuto per essere avviato. Quando ha finito, il container sta già passando da un nodo all'altro. Non serve fare altro, è tutto automatizzato grazie all'utilizzo di pingpong.service.

Per controllare, è possibile aprire:

- http://192.168.56.11:8080/ (node1)
- http://192.168.56.12:8080/ (node2)

Risponde una pagina sola, quella che sta attualmente funzionando, l'altra invece dà errore.

### Vederlo nel terminale

Per vedere tutto il processo da terminale, al posto di `vagrant up` si può lanciare:

```sh
bash start.sh
```

Accende le macchine, fa ripartire il conto da node1 e mostra dove gira il container, con un puntino a ogni controllo, circa uno al secondo:

```
NODO 1.....................................................
NODO 2..................................
```

Ctrl+C per smettere di guardare. Il container continua a spostarsi in ogni caso.

## Come funziona

Su tutti e due i nodi gira lo stesso script, `pingpong.sh`. Ogni secondo conta quanti minuti sono passati dal via:

- minuti pari: tocca a node1
- minuti dispari: tocca a node2

Se tocca a lui accende il container, se no lo spegne. Il turno si decide solo con l'orologio, ma prima di accendere ogni nodo controlla che l'altro abbia smesso di rispondere: in questo modo non ci sono mai due container insieme.

Il via lo dà `start.sh`, che scrive la stessa ora su tutti e due. Se non viene utilizzato, contano i minuti dell'orologio normale (via equivale a 0).

I file:

- `Vagrantfile`: crea le due macchine e ci copia dentro i file
- `provision.sh`: installa Docker, crea il container spento e installa il servizio
- `pingpong.sh`: decide su quale nodo deve girare il container
- `pingpong.service`: tiene acceso lo script e lo fa ripartire a ogni avvio
- `start.sh`: gira sul computer, dà il via e mostra dove si trova il container

## Limiti

- Se un nodo si spegne, l'altro non prende il suo posto. Continua a fare solo i suoi minuti, e negli altri non risponde nessuno.
- Gli orologi devono essere d'accordo. Se si sfasano, potrebbero nascere problemi con la simultaneità dei servizi: fino ad ora non c'è mai stato nessun problema durante i test.
- Senza `start.sh` il primo turno può durare meno di 60 secondi, motivo per il quale ho creato il sistema con `start.sh`: in questo modo si perde solo qualche secondo, il tempo di avvisare i nodi.
- Nel passaggio può esserci un attimo in cui non risponde nessuno, nel visualizzatore comparirà comunque un punto.