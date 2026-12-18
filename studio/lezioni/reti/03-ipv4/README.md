# Reti 03 — IPv4

Il cuore della pila: l'indirizzo IPv4, la sottorete, il router che sposta i pacchetti da una rete all'altra, ICMP che riporta gli errori, il TTL che impedisce ai pacchetti di girare per sempre. Si chiude con il primo **guasto** da trovare. Tappa 1, circa 4 ore e mezza. Prerequisiti: moduli 01 e 02.

## La rete

```text
  LAN 1                                                LAN 2
 +----+        +----+    rete di transito    +----+        +----+
 | a  |--------| r1 |------------------------| r2 |--------| b  |
 +----+        +----+                        +----+        +----+
                  \                            /
                   \         +----+           /
                    +--------| r3 |----------+        (lezione 2: due strade)
                             +----+
```

## Le lezioni

| Lezione | Il caso pratico | Problemi | Forme | Tempo | Stato |
|---|---|---|---|---|---|
| [1 — Indirizzi e sottoreti](l1-indirizziESottoreti.md) | Dividere una rete, leggere un'intestazione, il primo router | 0-3 | Previsioni, Risposte, Byte a byte, Costruisci | 1,5 h | — |
| [2 — Instradare](l2-instradare.md) | Più router in fila, due strade per la stessa meta | 1-3 | Previsione del filo, Costruisci | 1,5 h | — |
| [3 — Il primo guasto](l3-ilPrimoGuasto.md) | I messaggi d'errore di ICMP, lo script di un collega, una rete rotta allo strato 3 | 1-3 | Risposte, Ripara, Guasto | 1,5 h | — |

## La teoria

Indirizzi, sottoreti, instradamento, ICMP e TTL andranno nel capitolo 18, *IPv4, sottoreti, ICMP e instradamento* (da scrivere, vedi l'[indice del libro](../../../../docs/libro/README.md)); il calcolo delle sottoreti parte da ciò che c'è già nel [Capitolo 16](../../../../docs/libro/16-fondamenti-networking.md).

---

← [Modulo 02](../02-ethernetArp/README.md) · ↑ [Il percorso](../00-percorso.md) · → [Modulo 04](../04-ipv6/README.md)
