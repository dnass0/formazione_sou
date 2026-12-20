---
tags:
  - lezione
  - reti
aliases:
  - Reti 25.1 — La prova finale
---
# Reti 25.1 — La prova finale

La prova che chiude il lab. Due parti: nella prima costruisci da zero, con uno script, la rete di un'azienda con due sedi (tre ore); nella seconda ripari la rete di un cliente con tre guasti nascosti (novanta minuti). **Senza indizi e senza Claude**, con la sola documentazione locale (`man`, `--help`, `info`, `/usr/share/doc`, `ansible-doc` se ti serve). Dopo, e solo dopo, si guardano insieme i compiti bocciati: per ognuno ti verrà chiesto di prevedere perché.

```sh
cd ~/formazione_sou/studio/lab/reti
sudo ./prepara.sh 25 1 && cd palestra/m25/l1     # parte il cronometro della parte 1
cat dati/variante.txt
# quando arrivi alla parte 2:
sudo ./prepara.sh 25 1 --seme N --guasto          # N è in dati/variante.txt; parte il cronometro della parte 2
```

> [!info] Le ipotesi
> - Hai fatto tutti i moduli del lab. Si lavora nella VM «reti», nei namespace di rete.
> - **Parte 1.** Il tuo `p1.sh` costruisce tutta la rete del disegno, da zero, con i nomi dei namespace e gli indirizzi del disegno; le schede delle macchine finali (`a1`, `a2`, `w`, `db`, `ext`) si chiamano `eth0`. Il correttore, per ogni compito, cancella tutti i namespace, lancia `p1.sh` (al massimo due minuti) e accende i servizi del kit: su `ext` un sito sulla porta 80 che risponde con l'indirizzo da cui vede chi lo chiama; su `w` un sito sulla 80, un servizio sulla 22 e sulla 9000 un pozzo che legge tutto e risponde con quanti byte ha letto; su `db` un servizio sulla 5432. Per provarli a mano, dopo il tuo `p1.sh`: `sudo bash dati/servizi.sh`.
> - **Il DHCP in un namespace**, come nel modulo 06: prima di lanciare `dhclient` in `a1`, `a1` deve avere il suo `/etc/netns/a1/resolv.conf`, altrimenti `dhclient` riscrive quello della VM.
> - **Parte 2.** La rete del cliente la accende il kit (comando qui sopra), e il suo disegno è in `dati/LEGGIMI-PARTE2`. Va riparata sul posto: il correttore si accorge se è stata rifatta.
> - Al posto di `X`, `EIP` e `VNI` metti i valori di `dati/variante.txt`.

## Il disegno della parte 1

```text
                                    +------+  198.51.100.1/24      +-----+
                                    | inet |-----------------------| ext |  198.51.100.100/24
                                    +--+---+                       +-----+
                  203.0.113.1/30 ------+  +------ 203.0.113.5/30
                                       |  |
                  203.0.113.2/30 +-----+  +-----+ 203.0.113.6/30
                            +----+--+          +-+----+
                            |  ra   |==========|  rb  |   VXLAN VNI, UDP 4789, sopra internet
                            +---+---+ .250.1/30+-+--+-+   10.X.250.1/30 e 10.X.250.2/30
         un cavo, VLAN 10 e 20  |      .250.2/30 |  |
                            +---+---+     pub    |  |  priv
                            |  swa  |  10.X.101.1/24  10.X.102.1/24
                            +-+---+-+            |  |
                      VLAN 10 |   | VLAN 20  +---+-+ +-+----+
                         +----+   +----+     |  w  | |  db  |
                         | a1 |   | a2 |     +-----+ +------+
                         +----+   +----+   10.X.101.10 10.X.102.20
          ra: 10.X.10.1/24 (VLAN 10), 10.X.20.1/24 (VLAN 20)    w, su internet: EIP
          a1: DHCP, da 10.X.10.100 a 10.X.10.199                 (l'EIP non è su w)
          a2: 10.X.20.20/24
```

