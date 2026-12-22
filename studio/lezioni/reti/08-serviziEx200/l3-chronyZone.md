---
tags:
  - lezione
  - reti
aliases:
  - Reti 08.3 — chrony e zone di firewalld
---
# Reti 08.3 — chrony e zone di firewalld

Due servizi che si notano solo quando mancano: l'ora giusta (senza, certificati, log e Kerberos impazziscono) e il firewall organizzato per **zone**. Qui `reti` prende l'ora da `reti-b`, poi metti la scheda del lab di `reti-b` in una zona tutta sua, senza rompere ciò che hai fatto nelle lezioni 1 e 2.

```sh
# su tutte e due le VM:
cd ~/formazione_sou/studio/lab/reti
sudo ./prepara.sh 08 3 && cd palestra/m08/l3
```

> [!info] Le ipotesi di tutta la lezione
> - Hai fatto le lezioni 1 e 2: SSH sulla 2222, NFS e autofs funzionano.
> - firewalld è già nel [Capitolo 25](../../../../docs/libro/25-firewalld.md): zone, servizi, configurazione attiva (*runtime*) e permanente.
> - `chronyd` è il servizio dell'ora di Rocky (pacchetto `chrony`); `chronyc` lo interroga. Pagine `chrony.conf(5)` e `chronyc(1)`.

## La mappa

| # | Problema | Tipo | Stato |
|---|---|---|---|
| 1 | L'ora presa dal vicino | Sistema | — |
| 2 | Una zona per la rete del lab | Sistema | — |
| 3 | `risposte.txt` — come ragiona firewalld | Risposte | — |

---

## Problema 1 — L'ora presa dal vicino

**Situazione.** Nella rete del lab non si esce su internet per l'ora: `reti-b` fa da server per tutti, anche se lui stesso non ha una fonte esterna, e `reti` prende l'ora solo da `reti-b`.

> [!info] Il contesto
> **Lo scenario.** In un data center i server prendono l'ora da due o tre server interni, che la prendono da fuori. All'EX200 si chiede di configurare un client verso un server dato.
> - **NTP** (*Network Time Protocol*, RFC 5905): il protocollo dell'ora, su UDP porta 123. chrony lo parla da client e da server.
> - **Strato** (*stratum*): la distanza dalla fonte vera. Un orologio atomico è strato 0, chi lo legge strato 1, e così via. Un server senza fonti può dichiararsi a uno strato locale scelto da te.
>
> **Perché conta.** Due macchine con cinque minuti di differenza rifiutano i ticket di Kerberos e i certificati appena emessi, e i log non si possono più mettere in fila.

**Compito.**

- Su `reti-b`: chrony serve l'ora alla rete `192.168.56.0/24`, anche senza fonti esterne (strato locale); ascolta sulla 123/UDP; firewalld permette NTP in modo permanente.
- Su `reti`: chrony usa come fonte **solo** `reti-b`, e `reti-b` risulta la fonte scelta.

**Verifica.** `sudo ../../../verifica.sh 08 3 1`, su tutte e due. La scelta della fonte può richiedere un minuto.

<details><summary>Indizio 1</summary>

`man chrony.conf`: quale direttiva permette a dei client di chiedere l'ora, e quale fa servire un orologio senza fonti? Sul client: quali righe del file di Rocky indicano le fonti, e cosa vuol dire `iburst`?

</details>

<details><summary>Indizio 2</summary>

`chronyc sources` mostra un simbolo davanti a ogni fonte: cosa vogliono dire `^*`, `^+`, `^?`? `man chronyc`, sezione `sources`.

</details>

**Dopo.** Cosa dice `chronyc tracking` su `reti`? Perché chrony corregge l'ora a poco a poco invece che di colpo, e quando invece salta?

---

## Problema 2 — Una zona per la rete del lab

**Situazione.** Su `reti-b` la scheda della rete del lab (`192.168.56.x`) è nella zona predefinita insieme a tutto il resto. Vuoi una zona sua, `laboratorio`, che lasci passare solo ciò che serve: SSH (22 e 2222), NFS e NTP.

