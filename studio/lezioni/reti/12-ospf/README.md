# Reti 12 — OSPF

Le rotte scritte a mano non bastano quando i router sono tanti e i collegamenti cadono. OSPF (*Open Shortest Path First*) fa scoprire ai router la mappa della rete e calcolare da soli le strade più corte. Si usa FRRouting dentro i namespace, poi in containerlab. Tappa 2, circa 5 ore.

## La rete

```text
      +----+   costo 10   +----+
      | r1 |--------------| r2 |
      +----+              +----+
     10 |    \  costo 50     | 10
      +----+   \          +----+
      | r3 |----+---------| r4 |    area 0
      +----+   costo 10   +----+
```

## Le lezioni

Le lezioni di questo modulo sono previste e verranno scritte, collaudate e aggiunte al kit dopo la Tappa 1. Ognuna avrà da 3 a 6 problemi.

| Lezione | Il caso pratico | Forme previste | Tempo | Stato |
|---|---|---|---|---|
| 1 — I vicini | Due router che si riconoscono: Hello, adiacenze, stati | Previsione del filo, Costruisci | — | — |
| 2 — La strada più corta | Costi, rotte calcolate, un collegamento che cade | Costruisci, Guasto | — | — |
| 3 — Aree e annunci | Più aree, rotte riassunte, una rotta di default annunciata | Costruisci, Guasto multiplo | — | — |

## La teoria

Andrà nel capitolo 52, *OSPF*, nella Parte II del libro (da scrivere, vedi l'[indice del libro](../../../../docs/libro/README.md)).

---

← [Modulo 11](../11-mtuOverlay/README.md) · ↑ [Il percorso](../00-percorso.md) · → [Modulo 13](../13-bgp/README.md)
