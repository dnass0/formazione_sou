# Reti 15 — DNS a fondo

Nel modulo 07 il DNS era un servizio a cui chiedere. Qui lo costruisci tutto: una radice finta, un dominio di primo livello, un server autoritativo e un risolutore ricorsivo con la sua cache, poi le firme DNSSEC. Si capisce perché un cambio di indirizzo «non si vede» per ore. Tappa 2, circa 5 ore.

## La rete

```text
  client --> risolutore ricorsivo (cache) --> radice «.» --> «lab.» --> «azienda.lab.»
                     ^                                                  |
                     +------------- risposta firmata (DNSSEC) ----------+
```

## Le lezioni

| Lezione | Il caso pratico | Problemi | Forme | Tempo | Stato |
|---|---|---|---|---|---|
| [1 — La gerarchia](l1-laGerarchia.md) | Una domanda a ogni livello, il giro del risolutore, il server dei nomi dell'azienda | 0-2 | Previsioni, Previsione del filo, Costruisci | 1,5 h | — |
| [2 — Ricorsione e cache](l2-ricorsioneECache.md) | La memoria del risolutore, il risolutore costruito da te, la risoluzione che non arriva in fondo | 0-2 | Previsioni, Costruisci, Guasto multiplo | 1,5 h | — |
| [3 — DNSSEC](l3-dnssec.md) | Una zona firmata e una risposta falsa, la firma della zona e il DS al registro, le firme che non tornano | 0-2 | Previsioni, Costruisci, Guasto multiplo | 2 h | — |

I server sono namespace della VM «reti», con `named` (BIND) per le zone e `unbound` come risolutore, accesi dal kit o da te.

## La teoria

Andrà nel capitolo 55, *DNS a fondo: autoritativo, ricorsione, cache, DNSSEC*, nella Parte II del libro (da scrivere, vedi l'[indice del libro](../../../../docs/libro/README.md)).

---

← [Modulo 14](../14-nftablesConntrack/README.md) · ↑ [Il percorso](../00-percorso.md) · → [Modulo 16](../16-tlsPki/README.md)
