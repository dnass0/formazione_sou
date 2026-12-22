---
tags:
  - lezione
  - reti
aliases:
  - Reti 22.3 — Vedere gli attacchi
---
# Reti 22.3 — Vedere gli attacchi

Le difese delle lezioni 1 e 2 fermano gli attacchi che conosci. Per accorgerti di quelli in corso, e di quelli che le difese non fermano, serve qualcuno che guardi il traffico: un **IDS** (*Intrusion Detection System*, «sistema di rilevamento delle intrusioni»). Qui usi Suricata, il più diffuso fra quelli liberi: lo vedi al lavoro, gli scrivi le regole per gli attacchi della lezione 2 e ripari quello di un collega.

```sh
cd ~/formazione_sou/studio/lab/reti
sudo ./prepara.sh 22 3 && cd palestra/m22/l3
cat dati/variante.txt
```

> [!info] Le ipotesi di tutta la lezione
> - Hai fatto la lezione 2: la rete è la sua DMZ, con gli stessi servizi (`dati/rete.sh`) e gli stessi attacchi (`dati/attacco.sh`).
> - **Suricata** (pacchetto `suricata`, dal provisioning) gira in `gw`, sull'interfaccia `inet`: vede tutto ciò che entra nella DMZ da internet. Il kit lo accende con la configurazione di sistema (`/etc/suricata/suricata.yaml`), le regole di un file solo, la rete da proteggere (`HOME_NET`) data a mano e i registri in `/run/lab-ids/log/`. Le **allerte** finiscono in `eve.json`, un oggetto JSON per riga.
> - **Le regole di Suricata** hanno la forma `azione protocollo sorgente porta -> destinazione porta (opzioni;)`: per esempio `alert tcp $EXTERNAL_NET any -> $HOME_NET 22 (msg:"..."; flags:S; sid:1000; rev:1;)`. `$HOME_NET` è la rete da proteggere, `$EXTERNAL_NET` tutto il resto; `sid` è il numero della regola, che compare nell'allerta. La documentazione è su docs.suricata.io (*Rules*); `suricata -T` controlla un file di regole senza accendere niente.

## La mappa

| # | Problema | Tipo | Stato |
|---|---|---|---|
| 0 | Previsioni — un IDS al lavoro | Previsioni | — |
| 1 | `regole.rules` — tre attacchi da vedere | Costruisci | — |
| 2 | L'IDS del collega (due guasti) | Guasto | — |

---

## Problema 0 — Previsioni

**Situazione.** Accendi la rete delle Previsioni con il comando di `dati/variante.txt`: la DMZ, con Suricata in `gw` e la regola d'esempio di `dati/esempio.rules`, che si accorge di chi chiede la pagina `/admin`.

> [!info] Il contesto
> **Lo scenario.** Un IDS guarda una copia del traffico e manda un'allerta per ciò che corrisponde a una regola; non blocca niente (quando blocca si chiama IPS, *Intrusion Prevention System*). Le allerte finiscono in un sistema che le raccoglie (un SIEM, *Security Information and Event Management*), dove qualcuno le guarda.
> - **Regole a firma** e **soglie**: una regola può cercare un contenuto preciso (una firma), oppure contare eventi (per esempio «più di N SYN da una sorgente in M secondi»).
> - **Falsi positivi**: allerte per traffico normale. Un IDS che grida sempre non lo ascolta più nessuno.
>
> **Perché conta.** Le difese tengono fuori ciò che conosci; l'IDS ti dice cosa sta succedendo, anche quando una difesa manca o è sbagliata.

**Compito.** Per ogni riga scrivi **prima** cosa ti aspetti, poi lanciala.

```sh
cat dati/esempio.rules                                         # cosa cerca la regola, e dove?
sudo ip netns exec cli curl -s http://192.0.2.10:443/          # una richiesta normale
sudo ip netns exec attaccante curl -s http://192.0.2.10:443/admin
sleep 3; sudo grep '"event_type":"alert"' /run/lab-ids/log/eve.json | python3 -m json.tool --json-lines | grep -E 'signature|src_ip|dest_ip'
                                                               # quante allerte, per chi?
sudo grep -o '"event_type":"[a-z]*"' /run/lab-ids/log/eve.json | sort | uniq -c   # cos'altro scrive Suricata in eve.json?
sudo bash dati/attacco.sh scansione 192.0.2.10                 # e una scansione, con questa regola sola?
```

**Verifica.** A mano, con Claude.

**Dopo.** Perché la richiesta di `cli` non ha dato allerte e quella di `attaccante` sì, anche se il server ha risposto a tutte e due allo stesso modo? Perché la scansione non dà allerte? Cosa vede Suricata del contenuto se il sito parla HTTPS (modulo 16)?

---

## Problema 1 — `regole.rules`: tre attacchi da vedere

**Situazione.** L'IDS deve accorgersi dei tre attacchi della lezione 2, senza allarmarsi per il traffico normale.

