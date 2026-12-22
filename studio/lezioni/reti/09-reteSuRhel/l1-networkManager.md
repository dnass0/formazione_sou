---
tags:
  - lezione
  - reti
aliases:
  - Reti 09.1 — NetworkManager
---
# Reti 09.1 — NetworkManager

Nei moduli 01-07 la rete l'hai costruita con `ip`: tutto sparisce al riavvio, ed è giusto così per dei namespace. Su una macchina vera la rete deve tornare uguale a ogni avvio: su Rocky e RHEL se ne occupa **NetworkManager**, e la si configura con `nmcli`. È un obiettivo centrale dell'EX200.

```sh
# su tutte e due le VM:
cd ~/formazione_sou/studio/lab/reti
sudo ./prepara.sh 09 1 && cd palestra/m09/l1
cat dati/variante.txt          # la scheda da configurare e il tuo numero
```

> [!info] Le ipotesi di tutta la lezione
> - Lavori su `reti` e su `reti-b`, sulla terza scheda (rete interna `192.168.57.0/24` di VirtualBox, senza DHCP). Il suo nome è in `dati/variante.txt`. **Non toccare** la scheda NAT (quella di `vagrant ssh`) né quella `192.168.56.x` del modulo 08.
> - Su `reti` il tuo numero è `.20`, su `reti-b` `.21`; in IPv6 `2001:db8:57::20` e `::21`.
> - Il gateway `192.168.57.1` non esiste: serve solo a esercitarsi, come all'esame.
> - Se rompi la configurazione della terza scheda, la VM resta raggiungibile con `vagrant ssh`: è la scheda giusta per sbagliare.

## La mappa

| # | Problema | Tipo | Stato |
|---|---|---|---|
| 0 | Previsioni — chi comanda la rete | Previsioni | — |
| 1 | Un profilo statico, IPv4 e IPv6 | Sistema | — |
| 2 | Un nome per ogni macchina | Sistema | — |
| 3 | Un indirizzo in più e una rotta che resta | Sistema | — |
| 4 | `risposte.txt` — dove stanno le cose | Risposte | — |

---

## Problema 0 — Previsioni

**Situazione.** Prima di cambiare, guardi come NetworkManager vede le schede.

> [!info] Il contesto
> **Lo scenario.** Su ogni server RHEL o Rocky la rete la tiene NetworkManager: è lui che all'avvio accende le schede e dà gli indirizzi. All'EX200 si chiede di configurare indirizzi IPv4 e IPv6 statici e il nome della macchina, in modo che sopravvivano al riavvio.
> - **NetworkManager** («gestore della rete»): il servizio che configura le schede secondo i profili salvati. **`nmcli`** (*NetworkManager command-line interface*): il comando per parlargli dal terminale. Pagine `nmcli(1)`, `nmcli-examples(7)`, `nm-settings(5)`.
> - **Dispositivo** (*device*): la scheda, per NetworkManager. **Profilo** (*connection*, «connessione»): un insieme di impostazioni che si può attivare su un dispositivo. Un dispositivo può avere più profili, uno solo attivo.
> - **Keyfile** («file di chiavi»): il formato dei profili su Rocky 9, file di testo a sezioni con righe `chiave=valore`. I vecchi file `ifcfg` di RHEL 7 e 8 sono superati.
>
> **Perché conta.** Una modifica fatta con `ip` sulla macchina vera funziona fino al primo riavvio o alla prima riattivazione del profilo, poi sparisce: è il guasto più beffardo dell'EX200.

**Compito.** Per ogni riga scrivi **prima** cosa ti aspetti, poi lanciala.

```sh
nmcli general status
nmcli device status
nmcli connection show
nmcli -f GENERAL,IP4 device show SCHEDA_NAT     # la scheda con l'indirizzo 10.0.2.x, nella riga prima
ls -l /etc/NetworkManager/system-connections/
ip -br addr
sudo ip addr add 192.168.57.99/24 dev SCHEDA     # la scheda della variante
ip -br addr show SCHEDA
nmcli device status
```

**Verifica.** A mano, con Claude. Alla fine togli l'indirizzo che hai aggiunto con `ip`.

**Dopo.** Lo stato della scheda della variante cambia dopo `ip addr add`? NetworkManager «vede» l'indirizzo? Chi ha creato i profili che ci sono già, e dove li ha salvati?

