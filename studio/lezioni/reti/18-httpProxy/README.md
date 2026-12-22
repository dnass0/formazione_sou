# Reti 18 — HTTP, proxy e bilanciatori

Il protocollo che usano quasi tutti i servizi: HTTP/1.1 in chiaro, HTTP/2 a flussi, HTTP/3 su QUIC (UDP). Poi chi sta davanti ai server: il reverse proxy, il bilanciatore di strato 4 (connessioni) e di strato 7 (richieste), i controlli di salute. Tappa 2, circa 6 ore.

## La rete

```text
                                     +------+
                                .--->| web1 |  /, /eco, /salute, /rapporto
 +-----+       +-------------+  |    +------+
 | cli |------>| lb: HAProxy |--+--->| web2 |
 +-----+       | strato 4/7  |  |    +------+
               +-------------+  '--->| web3 |  e anche /api/
                                     +------+
```

Nella lezione 1 `cli` parla direttamente con `web`, il sito del kit (`www.lab` e `api.lab`).

## Le lezioni

| Lezione | Il caso pratico | Problemi | Forme | Tempo | Stato |
|---|---|---|---|---|---|
| [1 — HTTP a mano](l1-httpAMano.md) | Richieste scritte a mano, le connessioni riusate di un giro di comandi, una riga per un'API | 0-2 | Previsioni, Previsione del filo, Riga | 1,5 h | — |
| [2 — Proxy e bilanciatori](l2-proxyEBilanciatori.md) | Un bilanciatore acceso, lo strato 4 con il TLS che passa, lo strato 7 con percorsi, cookie e salute, il bilanciatore del collega | 0-3 | Previsioni, Costruisci, Guasto multiplo | 2,5 h | — |
| [3 — HTTPS, HTTP/2 e HTTP/3](l3-httpsHttp2Http3.md) | La terminazione del TLS, quante connessioni con HTTP/1.1 e HTTP/2, il bilanciatore in HTTPS, HTTP/3 da una cattura | 0-3 | Previsioni, Previsione del filo, Costruisci, Risposte | 2 h | — |

Si lavora nei namespace della VM «reti», con `curl`, `ncat`, `openssl`, `socat` e HAProxy (pacchetto `haproxy`). I server sono un piccolo programma del kit in Python. HTTP/3 si studia su una cattura, perché il `curl` di Rocky 9 non lo parla.

## La teoria

Andrà nel capitolo 58, *HTTP/1.1, HTTP/2, HTTP/3, proxy e bilanciatori*, nella Parte II del libro (da scrivere, vedi l'[indice del libro](../../../../docs/libro/README.md)).

---

← [Modulo 17](../17-vpn/README.md) · ↑ [Il percorso](../00-percorso.md) · → [Modulo 19](../19-prestazioni/README.md)
