# Reti 14 — nftables e conntrack

Sotto firewalld e sotto Docker c'è netfilter: tabelle, catene, ganci (hook) e il tracciamento delle connessioni (conntrack), che permette di scrivere «lascia passare le risposte». Qui scrivi le regole a mano con `nft`, poi guardi quali regole generano firewalld e Docker. Tappa 2, circa 5 ore.

## La rete

```text
  pacchetto in arrivo
        |
   [prerouting] --> decisione di instradamento --> [forward] --> [postrouting] --> fuori
        |                                                              ^
        v                                                              |
     [input] --> processo locale --> [output] -------------------------+
   conntrack: NEW, ESTABLISHED, RELATED, INVALID
```

## Le lezioni

Le lezioni di questo modulo sono previste e verranno scritte, collaudate e aggiunte al kit dopo la Tappa 1. Ognuna avrà da 3 a 6 problemi.

| Lezione | Il caso pratico | Forme previste | Tempo | Stato |
|---|---|---|---|---|
| 1 — Tabelle, catene, regole | Un firewall per un router: solo ciò che serve, il resto scartato | Costruisci, Guasto | — | — |
| 2 — Lo stato delle connessioni | Le risposte che passano, il protocollo che apre una seconda connessione | Previsione del filo, Costruisci | — | — |
| 3 — Chi scrive le regole | Le regole di firewalld e di Docker lette e spiegate | Risposte, Guasto multiplo | — | — |

## La teoria

Andrà nel capitolo 54, *nftables e conntrack*, nella Parte II del libro (da scrivere, vedi l'[indice del libro](../../../../docs/libro/README.md)).

---

← [Modulo 13](../13-bgp/README.md) · ↑ [Il percorso](../00-percorso.md) · → [Modulo 15](../15-dnsAFondo/README.md)
