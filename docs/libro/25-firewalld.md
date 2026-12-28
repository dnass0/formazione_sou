# Capitolo 25 – Firewall: firewalld

> Capitolo **in corso**: nasce il 2026-12-10 dallo Step 5 delle esercitazioni (Apache sulla Rocky, irraggiungibile dalla Debian finché non si apre l'HTTP).

## Obiettivi

Alla fine del capitolo (per ora) saprai:

- spiegare cosa sono zone, servizi, regole runtime e permanenti in `firewalld`;
- riconoscere dal lato client un firewall che rifiuta;
- distinguere l'apertura di un servizio da un inoltro di porta;
- distinguere «servizio abilitato» da «servizio avviato» in systemd.

## Prerequisiti

- Capitolo 16 (porte, handshake TCP, i tre esiti di una connessione, ICMP).

---

## Teoria

### 1. Prima del firewall: il servizio deve girare

Installare un pacchetto come `httpd` (*HTTP daemon*, Apache su Rocky; su Debian si chiama `apache2`) non avvia niente. Con `systemctl` (*system control*, lo strumento per comandare **systemd**) ci sono due azioni distinte:

- **avviare** (`start`): far partire il processo adesso;
- **abilitare** (`enable`): farlo partire a ogni avvio. In pratica `enable` crea un link simbolico in `/etc/systemd/system/multi-user.target.wants/` che punta all'*unit file* `/usr/lib/systemd/system/httpd.service`. `multi-user.target` è lo stato che systemd raggiunge a ogni avvio normale senza grafica, e la cartella `.wants/` elenca i servizi che quello stato «vuole».

Una non implica l'altra: subito dopo `systemctl enable httpd`, `systemctl status httpd` mostra `Loaded: … enabled` ma `Active: inactive (dead)`. `enable` ha un'opzione per avviare anche subito (vedi `man systemctl`, voce `enable`).

### 2. Cos'è firewalld

`firewalld` è il servizio che su Rocky (e su tutta la famiglia Red Hat) gestisce il firewall del kernel: decide quali pacchetti in arrivo lasciar passare. Si comanda con `firewall-cmd`. Debian, di default, non ha un firewall attivo.

Tre concetti:

- **zona**: un insieme di regole, applicato a una o più interfacce. La scheda della VM (`enp0s3`) sta nella zona di default, `public`;
- **servizio**: un nome che raggruppa porte e protocolli (es. `ssh` = TCP 22). Nella zona `public` di Rocky, di default, sono permessi `ssh`, `cockpit` e `dhcpv6-client`, ma **non** l'HTTP. L'elenco dei nomi conosciuti si ottiene con `--get-services`;
- **runtime e permanente**: una modifica *runtime* vale subito ma sparisce al riavvio di `firewalld` o della macchina; una modifica `--permanent` viene scritta su disco ma non è attiva finché `firewalld` non ricarica la configurazione. All'EX200 la regola deve sopravvivere al riavvio.

### 3. Rifiutare non è scartare

Per i pacchetti non permessi, la zona `public` **rifiuta** (*reject*): risponde con un messaggio ICMP «destinazione irraggiungibile, vietato dall'amministratore». Il client lo riceve subito e il suo kernel lo traduce in `No route to host` (in italiano `Nessun instradamento per l'host`), anche se la strada esiste e il `ping` funziona (capitolo 16, paragrafo 5). Se invece il firewall **scartasse** (*drop*) il pacchetto in silenzio, il client vedrebbe un timeout.

Caso reale, 10/12/2026, dalla Debian verso la Rocky con `httpd` attivo e firewall di default:

```
* connect to 10.0.2.15 port 80 from 10.0.2.3 port 60362 failed: Nessun instradamento per l'host
curl: (7) Failed to connect to 10.0.2.15 port 80 after 2 ms: Could not connect to server
```

La previsione era `Connection refused`: sbagliata, perché il RST lo manda il kernel quando il pacchetto **arriva** a una porta senza nessuno in ascolto. Qui il pacchetto si è fermato al firewall, e in ogni caso Apache era in ascolto.

**Lo stesso rifiuto visto da macOS** (28/12/2026, lab track1Vagrant): il `curl` del Mac stampa `Connection refused`. Da un Mac quel messaggio ha quindi due cause possibili, porta senza nessuno in ascolto o firewall che rifiuta; si distinguono provando da dentro la macchina.

### 4. Aprire un servizio o inoltrare una porta

Nella sezione *Zone Options* di `man firewall-cmd` ci sono opzioni dal nome simile ma dallo scopo diverso:

- `--add-service=<servizio>` e `--add-port=<porta>/<protocollo>`: **permettono** il traffico in arrivo verso un servizio che gira sulla macchina stessa. Il primo è preferibile perché la regola si legge da sola;
- `--add-forward-port=port=…:proto=…[:toport=…][:toaddr=…]`: **inoltra** il traffico che arriva su una porta verso un'altra porta o un'altra macchina. È lo stesso concetto della regola di inoltro di porta di VirtualBox, e non serve per un servizio locale.

---

## Comandi e file di riferimento

| Comando / file | A cosa serve | Man page |
|---|---|---|
| `systemctl start` / `enable` / `status` | avviare / abilitare all'avvio / vedere lo stato di un servizio | `systemctl(1)` |
| `firewall-cmd --get-services` | nomi dei servizi conosciuti | `firewall-cmd(1)` |
| `firewall-cmd --list-all` | regole della zona di default | `firewall-cmd(1)` |
| `firewall-cmd --add-service` / `--add-port` | permettere un servizio / una porta | `firewall-cmd(1)` |
| `firewall-cmd --permanent`, `--reload` | scrivere su disco / ricaricare la configurazione | `firewall-cmd(1)` |
| `/usr/lib/firewalld/services/` | definizioni XML dei servizi | `firewalld.service(5)` |

## Errori comuni e troubleshooting

- Abilitare un servizio senza avviarlo (o il contrario).
- Aggiungere una regola solo runtime: dopo il riavvio la porta è di nuovo chiusa.
- Aggiungere una regola solo `--permanent` senza ricaricare: non è ancora attiva.
- Usare `--add-forward-port` per aprire una porta di un servizio locale.
- Leggere `No route to host` come un problema di rotte quando il `ping` funziona.

## Collegamento con l'esame EX200

- *Restrict network access using firewall-cmd/firewall*.
- *Start, stop, and check the status of network services* e *Configure systems to boot into a specific target automatically* (per `enable` e i target).

## Esercizi

1. Elenca le regole attive della zona di default sulla Rocky. Quali servizi sono permessi?
2. Apri l'HTTPS (porta 443) solo in runtime. Prevedi cosa succede dopo un riavvio di `firewalld`, poi verifica.
3. Fai la stessa cosa in modo permanente, nei due modi possibili.
4. Chiudi di nuovo l'HTTP e verifica dalla Debian l'errore di `curl -v`.
5. Trova il file XML che definisce il servizio `http` e leggi quali porte contiene.

## Domande di autoverifica

1. Che differenza c'è tra `enable` e `start`? Cosa crea `enable` sul disco?
2. Perché un pacchetto rifiutato dal firewall produce `No route to host` e non `Connection refused`?
3. Cosa vedrebbe il client se il firewall scartasse i pacchetti invece di rifiutarli?
4. Quando una regola `--permanent` diventa attiva?
5. Perché `--add-forward-port` non serve per Apache sulla stessa macchina?

## Fonti

- `man firewall-cmd`, `man firewalld.zone`, `man systemctl`.
- *Rocky Linux Admin Guide*, capitoli su systemd e firewall.

## Cronologia

- 2026-12-28: §3, il rifiuto visto da macOS.
- 2026-12-18: rinumerato da capitolo 18 a capitolo 25 (file `18-…md` → `25-…md`) con la riorganizzazione della Parte I per il lab di reti: dopo il 16 vengono i capitoli base della pila, poi i servizi EX200, poi gli altri.
- 2026-12-10: capitolo creato durante lo Step 5: `enable` contro `start`, zone, servizi, runtime e permanente, rifiuto con ICMP visto da `curl -v`, `--add-service` contro `--add-forward-port`.
