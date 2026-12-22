# Resoconto – 2026-12-21 – Collaudi del lab di reti

## Di cosa abbiamo parlato

1. Controllo del lavoro della routine Cloud «Costruire il lab di reti (ramo lab-reti)», partita il 18/12. La sessione ha finito il 20/12 alle 22:15 con tutti i 25 moduli (35 commit), ma GitHub ha rifiutato ogni push (errore 403: Claude non ha i permessi di scrittura sul repository). I commit sono arrivati con il file `lab-reti.bundle`, importato nel ramo locale `lab-reti`.
2. Domanda: facendo tu il push a mano, si può evitare che Claude compaia come coautore? Sì: la riga `Co-Authored-By` sta nel messaggio dei commit. È stata tolta dai 35 commit del Cloud, che ora hanno te come autore.
3. Collaudo sulla VM, con una VM separata («reti» e poi «reti-b», in una cartella fuori dal repo). Per ogni problema una soluzione giusta (deve passare) e una ingenua (deve essere bocciata); le soluzioni restano fuori dal repo. **Tappa 1 finita**: moduli 01–09 collaudati (08 e 09, prova di tappa compresa, anche dopo il riavvio delle due VM) e pagine di manuale citate verificate sulla VM. Poi la Tappa 2, dal modulo 10.
4. Il ripasso quotidiano e settimanale si fa in un'altra sessione, per non consumare effort qui.
5. A metà giornata: i push sui rami di lavoro li faccio io; su `main` resta tuo.
6. La porta 2222 serviva alla tua VM: la VM di collaudo è passata alla 2299 (reti-b alla 2298).
7. Regola solo per questo collaudo: all'80% di uso fermarsi e chiedere. Claude non può leggere la percentuale d'uso: la soluzione la trovi tu (con `/usage`).
8. Tappa 2: collaudati sulla VM i moduli 10 (VLAN, bonding, STP), 11 (MTU e tunnel), 12 (OSPF con FRR 8.5.3), 13 (BGP), 14 (nftables), 15 (DNS e DNSSEC), 16 (TLS) 17 (WireGuard e IPsec, mai provati nel container) e 18 (HTTP e HAProxy). Il modulo 19 (prestazioni) è provato: la logica dei correttori è giusta, ma le soglie di banda e di ritardo di 19.2 e 19.3 non reggono sulla VirtualBox del Mac (timer imprecisi). Verso le 13:30 il Mac è andato in sospensione e VirtualBox ha messo in pausa tutte le VM, anche la tua «Rocky (EFI)», che non ho toccato. Sono ripartite da sole quando il Mac si è svegliato.
9. Modulo 20 (container e Kubernetes), sulla terza VM «reti-docker» (porta 2297, Docker 29.10.2, kind 0.33, kubectl 1.37). Per farle posto ho spento «reti» e «reti-b». Collaudati 14.3.1 (Docker crea la catena vuota `DOCKER-USER`) e la lezione 20.1 (previsioni e problemi 1 e 2). Per la 20.2 il cluster kind si crea in meno di 2 minuti. Mi sono fermato qui: domani 20.2 e 20.3, poi i moduli 21-25.
10. 22/12: un riavvio del Mac ha cancellato la cartella temporanea del collaudo (soluzioni di prova, configurazione delle VM, chiavi ssh). I commit erano già su GitHub e non si è perso niente del kit. Le tre VM vecchie non erano più raggiungibili senza le chiavi: le ho cancellate e ricreate dal Vagrantfile del kit, che così è stato provato di nuovo da zero. Ora tutto il materiale del collaudo sta in `/Users/dnasso/collaudo-lab-reti`, fuori dal repo, in una cartella che un riavvio non cancella. Ho riscritto le soluzioni dei moduli 20-25 (dalla trascrizione quelle già pronte, le altre nuove).

## Guasti del kit trovati e corretti

Tutti invisibili nel container del Cloud, dove il collaudo era stato fatto:

- L'utente della box è `rocky`, non `vagrant` (provisioning, lezioni 08, 09, 20, 23).
- `ip link add eth0 netns X type veth ...` risponde «File exists» sul kernel di Rocky: il nome viene controllato nel namespace di chi lancia, dove `eth0` esiste. Tutto il kit ora crea i cavi dall'interno del namespace (`ip -n X link add`); nella lezione 01.1 c'è un indizio per chi incontra l'errore.
- `rp_filter` è acceso nei namespace nuovi di Rocky e blocca l'instradamento asimmetrico del 03.2.3: aggiunto un indizio; `kernel-doc` nel provisioning per leggere `ip-sysctl.rst`.
- Guasto IPv6 (04.1.4): il correttore ora aspetta l'annuncio del router e il controllo dei doppioni prima di provare.
- `ncat` 7.92 non tiene aperto l'ascolto UDP con `-k` (05.1.2): sostituito con un socket Python.
- SELinux non lascia rileggere a `dhclient` le concessioni in `/tmp`: il client «che ricorda» ripartiva sempre da zero (06.1.1). Ora le concessioni stanno in `/var/lib/dhclient/`; nota nel LEGGIMI.
- `dhclient-script` di Rocky aggiunge 60 s alla durata della concessione: il correttore accetta fino a 660 s.
- Due moduli definivano una funzione `_dig`: vinceva l'ultimo caricato e il 07.1.2 non passava mai.
- La box è costruita senza documentazione: 113 pacchetti (bash, coreutils, chrony, NetworkManager, tcpdump, man-pages…) erano senza pagine di manuale. Il provisioning ora li aggiorna o reinstalla. Su Rocky `tcpdump` è in sezione 8: corrette le citazioni.
- La box spegne `remote-fs.target`: i montaggi NFS di `fstab` non partivano all'avvio. Ora lo accende il provisioning.
- La box spegne la password di SSH per tutti: il blocco `Match` per `ospite` (08.1.1) non serviva. `prepara.sh 08 1` la riaccende per gli altri utenti su reti-b.
- Il correttore di chrony accettava righe in `/etc/chrony.d/`, cartella che `chronyd` di Rocky non legge: ora legge solo ciò che legge `chronyd`.
- L'ordine del manifesto del 08.1.2 cambiava con la lingua del sistema (`LC_ALL=C sort`).
- `nmcli -g` scrive i due punti degli indirizzi IPv6 come `\:`: il 09.1.1 bocciava l'indirizzo giusto.
- Prova di tappa, compito 1: il client NFS riusa la connessione a reti-b che ha già dal modulo 08, quindi reti-b vedeva il montaggio arrivare da `192.168.56.10` e una soluzione perfetta veniva bocciata. Ora l'esportazione vale per `192.168.57.0/24` e per `reti`, e le ipotesi della prova spiegano perché (`nfs(5)`, `max_connect`).
- Pagine citate che non contenevano ciò che la lezione cercava: aggiunti i rimandi a `nm-settings-nmcli(5)` (rotte) e `mount(8)` (`_netdev`).
- Tolti dal kit due registri di collaudo del Cloud che contenevano i nomi dei casi ingenui.
- 11.3.2: riparando una sola delle due macchine con l'MTU sbagliata tutti i download passavano, perché TCP usa l'MSS più piccolo dei due capi. Il correttore ora prova anche un ping con DF grande quanto l'MTU di ogni macchina.
- 11.2, previsioni: nei namespace fatti a mano IPv6 era acceso e le catture si riempivano di NDP e MLD. Aggiunta una riga che lo spegne.
- 12.1.2 e 12.3.2: il controllo «nessun Hello OSPF» ascoltava 2–3 s, ma con i tempi di fabbrica gli Hello partono ogni 10 s, quindi la soluzione sbagliata passava spesso. Ora ascolta 11 s.
- 13.1: FRR rimanda le strade anche al vicino da cui le ha imparate, e un indizio della lezione diceva il contrario: corretti l'indizio e il riquadro del contesto.
- 13.1.2, 13.2.2, 13.3.2: nei namespace di Rocky `rp_filter` vale 1, quindi un router che risponde da un indirizzo di transito non annunciato in BGP viene scartato, e la strada completa non si poteva seguire. Ora si controllano i primi salti, quelli che dicono la strada scelta.
- 13.2.1 e seguenti: il controllo «niente transito» passava anche senza filtro, perché guardava solo il primo istante dopo il cavo spento. Ora guarda per 10 secondi.
- 13.2.3: FRR 8.5 rifiuta `no set as-path prepend 64510 64510`, quindi uno dei guasti non si accendeva. Corretto in `no set as-path prepend`.
- 15.3 (DNSSEC): il kit cercava le chiavi con un nome sbagliato e ne creava di nuove a ogni firma; l'ancora del risolutore era un file che il registro riscrive, quindi un guasto si riparava da solo; il guasto delle firme scadute non si accendeva mai (`dnssec-signzone` rifiuta di scrivere firme scadute senza `-P`).
- 16.3.2: con la coppia «eku scaduto» il secondo certificato del client cancellava il primo, e sul sistema restava una causa sola.
- 18.2.1: il correttore leggeva il certificato nel formato di OpenSSL 3.0 («O = web1»), ma la VM ha OpenSSL 3.5 («O=web1»): bocciava anche la soluzione giusta.
- 18.3.2: la lezione diceva che senza `alpn` HAProxy resta su HTTP/1.1; HAProxy 2.8 invece offre da solo `h2,http/1.1` (manuale locale). Frase corretta.
- Nota sulla VM: la box è Rocky 9.8, ma il provisioning del kit, che installa dai repository correnti, ha portato la box a Rocky 9.9 (OpenSSL 3.5, kernel 5.14.0-741). Le note del collaudo ora dicono 9.9.
- 12.2.1: il correttore leggeva le strade 2 s dopo le prime rotte, ma FRR rimanda i ricalcoli fino a 5 s e le rotte finali arrivavano dopo circa 15 s. La risposta giusta veniva bocciata. Ora aspetta che le rotte restino ferme per 7 s.