---

## Problema 1 — Un profilo statico, IPv4 e IPv6

**Situazione.** La rete interna non ha DHCP. Su ognuna delle due macchine serve un profilo statico che torni a ogni avvio.

> [!info] Il contesto
> **Lo scenario.** I server hanno indirizzi statici: un servizio deve stare sempre allo stesso indirizzo, e una rete di server spesso non ha DHCP. Ogni macchina va configurata in modo che si rialzi da sola, uguale, dopo un riavvio.
> - **Metodo** (`ipv4.method`, `ipv6.method`): come il profilo ottiene gli indirizzi: `auto` (da DHCP o dagli annunci), `manual` (scritti da te), `disabled` e altri.
> - **Attivazione automatica** (*autoconnect*): il profilo si accende da solo quando il dispositivo è disponibile, anche all'avvio.
> - **Attivare** un profilo (*up*): applicarlo adesso al dispositivo. Cambiare un profilo non basta a cambiare la scheda.
>
> **Perché conta.** Un profilo giusto ma non attivato lascia la scheda com'era fino al prossimo riavvio, e il guasto compare la notte del riavvio, non quando hai sbagliato.

**Compito.** Su ogni macchina, il profilo `lab-statico` sulla scheda della variante:

| Impostazione | Valore |
|---|---|
| IPv4 | manuale, `192.168.57.N/24`, gateway `192.168.57.1`, DNS `192.168.57.1` |
| IPv6 | manuale, `2001:db8:57::N/64` |
| attivazione automatica | sì |
| stato | attivo |

`N` è il tuo numero. Il correttore controlla il profilo, il suo file, che sia attivo, e che l'altra macchina risponda in IPv4 e in IPv6 (quindi alla fine va fatto su tutte e due).

**Verifica.** `sudo ../../../verifica.sh 09 1 1`, su tutte e due. Poi riavvia e rilancia.

<details><summary>Indizio 1</summary>

`man nmcli-examples` ha esempi completi. Le impostazioni si chiamano `ipv4.qualcosa` e `ipv6.qualcosa`: l'elenco è in `man nm-settings`. Quale impostazione va cambiata per prima, perché le altre abbiano senso?

</details>

<details><summary>Indizio 2</summary>

Hai cambiato il profilo ma `ip addr` mostra ancora i valori vecchi? Un profilo modificato si applica solo quando viene riattivato: con quale verbo di `nmcli connection`?

</details>

**Dopo.** Leggi il file del profilo: come sono scritte le impostazioni? Cosa succede se lo cambi con un editor e non dici niente a NetworkManager?

---

## Problema 2 — Un nome per ogni macchina

**Situazione.** Le due macchine devono avere un nome definitivo e chiamarsi a vicenda per nome sulla rete interna, senza un DNS.

> [!info] Il contesto
> **Lo scenario.** Molti servizi (posta, Kerberos, certificati, il monitoraggio) usano il nome della macchina: un nome sbagliato o che cambia al riavvio li rompe. In una rete piccola senza DNS, i nomi delle altre macchine si scrivono in `/etc/hosts`.
> - **Nome host statico**: il nome scritto in `/etc/hostname`, usato a ogni avvio. **`hostnamectl`** (*hostname control*): il comando di systemd che lo legge e lo cambia.
> - **Nome canonico** e **alias**: in una riga di `/etc/hosts` il primo nome dopo l'indirizzo è quello «ufficiale», gli altri sono soprannomi. Pagina `hosts(5)`.
> - **FQDN** (*Fully Qualified Domain Name*, «nome di dominio completo»): il nome con il dominio, come `reti.lab.interno`.
>
> **Perché conta.** Il nome cambiato solo per la sessione (con `hostname`) sparisce al riavvio; una riga di `hosts` con i nomi nell'ordine sbagliato fa rispondere il nome corto dove serviva quello lungo.

**Compito.** Su ogni macchina:

- il nome host statico è `NOME.lab.interno` (`reti.lab.interno` o `reti-b.lab.interno`);
- il nome lungo e quello corto dell'**altra** macchina si risolvono nel suo indirizzo `192.168.57.x`, e il nome canonico è quello lungo.

**Verifica.** `sudo ../../../verifica.sh 09 1 2`, su tutte e due.

<details><summary>Indizio 1</summary>

