# Reti 07 — Nomi e traduzioni

Due traduzioni che il sistemista incontra ogni giorno: i nomi in indirizzi (DNS, `/etc/hosts`, `nsswitch.conf`, `resolv.conf`) e gli indirizzi privati in pubblici (NAT, *masquerade*, inoltro di porte). Ogni namespace può avere il suo `resolv.conf` e i suoi `hosts`. Tappa 1, circa 3 ore. Prerequisiti: moduli 03 e 05.

## La rete

```text
        rete interna 10.X.Y.0/24                 «internet» 203.0.113.0/24
 +------+                                                  +---------+
 | pc1  |--+                                           +----| esterno |  servizi
 +------+  |   +----+       +------------+           |    +---------+
           +---| sw |-------|   nat      |-----------+
 +------+  |   +----+       | masquerade |           |    +---------+
 | pc2  |--+     |          +------------+           +----|  dns    |  dnsmasq
 +------+        |                                        +---------+
              +-----+
              | web |  (inoltro di porta dall'esterno)
              +-----+
```

## Le lezioni

| Lezione | Il caso pratico | Problemi | Forme | Tempo | Stato |
|---|---|---|---|---|---|
| [1 — I nomi](l1-iNomi.md) | Una domanda DNS sul filo, un server per la rete interna, chi risponde per primo | 0-3 | Previsioni, Previsione del filo, Costruisci, Risposte | 1,5 h | — |
| [2 — Le traduzioni](l2-leTraduzioni.md) | L'indirizzo che cambia al confine, uscire su internet, entrare da fuori, un guasto | 1-4 | Previsione del filo, Costruisci, Guasto | 1,5 h | — |

## La teoria

Andrà nei capitoli 22, *DNS e risoluzione dei nomi*, e 23, *NAT* (da scrivere, vedi l'[indice del libro](../../../../docs/libro/README.md)).

---

← [Modulo 06](../06-dhcp/README.md) · ↑ [Il percorso](../00-percorso.md) · → [Modulo 08](../08-serviziEx200/README.md)
