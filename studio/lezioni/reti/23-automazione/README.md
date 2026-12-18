# Reti 23 — Automazione

La rete descritta e controllata da programmi: socket in Python, pacchetti costruiti a mano con Scapy, API REST (lo stile delle interfacce web dei dispositivi e del cloud), Ansible per configurare più macchine allo stesso modo. Tappa 2, circa 6 ore.

## La rete

```text
  python / ansible
        |
        +--> socket TCP e UDP ---------> servizi del lab
        +--> Scapy: pacchetti a mano ---> namespace del lab
        +--> API REST (JSON su HTTP) ---> un controller finto
        +--> ssh ------------------------> reti, reti-b
```

## Le lezioni

Le lezioni di questo modulo sono previste e verranno scritte, collaudate e aggiunte al kit dopo la Tappa 1. Ognuna avrà da 3 a 6 problemi.

| Lezione | Il caso pratico | Forme previste | Tempo | Stato |
|---|---|---|---|---|
| 1 — Socket e Scapy | Un client e un server in Python, un pacchetto costruito campo per campo | Costruisci, Byte a byte | — | — |
| 2 — API REST | Leggere e cambiare la configurazione di un dispositivo finto via HTTP | Costruisci, Risposte | — | — |
| 3 — Ansible | La configurazione di rete di due VM descritta una volta sola | Costruisci, Guasto | — | — |

## La teoria

Andrà nel capitolo 63, *Automazione di rete*, nella Parte II del libro (da scrivere, vedi l'[indice del libro](../../../../docs/libro/README.md)).

---

← [Modulo 22](../22-sicurezza/README.md) · ↑ [Il percorso](../00-percorso.md) · → [Modulo 24](../24-osservabilita/README.md)
