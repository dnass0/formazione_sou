# Reti 06 — DHCP

Come fa una macchina appena accesa, senza indirizzo, a chiederne uno? Con il DHCP: quattro messaggi (DORA), molti in broadcast, su UDP 67 e 68. Metti in piedi un server con `dnsmasq`, un client con `dhclient`, una prenotazione per MAC e un relay che porta le richieste oltre il router. Tappa 1, circa 2 ore. Prerequisiti: moduli 02, 03 e 05.

## La rete

```text
   LAN 1 (client)                              LAN 2 (server)
 +------+                                        +------+
 | cli1 |--+                                     | srv  |  dnsmasq
 +------+  |   +----+       +---------+          +--+---+
           +---+ sw +-------+ r       +-------------+
 +------+  |   +----+       | (relay) |
 | cli2 |--+                +---------+
 +------+
     DISCOVER -> OFFER -> REQUEST -> ACK   (UDP 68 <-> 67)
```

## Le lezioni

| Lezione | Il caso pratico | Problemi | Forme | Tempo | Stato |
|---|---|---|---|---|---|
| [1 — Un indirizzo a chi lo chiede](l1-unIndirizzoAChiLoChiede.md) | DORA sul filo, un server con prenotazione, il relay, un guasto | 0-4 | Previsioni, Previsione del filo, Costruisci, Guasto | 2 h | — |

## La teoria

Andrà nel capitolo 21, *DHCP* (da scrivere, vedi l'[indice del libro](../../../../docs/libro/README.md)).

---

← [Modulo 05](../05-tcpUdp/README.md) · ↑ [Il percorso](../00-percorso.md) · → [Modulo 07](../07-nomiTraduzioni/README.md)
