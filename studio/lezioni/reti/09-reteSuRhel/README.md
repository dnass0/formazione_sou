# Reti 09 — La rete su RHEL

Su Rocky e RHEL la rete di una macchina vera non si configura con `ip`, che si scorda tutto al riavvio, ma con **NetworkManager** e il suo comando `nmcli`. Si lavora su una scheda dedicata (`192.168.57.0/24`, rete interna di VirtualBox), mai su quella da cui entri. Il modulo si chiude con la **prova di tappa**: a tempo, senza indizi e senza Claude. Tappa 1, circa 3 ore. Prerequisiti: tutti i moduli precedenti.

## La rete

```text
  +-------------------+                         +-------------------+
  | reti              |   rete interna          | reti-b            |
  | eth2 192.168.57.x |-------------------------| eth2 192.168.57.y |   nmcli
  |      2001:db8:57::|   «lab-reti-nmcli»      |      2001:db8:57::|
  +-------------------+                         +-------------------+
  | eth1 192.168.56.10|-------------------------| eth1 192.168.56.11|   (modulo 08)
  | eth0 NAT          |  vagrant ssh: non toccare                   |
  +-------------------+                         +-------------------+
```

I nomi delle schede (`eth0`, `eth1`, `eth2` oppure `enp0s3`, `enp0s8`, `enp0s9`) dipendono dalla box: il problema 0 te li fa trovare.

## Le lezioni

| Lezione | Il caso pratico | Problemi | Forme | Tempo | Stato |
|---|---|---|---|---|---|
| [1 — NetworkManager](l1-networkManager.md) | Un profilo statico IPv4 e IPv6, un nome, una rotta che sopravvive al riavvio | 0-4 | Previsioni, Sistema, Risposte | 1,5 h | — |
| [2 — Prova di tappa](l2-provaDiTappa.md) | Una simulazione d'esame su tutta la Tappa 1, con un guasto a tempo | 1-6 | Prova di tappa | 1,5 h | — |

## La teoria

Andrà nel capitolo 24, *Networking su RHEL/Rocky: NetworkManager, nmcli, hostname* (da scrivere, vedi l'[indice del libro](../../../../docs/libro/README.md)).

---

← [Modulo 08](../08-serviziEx200/README.md) · ↑ [Il percorso](../00-percorso.md) · → [Modulo 10](../10-vlanBondingStp/README.md)
