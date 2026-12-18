# Reti 18 — HTTP, proxy e bilanciatori

Il protocollo che usano quasi tutti i servizi: HTTP/1.1 in chiaro, HTTP/2 a flussi, HTTP/3 su QUIC (UDP). Poi chi sta davanti ai server: il reverse proxy, il bilanciatore di strato 4 (connessioni) e di strato 7 (richieste), i controlli di salute. Tappa 2, circa 6 ore.

## La rete

```text
                 +-------------------+     +------+
  client ------> |  bilanciatore     |---->| web1 |
                 |  L4 (TCP) o L7    |---->| web2 |
                 |  (HTTP, TLS)      |---->| web3 |   controlli di salute
                 +-------------------+     +------+
```

## Le lezioni

Le lezioni di questo modulo sono previste e verranno scritte, collaudate e aggiunte al kit dopo la Tappa 1. Ognuna avrà da 3 a 6 problemi.

| Lezione | Il caso pratico | Forme previste | Tempo | Stato |
|---|---|---|---|---|
| 1 — HTTP a mano | Richieste scritte a mano, intestazioni, codici, connessioni riusate | Previsione del filo, Riga | — | — |
| 2 — HTTP/2 e HTTP/3 | Flussi, QUIC su UDP, cosa cambia per il firewall | Risposte, Costruisci | — | — |
| 3 — Proxy e bilanciatori | Un reverse proxy, un bilanciatore L4 e uno L7, un server che muore | Costruisci, Guasto multiplo | — | — |

## La teoria

Andrà nel capitolo 58, *HTTP/1.1, HTTP/2, HTTP/3, proxy e bilanciatori*, nella Parte II del libro (da scrivere, vedi l'[indice del libro](../../../../docs/libro/README.md)).

---

← [Modulo 17](../17-vpn/README.md) · ↑ [Il percorso](../00-percorso.md) · → [Modulo 19](../19-prestazioni/README.md)
