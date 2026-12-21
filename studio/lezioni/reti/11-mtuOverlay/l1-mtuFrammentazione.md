---
tags:
  - lezione
  - reti
aliases:
  - Reti 11.1 — MTU e frammentazione
---
# Reti 11.1 — MTU e frammentazione

Ogni collegamento ha un limite alla dimensione dei pacchetti. Nella Tappa 1 non l'hai mai incontrato, perché tutti i cavi del kit avevano lo stesso limite, 1500 byte. Qui guardi cosa succede quando un pacchetto è troppo grande per il collegamento successivo: o lo si spezza in pezzi (frammentazione), o si avvisa chi l'ha mandato. Prevedi i pezzi su due cavi, costruisci una rete con tre limiti diversi e ripari un download che si blocca a metà.

```sh
cd ~/formazione_sou/studio/lab/reti
sudo ./prepara.sh 11 1 && cd palestra/m11/l1
cat dati/variante.txt
```

> [!info] Le ipotesi di tutta la lezione
> - Hai fatto la Tappa 1, in particolare il modulo 03 (IPv4, ICMP, TTL e `tracepath`) e il modulo 05 (TCP).
> - Le macchine sono namespace della VM «reti», come nella Tappa 1. In quelle del kit IPv6 è spento.
> - Si parla solo di IPv4. In IPv6 i router non frammentano mai: ci torni nel «Dopo» del problema 1.
> - Le pagine sono `ip-link(8)` (l'MTU è un attributo di ogni interfaccia), `ping(8)`, `tracepath(8)` e `tcpdump(8)`. I campi della frammentazione sono nella RFC 791, sezione 3.1, e il meccanismo che avvisa il mittente è nella RFC 1191.

## La mappa

| # | Problema | Tipo | Stato |
|---|---|---|---|
| 0 | Previsioni — il pacchetto troppo grande | Previsioni | — |
| 1 | `previsione-*.txt` — i frammenti su due cavi | Previsione del filo | — |
| 2 | `p2.sh` — tre collegamenti, tre MTU | Costruisci | — |
| 3 | Il download che si blocca (due guasti) | Guasto | — |

---

## Problema 0 — Previsioni

**Situazione.** Prima di frammentare, guardi il limite: due macchine, un cavo e pacchetti sempre più grandi.

> [!info] Il contesto
> **Lo scenario.** Una VPN (*Virtual Private Network*, «rete privata virtuale»: un tunnel cifrato, modulo 17), una linea DSL (*Digital Subscriber Line*, internet sul doppino del telefono), un tunnel nel cloud: sono tutti collegamenti con un limite più basso della solita Ethernet. Quando qualcosa funziona con i pacchetti piccoli e si blocca con quelli grandi (il ping va, la pagina web resta bianca), il primo sospetto è il limite di un collegamento.
> - **MTU** (*Maximum Transmission Unit*, «unità di trasmissione massima»): il pacchetto IP più grande, intestazione IP compresa, che un'interfaccia può mandare in un frame solo. L'intestazione Ethernet (modulo 02) non si conta. Per Ethernet il valore standard è 1500 byte. `ip link` la mostra subito dopo i flag dell'interfaccia.
> - **Frammentazione**: in IPv4 un pacchetto troppo grande per il collegamento successivo può essere spezzato in **frammenti**, cioè pacchetti IP più piccoli, ognuno con la sua intestazione. Solo la destinazione li rimette insieme.
> - **Bit DF** (*Don't Fragment*, «non frammentare»): un bit dell'intestazione IPv4. Se è acceso nessuno può frammentare il pacchetto, e chi non riesce a farlo passare lo scarta.
> - **Le righe di `ping`**: `-s N` chiede `N` byte di dati nel pacchetto; `-M do` accende il bit DF e vieta qualunque frammentazione.
>
> **Perché conta.** Un pacchetto troppo grande non sparisce sempre allo stesso modo: a volte viene spezzato, a volte scartato con un avviso, a volte scartato in silenzio. Distinguere i tre casi è il lavoro di tutto il modulo.

**Compito.** Per ogni riga scrivi **prima** cosa ti aspetti, poi lanciala.

```sh
sudo ip netns add x; sudo ip netns add y
sudo ip link add v netns x type veth peer name v netns y
sudo ip -n x addr add 10.0.0.1/24 dev v; sudo ip -n y addr add 10.0.0.2/24 dev v
sudo ip -n x link set dev v up; sudo ip -n y link set dev v up
sudo ip -n x link show dev v                               # quale MTU?
sudo ip netns exec x ping -c1 -s 1472 10.0.0.2             # quanto è grande il pacchetto IP intero?
sudo ip netns exec y timeout 4 tcpdump -nn -v -i v icmp &
sleep 1; sudo ip netns exec x ping -c1 -s 1473 10.0.0.2    # passa? quanti pacchetti vedi sul cavo?
sudo ip netns exec x ping -c1 -s 1473 -M do 10.0.0.2       # e con il bit DF acceso?
sudo ip -n x link set dev v mtu 1400; sudo ip -n y link set dev v mtu 1400
sudo ip netns exec x tracepath -n 10.0.0.2                 # cosa dice di «pmtu»?
sudo ip netns del x; sudo ip netns del y
```

**Verifica.** A mano, con Claude.

**Dopo.** Da dove vengono i 28 byte di differenza fra i dati di `ping` e il pacchetto intero? Nella cattura, cosa vogliono dire `flags [+]` e `offset 1480`? Perché il secondo pezzo è lungo 21 byte? Chi ha frammentato, visto che fra `x` e `y` non c'è nessun router? Perché `ping` con il bit DF non manda niente sul cavo? Cosa ha scoperto `tracepath`, e come?

---

## Problema 1 — I frammenti su due cavi

**Situazione.** Il kit costruisce questa rete e da `a` manda due ping a `b`, con i byte di dati scritti in `dati/variante.txt`: il primo con il bit DF spento, il secondo con il bit DF acceso. Il collegamento fra `r` e `b` ha un'MTU più piccola, uguale ai due capi (anche questa è nella variante). Prima di guardare, scrivi cosa passerà su ognuno dei due cavi.

```text
 +---+   lan1, MTU 1500   +---+   lan2, MTU della variante   +---+
 | a |--------------------| r |------------------------------| b |
 +---+         ^          +---+              ^               +---+
          cattura 1                      cattura 2
```

> [!info] Il contesto
> **Lo scenario.** Un router riceve da una rete Ethernet un pacchetto da 1500 byte e deve mandarlo su un collegamento più stretto. In IPv4 ha due strade, e a scegliere è il bit DF scritto dal mittente.
> - **I campi della frammentazione** nell'intestazione IPv4 (RFC 791):
>   - l'**identificazione** (*Identification*), uguale in tutti i frammenti dello stesso pacchetto;
>   - il flag **MF** (*More Fragments*, «altri frammenti»), acceso in tutti i frammenti tranne l'ultimo;
>   - lo **spiazzamento** (*Fragment Offset*), cioè il punto dei dati del pacchetto originale da cui cominciano i dati di questo frammento: nell'intestazione si conta in gruppi di 8 byte, e `tcpdump` lo scrive già convertito in byte;
>   - la **lunghezza totale** (*Total Length*), cioè intestazione più dati di questo frammento.
> - **ICMP «frammentazione necessaria»** (*Destination Unreachable*, tipo 3, codice 4, *fragmentation needed and DF set*): il messaggio che un router manda al mittente quando scarta un pacchetto troppo grande con il bit DF acceso. Dentro c'è l'MTU del collegamento che il pacchetto non poteva attraversare.
> - **Riassemblaggio** (*reassembly*): solo la destinazione rimette insieme i frammenti. I router in mezzo li inoltrano come pacchetti qualunque.
>
> **Perché conta.** Se si perde un frammento, sono inutili anche tutti gli altri. Le porte di TCP e UDP stanno solo nel primo, quindi un firewall che filtra per porta non sa cosa fare dei frammenti seguenti. Per questo oggi si cerca di non frammentare mai, e il bit DF è quasi sempre acceso.

**Compito.** Scrivi due file, `previsione-lan1.txt` per il cavo `a`–`r` e `previsione-lan2.txt` per il cavo `r`–`b`. In ognuno metti una riga per ogni pacchetto ICMP che passerà su quel cavo, frammenti compresi, nell'ordine in cui passa. Le righe hanno due forme:

```text
TIPO DA A lunghezza=L offset=O altri=si|no
icmp-irraggiungibile DA A mtu=N
```

- `TIPO` vale `icmp-richiesta` o `icmp-risposta` per un pacchetto intero o per il primo frammento, cioè quello che contiene l'intestazione ICMP. Vale `frammento` per tutti gli altri frammenti.
- `DA` e `A` sono i namespace che possiedono l'indirizzo IP sorgente e quello di destinazione (`a`, `r`, `b`).
- `L` è la lunghezza totale scritta nell'intestazione IP, intestazione compresa. `O` è lo spiazzamento in byte. `altri` dice se il flag MF è acceso.
- La seconda forma serve per un ICMP «frammentazione necessaria»; `N` è l'MTU che c'è scritta dentro.

Il correttore costruisce la rete e fa un ping piccolo che non cattura, così le cache ARP sono già piene. Poi cattura sui due cavi solo ICMP e frammenti, manda i due ping e confronta.

**Verifica.** `sudo ../../../verifica.sh 11 1 1`

<details><summary>Indizio 1</summary>

Comincia dal pacchetto intero. Con i byte di dati della variante, quanto è grande il pacchetto IP? Entra nel cavo `lan1`? E in `lan2`?

</details>

<details><summary>Indizio 2</summary>

Un frammento deve entrare nell'MTU insieme alla sua intestazione IP, e lo spiazzamento si conta in gruppi di 8 byte. Quanti byte di dati può portare, al massimo, ogni frammento tranne l'ultimo?

</details>

<details><summary>Indizio 3</summary>

La risposta di `b` è grande quanto la richiesta. Quale MTU ha l'interfaccia da cui parte? Chi la frammenta, allora, e cosa fa `r` dei frammenti che riceve?

</details>

<details><summary>Indizio 4</summary>

Il secondo ping ha il bit DF acceso: fin dove arriva? Chi scrive il messaggio di errore, e a chi lo manda?

</details>

**Dopo.** Il secondo ping non è mai arrivato a `b`: perché `ping` non ha riprovato con un pacchetto più piccolo? Cosa fa invece TCP quando riceve quell'ICMP (lo vedi nel problema 3)? In IPv6 i router non frammentano mai: cosa fa, allora, un router IPv6 davanti a un pacchetto troppo grande, e chi può frammentare? Rifai a mente la previsione per un ping con 2000 byte di dati: chi frammenta, e quante volte?

---

## Problema 2 — `p2.sh`: tre collegamenti, tre MTU

**Situazione.** Una sede è collegata al data center. L'ufficio è su Ethernet normale, poi c'è un collegamento del fornitore più stretto, poi la rete dei server di archiviazione, dove i frame sono grandi.

```text
 +--------+   LAN 1    +----+   transito /30   +----+   LAN 2    +--------+
 | client |------------| r1 |------------------| r2 |------------| server |
 +--------+  MTU 1500  +----+     MTU 1400     +----+  MTU 9000  +--------+
       eth0        lan1    tr                tr    lan2         eth0
```

> [!info] Il contesto
> **Lo scenario.** Le linee dei fornitori hanno spesso un'MTU sotto 1500. PPPoE (*Point-to-Point Protocol over Ethernet*, il protocollo punto-punto delle linee DSL e di molte linee in fibra, portato su Ethernet) aggiunge un'intestazione di 8 byte, e un tunnel ne aggiunge di più. Fra i server di un data center e nelle reti di archiviazione succede il contrario: si usano frame più grandi, per mandare più dati con meno intestazioni.
> - **Jumbo frame** («frame gigante»): un frame Ethernet con MTU più grande di 1500, di solito 9000. Funziona solo se lo accettano tutte le schede e tutti gli switch del collegamento.
> - **Le due estremità di un collegamento** devono avere la stessa MTU. Se una manda frame più grandi di quelli che l'altra accetta, quei frame si perdono senza che nessuno avvisi.
>
> **Perché conta.** Il limite di una strada lo decide il suo collegamento più stretto. Tocca al router che sta davanti a quel collegamento frammentare o avvisare.

**Compito.** `p2.sh` costruisce da zero la rete del disegno, con il prefisso `10.X` di `dati/variante.txt`:

- LAN 1 `10.X.1.0/24` (`client` .10, `r1` .1), transito `10.X.12.0/30` (`r1` .1, `r2` .2), LAN 2 `10.X.2.0/24` (`r2` .1, `server` .10). I nomi delle interfacce sono quelli del disegno.
- MTU 1500 sulla LAN 1, 1400 sul transito e 9000 sulla LAN 2, ai due capi di ogni collegamento.
- Le rotte che servono perché `client` e `server` si raggiungano.

Il correttore controlla l'MTU di ogni interfaccia e la strada dal client al server. Poi prova pacchetti con il bit DF acceso: in tutti e due i sensi deve passare un pacchetto IP di 1400 byte e non uno di 1401, e fra `r2` e il server deve passare un pacchetto di 9000 byte.

**Verifica.** `sudo ../../../verifica.sh 11 1 2`

<details><summary>Indizio 1</summary>

Prima la rete del modulo 03, con le MTU tutte a 1500: il client raggiunge il server? Poi le MTU, un collegamento alla volta. Quale riga delle Previsioni le cambiava?

</details>

<details><summary>Indizio 2</summary>

Per provare a mano un pacchetto IP di 1400 byte con il bit DF, quanti byte di dati devi chiedere a `ping`?

</details>

**Dopo.** Metti il transito a 1400 da una parte sola (`r1` a 1500, `r2` a 1400). Cosa succede a un pacchetto da 1450 byte con DF che va dal client al server? E dal server al client? Chi se ne accorge, in ognuno dei due casi? Il server manda al client un pacchetto da 9000 byte senza DF: in quanti frammenti arriva al client, e chi li fa? Perché OSPF (modulo 12) si rifiuta di parlare con un vicino che ha un'MTU diversa dalla sua?

---

## Problema 3 — Il download che si blocca

**Situazione.** Accendi la rete del guasto con il comando di `dati/variante.txt`. È la catena del problema 2, ma il transito è un collegamento di riserva a MTU 1000. Sul server, porta 5000, c'è un servizio che a ogni connessione manda 200000 byte e chiude. Gli utenti dicono: «il ping va, ma il download si blocca e non finisce mai». La documentazione della rete dice:

- il transito ha MTU 1000 ai due capi, client e server hanno MTU 1500;
- i router mandano gli ICMP «frammentazione necessaria», e il server li riceve.

Rispetto alla documentazione sono cambiate **due** cose.

> [!info] Il contesto
> **Lo scenario.** È il classico «il ping va, il download no». La connessione TCP si apre, poi tutto si ferma e il client aspetta per sempre. Succede con le VPN, con i collegamenti di riserva e con i firewall configurati per «bloccare ICMP, che è pericoloso».
> - **PMTUD** (*Path MTU Discovery*, «scoperta dell'MTU del percorso», RFC 1191): il mittente manda i pacchetti con il bit DF acceso. Se un router risponde con un ICMP «frammentazione necessaria», il mittente ricorda per quella destinazione l'MTU ricevuta, la **PMTU** (*Path MTU*, l'MTU del percorso), e rimanda i dati in pezzi più piccoli. Linux la tiene nella cache delle rotte, e `ip route get` la mostra.
> - **Buco nero** (*PMTUD black hole*, RFC 2923): se quell'ICMP non arriva al mittente, il mittente continua a mandare pacchetti troppo grandi, che vengono scartati in silenzio. I pacchetti piccoli passano (il ping, l'apertura della connessione), quelli grandi spariscono.
> - **Offload** («scarico»): funzioni con cui la scheda di rete, invece del kernel, spezza in segmenti un blocco grande di dati quando lo manda, o riunisce i segmenti quando li riceve. Le schede virtuali di Linux le hanno, e fra due namespace lasciano passare blocchi più grandi dell'MTU dove un cavo vero non lo farebbe. Per questo nella rete del guasto il kit le ha spente: ogni segmento TCP viaggia come un pacchetto a sé.
>
> **Perché conta.** È uno dei guasti più difficili da riconoscere, perché i controlli veloci (il ping, la porta che si apre) dicono tutti che la rete va.

**Compito.**

1. Trova le due cose cambiate e scrivile in `risposte.txt` con la chiave `cause:`, separate da uno spazio. Scegli fra:
   - `icmp-router`: un router non manda gli ICMP «frammentazione necessaria»;
   - `icmp-server`: il server scarta gli ICMP «destinazione irraggiungibile» che riceve;
   - `mtu`: il transito non ha la stessa MTU ai due capi.
2. Riparale sul posto, senza rifare la rete e senza cambiare l'MTU di client e server.

Il correttore controlla le cause e che la rete sia ancora quella del kit. Poi controlla l'MTU del transito (1000 ai due capi) e quella di client e server (1500), e infine che il client scarichi tutti i 200000 byte.

**Verifica.** `sudo ../../../verifica.sh 11 1 3`

<details><summary>Indizio 1</summary>

Prova a mano un download dal client, con `ncat` come nel modulo 05 e con un tempo massimo, perché in un buco nero non finisce. Intanto cattura: quali pacchetti passano, su quale cavo, e quali non arrivano mai dall'altra parte?

</details>

<details><summary>Indizio 2</summary>

In un download, in quale senso viaggiano i pacchetti grandi? Chi dovrebbe mandare l'ICMP, e chi riceverlo? Cattura vicino a ognuno dei due.

</details>

<details><summary>Indizio 3</summary>

In una macchina Linux, cosa può scartare un pacchetto oltre all'instradamento? Nel modulo 07 hai visto dove si scrivono quelle regole: guardale in ogni namespace.

</details>

**Dopo.** Con la sola causa `mtu`, chi avrebbe dovuto mandare l'ICMP, e perché nessuno l'ha mandato? Dopo la riparazione, guarda nel server `ip route get` verso il client: cosa c'è scritto, e da dove l'ha imparato? Perché il guasto colpiva solo i pacchetti dal server al client, e non quelli dal client al server? Se il firewall che scarta gli ICMP non è tuo, come fai a far passare i download? È la lezione 3.

---

## Diario

Domande numerate, risposte e correzioni di questa lezione.


---

↑ [Modulo 11](README.md) · → [Lezione 2](l2-iTunnel.md)
