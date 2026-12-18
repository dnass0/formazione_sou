# Reti 17 — VPN

Unire due reti attraverso una rete di cui non ti fidi. WireGuard è piccolo e moderno, IPsec è lo standard che parlano i router e il cloud (le VPN di AWS sono IPsec). Si costruiscono tutti e due nei namespace e si guarda cosa vede chi sta in mezzo. Tappa 2, circa 5 ore.

## La rete

```text
  ufficio 10.1.0.0/24                                    sede 10.2.0.0/24
 +----+   +------+      «internet» (non fidata)      +------+   +----+
 | pc |---| gw-a |===================================| gw-b |---| sv |
 +----+   +------+   WireGuard UDP 51820 / IPsec ESP +------+   +----+
```

## Le lezioni

Le lezioni di questo modulo sono previste e verranno scritte, collaudate e aggiunte al kit dopo la Tappa 1. Ognuna avrà da 3 a 6 problemi.

| Lezione | Il caso pratico | Forme previste | Tempo | Stato |
|---|---|---|---|---|
| 1 — WireGuard | Due sedi unite, le chiavi, le rotte che passano nel tunnel | Costruisci, Previsione del filo | — | — |
| 2 — IPsec | Lo stesso collegamento con IKEv2 ed ESP | Costruisci, Guasto | — | — |
| 3 — Il dipendente da casa | Un client mobile, il tunnel che cade e si rialza | Costruisci, Guasto multiplo | — | — |

## La teoria

Andrà nel capitolo 57, *VPN: WireGuard e IPsec*, nella Parte II del libro (da scrivere, vedi l'[indice del libro](../../../../docs/libro/README.md)).

---

← [Modulo 16](../16-tlsPki/README.md) · ↑ [Il percorso](../00-percorso.md) · → [Modulo 18](../18-httpProxy/README.md)
