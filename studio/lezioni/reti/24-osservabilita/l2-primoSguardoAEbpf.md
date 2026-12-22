---
tags:
  - lezione
  - reti
aliases:
  - Reti 24.2 — Primo sguardo a eBPF
---
# Reti 24.2 — Primo sguardo a eBPF

`ss` e `tcpdump` mostrano lo stato di adesso e i pacchetti sul filo. Non dicono quale processo ha aperto una connessione che è già chiusa, quanto è durata, quali segmenti il kernel ha dovuto ritrasmettere. eBPF permette di fare queste domande al kernel mentre lavora, senza fermarlo e senza cambiarlo. Qui scopri cosa fanno i programmi di un'applicazione, e trovi dove una rete perde pacchetti.

```sh
cd ~/formazione_sou/studio/lab/reti
sudo ./prepara.sh 24 2 && cd palestra/m24/l2
cat dati/variante.txt
```

> [!info] Le ipotesi di tutta la lezione
> - Hai fatto i moduli 01 (i filtri di `tcpdump`), 05 (TCP), 14 (nftables), 19 (ritrasmissioni, `ss -ti`) e la lezione 1 di questo modulo.
> - **bpftrace** (pacchetto `bpftrace`, installato dal provisioning) gira come root **sulla VM, fuori dai namespace**: le sonde del kernel vedono i processi di tutti i namespace. Con il pacchetto arrivano anche dei programmi pronti, in `/usr/share/bpftrace/tools/` (ognuno ha la sua pagina di manuale, per esempio `tcplife.bt(8)`; il linguaggio è spiegato in `/usr/share/doc/bpftrace/`, in `tutorial_one_liners.md` e `reference_guide.md`).
> - **Gli avvisi di bpftrace** (`WARNING`) su Rocky 9 sono normali: uno dice che il kernel (5.14) è più vecchio del minimo che bpftrace garantisce (5.15), altri riguardano come sono scritti i programmi pronti. Qui le sonde funzionano lo stesso; guarda le righe che vengono dopo.
- **La rete del problema 1** (accesa da `prepara.sh`): `app` (`10.X.27.10`) e `inet`, che fa da internet. In `app` girano quattro programmi dell'applicazione, ognuno con il suo nome. Le destinazioni previste sono in `dati/variante.txt`.
> - **La rete del problema 2** (accesa con `--guasto`): `cli` (`10.X.30.20`) - `r` - tre server, `s1` (`10.X.31.10`), `s2` (`10.X.32.10`) e `s3` (`10.X.33.10`). In `cli` il programma `copia` manda mezzo megabyte a ogni server, sulla porta 5001, ogni cinque secondi. Accendere una rete spegne l'altra.

## La mappa

| # | Problema | Tipo | Stato |
|---|---|---|---|
| 0 | Previsioni — sonde, mappe, i programmi pronti | Previsioni | — |
| 1 | `risposte.txt` — cosa fa davvero l'applicazione | Risposte | — |
| 2 | Le copie che vanno piano | Guasto | — |

---

## Problema 0 — Previsioni

**Situazione.** La rete del problema 1 è accesa da `prepara.sh`.

