# Reti 13 — BGP

Il protocollo che tiene insieme internet: BGP (*Border Gateway Protocol*) scambia rotte fra reti di organizzazioni diverse (sistemi autonomi) secondo politiche, non secondo il costo. Si incontra nel cloud (VPN e collegamenti dedicati verso AWS), nei data center e in Kubernetes (Calico, MetalLB). FRRouting nei namespace della VM «reti». Tappa 2, circa 5 ore.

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

| Lezione | Il caso pratico | Problemi | Forme | Tempo | Stato |
|---|---|---|---|---|---|
| [1 — La sessione](l1-laSessione.md) | La prima sessione, i messaggi fra due AS, tre organizzazioni in fila, le sessioni che non si aprono | 0-3 | Previsioni, Previsione del filo, Costruisci, Guasto multiplo | 2 h | — |
| [2 — Le politiche](l2-lePolitiche.md) | Due fornitori senza politiche, l'uscita preferita e niente transito, l'entrata preferita, le politiche rovinate | 0-3 | Previsioni, Costruisci, Guasto multiplo | 2 h | — |
| [3 — Quando va storto](l3-quandoVaStorto.md) | Un dirottamento dal vivo, come sceglie BGP, un incidente con due cause | 0-2 | Previsioni, Risposte, Guasto multiplo | 1 h | — |

I router sono namespace della VM «reti», con FRRouting acceso dal kit (`frr.sh avvia NOME bgpd`).

## La teoria

Andrà nel capitolo 53, *BGP*, nella Parte II del libro (da scrivere, vedi l'[indice del libro](../../../../docs/libro/README.md)).

---

← [Modulo 12](../12-ospf/README.md) · ↑ [Il percorso](../00-percorso.md) · → [Modulo 14](../14-nftablesConntrack/README.md)
