# Reti 25 — Prova finale

La prova che chiude il lab: una rete grande da costruire da un disegno, servizi da mettere in piedi, guasti multipli da trovare a tempo. Si fa **senza indizi e senza Claude**, con la sola documentazione locale; dopo, si guardano insieme i compiti bocciati, prevedendo perché. Tappa 2, circa 5 ore (tre ore la prima parte, novanta minuti la seconda, più la lettura).

## La rete

```text
  parte 1 (p1.sh, da zero)                       parte 2 (il kit, con tre guasti)
  a1, a2 -- swa ==VLAN== ra ===VXLAN=== rb -- w   utente -- isp -- fw -- lb -- app1, app2
                          \            /    \ db                    |  \      db, dns (VLAN 61)
                           +-- inet --+-- ext                       pc (DHCP)
```

## Le lezioni

| Lezione | Il caso pratico | Problemi | Forme | Tempo | Stato |
|---|---|---|---|---|---|
| [1 — La prova](l1-laProva.md) | Due sedi da costruire con uno script (VLAN, DHCP, DNS, NAT, un VPC, un tunnel VXLAN, un firewall con stato); poi la rete di un cliente con tre guasti in strati diversi, a tempo | 1-5 | Prova senza Claude: Costruisci, Guasto multiplo | 5 h | — |

## La teoria

La prova non ha un capitolo suo: copre tutto il libro.

---

← [Modulo 24](../24-osservabilita/README.md) · ↑ [Il percorso](../00-percorso.md)
