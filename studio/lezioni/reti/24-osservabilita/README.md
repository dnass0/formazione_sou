# Reti 24 — Osservabilità

Una rete che non si vede non si ripara: chi ha parlato con chi (flow log, NetFlow/IPFIX), quanto (metriche delle interfacce, contatori del kernel), con quali ritardi, e un primo sguardo a eBPF, che fa domande al kernel mentre lavora. Tappa 2, circa 4 ore e mezza.

## La rete

```text
  lezione 1                                    lezione 2
  +-----+     +---+     +-----+                +-----+      +------+
  | cli |-----| r |-----| srv |                | app |------| inet |   bpftrace, sulla VM:
  +-----+ lan +-+-+ dmz +-----+                +-----+      +------+   vede tutti i namespace
                | gest                         +-----+     +---+---- s1
              +-+---+   legge /metrics         | cli |-----| r |---- s2
              | mon |   (Prometheus)           +-----+     +---+---- s3
              +-----+
  e dati/flussi.log: una notte di flow log di una VPC
```

## Le lezioni

| Lezione | Il caso pratico | Problemi | Forme | Tempo | Stato |
|---|---|---|---|---|---|
| [1 — Flussi e contatori](l1-flussiEContatori.md) | Chi ha consumato la banda stanotte, dai flow log di una VPC; un esportatore dei contatori di un router per Prometheus | 0-2 | Previsioni, Risposte, Costruisci | 2,5 h | — |
| [2 — Primo sguardo a eBPF](l2-primoSguardoAEbpf.md) | Quale processo apre quali connessioni, quanto portano; le copie che vanno piano, fra un guasto di rete e un server lento | 0-2 | Previsioni, Risposte, Guasto | 2 h | — |

## La teoria

Andrà nel capitolo 64, *Osservabilità della rete*, nella Parte II del libro (da scrivere, vedi l'[indice del libro](../../../../docs/libro/README.md)).

---

← [Modulo 23](../23-automazione/README.md) · ↑ [Il percorso](../00-percorso.md) · → [Modulo 25](../25-provaFinale/README.md)