## Concetti spiegati

Nessuno: la sessione è stata solo di collaudo.

## Decisioni prese

- Push: sui rami di lavoro lo fa Claude, dal Mac; su `main` lo fai tu.
- Niente riga `Co-Authored-By` di Claude nei commit; autore dei commit sempre tu.
- Collaudi su VM separate, distrutte alla fine; le soluzioni di collaudo non entrano nel repo.
- Il ripasso di oggi si fa in un'altra sessione.

## File creati o modificati

Sul ramo `lab-reti` (già su GitHub):

- `studio/lab/reti/Vagrantfile`: utente `rocky`, `kernel-doc`, pagine di manuale recuperate, `remote-fs.target`, riavvio di NetworkManager.
- `studio/lab/reti/lib/comune.sh`, `moduli/m01.sh`…`m25.sh`: cavi creati dal namespace, pulizia dei demoni orfani.
- `studio/lab/reti/moduli/m04.sh`, `m05.sh`, `m06.sh`, `m08.sh`, `m15.sh`: le correzioni elencate sopra.
- `studio/lezioni/reti/01-…/l1-ilPrimoCavo.md`, `03-…/l2-instradare.md`: due indizi nuovi.
- `studio/lab/reti/COLLAUDO.md`: esiti del collaudo sulla VM, problema per problema.

Su `main`:

- `docs/resoconti-chat/2026-12-21-collaudi-lab-reti.md`: questo resoconto.

## Cose che devo fare io

- [x] Scaricare `lab-reti.bundle` dalla sessione Cloud in `~/Downloads`.
- [ ] Decidere come limitare l'uso al 80% durante il collaudo.
- [ ] Dopo il collaudo: decidere se portare `lab-reti` su `main`, poi fare il push di `main`.
- [ ] Ripasso quotidiano e settimanale del 21/12, in un'altra sessione.
- [ ] Decidere se collaudare tu 21.3 con un conto AWS vero (budget, Terraform e destroy): io non posso farlo.

## Domande aperte / da riprendere

- **Da decidere (modulo 19):** sulla VM i timer sono imprecisi (un `sleep` di 1 ms dura fino a 8-22 ms), e le misure di banda cambiano molto. BBR senza `fq` resta a 2 Mbit/s; HTB con il burst predefinito non dà la banda alle classi. Così la soglia di 20 Mbit/s di 19.2.1, e quelle di 5 Mbit/s e 30 ms di 19.3, bocciano anche le soluzioni giuste. Rimedi possibili: `fq` su `srv` e burst più grandi nel compito, soglie relative o più larghe, oppure la migliore di tre misure. Dettagli e misure in `COLLAUDO.md`, righe 19.x.
- **Da sapere:** dal 22/12 le VM del collaudo e le soluzioni stanno in `/Users/dnasso/collaudo-lab-reti` (fuori dal repo). A collaudo finito la cartella si cancella, insieme alle VM.
- Restano dal resoconto del 18/12: la seconda scheda si dichiara dentro la VM o altrove; ripasso settimanale, mensile e recupero; `vagrant halt` forzato; porte nella lezione 04; issue #1; PDF Typst o LaTeX; idea per la lezione 02; rilettura del glossario.
