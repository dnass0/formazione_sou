---
tags:
  - lezione
  - reti
aliases:
  - Reti 20.3 — Entrare da fuori e chiudere
---
# Reti 20.3 — Entrare da fuori e chiudere

Due domande per ogni applicazione in un cluster: come ci arriva chi sta fuori, e chi può parlare con chi dentro. Alla prima risponde la **Gateway API**, che ha preso il posto di Ingress; alla seconda le **NetworkPolicy**. Qui leggi un ingresso descritto con la Gateway API, chiudi un'applicazione a tre strati lasciando aperto solo il necessario e ripari le politiche di un collega.

```sh
cd ~/formazione_sou/studio/lab/reti
sudo ./prepara.sh 20 3 && cd palestra/m20/l3
cat dati/variante.txt
```

> [!info] Le ipotesi di tutta la lezione
> - Hai fatto la lezione 2: il cluster `lab` di kind, nella VM `reti-docker`. Il problema 1 si può fare anche senza cluster: basta leggere `dati/gateway.yaml`.
> - `prepara.sh` accende nel namespace `lab3` un'applicazione a tre strati, tre pod `agnhost netexec` con un Service ciascuno: `front` (porta 8080), `api` (8080) e `db` (5432, come un database PostgreSQL). Nel namespace `fuori` c'è il pod `client`. Tutto è in `dati/app.yaml`. Ogni pod ha l'etichetta `app` con il suo nome.
> - Le NetworkPolicy le applica il programma di rete del cluster: in kind è kindnet, e il problema 0 ti fa verificare che le applichi davvero. La documentazione è su kubernetes.io (*Network Policies*, *Gateway API*); `kubectl explain networkpolicy.spec` la dà anche senza rete.
> - `agnhost connect HOST:PORTA` esce con 0 se la connessione si apre; il nome dell'host passa dal DNS del cluster.

## La mappa

| # | Problema | Tipo | Stato |
|---|---|---|---|
| 0 | Previsioni — le NetworkPolicy | Previsioni | — |
| 1 | `risposte.txt` — un ingresso con la Gateway API | Risposte | — |
| 2 | `p2.sh` — l'applicazione chiusa | Costruisci | — |
| 3 | Le politiche del collega (due guasti) | Guasto | — |

---

## Problema 0 — Previsioni

**Situazione.** L'applicazione di `lab3` è accesa, senza nessuna politica. Provi chi raggiunge chi, poi applichi le politiche documentate (`dati/politiche.yaml`) e riprovi.

> [!info] Il contesto
> **Lo scenario.** In un cluster, per partenza, ogni pod raggiunge ogni altro pod, di qualunque namespace. Un pod compromesso arriva al database. Le NetworkPolicy sono il firewall fra i pod.
> - **NetworkPolicy**: una regola che sceglie dei pod con un selettore (`podSelector`) e dice da chi possono ricevere (`ingress`) e verso chi possono mandare (`egress`), con quali porte. Appena un pod è scelto da una politica per un verso, in quel verso passa solo ciò che qualche politica permette.
> - **Selettori**: `podSelector` sceglie pod per etichetta, nello stesso namespace; `namespaceSelector` sceglie namespace per etichetta (ogni namespace ha `kubernetes.io/metadata.name` con il suo nome).
>
> **Perché conta.** È il principio del minimo privilegio applicato alla rete. Il CKA e il CKS lo chiedono, e i guasti più comuni sono due: il DNS dimenticato e un'etichetta sbagliata.

**Compito.** Per ogni riga scrivi **prima** cosa ti aspetti, poi lanciala.

```sh
kubectl -n lab3 get pods -o wide --show-labels                 # chi c'è, con quali etichette?
kubectl -n fuori exec client -- /agnhost connect db.lab3:5432 --timeout=3s; echo $?   # da un altro namespace al database?
kubectl -n lab3 exec front -- /agnhost connect db:5432 --timeout=3s; echo $?          # dal front al database?
less dati/politiche.yaml                                       # cinque politiche: cosa permette ognuna?
kubectl apply -f dati/politiche.yaml
kubectl -n fuori exec client -- /agnhost connect db.lab3:5432 --timeout=3s; echo $?   # e adesso?
kubectl -n fuori exec client -- /agnhost connect front.lab3:8080 --timeout=3s; echo $?
kubectl -n lab3 exec api -- /agnhost connect db:5432 --timeout=3s; echo $?
kubectl -n lab3 exec db -- /agnhost connect api:8080 --timeout=3s; echo $?            # e il database verso api?
kubectl -n lab3 delete networkpolicy dns
kubectl -n lab3 exec api -- /agnhost connect db:5432 --timeout=3s; echo $?            # senza la politica «dns»?
kubectl -n lab3 delete networkpolicy --all
```

