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
> - In AdminLinux (lezione 13) hai creato un profilo spento; qui lo attivi, su una scheda che puoi permetterti di rompere.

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
> - **Dispositivo** (*device*): la scheda, per NetworkManager. **Profilo** (*connection*): un insieme di impostazioni che si può attivare su un dispositivo. Un dispositivo può avere più profili, uno solo attivo.
> - **Keyfile**: il formato dei profili su Rocky 9, file di testo in stile INI. I vecchi file `ifcfg` sono superati.
>
> **Perché conta.** Una modifica fatta con `ip` sulla macchina vera funziona fino al primo riavvio o alla prima riattivazione del profilo, poi sparisce: è il guasto più beffardo dell'EX200.

**Compito.** Per ogni riga scrivi **prima** cosa ti aspetti, poi lanciala.

```sh
nmcli general status
nmcli device status
nmcli connection show
nmcli -f GENERAL,IP4 device show eth0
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

**Compito.** Su ogni macchina, nel profilo `lab-statico` (e attivi adesso):

- un secondo indirizzo `192.168.57.1N/24` (`120` su `reti`, `121` su `reti-b`);
- una rotta per `10.99.0.0/16` attraverso l'altra macchina (`192.168.57.x`).

**Verifica.** `sudo ../../../verifica.sh 09 1 3`, su tutte e due.

<details><summary>Indizio 1</summary>

Le impostazioni che contengono un elenco si possono riscrivere tutte o allungare di un elemento: in `man nmcli`, cosa fanno `+` e `-` davanti al nome di un'impostazione? Come si scrive una rotta in `ipv4.routes`?

</details>

**Dopo.** Cosa succede alla rotta se fai `sudo ip route del 10.99.0.0/16` e poi riattivi il profilo? Perché?

---

## Problema 4 — `risposte.txt`: dove stanno le cose

**Compito.** Aggiungi a `risposte.txt`:

| Chiave | Domanda |
|---|---|
| `cartella_dei_profili` | La cartella in cui NetworkManager di Rocky 9 salva i profili creati con `nmcli` |
| `formato_dei_profili` | Il nome del formato di quei file |
| `comando_che_rilegge_i_file` | Il comando `nmcli` che fa rileggere i file dei profili dopo averli cambiati con un editor |

**Verifica.** `sudo ../../../verifica.sh 09 1 4`

---

## Diario

Domande numerate, risposte e correzioni di questa lezione.


---

↑ [Modulo 09](README.md) · → [Lezione 2](l2-provaDiTappa.md)