> [!info] Il contesto
> **Lo scenario.** Ogni IDS arriva con migliaia di regole pronte; quelle scritte da chi conosce la propria rete sono le più utili, perché sanno cosa è normale lì.
> - **Le soglie in Suricata**: l'opzione `detection_filter` fa scattare una regola solo dopo un certo numero di corrispondenze in un certo tempo, contate per sorgente o per destinazione.
>
> **Perché conta.** Una scansione e un flood si riconoscono dal numero, non da un singolo pacchetto: senza soglie, o non li vedi, o vedi un'allerta per ogni pacchetto normale.

**Compito.** In `regole.rules` scrivi tre regole di allerta:

- `sid:1000001`: una scansione delle porte, cioè più di 20 SYN in 5 secondi dalla stessa sorgente di internet verso la DMZ;
- `sid:1000002`: un tentativo di collegarsi a Redis (la 6379) da internet;
- `sid:1000003`: un SYN flood sul sito, cioè più di 500 SYN in 2 secondi verso la 443 dello stesso server, da qualunque sorgente.

Il correttore controlla il file con `suricata -T`, accende la DMZ e Suricata con le tue regole, fa il traffico normale (cinque visite di `cli` al sito, tre letture delle metriche da `mon`), poi la scansione, una lettura di Redis e due secondi di SYN flood da `attaccante`. Nelle allerte devono esserci le tre regole, con le sorgenti e le destinazioni giuste, e nessuna allerta con sorgente `cli` o `mon`.

**Verifica.** `sudo ../../../verifica.sh 22 3 1`

<details><summary>Indizio 1</summary>

Comincia dalla regola di Redis, la più semplice: un pacchetto con il flag SYN, da fuori, verso quella porta. Poi le due con le soglie: cosa conta ognuna, e per chi?

</details>

<details><summary>Indizio 2</summary>

`suricata -T` rifiuta il file? Ogni opzione finisce con il punto e virgola, e ogni regola ha `sid` e `rev`. Le variabili come `$HOME_NET` si scrivono così, con il dollaro.

</details>

**Dopo.** La scansione fa scattare anche la regola di Redis: è un errore? Con le sorgenti false del flood, a chi daresti la colpa leggendo le allerte? Come farebbe un attaccante paziente a passare sotto le tue soglie?

---

## Problema 2 — L'IDS del collega

**Situazione.** Accendi la rete del guasto con il comando di `dati/variante.txt`: il Suricata di un collega, con le regole in `/run/lab-ids/regole.rules` e le impostazioni con cui il kit lo accende in `/run/lab-ids/ids.conf` (la rete da proteggere, l'interfaccia, il file delle regole). Doveva vedere i tre attacchi del problema 1, ma tace. Sono cambiate **due** cose.

> [!info] Il contesto
> **Lo scenario.** Un IDS che tace è il guasto più pericoloso: sembra che vada tutto bene. Per questo si prova con attacchi finti, a intervalli, e si controlla che le allerte arrivino.
>
> **Perché conta.** Chi ripara un IDS deve chiedersi tre cose: vede il traffico? Sa cosa proteggere? Le regole corrispondono a ciò che passa davvero?

**Compito.**

1. Trova le due cose cambiate e scrivile in `risposte.txt` con la chiave `cause:`, separate da uno spazio. Scegli fra:
   - `home`: la rete da proteggere non è la DMZ;
   - `interfaccia`: Suricata guarda un'interfaccia da cui il traffico non passa;
   - `soglia`: la soglia della scansione è troppo alta per vederla;
   - `redis`: la regola di Redis guarda la porta sbagliata.
2. Riparale sul posto: correggi `/run/lab-ids/ids.conf` e `/run/lab-ids/regole.rules`, poi `sudo bash dati/ids.sh spegni` e `sudo bash dati/ids.sh accendi`, senza rifare la rete.

Il correttore controlla le cause e che la rete sia ancora quella del kit, poi riaccende Suricata con `/run/lab-ids/ids.conf` e rifà le prove del problema 1.

**Verifica.** `sudo ../../../verifica.sh 22 3 2`

<details><summary>Indizio 1</summary>

Prima di tutto: Suricata vede pacchetti? `eve.json` ha righe di tipo `flow`, e da quali indirizzi? Poi le regole, una per una, confrontate con il traffico che dovrebbero vedere.

</details>

**Dopo.** Come ti accorgeresti, in produzione, che un IDS ha smesso di vedere il traffico? Cosa aggiungeresti alla configurazione per saperlo prima che serva? L'idea di *zero trust* («fiducia zero») è non fidarsi di nessuno solo perché sta dentro la rete: quali attacchi di questo modulo vengono da dentro, e quali difese dei moduli 16 (mTLS) e 20 (NetworkPolicy) li fermerebbero anche se l'attaccante fosse già nella LAN?

---

## Diario

Domande numerate, risposte e correzioni di questa lezione.


---

← [Lezione 2](l2-serviziFloodEDns.md) · ↑ [Modulo 22](README.md) · → [Modulo 23](../23-automazione/README.md)
