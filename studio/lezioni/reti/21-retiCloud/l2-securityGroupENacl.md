---
tags:
  - lezione
  - reti
aliases:
  - Reti 21.2 — Security group e NACL
---
# Reti 21.2 — Security group e NACL

In un VPC ci sono due firewall diversi: il **security group**, attaccato a ogni istanza, che ricorda le connessioni, e la **NACL**, attaccata a ogni sottorete, che non ricorda niente e guarda ogni pacchetto da solo. Qui li ricostruisci con nftables sul VPC della lezione 1, leggi una NACL come la mostra la console di AWS e ripari i filtri di un collega.

```sh
cd ~/formazione_sou/studio/lab/reti
sudo ./prepara.sh 21 2 && cd palestra/m21/l2
cat dati/variante.txt
```

> [!info] Le ipotesi di tutta la lezione
> - Hai fatto la lezione 1 e il modulo 14 (nftables e conntrack).
> - La rete è il VPC della lezione 1, con i servizi accesi: `web` risponde sulle porte 80, 22 e 2222, `db` sulla 5432, il sito `203.0.113.80` sulle 80, 443 e 8080. Su internet, oltre all'utente dell'ufficio (`203.0.113.50`), c'è `altro` (`203.0.113.160`). `bash dati/vpc.sh` costruisce tutto questo: non è la tua parte.
> - **Security group**, nel lab: una tabella nftables nel namespace dell'istanza, con una catena sul gancio *input*. In AWS ha solo regole che permettono, e tutto il resto è negato; l'uscita, di partenza, è tutta permessa.
> - **NACL** (*Network Access Control List*), nel lab: una catena senza stato sul gancio *forward* del router del VPC, per i pacchetti che entrano nella sottorete privata e per quelli che ne escono. In AWS ha regole numerate, che permettono o negano, lette in ordine dal numero più basso: decide la prima che corrisponde; in fondo c'è sempre una regola `*` che nega tutto.

## La mappa

| # | Problema | Tipo | Stato |
|---|---|---|---|
| 0 | Previsioni — con stato e senza stato | Previsioni | — |
| 1 | `p1.sh` — i filtri del VPC | Costruisci | — |
| 2 | `risposte.txt` — una NACL da leggere | Risposte | — |
| 3 | I filtri del collega (due guasti) | Guasto | — |

---

## Problema 0 — Previsioni

**Situazione.** Accendi la rete delle Previsioni con il comando di `dati/variante.txt`: il VPC con i security group di `web` e di `db` e la NACL della sottorete privata. Al posto di `X` ed `EIPW` metti i valori della variante.

> [!info] Il contesto
> **Lo scenario.** «Il database non esce per gli aggiornamenti, ma la regola in uscita c'è»: è il guasto più comune con le NACL, e nasce dal fatto che non ricordano le connessioni.
> - **Con stato** (*stateful*): il filtro ricorda le connessioni aperte (conntrack, modulo 14), e le risposte passano da sole.
> - **Senza stato** (*stateless*): ogni pacchetto è giudicato da solo, anche la risposta. Una risposta torna verso la **porta effimera** (*ephemeral port*) che il client ha scelto all'apertura, di solito fra 1024 e 65535: per farla passare serve una regola apposta.
>
> **Perché conta.** Il security group protegge le istanze una per una, la NACL fa da secondo muro per tutta la sottorete. Chi li confonde apre troppo o chiude le risposte.

**Compito.** Per ogni riga scrivi **prima** cosa ti aspetti, poi lanciala.

```sh
sudo ip netns exec web nft list ruleset                       # il security group di web: cosa entra?
sudo ip netns exec vpc nft list ruleset                       # la NACL della sottorete privata, nei due versi
sudo ip netns exec utente curl -s -m 3 http://EIPW:22/        # l'ufficio sulla 22 di web?
sudo ip netns exec altro curl -s -m 3 http://EIPW:22/         # e altro?
sudo ip netns exec web curl -s -m 3 http://10.X.2.10:5432/    # web verso il database
sudo ip netns exec natgw curl -s -m 3 http://10.X.2.10:5432/  # e il NAT gateway?
sudo ip netns exec db curl -s -m 3 http://203.0.113.80:443/   # db esce sulla 443?
sudo ip netns exec db curl -s -m 3 http://203.0.113.80:8080/  # e sulla 8080?
```

