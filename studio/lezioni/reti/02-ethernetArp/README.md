# Reti 02 — Ethernet e ARP

Il primo strato che porta davvero i dati: il frame Ethernet, con i suoi indirizzi MAC, e il protocollo che traduce un indirizzo IP nel MAC di chi lo possiede. Costruisci uno switch dentro un namespace, guardi cosa impara, decifri un frame byte per byte e prevedi cosa passa sul filo al primo ping. Tappa 1, circa 3 ore. Prerequisiti: modulo 01.

## La rete

```text
                     namespace sw
            +-----------------------------+
            |        ponte (bridge)       |
            |   porta1   porta2   porta3  |
            +-----+--------+--------+-----+
                  |        |        |
               +--+--+  +--+--+  +--+--+
               | h1  |  | h2  |  | h3  |     una rete 192.168.X.0/24
               +-----+  +-----+  +-----+     MAC amministrati localmente
```

Lo **switch** qui è un *bridge* (ponte) del kernel Linux dentro il namespace `sw`: impara su quale porta sta ogni MAC e inoltra i frame solo dove servono.

## Le lezioni

| Lezione | Il caso pratico | Problemi | Forme | Tempo | Stato |
|---|---|---|---|---|---|
| [1 — Lo switch](l1-loSwitch.md) | Tre macchine sullo stesso switch; un frame da leggere a mano | 0-3 | Previsioni, Costruisci, Byte a byte, Risposte | 1,5 h | — |
| [2 — La cache ARP](l2-laCacheArp.md) | Chi chiede chi, una macchina muta, un indirizzo doppio | 1-3 | Previsione del filo, Costruisci, Risposte | 1,5 h | — |

## La teoria

Frame Ethernet, MAC, bridge e ARP andranno nel capitolo 17, *Ethernet e ARP* (da scrivere, vedi l'[indice del libro](../../../../docs/libro/README.md)).

---

← [Modulo 01](../01-vedereIPacchetti/README.md) · ↑ [Il percorso](../00-percorso.md) · → [Modulo 03](../03-ipv4/README.md)
