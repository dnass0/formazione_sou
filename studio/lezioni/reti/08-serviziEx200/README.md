# Reti 08 — Servizi EX200

I servizi di rete che l'EX200 chiede, trattati come protocolli: SSH (configurazione del server, chiavi, `scp` e `rsync`), NFS e autofs, chrony, le zone di firewalld. Qui si lavora **a mano su macchine vere**: la VM `reti` e la seconda VM `reti-b`, e il correttore guarda lo stato del sistema, anche dopo un riavvio. Tappa 1, circa 3 ore. Prerequisiti: moduli 05 e 07, il [Capitolo 26](../../../../docs/libro/26-ssh.md) (SSH) e il [Capitolo 25](../../../../docs/libro/25-firewalld.md) (firewalld).

## La rete

```text
          rete solo-host di VirtualBox 192.168.56.0/24
  +-------------------+                     +-------------------+
  | reti              |                     | reti-b            |
  | 192.168.56.10     |---------------------| 192.168.56.11     |
  | client NFS, autofs|   ssh 22 e 2222     | server NFS, sshd  |
  | client chrony     |   nfs 2049, ntp 123 | server chrony     |
  +-------------------+                     +-------------------+
     ^ vagrant ssh (scheda NAT, da non toccare)
```

```sh
vagrant up reti-b                                # sul Mac, una volta
vagrant ssh reti-b                               # per lavorare sul server
sudo ./verifica.sh 08 1 1                        # su reti E su reti-b: ognuna controlla la sua parte
```

## Le lezioni

| Lezione | Il caso pratico | Problemi | Forme | Tempo | Stato |
|---|---|---|---|---|---|
| [1 — SSH](l1-ssh.md) | Un server SSH su una porta in più, solo con le chiavi; una copia che conserva tutto | 0-2 | Previsioni, Sistema | 1 h | — |
| [2 — NFS e autofs](l2-nfsAutofs.md) | Una cartella condivisa montata all'avvio, le home montate quando servono, documenti in sola lettura | 1-3 | Sistema | 1 h | — |
| [3 — chrony e zone di firewalld](l3-chronyZone.md) | L'ora presa dal vicino, una zona per la rete del lab | 1-3 | Sistema, Risposte | 1 h | — |

## La teoria

SSH è nel [Capitolo 26](../../../../docs/libro/26-ssh.md), firewalld nel [Capitolo 25](../../../../docs/libro/25-firewalld.md); NFS e autofs (capitolo 27) e chrony (capitolo 28) sono da scrivere (vedi l'[indice del libro](../../../../docs/libro/README.md)).

---

← [Modulo 07](../07-nomiTraduzioni/README.md) · ↑ [Il percorso](../00-percorso.md) · → [Modulo 09](../09-reteSuRhel/README.md)