**Verifica.** A mano, con Claude.

**Dopo.** Il NAT gateway sta nella sottorete pubblica, che la NACL lascia entrare sulla 5432: chi lo ferma? Nella NACL, a cosa serve la regola sulle porte 1024-65535 in entrata, se nessuno apre connessioni verso `db` su quelle porte? E quella in uscita verso la sottorete pubblica?

---

## Problema 1 — `p1.sh`: i filtri del VPC

**Situazione.** Il VPC della lezione 1 va protetto: `web` è il sito pubblico, `db` il suo database, la sottorete privata non deve parlare con internet se non per gli aggiornamenti.

> [!info] Il contesto
> **Lo scenario.** È la protezione minima che chiede ogni revisione di sicurezza in AWS: security group stretti per ogni istanza, e una NACL sulla sottorete dei dati.
> - **Un security group come sorgente**: in AWS una regola può dire «da chi ha il security group di web», invece di un indirizzo. Nel lab, con una sola istanza per gruppo, vuol dire «dall'indirizzo di `web`».
>
> **Perché conta.** Un security group aperto a tutti sulla 22 è la prima cosa che un attaccante cerca; una NACL che dimentica le risposte ferma il servizio alla prima prova.

**Compito.** `p1.sh` lancia `bash dati/vpc.sh` e poi scrive:

- il security group di `web`: entrano le connessioni alla 80 da chiunque e alla 22 solo dall'ufficio (`203.0.113.50`), le risposte alle connessioni che `web` apre, e niente altro;
- il security group di `db`: entrano le connessioni alla 5432 solo da `web`, le risposte alle connessioni che `db` apre, e niente altro;
- la NACL della sottorete privata, **senza usare lo stato delle connessioni**: in entrata, la 5432 dalla sottorete pubblica e le risposte che tornano a `db`; in uscita, le connessioni di `db` alle porte 80 e 443 e le sue risposte verso la sottorete pubblica; tutto il resto negato, nei due versi.

Il correttore controlla che nel router del VPC nessuna regola usi lo stato delle connessioni, poi prova dieci collegamenti: l'utente e `altro` verso la 80 di `web`; l'utente sulla 22 sì e `altro` no; nessuno sulla 2222; `web` verso il sito; `web` verso `db` sì e il NAT gateway no; `db` verso il sito sulla 443 sì e sulla 8080 no.

**Verifica.** `sudo ../../../verifica.sh 21 2 1`

<details><summary>Indizio 1</summary>

Comincia dai security group, senza NACL: le prove su `web` e `db` passano? Poi aggiungi la NACL un verso alla volta, e rifai le prove dopo ogni regola.

</details>

<details><summary>Indizio 2</summary>

`db` apre una connessione verso la 443 del sito: quali pacchetti attraversano la NACL, in quale verso, con quali porte di sorgente e di destinazione? E quando è `web` ad aprire una connessione verso `db`?

</details>

**Dopo.** Perché in AWS si mettono le regole più strette nei security group e quelle più larghe nelle NACL, e non il contrario? Cosa cambierebbe nella NACL se `db` dovesse ricevere anche le connessioni di un'altra sottorete?

---

## Problema 2 — Una NACL da leggere

**Situazione.** `dati/nacl.txt` è la NACL in entrata di una sottorete, come la mostra la console di AWS. L'ufficio ha gli indirizzi `203.0.113.0/26`; `altro` è `203.0.113.160`. Prima di applicarla, rispondi.

