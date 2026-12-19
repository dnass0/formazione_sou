---
tags:
  - lezione
  - reti
aliases:
  - Reti 12.3 — Aree e annunci
---
# Reti 12.3 — Aree e annunci

In un'area sola ogni router conosce ogni collegamento della rete, e rifà il calcolo a ogni cambiamento, anche lontanissimo. Con centinaia di router non regge più. OSPF divide allora la rete in **aree**: dentro un'area si conosce tutto, fra un'area e l'altra passano solo riassunti. Qui guardi gli annunci di due aree, costruisci un riassunto, porti nella rete la strada verso internet e ripari una rete con due guasti fra aree e annunci.

```sh
cd ~/formazione_sou/studio/lab/reti
sudo ./prepara.sh 12 3 && cd palestra/m12/l3
cat dati/variante.txt
```

> [!info] Le ipotesi di tutta la lezione
> - Hai fatto le lezioni 1 e 2. Restano i tempi della lezione 1 e i transiti punto-punto della lezione 2, con le stesse regole per i nomi e gli indirizzi (`10.X.IJ.0/30`, l'interfaccia verso `rJ` si chiama `rJ`). Gli identificativi sono `1.1.1.1`, `2.2.2.2` e `3.3.3.3`.
> - Le quattro LAN di `r3` sono interfacce `dummy` (modulo 03), `lan32`...`lan35`, con gli indirizzi `10.X.32.1/24`...`10.X.35.1/24`.
> - «Internet» è il namespace `isp`, con l'indirizzo `192.0.2.1` su `lo` e il collegamento `198.51.100.0/30` verso `r1` (`isp` ha `.1`, `r1` ha `.2`). `isp` non parla OSPF.

```text
     area 1                         area 0
 +---------+          +-------+            +-------+          +-----+
 |   r3    |----------|  r2   |------------|  r1   |----------| isp |
 +---------+          +-------+            +-------+          +-----+
 lan32 ... lan35        ABR                    |       ASBR       192.0.2.1
 10.X.32-35.0/24                              lan
                                            +----+
                                            | h1 |   10.X.1.0/24
                                            +----+
```

## La mappa

| # | Problema | Tipo | Stato |
|---|---|---|---|
| 0 | Previsioni — gli annunci di due aree | Previsioni | — |
| 1 | `p1.sh` — due aree e un riassunto | Costruisci | — |
| 2 | `p2.sh` — la strada verso internet | Costruisci | — |
| 3 | Aree e annunci sbagliati (due guasti) | Guasto | — |

---

## Problema 0 — Previsioni

**Situazione.** Accendi la rete delle Previsioni con il comando di `dati/variante.txt`: la rete del disegno senza `isp`, con l'area 1 dietro `r2` e senza riassunti. Guardi cosa sa ogni router delle reti dell'altra area. Al posto di `X` metti il numero della variante.

> [!info] Il contesto
> **Lo scenario.** Le reti OSPF grandi hanno un'area centrale e tante aree periferiche, una per sede o per data center. Una sede che perde un collegamento non deve far ricalcolare le strade a tutta l'azienda.
> - **Area**: un gruppo di router e collegamenti che condividono lo stesso database. L'**area 0**, detta **dorsale** (*backbone*), è quella a cui si attaccano tutte le altre; il traffico fra due aree passa sempre dalla dorsale.
> - **ABR** (*Area Border Router*, «router di confine fra aree»): un router con interfacce in più aree. Tiene un database per ogni area e annuncia in ognuna un riassunto delle altre.
> - **ASBR** (*Autonomous System Boundary Router*, «router di confine del sistema autonomo»): un router che porta in OSPF strade che vengono da fuori, per esempio da una rotta statica o da un altro protocollo. Il **sistema autonomo** è l'insieme delle reti gestite dalla stessa organizzazione; nel modulo 13 lo ritrovi con BGP.
> - **Tipi di LSA** che vedi in questa lezione: il tipo 1 (*router*, ogni router descrive i suoi collegamenti), il tipo 2 (*network*, il DR descrive un cavo comune), il tipo 3 (*summary*, l'ABR annuncia in un'area le reti di un'altra), il tipo 5 (*external*, l'ASBR annuncia una strada esterna). Le rotte imparate da un'altra area si chiamano **interarea** (*inter-area*, «IA»).
>
> **Perché conta.** Il database di un'area non contiene i dettagli delle altre: chi cerca un guasto deve sapere da quale area guarda, e quale router ha scritto l'annuncio che sta leggendo.

**Compito.** Per ogni riga scrivi **prima** cosa ti aspetti, poi lanciala.

```sh
sudo vtysh -N r1 -c 'show ip ospf route'          # come sono segnate le reti dell'area 1?
sudo ip -n r1 route | grep ospf                    # quante righe per le LAN di r3?
sudo vtysh -N r2 -c 'show ip ospf'                 # cosa dice r2 di sé?
sudo vtysh -N r1 -c 'show ip ospf database'        # quali tipi di annunci, e chi li ha scritti?
sudo vtysh -N r3 -c 'show ip ospf database'        # r3 vede gli stessi annunci di r1?
```

**Verifica.** A mano, con Claude.

**Dopo.** Perché `r1` non ha nel suo database l'annuncio di tipo 1 di `r3`? Chi ha scritto gli annunci di tipo 3 che `r1` vede, e cosa contengono al posto dei collegamenti? Spegni una LAN di `r3` (`ip link set dev lan33 down` nel suo namespace): quali annunci cambiano in `r1`, e cosa deve ricalcolare `r1`?

---

## Problema 1 — `p1.sh`: due aree e un riassunto

**Situazione.** La sede di `r3` ha quattro LAN consecutive. La dorsale non ha bisogno di conoscerle una per una: basta sapere che sono tutte dietro `r2`.

> [!info] Il contesto
> **Lo scenario.** Riassumere le reti di una sede è il motivo principale per cui si fanno le aree: meno rotte in dorsale, e un cambiamento dentro la sede (una LAN che cade e torna) che fuori non si vede nemmeno.
> - **Riassunto** (*summarization*): l'ABR annuncia nella dorsale una rete sola che contiene tutte quelle dell'area, invece di una per una. Le quattro reti `/24` consecutive di `r3` stanno tutte in un prefisso più corto (modulo 03).
>
> **Perché conta.** Un riassunto troppo largo attira traffico per reti che non esistono; uno troppo stretto lascia fuori delle reti, che compaiono in dorsale una per una o non compaiono affatto.

**Compito.** `p1.sh` costruisce da zero la rete del disegno, senza `isp`, con il prefisso `10.X` della variante:

- `r1` in area 0, con la LAN di `h1` (`10.X.1.0/24`: `r1` ha `.1` su `lan`, `h1` ha `.10` su `eth0` e la rotta di default verso `r1`) e l'interfaccia della LAN passiva;
- `r2` ABR: il transito verso `r1` in area 0, quello verso `r3` in area 1;
- `r3` in area 1, con le quattro LAN `dummy`;
- nella dorsale, al posto delle quattro LAN di `r3`, un riassunto solo, il più stretto che le contiene tutte.

Il correttore aspetta le rotte e controlla che `r1` impari da OSPF il riassunto e nessuna delle quattro LAN una per una, che `r3` impari la LAN di `r1` e che `r1` e `h1` raggiungano le LAN di `r3`.

**Verifica.** `sudo ../../../verifica.sh 12 3 1`

<details><summary>Indizio 1</summary>

Prima le due aree senza riassunto: cosa vede `r1`, come nelle Previsioni? Poi il conto: quale prefisso contiene esattamente le quattro reti, e niente di più?

</details>

<details><summary>Indizio 2</summary>

Il riassunto lo fa chi conosce le reti dell'area 1 e parla con la dorsale. Sotto `router ospf`, con `?`, quali comandi cominciano con `area`?

</details>

**Dopo.** Spegni una delle quattro LAN: `r1` se ne accorge? Cosa vede invece `r2`? Il riassunto copre anche reti che in `r3` non esistono: se ne avessi uno più largo, cosa succederebbe a un pacchetto per `10.X.36.1`? Cosa scrive `r2` nella sua tabella delle rotte per il riassunto, e perché quella rotta serve?

---

## Problema 2 — `p2.sh`: la strada verso internet

**Situazione.** Ora la rete esce su internet attraverso `r1`, che ha un collegamento verso `isp`. Tutti i router devono sapere che per internet si passa da `r1`, senza scrivere una rotta statica su ognuno.

> [!info] Il contesto
> **Lo scenario.** In quasi tutte le aziende un solo router, o due per sicurezza, parla con il fornitore internet. Gli altri imparano la rotta di default da lui, con OSPF: se l'uscita cambia, cambia per tutti.
> - **Rotta di default annunciata**: l'ASBR mette in OSPF un annuncio esterno (tipo 5) per `0.0.0.0/0`, la rotta di default. Si può chiedere che lo faccia solo finché ha lui stesso una rotta di default, oppure sempre.
>
> **Perché conta.** Un'uscita annunciata «sempre» attira tutto il traffico verso internet anche quando il collegamento con il fornitore è caduto, e quel traffico muore lì. Un'uscita annunciata solo quando c'è si sposta da sola sull'altro router di uscita, se esiste.

**Compito.** `p2.sh` costruisce da zero la rete del problema 1, con il riassunto, più:

- `isp` con l'indirizzo `192.0.2.1` su `lo`, il collegamento `198.51.100.0/30` verso `r1` (l'interfaccia di `r1` si chiama `isp`, quella di `isp` si chiama `r1`) e una rotta statica verso `10.X.0.0/16` attraverso `r1`;
- in `r1` la rotta di default verso `isp`, scritta come rotta statica del kernel;
- `r1` che annuncia la rotta di default a tutta la rete OSPF; nessun pacchetto OSPF verso `isp`.

