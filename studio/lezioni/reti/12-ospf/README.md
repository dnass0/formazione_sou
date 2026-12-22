# Reti 12 — OSPF

Le rotte scritte a mano non bastano quando i router sono tanti e i collegamenti cadono. OSPF (*Open Shortest Path First*) fa scoprire ai router la mappa della rete e calcolare da soli le strade più corte. Si usa FRRouting dentro i namespace della VM «reti». Tappa 2, circa 5 ore.

## La rete

```text
                    costo 10
            r1 ------------------ r2
            |  \                   |
            |     \  costo 50      |
   costo 10 |        \             | costo 10
            |           \          |
            r3 ------------------ r4      area 0
                    costo 10
```

## Le lezioni

| Lezione | Il caso pratico | Problemi | Forme | Tempo | Stato |
|---|---|---|---|---|---|
| [1 — I vicini](l1-iVicini.md) | Due router che si riconoscono, gli Hello su un cavo comune, il DR scelto da te, i vicini che non si parlano | 0-3 | Previsioni, Previsione del filo, Costruisci, Guasto multiplo | 2 h | — |
| [2 — La strada più corta](l2-laStradaPiuCorta.md) | Le rotte quando un cavo cade, le strade previste su carta, i costi scelti da te, il traffico che sbaglia strada | 0-3 | Previsioni, Risposte, Costruisci, Guasto multiplo | 1,5 h | — |
| [3 — Aree e annunci](l3-areeEAnnunci.md) | Gli annunci di due aree, il riassunto, la rotta di default verso internet, aree e annunci sbagliati | 0-3 | Previsioni, Costruisci, Guasto multiplo | 1,5 h | — |

I router sono namespace della VM «reti», con FRRouting acceso dal kit (`frr.sh`).

## La teoria

Andrà nel capitolo 52, *OSPF*, nella Parte II del libro (da scrivere, vedi l'[indice del libro](../../../../docs/libro/README.md)).

---

← [Modulo 11](../11-mtuOverlay/README.md) · ↑ [Il percorso](../00-percorso.md) · → [Modulo 13](../13-bgp/README.md)
