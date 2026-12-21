# Collaudo del lab di reti

Stato del collaudo di ogni problema (aggiornato dopo la revisione del 18/12/2026): dove è stato provato, con quali semi, cosa manca. Non contiene soluzioni. «Container» indica l'ambiente di sviluppo usato per scrivere il kit (Ubuntu 24.04 con root, bash 5.2, iproute2, tcpdump e iputils 20240117): i namespace di rete sono veri, ma non è Rocky 9 e non ha systemd né VirtualBox.

Ogni problema automatico è stato provato con una soluzione giusta (deve passare) e una ingenua (deve essere bocciata), scritte in `/tmp` e cancellate dopo; dove c'è una variante, su almeno due semi.

## Da verificare sulla VM, per tutti i moduli

- La box `openlogic/rockylinux-9` è costruita senza documentazione: 113 pacchetti già presenti (bash, coreutils, chrony, NetworkManager, tcpdump, man-pages...) non avevano le pagine di manuale. Il provisioning ora li aggiorna o reinstalla (21/12). Su Rocky `tcpdump` è in sezione 8, non 1: corrette le citazioni.
- Tutti i moduli sono caricati insieme da `prepara.sh` e `verifica.sh`: una funzione con lo stesso nome in due moduli vince l'ultimo caricato (il `_dig` di m15 rompeva il 07.1.2, 21/12). Controllo prima di ogni consegna: `grep -ohE '^[A-Za-z_][A-Za-z0-9_]*\(\)' lib/*.sh moduli/*.sh | sort | uniq -d` deve stampare solo `cavo()` (la seconda copia è dentro un testo generato in m10).
- **Fatto il 21/12 sulla VM** (Rocky 9.8, kernel 5.14.0-741, bash 5.1.8, iputils 20210202, tcpdump 4.99.0, iproute 6.17): il provisioning installa tutti i pacchetti; la box usa l'utente `rocky` (non `vagrant`), corretto in `Vagrantfile` e nelle lezioni; dopo il primo `vagrant up` serve `vagrant reload reti` perché `kernel-modules-extra` porta un kernel nuovo (poi `netem` si carica); le schede si chiamano `eth0`, `eth1`, `eth2`.
- **Guasto trovato e corretto il 21/12:** sul kernel di Rocky 9 `ip link add eth0 netns X type veth ...` fallisce con «File exists», perché il nome della prima estremità si controlla nel namespace da cui si lancia il comando (e la VM ha già `eth0`, `eth1`, `eth2`). Il kit ora crea i cavi con `ip -n X link add ...`. Lo studente può incontrare lo stesso errore: nel problema 01.1.4 c'è un indizio in più.
- **Differenza trovata il 21/12:** su Rocky ogni namespace nuovo nasce con `rp_filter=1` (nel container era 0), quindi l'instradamento asimmetrico si ferma finché non si allenta il filtro. Riguarda 03.2.3 (aggiunto l'indizio 3) e va tenuto d'occhio nei moduli con strade diverse all'andata e al ritorno. Il provisioning installa `kernel-doc`, che contiene `Documentation/networking/ip-sysctl.rst`.