`hostnamectl --help`. Per i nomi: il modulo 07 ti ha mostrato chi risponde per primo; in `man 5 hosts`, quale campo di una riga è il nome canonico?

</details>

**Dopo.** Il nome corto `reti-b` si risolveva già prima, in qualche modo? Perché il prompt non è cambiato subito?

---

## Problema 3 — Un indirizzo in più e una rotta che resta

**Situazione.** Su ogni macchina il profilo `lab-statico` deve avere un secondo indirizzo IPv4 e una rotta statica verso una rete di laboratorio che sta «dietro» l'altra macchina.

> [!info] Il contesto
> **Lo scenario.** Un server con due servizi su due indirizzi, o una rete di laboratorio raggiungibile solo attraverso un'altra macchina: indirizzi in più e rotte statiche vanno scritti nel profilo, non con `ip`, perché tornino al riavvio.
> - **Impostazione a elenco**: alcune impostazioni dei profili (indirizzi, rotte, DNS) contengono più valori; si possono riscrivere tutte insieme oppure allungare o accorciare di un elemento.
> - **Rotta statica del profilo** (`ipv4.routes`): una rete di destinazione e il suo next hop (modulo 03), che NetworkManager aggiunge ogni volta che attiva il profilo.
>
> **Perché conta.** Una rotta aggiunta con `ip route` funziona fino alla prossima riattivazione del profilo: un collega riavvia la scheda per un altro motivo, e la rete dietro sparisce.

**Compito.** Su ogni macchina, nel profilo `lab-statico` (e attivi adesso):

- un secondo indirizzo `192.168.57.1N/24` (`120` su `reti`, `121` su `reti-b`);
- una rotta per `10.99.0.0/16` attraverso l'altra macchina (`192.168.57.x`).

**Verifica.** `sudo ../../../verifica.sh 09 1 3`, su tutte e due.

<details><summary>Indizio 1</summary>

Le impostazioni che contengono un elenco si possono riscrivere tutte o allungare di un elemento: in `man nmcli`, cosa fanno `+` e `-` davanti al nome di un'impostazione? Come si scrive una rotta in `ipv4.routes` (`man 5 nm-settings-nmcli`, cerca `ipv4.routes`)?

</details>

**Dopo.** Cosa succede alla rotta se fai `sudo ip route del 10.99.0.0/16` e poi riattivi il profilo? Perché?

---

## Problema 4 — `risposte.txt`: dove stanno le cose

**Situazione.** Tre domande da risolvere guardando la VM e la documentazione locale (`man nmcli`, `man nm-settings`, `ls /etc/NetworkManager`).

> [!info] Il contesto
> **Lo scenario.** All'esame, e la notte di un guasto, non c'è internet: bisogna sapere dove NetworkManager tiene i profili e come fargli rileggere un file cambiato a mano.
>
> **Perché conta.** Un file di profilo cambiato con un editor non vale finché NetworkManager non lo rilegge; e poi va riattivato.

**Compito.** Aggiungi a `risposte.txt`:

| Chiave | Domanda |
|---|---|
| `file_di_lab_statico` | Il percorso completo del file in cui NetworkManager ha salvato il profilo `lab-statico` |
| `permessi_del_file` | I permessi di quel file, in ottale |
| `comando_che_rilegge_i_file` | Il comando `nmcli` che fa rileggere i file dei profili dopo averli cambiati con un editor |

**Verifica.** `sudo ../../../verifica.sh 09 1 4`

<details><summary>Indizio 1</summary>

Dopo il problema 1 il profilo `lab-statico` è stato scritto da qualche parte: nelle Previsioni hai già guardato la cartella giusta. Come leggi i permessi in ottale di un file (`man stat`)? Per il comando: in `man nmcli`, fra i verbi di `connection`, quale parla di ricaricare i file dal disco?

</details>

**Dopo.** Perché quei permessi, e non quelli di un file qualunque? Cosa c'è nel file che non deve leggere chiunque (pensa a un profilo Wi-Fi o VPN)? Se cambi `lab-statico` con un editor e lo fai rileggere, la scheda cambia subito? Cosa manca?

---

## Diario

Domande numerate, risposte e correzioni di questa lezione.


---

↑ [Modulo 09](README.md) · → [Lezione 2](l2-provaDiTappa.md)
