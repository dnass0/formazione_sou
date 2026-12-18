# Reti 11 — MTU e reti sovrapposte

Ogni collegamento ha una dimensione massima del pacchetto (MTU). Cosa succede quando un pacchetto è troppo grande: frammentazione, ICMP «frammentazione necessaria», PMTUD e il buco nero che ne nasce quando un firewall scarta quei messaggi. Poi i tunnel, che aggiungono intestazioni e rubano byte: GRE e VXLAN, la base delle reti dei container e del cloud. Tappa 2, circa 5 ore.

## La rete

```text
  sito A                                                 sito B
 +----+    +-----+   rete di trasporto (MTU 1400)  +-----+    +----+
 | a  |----| ta  |=================================| tb  |----| b  |
 +----+    +-----+    tunnel GRE / VXLAN            +-----+    +----+
                      [IP esterno][UDP 4789][VXLAN][Ethernet][IP][...]
```

## Le lezioni

Le lezioni di questo modulo sono previste e verranno scritte, collaudate e aggiunte al kit dopo la Tappa 1. Ognuna avrà da 3 a 6 problemi.

| Lezione | Il caso pratico | Forme previste | Tempo | Stato |
|---|---|---|---|---|
| 1 — MTU e frammentazione | Il pacchetto troppo grande, la frammentazione e il PMTUD | Previsione del filo, Guasto | — | — |
| 2 — I tunnel | Due siti uniti da GRE, poi da VXLAN; l'intestazione VXLAN letta byte per byte | Costruisci, Byte a byte (VXLAN) | — | — |
| 3 — Il buco nero | Siti che si vedono con il ping ma non con HTTPS | Guasto multiplo | — | — |

## La teoria

Andrà nel capitolo 51, *MTU, frammentazione e tunnel (GRE, VXLAN)*, nella Parte II del libro (da scrivere, vedi l'[indice del libro](../../../../docs/libro/README.md)).

---

← [Modulo 10](../10-vlanBondingStp/README.md) · ↑ [Il percorso](../00-percorso.md) · → [Modulo 12](../12-ospf/README.md)
