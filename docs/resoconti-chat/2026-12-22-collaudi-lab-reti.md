# Resoconto – 2026-12-22 – Collaudi del lab di reti (moduli 19-25, collaudo chiuso)

Continua il [resoconto del 21/12](2026-12-21-collaudi-lab-reti.md).

## Di cosa abbiamo parlato

1. Ripresa del collaudo dal file `/Users/dnasso/collaudo-lab-reti/TASKS.md`, dal modulo 20 in poi, su tre VM separate: «reti», «reti-b» (ricreata da zero) e «reti-docker».
2. Collaudati i moduli 20 (container e Kubernetes), 21 (VPC, tranne la 21.3), 22 (sicurezza), 23 (automazione), 24 (osservabilità) e 25 (prova finale). Per ogni problema: soluzione giusta che passa, soluzioni sbagliate bocciate nel punto giusto; per i guasti multipli tutte le coppie di cause, anche riparate a metà.
3. Verificate sulla VM le pagine di manuale citate nella Tappa 2, e provata l'installazione di Terraform e della CLI di AWS.
4. Modulo 19 (prestazioni): capito perché le soluzioni giuste venivano bocciate, cambiati compiti e correttore, ricollaudato tutto su `reti` e `reti-b`.
5. Ricontrollato l'intero registro: lanciate sulla VM anche le Previsioni dei moduli 1-9, 10.1 e 10.2 e le risposte 11.2.4 e 11.3.3, che non avevano una prova sulla VM annotata.
6. Il file «00» che avevi chiesto c'è già: `studio/lezioni/reti/00-percorso.md`, sul ramo `lab-reti`, con le stesse parti di quello di scripting (mappa, come funziona un problema, preparare la VM, fonti).

## Guasti del kit trovati e corretti

- **20.2 e 20.3:** un pod «pronto» non basta: kube-proxy scrive le regole del Service 1-2 secondi dopo. La soluzione giusta veniva bocciata ogni tanto; ora il kit aspetta che i Service rispondano.
- **20.3.2:** nessuna prova guardava l'uscita di `db`: una soluzione che la lasciava aperta passava. Aggiunto il collegamento `db` verso `front`.
- **22.1, 25.1:** SELinux non lascia usare a `dhclient` un file in `/tmp` (stesso guasto del modulo 06): il correttore leggeva un file vuoto.
- **22.1:** il server DHCP abusivo non arrivava primo, perché dnsmasq prova con un ping gli indirizzi nuovi.
- **22.2:** il SYN flood non arrivava a `srv`: nei namespace di Rocky `rp_filter` vale 1 e scarta le sorgenti false. Ora `inet` fa il provider che non filtra, e la lezione lo dice.
- **22.3:** Suricata 7 scrive «Engine started» con la maiuscola: il kit lo aspettava minuscolo e dopo un minuto lo dava per spento.
- **23.2.2:** un programma che riprova senza fermarsi teneva il correttore occupato sei minuti; ora si ferma dopo il primo lancio.
- **23.3:** Ansible si ferma se la lingua non è UTF-8, e il correttore gira con `LC_ALL=C`.
- **25.1.1:** il correttore, interrogando il DHCP, toglieva l'indirizzo ad `a1`.
- **Tutti i moduli:** le concessioni DHCP di fabbrica restavano da un giro all'altro (10-15 s persi a ogni prova e, dopo un centinaio, indirizzi finiti): ora si cancellano. Se dentro uno script scade un `timeout`, il correttore non dice più che lo script «è rimasto appeso».
- **19.2:** BBR manda i pacchetti a un ritmo preciso e nella VM, senza la coda `fq`, spesso restava a 2 Mbit/s. Ora il compito chiede `fq`; il correttore vuole almeno il triplo di CUBIC sulla stessa linea e almeno 10 Mbit/s, tiene la migliore di tre misure e non conta i primi 3 secondi.
- **19.2.2:** il guasto `invio` da solo si vedeva appena (il backup arrivava comunque a 40 Mbit/s): il buffer ora è di 32 KB invece di 128.
- **19.3:** due cause diverse. Il burst predefinito di HTB (1600 byte) chiede timer più precisi di quelli di una VM: ora è di 32 KB. Con la coda di mille pacchetti il collegamento era pieno, ma gli scarti lasciavano buchi che TCP riempie dopo secondi: ora sotto la classe del backup c'è `fq_codel`. Le soglie sono rimaste le stesse.
- **8.1:** `/etc/ssh/sshd_config.d/` la legge solo root: aggiunto `sudo` alla riga delle Previsioni.
- **10.1:** gli annunci IPv6 riempivano la cattura prima del frame con l'etichetta VLAN: IPv6 ora è spento.
- **Pagine citate che su Rocky non ci sono:** `ospfd(8)` e `bgpd(8)` si chiamano `frr-ospfd(8)` e `frr-bgpd(8)`; Docker non ha pagine di manuale (c'è `--help`); `bpftrace(8)` e i file `*_example.txt` non ci sono (c'è una pagina per programma, come `tcplife.bt(8)`); la voce sul motore di firewalld è in `firewalld.conf(5)`.

## Concetti spiegati

Nessuno: la sessione è stata solo di collaudo.

## Decisioni prese

- Modulo 19: `fq` e burst più grandi nei compiti, soglia relativa a CUBIC, migliore di tre misure. In più, trovato durante le prove: `fq_codel` sotto la classe del backup.

## File creati o modificati

Sul ramo `lab-reti` (già su GitHub, commit `ab5263d`, `5eb7d64`, `aefbbf5`, `eed2222`): `studio/lab/reti/lib/comune.sh`, `moduli/m19.sh`, `m20.sh`, `m22.sh`, `m23.sh`, `m25.sh`, `COLLAUDO.md`, e le lezioni 8.1, 10.1, 10.2, 12.1, 13.1, 14.3, 17.1, 19.2, 19.3, 20.1, 20.3, 22.1, 22.2, 22.3, 24.2.

Su `main`: questo resoconto e l'indice `docs/README.md`.

## Cose che devo fare io

- [ ] Commit di quello che è in sospeso su `main` (ripasso, resoconti, indice).
- [ ] Merge di `lab-reti` in `main`: un conflitto atteso, in `docs/ripasso/argomenti.md`.
- [ ] Push di `main`.
- [ ] Provare la 21.3 con un conto AWS vero, quando ci arrivo (non blocca il merge).

## Domande aperte / da riprendere

- Le VM di collaudo e il worktree sono stati eliminati. Nella cartella `/Users/dnasso/collaudo-lab-reti` restano le soluzioni di prova e i log: la tengo per il collaudo finale e il controllo completo, con Opus 5.6 a effort max.
