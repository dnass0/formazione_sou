---
tags:
  - lezione
  - reti
aliases:
  - Reti 02.1 — Lo switch
---
# Reti 02.1 — Lo switch

Nel modulo 01 ogni cavo collegava due macchine. Una rete vera ne collega molte, attraverso uno **switch**: qui lo costruisci con un ponte del kernel, leggi a mano un frame byte per byte e guardi cosa lo switch ha imparato da solo.

```sh
cd ~/formazione_sou/studio/lab/reti
sudo ./prepara.sh 02 1 && cd palestra/m02/l1
cat dati/variante.txt
```

> [!info] Le ipotesi di tutta la lezione
> - Sei nella VM «reti», con `sudo`. Hai fatto il modulo 01: sai creare namespace e cavi veth.
> - `prepara.sh` lascia accesa la rete del problema 3. Il problema 1 la cancella (il correttore ripulisce tutto): se l'hai persa, rilancia `prepara.sh` con lo stesso seme.

## La mappa

| # | Problema | Tipo | Stato |
|---|---|---|---|
| 0 | Previsioni — indirizzi che non sono IP | Previsioni | — |
| 1 | `p1.sh` — tre macchine e uno switch | Costruisci | — |
| 2 | `risposte.txt` — un frame byte a byte | Byte a byte | — |
| 3 | `risposte.txt` — cosa ha imparato lo switch | Risposte | — |

---

## Problema 0 — Previsioni

**Situazione.** Ogni interfaccia Ethernet ha un indirizzo suo, diverso dall'indirizzo IP. Prima di usarlo, lo guardi.

