# Reti 20 — Reti dei container e Kubernetes

Un container è un processo in un namespace di rete: esattamente ciò che costruisci dal modulo 01. Qui si va dai namespace a mano a Docker (bridge, NAT, porte pubblicate), poi a Kubernetes con kind: il CNI, i Service, kube-proxy, la Gateway API e le NetworkPolicy. Si lavora nella VM `reti-docker`. Tappa 2, circa 8 ore.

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
                  Gateway --> Service --> pod
```

## Le lezioni

| Lezione | Il caso pratico | Problemi | Forme | Tempo | Stato |
|---|---|---|---|---|---|
| [1 — Dai namespace a Docker](l1-daiNamespaceADocker.md) | La rete di un container vero, la rete di Docker rifatta a mano, le risposte sulla rete che Docker ha costruito | 0-2 | Previsioni, Costruisci, Risposte | 2,5 h | — |
| [2 — Kubernetes con kind](l2-kubernetesConKind.md) | Nodi, pod, Service e kube-proxy, chi arriva al nodo di un pod, un servizio con due repliche | 0-2 | Previsioni, Previsione del filo, Costruisci | 2,5 h | — |
| [3 — Entrare da fuori e chiudere](l3-entrareEChiudere.md) | Le NetworkPolicy, un ingresso con la Gateway API, l'applicazione a tre strati chiusa, le politiche del collega | 0-3 | Previsioni, Risposte, Costruisci, Guasto multiplo | 3 h | — |

Si lavora nella VM `reti-docker` (`vagrant up reti-docker`): il provisioning installa Docker, kind e kubectl. Il problema 1 della lezione 1 usa solo i namespace, e si fa anche nella VM «reti». Ingress non c'è: il suo controller più diffuso, ingress-nginx, è stato ritirato a marzo 2026, e la lezione 3 usa la Gateway API.

## La teoria

Andrà nel capitolo 60, *Reti dei container e di Kubernetes*, nella Parte II del libro (da scrivere, vedi l'[indice del libro](../../../../docs/libro/README.md)).

---

← [Modulo 19](../19-prestazioni/README.md) · ↑ [Il percorso](../00-percorso.md) · → [Modulo 21](../21-retiCloud/README.md)