Il correttore aspetta che `r2` e `r3` imparino da OSPF la rotta di default e controlla che `r1` non la impari da OSPF. Poi controlla che `r3` e `h1` raggiungano `192.0.2.1`, che verso `isp` non passi nessun pacchetto OSPF, e che il riassunto del problema 1 ci sia ancora.

**Verifica.** `sudo ../../../verifica.sh 12 3 2`

<details><summary>Indizio 1</summary>

Prima `isp` e la rotta statica di `r1`: `r1` raggiunge `192.0.2.1`? E `isp` sa tornare verso le reti `10.X`?

</details>

<details><summary>Indizio 2</summary>

Sotto `router ospf`, con `?`, cerca un comando che parli di *default*. Cosa cambia con la parola in più che il comando accetta?

</details>

**Dopo.** Cancella la rotta statica di default di `r1`: cosa succede alla rotta di default di `r3`, con la tua configurazione? Cosa succederebbe con l'altra scelta? Che tipo di annuncio porta la rotta di default, e chi lo vede, in quali aree? Perché `r1` non deve parlare OSPF con `isp`?

---

## Problema 3 — Aree e annunci sbagliati

**Situazione.** Accendi la rete del guasto con il comando di `dati/variante.txt`: è la rete del problema 2, costruita dal kit. La documentazione dice: `r3` in area 1; `r2` annuncia nella dorsale il riassunto `10.X.32.0/22`; `r1` ha la rotta statica di default verso `isp` e annuncia sempre la rotta di default a tutti. Gli utenti dicono che qualcosa non va con internet e con le LAN di `r3`. Sono cambiate **due** cose.

