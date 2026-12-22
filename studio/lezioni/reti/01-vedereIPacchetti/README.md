# Reti 01 — Vedere i pacchetti

Prima di studiare un protocollo bisogna poterlo vedere. In questo modulo costruisci la prima rete dentro la VM, due macchine finte collegate da un cavo finto, e guardi con `tcpdump` cosa ci passa: un pacchetto dentro l'altro, come buste dentro buste. Tappa 1, circa 2 ore. Prerequisiti: il [Capitolo 16](../../../../docs/libro/16-fondamenti-networking.md) (interfacce, indirizzi, porte, modello a strati).

## La rete

```text
   namespace alfa                       namespace beta
  +--------------+                     +--------------+
  |  lo          |                     |  lo          |
  |  veth-a  ----+---- cavo virtuale --+----  veth-b  |
  |  10.A.B.1/24 |      (coppia veth)  |  10.A.B.2/24 |
  +--------------+                     +--------------+
           tcpdump ascolta qui ^
```

Un **namespace di rete** è una copia separata della rete del kernel: interfacce, indirizzi, rotte e porte propri, come una macchina a sé, ma senza un altro sistema operativo. Una **coppia veth** (*virtual Ethernet*) è un cavo con due estremità: ciò che entra da una esce dall'altra. Le parole si scoprono nei problemi; qui servono solo per leggere il disegno.

## Le lezioni

| Lezione | Il caso pratico | Problemi | Forme | Tempo | Stato |
|---|---|---|---|---|---|
| [1 — Il primo cavo](l1-ilPrimoCavo.md) | Due macchine finte, un cavo finto, il primo ping visto dal filo | 0-4 | Previsioni, Costruisci, Risposte, Riga | 2 h | — |

## La teoria

Il modello OSI e TCP/IP, l'incapsulamento, i namespace e le coppie veth andranno nel [Capitolo 16](../../../../docs/libro/16-fondamenti-networking.md), dopo che li avrai scoperti.

---

↑ [Il percorso](../00-percorso.md) · → [Modulo 02](../02-ethernetArp/README.md)
