---
tags:
  - lezione
  - reti
aliases:
  - Reti 15.1 — La gerarchia
---
# Reti 15.1 — La gerarchia

Nel modulo 07 il DNS era un servizio a cui fare domande. Qui guardi com'è fatto dentro: una radice che sa dove sono i domini di primo livello, un dominio che sa dove sono i suoi sottodomini, un server che conosce davvero i nomi di un'azienda, e un risolutore che va a chiedere a tutti, uno dopo l'altro. Prevedi le domande che il risolutore farà e costruisci il server dei nomi dell'azienda.

```sh
cd ~/formazione_sou/studio/lab/reti
sudo ./prepara.sh 15 1 && cd palestra/m15/l1
cat dati/variante.txt
```

> [!info] Le ipotesi di tutta la lezione
> - Hai fatto il modulo 07: sai fare domande con `dig` e conosci i tipi di record più comuni (A, MX, CNAME, NS, SOA).
> - **La gerarchia finta del kit**, tutta sullo switch `sw` nella rete `10.X.53.0/24`: la radice `.` (namespace `radice`, `.1`), il dominio di primo livello `lab.` (`tld`, `.2`), il dominio dell'azienda `azienda.lab.` (`auth`, `.3`), il risolutore (`ris`, `.4`) e il client `cli` (`.10`), che usa `ris`. Nessuno di loro conosce i server DNS veri di internet.
> - **I programmi**: i server autoritativi sono `named` di BIND (*Berkeley Internet Name Domain*; `named` sta per *name daemon*, «il demone dei nomi»), il risolutore è `unbound`. Li installa il provisioning (pacchetti `bind`, `bind-utils` e `unbound`).
> - **Come gira named qui**: dentro il namespace, come root, con il file di configurazione dato con `-c` e `-4` per lavorare solo in IPv4. Su un server vero lo avvia systemd come utente `named`, e i file stanno in `/etc/named.conf` e `/var/named/`.
> - Le pagine sono `named(8)`, `named.conf(5)`, `named-checkconf(8)`, `named-checkzone(8)` e `dig(1)`. Il formato dei file di zona è nella RFC 1035, sezione 5; il manuale completo di BIND (l'ARM, *Administrator Reference Manual*) sta su bind9.readthedocs.io.

## La mappa

| # | Problema | Tipo | Stato |
|---|---|---|---|
| 0 | Previsioni — una domanda a ogni livello | Previsioni | — |
| 1 | `previsione.txt` — il giro del risolutore | Previsione del filo | — |
| 2 | `p2.sh` — il server dei nomi dell'azienda | Costruisci | — |

---

## Problema 0 — Previsioni

**Situazione.** Accendi la rete delle Previsioni con il comando di `dati/variante.txt`: la gerarchia completa del kit. Fai la stessa domanda a ogni livello, senza chiedere ricorsione, e poi al risolutore. Al posto di `X` metti il numero della variante.

> [!info] Il contesto
> **Lo scenario.** Quando un sito «non si risolve» solo da alcune reti, o un dominio nuovo non funziona dopo l'acquisto, bisogna seguire la domanda livello per livello, come fa un risolutore. `dig` permette di farlo a mano.
> - **Server autoritativo** (*authoritative*): un server che conosce davvero i nomi di una **zona**, cioè di una parte dell'albero dei nomi, e risponde con il flag `aa` (*authoritative answer*, «risposta con autorità»).
> - **Delega** (*delegation*): una zona affida un suo sottodominio a un altro server. La zona `lab.` non conosce i nomi di `azienda.lab.`: sa solo quali server li conoscono (record NS) e i loro indirizzi.
> - **Rimando** (*referral*): la risposta di un server che non conosce il nome ma sa a chi chiedere. Non ha niente nella sezione ANSWER e contiene, nella sezione AUTHORITY, i record NS del livello successivo.
> - **Colla** (*glue*): l'indirizzo di un server delegato scritto nella zona di sopra, nella sezione ADDITIONAL della risposta. Serve quando il nome del server sta dentro la zona delegata: senza colla, per trovare `ns1.azienda.lab.` bisognerebbe chiedere proprio a `ns1.azienda.lab.`.
> - **Ricorsione**: un client chiede «trova tu la risposta, fino in fondo» (flag `rd`, *recursion desired*); un risolutore che lo fa risponde con il flag `ra` (*recursion available*). `+norecurse` in `dig` toglie `rd`.
>
> **Perché conta.** Ogni livello sa solo un pezzo della strada. Un guasto a un livello si vede soltanto chiedendo a quel livello, con la domanda giusta.

**Compito.** Per ogni riga scrivi **prima** cosa ti aspetti, poi lanciala.

```sh
sudo ip netns exec cli dig @10.X.53.1 www.azienda.lab A +norecurse   # cosa risponde la radice? c'è aa? cosa c'è in AUTHORITY e in ADDITIONAL?
sudo ip netns exec cli dig @10.X.53.2 www.azienda.lab A +norecurse   # e il server di lab.?
sudo ip netns exec cli dig @10.X.53.3 www.azienda.lab A +norecurse   # e quello di azienda.lab.?
sudo ip netns exec cli dig @10.X.53.3 nonce.azienda.lab A +norecurse # un nome che non c'è: cosa c'è in AUTHORITY?
sudo ip netns exec cli dig @10.X.53.3 www.esempio.lab A              # chiedere ricorsione a un autoritativo?
sudo ip netns exec cli dig @10.X.53.4 www.azienda.lab A              # e al risolutore: quali flag?
```

**Verifica.** A mano, con Claude.

**Dopo.** Perché la radice non risponde «non lo so», ma dà un indirizzo? Chi ha scritto la colla che hai visto nella risposta di `lab.`, e cosa succederebbe se fosse sbagliata (lezione 2)? Nella risposta per `nonce`, a cosa serve il record SOA? Perché il server di `azienda.lab.` rifiuta la domanda per `www.esempio.lab`?

---

## Problema 1 — Il giro del risolutore

**Situazione.** Il kit accende la gerarchia con il risolutore appena partito, la cache vuota. Poi `cli` chiede a `ris` l'indirizzo di `www.azienda.lab`. Prima di guardare, scrivi le domande che passeranno sul cavo di `ris` per quel nome, e le risposte.

> [!info] Il contesto
> **Lo scenario.** È ciò che fa ogni risolutore del mondo, migliaia di volte al secondo: un giro dalla radice fino al server autoritativo, con una domanda per livello.
> - **Domande iterative**: il risolutore fa domande senza ricorsione e segue i rimandi da solo, un livello alla volta.
> - **Suggerimenti della radice** (*root hints*): l'unica cosa che un risolutore sa all'avvio, cioè i nomi e gli indirizzi dei server della radice. Il risolutore del kit ha quelli della radice finta.
> - **Minimizzazione** (*QNAME minimisation*, RFC 9156): i risolutori moderni chiedono a ogni livello solo il pezzo di nome che gli serve. Il risolutore del kit la tiene spenta, così a ogni livello si vede la domanda intera.
>
> **Perché conta.** Chi sa quali domande fa un risolutore sa anche dove cercare quando una risposta è sbagliata o non arriva.

**Compito.** In `previsione.txt` scrivi una riga per ogni domanda per `www.azienda.lab` e per ogni sua risposta, nell'ordine in cui passano sul cavo di `ris`:

```text
domanda DA A TIPO NOME
risposta DA A ESITO risposte=N aa=si|no
```

- `DA` e `A` sono i namespace (`cli`, `ris`, `radice`, `tld`, `auth`); `TIPO` è il tipo di record, in minuscolo; `NOME` è il nome chiesto, senza il punto finale.
- `ESITO` è `noerror`, `nxdomain`, `servfail` o `refused`; `N` è il numero di record nella sezione ANSWER; `aa` dice se la risposta ha il flag di autorità.

Le domande per altri nomi, che il risolutore fa per conto suo (per esempio per ripassare l'elenco dei server della radice), non si contano.

**Verifica.** `sudo ../../../verifica.sh 15 1 1`

<details><summary>Indizio 1</summary>

Rileggi le risposte dei tre livelli nelle Previsioni: quali erano rimandi e quale era una risposta vera? Quanti record c'erano nella sezione ANSWER di ognuna?

</details>

<details><summary>Indizio 2</summary>

La risposta che `ris` manda a `cli` ha il flag di autorità? Chi conosce davvero quel nome?

</details>

**Dopo.** Fai la stessa domanda un'altra volta, subito dopo: cosa passerebbe sul cavo di `ris`? E per `posta.azienda.lab`, che `ris` non ha ancora chiesto? Accendi la minimizzazione nel risolutore del kit (il file è `/run/lab-dns/ris/unbound.conf`) e rifai la cattura: cosa chiede adesso alla radice?

---

## Problema 2 — `p2.sh`: il server dei nomi dell'azienda

**Situazione.** Il registro di `lab.` ha già delegato `azienda.lab.` al server `ns1.azienda.lab.`, con la colla `10.X.53.3`. Quel server ancora non esiste: lo costruisci tu, nel namespace `auth`, con i nomi di `dati/variante.txt`.

> [!info] Il contesto
> **Lo scenario.** Comprare un dominio vuol dire avere una delega; farlo funzionare vuol dire avere un server autoritativo che risponde per lui. Molte aziende lo affidano a un fornitore (Route 53 di AWS, nel modulo 21), ma il formato della zona e le regole sono gli stessi.
> - **File di zona**: il testo con i record della zona, nel formato della RFC 1035. Le righe con `$TTL` e `$ORIGIN` impostano i valori di partenza; un nome senza il punto finale è relativo all'origine della zona; `@` indica l'origine stessa.
> - **SOA** (*Start Of Authority*, «inizio dell'autorità»): il primo record della zona. Dice qual è il server principale, chi la gestisce, il **numero di serie** (da aumentare a ogni modifica, perché i server secondari se ne accorgano) e i tempi, fra cui quanto si ricorda una risposta negativa.
>
> **Perché conta.** Un server che risponde senza il flag di autorità, o che fa ricorsione per chiunque, è un server sbagliato anche quando «risponde bene»: il primo viene scartato dai risolutori, il secondo diventa uno strumento per gli attacchi di amplificazione.

**Compito.** `p2.sh` comincia con `bash dati/gerarchia.sh`, che costruisce la gerarchia del kit e lascia `auth` vuoto ma già collegato, con l'indirizzo `10.X.53.3`. Poi accende in `auth` un server `named` che:

- è autoritativo per `azienda.lab.`, con un SOA e il record NS `ns1.azienda.lab.`, e con i nomi della variante: `ns1`, `www` (con TTL 300 secondi), `posta`, lo scambiatore di posta (MX) e l'alias (CNAME) `intranet`;
- risponde a tutti, ma non fa ricorsione per nessuno;
- ascolta su `10.X.53.3`, solo IPv4.

Il correttore lancia `p2.sh` e fa a `auth` le domande per ogni nome della variante, senza ricorsione. Controlla le risposte, il flag di autorità, il TTL di `www`, il SOA e un nome che non esiste. Poi controlla che `auth` rifiuti di cercare i nomi degli altri e che `cli` trovi `www.azienda.lab` attraverso il risolutore.

**Verifica.** `sudo ../../../verifica.sh 15 1 2`

<details><summary>Indizio 1</summary>

Due file: la configurazione di named e la zona. Quali parti della configurazione ti servono, fra quelle descritte in `man named.conf`? E prima di accendere, cosa dicono `named-checkconf` e `named-checkzone`?

</details>

<details><summary>Indizio 2</summary>

named è partito? Se no, perché: cosa scrive se lo lanci in primo piano, con i messaggi a schermo? Cerca in `man named` le opzioni per restare in primo piano e per stampare i messaggi.

</details>

<details><summary>Indizio 3</summary>

La risposta c'è, ma senza il flag `aa`? Il server crede di essere autoritativo per quella zona, cioè ha caricato la zona? Cosa dice quando parte?

</details>

**Dopo.** Cambia l'indirizzo di `www` e fai rileggere la zona a named: cosa vede subito `auth`, e cosa vede `cli` attraverso il risolutore? Perché? A cosa serve il numero di serie, se qui non c'è un server secondario? Cosa risponderebbe un server con la ricorsione accesa a chiunque gli chieda un nome qualsiasi, e perché è pericoloso?

---

## Diario

Domande numerate, risposte e correzioni di questa lezione.


---

↑ [Modulo 15](README.md) · → [Lezione 2](l2-ricorsioneECache.md)