> [!info] Il contesto
> **Lo scenario.** I guasti fra aree sono subdoli: dentro ogni area tutto funziona, e il guasto si vede solo da un'area all'altra, o solo verso fuori.
>
> **Perché conta.** Due cause diverse possono dare lo stesso sintomo, «da r3 internet non va». Per distinguerle bisogna seguire l'annuncio dal router che lo scrive fino a quello che lo usa.

**Compito.**

1. Trova le due cose cambiate e scrivile in `risposte.txt` con la chiave `cause:`, separate da uno spazio. Scegli fra:
   - `riassunto`: il riassunto di `r2` diverso da quello documentato;
   - `area`: un'interfaccia in un'area diversa da quella documentata;
   - `default`: `r1` che non annuncia la rotta di default;
   - `statica`: `r1` senza la sua rotta statica di default.
2. Riparale sul posto, senza rifare la rete.

Il correttore controlla le cause e che la rete sia ancora quella del kit. Poi controlla il riassunto visto da `r1`, la rotta di default di `r3` e che `r3` e `h1` raggiungano `192.0.2.1`.

**Verifica.** `sudo ../../../verifica.sh 12 3 3`

<details><summary>Indizio 1</summary>

Parti dal sintomo: da `r3`, fin dove arriva un pacchetto per `192.0.2.1`? Ha una rotta di default, e verso chi? Arrivato a `r1`, `r1` sa dove mandarlo?

</details>

<details><summary>Indizio 2</summary>

Ogni router ha i vicini che la documentazione gli dà? Cosa vede `r1` al posto delle quattro LAN di `r3`?

</details>

**Dopo.** Con la sola causa `statica`, cosa vedeva `r3` nella sua tabella delle rotte, e cosa succedeva ai suoi pacchetti per internet? Perché con la configurazione documentata («sempre») quel guasto è più difficile da vedere? Quale controllo automatico, su quale router, l'avrebbe scoperto subito?

---

## Diario

Domande numerate, risposte e correzioni di questa lezione.


---

← [Lezione 2](l2-laStradaPiuCorta.md) · ↑ [Modulo 12](README.md) · → [Modulo 13](../13-bgp/README.md)
