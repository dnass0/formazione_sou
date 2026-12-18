# Reti 22 — Sicurezza di rete

Il ripasso della Tappa 1 visto da chi attacca: ARP falsi, server DHCP abusivi, risposte DNS contraffatte, scansioni di porte, SYN flood. Ogni attacco si fa solo nel lab chiuso, poi si costruisce la difesa e il correttore ripete l'attacco per vedere se fallisce. Chiudono il modulo gli IDS (sistemi di rilevamento), le NetworkPolicy e l'idea di zero trust. Tappa 2, circa 8 ore.

## La rete

```text
  +----------+        +----+        +---------+
  | vittima  |--------| sw |--------| gateway |
  +----------+        +-+--+        +---------+
                        |
                  +-----+-----+
                  | attaccante|   ARP falsi, DHCP abusivo, DNS contraffatto
                  +-----------+   (solo dentro i namespace del lab)
```

## Le lezioni

Le lezioni di questo modulo sono previste e verranno scritte, collaudate e aggiunte al kit dopo la Tappa 1. Ognuna avrà da 3 a 6 problemi.

| Lezione | Il caso pratico | Forme previste | Tempo | Stato |
|---|---|---|---|---|
| 1 — Attacchi allo strato 2 | ARP falsi e DHCP abusivo, poi le difese | Attacco e difesa | — | — |
| 2 — Attacchi a nomi e trasporto | DNS contraffatto, scansioni, SYN flood | Attacco e difesa | — | — |
| 3 — Vedere e chiudere | Un IDS che se ne accorge, zero trust con le NetworkPolicy | Costruisci, Guasto multiplo | — | — |

## La teoria

Andrà nel capitolo 62, *Sicurezza di rete (DevSecOps)*, nella Parte II del libro (da scrivere, vedi l'[indice del libro](../../../../docs/libro/README.md)).

---

← [Modulo 21](../21-retiCloud/README.md) · ↑ [Il percorso](../00-percorso.md) · → [Modulo 23](../23-automazione/README.md)
