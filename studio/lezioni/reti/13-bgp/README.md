# Reti 13 — BGP

Il protocollo che tiene insieme internet: BGP (*Border Gateway Protocol*) scambia rotte fra reti di organizzazioni diverse (sistemi autonomi) secondo politiche, non secondo il costo. Si incontra nel cloud (VPN e collegamenti dedicati verso AWS), nei data center e in Kubernetes (Calico, MetalLB). FRRouting nei namespace. Tappa 2, circa 5 ore.

## La rete

```text
   AS 64500             AS 64510             AS 64520
  +-------+   eBGP    +---------+   eBGP   +-------+
  | isp-a |-----------| azienda |----------| isp-b |
  +-------+           +---------+          +-------+
   annuncia            sceglie per          annuncia
   0.0.0.0/0           politica             0.0.0.0/0
```

## Le lezioni

Le lezioni di questo modulo sono previste e verranno scritte, collaudate e aggiunte al kit dopo la Tappa 1. Ognuna avrà da 3 a 6 problemi.

| Lezione | Il caso pratico | Forme previste | Tempo | Stato |
|---|---|---|---|---|
| 1 — La sessione | Due sistemi autonomi che si parlano: OPEN, KEEPALIVE, UPDATE | Previsione del filo, Costruisci | — | — |
| 2 — Le politiche | Due fornitori, una strada preferita, filtri sugli annunci | Costruisci, Guasto | — | — |
| 3 — Quando va storto | Annunci sbagliati, sessioni che cadono, una rotta dirottata | Guasto multiplo | — | — |

## La teoria

Andrà nel capitolo 53, *BGP*, nella Parte II del libro (da scrivere, vedi l'[indice del libro](../../../../docs/libro/README.md)).

---

← [Modulo 12](../12-ospf/README.md) · ↑ [Il percorso](../00-percorso.md) · → [Modulo 14](../14-nftablesConntrack/README.md)
