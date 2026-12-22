# Reti 22 — Sicurezza di rete

Il ripasso della Tappa 1 visto da chi attacca: ARP falsi, server DHCP abusivi, risposte DNS contraffatte, scansioni di porte, SYN flood. Ogni attacco si fa solo nel lab chiuso, poi si costruisce la difesa e il correttore ripete l'attacco per vedere se fallisce. Chiude il modulo un IDS (sistema di rilevamento) che vede gli attacchi. Tappa 2, circa 8 ore.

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

| Lezione | Il caso pratico | Problemi | Forme | Tempo | Stato |
|---|---|---|---|---|---|
| [1 — Attacchi allo strato 2](l1-attacchiAlloStrato2.md) | ARP falsi e DHCP abusivo, poi le difese sullo switch (come la *Dynamic ARP Inspection* e il *DHCP snooping*) | 0-2 | Previsioni, Attacco e difesa | 2,5 h | — |
| [2 — Servizi esposti, SYN flood e DNS falso](l2-serviziFloodEDns.md) | Una scansione e un Redis aperto, il SYN flood e le connessioni tenute ferme, una risposta DNS falsa in una cattura | 0-3 | Previsioni, Attacco e difesa, Risposte | 3 h | — |
| [3 — Vedere gli attacchi](l3-vedere.md) | Suricata al lavoro, le regole per gli attacchi della lezione 2, l'IDS del collega | 0-2 | Previsioni, Costruisci, Guasto multiplo | 2,5 h | — |

Gli attacchi sono programmi del kit (`dati/attacco.sh`) e girano solo nei namespace del lab. Zero trust e NetworkPolicy, previsti all'inizio per questo modulo, sono nel modulo 20 (lezione 3) e nel modulo 16 (mTLS): qui tornano nelle domande del «Dopo».

## La teoria

Andrà nel capitolo 62, *Sicurezza di rete (DevSecOps)*, nella Parte II del libro (da scrivere, vedi l'[indice del libro](../../../../docs/libro/README.md)).

---

← [Modulo 21](../21-retiCloud/README.md) · ↑ [Il percorso](../00-percorso.md) · → [Modulo 23](../23-automazione/README.md)
