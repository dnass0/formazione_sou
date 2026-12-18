# Reti 24 — Osservabilità

Una rete che non si vede non si ripara: chi ha parlato con chi (flow log, NetFlow/IPFIX), quanto (metriche delle interfacce, contatori del kernel), con quali ritardi, e un primo sguardo a eBPF, che fa domande al kernel mentre lavora. Tappa 2, circa 4 ore.

## La rete

```text
  router --(flussi)--> raccoglitore --> «chi ha parlato con chi»
  interfacce --(contatori)--> metriche --> grafici e allarmi
  kernel --(eBPF)--> «quali connessioni apre quel processo»
```

## Le lezioni

Le lezioni di questo modulo sono previste e verranno scritte, collaudate e aggiunte al kit dopo la Tappa 1. Ognuna avrà da 3 a 6 problemi.

| Lezione | Il caso pratico | Forme previste | Tempo | Stato |
|---|---|---|---|---|
| 1 — Flussi e contatori | Chi ha consumato la banda stanotte | Costruisci, Risposte | — | — |
| 2 — Primo sguardo a eBPF | Domande al kernel senza fermarlo | Risposte, Guasto | — | — |

## La teoria

Andrà nel capitolo 64, *Osservabilità della rete*, nella Parte II del libro (da scrivere, vedi l'[indice del libro](../../../../docs/libro/README.md)).

---

← [Modulo 23](../23-automazione/README.md) · ↑ [Il percorso](../00-percorso.md) · → [Modulo 25](../25-provaFinale/README.md)
