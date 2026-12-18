# Reti 19 — Prestazioni

Perché un trasferimento va piano anche se la banda c'è: latenza, perdite, finestra di TCP e algoritmi di congestione (CUBIC, BBR). Con `tc` e `netem` si simula una rete lontana o disturbata e si misura con `iperf3`; con le code (QoS) si decide chi passa prima. Tappa 2, circa 5 ore.

## La rete

```text
  +--------+        +---------------------------+        +--------+
  | client |--------| r: tc netem               |--------| server |   iperf3
  +--------+        |    ritardo 80 ms, 1% perse|        +--------+
                    |    coda con priorità      |
                    +---------------------------+
```

## Le lezioni

Le lezioni di questo modulo sono previste e verranno scritte, collaudate e aggiunte al kit dopo la Tappa 1. Ognuna avrà da 3 a 6 problemi.

| Lezione | Il caso pratico | Forme previste | Tempo | Stato |
|---|---|---|---|---|
| 1 — Latenza e finestra | Lo stesso file su una rete vicina e su una lontana | Previsione del filo, Risposte | — | — |
| 2 — Congestione | CUBIC contro BBR su una rete che perde pacchetti | Costruisci, Risposte | — | — |
| 3 — Code e priorità | La telefonata che non deve soffrire per il backup | Costruisci, Guasto multiplo | — | — |

## La teoria

Andrà nel capitolo 59, *Prestazioni: congestione TCP, tc, netem, QoS*, nella Parte II del libro (da scrivere, vedi l'[indice del libro](../../../../docs/libro/README.md)).

---

← [Modulo 18](../18-httpProxy/README.md) · ↑ [Il percorso](../00-percorso.md) · → [Modulo 20](../20-containerKubernetes/README.md)
