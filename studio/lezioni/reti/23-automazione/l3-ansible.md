---
tags:
  - lezione
  - reti
aliases:
  - Reti 23.3 — Ansible
---
# Reti 23.3 — Ansible

Nei moduli 08 e 09 hai configurato a mano due macchine, una alla volta, comando dopo comando. Con dieci macchine diventa lento, con cento è impossibile farlo uguale ovunque. Qui descrivi una volta sola, in un progetto Ansible, una parte della rete delle due VM; il progetto la porta nello stato voluto, la seconda volta non cambia niente, e rimette a posto quello che qualcuno ha cambiato a mano. Poi ripari il progetto di un collega.

```sh
cd ~/formazione_sou/studio/lab/reti
sudo ./prepara.sh 23 3 && cd palestra/m23/l3
cat dati/variante.txt
```

> [!info] Le ipotesi di tutta la lezione
> - Hai fatto i moduli 08 (SSH con le chiavi, zone di firewalld), 09 (NetworkManager, `nmcli`, profili salvati in file) e 10 (VLAN), e la lezione 2 di questo modulo (stato voluto, idempotenza).
> - **Le macchine**: `reti` (`192.168.56.10`) e `reti-b` (`192.168.56.11`), accese tutte e due. Ansible gira su `reti` e comanda tutte e due, compresa `reti` stessa.
> - **La scheda della rete `192.168.57.0/24`** di ogni macchina ha ancora il profilo del modulo 09 (`lab-statico`, con gli indirizzi `.20` e `.21`). In questa lezione non lo tocchi: le VLAN viaggiano sopra quella scheda, senza cambiarla.
> - **Ansible**: i pacchetti `ansible-core` e `ansible-collection-ansible-posix` (quest'ultimo ha, fra gli altri, il modulo per firewalld), installati dal provisioning su `reti`. Su `reti-b` basta Python, che c'è già. La documentazione è sulla VM: `ansible-doc NOME_DEL_MODULO`, `ansible-doc -l` per l'elenco. La guida introduttiva ufficiale: <https://docs.ansible.com/ansible/latest/getting_started/>.
> - **L'utente**: Ansible entra nelle macchine con ssh come `vagrant`, l'utente del lab, che può usare `sudo` senza parola d'ordine.
> - `prepara.sh` rifà da capo `dati/`: se lo rilanci, le riparazioni del problema 2 spariscono.

> [!example] Prima di cominciare: l'accesso con la chiave
> Ansible entra con ssh anche in `reti` stessa, quindi la chiave di `vagrant` su `reti` deve aprire tutte e due le macchine, senza parola d'ordine. Lo hai già fatto nel modulo 08 per l'utente `ospite`; qui serve per `vagrant`. Su `reti`:
>
> ```sh
> ls ~/.ssh/id_ed25519.pub || ssh-keygen -t ed25519 -N '' -f ~/.ssh/id_ed25519
> cat ~/.ssh/id_ed25519.pub >> ~/.ssh/authorized_keys     # per entrare in reti stessa
> cat ~/.ssh/id_ed25519.pub                               # copia la riga che stampa
> ```
>
> Dal Mac, `vagrant ssh reti-b`, e lì aggiungi la riga copiata in coda a `~/.ssh/authorized_keys`. Poi, di nuovo su `reti`, entra una volta in ognuna, per accettare l'impronta della macchina:
>
> ```sh
> ssh vagrant@192.168.56.10 true && ssh vagrant@192.168.56.11 'sudo -n true' && echo pronto
> ```

## La mappa

| # | Problema | Tipo | Stato |
|---|---|---|---|
| 0 | Previsioni — moduli, giri, «changed» | Previsioni | — |
| 1 | `p1.yml` — la VLAN 70 come codice | Costruisci | — |
| 2 | `risposte.txt` e `dati/progetto` — il progetto del collega | Guasto | — |

---

## Problema 0 — Previsioni

**Situazione.** In `dati/` ci sono un inventario e un playbook di prova: guardali prima di lanciare.

> [!info] Il contesto
> **Lo scenario.** Ansible è uno degli strumenti più usati per configurare server e dispositivi di rete. Non installa niente sulle macchine comandate: entra con ssh, copia un piccolo programma Python, lo esegue e lo cancella.
> - **Ansible** (nome preso dalla fantascienza, dove l'*ansible* è un apparecchio per comunicare all'istante a qualunque distanza).
> - **Inventario** (*inventory*): l'elenco delle macchine, divise in **gruppi**, con le loro variabili.
> - **Modulo**: un'unità di lavoro (scrivere un file, aggiungere una riga, cambiare una zona di firewalld). Ogni modulo confronta lo stato vero con quello che chiedi e cambia solo se serve; poi dice se ha cambiato qualcosa (*changed*) o no (*ok*).
> - **Playbook** («copione», dal football americano): un file YAML con uno o più **play**; ogni play dice a quali macchine (o gruppi) si applica e quali **task** (compiti, cioè moduli con i loro argomenti) eseguire, in ordine.
> - **YAML** (*YAML Ain't Markup Language*, «YAML non è un linguaggio di marcatura»): il formato dei playbook e delle variabili. La struttura la dà l'indentazione, fatta di spazi (mai tabulazioni).
> - **Riepilogo** (*PLAY RECAP*): alla fine di ogni giro, per ogni macchina, quanti task sono andati `ok`, quanti hanno cambiato qualcosa (`changed`), quante macchine erano irraggiungibili (`unreachable`), quanti task sono falliti (`failed`).
>
> **Perché conta.** Il riepilogo è il primo controllo di un progetto Ansible: un secondo giro con `changed=0` dice che il progetto descrive uno stato, invece di ripetere comandi.

**Compito.** Per ogni riga scrivi **prima** cosa ti aspetti, poi lanciala.

```sh
ansible --version                                    # quale file di configurazione usa? quale Python?
ansible -i dati/prova.ini all -m ansible.builtin.ping
                                                     # manda un ping ICMP? cosa risponde ogni macchina?
ansible -i dati/prova.ini reti-b -m ansible.builtin.setup -a 'filter=ansible_default_ipv4'
                                                     # cosa sa Ansible della rete di reti-b?
ansible -i dati/prova.ini all -m ansible.builtin.command -a 'ip -br addr'
ansible-playbook -i dati/prova.ini dati/prova.yml    # il primo giro: ok e changed, per macchina?
ansible-playbook -i dati/prova.ini dati/prova.yml    # e il secondo?
ansible -i dati/prova.ini reti-b -m ansible.builtin.command -a 'cat /tmp/prova-ansible.txt'
```

**Verifica.** A mano, con Claude.

**Dopo.** Cos'è il «ping» di Ansible, se non è ICMP? Perché il secondo giro dice `changed=0`? Il modulo `command` dice sempre `changed`, anche quando il comando legge e basta: perché, e cosa vuol dire per l'idempotenza di un playbook fatto solo di comandi?

---

## Problema 1 — `p1.yml`: la VLAN 70 come codice

**Situazione.** Fra le due macchine serve una rete nuova, separata, per il traffico di gestione: la VLAN 70, sopra la scheda della rete `192.168.57.0/24`. Deve essere descritta una volta sola, per tutte e due le macchine, in un progetto che chiunque possa rilanciare.

> [!info] Il contesto
> **Lo scenario.** Con Ansible la configurazione di rete diventa un file in un repository: si rivede, si confronta, si rilancia uguale su macchine nuove (*Infrastructure as Code*, come gli script dei moduli 01-07).
> - **Variabili per macchina e per gruppo**: lo stesso compito su due macchine, con valori diversi (l'indirizzo). Ansible le cerca nell'inventario e nelle cartelle `host_vars/` e `group_vars/`, accanto all'inventario o al playbook.
> - **Modello** (*template*): un file con dei segnaposto, che il modulo `template` riempie con le variabili di ogni macchina (il linguaggio dei segnaposto è Jinja2, `{{ variabile }}`).
> - **Gestore** (*handler*): un task che parte solo se un altro task gli ha notificato di aver cambiato qualcosa, una volta sola, alla fine del play. Si usa per ricaricare un servizio solo quando la sua configurazione è cambiata.
> - **Deriva** (*drift*): la differenza fra lo stato descritto nel progetto e quello vero, che nasce quando qualcuno cambia qualcosa a mano. Rilanciare il progetto deve farla sparire.
>
> **Perché conta.** Un progetto che non corregge la deriva, o che la corregge nel file ma non la applica, lascia la rete diversa da quella che il repository racconta: il peggior tipo di documentazione, quella sbagliata.

**Compito.** Nella cartella della lezione scrivi `inventario.ini` (le due macchine, con i nomi `reti` e `reti-b`) e `p1.yml`; il resto (variabili, modelli) dove vuoi, dentro la stessa cartella. Lanciato con `ansible-playbook -i inventario.ini p1.yml`, il progetto fa in modo che su tutte e due le macchine:

- ci sia un profilo di NetworkManager di nome `lab-vlan70`: la VLAN 70 sopra la scheda della rete `192.168.57.0/24`, con l'indirizzo statico `192.168.70.20/24` su `reti` e `192.168.70.21/24` su `reti-b`, senza gateway, che si attiva da solo all'avvio;
- il profilo sia attivo, con l'indirizzo applicato;
- l'interfaccia della VLAN stia nella zona `internal` di firewalld, adesso e in modo permanente;
- i nomi `reti-v70` e `reti-b-v70` si risolvano negli indirizzi della VLAN.

Il secondo giro non deve cambiare niente, e un giro dopo un cambio fatto a mano deve rimettere lo stato descritto e applicarlo subito, senza riavvii.

Il correttore gira su `reti`. Toglie da tutte e due le macchine il profilo `lab-vlan70` e le righe di `/etc/hosts` con i due nomi, poi lancia il progetto tre volte, come `vagrant`: dopo il primo giro controlla profilo, indirizzi, zona e nomi su tutte e due, e il ping fra le due sulla VLAN; dopo il secondo controlla che il riepilogo dica `changed=0` per tutte e due; prima del terzo cambia a mano l'indirizzo di `reti-b` nel profilo (e riattiva il profilo), e dopo controlla che indirizzo del profilo e indirizzo applicato siano di nuovo `192.168.70.21/24`.

**Verifica.** `sudo ../../../verifica.sh 23 3 1`, su `reti`.

<details><summary>Indizio 1</summary>

Comincia da un play che fa una cosa sola su tutte e due le macchine, per esempio i nomi in `/etc/hosts`, e lancialo due volte. Poi aggiungi un pezzo alla volta. Come sa ogni macchina qual è la sua scheda della rete `192.168.57.0/24`, se il nome può essere diverso da una macchina all'altra?

</details>

<details><summary>Indizio 2</summary>

Il profilo di NetworkManager è un file (modulo 09: dove, con quali permessi, e cosa fa NetworkManager quando il file cambia?). Chi deve accorgersi che il file è cambiato, e cosa deve fare in quel caso, e solo in quel caso?

</details>

<details><summary>Indizio 3</summary>

Il secondo giro dice `changed` per un task che non cambia niente? Quale modulo usa, e come fa quel modulo a sapere se ha cambiato qualcosa? Cerca `changed_when` in `ansible-doc -t keyword -l` e nella documentazione dei task.

</details>

**Dopo.** Cosa succederebbe con il tuo progetto se un giorno la VLAN 70 dovesse diventare la 71: quanti file cambi, e cosa resta sulla macchina della VLAN vecchia? Cosa fa `ansible-playbook --check --diff`, e perché è la prima cosa da lanciare su un progetto che non conosci? Che differenza c'è fra rilanciare il progetto ogni ora e avere un controller che guarda lo stato in continuazione, come quelli di Kubernetes?

---

## Problema 2 — Il progetto del collega

**Situazione.** Un collega ha scritto un progetto che crea la VLAN 80 fra le due macchine e, su `reti-b`, una rete dei servizi, `10.80.0.0/16` (un'interfaccia finta, di tipo *dummy*), che `reti` deve raggiungere passando dalla VLAN. Il progetto è in `dati/progetto`. Lo lanci da lì con `ansible-playbook sito.yml`, e da `reti` `10.80.0.1` non risponde.

> [!info] Il contesto
> **Lo scenario.** Si eredita spesso un progetto Ansible scritto da altri, e il guasto si nasconde nella parte che non si guarda: come sono fatti i gruppi, da dove arriva una variabile, quando parte un gestore, quale condizione decide se un pezzo si applica.
> - **Interfaccia dummy** (in inglese «fantoccio»): un'interfaccia senza cavo, che esiste solo nel kernel; si usa per dare a una macchina indirizzi che non stanno su nessuna scheda vera.
> - **Il guasto è uno solo**, ed è di uno di questi quattro tipi: una **variabile** che non arriva dove dovrebbe, un **gruppo** che non contiene chi dovrebbe, un **gestore** che non fa quello che dovrebbe, una **condizione** che non vale quando dovrebbe.
>
> **Perché conta.** In un progetto con cento macchine, un errore così non dà sempre un errore: a volte toglie una macchina da un gruppo, o un pezzo da una configurazione, e il riepilogo dice che è andato tutto bene.

**Compito.** Trova il guasto e scrivilo in `risposte.txt`, poi riparalo sul posto, in `dati/progetto`:

```text
guasto: ...
file: ...
```

- `guasto`: il tipo, una parola fra `variabile`, `gruppo`, `gestore` e `condizione`;
- `file`: il file da correggere, con il percorso dentro `dati/progetto` (per esempio `templates/vlan80.nmconnection.j2`).

Il correttore gira su `reti`: legge le risposte, toglie da tutte e due le macchine i profili `lab-vlan80` e `lab-servizi` e le righe di `/etc/hosts` con i nomi della VLAN 80, poi lancia il progetto riparato due volte, come `vagrant`, da `dati/progetto`. Dopo il primo giro controlla l'indirizzo di `reti-b` sulla VLAN 80, il ping da `reti` a `10.80.0.1` e la strada che segue; dopo il secondo, che il riepilogo dica `changed=0` per tutte e due.

**Verifica.** `sudo ../../../verifica.sh 23 3 2`, su `reti`.

<details><summary>Indizio 1</summary>

Prima il sintomo, dalla parte di `reti`: per andare a `10.80.0.1`, quale strada sceglie (`ip route get`), e chi risponde all'altro capo della VLAN 80? Poi la stessa domanda dalla parte di `reti-b`: c'è l'interfaccia dei servizi? Ha l'indirizzo giusto sulla VLAN?

</details>

<details><summary>Indizio 2</summary>

Rileggi l'uscita del giro riga per riga, compresi gli avvisi: quali task sono partiti su quale macchina, e quali no? Poi chiedi ad Ansible cosa sa lui: `ansible-inventory --graph` per i gruppi, `ansible-inventory --host NOME` per le variabili di una macchina.

</details>

**Dopo.** Il riepilogo del giro guasto diceva `failed=0`? Se no, perché il guasto si vedeva subito; se sì, quale controllo avrebbe dovuto avere il progetto per accorgersene da solo (cerca il modulo `ansible.builtin.assert`)? Perché il correttore toglie i profili prima di rilanciare: cosa sarebbe successo al gestore, rilanciando il progetto riparato su macchine dove il file era già stato scritto dal giro guasto?

---

## Diario

Domande numerate, risposte e correzioni di questa lezione.


---

← [Lezione 2](l2-unApiRest.md) · ↑ [Modulo 23](README.md)
