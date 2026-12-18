# Reti 10 — VLAN, bonding e STP

Una rete fisica, molte reti logiche: le VLAN 802.1Q separano il traffico sullo stesso cavo, il bonding (LACP) unisce più cavi in uno, STP impedisce che un anello di switch faccia girare i frame per sempre. Si lavora con bridge Linux consapevoli delle VLAN, prima nei namespace e poi con containerlab. Tappa 2, circa 5 ore.

## La rete

```text
      VLAN 10           VLAN 20
 +----+  +----+    +----+  +----+
 | a1 |  | b1 |    | a2 |  | b2 |
 +-+--+  +-+--+    +-+--+  +-+--+
   |  accesso |       |  accesso|
 +-+----------+-+  +--+---------+--+
 |     sw1      |==|      sw2      |   trunk 802.1Q (bond LACP di due cavi)
 +------+-------+  +-------+-------+
        \                  /
         +------ sw3 -----+            anello: STP ne blocca una porta
```

## Le lezioni

Le lezioni di questo modulo sono previste e verranno scritte, collaudate e aggiunte al kit dopo la Tappa 1. Ognuna avrà da 3 a 6 problemi.

| Lezione | Il caso pratico | Forme previste | Tempo | Stato |
|---|---|---|---|---|
| 1 — Le VLAN | Due reti sullo stesso switch, un trunk fra due switch, il frame con l'etichetta letto byte per byte | Costruisci, Byte a byte (802.1Q) | — | — |
| 2 — Bonding e LACP | Due cavi che diventano uno, e il traffico che sopravvive al taglio di un cavo | Costruisci, Guasto | — | — |
| 3 — STP | L'anello che fa crollare la rete e il protocollo che lo spezza | Previsione del filo (BPDU), Guasto multiplo | — | — |

## La teoria

Andrà nel capitolo 50, *VLAN, bonding e STP*, nella Parte II del libro (da scrivere, vedi l'[indice del libro](../../../../docs/libro/README.md)).

---

← [Modulo 09](../09-reteSuRhel/README.md) · ↑ [Il percorso](../00-percorso.md) · → [Modulo 11](../11-mtuOverlay/README.md)
