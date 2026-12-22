---
tags:
  - lezione
  - git
aliases:
  - gitPractice — Il percorso
---
# gitPractice — Il percorso

Un lab veloce sui quattro esercizi Git dell'Academy (merge, conflitti e riscrittura della storia), più un problema su due remote per lo stesso progetto. Funziona come il [lab AdminLinux](../adminLinux/00-percorso.md): ogni problema descrive una situazione e il risultato atteso, non i comandi per ottenerlo. Si lavora sulla VM `lab-rocky`, con il `git` di Rocky (2.52).

## La mappa

| # | Lezione | Il caso pratico | Tipo | Durata | Stato |
|---|---|---|---|---|---|
| 01 | [Merge, conflitti e storia](01-merge-conflitti-storia.md) | I quattro esercizi Git dell'Academy, più due remote e il loro specchio | Repository, Script, Risposte a parole | 3 ore | ⏳ |

Stati: ✅ fatto · ⏳ in corso · — da fare.

Dal 22/12/2026 i numeri dei problemi sono quelli degli esercizi dell'Academy (1-4) e i due remote sono il problema **Bonus**. Nei resoconti e nelle sessioni registrate prima di questa data valgono i numeri vecchi: Bonus era il 2, e gli attuali 2, 3 e 4 erano il 3, il 4 e il 5.

## I tipi di problema

| Tipo | Cosa consegni | Come si controlla |
|---|---|---|
| **Repository** | Un repository in `palestra/l01/pN/` nello stato richiesto: commit, genitori, file | `../../verifica.sh 01 N` lo guarda dall'esterno, senza modificarlo |
| **Sessione** | Il terminale registrato in `palestra/l01/sessione-pN.txt`: è la prova che chiede l'Academy | `verifica.sh` cerca il conflitto e la sua risoluzione |
| **Script** (facoltativo) | `palestra/l01/allinea.sh` | `verifica.sh` lo prova su server usa e getta |
| **Risposte a parole** | Un file `.md` scritto da te | A mano, con Claude |

```sh
cd ~/formazione_sou && git pull
cd studio/lab/gitPractice
./prepara.sh 01          # crea i repository dei problemi 2-4 e Bonus in palestra/l01
cd palestra/l01
../../verifica.sh 01 2   # il correttore, problema 2
../../verifica.sh stato  # cosa è già pronto
```

Se un tentativo rovina un repository, `../../prepara.sh 01 N` lo ricrea da zero (solo i problemi 2-4 e Bonus; per il Bonus anche i due server in `remoti/`. Il repository del problema 1 è tuo e non viene mai toccato). Le sessioni e le risposte stanno fuori dai repository e restano.

**Non leggere `verifica.sh` e `prepara.sh`:** contengono i controlli, e i controlli dicono troppo.

**I repository della palestra non vanno su GitHub** (sono esclusi in `.gitignore`: un repository dentro un altro diventerebbe un «sottomodulo» a metà). Ci vanno invece `sessione-p1.txt`, `sessione-p4.txt`, `risposte-p4.md` e `allinea.sh`: sono le prove da consegnare.

## Preparare la macchina

Git sulla VM è già installato, ma prima di un commit vuole sapere **chi sei**: nome ed e-mail finiscono dentro ogni commit. Se non l'hai mai configurato, al primo commit Git si ferma e ti dice lui cosa lanciare. Leggi il messaggio, non saltarlo.

## Come funziona un problema

1. **Situazione** e riquadro **Il contesto**: le parole del mestiere.
2. **Compito:** cosa deve risultare.
3. **Il tuo tentativo:** `man git-merge`, `git help -a`, `git <comando> -h`. All'esame non c'è internet: abituati al manuale anche qui.
4. **Indizi:** riquadri chiusi, uno alla volta.
5. **Verifica** e **Dopo**.

Le regole per lavorarci con Claude sono in [`CLAUDE.md`](../../../CLAUDE.md), sezioni «Lezioni di scripting a problemi» e «Lab AdminLinux».

## Le fonti

| Fonte | Cosa ho preso |
|---|---|
| Esercizi Git dell'Academy (17/12/2026) | I quattro compiti, nell'ordine e con il `foo.yaml` del testo (problemi 1-4) |
| Richiesta dell'utente (17/12/2026) | Il problema Bonus: due remote, specchio, automazione |
| *Pro Git*, cap. 3 (branching e merge) | Le parole del riquadro «Il contesto» |
| `man git-merge`, `man git-filter-branch`, `man git-push`, `man git-clone`, `man git-remote` (git 2.52, sulla VM) | Le sezioni citate negli indizi |

---

↑ [Studio](../../README.md) · → [Lezione 01](01-merge-conflitti-storia.md)
