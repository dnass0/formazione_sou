---
tags:
  - lezione
  - vagrant
  - docker
aliases:
  - Track1 Vagrant 04 — Due nodi
---
# Track1 Vagrant 04 — Due nodi

Il ping pong ha bisogno di due macchine con Docker che si conoscono, e di un modo per spostare il container dall'una all'altra. Qui lo fai a mano, con un comando lanciato dal Mac. Automatizzarlo sarà la lezione 05.

```sh
./prepara.sh 04 && cd palestra/l04
```

Prima di cominciare spegni le macchine delle lezioni precedenti (`vagrant halt` nelle loro cartelle): `../../verifica.sh stato` ti dice quali sono accese.

## La mappa

| # | Problema | Tipo | Stato |
|---|---|---|---|
| 1 | Due nodi che si vedono | Progetto | ✅ |
| 2 | `p2.sh` — accendere l'eco sul nodo 2 | Riga | ✅ |
| 3 | `p3.sh` — spostarlo sul nodo 1 | Riga | ✅ |

---

## Problema 1 — Due nodi che si vedono

**Situazione.** Ti servono due macchine uguali, ciascuna con Docker, che si chiamano per nome.

> [!info] Il contesto
> **Lo scenario.** Un piccolo cluster (inglese, «grappolo»): più macchine che lavorano insieme. Ogni macchina del cluster si chiama **nodo** (latino *nodus*, «nodo», il punto in cui si incrociano i fili di una rete).
> - **Multi-machine**: un solo `Vagrantfile` che descrive più macchine. Ogni macchina ha un nome; i comandi di Vagrant agiscono su tutte, o su una sola se le dai il nome (`vagrant ssh node1`, `vagrant halt node2`).
> - **Risoluzione dei nomi**: per trasformare `node2` in un indirizzo, Linux guarda prima `/etc/hosts`, poi il DNS (l'ordine sta in `/etc/nsswitch.conf`). Sulla rete privata di VirtualBox non c'è un DNS che conosca i tuoi nodi.
> - Il `Vagrantfile` è un programma Ruby: due macchine quasi uguali si possono descrivere una volta sola, dentro un ciclo. Non è obbligatorio.
>
> **Perché conta.** Se il nodo 1 deve comandare il nodo 2, o tutti e due devono mettersi d'accordo, prima devono trovarsi.

**Compito.** In `palestra/l04` un nuovo `Vagrantfile`, due macchine:

| Nome per Vagrant | Hostname | Indirizzo |
|---|---|---|
| `node1` | `node1` | `192.168.56.11` |
| `node2` | `node2` | `192.168.56.12` |

- su entrambe Docker attivo, abilitato, usabile da `vagrant` senza `sudo`, come nella lezione 03;
- da `node1`, `ping node2` funziona, e viceversa.

Tutto dal provisioner.

**Verifica.** `../../verifica.sh 04 1`

> [!question]- Indizio 1
> Nella documentazione di Vagrant cerca la pagina *Multi-Machine*: quale metodo di `config.vm` definisce una macchina con il suo nome? Le impostazioni scritte fuori da quel blocco, per chi valgono?

> [!question]- Indizio 2
> Il provisioner della lezione 03 si può riusare così com'è, se sta in un file a parte. Il pezzo che manca è `/etc/hosts`: che righe ci devono stare, e come fai a non aggiungerle due volte se il provisioner gira di nuovo?

**Dopo.** In che ordine Vagrant crea le due macchine? Cosa succede a `vagrant ssh` senza nome? Quanta RAM ha ciascuna macchina, e dove lo hai deciso (o chi lo ha deciso al posto tuo)?

---

## Problema 2 — `p2.sh`

**Situazione.** Vuoi accendere il server eco su un nodo preciso senza entrarci: un solo comando dal Mac.

> [!info] Il contesto
> **Lo scenario.** È il primo pezzo di qualunque automazione: un comando che fa una cosa su una macchina da lontano.
> - **`vagrant ssh` con un comando**: Vagrant può entrare in una macchina, lanciare un comando ed uscire, come `ssh host comando`. Il codice di uscita è quello del comando.
>
> **Perché conta.** Se una cosa la sai fare con un comando da fuori, la sai anche mettere in uno script, in un cron, in un servizio.

**Compito.** `p2.sh`, **una sola riga** lanciata dal Mac nella cartella `palestra/l04`, accende su `node2` un container di nome `eco` dall'immagine `ealen/echo-server`, pubblicato sulla porta `8080` del nodo. Dopo, `http://192.168.56.12:8080/` risponde e `http://192.168.56.11:8080/` no.

**Verifica.** `../../verifica.sh 04 2` (prima rimuove ogni container `eco` dai due nodi, poi lancia la tua riga).

> [!question]- Indizio 1
> `vagrant ssh --help`: quale opzione passa un comando da eseguire? Il comando è quello che hai usato a mano nella lezione 03.

**Dopo.** Il comando lo esegue la shell del Mac o quella del nodo? Se scrivi `$(hostname)` dentro il comando, fra virgolette doppie o semplici, quale nome esce, e perché?

---

## Problema 3 — `p3.sh`

**Situazione.** Il nodo 2 va in manutenzione: il server eco deve passare sul nodo 1.

> [!info] Il contesto
> **Lo scenario.** Una migrazione a mano: spegnere da una parte, accendere dall'altra.
> - **Migrare un container**: un container non si «sposta» davvero. Si ferma (e si rimuove) su un nodo e se ne crea uno nuovo, dalla stessa immagine, sull'altro. Lo stato scritto dentro il vecchio container si perde: per il server eco non importa, perché non scrive niente di suo.
> - **L'ordine conta.** Se accendi prima e spegni poi, per un attimo i container sono due. Se spegni prima e accendi poi, per un attimo non ce n'è nessuno.
>
> **Perché conta.** Il ping pong è questa stessa mossa, ripetuta ogni minuto, senza di te.

**Compito.** `p3.sh`, **una sola riga** lanciata dal Mac, sposta il container `eco` da `node2` a `node1`. Dopo, risponde `http://192.168.56.11:8080/`, `http://192.168.56.12:8080/` no, e su `node2` non c'è più nessun container `eco` (né acceso né fermo).

**Verifica.** `../../verifica.sh 04 3` (prima lancia `p2.sh`, poi la tua riga).

> [!question]- Indizio 1
> Sono due comandi, su due nodi diversi. Quale operatore del Mac lancia il secondo solo se il primo è riuscito? E quale ordine scegli fra i due, sapendo cosa dice il riquadro?

**Dopo.** Quanto tempo è rimasto senza risposta il server, durante lo spostamento? Cosa succede se lanci `p3.sh` due volte di fila? Cosa succede se `node2` è spento?

---

## Diario

Domande numerate, risposte e correzioni di questa lezione.

### Problema 1 — 28/12/2026

Struttura a due blocchi `define` trovata da solo. La teoria è nel [Capitolo 34, §16](../../../docs/libro/34-vagrant-docker.md#16-più-macchine-in-un-vagrantfile).

Errori e cosa me li ha fatti capire:

- Un `end` mancante: riconosciuto dal messaggio, come il `fi` dimenticato.
- `config.vm` dentro i blocchi dei nodi: vale per tutte le macchine; dentro va usato il nome fra le barre.
- `echo` con `\t` e `\n`: Bash li scrive così come sono.
- Controllo «solo se manca» scritto con `[[ $(grep -q …) ]]`, senza file e con uno spazio unificatore (Option + spazio): bastava `if ! grep -q`.

> **D1.** Come si entra in `node2`?
> **R.** `vagrant ssh node2`. ✅

### Problema 2 — 28/12/2026

- `-c` messo prima del nome del nodo, `-h` al posto di `-d`: un'opzione con valore prende la parola dopo.
- «Non devo scrivere che va avviato `p2.sh`?»: chiarito dove gira (sul Mac) e chi lo lancia.

### Problema 3 — 28/12/2026

Ordine giusto al primo colpo: prima togliere, poi accendere, così non ci sono mai due `eco` insieme.

- `docker stop node2 eco` lanciato sul Mac: Docker sta nelle VM, e `node2` verrebbe letto come nome di un container.
- Comando dopo `-c` senza virgolette: arriva solo la prima parola.

### Dopo — 29/12/2026

> **D1.** Chi ha deciso i 3072 MiB di RAM di ogni nodo?
> **R.** La box: è scritto nel suo file `.ovf`. ✅

> **D2.** `$(hostname)` dentro il comando: che nome esce con le virgolette doppie, e con gli apici?
> **R.** Doppie: il nome del Mac. Apici: quello della VM. ✅

> **D3.** Due container con lo stesso nome su due VM diverse? (domanda sua)
> **R.** Sì: ogni VM ha il suo `dockerd`. Il nome è unico solo dentro lo stesso Docker.

> **D4.** `p3.sh` lanciato due volte di fila?
> **R.** Prima «errore, stesso nome»; poi: errore su `docker stop`, su `node2` `eco` non esiste più, e `&&` ferma la riga. `eco` resta su `node1`. ✅

> **D5.** E se `node2` è spento?
> **R.** `eco` non parte su `node1`. ✅ Il motivo non è `eco`: è `vagrant ssh` che non riesce a entrare in una macchina spenta.


---

← [Lezione 03](03-docker.md) · ↑ [Il percorso](00-percorso.md) · → [Lezione 05](05-ping-pong.md)
