# Reti 16 — TLS e PKI

Il lucchetto del browser: TLS cifra la connessione e il certificato dice chi c'è dall'altra parte, se ti fidi di chi l'ha firmato. Costruisci un'autorità di certificazione tua, firmi certificati per i servizi, guardi la stretta di mano sul filo e chiudi con l'autenticazione reciproca (mTLS), quella dei service mesh. Tappa 2, circa 5 ore.

## La rete

```text
   CA radice (offline)
        |
   CA intermedia
     /        \
  web.lab    client.lab        client --- ClientHello ---> server
 (server)    (mTLS)            client <-- certificato ---- server
```

## Le lezioni

| Lezione | Il caso pratico | Problemi | Forme | Tempo | Stato |
|---|---|---|---|---|---|
| [1 — La catena di fiducia](l1-laCatenaDiFiducia.md) | Un certificato e chi lo firma, un'autorità di certificazione tua, un certificato da leggere | 0-2 | Previsioni, Costruisci, Risposte | 1,5 h | — |
| [2 — La stretta di mano](l2-laStrettaDiMano.md) | Cosa si vede sul filo, i messaggi in chiaro di TLS 1.2 e 1.3, il servizio che i client rifiutano | 0-2 | Previsioni, Previsione del filo, Guasto multiplo | 2 h | — |
| [3 — mTLS](l3-mtls.md) | Il server che chiede chi sei, solo i client con il certificato giusto, nessuno entra più | 0-2 | Previsioni, Costruisci, Guasto multiplo | 1,5 h | — |

Si lavora nei namespace della VM «reti», con `openssl`, `curl` e il servizio HTTPS del kit.

## La teoria

Andrà nel capitolo 56, *TLS e PKI*, nella Parte II del libro (da scrivere, vedi l'[indice del libro](../../../../docs/libro/README.md)).

---

← [Modulo 15](../15-dnsAFondo/README.md) · ↑ [Il percorso](../00-percorso.md) · → [Modulo 17](../17-vpn/README.md)
