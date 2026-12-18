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

Le lezioni di questo modulo sono previste e verranno scritte, collaudate e aggiunte al kit dopo la Tappa 1. Ognuna avrà da 3 a 6 problemi.

| Lezione | Il caso pratico | Forme previste | Tempo | Stato |
|---|---|---|---|---|
| 1 — La catena di fiducia | Una CA, un certificato per il servizio, il client che si fida | Costruisci, Risposte | — | — |
| 2 — La stretta di mano | TLS 1.3 sul filo: cosa si vede e cosa no | Previsione del filo, Guasto | — | — |
| 3 — mTLS | Solo i client con il certificato giusto entrano | Costruisci, Guasto multiplo | — | — |

## La teoria

Andrà nel capitolo 56, *TLS e PKI*, nella Parte II del libro (da scrivere, vedi l'[indice del libro](../../../../docs/libro/README.md)).

---

← [Modulo 15](../15-dnsAFondo/README.md) · ↑ [Il percorso](../00-percorso.md) · → [Modulo 17](../17-vpn/README.md)