> [!info] Il contesto
> **Lo scenario.** È la domanda più classica degli esami di AWS, e anche delle revisioni: «questa connessione passa? Quale regola decide?».
>
> **Perché conta.** In una NACL l'ordine conta: una regola giusta con il numero sbagliato non vale niente.

**Compito.** In `risposte.txt`, una riga per chiave:

```text
regola_per_ssh_dall_ufficio: ...
esito_ssh_dall_ufficio: ...
regola_per_ssh_da_altro: ...
regola_per_la_risposta_di_un_server_web_esterno: ...
serve_una_regola_in_uscita_per_le_risposte: ...
```

- `regola_per_ssh_dall_ufficio`: il numero della regola che decide per un pacchetto TCP verso la porta 22 che arriva da `203.0.113.50`;
- `esito_ssh_dall_ufficio`: `allow` o `deny`;
- `regola_per_ssh_da_altro`: il numero della regola che decide per lo stesso pacchetto se arriva da `203.0.113.160`;
- `regola_per_la_risposta_di_un_server_web_esterno`: un'istanza della sottorete ha aperto una connessione verso la porta 80 di un server su internet; il numero della regola che decide per i pacchetti della risposta;
- `serve_una_regola_in_uscita_per_le_risposte`: per far uscire le risposte di un servizio della sottorete, serve una regola anche nella NACL in uscita? `si` o `no`.

**Verifica.** `sudo ../../../verifica.sh 21 2 2`

<details><summary>Indizio 1</summary>

Una regola di NACL guarda la porta di destinazione del pacchetto. Che porta di destinazione ha la risposta di un server web?

</details>

**Dopo.** Se la regola dell'ufficio avesse il numero 100 e quella che nega a tutti il 90, cosa cambierebbe? Perché le regole si numerano a passi di 10?

---

## Problema 3 — I filtri del collega

**Situazione.** Accendi la rete del guasto con il comando di `dati/variante.txt`: il VPC con i security group e la NACL di un collega, che dovevano fare come i tuoi del problema 1. Qualcosa non passa. Sono cambiate **due** cose.

> [!info] Il contesto
> **Lo scenario.** «Da quando abbiamo stretto i filtri, il sito non legge il database e il database non si aggiorna»: due regole sbagliate, in due posti diversi.
>
> **Perché conta.** Con due firewall in serie, per ogni collegamento che non passa bisogna chiedersi quale dei due lo ferma, e in quale verso.

**Compito.**

1. Trova le due cose cambiate e scrivile in `risposte.txt` con la chiave `cause:`, separate da uno spazio. Scegli fra:
   - `ritorno`: la NACL non lascia entrare nella sottorete privata le risposte alle connessioni di `db`;
   - `uscita`: la NACL non lascia uscire dalla sottorete privata le risposte di `db` verso la sottorete pubblica;
   - `stato`: un security group non lascia entrare le risposte alle connessioni che la sua istanza apre;
   - `sorgente`: il security group di `db` accetta la 5432 dall'istanza sbagliata.
2. Riparale sul posto, senza rifare la rete.

Il correttore controlla le cause e che la rete sia ancora quella del kit, poi prova i dieci collegamenti del problema 1.

**Verifica.** `sudo ../../../verifica.sh 21 2 3`

<details><summary>Indizio 1</summary>

Prova i dieci collegamenti del problema 1. Per ognuno che non passa: il SYN arriva? E il SYN-ACK torna? Una cattura sulla scheda di `db`, o i contatori delle regole (`nft list ruleset` mostra i pacchetti di una regola se ha un contatore), dicono dove si ferma.

</details>

**Dopo.** Quale dei quattro guasti, in AWS, si vedrebbe nei flow log come un pacchetto accettato in un verso e rifiutato nell'altro?

---

## Diario

Domande numerate, risposte e correzioni di questa lezione.


---

← [Lezione 1](l1-unVpcFattoInCasa.md) · ↑ [Modulo 21](README.md) · → [Lezione 3](l3-awsVero.md)
