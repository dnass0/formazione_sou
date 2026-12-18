---
tags:
  - lezione
  - reti
aliases:
  - Reti 09.2 — Prova di tappa
---
# Reti 09.2 — Prova di tappa

La prova che chiude la Tappa 1. **90 minuti, senza indizi e senza Claude**, con la sola documentazione locale (`man`, `--help`, `/usr/share/doc`), come all'EX200. Alla fine si riavviano le macchine e il correttore guarda cosa è rimasto. Dopo, e solo dopo, si guardano insieme i compiti bocciati: per ognuno ti verrà chiesto di prevedere perché.

```sh
# su tutte e due le VM, quando sei pronto a partire:
cd ~/formazione_sou/studio/lab/reti
sudo ./prepara.sh 09 2 && cd palestra/m09/l2      # parte il cronometro
# su reti, quando arrivi al compito 5:
sudo ./prepara.sh 09 2 --seme N --guasto           # N è in dati/variante.txt
```

> [!info] Le ipotesi
> - Le due VM sono come le hai lasciate alla fine dei moduli 08 e 09.1: le configurazioni fatte lì restano e non vanno rotte.
> - `reti` è `192.168.57.20`, `reti-b` è `192.168.57.21` sulla rete interna, con i profili della lezione 1.
> - Prima di cominciare, una fotografia delle due VM (sul Mac: `vagrant snapshot save reti prima-della-prova`, e lo stesso per `reti-b`).

## I compiti

| # | Dove | Compito |
|---|---|---|
| 1 | `reti-b` | Esporta `/srv/prova` (crealo, con dentro il file `esame.txt`) **solo** alla rete `192.168.57.0/24`, in sola lettura. Il servizio NFS parte all'avvio e firewalld lo lascia passare, in modo permanente, nella zona della scheda della rete interna. |
| 2 | `reti` | Con autofs e una **mappa diretta**, `/prova/dati` monta `192.168.57.21:/srv/prova` quando qualcuno ci entra. |
| 3 | `reti-b`, `reti` | Su `reti-b` l'utente `esame`, che entra solo con la chiave dell'utente `vagrant` di `reti`, senza password. |
| 4 | `reti` | Una zona permanente `prova`, per la sola sorgente `192.168.57.21`, che lascia passare solo `ssh`. |
| 5 | `reti` | **Guasto a tempo**: accendi la rete del guasto (comando sopra). Da `pc`, il servizio su `sito.esempio`, porta 80, non risponde. Scrivi in `risposte.txt` `namespace:` e `causa:` (una fra `risolutore`, `record`, `nat`, `inoltro`) e riparalo sul posto. Si controlla **prima** del riavvio. |
| 6 | tutte e due | Riavvia le due macchine. Tutto ciò che hai fatto nei compiti 1-4 deve funzionare ancora. |

## La verifica

```sh
sudo ../../../verifica.sh 09 2 5        # su reti, prima del riavvio
# poi riavvia reti e reti-b, e su tutte e due:
sudo ../../../verifica.sh 09 2          # tutti i compiti
```

Il correttore dice anche quanti minuti sono passati dall'inizio.

## Dopo la prova

Con Claude, uno per uno, i compiti bocciati: prima prevedi tu perché il correttore li ha bocciati, poi si guarda. Gli errori vanno nel Diario e nel registro del ripasso.

---

## Diario

Esito della prova, tempo impiegato, compiti bocciati e cosa li ha fatti capire.


---

← [Lezione 1](l1-networkManager.md) · ↑ [Modulo 09](README.md) · → [Modulo 10](../10-vlanBondingStp/README.md)
