# Reti 17 — VPN

Unire due reti attraverso una rete di cui non ti fidi. WireGuard è piccolo e moderno, IPsec è lo standard che parlano i router e il cloud (le VPN di AWS sono IPsec). Si costruiscono tutti e due nei namespace, si guarda cosa vede chi sta in mezzo e si chiude con il dipendente che lavora da casa, dietro il NAT del suo router. Tappa 2, circa 5 ore.

## La rete

```text
               ............ tunnel WireGuard o IPsec .............
               :                                                 :
 +---+      +-----+ 198.51.100.2     +------+     203.0.113.2 +-----+      +---+
 | a |------| gwA |------------------| inet |-----------------| gwB |------| b |
 +---+      +-----+                  +------+                 +-----+      +---+
  10.X.1.0/24                           | 192.0.2.2                    10.X.2.0/24
                                    +-------+      +------+
                                    | modem |------| casa |   (lezione 3)
                                    +-------+      +------+
```

## Le lezioni

| Lezione | Il caso pratico | Problemi | Forme | Tempo | Stato |
|---|---|---|---|---|---|
| [1 — WireGuard](l1-wireguard.md) | Cosa vede chi sta in mezzo, la stretta di mano sul filo, due sedi unite, il tunnel che non porta il traffico | 0-3 | Previsioni, Previsione del filo, Costruisci, Guasto multiplo | 2 h | — |
| [2 — IPsec](l2-ipsec.md) | Le associazioni e le politiche scritte a mano, il tunnel ESP, il tunnel che non va | 0-2 | Previsioni, Costruisci, Guasto multiplo | 1,5 h | — |
| [3 — Il dipendente da casa](l3-ilDipendenteDaCasa.md) | Il client dietro il NAT, il tunnel diviso, il collegamento del collega | 0-2 | Previsioni, Costruisci, Guasto multiplo | 1,5 h | — |

Si lavora nei namespace della VM «reti», con `wg` (pacchetto `wireguard-tools`) e `ip xfrm`. In IPsec le chiavi si scrivono a mano, senza IKE: è il modo più diretto per vedere cosa fa il kernel, ed è ciò che un programma IKE scrive al posto tuo.

## La teoria

Andrà nel capitolo 57, *VPN: WireGuard e IPsec*, nella Parte II del libro (da scrivere, vedi l'[indice del libro](../../../../docs/libro/README.md)).

---

← [Modulo 16](../16-tlsPki/README.md) · ↑ [Il percorso](../00-percorso.md) · → [Modulo 18](../18-httpProxy/README.md)
