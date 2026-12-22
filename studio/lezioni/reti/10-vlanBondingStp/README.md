# Reti 10 — VLAN, bonding e STP

Una rete fisica, molte reti logiche: le VLAN 802.1Q separano il traffico sullo stesso cavo, il bonding (LACP) unisce più cavi in uno, STP impedisce che un anello di switch faccia girare i frame per sempre. Si lavora con i ponti del kernel Linux, nei namespace della VM «reti». Tappa 2, circa 5 ore.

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

| Lezione | Il caso pratico | Problemi | Forme | Tempo | Stato |
|---|---|---|---|---|---|
| [1 — Le VLAN](l1-leVlan.md) | Due reti sullo stesso switch, un trunk fra due switch, l'etichetta byte a byte, un router con un cavo solo | 0-4 | Previsioni, Costruisci, Byte a byte | 2 h | — |
| [2 — Bonding e LACP](l2-bondingLacp.md) | Il server che sopravvive al cavo staccato, due cavi usati insieme, una rete con più guasti | 0-3 | Previsioni, Costruisci, Guasto multiplo | 1,5 h | — |
| [3 — STP](l3-stp.md) | La tempesta, l'anello con la radice scelta da te, i messaggi su ogni cavo, STP che ha deciso male | 0-3 | Previsioni, Costruisci, Previsione del filo, Guasto multiplo | 1,5 h | — |

Si lavora ancora nei namespace della VM «reti»: il ponte del kernel Linux sa fare VLAN (con il filtro VLAN), bonding e STP 802.1D. Anche nei moduli 12 e 13 i router restano namespace, con FRRouting acceso dal kit.

## La teoria

Andrà nel capitolo 50, *VLAN, bonding e STP*, nella Parte II del libro (da scrivere, vedi l'[indice del libro](../../../../docs/libro/README.md)).

---

← [Modulo 09](../09-reteSuRhel/README.md) · ↑ [Il percorso](../00-percorso.md) · → [Modulo 11](../11-mtuOverlay/README.md)
