# Reti 11 — MTU e reti sovrapposte

Ogni collegamento ha una dimensione massima del pacchetto (MTU). Cosa succede quando un pacchetto è troppo grande: frammentazione, ICMP «frammentazione necessaria», PMTUD e il buco nero che ne nasce quando un firewall scarta quei messaggi. Poi i tunnel, che aggiungono intestazioni e rubano byte: GRE e VXLAN, la base delle reti dei container e del cloud. Tappa 2, circa 5 ore.

## La rete

```text
   sede A                                                      sede B
 +----+     +-----+               +------+               +-----+     +----+
 | a1 |-----| gwA |---------------| inet |---------------| gwB |-----| b1 |
 +----+     +-----+               +------+               +-----+     +----+
               |                                            |
               +=========== tunnel GRE o VXLAN =============+

 su internet:  [IP esterno][UDP 4789][VXLAN][Ethernet][IP][dati]
```

## Le lezioni

| Lezione | Il caso pratico | Problemi | Forme | Tempo | Stato |
|---|---|---|---|---|---|
| [1 — MTU e frammentazione](l1-mtuFrammentazione.md) | Il pacchetto troppo grande, i frammenti su due cavi, tre collegamenti con tre MTU, il download che si blocca | 0-3 | Previsioni, Previsione del filo, Costruisci, Guasto multiplo | 1,5 h | — |
| [2 — I tunnel](l2-iTunnel.md) | Due sedi unite da GRE, poi nella stessa rete con VXLAN; un frame VXLAN byte per byte; il conto dei byte | 0-4 | Previsioni, Costruisci, Byte a byte, Risposte | 2 h | — |
| [3 — Il buco nero](l3-ilBucoNero.md) | I download senza gli ICMP (blocco dell'MSS), il buco nero dentro una rete sovrapposta, l'MSS giusto | 0-3 | Previsioni, Costruisci, Guasto multiplo, Risposte | 1,5 h | — |

Si lavora nei namespace della VM «reti». Il tunnel GRE usa il modulo del kernel `ip_gre`, che Rocky carica da solo.

## La teoria

Andrà nel capitolo 51, *MTU, frammentazione e tunnel (GRE, VXLAN)*, nella Parte II del libro (da scrivere, vedi l'[indice del libro](../../../../docs/libro/README.md)).

---

← [Modulo 10](../10-vlanBondingStp/README.md) · ↑ [Il percorso](../00-percorso.md) · → [Modulo 12](../12-ospf/README.md)
