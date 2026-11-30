---
tags:
  - lezione
  - adminlinux
aliases:
  - AdminLinux 15 — Prova finale
---
# AdminLinux 15 — Prova finale

Una simulazione nello stile dell'EX200: un elenco di richieste, due ore, nessun indizio, solo la documentazione locale. Alla fine la macchina si riavvia e si controlla tutto **dopo** il riavvio, come all'esame vero.

Ti servono: gli utenti della lezione 06 (non i loro nomi: qui ne crei di nuovi), il gruppo di volumi `vglab` della lezione 08, il servizio `lab-orologio` della lezione 11.

```sh
./prepara.sh 15 && cd palestra/l15
```

## La mappa

| # | Blocco | Stato |
|---|---|---|
| 1 | Utenti e accessi | — |
| 2 | La cartella del progetto | — |
| 3 | Cercare e archiviare | — |
| 4 | Pianificare, spazio, avvio | — |

## Le regole

- **Due ore.** Annota l'ora di inizio. Se finisci prima, ricontrolla.
- **Niente indizi e niente Claude** fino alla fine: solo `man`, `info`, `--help` e `/usr/share/doc`.
- **Niente correttore durante la prova.** Alla fine: `sudo systemctl reboot`, poi `sudo ../../verifica.sh 15`.
- Tutto deve sopravvivere al riavvio.

> [!info] Il contesto
> **Lo scenario.** All'EX200 ricevi una macchina e una lista di compiti. Un correttore automatico, dopo il riavvio, guarda solo il risultato: non come ci sei arrivato.
> - **Simulazione** (latino *simulare*, «rendere simile»): una prova costruita per somigliare a quella vera.
>
> **Perché conta.** All'esame un compito fatto a metà vale zero, e uno giusto che non sopravvive al riavvio pure.

---

## Blocco 1 — Utenti e accessi

1. Crea il gruppo `progetto` con GID 4000.
2. Crea gli utenti `marco` e `nadia`, con `progetto` come gruppo secondario.
3. Crea l'utente `oscar`, che non può entrare con una shell e non è in `progetto`.
4. La password di `marco`, `nadia` e `oscar` è `lab2026`.
5. L'account di `nadia` scade il 31 dicembre 2027.
6. Quando `nadia` accede, la sua umask è `077`.
7. `marco` può lanciare qualsiasi comando con `sudo` senza che gli venga chiesta la password.

## Blocco 2 — La cartella del progetto

8. Crea `/srv/progetto`, con gruppo `progetto`. Proprietario e gruppo hanno tutti i permessi, gli altri nessuno, e i file creati dentro prendono il gruppo `progetto`.
9. `oscar` può entrare in `/srv/progetto` e leggerne l'elenco, senza scriverci.

## Blocco 3 — Cercare e archiviare

10. Salva in `/root/grandi.txt` l'elenco, con percorso completo, dei file regolari sotto `/usr/share/doc` più grandi di 100 KiB.
11. Salva in `/root/servizi-ssh.txt` tutte le righe di `/etc/services` che contengono `ssh`, nell'ordine del file.
12. Crea `/root/sysconfig.tar.bz2`, un archivio compresso con bzip2 di `/etc/sysconfig`.

## Blocco 4 — Pianificare, spazio, avvio

13. Ogni giorno alle 14:23 `marco` lancia `/usr/bin/echo ciao` dalla sua crontab.
14. Nel gruppo di volumi `vglab` crea il volume logico `lvprova` di 200 MiB, formattato ext4, montato in modo permanente su `/mnt/prova`.
15. Il sistema si avvia in `multi-user.target`.
16. Il servizio `lab-orologio` resta installato, ma è fermo e non parte all'avvio.

---

**Verifica.** Dopo il riavvio: `sudo ../../verifica.sh 15`. Poi, con Claude, i compiti non passati: prima di correggerli, prevedi perché il correttore li ha bocciati.

**Dopo.** Quali compiti ti hanno preso più tempo, e perché? Quale comando hai cercato più a lungo nel manuale? Quali avresti sbagliato senza il riavvio finale?

---

## Diario

Ora di inizio e di fine, compiti passati e non passati, errori e cosa li ha fatti capire.

## Sintesi

Da scrivere a prova finita, con le tue parole.

---

← [Lezione 14](14-software.md) · ↑ [Il percorso](00-percorso.md)