**Verifica.** A mano, con Claude.

**Dopo.** Perché senza la politica `dns` anche `api` verso `db` smette di funzionare, se la politica fra i due c'è? La politica `niente` sceglie tutti i pod e non permette niente: perché serve? Una connessione permessa all'andata ha bisogno di una regola anche per la risposta?

---

## Problema 1 — Un ingresso con la Gateway API

**Situazione.** Il negozio online di un cliente descrive il suo ingresso con la Gateway API: le risorse sono in `dati/gateway.yaml`. Prima di applicarle, il cliente vuole sapere cosa succederà alle richieste.

> [!info] Il contesto
> **Lo scenario.** Ingress, la vecchia risorsa per entrare in un cluster da fuori, aveva un controller molto diffuso, ingress-nginx, che il progetto Kubernetes ha ritirato a marzo 2026. Al suo posto c'è la Gateway API, che divide il lavoro fra più ruoli.
> - **GatewayClass**: dice quale programma (il *controller*) realizza i Gateway di quella classe; la scrive chi gestisce il cluster.
> - **Gateway**: un punto di ingresso, con i suoi **ascoltatori** (*listener*: protocollo, porta, nomi accettati).
> - **HTTPRoute**: le regole di instradamento delle richieste HTTP, attaccate a un Gateway (`parentRefs`): per nome dell'host, percorso, intestazioni, con i servizi di destinazione (`backendRefs`) e i loro **pesi**.
>
> **Perché conta.** Il CKA chiede di usare la Gateway API; nel lavoro, leggere una HTTPRoute vuol dire sapere dove finisce una richiesta prima che arrivi una telefonata.

**Compito.** In `risposte.txt`, una riga per chiave:

```text
porta_di_ascolto: ...
servizio_per_api_ordini: ...
percentuale_ad_api_nuova: ...
servizio_per_la_radice: ...
servizio_per_admin_con_l_intestazione: ...
servizio_per_admin_senza_l_intestazione: ...
chi_dice_quale_programma_fa_il_gateway: ...
```

- `porta_di_ascolto`: la porta su cui ascolta il Gateway;
- `servizio_per_api_ordini`: il servizio che riceve la maggior parte delle richieste a `http://negozio.lab/api/ordini`;
- `percentuale_ad_api_nuova`: la percentuale di quelle richieste che va al servizio nuovo;
- `servizio_per_la_radice`: il servizio che riceve `http://negozio.lab/`;
- `servizio_per_admin_con_l_intestazione`: il servizio che riceve una richiesta a `admin.lab` con l'intestazione `X-Ruolo: amministratore`;
- `servizio_per_admin_senza_l_intestazione`: e senza quell'intestazione (il nome di un servizio, oppure `nessuno`);
- `chi_dice_quale_programma_fa_il_gateway`: il tipo (*kind*) della risorsa che dice quale programma realizza il Gateway.

**Verifica.** `sudo ../../../verifica.sh 20 3 1`

<details><summary>Indizio 1</summary>

Una richiesta a `negozio.lab/api/ordini` corrisponde a due regole della HTTPRoute: quale vince? La specifica della Gateway API (su gateway-api.sigs.k8s.io, *HTTPRoute*) dice come si sceglie fra due prefissi.

</details>

<details><summary>Indizio 2</summary>

I pesi: sono percentuali, o parti di un totale? Quanto fa il totale qui?

</details>

**Dopo.** Chi, in un'azienda, scrive la GatewayClass, chi il Gateway e chi le HTTPRoute? Come useresti i pesi per un rilascio graduale (*canary*)? Cosa resta da fare perché queste risorse funzionino davvero in un cluster?

---

## Problema 2 — `p2.sh`: l'applicazione chiusa

**Situazione.** L'applicazione di `lab3` va chiusa: `front` è aperto a tutto il cluster, `api` solo a `front`, `db` solo ad `api`; ogni pod può usare il DNS del cluster e nient'altro che gli serva.

