---
tags:
  - lezione
  - adminlinux
aliases:
  - AdminLinux 13 — Rete
---
# AdminLinux 13 — Rete

Una macchina in rete ha un nome, uno o più indirizzi, una strada predefinita verso il resto del mondo e un modo per tradurre i nomi in indirizzi. Su Rocky 9 la configurazione la tiene NetworkManager e la si cambia con `nmcli`. Guida: capitolo 13.

**Attenzione:** entri nella VM via ssh attraverso la sua interfaccia di rete. Non modificare né disattivare la connessione attiva: il problema 3 crea un profilo **nuovo** e spento apposta.

```sh
./prepara.sh 13 && cd palestra/l13
```

## La mappa

| # | Problema | Tipo | Stato |
|---|---|---|---|
| 0 | Previsioni — com'è collegata la VM | Previsioni | — |
| 1 | `p1.sh` — fare i conti con le sottoreti | Riga | — |
| 2 | Un nome per la macchina e per il backup | Sistema | — |
| 3 | Un profilo statico, pronto ma spento | Sistema | — |
| 4 | `risposte.txt` — chi ascolta e chi risponde | Risposte | — |

---

## Problema 0 — Previsioni

**Situazione.** Prima di cambiare la rete si guarda com'è: interfacce, indirizzi, strade, DNS.

> [!info] Il contesto
> **Lo scenario.** «Il server non si raggiunge»: si controlla in ordine l'interfaccia, l'indirizzo, la strada, il nome.
> - **Interfaccia**: il punto di contatto fra la macchina e una rete, fisico o virtuale. `lo` (*loopback*, «anello di ritorno») è quella che parla con la macchina stessa.
> - **Gateway** (inglese, «cancello»): il router a cui si mandano i pacchetti diretti fuori dalla propria rete. La strada `default` porta lì.
> - **DNS** (*Domain Name System*): il sistema che traduce i nomi in indirizzi. `/etc/resolv.conf` dice a quale server chiedere.
> - **`ss`** (*socket statistics*): mostra le connessioni e le porte in ascolto. Prende il posto di `netstat`.
>
> **Perché conta.** Un nome che non si risolve sembra un servizio spento: si perde tempo sul servizio quando il guasto è nel DNS.

**Compito.** Per ogni riga scrivi **prima** cosa ti aspetti, poi lanciala.

```sh
ip -br addr
ip route
cat /etc/resolv.conf
grep '^hosts' /etc/nsswitch.conf
getent hosts localhost
hostname; hostnamectl
sudo ss -tulpn
nmcli con show
nmcli dev status
ping -c 2 127.0.0.1
dig +short rockylinux.org
```

**Verifica.** A mano, con Claude.

**Dopo.** Che indirizzo ha la VM, e da dove lo ha preso? Perché dal Mac entri con `127.0.0.1` e una porta, invece che con l'indirizzo della VM?

---

## Problema 1 — `p1.sh`

**Situazione.** Ti danno un indirizzo con il suo prefisso e ti chiedono a quale rete appartiene e qual è il suo indirizzo di broadcast.

> [!info] Il contesto
> **Lo scenario.** Configurare un indirizzo statico, scrivere una regola del firewall o capire perché due macchine non si vedono richiede di sapere dove inizia e dove finisce una rete.
> - **Prefisso** (`/20`): quanti bit, da sinistra, indicano la rete. Gli altri indicano la macchina.
> - **Broadcast** (inglese, «trasmissione a tutti», come una radio): l'ultimo indirizzo della rete, che raggiunge tutte le macchine.
> - **`ipcalc`** (*IP calculator*): fa questi conti al posto tuo.
>
> **Perché conta.** Un prefisso sbagliato di un bit mette una macchina in una rete diversa da quella dei vicini, e non li vede più.

**Compito.** `p1.sh`, una sola riga, stampa la rete e il broadcast di `172.16.66.203/20` nella forma di `ipcalc`:

```text
NETWORK=...
BROADCAST=...
```

L'ordine delle due righe non conta. Deve usare `ipcalc`. Prima di lanciarlo, fai il conto a mano sul terzo numero.

**Verifica.** `../../verifica.sh 13 1`

> [!question]- Indizio 1
> `ipcalc --help`: quali opzioni chiedono solo la rete e solo il broadcast?

**Dopo.** Quanti indirizzi utilizzabili ha una `/20`? Fai il conto a mano, poi chiedilo a `ipcalc`.

---

## Problema 2 — Un nome per la macchina e per il backup

**Situazione.** La VM deve chiamarsi in modo definitivo, e un server di backup che non è nel DNS deve essere raggiungibile per nome.