- `vagrant up` con la box `openlogic/rockylinux-9`: che il provisioning installi tutti i pacchetti (in particolare `python3-scapy` e `ShellCheck` da EPEL, `dhcp-client`, `wireshark-cli`, `man-pages-overrides`) e cloni il repository.
- Rocky 9 ha iputils 20210202 e bash 5.1: i messaggi di `ping` («From ... Time to live exceeded») e di `tracepath` letti dal correttore vanno ricontrollati.
- Nomi delle schede delle VM (`eth0`/`eth1`/`eth2` oppure `enp0s3`/`enp0s8`/`enp0s9`).
- FRRouting (moduli 12 e 13): che il pacchetto `frr` si installi; che `frr.sh avvia NOME` accenda `zebra` e `ospfd` dentro un namespace con il *pathspace* (`-N NOME`) e senza porta TCP (`-P 0`), con SELinux attivo; che `vtysh -N NOME` li raggiunga; che `zebra` scriva le rotte con `proto ospf`; che `ip ospf passive` e `default-information originate always` siano accettati da FRR 8.5.
- WireGuard e IPsec (modulo 17): che il modulo del kernel `wireguard` si carichi (in RHEL 9 è un'anteprima tecnologica, *Technology Preview*) e che `wireguard-tools` si installi; che `ip xfrm` accetti `rfc4106(gcm(aes))` dentro un namespace; che esista `/proc/net/xfrm_stat`.
- HAProxy (modulo 18): che il pacchetto `haproxy` si installi e che la sua versione (2.4 o successiva) accetti le configurazioni del kit (`_cfg18_prova`, `_cfg18`, `_cfg18_tls` in `moduli/m18.sh`, provabili con `haproxy -c -f`); che si accenda dentro un namespace con SELinux attivo; che il manuale di configurazione sia in `/usr/share/doc/haproxy/`.
- netem e BBR (modulo 19): che `kernel-modules-extra` del kernel acceso si installi e che `modprobe sch_netem` funzioni (altrimenti `vagrant reload reti`); che `tcp_bbr` si carichi quando un namespace lo chiede; che `fq_codel` ci sia.
- Docker e kind (modulo 20, VM `reti-docker`): che il provisioning scarichi kind 0.33.0 e kubectl 1.37.0 (versioni fissate nel `Vagrantfile`); che `kind create cluster` funzioni con SELinux attivo e con i limiti di inotify del provisioning; che kube-proxy di kind lavori con iptables (le righe `KUBE-SERVICES`); che **kindnet applichi le NetworkPolicy** (altrimenti la lezione 3 va fatta con un'altra rete, per esempio Calico, creando il cluster senza la rete predefinita); che l'immagine `registry.k8s.io/e2e-test-images/agnhost:2.47` si scarichi e abbia `netexec`, `connect` e `pause`; che Docker scriva le sue regole con iptables-nft (visibili con `nft list ruleset`).
- Terraform e la CLI di AWS (modulo 21): che `vagrant provision reti --provision-with cloud` installi Terraform dal repository di HashiCorp e la CLI di AWS versione 2 in `/usr/local/bin`; che il correttore, lanciato con `sudo`, trovi le credenziali di `aws configure` dell'utente `vagrant` (lancia la CLI con `sudo -u` e la sua cartella); che i nomi degli attributi dello stato di Terraform letti dal correttore (`cidr_block`, `map_public_ip_on_launch`, `route`, `ingress`, e le risorse a parte `aws_route`, `aws_security_group_rule`, `aws_vpc_security_group_ingress_rule`) siano quelli del provider di AWS attuale.
- Python e Ansible (modulo 23): che `python3-scapy` di EPEL si installi e che `srp` e `ARP` funzionino dentro un namespace; che `pydoc3` ci sia; che `ansible-core` e `ansible-collection-ansible-posix` si installino (AppStream o EPEL); che Ansible entri da `reti` in `reti` stessa e in `reti-b` come `vagrant`, con `sudo` senza parola d'ordine; che `ip -o -4 addr show to 192.168.57.0/24` trovi la scheda; che NetworkManager accetti i profili VLAN e *dummy* scritti in file dal progetto del collega (`_progetto23` in `moduli/m23.sh`), e che senza `nmcli connection reload` un file nuovo resti sconosciuto (il guasto «gestore»); che VirtualBox lasci passare i frame 802.1Q sulla rete interna `lab-reti-nmcli`.
- bpftrace (modulo 24): che il pacchetto `bpftrace` si installi e funzioni con il BTF del kernel di Rocky 9 (senza gli header del kernel); che i programmi pronti siano in `/usr/share/bpftrace/tools/` (`tcpconnect.bt`, `tcplife.bt`, `tcpretrans.bt`, `tcpdrop.bt`) con le pagine di esempi; che le sonde viste fuori dai namespace mostrino i processi del kit con il nome che si danno (`prctl`).
- Prova finale (modulo 25): le VLAN (sottointerfacce di `ra`, ponte di `swa` e di `sw` con il filtro VLAN) non si sono potute provare nel container; che `dhclient -sf /bin/true` interroghi il DHCP senza cambiare la configurazione di `pc`; che il kit lasci `/etc/lab-cliente/` con le configurazioni della parte 2.
- Suricata (modulo 22): che il pacchetto `suricata` di EPEL si installi; che si accenda dentro il namespace `gw` con `--af-packet=inet`, `-S`, `-l` e `--set vars.address-groups.HOME_NET=...`; che `suricata.log` scriva «engine started»; che `eve.json` abbia le allerte con `signature_id`, `src_ip`, `dest_ip`, `dest_port`.

## Pagine di manuale citate, da verificare sulla VM

Le lezioni citano queste pagine e sezioni: vanno controllate con `man -w` e `man` sulla VM «reti» (regola del CLAUDE.md: prima di indicarle allo studente).

| Pagina | Sezione o parola citata | Stato |
|---|---|---|
| `ip-netns(8)` | `exec`, `-n` (in `ip(8)`) | **VM (21/12)**: c'è |
| `ip-link(8)` | il tipo `veth` e lo spostamento in un namespace (`netns`) | **VM (21/12)**: c'è |
| `tcpdump(8)` | stampa dell'intestazione di collegamento, stampa in esadecimale, lettura da file | **VM (21/12)**: c'è; su Rocky è in sezione 8, non 1: citazioni corrette |
| `pcap-filter(7)` | campi ICMP (`icmp[...]`), nomi simbolici dei tipi, `and` | **VM (21/12)**: c'è |
| `/etc/protocols` | presenza del file e della riga `icmp` | **VM (21/12)**: c'è |
| `ip-link(8)` | `address` (MAC), `master`, il tipo `bridge` e `ageing_time` (unità di misura), `arp off` | **VM (21/12)**: c'è |
| `bridge(8)` | `bridge link`, `bridge fdb show`, la parola `permanent` | **VM (21/12)**: c'è |
| `ip-neighbour(8)` | `add`, stato `permanent` | **VM (21/12)**: c'è |
| `ip-neighbour(8)`, `arp(7)` | stati `REACHABLE` e `STALE`; i tempi che li fanno cambiare | **VM (21/12)**: c'è: gli stati in `ip-neighbour(8)`, i tempi (`base_reachable_time`, `gc_stale_time`) in `arp(7)` |
| `firewalld(1)` | le cartelle della configurazione | **VM (21/12)**: c'è |
| `ip-route(8)` | aggiunta di una rotta con next hop, tipi `prohibit`, `blackhole`, `unreachable` | **VM (21/12)**: c'è |
| `ip-link(8)` | il tipo `dummy` | **VM (21/12)**: c'è |
| `ipcalc(1)` | presenza del comando (pacchetto `ipcalc`, aggiunto al provisioning) | **VM (21/12)**: c'è |
| `tracepath(8)` | `-n` | **VM (21/12)**: c'è |
| `ip(8)` | scelta della famiglia (`-6`) | **VM (21/12)**: c'è |
| `dnsmasq(8)` | annunci dei router (`enable-ra`), intervalli «ra-only», lavoro su una sola interfaccia, DNS spento | **VM (21/12)**: c'è |
| `nm-settings(5)` | *stable privacy* (`addr-gen-mode`) | **VM (21/12)**: c'è |
| `ncat(1)` | ascolto, `-k`, esecuzione di un comando per connessione, UDP | **VM (21/12)**: c'è |
| `ss(8)` | scelte per ascolto/TCP/UDP/numeri, significato di `Recv-Q` e `Send-Q` per i socket in ascolto, sezioni *STATE-FILTER* ed *EXPRESSION* | **VM (21/12)**: c'è; il significato di `Recv-Q`/`Send-Q` per l'ascolto non è in `ss(8)`: la lezione rimanda giustamente a *backlog* in `listen(2)` |
| `nft(8)` | elenco di tutte le regole (`list ruleset`) | **VM (21/12)**: c'è |
| `ascii(7)` | presenza della pagina (pacchetto `man-pages`) | **VM (21/12)**: c'è |
| `dnsmasq(8)` | solo DHCP, intervallo e durata, prenotazione per MAC (`dhcp-host`), opzione router, relay (`dhcp-relay`) | **VM (21/12)**: c'è |
| `dhclient(8)` | uscita a parole (`-v`), file della concessione | **VM (21/12)**: c'è |
| `/etc/services` | righe `67/udp` e `68/udp` | **VM (21/12)**: c'è |
| `ip-netns(8)` | i file di `/etc/netns/NOME/` montati al posto di quelli di `/etc/` | **VM (21/12)**: c'è |
| `dig(1)` | `-x`, `+short`, sezioni *QUESTION*, *ANSWER*, *AUTHORITY*, flag `aa` | **VM (21/12)**: c'è per `-x`, `+short`, `aa`; le sezioni *QUESTION*/*ANSWER*/*AUTHORITY* non sono descritte in `dig(1)`: la lezione le fa leggere dall'uscita |
| `dnsmasq(8)` | `host-record`, `cname`, `mx-host`, `local`, `no-hosts`, `no-resolv` | **VM (21/12)**: c'è |
| `nft(8)` | sezioni *TABLES*, *CHAINS*, *RULES*; catene con gancio `nat`, `masquerade`, `dnat` | **VM (21/12)**: c'è |
| `conntrack(8)` | `-L` (pacchetto `conntrack-tools`) | **VM (21/12)**: c'è |
| `sshd_config(5)` | `Port`, `Match`, `PasswordAuthentication`, `StrictModes` | **VM (21/12)**: c'è |
| `semanage-port(8)` | aggiunta di una porta a `ssh_port_t` (pacchetto `policycoreutils-python-utils`: verificare che il provisioning lo porti) | **VM (21/12)**: c'è (`policycoreutils-python-utils` è nella box) |
| `firewall-cmd(1)` | porte e servizi permanenti, zone nuove, spostare un'interfaccia, sorgenti | **VM (21/12)**: c'è |
| `firewalld.zones(5)`, `firewalld.zone(5)` | precedenza fra sorgente e interfaccia, bersagli, cartelle delle zone | **VM (21/12)**: c'è |
| `scp(1)`, `rsync(1)` | modalità archivio, porta SSH diversa, barra finale della sorgente | **VM (21/12)**: c'è; `rsync` c'è su tutte e due le VM |
| `exports(5)`, `exportfs(8)` | righe di esportazione, `root_squash`, applicare senza riavvio | **VM (21/12)**: c'è |
| `auto.master(5)`, `autofs(5)` | mappe indirette con `*` e `&`, mappe dirette `/-` | **VM (21/12)**: c'è |
| `chrony.conf(5)`, `chronyc(1)` | `allow`, `local`, `server ... iburst`, simboli di `sources` | **VM (21/12)**: c'è: legenda di `^`, `*`, `+` nella sezione `sources` di `chronyc(1)` |
| `nmcli(1)`, `nmcli-examples(7)`, `nm-settings(5)` | `+`/`-` sulle impostazioni, `ipv4.routes`, `connection.zone`, `connection reload` | **VM (21/12)**: c'è: `+`/`-` in `nmcli(1)`; `ipv4.routes` e `connection.zone` in `nm-settings-nmcli(5)` e `nm-settings(5)` (aggiunto il rimando nella lezione 09.1) |
| `listen(2)` | la parola *backlog* | **VM (21/12)**: c'è |
| `stat(1)` | permessi in ottale | **VM (21/12)**: c'è |
| keyfile di NetworkManager | il file di `lab-statico` si chiama `lab-statico.nmconnection` e ha permessi 600 (lo presuppone il problema 09.1.4) | **VM (21/12)**: c'è: `/etc/NetworkManager/system-connections/lab-statico.nmconnection`, permessi 600 |
| `hosts(5)` | nome canonico e alias | **VM (21/12)**: c'è |
| `bash(1)` | sezione *Lists* (il sottofondo con `&`); `help for` | **VM (21/12)**: c'è |
| `exports(5)` | sezione *User ID Mapping* (`all_squash`), opzione `ro` | **VM (21/12)**: c'è |
| `nfs(5)`, `fstab(5)` | opzioni di montaggio NFS, campi di `fstab` | **VM (21/12)**: c'è; `_netdev` non è in `nfs(5)` né in `fstab(5)` ma in `mount(8)` e `systemd.mount(5)` (aggiunto il rimando nell'indizio della 08.2) |
| `ip-link(8)` | tipo `bridge`: `vlan_filtering`, `stp_state`, `priority`, `hello_time`, `max_age`, `forward_delay` (in centesimi); tipo `vlan`; tipo `bond`: `mode`, `primary`, `miimon`, `lacp_rate` | da verificare sulla VM |
| `bridge(8)` | oggetto `vlan` (`add`, `del`, `pvid`, `untagged`); `bridge link set` con `cost`, `guard`; stati delle porte | da verificare sulla VM |
| *Linux Ethernet Bonding Driver HOWTO* | presenza nel pacchetto `kernel-doc` (oppure solo in rete) | da verificare sulla VM |
| `/sys/class/net/br0/bridge/` | `bridge_id`, `root_id` letti dentro il namespace | da verificare sulla VM (nel container `ip -d link` stampa male la radice: il kit usa questi file) |
| `arping(8)` | risposte multiple, rilevamento dei doppioni | da verificare sulla VM (Rocky ha iputils 20210202) |
| `ping(8)` | dimensione dei dati (`-s`), bit DF (`-M do`, `-M dont`) | da verificare sulla VM (iputils 20210202) |
| `tracepath(8)` | la riga `pmtu` e il riassunto finale | da verificare sulla VM |
| `ip-link(8)` | `mtu`; tipo `vxlan` (`id`, `local`, `remote`, `dstport`, `dev`); tipo `gre` (`local`, `remote`, `ttl`, `inherit`) | da verificare sulla VM |
| `ip-route(8)` | `get`, `flush cache`, la riga `cache expires ... mtu` | da verificare sulla VM |
| `bridge(8)` | `fdb show` con le voci `dst` del VTEP | da verificare sulla VM |
| `nft(8)` | opzioni di TCP (`tcp option maxseg size`) e MTU della rotta (`rt mtu`), sezioni sulle espressioni delle intestazioni e del routing | da verificare sulla VM |
| `tcp(7)`, `ip(7)` | MSS, scoperta dell'MTU del percorso | da verificare sulla VM (pacchetto `man-pages`) |
| `ethtool(8)` | `-K` con `tso`, `gso`, `gro` | da verificare sulla VM |
| `vtysh(1)`, `ospfd(8)`, `zebra(8)` | presenza nel pacchetto `frr`; l'opzione `-N` (*pathspace*) | da verificare sulla VM |
| manuale di FRR (docs.frrouting.org) | capitolo OSPFv2: `ip ospf passive`, `ip ospf priority`, `ip ospf cost`, `ip ospf network point-to-point`, `area ... range`, `default-information originate` | da verificare per la versione di Rocky (FRR 8.5) |
| RFC 2328 | sezione 9.4 (elezione del DR) | — |
| `bgpd(8)` | presenza nel pacchetto `frr` | da verificare sulla VM |
| manuale di FRR (docs.frrouting.org) | capitolo BGP: *Route Selection*, `bgp ebgp-requires-policy`, `timers bgp`, `neighbor ... timers connect`, `advertised-routes`, `clear ip bgp`; capitoli *Filtering* e *Route Maps*: `ip prefix-list`, `set local-preference`, `set as-path prepend` | da verificare per FRR 8.5 |
| RFC 4271, 8212, 6996, 5398 | sezione 9.1 della 4271 (scelta della strada); le altre per gli AS privati e di documentazione e la regola sulle politiche | — |
| `nft(8)` | tabelle e famiglie, catene base (tipo, gancio, priorità con i nomi `filter` e `dstnat`, politica), regole e maniglie, `insert`, `flush`, verdetti, espressioni *meta* (`iif`), espressioni `ct` (`state`, `status dnat`) | da verificare sulla VM |
| `conntrack(8)` | `-L` con `-p tcp`, `udp`, `icmp` | da verificare sulla VM |
| `firewalld(1)` | la tabella che firewalld scrive in nftables | da verificare sulla VM |
| documentazione di Docker | *Packet filtering and firewalls*, la catena `DOCKER-USER` | in rete (docs.docker.com) |
| `named(8)`, `named.conf(5)`, `named-checkconf(8)`, `named-checkzone(8)` | opzioni `-c`, `-4`, `-g`; `options`, `listen-on`, `recursion`, `zone` | da verificare sulla VM (pacchetto `bind`) |
| `unbound(8)`, `unbound.conf(5)`, `unbound-checkconf(8)` | `interface`, `access-control`, `root-hints`, `qname-minimisation`, `module-config`, `trust-anchor-file`, `username`, `chroot` | da verificare sulla VM (pacchetto `unbound`) |
| `dnssec-keygen(8)`, `dnssec-signzone(8)`, `dnssec-dsfromkey(8)` | chiavi KSK e ZSK, firma «smart» con `-S`, date con `-s` ed `-e`, file `dsset-` | da verificare sulla VM (pacchetto `bind-dnssec-utils`) |
| `dig(1)` | `+norecurse`, `+dnssec`, `+cd`, i flag `aa`, `ra`, `ad` | da verificare sulla VM |
| RFC 1035 sezione 5, RFC 2308, RFC 4033-4035, RFC 9156 | formato delle zone, cache negativa, DNSSEC, minimizzazione | — |
| `openssl-req(1)`, `openssl-x509(1)`, `openssl-verify(1)`, `openssl-s_client(1)`, `openssl-s_server(1)`, `openssl-pkey(1)`, `x509v3_config(5)` | `-addext`, `-extfile`, `-untrusted`, `-purpose`, `-showcerts`, `-tls1_2`/`-tls1_3`, `-Verify`, `-verify_return_error`, `-cert_chain`, `-www` | da verificare sulla VM (su Rocky 9 le pagine sono nella sezione `1ossl`/`5ossl`) |
| `curl(1)` | `--resolve`, `--cacert`, `--cert`, `--key`, `--tlsv1.2`, `--tls-max` | da verificare sulla VM |
| RFC 5246 (sezione 7.3), RFC 8446 (sezione 2, appendice D.4) | messaggi di TLS 1.2 e 1.3, modo di compatibilità | — |
| `wg(8)` | `genkey`, `pubkey`, `set`, `show`, `showconf`; per i vicini `endpoint`, `allowed-ips` e `persistent-keepalive`, con la frase sul NAT | da verificare sulla VM (pacchetto `wireguard-tools`) |
| `ip-link(8)` | il tipo `wireguard` | da verificare sulla VM |
| `ip-xfrm(8)` | `state` (`spi`, `mode tunnel`, `aead`), `policy` (`dir out`, `in`, `fwd`, `tmpl`), le statistiche con `-s` | da verificare sulla VM |
| documento di WireGuard (*WireGuard: Next Generation Kernel Network Tunnel*, J. A. Donenfeld) | i tipi e le dimensioni dei messaggi, il pacchetto vuoto mandato dieci secondi dopo l'ultimo ricevuto, i ritentativi della stretta di mano ogni cinque secondi | da verificare: il sito di WireGuard non era raggiungibile dal container |
| RFC 4303, RFC 4106 | ESP; AES-GCM in ESP | — |
| `curl(1)` (modulo 18) | `-v`, `-I`, `-L`, `-d`, `-X`, `-H`, `-u`, `-o`, `-w` con `http_code`, `http_version` e `redirect_url`, `--http1.0`, `--http1.1`, `--http2`, `--parallel` e il paragrafo sull'attesa della multiplazione (vicino a `--parallel-immediate`), `--resolve`, `-c` e `-b` | da verificare sulla VM (curl 7.76) |
| `ncat(1)` | `--no-shutdown` | da verificare sulla VM |
| `haproxy(1)` e il manuale di configurazione (`/usr/share/doc/haproxy/configuration.txt`) | lancio come demone e controllo del file; i capitoli sui proxy (`mode`), sulle opzioni di ascolto (`ssl`, `crt`, `alpn`), sulle opzioni dei server (`check`, `inter`, `fall`, `rise`, `cookie`), sulle ACL (`path_beg`, `ssl_fc`); `option httpchk`, `http-check expect`, `option forwardfor`, `cookie ... insert`, `http-request redirect`; *PROXY protocol*; il socket delle statistiche e `show stat` (in `management.txt`) | da verificare sulla VM |
| RFC 9110 (capitolo 15), 9112, 9113, 9114, 9000 (capitolo 14), 7301, 7838 | codici di stato, HTTP/1.1, HTTP/2, HTTP/3, QUIC e la dimensione dei datagrammi, ALPN, Alt-Svc | — |
| `tc(8)`, `tc-netem(8)`, `tc-htb(8)`, `tc-u32(8)` | `qdisc` e `class` con `-s`; netem `delay`, `loss`, `rate`; HTB `rate`, `ceil`, `prio`, `default`; u32 `match ip tos`/`dsfield` | da verificare sulla VM |
| `iperf3(1)` | `-s`, `-D`, `-c`, `-R`, `-t`, `-w`, `-P`, `-J` | da verificare sulla VM |
| `ss(8)` | `-t`, `-i`, `-n`, i filtri sulle porte; nell'uscita `rtt`, `cwnd`, `ssthresh`, `retrans`, `rwnd_limited`, `sndbuf_limited` | da verificare sulla VM (iproute2 di Rocky 9) |
| `tcp(7)` | `tcp_rmem`, `tcp_wmem`, `tcp_window_scaling`, `tcp_congestion_control`, `tcp_available_congestion_control`, `tcp_no_metrics_save` | da verificare sulla VM |
| `ip-route(8)` | `initcwnd`, `congctl` | da verificare sulla VM |
| RFC 5681 (paragrafo 3.1), 6928, 7323, 9438, 2474, 3246, 8290 | partenza lenta, finestra iniziale, scala della finestra, CUBIC, DSCP, EF, fq_codel | — |
| `docker-run(1)`, `docker-network(1)`, `docker-inspect(1)`, `nsenter(1)` | `-p`, le reti `bridge` e definite dall'utente, i formati di `inspect`; `nsenter -t PID -n` | da verificare sulla VM `reti-docker` (le pagine di Docker arrivano con `docker-ce`?) |
| documentazione di Docker (docs.docker.com) | *Networking overview*, il server DNS incorporato (*embedded DNS server*) | in rete |
| documentazione di Kubernetes (kubernetes.io) e della Gateway API (gateway-api.sigs.k8s.io) | *Services, Load Balancing, and Networking*, `externalTrafficPolicy`, *Network Policies*, *Gateway API*; la specifica di HTTPRoute (prefissi e pesi) | in rete; `kubectl explain` sulla VM |
| `ip-rule(8)` | le regole `from` e le tabelle numerate | da verificare sulla VM |
| `nft(8)` (modulo 22) | la famiglia `bridge`, le espressioni `arp` ed `ether`, `ct count` in un insieme dinamico | da verificare sulla VM |
| `tcp(7)` | `tcp_syncookies`, `tcp_max_syn_backlog` | da verificare sulla VM |
| `nstat(8)` | i contatori `TcpExtListenDrops` e `TcpExtTCPReqQFullDrop` | da verificare sulla VM |
| documentazione di Suricata (docs.suricata.io) | *Rules*: la forma delle regole, `flags`, `detection_filter`, `sid` e `rev`; `suricata -T` | in rete |
| RFC 4987; articoli 615-ter e 617-quater del codice penale | SYN flood e difese; accesso abusivo e intercettazione | — |
| `pydoc3` (modulo 23) | `socket`, `socketserver`, `threading`, `urllib.request`, `urllib.error` (la classe `HTTPError`), `scapy`, `scapy.sendrecv` | da verificare sulla VM (Python 3.9; `scapy` solo se `python3-scapy` è installato) |
| tutorial di Python 3.9 (docs.python.org/3.9/tutorial) | capitoli 3, 4, 5, 7 e 8 | in rete |
| documentazione di Scapy (scapy.readthedocs.io) | costruzione dei pacchetti, `sr1`, `srp` | in rete |
| RFC 3339, 8259, 6750, 6585 (capitolo 4), 9110 (capitolo 15, `405` e l'intestazione `Allow`, `403`, `412` e `If-Match`) | data e ora, JSON, token *bearer*, `429` e `Retry-After`, i codici di stato | — |
| `ansible-doc` (modulo 23) | `-l`; i moduli `ansible.builtin.ping`, `setup`, `command`, `template`, `lineinfile`, `copy`, `assert`, `ansible.posix.firewalld`; `-t keyword` con `changed_when` | da verificare sulla VM (ansible-core 2.14 o successivo) |
| `ansible-inventory(1)` | `--graph`, `--host` | da verificare sulla VM |
| documentazione di Ansible (docs.ansible.com) | *Getting started*, *Handlers*, *Using variables* (precedenza, `host_vars`, `group_vars`), *Conditionals* | in rete |
| `proc(5)`, `sysfs(5)` (modulo 24) | `/proc/net/dev`, `/proc/net/snmp`, `/proc/net/tcp` (la colonna dello stato), `/sys/class/net/*/statistics/` | da verificare sulla VM |
| `date --help`, `info coreutils 'Date input formats'` | `-d`, `-u`, il formato `%s`; i secondi dall'epoch scritti con `@` | da verificare sulla VM |
| `bpftrace(8)` e `/usr/share/bpftrace/tools/*_example.txt` | `-l`, `-lv`, `-e`; le sonde `tracepoint:tcp:*`, `tracepoint:sock:inet_sock_set_state`, `tracepoint:syscalls:sys_enter_connect` e `sys_enter_sendto`, `interval`; `tcpconnect.bt`, `tcplife.bt`, `tcpretrans.bt`, `tcpdrop.bt` | da verificare sulla VM |
| documentazione di Prometheus (prometheus.io) e di AWS | *Exposition formats*, *Metric types*, *Metric and label naming*, la funzione `rate`; *VPC Flow Logs* (*Flow log records*, i campi della versione 2) | in rete |
| RFC 7011, RFC 2863 | IPFIX; i contatori delle interfacce di SNMP (`ifInOctets`, `ifHCInOctets`) | — |
| documentazione di AWS (docs.aws.amazon.com) e di Terraform (developer.hashicorp.com, *AWS Provider* sul Terraform Registry) | VPC, tabelle di instradamento, internet gateway, NAT gateway, security group, NACL (ordine delle regole, porte effimere); AWS Budgets (*Creating a cost budget*, *Budget actions*); `aws budgets create-budget help`; i prezzi di Amazon VPC | in rete |

## Stato per problema

| Problema | Collaudato dove | Semi provati | Cosa manca |
|---|---|---|---|
| 01.1.0 Previsioni | a mano, con Claude | — | — |
| 01.1.1 Costruisci | container: giusta passa, senza `lo` accesa bocciata; **VM Rocky 9.8 (21/12): giusta passa, ingenua bocciata** | 7, 123; VM: 7, 123 | — |
| 01.1.2 Risposte | container: giuste passano, due sbagliate bocciate; **VM Rocky 9.8 (21/12): giusta passa, ingenua bocciata** | 7, 123; VM: 7, 123 | — |
| 01.1.3 Riga | container: filtro giusto passa, filtro solo `icmp` bocciato; **VM Rocky 9.8 (21/12): giusta passa, ingenua bocciata** | 7, 123; VM: 7, 123 | — |
| 01.1.4 Costruisci | container: giusta passa, con inoltro e rotte (alfa raggiunge beta) bocciata; **VM Rocky 9.8 (21/12): giusta passa, ingenua bocciata** | 7, 123; VM: 7, 123 | — |
| 02.1.0 Previsioni | a mano, con Claude | — | — |
| 02.1.1 Costruisci | container: giusta passa, porte fuori dal ponte bocciata; **VM Rocky 9.8 (21/12): giusta passa, ingenua bocciata** | 5, 77; VM: 5, 77 | — |
| 02.1.2 Byte a byte | container: lettura giusta passa, mittente e cercato scambiati bocciata; il seme 5 dà una risposta ARP, il 77 una richiesta; **VM Rocky 9.8 (21/12): giusta passa, ingenua bocciata** | 5, 77; VM: 5, 77 | — |
| 02.1.3 Risposte | container: giuste passano, centesimi al posto dei secondi bocciati; **VM Rocky 9.8 (21/12): giusta passa, ingenua bocciata** | 5, 77; VM: 5, 77 | — |
| 02.2.1 Previsione del filo | container: previsione giusta passa, «il terzo vede tutto» bocciata; **VM Rocky 9.8 (21/12): giusta passa, ingenua bocciata** | 5, 77; VM: 5, 77 | — |
| 02.2.2 Costruisci | container: giusta passa, senza le voci in `h3` bocciata; **VM Rocky 9.8 (21/12): giusta passa, ingenua bocciata** | 5, 77; VM: 5, 77 | — |
| 02.2.3 Risposte | container: giuste passano, MAC del legittimo bocciato; **VM Rocky 9.8 (21/12): giusta passa, ingenua bocciata** | 5, 77; VM: 5, 77 | — |
| 03.1.0 Previsioni | a mano, con Claude | — | — |
| 03.1.1 Risposte | container: risposte calcolate a parte con Python passano, `numero_host` con rete e broadcast bocciato; **VM Rocky 9.8 (21/12): giusta passa, ingenua bocciata** | 3, 58; VM: 3, 58 (sottoreti anche 1, 7, 11, 200, 450, 999) | — |
| 03.1.2 Byte a byte | container: lettura giusta (calcolata a parte con Python) passa, lunghezza dell'intestazione in parole bocciata; checksum sbagliata nel seme 3, giusta nel 58; **VM Rocky 9.8 (21/12): giusta passa, ingenua bocciata** | 3, 58; VM: 3, 58 (sottoreti anche 1, 7, 11, 200, 450, 999) | — |
| 03.1.3 Costruisci | container: giusta passa, senza inoltro bocciata; **VM Rocky 9.8 (21/12): giusta passa, ingenua bocciata** | 3, 58; VM: 3, 58 (sottoreti anche 1, 7, 11, 200, 450, 999) | — |
| 03.2.1 Previsione del filo | container: giusta passa (TTL 1 e 2), TTL della risposta invariato bocciato; **VM Rocky 9.8 (21/12): giusta passa, ingenua bocciata** | 3, 58; VM: 3, 58 (sottoreti anche 1, 7, 11, 200, 450, 999) | — |
| 03.2.2 Costruisci | container: giusta passa, senza rotta di ritorno bocciata; **VM Rocky 9.8 (21/12): giusta passa, ingenua bocciata** | 3, 58; VM: 3, 58 (sottoreti anche 1, 7, 11, 200, 450, 999) | — |
| 03.2.3 Costruisci | container: giusta passa, strada più corta all'andata bocciata; **VM Rocky 9.8 (21/12): giusta passa, ingenua bocciata** — sul kernel di Rocky serve allentare rp_filter: aggiunto l'indizio 3 | 3, 58; VM: 3, 58 | — |
| 03.3.1 Risposte | container: risposte misurate sul filo passano, codice 13 scambiato con 1 bocciato; **VM Rocky 9.8 (21/12): giusta passa, ingenua bocciata** | 3, 58, 11, 200, 7; VM: 3, 58 | — |
| 03.3.2 Ripara | container: lo script del collega così com'è bocciato; corretti solo i due sbagli che danno errore bocciato (il terzo è silenzioso); corretto tutto passa; **VM Rocky 9.8 (21/12): giusta passa, ingenua bocciata** | 3, 58; VM: 3, 58 | — |
| 03.3.3 Guasto | container: tutte e quattro le cause provate; diagnosi senza riparazione bocciata, riparazione sul posto passa, rete rifatta da capo bocciata (rinumerato: era il problema 2); **VM Rocky 9.8 (21/12): giusta passa, ingenua bocciata** | 3, 58, 11, 200, 7; VM: 7, 1, 3, 2 (i quattro guasti) | — |
| 04.1.0 Previsioni | a mano, con Claude | — | — |
| 04.1.1 Risposte | container: i conti del kit (forma canonica, forma estesa, EUI-64, multicast sollecitato) confrontati con `ipaddress` di Python su 300 semi, nessuna differenza; **VM Rocky 9.8 (21/12): giusta passa, ingenua bocciata** | 1-300; VM: 9, 44 | — |
| 04.1.2 Costruisci | **non collaudato**: il kernel del container ha IPv6 spento (`ipv6.disable=1`); **VM Rocky 9.8 (21/12): giusta passa, ingenua bocciata** | —; VM: 9, 44 | — |
| 04.1.3 Costruisci | **non collaudato**, stesso motivo; **VM Rocky 9.8 (21/12): giusta passa, ingenua bocciata** | —; VM: 9, 44 | — |
| 04.1.4 Guasto | **non collaudato**, stesso motivo; **VM Rocky 9.8 (21/12): giusta passa, ingenua bocciata** — il correttore ora aspetta l'annuncio di rt e la fine del DAD (fino a 15 s) | —; VM: 2, 5, 3, 1 (i quattro guasti) | — |
| 05.1.0 Previsioni | a mano, con Claude | — | — |
| 05.1.1 Previsione del filo | container: sequenza giusta (11 segmenti) passa, chiusura in tre bocciata; **VM Rocky 9.8 (21/12): giusta passa, ingenua bocciata** — 05.1.2: l'ascolto UDP del kit ora è un socket Python (ncat 7.92 rifiuta -k con -u) | 4, 91; VM: 4, 91 | — |
| 05.1.2 Risposte | container: letture con `ss` passano, porta del server al posto dell'effimera bocciata; **VM Rocky 9.8 (21/12): giusta passa, ingenua bocciata** — 05.1.2: l'ascolto UDP del kit ora è un socket Python (ncat 7.92 rifiuta -k con -u) | 4, 91; VM: 4, 91 | — |
| 05.1.3 Risposte | container: misure dal client con `ncat` passano, «rifiutata» scambiata per «scartata» bocciata; **VM Rocky 9.8 (21/12): giusta passa, ingenua bocciata** — 05.1.2: l'ascolto UDP del kit ora è un socket Python (ncat 7.92 rifiuta -k con -u) | 4, 91; VM: 4, 91 | — |
| 05.2.1 Byte a byte | container: lettura giusta (Python) passa, lunghezza UDP senza intestazione bocciata; **VM Rocky 9.8 (21/12): giusta passa, ingenua bocciata** | 4, 91; VM: 4, 91 | — |
| 05.2.2 Costruisci | container: giusta passa, servizio in ascolto su tutti gli indirizzi bocciato; **VM Rocky 9.8 (21/12): giusta passa, ingenua bocciata** | 4, 91; VM: 4, 91 | — |
| 05.2.3 Riga | container: filtro di `ss` per stato e porta passa, `grep` (conta anche CLOSE-WAIT) bocciato; **VM Rocky 9.8 (21/12): giusta passa, ingenua bocciata** | 4, 91; VM: 4, 91 | — |
| 05.2.4 Guasto | container: le quattro cause provate, non riparata bocciata, riparata passa; **VM Rocky 9.8 (21/12): giusta passa, ingenua bocciata** | 4, 91, 6, 2; VM: 6, 4, 2, 1 (i quattro guasti) | — |
| 06.1.0 Previsioni | a mano, con Claude | — | — |
| 06.1.1 Previsione del filo | container: DORA (client nuovo) e Request-Ack (client che ricorda) passano, sequenze sbagliate bocciate; **VM Rocky 9.8 (21/12): giusta passa, ingenua bocciata** — le concessioni del client ora in /var/lib/dhclient: da /tmp SELinux nega «map» e dhclient ripartiva sempre con DORA | 8, 21; VM: 8 (client nuovo), 21 (client che ricorda) | — |
| 06.1.2 Costruisci | container: giusta passa, senza prenotazione bocciata; **VM Rocky 9.8 (21/12): giusta passa, ingenua bocciata** — durata accettata fino a 660 s: dhclient-script di Rocky aggiunge 60 s | 8, 21, 7, 4; VM: 8, 21 | — |
| 06.1.3 Costruisci | container: giusta passa, senza rotta di ritorno sul server bocciata; **VM Rocky 9.8 (21/12): giusta passa, ingenua bocciata** | 8, 21, 7, 4; VM: 8, 21 | — |
| 06.1.4 Guasto | container: le quattro cause, non riparata bocciata, riparata passa; **VM Rocky 9.8 (21/12): giusta passa, ingenua bocciata** | 8, 21, 7, 4; VM: 3, 2, 1, 4 (i quattro guasti) | — |
| 07.1.0 Previsioni | a mano, con Claude | — | — |
| 07.1.1 Previsione del filo | container: giusta passa, nome inverso non rovesciato bocciato; **VM Rocky 9.8 (21/12): giusta passa, ingenua bocciata** — 07.1.2: m15 ridefiniva _dig e lo sovrascriveva (rinominato _dig15) | 12, 40; VM: 12, 40 | — |
| 07.1.2 Costruisci | container: giusta passa, senza `local` e con il file hosts bocciata; **VM Rocky 9.8 (21/12): giusta passa, ingenua bocciata** — 07.1.2: m15 ridefiniva _dig e lo sovrascriveva (rinominato _dig15) | 12, 40; VM: 12, 40 | — |
| 07.1.3 Risposte | container: letture giuste passano con i due ordini di `nsswitch.conf`, `getent` scambiato con `dig` bocciato; **VM Rocky 9.8 (21/12): giusta passa, ingenua bocciata** — nsswitch.conf per namespace provato anche con /etc/nsswitch.conf collegamento simbolico, come con authselect | 12, 40; VM: 12 (files prima), 40 (dns prima) | — |
| 07.2.1 Previsione del filo | container: giusta passa, «senza traduzione» bocciata; **VM Rocky 9.8 (21/12): giusta passa, ingenua bocciata** | 12, 40; VM: 12, 40 | — |
| 07.2.2 Costruisci | container: giusta passa, rotta su esterno al posto del NAT bocciata; **VM Rocky 9.8 (21/12): giusta passa, ingenua bocciata** | 12, 40; VM: 12, 40 | — |
| 07.2.3 Costruisci | container: giusta passa, web senza gateway bocciata; **VM Rocky 9.8 (21/12): giusta passa, ingenua bocciata** | 12, 40; VM: 12, 40 | — |
| 07.2.4 Guasto | container: le quattro cause, non riparata bocciata, riparata passa; **VM Rocky 9.8 (21/12): giusta passa, ingenua bocciata** | 12, 40, 1, 9; VM: 10, 2, 9, 1 (i quattro guasti); rete rifatta bocciata | — |
| 08.1.0 Previsioni | a mano, con Claude | — | — |
| 08.1.1 Sistema | **non collaudato**: il container non ha systemd, SELinux, firewalld né due VM; **VM Rocky 9.8 (21/12): giusta passa, ingenua bocciata** — senza semanage bocciata; senza Match bocciata (prepara ora riaccende la password per gli altri su reti-b: la box la spegneva per tutti); riavvio: vedi fine modulo; **VM Rocky 9.8 (21/12): giusta passa, ingenua bocciata** — senza semanage bocciata; senza Match bocciata (prepara ora riaccende la password per gli altri su reti-b: la box la spegneva per tutti) | —; VM: reti + reti-b; VM: reti + reti-b; anche dopo il riavvio | — |
| 08.1.2 Sistema | **non collaudato**, stesso motivo; **VM Rocky 9.8 (21/12): giusta passa, ingenua bocciata** — scp -r e rsync senza barra finale bocciati; _elenco_albero ordina con LC_ALL=C (prima l'ordine cambiava con la lingua) | —; VM: reti + reti-b | — |
| 08.2.1 Sistema | **non collaudato**, stesso motivo; **VM Rocky 9.8 (21/12): giusta passa, ingenua bocciata** — senza _netdev bocciata; la box spegneva remote-fs.target e i montaggi di fstab non partivano all'avvio: ora lo accende il provisioning | —; VM: reti + reti-b; anche dopo il riavvio | — |
| 08.2.2 Sistema | **non collaudato**, stesso motivo; **VM Rocky 9.8 (21/12): giusta passa, ingenua bocciata** — una riga per utente bocciata | —; VM: reti + reti-b; anche dopo il riavvio | — |
| 08.2.3 Sistema | **non collaudato**, stesso motivo; la lettura di `exportfs -v` è provata nel container su righe d'esempio (righe corte, cartella lunga su una riga a sé, più client, `all_squash` contro `no_all_squash`); **VM Rocky 9.8 (21/12): giusta passa, ingenua bocciata** — esportata a tutta la rete senza all_squash bocciata; fstab senza _netdev bocciato | —; VM: reti + reti-b; anche dopo il riavvio | — |
| 08.3.1 Sistema | **non collaudato**, stesso motivo; **VM Rocky 9.8 (21/12): giusta passa, ingenua bocciata** — allow/local in /etc/chrony.d bocciati (chronyd di Rocky non legge quella cartella: il correttore ora legge solo chrony.conf e i suoi confdir/include); ntp chiuso bocciato; ^* dopo pochi secondi con iburst | —; VM: reti + reti-b; anche dopo il riavvio | — |
| 08.3.2 Sistema | **non collaudato**, stesso motivo; **VM Rocky 9.8 (21/12): giusta passa, ingenua bocciata** — zona senza la 2222 bocciata | —; VM: reti + reti-b; anche dopo il riavvio | — |
| 08.3.3 Risposte | container: risposte giuste passano (anche scritte con maiuscole e con la barra finale), «interfaccia» bocciata; **VM Rocky 9.8 (21/12): giusta passa, ingenua bocciata** | —; VM: reti | — |
| 09.1.0 Previsioni | a mano, con Claude | — | — |
| 09.1.1-09.1.3 Sistema | **VM Rocky 9.8 (21/12): giusta passa, ingenua bocciata**, su reti e reti-b, prima e dopo il riavvio. `scheda57` trova `eth2`; senza IPv6, nome corto per primo in `/etc/hosts` e profilo cambiato senza riattivarlo bocciati. `_nm` ora toglie le barre che `nmcli -g` mette davanti ai due punti (l'indirizzo IPv6 giusto veniva bocciato) | reti + reti-b | — |
| 09.1.4 Risposte | container: giuste passano, `ifcfg` bocciato; **VM Rocky 9.8 (21/12): giusta passa, ingenua bocciata** | —; VM: reti | — |
| 09.2.1-09.2.4, 09.2.6 Prova di tappa | **VM Rocky 9.8 (21/12): giusta passa, ingenua bocciata**, su reti e reti-b, con il riavvio; il tempo da `.inizio` è giusto. Compito 1 cambiato: il client NFS riusa la connessione a reti-b che ha già dal modulo 08 (192.168.56.x), e reti-b vedeva arrivare da 192.168.56.10 anche il montaggio di 192.168.57.21: una soluzione perfetta era bocciata. Ora l'esportazione vale per 192.168.57.0/24 e per reti, e le ipotesi della prova lo spiegano (`nfs(5)`, `max_connect`). Nfs chiuso nella zona di eth2, mappa indiretta, senza `Match`, zona senza ricarica, esportazione solo alla 57 o a reti in scrittura: bocciati. Moduli 08 e 09.1 ancora a posto dopo la prova | reti + reti-b | — |
| 09.2.5 Prova di tappa (guasto a tempo) | container (con `MACCHINA=reti`): non riparato bocciato, riparato passa; **VM Rocky 9.8 (21/12): non riparato bocciato, riparato passa** | 3, 5; VM: 3, 9 | — |
| 10.1.0 Previsioni | a mano, con Claude | — | — |
| 10.1.1 Costruisci | **non collaudato**: il kernel del container non ha né VLAN né il filtro VLAN dei ponti; la lettura delle VLAN di una porta (`bridge -j vlan show`) è provata su un'uscita d'esempio; **VM Rocky 9.8 (21/12): giusta passa, ingenua bocciata**: ponte senza filtro VLAN bocciato | VM: 1, 2 | — |
| 10.1.2 Costruisci | **non collaudato**, stesso motivo; **VM Rocky 9.8 (21/12): giusta passa, ingenua bocciata**: trunk con la VLAN 1 rimasta bocciato; `tcpdump -e` sul trunk mostra l'etichetta | VM: 1, 2 | — |
| 10.1.3 Byte a byte | container: il frame costruito dal kit decifrato a parte con Python (64 byte, TPID, priorità, DEI, VID, checksum IPv4 e ICMP valide) su tre semi; **VM Rocky 9.8 (21/12): giusta passa, ingenua bocciata**: VID letto come tutto il TCI e 2 byte d'etichetta bocciati | 1, 2, 3; VM: 1, 2 | — |
| 10.1.4 Costruisci | **non collaudato**, stesso motivo; **VM Rocky 9.8 (21/12): giusta passa, ingenua bocciata**: router senza inoltro bocciato | VM: 1, 2 | — |
| 10.2.0 Previsioni | a mano, con Claude | — | — |
| 10.2.1-10.2.3 | **non collaudati**: il kernel del container non ha il bonding; la lettura JSON dei bond è provata su un'uscita d'esempio; **VM Rocky 9.8 (21/12): giusta passa, ingenua bocciata**: active-backup senza preferito e LACP lento bocciati; guasto non riparato bocciato. Con semi piccoli e vicini (1-16) il generatore dà sempre la stessa coppia: prepara.sh sceglie semi grandi a caso, quindi chi studia non ne risente | VM: 1, 2; guasti: 156, 17, 31, 62, 93, 124 (le sei coppie) | — |
| 10.3.0 Previsioni | container: `dati/tempesta.sh` provato (0 frame ad anello muto, circa 250 000 al secondo dopo un solo ARP, 0 dopo il taglio; cancella tutto alla fine); **VM Rocky 9.8 (21/12): giusta passa, ingenua bocciata**: `dati/tempesta.sh`: 0 frame ad anello muto, circa 133 000 al secondo dopo un ARP, 0 dopo il taglio, in 7 s; cancella tutto alla fine | VM: 6 | — |
| 10.3.1 Costruisci | container: priorità giuste passano; sw3 più forte di sw2 bocciato; **VM Rocky 9.8 (21/12): giusta passa, ingenua bocciata**: sw3 più forte di sw2 bocciato | 6, 31, 3, 2; VM: 6, 31 | — |
| 10.3.2 Previsione del filo | container: BPDU calcolate con un modello indipendente di 802.1D passano, costo sbagliato bocciato; **VM Rocky 9.8 (21/12): giusta passa, ingenua bocciata**: costo con il cavo aggiunto bocciato; formato STP di `tcpdump -v` 4.99 letto bene | 6, 31, 3, 2; VM: 6, 31 | — |
| 10.3.3 Guasto multiplo | container: le tre coppie di cause, non riparata bocciata, riparata passa (il correttore aspetta che STP sia d'accordo su una radice e svuota le tabelle MAC prima del ping); **VM Rocky 9.8 (21/12): giusta passa, ingenua bocciata**: non riparata bocciata | 6, 31, 3, 2; VM: 20, 18, 17 (le tre coppie) | — |
| 11.1.0 Previsioni | container: righe provate (MTU 1500, frammenti da 1500 e 21 byte, errore locale con DF, `tracepath` con pmtu 1400); **VM Rocky 9.8 (21/12): righe provate: MTU 1500, frammenti da 1500 e 21 byte, «local error: message too long, mtu=1500», `tracepath` con pmtu 1400** | — | — |
| 11.1.1 Previsione del filo | container: frammenti calcolati da un modello a parte passano, primo frammento senza «altri» bocciato; **VM Rocky 9.8 (21/12): giusta passa, primo frammento senza «altri» bocciato; il router non riassembla** | 9, 13, 21, 5, 41; VM: 9, 13 | — |
| 11.1.2 Costruisci | container: MTU giuste passano, transito a 1400 da una parte sola bocciato; **VM Rocky 9.8 (21/12): giusta passa, transito a 1500 da una parte bocciato** | 9, 13, 21, 5, 41; VM: 9, 13 | — |
| 11.1.3 Guasto multiplo | container: le tre coppie di cause, non riparata bocciata, riparata a metà bocciata, riparata passa; il download si blocca prima della riparazione solo con le offload spente (il kit le spegne); **VM Rocky 9.8 (21/12): riparata passa, non riparata e riparata a metà bocciate; `ethtool -K` spegne TSO, GSO e GRO sulle veth. `nft` di Rocky stampa `icmp code 4`, non `frag-needed`** | 9, 13, 21, 5, 41; VM: 18, 1, 9 (le tre coppie) | — |
| 11.2.0 Previsioni | container: righe provate (due coppie di ARP, VXLAN sul cavo, MTU 1500 senza interfaccia esterna, un ping in quattro frammenti esterni); **VM Rocky 9.8 (21/12): righe provate (vx0 a 1500, due coppie di ARP, un ping in quattro frammenti esterni). Nei namespace fatti a mano IPv6 era acceso: le catture avevano NDP e MLD. Aggiunta alla lezione una riga che lo spegne** | — | — |
| 11.2.1 Costruisci (GRE) | **non collaudato**: il kernel del container non ha `ip_gre`; **VM Rocky 9.8 (21/12): giusta passa, senza rotta verso il tunnel bocciata; formato `GREv0` letto bene** | VM: 9, 13 | — |
| 11.2.2 Costruisci (VXLAN) | container: giusto passa; VNI diversi, host a 1500, VTEP senza interfaccia esterna con host a 1500 bocciati; VTEP a 1500 con host a 1450 passa; **VM Rocky 9.8 (21/12): giusta passa, host a 1500 bocciati; VTEP senza interfaccia esterna con host a 1500 bocciato, con host a 1450 passa (come nel container)** | 9, 13, 21, 5, 41; VM: 9, 13 | — |
| 11.2.3 Byte a byte | container: frame decifrato a parte con Python passa, «8 byte aggiunti» bocciato; **VM Rocky 9.8 (21/12): frame decifrato a parte passa, «8 byte aggiunti» bocciato** | 9, 13, 21, 5, 41; VM: 9, 13 | — |
| 11.2.4 Risposte | container: conti giusti passano; VXLAN su IPv6 come su IPv4 e trasporto sottratto invece che sommato bocciati | 5, 41 | — |
| 11.3.0 Previsioni | container: righe provate (MSS 1460 nei due SYN, cache del server con mtu 1000, 0 byte dopo il filtro, `tracepath` dal client ancora a 1000); **VM Rocky 9.8 (21/12): righe provate: 200000 byte, MSS 1460 nei due SYN, cache del server con mtu 1000, 0 byte dopo il filtro, `tracepath` dal client a 1000; `ncat` 7.92 con lo standard input da `/dev/null` riceve fino alla chiusura** | — | — |
| 11.3.1 Costruisci | container: blocco dell'MSS su r1 passa, senza blocco bocciato; **VM Rocky 9.8 (21/12): blocco dell'MSS (`rt mtu`) su r1 passa, senza blocco bocciato** | 9, 13, 21, 5, 41; VM: 9, 13 | — |
| 11.3.2 Guasto multiplo | container: non riparata bocciata, riparata passa, con le coppie (a2 b2), (a1 b2), (a2 b1); **VM Rocky 9.8 (21/12): **guasto del kit trovato**: riparando una sola delle due macchine tutti i download passavano, perché TCP usa l'MSS più piccolo dei due capi. Aggiunto al correttore (e al compito) un ping con DF grande quanto l'MTU di ogni macchina: riparata a metà ora bocciata, riparata passa** | 9, 13, 21, 5, 41; VM: 31, 9, 36, 1 (le quattro coppie) | — |
| 11.3.3 Risposte | container: MSS giusti passano, IPv6 come IPv4 bocciato, con le MTU 1500, 1280, 9000 e 1400 | 9, 13, 21, 5, 41 | — |
| 12.1.0 Previsioni | **non collaudato**: nel container non c'è FRRouting; **VM Rocky 9.8, FRR 8.5.3 (21/12): righe provate: Hello di o1 da solo verso 224.0.0.5 senza vicini, Full/Backup, `10.255.0.2` con `proto ospf`, il vicino sparisce dopo il cambio dei tempi** | — | — |
| 12.1.1 Previsione del filo | **non collaudato** con FRR; il lettore degli Hello è provato su pacchetti OSPF costruiti a mano e letti con `tcpdump` 4.99.4 (DR e BDR, BDR senza DR, area diversa dalla 0, tempi, lista dei vicini, ultimo Hello per router); **VM Rocky 9.8, FRR 8.5.3 (21/12): previsione giusta passa, DR e BDR scambiati bocciati; l'elezione esce sempre uguale** | VM: 7, 2, 32, 35 (i quattro schemi) | — |
| 12.1.2 Costruisci | **non collaudato** con FRR; costruzione della rete, rotte e strade provate con un FRR finto e rotte `proto ospf` scritte a mano; **VM Rocky 9.8, FRR 8.5.3 (21/12): priorità giuste passano, LAN non passive bocciate. **Guasto del kit trovato**: il correttore ascoltava ogni LAN per 2 s, ma lì gli Hello partono ogni 10 s, quindi le LAN non passive passavano una volta su due. Ora ascolta le tre LAN insieme per 11 s** | 7; VM: 7, 2 | — |
| 12.1.3 Guasto multiplo | **non collaudato** con FRR; i guasti e il segno sulle interfacce provati con FRR finto; **VM Rocky 9.8, FRR 8.5.3 (21/12): riparata passa; non riparata e riparata a metà bocciate** | 7; VM: 12, 5, 10, 16, 2, 19, 7, 1, 4, 8 (le dieci coppie) | — |
| 12.2.0 Previsioni | **non collaudato**; **VM Rocky 9.8, FRR 8.5.3 (21/12): righe provate: tre vicini Full/-, la LAN di r4 a costo 30 con due strade, `nexthop` doppio in `ip route`, poi una strada sola** | — | — |
| 12.2.1 Risposte | **non collaudato** con FRR; la rete dei cinque router e la lettura della strada provate con rotte scritte a mano; **VM Rocky 9.8, FRR 8.5.3 (21/12): **guasto del kit trovato**: il correttore seguiva le strade 2 s dopo le prime rotte, ma FRR rimanda i ricalcoli fino a 5 s e le rotte finali arrivavano dopo circa 15 s. La strada giusta veniva bocciata e quella con meno salti passava. Aggiunta `ospf_stabile` (rotte ferme per 7 s): ora la giusta passa e quella con meno salti è bocciata** | 7; VM: 7, 13, 21 | — |
| 12.2.2 Costruisci | **non collaudato** con FRR; il quadrato e la lettura delle strade provati con rotte scritte a mano; **VM Rocky 9.8, FRR 8.5.3 (21/12): costi giusti passano, diagonale a costo uguale bocciata; i ricalcoli dopo un cavo spento stanno nei 15 s** | 7; VM: 7, 13 | — |
| 12.2.3 Guasto multiplo | **non collaudato**; **VM Rocky 9.8, FRR 8.5.3 (21/12): riparata passa; non riparata e riparata a metà bocciate** | VM: 2, 1, 5 (le tre coppie) | — |
| 12.3.0 Previsioni | **non collaudato** (il container non ha nemmeno le interfacce `dummy`); **VM Rocky 9.8, FRR 8.5.3 (21/12): righe provate (le interfacce `dummy` ci sono): quattro `N IA` /24, r2 ABR, annunci di riassunto** | — | — |
| 12.3.1 Costruisci | **non collaudato**; **VM Rocky 9.8, FRR 8.5.3 (21/12): riassunto giusto passa, riassunto troppo stretto bocciato** | VM: 7, 13 | — |
| 12.3.2 Costruisci | **non collaudato**; **VM Rocky 9.8, FRR 8.5.3 (21/12): default annunciata passa: FRR la annuncia anche senza «always», partendo dalla rotta del kernel. **Guasto del kit trovato**: verso `isp` il correttore ascoltava per 3 s, con Hello ogni 10 s, quindi OSPF verso isp passava spesso. Ora ascolta 11 s e OSPF verso `isp` è bocciato** | VM: 7, 13 | — |
| 12.3.3 Guasto multiplo | **non collaudato**; **VM Rocky 9.8, FRR 8.5.3 (21/12): riparata passa; non riparata e riparata a metà bocciate** | VM: 2, 11, 1, 12 (le quattro coppie) | — |
| 13.1.0 Previsioni | **non collaudato**: nel container non c'è FRRouting; **VM Rocky 9.8, FRR 8.5.3 (21/12): righe provate: OPEN, KEEPALIVE, UPDATE (anche quelli rimandati indietro, con l'AS path allungato), sessione in Idle dopo il cambio di AS** | — | — |
| 13.1.1 Previsione del filo | **non collaudato** con FRR; il lettore dei messaggi BGP è provato su pacchetti costruiti a mano e letti con `tcpdump` 4.99.4 (OPEN con AS, hold e identificativo, UPDATE con AS path di 4 byte e next hop, keepalive e fine della tabella scartati); **VM Rocky 9.8, FRR 8.5.3 (21/12): **guasto della lezione trovato**: FRR rimanda le strade anche al vicino da cui le ha imparate (r1 rimanda a r2 le sue due LAN, r2 rimanda a r1 la sua), e l'Indizio 2 diceva il contrario. Corretti l'Indizio e il riquadro del contesto («A chi la passa»). La previsione con gli 8 messaggi passa, quella con 5 è bocciata** | VM: 11, 7 | — |
| 13.1.2 Costruisci | **non collaudato** con FRR; catena, rotte e strade provate con FRR finto e rotte `proto bgp` scritte a mano; **VM Rocky 9.8, FRR 8.5.3 (21/12): catena giusta passa, AS di r3 sbagliato bocciato; `clear ip bgp *` riapre le sessioni in pochi secondi. **Guasto del kit trovato**: la strada da h1 a h3 non poteva mai passare, perché r3 risponde dall'indirizzo del transito r2-r3, che BGP non annuncia, e r1 lo scarta (`rp_filter` = 1 nei namespace di Rocky). Ora si controllano i primi due salti; aggiunta una domanda nel «Dopo» del problema 2** | 11; VM: 11, 7 | — |
| 13.1.3 Guasto multiplo | **non collaudato**; **VM Rocky 9.8, FRR 8.5.3 (21/12): riparata passa; non riparata e riparata a metà bocciate** | VM: 7, 1, 3, 2, 34, 4 (le sei coppie) | — |
| 13.2.0 Previsioni | **non collaudato**; **VM Rocky 9.8, FRR 8.5.3 (21/12): righe provate: due strade pari decise dall'identificativo, `advertised-routes` che mostra il transito verso isp-b, isp-b con due strade** | — | — |
| 13.2.1 Costruisci | **non collaudato** con FRR; fornitori, azienda, strade e controllo del transito provati con rotte scritte a mano; **VM Rocky 9.8, FRR 8.5.3 (21/12): preferenza e filtro giusti passano. **Guasto del kit trovato**: senza filtro passava, perché il correttore si accontentava del primo istante dopo il cavo spento, quando la rotta non c'è ancora; quella attraverso azienda arriva un secondo dopo. Ora guarda per 10 secondi, e senza filtro è bocciato** | 11; VM: 11, 7 | — |
| 13.2.2 Costruisci | **non collaudato**; **VM Rocky 9.8, FRR 8.5.3 (21/12): allungamento verso isp-b passa, verso isp-a bocciato. Stesso `rp_filter` del 13.1.2: da internet il salto di azienda non risponde, quindi si controllano i primi due salti (da dove si entra), e il compito lo dice** | VM: 11, 7 | — |
| 13.2.3 Guasto multiplo | **non collaudato**; **VM Rocky 9.8, FRR 8.5.3 (21/12): **guasto del kit trovato**: FRR 8.5 rifiuta `no set as-path prepend 64510 64510` (vuole `no set as-path prepend`), quindi il guasto «allungamento» si fermava a metà e non c'era. Corretto; ora le sei coppie: riparata passa, non riparata e a metà bocciate. FRR rilegge da solo le strade ricevute quando cambia la route-map in entrata** | VM: 11, 8, 5, 2, 1, 3 (le sei coppie) | — |
| 13.3.0 Previsioni | **non collaudato**; **VM Rocky 9.8, FRR 8.5.3 (21/12): righe provate: dopo l'annuncio del /25 di intruso `inet` ha due rotte e il traffico per uff va a intruso; azienda manda verso isp-a la parte bassa della sua stessa LAN, e uff non raggiunge internet** | — | — |
| 13.3.1 Risposte | **non collaudato** sulla VM; la variante e la strada vincente provate a parte; **VM Rocky 9.8, FRR 8.5.3 (21/12): risposte giuste passano; «AS path prima della local preference» bocciato sul seme 7** | 11; VM: 1, 3, 7, 40 (le tre strade e «pari») | — |
| 13.3.2 Guasto multiplo | **non collaudato**; la rete con `intruso` e i filtri provata con FRR finto; **VM Rocky 9.8, FRR 8.5.3 (21/12): riparata passa; non riparata e riparata a metà bocciate** | 11; VM: 1, 23, 11 (le tre coppie) | — |
| 14.1.0 Previsioni | container: righe provate (il primo verdetto decide, contatori, maniglie, `insert`, politica drop sulla catena vuota) | — | prova sulla VM (nftables 1.0 di Rocky) |
| 14.1.1 Costruisci | container: firewall giusto passa; politica accept, rifiuto invece di silenzio, senza loopback bocciati | 101, 512, 158 | prova sulla VM |
| 14.1.2 Guasto multiplo | container: non riparata bocciata, riparata con le regole passa, tabella rifatta da capo bocciata; coppie (ordine politica), (lo porta) | 101, 512, 158 | prova sulla VM; le altre coppie |
| 14.2.0 Previsioni | container: rete e servizi provati; `conntrack -L` no (il container non ha `conntrack-tools`) | — | prova sulla VM con `conntrack` |
| 14.2.1 Costruisci | container: router giusto passa; senza le risposte e con la DMZ aperta verso la LAN bocciati | 101, 512, 158 | prova sulla VM |
| 14.2.2 Costruisci | container: con `related` sul collegamento stretto (`isp`–`dc`) passa; senza `related` (l'upload si blocca: 0 byte) e senza il collegamento stretto bocciati | 101, 512, 158 | prova sulla VM |
| 14.2.3 Guasto multiplo | container: non riparata bocciata, riparata passa; coppie (dmz risposte), (dmz inoltro), (dmz errori) | 101, 512, 158 | prova sulla VM; le coppie con `inoltro` ed `errori` insieme |
| 14.3.0 Previsioni | container: righe provate (l'accept di una tabella non salva dal drop di un'altra sullo stesso gancio) | — | prova sulla VM |
| 14.3.1 Risposte | container: risposte giuste passano, «accept» bocciato | 101 | prova sulla VM, con firewalld su «reti» e Docker su «reti-docker»: che la tabella si chiami `inet firewalld` e la catena `DOCKER-USER` |
| 14.3.2 Guasto multiplo | container: non riparata bocciata, riparata passa; le tre coppie di tabelle | 101, 512, 158 | prova sulla VM |
| 15.1.0 Previsioni | **non collaudato**: nel container non ci sono `named` e `unbound` | — | prova sulla VM: rimandi senza `aa`, risposta con `aa`, REFUSED per la ricorsione |
| 15.1.1 Previsione del filo | **non collaudato** con named e unbound; il lettore del filo è provato su pacchetti DNS costruiti a mano e letti con `tcpdump` 4.99.4 (domande con e senza `rd`, rimandi, risposta con autorità, NXDOMAIN) | — | da collaudare sulla VM: previsione giusta passa, `aa` sbagliato bocciato; che unbound, con la minimizzazione spenta, chieda il nome intero a ogni livello |
| 15.1.2 Costruisci | **non collaudato**; le letture di `dig` (esito, flag, risposte, TTL) provate su risposte vere di dnsmasq autoritativo | — | da collaudare sulla VM: zona giusta passa, server con ricorsione bocciato, TTL sbagliato bocciato; che named parta come root nel namespace con i file in `/run/lab-dns` |
| 15.2.0 Previsioni | **non collaudato** | — | prova sulla VM (il TTL che scende, la cache negativa) |
| 15.2.1 Costruisci | **non collaudato** | — | da collaudare sulla VM: risolutore giusto passa, aperto a tutti bocciato |
| 15.2.2 Guasto multiplo | **non collaudato** | — | da collaudare sulla VM: le cinque coppie di cause |
| 15.3.0 Previsioni | **non collaudato** | — | prova sulla VM: `ad`, SERVFAIL per il record falsificato, la risposta con `+cd` |
| 15.3.1 Costruisci | **non collaudato** | — | da collaudare sulla VM: zona firmata con il DS al registro passa, senza DS bocciata; che unbound accetti un DS come ancora |
| 15.3.2 Guasto multiplo | **non collaudato** | — | da collaudare sulla VM: le sei coppie di cause |
| 16.1.0 Previsioni | container: righe provate (verifica con e senza l'intermedia, curl senza e con la radice, il nome al posto dell'indirizzo, la catena mandata dal server) | — | prova sulla VM (OpenSSL 3.0 o 3.2 di Rocky) |
| 16.1.1 Costruisci | container: PKI giusta passa; certificato firmato dalla radice, senza SAN, intermedia senza `pathlen:0`, durata di 825 giorni bocciati | 3, 101, 158, 40 | prova sulla VM |
| 16.1.2 Risposte | container: lettura giusta passa, scadenza sbagliata bocciata; chiavi RSA ed EC, CA e non CA | 3, 101, 158, 40 | prova sulla VM |
| 16.2.0 Previsioni | container: in TLS 1.2 si leggono sul filo il nome e le CA, in TLS 1.3 solo il nome (SNI) | — | prova sulla VM |
| 16.2.1 Previsione del filo | container: previsione giusta passa, «certificato in chiaro anche in TLS 1.3» bocciato; il lettore dei record ricompone i flussi TCP | 3, 101, 158, 40 | prova sulla VM: che curl e il TLS di Python mandino il `change_cipher_spec` di compatibilità in TLS 1.3 |
| 16.2.2 Guasto multiplo | container: non riparata bocciata, riparata passa; coppie (catena scaduto), (catena versione), (catena nome), (nome versione) | 3, 101, 158, 40 | prova sulla VM; la coppia (scaduto versione) |
| 16.3.0 Previsioni | container: senza certificato l'avviso «certificate required», con il certificato si entra, le CA accettate dal server | — | prova sulla VM |
| 16.3.1 Costruisci | container: mTLS giusto passa; senza la verifica del client e con un certificato del client per server bocciati | 3, 101, 158, 40 | prova sulla VM |
| 16.3.2 Guasto multiplo | container: non riparata bocciata, riparata passa; coppie (ca catena), (catena scaduto), (eku scaduto), (catena eku) | 3, 101, 158, 40 | prova sulla VM; le altre coppie |
| 17.1.0 Previsioni | **non collaudato**: il kernel del container non ha WireGuard | — | prova sulla VM: nessuna stretta di mano prima del primo ping, poi sì; pacchetti UDP di 128 byte per un ping; MTU di `wg0` 1420 |
| 17.1.1 Previsione del filo | container: il lettore dei messaggi WireGuard, su una cattura costruita a mano con i cinque tipi | — | da collaudare sulla VM: il filo dei tre casi (stretta di mano cominciata da chi manda, nessuna stretta nuova nel secondo, una sola iniziazione senza risposta nel terzo) e che nessun ritentativo cada nella cattura del terzo caso; previsione sbagliata bocciata |
| 17.1.2 Costruisci | **non collaudato**: la rete delle sedi sì (container), WireGuard no | — | da collaudare sulla VM: soluzione giusta passa; senza le rotte, o con gli indirizzi consentiti della sola rete del tunnel, bocciata; due semi |
| 17.1.3 Guasto multiplo | **non collaudato** | — | da collaudare sulla VM: le tre coppie di cause, non riparata bocciata e riparata passa |
| 17.2.0 Previsioni | **non collaudato**: il kernel del container non ha i tipi ESP di xfrm | — | prova sulla VM: le quattro SA e le sei politiche, ESP con gli SPI della variante, i contatori |
| 17.2.1 Costruisci | **non collaudato** | — | da collaudare sulla VM: soluzione giusta passa; senza le politiche `fwd`, o con gli SPI scambiati, bocciata; due semi |
| 17.2.2 Guasto multiplo | **non collaudato** | — | da collaudare sulla VM: le sei coppie di cause; i motivi di scarto in `/proc/net/xfrm_stat` per ognuna |
| 17.3.0 Previsioni | **non collaudato** | — | prova sulla VM: dopo `conntrack -D` il primo ping dall'ufficio si perde, sei secondi dopo passa e `gwA` vede `casa` su una porta nuova |
| 17.3.1 Costruisci | container: la rete di casa (NAT, i due tempi di conntrack, primo salto in `modem`); il NAT con un flusso UDP emulato in Python, con un solo pacchetto a 10,2 secondi come quello che WireGuard manda da solo: la porta resta la stessa, a 15 secondi l'ufficio raggiunge ancora casa, a 25 no | — | da collaudare sulla VM con WireGuard: soluzione giusta passa; senza il pacchetto che tiene vivo il NAT, o con un intervallo di 25 secondi, bocciata |
| 17.3.2 Guasto multiplo | **non collaudato** | — | da collaudare sulla VM: le tre coppie di cause |
| 18.1.0 Previsioni | container: tutte le righe (la connessione persistente che dura i 10 secondi del server, HTTP/1.0 che chiude, `400` senza `Host`, HEAD, `401` e Basic, `api.lab` con l'intestazione `Host`) | — | prova sulla VM: `ncat --no-shutdown` di nmap-ncat 7.92 |
| 18.1.1 Previsione del filo | container: i tre giri danno il filo atteso; previsione giusta passa, «tutto su una connessione» bocciata | 3, 101, 40 (i tre giri) | prova sulla VM con curl 7.76: che con `--http1.0` non chieda di tenere aperta la connessione |
| 18.1.2 Riga | container: riga giusta passa (con il nome dato a curl, e con l'intestazione `Host`); senza JSON fra i formati, con l'indirizzo e senza `Host`, con il corpo stampato bocciate | 3, 101, 40 | prova sulla VM |
| 18.2.0 Previsioni | **non collaudato**: nel container non c'è HAProxy | — | prova sulla VM; che `show stat` dia lo stato nel campo 18 |
| 18.2.1 Costruisci | container, con un bilanciatore finto in Python al posto di HAProxy: soluzione giusta passa, senza controllo di salute bocciata | 7 | da collaudare sulla VM con HAProxy: giusta passa; senza controlli, e con il TLS aperto su `lb` con una chiave copiata, bocciate |
| 18.2.2 Costruisci | container, con il bilanciatore finto: giusta passa; con il solo controllo TCP, senza cookie, senza `X-Forwarded-For` bocciate | 7 | da collaudare sulla VM con HAProxy |
| 18.2.3 Guasto multiplo | **non collaudato** | — | da collaudare sulla VM: le sei coppie di cause, e i sintomi attesi (`503` per tutti con `salute`, `504` su `/rapporto` con `tempo`, `404` su `/api/stato` con `percorso`) |
| 18.3.0 Previsioni | **non collaudato** | — | prova sulla VM: `h2` scelto con ALPN, `alt-svc`, `x-forwarded-proto`, la versione della richiesta che arriva al server |
| 18.3.1 Previsione del filo | container: il lettore delle connessioni e dell'ALPN, con un TLS finto senza HTTP/2 (i casi in HTTP/1.1 e il rinvio danno le righe attese) | — | da collaudare sulla VM con HAProxy: che curl 7.76 con `--parallel` e HTTP/2 apra una sola connessione |
| 18.3.2 Costruisci | **non collaudato** | — | da collaudare sulla VM: giusta passa; senza ALPN, senza rinvio, con un rinvio `302` bocciate |
| 18.3.3 Risposte | container: risposte giuste passano, sbagliate bocciate; la cattura costruita dal kit letta da `tcpdump` | 7, 99 | prova sulla VM: cosa riconosce `tshark` nella cattura |
| 19.1.0 Previsioni | **non collaudato**: nel container non c'è netem | — | prova sulla VM: RTT di 100 ms; con `-w 64K` intorno a 5 Mbit/s |
| 19.1.1 Previsione del filo | container: il lettore dei giri, su una cattura costruita a mano | — | da collaudare sulla VM con netem: giri che raddoppiano partendo da 4 e da 10 segmenti, e che la finestra di ricezione iniziale di `cli` non fermi l'ultimo giro; previsione sbagliata bocciata; due semi, uno per finestra iniziale |
| 19.1.2 Risposte | container: risposte giuste passano (confrontate con un calcolo a parte, compreso il caso in cui la finestra supera la banda), sbagliate bocciate | 5, 17, 333 | — |
| 19.2.0 Previsioni | **non collaudato**: netem | — | prova sulla VM: CUBIC con l'1% di perdite molto sotto i 50 Mbit/s, BBR vicino |
| 19.2.1 Costruisci | **non collaudato**: netem | — | da collaudare sulla VM: con BBR in `srv` passa, con CUBIC bocciata; confermare la soglia di 20 Mbit/s su due semi |
| 19.2.2 Guasto multiplo | **non collaudato**: netem | — | da collaudare sulla VM: le sei coppie; che con ogni guasto il backup resti sotto i 10 Mbit/s e che, riparato, superi i 40 |
| 19.3.0 Previsioni | container: la coda di mille pacchetti (intorno a un secondo di ritardo sotto carico) | — | prova sulla VM con fq_codel, che nel container manca |
| 19.3.1 Costruisci | container: giusta passa; senza QoS, con la classificazione per porta invece che per DSCP, senza marcatura in `srv` bocciate | 7 | prova sulla VM |
| 19.3.2 Guasto multiplo | container: le sei coppie di cause, non riparate bocciate e riparate passano | 1, 11, 23, 35, 47, 58 | prova sulla VM |
| 20.1.0 Previsioni | **non collaudato**: nel container Docker non è acceso | — | prova sulla VM `reti-docker` |
| 20.1.1 Costruisci | container: giusta passa; senza masquerade e senza la porta pubblicata bocciate | 7, 44 | prova sulla VM |
| 20.1.2 Risposte | **non collaudato**: le risposte si leggono da Docker | — | da collaudare sulla VM `reti-docker`: risposte giuste passano, sbagliate bocciate; che il capo della veth si trovi dal numero di `iflink` |
| 20.2.0 Previsioni | **non collaudato**: kind | — | prova sulla VM `reti-docker` |
| 20.2.1 Previsione del filo | **non collaudato** | — | da collaudare sulla VM `reti-docker`: il filo dei tre casi (pod verso pod senza NAT, NodePort sul nodo senza web con la sorgente cambiata nel nodo, NodePort sul nodo con web visto prima della traduzione), su due semi (web sui due nodi) |
| 20.2.2 Costruisci | **non collaudato** | — | da collaudare sulla VM `reti-docker`: giusta passa; selettore sbagliato, porta di destinazione sbagliata, una replica sola bocciate |
| 20.3.0 Previsioni | **non collaudato** | — | prova sulla VM `reti-docker`: prima di tutto, che le politiche blocchino davvero |
| 20.3.1 Risposte | container: risposte giuste passano, sbagliate bocciate | 12 | — |
| 20.3.2 Costruisci | **non collaudato** | — | da collaudare sulla VM `reti-docker`: giusta passa; senza DNS, senza la negazione di partenza, con `api` aperto a tutti bocciate |
| 20.3.3 Guasto multiplo | **non collaudato** | — | da collaudare sulla VM `reti-docker`: le sei coppie di cause |
| 21.1.0 Previsioni | container: le righe provate sulla rete del kit | — | prova sulla VM |
| 21.1.1 Costruisci | container: giusta passa; con una tabella sola per le due sottoreti, e con l'Elastic IP sulla scheda di `web`, bocciate | 5, 77 | prova sulla VM |
| 21.1.2 Guasto multiplo | container: le sei coppie di cause, non riparate bocciate e riparate passano | 1, 9, 18, 27, 36, 46 | prova sulla VM |
| 21.2.0 Previsioni | container: la rete delle Previsioni e i dieci collegamenti | — | prova sulla VM |
| 21.2.1 Costruisci | container: giusta passa; NACL con lo stato, NACL senza le risposte in entrata, 22 aperta a tutti bocciate | 5, 61 | prova sulla VM |
| 21.2.2 Risposte | container: le due varianti della NACL (regola dell'ufficio a 90 e a 110), giuste passano e sbagliate bocciate | 1, 31 | — |
| 21.2.3 Guasto multiplo | container: le sei coppie di cause, non riparate bocciate e riparate passano | 1, 2, 3, 4, 5, 20 | prova sulla VM |
| 21.3.0 Previsioni | **non collaudato**: serve un conto AWS | — | prova con il conto vero |
| 21.3.1 Sistema | container, con una CLI di AWS finta: budget giusto passa | — | da collaudare con il conto vero: budget giusto passa; senza budget, con 10 USD, senza email bocciati |
| 21.3.2 Costruisci | container, con stati di Terraform finti: giusto passa (con le rotte e le regole dentro le risorse e a parte); 22 aperta a tutti, `lab-db` per indirizzo, privata verso internet, tabella non associata bocciati | — | da collaudare con il conto vero e Terraform: un `apply` vero |
| 21.3.3 Sistema | container, con la CLI finta: dopo il destroy passa, senza bocciato | — | da collaudare con il conto vero |
| 22.1.0 Previsioni | container: l'attacco ARP (per vittima e gateway compare il MAC di attaccante) e il DHCP abusivo che vince | — | prova sulla VM |
| 22.1.1 Attacco e difesa | container: la difesa sullo switch passa; nessuna difesa, il blocco di tutto l'ARP di attaccante, la voce statica solo su vittima bocciati | 7, 44 | prova sulla VM |
| 22.1.2 Attacco e difesa | container: il blocco delle risposte DHCP dalle porte non fidate passa; nessuna difesa e il blocco di tutto il DHCP bocciati | 7, 44 | prova sulla VM |
| 22.2.0 Previsioni | container: la scansione trova 22, 443, 6379 e 9100; senza SYN cookie il cliente non entra durante il flood | — | prova sulla VM: i contatori di `nstat` |
| 22.2.1 Attacco e difesa | container: giusta passa; il solo blocco della 6379, il blocco di tutto tranne la 443, un firewall che chiude anche `lo` bocciati | 7 | prova sulla VM |
| 22.2.2 Attacco e difesa | container: SYN cookie e limite per sorgente insieme passano; uno dei due da solo bocciato; senza difese il sito risponde zero volte su tre a ogni attacco | 7 | prova sulla VM (il ritmo del flood del kit, duemila SYN al secondo, è scelto per non riempire la tabella di conntrack) |
| 22.2.3 Risposte | container: giuste passano, sbagliate bocciate; la cattura letta con `tcpdump -vvv` | 7 | prova con `tshark` sulla VM |
| 22.3.0 Previsioni | **non collaudato**: nel container non c'è Suricata | — | prova sulla VM |
| 22.3.1 Costruisci | **non collaudato** | — | da collaudare sulla VM: regole giuste passano; senza soglie (falsi positivi su `cli`), con la soglia della scansione troppo alta, senza la regola di Redis bocciate |
| 22.3.2 Guasto multiplo | **non collaudato** | — | da collaudare sulla VM: le sei coppie di cause |
| 23.1.0 Previsioni | **non collaudato**: nel container non c'è Scapy | — | prova sulla VM |
| 23.1.1 Costruisci | container: un server con un thread per cliente passa; un server a un cliente alla volta (bocciato dal cliente fermo) e uno che cade su `SOMMA 2 x` bocciati | 7, 44 | prova sulla VM (Python 3.9) |
| 23.1.2 Costruisci | container, con un programma che usa un socket `AF_PACKET` al posto di Scapy: l'elenco giusto passa; senza i MAC bocciato | 7, 44 | da collaudare sulla VM con Scapy (`srp`) |
| 23.2.0 Previsioni | container: accesso, pagine, rotte, 404; nel ciclo di otto richieste le prime passano, poi arriva `429` con `Retry-After` | — | prova sulla VM |
| 23.2.1 Risposte | container: giuste passano, sbagliate bocciate | 7, 44 | — |
| 23.2.2 Costruisci | container: giusto passa (12 controlli); una pagina sola, senza gestire il `429`, riprovando subito senza aspettare, `POST` alla cieca (409 come «presente»), riaccendendo anche le riserve, uscendo con 1 invece di 2, la parola d'ordine nel codice: tutti bocciati | 7, 44 | prova sulla VM (Python 3.9) |
| 23.3.0 Previsioni | **non collaudato**: nel container non ci sono Ansible né le due VM | — | prova sulla VM |
| 23.3.1 Costruisci | **non collaudato**; provate solo le parti del correttore che non chiedono le VM (lettura del riepilogo, pulizia di `/etc/hosts` su una copia) | — | da collaudare sulla VM: un progetto giusto passa; uno senza gestore (la deriva resta nel profilo o non viene applicata), uno con `command` sempre `changed`, uno senza la zona permanente bocciati |
| 23.3.2 Guasto | **non collaudato**; provato che i quattro progetti guasti siano YAML validi e che i modelli, resi con Jinja2, diano gli indirizzi e la rotta attesi | — | da collaudare sulla VM: i quattro guasti, riparati e no |
| 24.1.0 Previsioni | container: i contatori di `ip -s link` crescono di 1000 pacchetti per verso con il `ping` | — | prova sulla VM (iputils 20210202) |
| 24.1.1 Risposte | container: le risposte calcolate a parte con `awk` passano; il più «chiacchierone» per righe, il giro sbagliato, i tentativi al posto delle porte bocciati; verificato che contare le righe, sommare in tutte e due le direzioni, ignorare la destinazione o la finestra porti a una macchina diversa | 7, 44 | — |
| 24.1.2 Costruisci | container: giusto passa (23 controlli); velocità al posto dei contatori, una sola interfaccia, senza le righe `# TYPE`, connessioni contate in tutti gli stati: bocciati | 7, 44 | prova sulla VM (Python 3.9) |
| 24.2.0 Previsioni | **non collaudato**: nel container non c'è bpftrace; provato che i quattro programmi di `app` si diano il loro nome e aprano le connessioni al ritmo della variante | — | prova sulla VM |
| 24.2.1 Risposte | container: giuste passano, sbagliate bocciate (il correttore confronta con la variante, non guarda la rete) | 7, 44 | da provare sulla VM che le risposte si trovino con bpftrace (`tcplife.bt` e i kilobyte) |
| 24.2.2 Guasto | container: le perdite fatte con nftables, in `r` o nel server; senza riparare bocciato, riparato passa, «riparato» anche il server lento bocciato, diagnosi sbagliata bocciata | 7, 44, 101 | prova sulla VM; da vedere con `tcpretrans.bt` |
| 25.1.1 Prova (sede A) | container, senza le VLAN (il kernel del container non le ha): con due cavi al posto del trunk passano DHCP, DNS, instradamento fra le sottoreti, isolamento ARP e NAT; il controllo delle VLAN di `ra` provato su un'uscita d'esempio di `ip -d link` | 7, 44 | da collaudare sulla VM con le VLAN: trunk con le VLAN 10 e 20 passa, due cavi bocciati |
| 25.1.2 Prova (VPC) | container: giusta passa; l'EIP sull'interfaccia di `w` bocciato | 7, 44 | prova sulla VM |
| 25.1.3 Prova (tunnel) | container: giusta passa; una VXLAN senza scheda sotto, con la MTU di 1500, bocciata (MTU e frammenti creati da `ra`) | 7, 44 | prova sulla VM: il JSON di `ip` per le VXLAN, letto qui come testo perché la `iproute2` di Ubuntu lo scrive rotto |
| 25.1.4 Prova (firewall) | container: giusta passa; il database aperto a tutta la sede A, un firewall senza stato, l'EIP su `w` bocciati dove devono | 7, 44 | prova sulla VM |
| 25.1.5 Prova (guasto multiplo) | container, su una copia del kit senza il filtro VLAN del ponte: tutti i guasti tranne `vlan` (semi 1, 2, 3); senza riparare, con due guasti su tre, con la diagnosi incompleta, con una scheda rifatta: bocciato; riparato del tutto: passa | 1, 2, 3 | da collaudare sulla VM: il guasto `vlan` (filtro VLAN del ponte `sw`) |