> [!info] Il contesto
> **Lo scenario.** Un server con più schede (la rete degli utenti, quella dei backup, quella di gestione) ha bisogno di regole diverse per ognuna: le zone servono a questo.
> - **Zona** di firewalld: un insieme di regole legato a delle interfacce o a degli indirizzi sorgente. Un pacchetto viene giudicato dalla zona della sua sorgente, se c'è, altrimenti da quella dell'interfaccia da cui entra.
> - **Bersaglio** (*target*) della zona: cosa fare con ciò che non è permesso esplicitamente.
>
> **Perché conta.** Spostare una scheda in una zona nuova senza ricopiare i permessi chiude di colpo tutto ciò che passava: SSH compreso, se è da lì che sei entrato. Qui entri da `vagrant ssh`, che passa dalla scheda NAT: sei al sicuro.

**Compito.** Su `reti-b`:

- la zona permanente `laboratorio`, con i servizi `ssh`, `nfs`, `ntp` e la porta `2222/tcp`, e niente altro;
- la scheda della rete `192.168.56.0/24` sta nella zona `laboratorio`, adesso e dopo il riavvio;
- configurazione attiva e permanente coincidono.

Il correttore su `reti` controlla che SSH sulla 2222, `/mnt/condivisa` e l'ora da `reti-b` funzionino ancora.

**Verifica.** `sudo ../../../verifica.sh 08 3 2`, su tutte e due.

<details><summary>Indizio 1</summary>

`man firewall-cmd`: come si crea una zona nuova, e perché va fatto in modo permanente e poi ricaricato? Come si sposta un'interfaccia da una zona all'altra? NetworkManager ha anche lui un'opinione sulla zona di una scheda: cerca `connection.zone` in `man nm-settings`.

</details>

**Dopo.** In quale file ha scritto firewalld la zona nuova? Cosa succede a un pacchetto da `192.168.56.10` diretto alla porta 80 di `reti-b`? E se aggiungessi la sorgente `192.168.56.10` a un'altra zona?

---

## Problema 3 — `risposte.txt`: come ragiona firewalld

**Situazione.** Quattro domande da risolvere con la documentazione locale (`man firewalld.zones`, `man firewalld.zone`, `man firewall-cmd`) e guardando `reti-b`.

> [!info] Il contesto
> **Lo scenario.** Quando una regola «non funziona», di solito funziona benissimo, ma in un'altra zona: quella che firewalld ha scelto per quel pacchetto. Sapere come sceglie è metà della diagnosi.
> - **Zona predefinita**: quella che firewalld usa per le interfacce a cui non hai dato una zona.
> - **Configurazione di sistema e configurazione tua**: firewalld tiene le zone che arrivano con il pacchetto in una cartella, e quelle create o cambiate da te in un'altra, che ha la precedenza.
>
> **Perché conta.** Chi cambia a mano i file della cartella di sistema perde le modifiche al primo aggiornamento del pacchetto.

**Compito.** Aggiungi a `risposte.txt`:

| Chiave | Domanda |
|---|---|
| `vince_fra_sorgente_e_interfaccia` | Un pacchetto entra da un'interfaccia della zona A e ha una sorgente legata alla zona B: quale conta? Rispondi `sorgente` o `interfaccia` |
| `zona_predefinita` | Il nome della zona predefinita di Rocky appena installato |
| `bersaglio_che_rifiuta_con_icmp` | Il bersaglio di zona che rifiuta rispondendo con un messaggio d'errore, come lo scrive firewalld |
| `file_delle_zone_scritte_da_te` | La cartella dove firewalld salva le zone create o cambiate da te |

**Verifica.** `sudo ../../../verifica.sh 08 3 3`

<details><summary>Indizio 1</summary>

Per la precedenza: in `man firewalld.zones` cerca come firewalld sceglie la zona di un pacchetto. Per le cartelle: `man firewalld` elenca dove legge la configurazione; poi guarda cosa è cambiato sul disco di `reti-b` dopo il problema 2.

</details>

**Dopo.** Che differenza c'è fra i file in `/usr/lib/firewalld/zones/` e quelli della cartella della risposta 4? Cosa succede a una zona di sistema quando la cambi?

---

## Diario

Domande numerate, risposte e correzioni di questa lezione.


---

← [Lezione 2](l2-nfsAutofs.md) · ↑ [Modulo 08](README.md) · → [Modulo 09](../09-reteSuRhel/README.md)
