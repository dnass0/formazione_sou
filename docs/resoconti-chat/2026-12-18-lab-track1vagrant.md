# Resoconto – 2026-12-18 – Lab track1Vagrant, lezione 01, problema 2

## Di cosa abbiamo parlato

1. Ripresa del lab track1Vagrant dal problema 2 della lezione 01 (rete privata e cartella condivisa). Macchina `default` spenta, `Vagrantfile` con box `openlogic/rockylinux-9` e hostname `palestra`.
2. Scomposizione proposta da te: controllare la configurazione, installare le Guest Additions, verificare, ping. Domanda di Claude: la seconda scheda si dichiara dentro la VM o altrove? (in sospeso)
3. Tua domanda: perché serve una seconda scheda di rete? Spiegati NAT di VirtualBox e rete host-only, con disegni.
4. Tuo riassunto: NAT ◐ (c'è una rete privata, dal Mac si vede solo l'inoltro), host-only come un cavo ✅, «la VM esce su internet con il port forwarding» ❌ (esce con la traduzione del NAT; l'inoltro serve solo in entrata).
5. Tua domanda: se il NAT è il router di casa, perché bisogna inoltrare una porta? Approfondimento sulla tabella del NAT.

## Concetti spiegati

- NAT di VirtualBox come il router di casa: uscita automatica (traduzione), entrata solo dalle porte inoltrate; `ping` (ICMP) non si inoltra.
- Rete host-only: una rete fra il Mac e le sue VM, senza internet; la VM tiene anche la scheda NAT.
- La tabella del NAT: una riga scritta in automatico per ogni connessione che parte dalla VM; il port forwarding è una riga scritta in anticipo per le connessioni che arrivano da fuori.

## Decisioni prese

- Nuova regola: nelle spiegazioni, quando aiuta, un disegno semplice e pulito.

## File creati o modificati

- `docs/resoconti-chat/2026-12-18-lab-track1vagrant.md`: questo resoconto.

## Cose che devo fare io

- [ ] Problema 2 della lezione 01

## Domande aperte / da riprendere

- Rispondere: la seconda scheda si dichiara dentro la VM o altrove, e perché?
- Restano dal resoconto precedente: ripasso settimanale, mensile e recupero; `vagrant halt` forzato; porte nella lezione 04; issue #1; PDF Typst o LaTeX; idea per la lezione 02; rilettura del glossario.
