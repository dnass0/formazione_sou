# Resoconto – 2026-12-16 – Creazione del mini lab track1Vagrant

## Di cosa abbiamo parlato
1. Richiesta: un mini lab per imparare al volo Vagrant e Docker, con l'unico obiettivo di arrivare ai due esercizi del DevOps Contest, `devops_everywhere` (semplice) e `ping_pong` (difficile). Nome: `track1Vagrant`.
2. Controllo del Mac: Intel `x86_64`, 16 GiB di RAM, VirtualBox 7.2.20 installato; Vagrant, Docker e Homebrew assenti. Il lab quindi si fa sul Mac, con Vagrant che comanda VirtualBox; Docker gira dentro le macchine di Vagrant.
3. Creato il lab: 5 lezioni a problemi e un correttore, sul modello di AdminLinux.

## Concetti spiegati
Nessuno ancora: il lab è pronto, lo studio non è cominciato. I concetti di base (cosa fa `vagrant up` nell'ordine, cosa fa `docker run` nell'ordine) sono nei riquadri «Il contesto» delle lezioni 01 e 03; nel libro andranno dopo che li avrai scoperti tu.

## Decisioni prese
- Il lab gira sul Mac: lezioni in `studio/lezioni/track1Vagrant/`, kit in `studio/lab/track1Vagrant/`, progetti in `palestra/lNN/`.
- Valori fissi per il correttore: rete `192.168.56.0/24`; lezione 01 `palestra`/`.10`, porta 8080 inoltrata; lezione 03 `docker1`/`.20`; lezioni 04 e 05 `node1`/`.11` e `node2`/`.12`, server eco sulla porta `8080`.
- Il ping pong deve partire da solo dopo `vagrant up`, senza script lasciati accesi sul Mac (interpretazione della portabilità chiesta da `devops_everywhere`).
- I progetti delle lezioni 02 e 05 possono stare in un repository a parte: `PROGETTO=percorso ../../verifica.sh NN`.
- I problemi che distruggono, ricreano o riavviano le macchine partono solo se chiamati per numero.

## File creati o modificati
- `studio/lezioni/track1Vagrant/00-percorso.md` … `05-ping-pong.md`: il percorso e le cinque lezioni.
- `studio/lab/track1Vagrant/prepara.sh`, `verifica.sh`: il kit (bash 3.2 di macOS). La logica di osservazione del ping pong è stata provata in simulazione (giusta, due container insieme, ritmo di 30 s, container fermo); il resto non è ancora stato provato con Vagrant vero, che non è installato.
- `.gitignore`: esclusa `.vagrant/` delle palestre.
- `studio/README.md`, `docs/README.md`, `PIANO_STUDIO.md`: collegamenti al lab.

## Cose che devo fare io
- [ ] Installare Vagrant dal sito ufficiale (vedi «Preparare il Mac» in `00-percorso.md`)
- [ ] Lezione 01, problema 0
- [ ] Ripasso quotidiano del 16/12

## Domande aperte / da riprendere
- Al primo uso del correttore con Vagrant vero, segnalare a Claude ogni controllo che boccia una cosa giusta.
- Restano dal resoconto dello Step 8: ripasso settimanale, mensile e recupero. Le parti del libro su `find`, SSH/agente e permessi sono state scritte il 16/12.
