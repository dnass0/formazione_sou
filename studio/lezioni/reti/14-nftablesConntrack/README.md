# Reti 14 — nftables e conntrack

Sotto firewalld e sotto Docker c'è netfilter: tabelle, catene, ganci (hook) e il tracciamento delle connessioni (conntrack), che permette di scrivere «lascia passare le risposte». Qui scrivi le regole a mano con `nft`, poi guardi quali regole generano firewalld e Docker. Tappa 2, circa 5 ore.

## La rete

```text
  pacchetto in arrivo
        |
   [prerouting] ---> decisione di instradamento ---> [forward] ---> [postrouting] ---> fuori
                              |                                           ^
                              v                                           |
                          [input] ---> processo locale ---> [output] -----+

  conntrack: new, established, related, invalid
```

## Le lezioni

| Lezione | Il caso pratico | Problemi | Forme | Tempo | Stato |
|---|---|---|---|---|---|
| [1 — Tabelle, catene, regole](l1-tabelleCateneRegole.md) | Come si legge una catena, il firewall di un server, il firewall del collega | 0-2 | Previsioni, Costruisci, Guasto multiplo | 1,5 h | — |
| [2 — Lo stato delle connessioni](l2-loStatoDelleConnessioni.md) | Cosa ricorda il kernel, il firewall di un router con la DMZ, la strada che si stringe, il router che lascia passare troppo o troppo poco | 0-3 | Previsioni, Costruisci, Guasto multiplo | 2 h | — |
| [3 — Chi scrive le regole](l3-chiScriveLeRegole.md) | Due tabelle sullo stesso gancio, le regole di firewalld e di Docker, le tabelle in più | 0-2 | Previsioni, Risposte, Guasto multiplo | 1,5 h | — |

Si lavora nei namespace della VM «reti»; per il problema 1 della lezione 3 servono anche firewalld sulla VM «reti» e Docker sulla VM «reti-docker».

## La teoria

Andrà nel capitolo 54, *nftables e conntrack*, nella Parte II del libro (da scrivere, vedi l'[indice del libro](../../../../docs/libro/README.md)).

---

← [Modulo 13](../13-bgp/README.md) · ↑ [Il percorso](../00-percorso.md) · → [Modulo 15](../15-dnsAFondo/README.md)
