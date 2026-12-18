# Reti 21 — Reti cloud

Un VPC (*Virtual Private Cloud*) è una rete come quelle del lab, con nomi diversi: sottoreti, tabelle di instradamento, internet gateway, NAT gateway, security group. Prima lo ricostruisci con i namespace, poi l'ultimo problema lo fai su AWS vero, descritto in Terraform, con un allarme di spesa e `terraform destroy` alla fine. Tappa 2, circa 6 ore.

## La rete

```text
  VPC 10.0.0.0/16
 +--------------------------------------------------------------+
 |  sottorete pubblica 10.0.1.0/24     sottorete privata 10.0.2.0/24
 |   +-------+   +-------------+        +-------+               |
 |   | web   |   | NAT gateway |<-------| db    |               |
 |   +---+---+   +------+------+        +-------+               |
 |       |              |                                       |
 +-------+--------------+---------------------------------------+
         internet gateway --> internet
```

## Il piano gratuito di AWS

Condizioni controllate sul sito di AWS il 18/12/2026, da ricontrollare prima della lezione 3: i conti nuovi (aperti dopo il 15 luglio 2025) scelgono fra un piano *Free* e uno *Paid*; ricevono 100 USD di crediti all'apertura e fino ad altri 100 completando alcune attività; il piano *Free* dura sei mesi o finché finiscono i crediti, non addebita nulla ed esclude i servizi che consumerebbero i crediti troppo in fretta. Alla scadenza il conto si chiude se non passi al piano a pagamento. Il problema su AWS vero si fa con un allarme di spesa (*budget*) impostato prima di creare qualsiasi risorsa, e finisce sempre con `terraform destroy`. Fonti: [AWS Free Tier](https://aws.amazon.com/free/), [FAQ](https://aws.amazon.com/free/faqs/), [Choosing an AWS Free Tier plan](https://docs.aws.amazon.com/awsaccountbilling/latest/aboutv2/free-tier-plans.html).

## Le lezioni

Le lezioni di questo modulo sono previste e verranno scritte, collaudate e aggiunte al kit dopo la Tappa 1. Ognuna avrà da 3 a 6 problemi.

| Lezione | Il caso pratico | Forme previste | Tempo | Stato |
|---|---|---|---|---|
| 1 — Un VPC fatto in casa | Sottoreti pubbliche e private, gateway e tabelle con i namespace | Costruisci, Guasto | — | — |
| 2 — Security group e NACL | Filtri con stato e senza stato, ricostruiti con nftables | Costruisci, Risposte | — | — |
| 3 — AWS vero | Lo stesso VPC in Terraform, controllato con la CLI di AWS, poi distrutto | Costruisci (Terraform) | — | — |

## La teoria

Andrà nel capitolo 61, *Reti cloud*, nella Parte II del libro (da scrivere, vedi l'[indice del libro](../../../../docs/libro/README.md)).

---

← [Modulo 20](../20-containerKubernetes/README.md) · ↑ [Il percorso](../00-percorso.md) · → [Modulo 22](../22-sicurezza/README.md)