## I compiti

| # | Parte | Compito |
|---|---|---|
| 1 | 1 | **La sede A.** Fra `swa` e `ra` un cavo solo, che porta la VLAN 10 e la VLAN 20; `a1` è nella VLAN 10, `a2` nella 20, e le due VLAN si parlano solo passando da `ra`. `a1` prende indirizzo, uscita e DNS dal DHCP di `ra` (da `10.X.10.100` a `10.X.10.199`; uscita e DNS `10.X.10.1`). Il DNS di `ra` risponde `web.lab` = `10.X.101.10` e `db.lab` = `10.X.102.20`. Su internet la sede A esce con l'indirizzo di `ra`, `203.0.113.2`. |
| 2 | 1 | **La sede B, un VPC fatto in casa.** `rb` con la sottorete pubblica (`w`) e quella privata (`db`), come nel modulo 21: da internet `w` si raggiunge su `EIP`, che `rb` traduce uno a uno nell'indirizzo di `w` (l'EIP non sta su un'interfaccia di `w`, e `w` vede l'indirizzo vero di chi lo chiama); su internet `w` esce con `EIP`, `db` con l'indirizzo di `rb`, `203.0.113.6`; da internet `db` non si raggiunge. `inet` sa che `EIP` sta dietro `rb`. |
| 3 | 1 | **Il tunnel.** Una VXLAN con identificativo `VNI` fra `ra` e `rb`, sopra internet, con `10.X.250.1/30` su `ra` e `10.X.250.2/30` su `rb`, e le rotte fra le due sedi attraverso il tunnel. La MTU del tunnel è la più grande che non obbliga a frammentare i pacchetti su internet: un megabyte da `a2` a `w` arriva intero, e `ra` non frammenta niente. |
| 4 | 1 | **Il firewall di `rb`**, con stato. Da internet passa solo la 80 di `w`. Dalla sede A: verso `w` la 80 e la 9000, da tutte e due le VLAN; verso `db` la 5432, solo dalla VLAN 20. `w` e `db` escono su internet. Tutto il resto, da fuori del VPC, no. I compiti 1-3 devono continuare a passare. |
| 5 | 2 | **La rete del cliente**, a tempo: tre guasti, in strati diversi, ognuno di uno di questi tipi: `vlan` (una porta dello switch nella VLAN sbagliata), `rotta` (una macchina con l'uscita sbagliata), `icmp` (non passano dei messaggi ICMP che servono), `nat` (un inoltro di porta sbagliato), `stato` (il firewall non riconosce le risposte), `dns` (un nome che porta all'indirizzo sbagliato), `servizio` (un servizio che ascolta sull'indirizzo sbagliato), `dhcp` (il DHCP dà un'informazione sbagliata). Scrivi in `risposte.txt` la riga `guasti: A, B, C` con i tre tipi, in qualunque ordine, e ripara la rete sul posto. Cosa vuol dire «funziona» è in `dati/LEGGIMI-PARTE2`. |

## La verifica

```sh
sudo ../../../verifica.sh 25 1 1        # ... fino a 4: la parte 1, ogni volta da zero con p1.sh
sudo ../../../verifica.sh 25 1 5        # la parte 2, sulla rete del cliente accesa e riparata
sudo ../../../verifica.sh 25 1          # tutti i compiti (prima il 5, che legge la rete accesa)
```

Il correttore dice anche quanti minuti sono passati dall'inizio di ogni parte (tre ore la prima, novanta minuti la seconda).

## Dopo la prova

Con Claude, uno per uno, i compiti bocciati: prima prevedi tu perché il correttore li ha bocciati, poi si guarda. Gli errori vanno nel Diario e nel registro del ripasso.

---

## Diario

Esito della prova, tempo impiegato per ogni parte, compiti bocciati e cosa li ha fatti capire.


---

↑ [Modulo 25](README.md)
