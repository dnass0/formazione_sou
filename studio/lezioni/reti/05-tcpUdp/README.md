# Reti 05 — TCP e UDP

Sopra IP, il trasporto: le porte, la connessione TCP che si apre in tre passi e si chiude in quattro, il rifiuto (RST), UDP che non promette niente. Vedi i segmenti sul filo, leggi un'intestazione byte per byte, guardi i socket con `ss` e metti in piedi servizi veri dietro un router. Tappa 1, circa 3 ore. Prerequisiti: moduli 03 e il [Capitolo 16](../../../../docs/libro/16-fondamenti-networking.md) (porte e socket).

## La rete

```text
 +--------+          +--------+          +--------+
 | client |----------|   r    |----------| server |   servizi TCP e UDP
 +--------+          +--------+          +--------+   su porte della variante
      SYN  ------------------------------->
      <------------------------------  SYN-ACK
      ACK  ------------------------------->
```

## Le lezioni

| Lezione | Il caso pratico | Problemi | Forme | Tempo | Stato |
|---|---|---|---|---|---|
| [1 — Le connessioni](l1-leConnessioni.md) | Una connessione dall'inizio alla fine, chi ascolta, porte chiuse e filtrate | 0-3 | Previsioni, Previsione del filo, Risposte | 1,5 h | — |
| [2 — Servizi e intestazioni](l2-serviziEIntestazioni.md) | Un segmento da decifrare, servizi dietro un router, un servizio che non risponde | 1-4 | Byte a byte, Costruisci, Riga, Guasto | 1,5 h | — |

## La teoria

Andrà nel capitolo 20, *TCP e UDP* (da scrivere, vedi l'[indice del libro](../../../../docs/libro/README.md)).

---

← [Modulo 04](../04-ipv6/README.md) · ↑ [Il percorso](../00-percorso.md) · → [Modulo 06](../06-dhcp/README.md)
