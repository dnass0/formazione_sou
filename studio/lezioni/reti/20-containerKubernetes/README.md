# Reti 20 — Reti dei container e Kubernetes

Un container è un processo in un namespace di rete: esattamente ciò che costruisci dal modulo 01. Qui si va dai namespace a mano a Docker (bridge, NAT, porte pubblicate), poi a Kubernetes con kind: il CNI, i Service, kube-proxy, l'Ingress e le NetworkPolicy. Si lavora nella VM `reti-docker`. Tappa 2, circa 8 ore.

## La rete

```text
  nodo kind
 +--------------------------------------------------------+
 |  pod a (10.244.1.5)   pod b (10.244.1.6)               |
 |     | veth               | veth                        |
 |  +--+--------------------+--+   Service 10.96.0.10:80  |
 |  |  bridge / CNI            |   (regole di kube-proxy) |
 |  +-------------+------------+                          |
 +----------------|-----------------------------------------+
                  Ingress --> Service --> pod
```

## Le lezioni

Le lezioni di questo modulo sono previste e verranno scritte, collaudate e aggiunte al kit dopo la Tappa 1. Ognuna avrà da 3 a 6 problemi.

| Lezione | Il caso pratico | Forme previste | Tempo | Stato |
|---|---|---|---|---|
| 1 — Dai namespace a Docker | Rifare a mano la rete di un container, poi leggere quella di Docker | Costruisci, Risposte | — | — |
| 2 — Kubernetes con kind | Pod, Service, DNS del cluster, cosa fa kube-proxy | Costruisci, Previsione del filo | — | — |
| 3 — Ingress e NetworkPolicy | Entrare da fuori, poi chiudere tutto tranne il necessario | Costruisci, Guasto multiplo | — | — |

## La teoria

Andrà nel capitolo 60, *Reti dei container e di Kubernetes*, nella Parte II del libro (da scrivere, vedi l'[indice del libro](../../../../docs/libro/README.md)).

---

← [Modulo 19](../19-prestazioni/README.md) · ↑ [Il percorso](../00-percorso.md) · → [Modulo 21](../21-retiCloud/README.md)
