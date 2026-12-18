# Reti 15 — DNS a fondo

Nel modulo 07 il DNS era un servizio a cui chiedere. Qui lo costruisci tutto: una radice finta, un dominio di primo livello, un server autoritativo e un risolutore ricorsivo con la sua cache, poi le firme DNSSEC. Si capisce perché un cambio di indirizzo «non si vede» per ore. Tappa 2, circa 5 ore.

## La rete

```text
  client --> risolutore ricorsivo (cache) --> radice «.» --> «lab.» --> «azienda.lab.»
                     ^                                                  |
                     +------------- risposta firmata (DNSSEC) ----------+
```

## Le lezioni

Le lezioni di questo modulo sono previste e verranno scritte, collaudate e aggiunte al kit dopo la Tappa 1. Ognuna avrà da 3 a 6 problemi.

| Lezione | Il caso pratico | Forme previste | Tempo | Stato |
|---|---|---|---|---|
| 1 — La gerarchia | Una radice, un dominio e un server autoritativo costruiti da te | Costruisci, Previsione del filo | — | — |
| 2 — Ricorsione e cache | Il risolutore che ricorda, il TTL, le risposte negative | Costruisci, Guasto | — | — |
| 3 — DNSSEC | Firmare una zona e accorgersi di una risposta falsa | Costruisci, Guasto multiplo | — | — |

## La teoria

Andrà nel capitolo 55, *DNS a fondo: autoritativo, ricorsione, cache, DNSSEC*, nella Parte II del libro (da scrivere, vedi l'[indice del libro](../../../../docs/libro/README.md)).

---

← [Modulo 14](../14-nftablesConntrack/README.md) · ↑ [Il percorso](../00-percorso.md) · → [Modulo 16](../16-tlsPki/README.md)