> [!info] Il contesto
> **Lo scenario.** Nel 1992 i filtri di `tcpdump` (modulo 01) diventarono piccoli programmi eseguiti dentro il kernel, per scartare subito i pacchetti che non interessano: BPF. Dal 2014 quell'idea è diventata generale, e oggi la usano gli strumenti di osservabilità, i firewall e le reti di Kubernetes (Cilium).
> - **BPF** (*Berkeley Packet Filter*, «filtro di pacchetti di Berkeley», dall'università dove nacque) ed **eBPF** (*extended*, «esteso»): programmi piccoli che il kernel controlla prima di accettarli (il **verificatore**: niente cicli infiniti, niente accessi alla memoria fuori posto) e poi esegue quando succede un evento.
> - **Sonda** (*probe*): il punto del kernel a cui si attacca il programma. Un **tracepoint** è un punto messo apposta dagli sviluppatori del kernel, con nome e campi stabili (per esempio `tcp:tcp_retransmit_skb`, «TCP ritrasmette un segmento»); una **kprobe** (*kernel probe*) si attacca a qualunque funzione del kernel, ma cambia da una versione all'altra.
> - **Mappa** (*map*): la memoria che il programma nel kernel e il programma che lo ha caricato condividono, per esempio un conteggio per nome di processo.
> - **bpftrace**: un linguaggio per scrivere questi programmi in una riga, nella forma `sonda /condizione/ { azioni }`, simile ad `awk`. `comm` è il nome del processo che ha fatto scattare la sonda, `pid` il suo numero; `@nome[chiave] = count()` conta in una mappa, che bpftrace stampa alla fine.
>
> **Perché conta.** Molte domande sulla rete di una macchina («chi apre queste connessioni?», «perché questo trasferimento ritrasmette?») hanno la risposta nel kernel, in un momento preciso, e spariscono un attimo dopo: eBPF le prende mentre succedono.

**Compito.** Per ogni riga scrivi **prima** cosa ti aspetti, poi lanciala.

```sh
sudo bpftrace -l 'tracepoint:tcp:*'                       # quali punti offre il kernel per TCP?
sudo bpftrace -lv 'tracepoint:sock:inet_sock_set_state'   # quali campi ha questo?
sudo bpftrace -e 'tracepoint:syscalls:sys_enter_connect { @[comm] = count(); } interval:s:10 { exit(); }'
                                                          # chi chiama connect in dieci secondi, e quante volte?
ls /usr/share/bpftrace/tools/                             # quali programmi pronti ci sono?
sudo timeout -s INT 20 bpftrace /usr/share/bpftrace/tools/tcpconnect.bt
                                                          # quali colonne? chi si collega a chi?
sudo timeout -s INT 30 bpftrace /usr/share/bpftrace/tools/tcplife.bt
                                                          # e qui? cosa misura in più?
sudo ip netns exec app ss -tnp                            # e ss, nello stesso momento: cosa vede, cosa no?
```

**Verifica.** A mano, con Claude.

**Dopo.** Perché `tcpconnect.bt`, lanciato fuori dai namespace, vede le connessioni di `app`? Cosa vede `tcplife.bt` che `ss` non può vedere? Perché le sonde `tracepoint` sono più sicure da usare in uno script che deve durare anni, rispetto alle `kprobe`?

---

## Problema 1 — Cosa fa davvero l'applicazione

**Situazione.** L'applicazione di `app` dovrebbe parlare solo con le destinazioni previste di `dati/variante.txt`. Il gruppo della sicurezza vuole sapere se è vero, e il gruppo della rete vuole qualche numero per dimensionare i collegamenti.

> [!info] Il contesto
> **Lo scenario.** Una macchina compromessa spesso ha un processo con un nome che sembra innocuo e che apre ogni tanto una connessione breve verso l'esterno, per prendere ordini: `ss` la vede solo nel momento in cui è aperta, i flussi non dicono quale processo l'ha aperta.
> - **Il nome di un processo** (`comm`, da *command*): i primi 15 caratteri del nome del programma, che un processo può anche cambiarsi da solo. È quello che vedono `ps -o comm` e le sonde.
> - **I programmi pronti di bpftrace** misurano cose diverse: chi apre connessioni TCP, chi le accetta, quanto dura e quanto porta ogni connessione quando si chiude, chi ritrasmette. UDP non ha connessioni: per vederlo serve guardare le chiamate di sistema che mandano i datagrammi, o il filo.
>
> **Perché conta.** Sapere quale processo parla con chi è la base sia per la sicurezza (cosa non dovrebbe esserci) sia per la rete (quanto traffico porta ogni pezzo dell'applicazione).

**Compito.** In `risposte.txt`, una riga per chiave:

```text
processo_sconosciuto: ...
sua_destinazione: ...
connessioni_al_minuto_di_aggiorna: ...
kilobyte_per_connessione_di_sincro: ...
porta_di_metriche: ...
```

- `processo_sconosciuto`: il nome (`comm`) del processo che si collega a una destinazione non prevista;
- `sua_destinazione`: quella destinazione, nella forma `INDIRIZZO:PORTA`;
- `connessioni_al_minuto_di_aggiorna`: quante connessioni apre in un minuto il processo `aggiorna`;
- `kilobyte_per_connessione_di_sincro`: quanti kilobyte (da 1024 byte) manda il processo `sincro` in ogni sua connessione;
- `porta_di_metriche`: la porta UDP a cui il processo `metriche` manda i suoi datagrammi.

**Verifica.** `sudo ../../../verifica.sh 24 2 1`

<details><summary>Indizio 1</summary>

Fra i programmi pronti delle Previsioni, quale mostra chi si collega a chi, e quale quanti byte porta una connessione? Lasciali girare almeno un minuto: alcuni processi si collegano di rado.

</details>

<details><summary>Indizio 2</summary>

`metriche` non compare? Che protocollo usa, e quale chiamata di sistema usa un programma per mandare un datagramma senza connessione? Cerca fra le sonde `tracepoint:syscalls:*`, e guarda con `-lv` i campi di quella giusta. Oppure: dove passa quel datagramma, e chi lo può vedere sul filo?

</details>

**Dopo.** Il processo sconosciuto aveva un nome scelto per non dare nell'occhio: come lo distingueresti, su una macchina vera, da un processo del sistema con lo stesso nome (pensa al suo processo padre, al suo eseguibile in `/proc/PID/exe`)? Cosa cambierebbe se si collegasse con HTTPS a un indirizzo di un grande cloud?

---

## Problema 2 — Le copie che vanno piano

**Situazione.** Accendi la rete con il comando di `dati/variante.txt`. Le copie di `cli` verso i tre server dovrebbero essere veloci tutte e tre. Una attraversa un guasto di rete: in un punto solo si perdono pacchetti. Un altro server è lento per conto suo, perché il suo programma chiude tardi le connessioni: quello non è un guasto di rete, e resta com'è.

> [!info] Il contesto
> **Lo scenario.** «Va piano» è la segnalazione più comune e più vaga. Le cause stanno in due famiglie molto diverse: la rete perde o rallenta i pacchetti, e allora TCP ritrasmette; oppure l'applicazione dall'altra parte è lenta, e allora la rete è a posto e aspetta. Le ritrasmissioni separano le due famiglie.
> - **Ritrasmissione** (modulo 19): TCP rimanda un segmento di cui non ha avuto conferma. Ogni ritrasmissione è un segmento che la rete ha perso (o ha consegnato così tardi da sembrare perso).
>
> **Perché conta.** Cercare il guasto nella rete quando è l'applicazione a essere lenta, o il contrario, fa perdere ore e porta a «riparare» la cosa sbagliata.

**Compito.** Trova il guasto, scrivilo in `risposte.txt` e riparalo sul posto, senza rifare la rete e senza toccare il server lento:

```text
server_con_le_ritrasmissioni: ...
macchina_del_guasto: ...
server_lento_senza_ritrasmissioni: ...
```

- `server_con_le_ritrasmissioni`: il server verso cui `cli` ritrasmette (`s1`, `s2` o `s3`);
- `macchina_del_guasto`: il namespace in cui si perdono i pacchetti;
- `server_lento_senza_ritrasmissioni`: il server lento per conto suo.

Il correttore legge le risposte, controlla che la rete sia quella accesa da `prepara.sh` (riparata, non rifatta), ferma `copia` e manda da `cli` tre volte un megabyte a ogni server, ognuno su una connessione nuova, contando i segmenti ritrasmessi da ogni connessione: verso ogni server, almeno una delle tre deve averne zero. Poi controlla che il server lento abbia ancora il programma del kit.

**Verifica.** `sudo ../../../verifica.sh 24 2 2`

<details><summary>Indizio 1</summary>

Prima chi: fra i programmi pronti delle Previsioni, quale mostra le ritrasmissioni, e verso chi? E quanto dura una connessione verso ognuno dei tre server?

</details>

<details><summary>Indizio 2</summary>

Poi dove: fra `cli` e quel server, quali macchine attraversa un pacchetto, e in quali di queste qualcosa potrebbe scartarlo (moduli 14 e 19)?

</details>

**Dopo.** Perché `tcpdump` su `cli` avrebbe mostrato le ritrasmissioni, ma non dove si perdono i pacchetti? Cosa avrebbe mostrato `tcpdrop.bt`, o la sonda `skb:kfree_skb`, sulla macchina giusta? Quanto costa al kernel tenere accesa una sonda su ogni pacchetto, rispetto a una sulle sole ritrasmissioni?

---

## Diario

Domande numerate, risposte e correzioni di questa lezione.


---

← [Lezione 1](l1-flussiEContatori.md) · ↑ [Modulo 24](README.md)
