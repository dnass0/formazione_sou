# Reti 23 — Automazione

La rete descritta e controllata da programmi: socket in Python, pacchetti costruiti a mano con Scapy, API REST (lo stile delle interfacce web dei dispositivi e del cloud), Ansible per configurare più macchine allo stesso modo. Tappa 2, circa 8 ore.

## La rete

```text
  lezione 1          lezione 2               lezione 3
  +-----+            +-----+  HTTP + JSON    +------+   ssh    +--------+
  | cli |--- TCP --->| cli |---------------->| reti |--------->| reti-b |
  +--+--+    srv     +-----+   ctrl:8080     +--+---+          +---+----+
     | ARP                     (API REST)       |   VLAN 70 e 80   |
  +--+--------------+                           +--- sopra la 192.168.57.0/24
  | sw: LAN 10.X.24 |
  +-----------------+
```

## Le lezioni

| Lezione | Il caso pratico | Problemi | Forme | Tempo | Stato |
|---|---|---|---|---|---|
| [1 — Socket e Scapy](l1-socketEScapy.md) | Un server TCP a righe che regge più clienti e i clienti che sbagliano; una scansione ARP della LAN con i pacchetti fatti a mano | 0-2 | Previsioni, Costruisci | 2,5 h | — |
| [2 — Un'API REST](l2-unApiRest.md) | L'API di un controller finto esplorata con `curl`, poi un programma idempotente che porta il dispositivo nello stato voluto e regge i `429` | 0-2 | Previsioni, Risposte, Costruisci | 2,5 h | — |
| [3 — Ansible](l3-ansible.md) | La VLAN 70 delle due VM descritta una volta sola, che corregge la deriva; il progetto guasto di un collega | 0-2 | Previsioni, Costruisci, Guasto | 3 h | — |

È la prima volta che il lab chiede di scrivere Python: la lezione 1 dice cosa leggere prima. La lezione 3 lavora sulle due VM vere, come i moduli 08 e 09, e si corregge da `reti`.

## La teoria

Andrà nel capitolo 63, *Automazione di rete*, nella Parte II del libro (da scrivere, vedi l'[indice del libro](../../../../docs/libro/README.md)).

---

← [Modulo 22](../22-sicurezza/README.md) · ↑ [Il percorso](../00-percorso.md) · → [Modulo 24](../24-osservabilita/README.md)
