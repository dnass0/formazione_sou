# Reti 19 — Prestazioni

Perché un trasferimento va piano anche se la banda c'è: latenza, perdite, finestra di TCP e algoritmi di congestione (CUBIC, BBR). Con `tc` e `netem` si simula una rete lontana o disturbata e si misura con `iperf3`; con le code (QoS) si decide chi passa prima. Tappa 2, circa 5 ore.

## La rete

```text
            10.X.19.0/24                  10.X.91.0/24
 +-----+ eth0        cli +---+ srv            eth0 +-----+
 | cli |-----------------| r |---------------------| srv |   iperf3, il backup
 +-----+ .10          .1 +---+ .1              .10 +-----+
                           |
                tc: netem (ritardo, perdite, banda), HTB (classi e priorità)
```

## Le lezioni

| Lezione | Il caso pratico | Problemi | Forme | Tempo | Stato |
|---|---|---|---|---|---|
| [1 — Latenza e finestra](l1-latenzaEFinestra.md) | Lo stesso trasferimento vicino e lontano, i giri della partenza lenta, i conti di banda, ritardo e finestra | 0-2 | Previsioni, Previsione del filo, Risposte | 1,5 h | — |
| [2 — Congestione](l2-congestione.md) | CUBIC e BBR su una linea che perde, il backup che deve stare nella notte, il backup lento | 0-2 | Previsioni, Costruisci, Guasto multiplo | 2 h | — |
| [3 — Code e priorità](l3-codeEPriorita.md) | La coda che si allunga, la videochiamata davanti al backup con HTB e DSCP, la QoS del collega | 0-2 | Previsioni, Costruisci, Guasto multiplo | 1,5 h | — |

Si lavora nei namespace della VM «reti», con `tc` (netem, `fq` e HTB), `iperf3`, `ss`, `ping` e nftables per la marcatura. netem è nel pacchetto `kernel-modules-extra`, installato dal provisioning.

## La teoria

Andrà nel capitolo 59, *Prestazioni: congestione TCP, tc, netem, QoS*, nella Parte II del libro (da scrivere, vedi l'[indice del libro](../../../../docs/libro/README.md)).

---

← [Modulo 18](../18-httpProxy/README.md) · ↑ [Il percorso](../00-percorso.md) · → [Modulo 20](../20-containerKubernetes/README.md)