> [!info] Il contesto
> **Lo scenario.** In laboratorio o in reti piccole senza DNS interno, i nomi si scrivono a mano in `/etc/hosts`.
> - **Nome host** (*hostname*): il nome della macchina. Quello **statico** sta in `/etc/hostname` e sopravvive al riavvio.
> - **`/etc/hosts`**: righe `indirizzo nome alias...`. Viene consultato prima del DNS se `nsswitch.conf` dice `files` prima di `dns`.
> - **FQDN** (*Fully Qualified Domain Name*): il nome completo, con il dominio, come `lab-rocky.academy.lan`.
>
> **Perché conta.** Cambiare il nome solo con `hostname` lo perde al riavvio; sbagliare l'ordine in `/etc/hosts` fa rispondere l'alias con il nome sbagliato.

**Compito.** Con `sudo`:

- il nome host statico è `lab-rocky.academy.lan`;
- `server-backup` e il suo nome breve `backup` si risolvono in `10.0.2.50`.

**Verifica.** `../../verifica.sh 13 2`

> [!question]- Indizio 1
> `hostnamectl --help`: quale comando imposta il nome? E dove lo scrive?

> [!question]- Indizio 2
> In `/etc/hosts`, quale campo è il nome canonico e quali sono gli alias? `man 5 hosts`.

**Dopo.** Il prompt della shell è cambiato subito? Perché `ping backup` funziona e `dig backup` no?

---

## Problema 3 — Un profilo statico, pronto ma spento

**Situazione.** Domani la VM andrà in una rete senza DHCP. Il profilo con l'indirizzo statico va preparato oggi, ma attivarlo adesso ti chiuderebbe fuori.

> [!info] Il contesto
> **Lo scenario.** Si prepara la configurazione nuova accanto a quella vecchia, la si controlla e la si attiva solo al momento giusto.
> - **DHCP** (*Dynamic Host Configuration Protocol*): un server assegna indirizzo, gateway e DNS a chi li chiede. **Statico**: li scrivi tu.
> - **Profilo** (*connection*) di NetworkManager: un insieme di impostazioni per un'interfaccia. Un'interfaccia può avere più profili, uno solo attivo.
> - **`nmcli`** (*NetworkManager Command Line Interface*): il comando che li crea e li modifica. La guida usa i file `ifcfg`, che su Rocky 9 non sono più il formato predefinito.
>
> **Perché conta.** Un profilo statico attivato per sbaglio su una macchina remota ti lascia senza accesso, e serve qualcuno davanti allo schermo.

**Compito.** Con `sudo`, crea il profilo `lab-statica`:

| Impostazione | Valore |
|---|---|
| interfaccia | la stessa della connessione attiva |
| IPv4 | manuale, `192.168.50.10/24` |
| gateway | `192.168.50.1` |
| DNS | `192.168.50.1` |
| attivazione automatica | no |

Non attivarlo.

**Verifica.** `../../verifica.sh 13 3`

> [!question]- Indizio 1
> `nmcli con add --help` e `man nmcli-examples`: quali proprietà indicano tipo, interfaccia e nome del profilo? Le altre si scrivono come `ipv4.qualcosa`.

> [!question]- Indizio 2
> Se il profilo esiste ma ha un valore sbagliato, non serve rifarlo: quale verbo di `nmcli con` lo modifica?

**Dopo.** Dove ha scritto il profilo NetworkManager sul disco? Leggi il file. Con quale comando lo attiveresti domani, e perché da ssh non va fatto?

---

## Problema 4 — `risposte.txt`

**Situazione.** Tre domande da risolvere guardando la macchina.

> [!info] Il contesto
> **Lo scenario.** Davanti a una porta aperta la prima domanda è sempre: quale programma la tiene aperta?
> - **Porta**: un numero da 0 a 65535 che, con l'indirizzo, indica un servizio. **In ascolto** (*listening*): pronta a ricevere connessioni.
> - **TCP / UDP**: due modi di trasportare i dati. TCP stabilisce una connessione e garantisce l'ordine; UDP manda pacchetti singoli.
>
> **Perché conta.** Una porta aperta che nessuno sa spiegare va chiusa, o capita.

**Compito.** Aggiungi a `risposte.txt` (nella cartella della lezione):

| Chiave | Domanda |
|---|---|
| `processo_porta_22` | Il nome del processo in ascolto sulla porta TCP 22 |
| `porta_udp_chronyd` | Il numero della porta UDP su cui ascolta `chronyd` |
| `primo_metodo_hosts` | La prima fonte che il sistema consulta per risolvere un nome di macchina, secondo `nsswitch.conf` |

**Verifica.** `../../verifica.sh 13 4`

> [!question]- Indizio 1
> Nelle previsioni `sudo ss -tulpn` ha stampato processi e porte. Cosa vuol dire ogni lettera delle opzioni?

**Dopo.** A cosa serve la porta di `chronyd`, e perché ascolta solo su `127.0.0.1`?

---

## Diario

Domande numerate, risposte e correzioni di questa lezione.

## Sintesi

Da scrivere a lezione finita, con le tue parole.

---

← [Lezione 12](12-cron.md) · ↑ [Il percorso](00-percorso.md) · → [Lezione 14](14-software.md)