> [!info] Il contesto
> **Lo scenario.** È la configurazione che chiede ogni revisione di sicurezza di un cluster: si parte negando tutto, poi si apre una strada alla volta.
>
> **Perché conta.** Una politica troppo larga non protegge; una troppo stretta ferma l'applicazione al rilascio successivo. La prova è sempre la stessa: chi deve passare passa, chi no no.

**Compito.** `p2.sh` applica nel namespace `lab3` (con `kubectl`) le NetworkPolicy che fanno valere queste regole, e nessun'altra apertura:

- in entrata: `front` accetta da qualunque pod del cluster sulla 8080; `api` accetta solo da `front` sulla 8080; `db` accetta solo da `api` sulla 5432;
- in uscita: ogni pod di `lab3` può interrogare il DNS del cluster (i pod con l'etichetta `k8s-app: kube-dns` nel namespace `kube-system`, porta 53, UDP e TCP); `front` può aprire connessioni verso `api` sulla 8080, `api` verso `db` sulla 5432; nient'altro.

Il correttore rimette i pod, cancella le politiche di `lab3`, lancia `p2.sh` e prova nove collegamenti: da `client` (namespace `fuori`) verso `front`, `api` e `db`; da `front` verso `api` e `db`; da `api` verso `db` e `front`; da `db` verso `api` e `front`. Devono passare solo quelli permessi dalle regole.

**Verifica.** `sudo ../../../verifica.sh 20 3 2`

<details><summary>Indizio 1</summary>

Le Previsioni avevano cinque politiche: quali regole del compito coprono già, e cosa cambia?

</details>

<details><summary>Indizio 2</summary>

Un collegamento permesso non passa? Contalo da tutti e due i lati: l'uscita da chi apre e l'entrata in chi riceve. E il nome, prima ancora, si risolve?

</details>

**Dopo.** Perché `front` accetta «da qualunque pod del cluster» e non da qualunque indirizzo? Cosa servirebbe per accettare il traffico che arriva da un Gateway? Come proveresti le stesse regole senza un cluster (pensa al modulo 14)?

---

## Problema 3 — Le politiche del collega

**Situazione.** Accendi la rete del guasto con il comando di `dati/variante.txt`: le politiche di un collega, che dovevano fare come le tue del problema 2. Qualcosa non passa. Sono cambiate **due** cose.

> [!info] Il contesto
> **Lo scenario.** «Dopo il rilascio delle politiche, l'applicazione non risponde più»: si cerca la politica che manca o che sceglie i pod sbagliati, provando i collegamenti uno per uno.
>
> **Perché conta.** Le NetworkPolicy non danno errori: un'etichetta sbagliata è una politica valida che non sceglie nessuno.

**Compito.**

1. Trova le due cose cambiate e scrivile in `risposte.txt` con la chiave `cause:`, separate da uno spazio. Scegli fra:
   - `dns`: manca il permesso di interrogare il DNS del cluster;
   - `etichetta`: una politica sceglie da chi accettare con un'etichetta che nessun pod ha;
   - `porta`: una politica permette la porta sbagliata;
   - `uscita`: un pod non ha il permesso di uscire verso chi deve chiamare.
2. Riparale sul posto, modificando le politiche del collega (`kubectl edit` o `kubectl apply` delle stesse politiche corrette), senza cancellarle e rifarle: il correttore riconosce le politiche del kit da un'annotazione.

Il correttore controlla le cause, che le politiche siano ancora quelle del kit e la matrice del problema 2.

**Verifica.** `sudo ../../../verifica.sh 20 3 3`

<details><summary>Indizio 1</summary>

Prova i nove collegamenti del problema 2, uno per uno: quali non passano? Poi `kubectl -n lab3 describe networkpolicy`: per ognuno, quale politica dovrebbe permetterlo, in entrata e in uscita?

</details>

**Dopo.** Quale dei quattro guasti blocca tutto, anche ciò che le altre politiche permettono? Come lo riconosci in un minuto?

---

## Diario

Domande numerate, risposte e correzioni di questa lezione.


---

← [Lezione 2](l2-kubernetesConKind.md) · ↑ [Modulo 20](README.md) · → [Modulo 21](../21-retiCloud/README.md)