> [!info] Il contesto
> **Lo scenario.** In un ufficio, tutti i computer sono collegati agli switch con cavi Ethernet. Lo switch non sa niente di IP: guarda solo gli indirizzi Ethernet.
> - **Ethernet** (da *ether*, l'«etere» che secondo la fisica antica riempiva lo spazio e portava la luce; nome scelto nel 1973 per un cavo che portava i dati a tutti): la famiglia di standard per le reti locali via cavo, IEEE 802.3.
> - **MAC** (*Media Access Control*, «controllo dell'accesso al mezzo»): l'indirizzo di 48 bit di un'interfaccia Ethernet, scritto come sei byte in esadecimale (`02:00:5e:01:02:03`).
> - **Switch** (inglese, «commutatore»): l'apparato che riceve un frame su una porta e lo manda solo sulla porta dove sta il destinatario. In Linux lo fa un **bridge** (inglese, «ponte»), che unisce più interfacce come se fossero sullo stesso cavo.
>
> **Perché conta.** Due macchine sulla stessa rete IP si parlano solo se lo strato sotto, Ethernet, le collega davvero.

**Compito.** Per ogni riga scrivi **prima** cosa ti aspetti, poi lanciala.

```sh
ip link show lo
ip link show
sudo ip netns add uno
sudo ip -n uno link add br-prova type bridge
sudo ip -n uno link show
sudo ip -n uno link add va type veth peer name vb
sudo ip -n uno link show
sudo ip -n uno link set va master br-prova
sudo ip -n uno link show
sudo ip netns exec uno bridge link
sudo ip netns del uno
```

**Verifica.** A mano, con Claude.

**Dopo.** Che MAC ha `lo`, e perché? Chi ha scelto il MAC delle interfacce nuove? Cosa vuol dire `master br-prova` nell'elenco? Cosa sono i due bit più bassi del primo byte di un MAC?

---

## Problema 1 — `p1.sh`: tre macchine e uno switch

**Situazione.** Un piccolo ufficio: tre computer e uno switch. Vuoi la rete in uno script, con indirizzi MAC scelti da te, così le catture sono sempre leggibili.

> [!info] Il contesto
> **Lo scenario.** Nei laboratori e nelle reti virtuali i MAC si scelgono a mano, per riconoscere a colpo d'occhio chi parla in una cattura.
> - **MAC amministrato localmente**: un MAC con il secondo bit del primo byte a 1 (per esempio un primo byte `02`). Dice «l'ho scelto io, non il fabbricante», e non si scontra con le schede vere.
> - **Porta** dello switch: ogni interfaccia unita al ponte. In Linux è l'estremità di un cavo veth che sta nel namespace dello switch.
>
> **Perché conta.** Un ponte con una porta dimenticata fuori non dà errori: una macchina semplicemente non c'è.

**Compito.** `p1.sh` costruisce da zero questa rete (indirizzi e MAC in `dati/variante.txt`):

```text
                         namespace sw
            +--------------------------------------+
            |                 br0                  |
            |   sw-h1          sw-h2         sw-h3 |
            +----+---------------+-------------+---+
                 |               |             |
            +----+---+      +----+---+    +----+---+
            | h1     |      | h2     |    | h3     |
            | eth0   |      | eth0   |    | eth0   |
            | .11/24 |      | .12/24 |    | .13/24 |
            +--------+      +--------+    +--------+
```

- Il namespace `sw` contiene il ponte `br0` con le tre porte `sw-h1`, `sw-h2`, `sw-h3`; il ponte non ha indirizzi IP.
- Le macchine `h1`, `h2`, `h3` hanno ognuna `eth0` con il MAC e l'indirizzo della variante.
- Il correttore controlla nomi, MAC, indirizzi, porte del ponte, e che ognuna delle tre macchine raggiunga le altre due.

**Verifica.** `sudo ../../../verifica.sh 02 1 1`

<details><summary>Indizio 1</summary>

Nel problema 0 hai creato un ponte e gli hai attaccato un'interfaccia. Il ponte, come ogni interfaccia, nasce spento: chi lo accende? E le porte?

</details>

<details><summary>Indizio 2</summary>

Il MAC di un'interfaccia si cambia con lo stesso comando che la accende. In `man ip-link` cerca la parola che indica l'indirizzo dello strato di collegamento.

</details>

<details><summary>Indizio 3</summary>

Tre macchine fatte allo stesso modo: lo script ripete tre volte le stesse righe? Bash ha un costrutto che ripete gli stessi comandi per ogni parola di un elenco: se non l'hai ancora incontrato, `help for`.

</details>

**Dopo.** Perché il ponte non ha bisogno di un indirizzo IP? Cosa cambierebbe se gliene dessi uno? Dopo i ping, lo switch ha imparato qualcosa: cosa, e dove lo tiene? Lo scoprirai nel problema 3.

---

## Problema 2 — `risposte.txt`: un frame byte a byte

**Situazione.** In `dati/frame.txt` c'è un frame catturato sulla porta di una delle tre macchine, scritto solo in esadecimale, come lo mostrano gli analizzatori quando non sanno decifrarlo. Lo decifri tu, a mano.

> [!info] Il contesto
> **Lo scenario.** Quando un analizzatore sbaglia o non conosce un protocollo, si torna ai byte. Saper contare i byte di un'intestazione è ciò che distingue chi legge le catture da chi le guarda.
> - **Esadecimale** (dal greco *hex*, «sei», e dal latino *decem*, «dieci»: base sedici): ogni byte si scrive con due cifre da `0` a `f`.
> - **EtherType** («tipo Ethernet»): due byte dell'intestazione Ethernet che dicono cosa c'è dentro il frame.
> - **ARP** (*Address Resolution Protocol*, RFC 826, 1982): il protocollo con cui una macchina chiede «chi ha questo indirizzo IP? dimmi il tuo MAC». La **richiesta** va a tutti, la **risposta** solo a chi ha chiesto.
>
> **Perché conta.** Chi non sa dove finisce un'intestazione e dove comincia la successiva legge i campi spostati, e trova MAC e indirizzi che non esistono.

**Compito.** Leggendo `dati/frame.txt`, aggiungi a `risposte.txt`:

| Chiave | Domanda |
|---|---|
| `mac_destinazione` | Il MAC di destinazione del frame, nella forma `aa:bb:cc:dd:ee:ff` |
| `mac_sorgente` | Il MAC sorgente del frame |
| `ethertype` | L'EtherType, in esadecimale (`0x....`) |
| `operazione` | L'operazione ARP: il numero, oppure `richiesta` o `risposta` |
| `ip_mittente` | L'indirizzo IPv4 di chi manda il messaggio ARP, in forma puntata |
| `ip_cercato` | L'indirizzo IPv4 «di destinazione» del messaggio ARP |
| `mac_cercato` | Il MAC «di destinazione» scritto dentro il messaggio ARP |

Niente `tcpdump` su questo file: è testo. Il frame è come la scheda lo consegna al kernel: senza il **preambolo** (i byte di sincronizzazione che precedono ogni frame sul cavo) e senza la **FCS** (*Frame Check Sequence*, i quattro byte di controllo in coda), che la scheda toglie. La struttura dei campi ARP è nella RFC 826; la parte di Ethernet la ricavi dal problema 2 del modulo 01.

**Verifica.** `sudo ../../../verifica.sh 02 1 2`

<details><summary>Indizio 1</summary>

Quanti byte occupa l'intestazione Ethernet? L'hai già trovato. Dove cominciano allora i dati di ARP, contando dalla posizione `0000`?

</details>

<details><summary>Indizio 2</summary>

Il messaggio ARP dice prima *che tipo* di indirizzi trasporta e *quanto sono lunghi*, poi l'operazione, poi due coppie (MAC, IP). Quanti byte ha un MAC? E un IPv4? Come trasformi `c0` in decimale?

</details>

**Dopo.** Perché in una richiesta il «MAC cercato» è tutto zeri, e il MAC di destinazione del frame è `ff:ff:ff:ff:ff:ff`? Perché ARP ripete dentro di sé il MAC sorgente, che è già nell'intestazione Ethernet? Il frame è lungo 42 byte: su un cavo vero sarebbe valido?

---

## Problema 3 — `risposte.txt`: cosa ha imparato lo switch

**Situazione.** `prepara.sh` ha lasciato accesa una rete: lo switch `sw` con il ponte `br0` e tre porte con nomi che non dicono niente (`porta1`, `porta2`, `porta3`). Dietro una porta c'è un altro switch, chiuso in un armadio. Devi capire dove sta ogni macchina senza aprire l'armadio: chiedendolo allo switch.

> [!info] Il contesto
> **Lo scenario.** In un edificio con decine di switch, per trovare dove è collegato un computer si chiede allo switch su quale porta ha visto il suo MAC.
> - **FDB** (*Forwarding DataBase*, «base dati di inoltro»; negli switch Cisco «tabella MAC» o «tabella CAM»): l'elenco «questo MAC sta dietro questa porta», che lo switch impara leggendo il MAC sorgente dei frame che riceve.
> - **Invecchiamento** (*ageing*): dopo un certo tempo senza frame da un MAC, la voce si cancella. Così una macchina spostata non resta «dietro la porta vecchia» per sempre.
> - **`bridge`**: il comando di `iproute` che mostra porte e FDB dei ponti Linux. Pagina `bridge(8)`.
>
> **Perché conta.** Uno switch che non ha ancora imparato un MAC manda il frame su tutte le porte; uno che ha imparato male lo manda sulla porta sbagliata.

**Compito.** Senza cambiare la rete, aggiungi a `risposte.txt` (i MAC 1, 2 e 5 sono in `dati/variante.txt`):

| Chiave | Domanda |
|---|---|
| `porta_verso_mac_1` | Il nome della porta di `br0` dietro cui sta il MAC 1 |
| `porta_verso_mac_2` | Il nome della porta dietro cui sta il MAC 2 |
| `porta_verso_mac_5` | Il nome della porta dietro cui sta il MAC 5 |
| `mac_imparati_porta_verso_mac_5` | Quanti MAC, imparati dal traffico, `br0` tiene dietro quella porta |
| `secondi_di_invecchiamento` | Dopo quanti **secondi** senza traffico `br0` scorda un MAC |

**Verifica.** `sudo ../../../verifica.sh 02 1 3`

<details><summary>Indizio 1</summary>

La tabella sta nel ponte, e il ponte sta in un namespace: da dove lanci lo strumento che la legge? Nell'elenco alcune righe sono imparate dal traffico, altre il ponte le conosce da sé perché sono le sue porte: in `man bridge`, quale parola le distingue?

</details>

<details><summary>Indizio 2</summary>

Il tempo di invecchiamento è una proprietà del ponte: dove si vedono i dettagli di un'interfaccia con `ip`? Che unità di misura usa il numero che trovi? `man ip-link`, cerca il nome della proprietà; se non basta, il kernel la mostra anche sotto `/sys/class/net/br0/bridge/` (dentro il namespace).

</details>

**Dopo.** Cosa succede alle voci dopo il tempo di invecchiamento, se nessuno manda più niente? Cosa farebbe `br0` con un frame per un MAC che non ha in tabella? Perché dietro una sola porta ci possono essere più MAC?

---

## Diario

Domande numerate, risposte e correzioni di questa lezione.


---

↑ [Modulo 02](README.md) · → [Lezione 2](l2-laCacheArp.md)
