# Reti 04 — IPv6 di base

IPv6 non è IPv4 con indirizzi più lunghi: niente ARP (lo sostituisce NDP), niente broadcast, indirizzi che le macchine si costruiscono da sole. Qui ne vedi le basi che servono all'EX200 e al CCNA: scrittura degli indirizzi, link-local, NDP, SLAAC e indirizzi statici. Tappa 1, circa 2 ore. Prerequisiti: modulo 03.

## La rete

```text
  LAN 1  2001:db8:X:1::/64                 LAN 2  2001:db8:X:2::/64
 +----+                 +--------+                 +----+
 | h1 |-----------------|  rt    |-----------------| h2 |
 +----+   link-local    +--------+   annunci (RA)  +----+
          fe80::/64      inoltra IPv6               SLAAC
```

## Le lezioni

| Lezione | Il caso pratico | Problemi | Forme | Tempo | Stato |
|---|---|---|---|---|---|
| [1 — Indirizzi che si costruiscono da soli](l1-indirizziDaSoli.md) | Scrivere gli indirizzi, un router statico, SLAAC, un guasto | 0-4 | Previsioni, Risposte, Costruisci, Guasto | 2 h | — |

## La teoria

Andrà nel capitolo 19, *IPv6* (da scrivere, vedi l'[indice del libro](../../../../docs/libro/README.md)).

---

← [Modulo 03](../03-ipv4/README.md) · ↑ [Il percorso](../00-percorso.md) · → [Modulo 05](../05-tcpUdp/README.md)
