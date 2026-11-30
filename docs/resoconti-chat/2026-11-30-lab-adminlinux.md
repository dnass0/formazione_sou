# Resoconto – 2026-11-30 – Creazione del lab AdminLinux

## Di cosa abbiamo parlato

1. Richiesta dell'utente: un lab come quello di scripting, ma sui **comandi**, molto più veloce (1–2 giorni), per ripassare tutti i comandi e i concetti della *Rocky Linux Admin Guide*, nella nuova cartella `AdminLinux`, con gli stessi dettagli e le stesse regole.
2. Claude ha estratto l'indice della guida (capitoli 3–15), ha progettato 15 lezioni (una per capitolo, più una prova finale nello stile dell'EX200) e ha scritto lezioni, `prepara.sh` e `verifica.sh`.

## Concetti spiegati

Nessuno: la sessione ha prodotto materiale, non lezioni.

## Decisioni prese

- Cartella unica `studio/AdminLinux/` con `lezioni/` (00–15) e `lab/` (`prepara.sh`, `verifica.sh`, `palestra/`).
- Quattro tipi di problema oltre alle previsioni: **Riga** (una riga di comando in `pN.sh`, provata in una copia di `dati/`), **Risposte** (`risposte.txt`, controllate con impronte sha256 per non avere soluzioni in chiaro nel repo), **Sistema** (stato della VM, correttore con `sudo`), **vi**; più problemi «Sulla VM» controllati a mano.
- Le lezioni «Sistema» si appoggiano fra loro: utenti della 06 → 07, 12, 15; disco e `vglab` della 08 → 15; servizio della 11 → 15.
- Serve un secondo disco virtuale da 2 GiB per le lezioni 08 e 15 (istruzioni `VBoxManage` in `00-percorso.md`) e una snapshot della VM prima di cominciare.
- Regole aggiunte a `CLAUDE.md`, sezione «Lab AdminLinux».
- Errori e parti obsolete della guida raccolti in `00-percorso.md` («Quando leggi la guida»): fra i nuovi, SIGKILL ≠ `Ctrl`+`d`, `Ctrl`+`z` = SIGTSTP e non SIGSTOP, `ifcfg` e `netstat` superati su Rocky 9, `yum-utils` → `dnf-plugins-core`.

## File creati o modificati

| File | Motivo |
|---|---|
| `studio/AdminLinux/lezioni/00-percorso.md` … `15-prova-finale.md` | Le 16 pagine del nuovo lab |
| `studio/AdminLinux/lab/prepara.sh` | Genera i dati delle lezioni (e i processi di prova della 09, i messaggi del journal della 11) |
| `studio/AdminLinux/lab/verifica.sh` | Correttore: righe di comando, risposte (impronte), stato del sistema |
| `studio/README.md` | Aggiunto AdminLinux |
| `CLAUDE.md` | Sezione «Lab AdminLinux» |
| `studio/AdminLinux/lezioni/14-software.md` | Problema 2 rifatto dopo il collaudo |
| `.gitignore` | Esclusi `palestra/*/dati/` e i file dei processi di AdminLinux |
| `docs/README.md` | Questo resoconto e il link al lab |

## Cose che devo fare io

- [ ] Snapshot della VM: `VBoxManage snapshot lab-rocky take prima-di-adminlinux` (VM spenta)
- [ ] Aggiungere il secondo disco da 2 GiB (istruzioni in `00-percorso.md`)
- [ ] Installare i pacchetti elencati in «Preparare la macchina»
- [ ] Commit e push, poi `git pull` sulla VM

## Domande aperte / da riprendere

- **Collaudo del kit (fatto da Claude sulla VM via ssh, con il permesso dell'utente, in `/tmp/collaudo-al`, poi cancellata):** per tutti i problemi Riga e Risposte (01–04, 10, 12/2, 13/4, 14/1) una soluzione giusta passa e una ingenua viene bocciata, con il motivo giusto (35 casi su 35). Collaudati anche 05 (vi), 01/3 e 04/3 (con una home finta), 09/1 e 09/2 (processi, zombie compreso), il journal della 11/2. Corretti: stampa dei valori su più righe nel correttore; problema 14/2 rifatto (`tree` e `dnf-plugins-core` erano già installati, ora si cercano `createrepo_c` e `words`).
- **Non collaudati**, perché `sudo` sulla VM chiede la password: i problemi «Sistema» con root (06, 07, 08, 11/1, 12/3, 13/2–3, 14/3, 15) e 12/1 (avrebbe toccato la crontab dell'utente). I loro comandi di controllo sono stati provati in sola lettura dove possibile. Se uno di questi boccia una soluzione che sembra giusta, sospettare prima il correttore.
- Sulla VM `/etc/hostname` è vuoto e manca `ipcalc` (è nell'elenco dei pacchetti da installare).
- Restano in sospeso le domande dei resoconti precedenti (lab di scripting, lezione 01, problema 0).
