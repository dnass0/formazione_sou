---
tags:
  - lezione
  - reti
aliases:
  - Reti 16.3 — mTLS
---
# Reti 16.3 — mTLS

Nelle lezioni 1 e 2 solo il server mostrava un certificato. Con **mTLS** lo mostra anche il client, e il server lascia entrare solo chi ne ha uno valido: niente password, solo certificati. È così che si parlano i servizi in un service mesh, e così si proteggono le API fra aziende. Qui guardi un server che chiede il certificato, ne costruisci uno e ripari quando nessuno riesce più a entrare.

```sh
cd ~/formazione_sou/studio/lab/reti
sudo ./prepara.sh 16 3 && cd palestra/m16/l3
cat dati/variante.txt
```

> [!info] Le ipotesi di tutta la lezione
> - Hai fatto le lezioni 1 e 2: la rete e la PKI del kit sono le stesse, in `dati/pki/`, con in più il certificato di un client (`client.crt`, la sua chiave e `client.pem`, cioè il certificato seguito dall'intermedia).
> - Il server mTLS è `openssl s_server`: una prova da laboratorio che risponde con una pagina di stato. La pagina è `openssl-s_server(1)`; per il client, `curl` con le opzioni del certificato e della chiave (`man curl`).

## La mappa

| # | Problema | Tipo | Stato |
|---|---|---|---|
| 0 | Previsioni — il server che chiede chi sei | Previsioni | — |
| 1 | `p1.sh` — solo i client con il certificato giusto | Costruisci | — |
| 2 | Nessuno entra più (due guasti) | Guasto | — |

---

## Problema 0 — Previsioni

**Situazione.** Accendi la rete delle Previsioni con il comando di `dati/variante.txt`: `srv` serve `https://web.lab` con mTLS, e accetta i client con un certificato firmato dalla PKI del kit. Ti colleghi senza certificato e con quello di `dati/pki/`. Al posto di `X` metti il numero della variante.

> [!info] Il contesto
> **Lo scenario.** In Kubernetes con Istio o Linkerd ogni servizio ha un certificato e ogni connessione fra servizi è mTLS, senza che il programma se ne accorga. Fra aziende, le API bancarie europee (PSD2) chiedono un certificato del client.
> - **mTLS** (*mutual TLS*, «TLS reciproco»): nella stretta di mano il server manda un `certificate_request`, e il client risponde con il suo certificato e con una firma che prova di avere la chiave.
> - **Uso della chiave per un client**: l'estensione *extendedKeyUsage* con `clientAuth`. Un certificato fatto solo per i server (`serverAuth`) non vale come certificato di un client.
>
> **Perché conta.** Con mTLS chi non ha un certificato non arriva nemmeno a fare una richiesta: si ferma alla stretta di mano. L'errore quindi non è una pagina «accesso negato» ma una connessione che cade, e va letto in TLS.

**Compito.** Per ogni riga scrivi **prima** cosa ti aspetti, poi lanciala.

```sh
sudo ip netns exec cli curl -sv https://web.lab/ --resolve web.lab:443:10.X.16.10 \
     --cacert dati/pki/radice.crt 2>&1 | tail -5                     # senza certificato: cosa succede?
sudo ip netns exec cli curl -s https://web.lab/ --resolve web.lab:443:10.X.16.10 \
     --cacert dati/pki/radice.crt --cert dati/pki/client.pem --key dati/pki/client.key | head -3   # e con?
sudo ip netns exec cli openssl s_client -connect 10.X.16.10:443 -servername web.lab \
     -CAfile dati/pki/radice.crt </dev/null 2>/dev/null | grep -A3 'Acceptable client certificate CA names'
openssl x509 -in dati/pki/client.crt -noout -ext extendedKeyUsage,subjectAltName
```

**Verifica.** A mano, con Claude.

**Dopo.** Senza certificato, in quale punto della stretta di mano cade la connessione, e chi la chiude? Cosa dice il server al client sulle CA che accetta, e perché? Con mTLS, il server sa chi sei: come lo userebbe un'applicazione per decidere cosa puoi fare?

---

## Problema 1 — `p1.sh`: solo i client con il certificato giusto

**Situazione.** Un servizio interno deve rispondere solo ai programmi dell'azienda, ognuno con il suo certificato firmato dall'intermedia di `dati/pki/`. Prepari il certificato del primo client, `client.lab`, e accendi il servizio con mTLS.

> [!info] Il contesto
> **Lo scenario.** Un servizio di pagamenti, l'API di un'altra azienda, il pannello di amministrazione di un sistema: dove una password non basta, il certificato del client è la seconda porta.
> - **Chi controlla cosa**: il server controlla il certificato del client con le CA che gli dai (il suo elenco di fiducia), proprio come il client controlla il server con le sue.
>
> **Perché conta.** Un server mTLS che si fida della CA sbagliata lascia entrare chiunque abbia un certificato di quella CA, magari pubblica e comprabile da tutti.

**Compito.** `p1.sh`:

- costruisce da zero la rete delle lezioni (`cli` e `srv`, con `eth0` e gli indirizzi della variante);
- crea in `pki/` la chiave `client.key` e il certificato `client.crt` di `client.lab`, firmato dall'intermedia di `dati/pki/`, per un client e non una CA; e `client.pem`, il certificato seguito dall'intermedia;
- accende in `srv`, sulla porta 443, un `openssl s_server` con il certificato e la chiave di `web.lab` di `dati/pki/`, che manda la sua catena, vuole un certificato del client, rifiuta chi non ne ha uno valido per la radice di `dati/pki/` e risponde con la sua pagina di stato.

Il correttore controlla il tuo certificato del client, poi prova `https://web.lab` da `cli`: con il tuo `client.pem` deve entrare; senza certificato, con un certificato di un'altra CA e con il certificato del server al posto di quello del client non deve entrare.

**Verifica.** `sudo ../../../verifica.sh 16 3 1`

<details><summary>Indizio 1</summary>

Il certificato del client si fa come quello di `web.lab` della lezione 1: cosa cambia nelle estensioni?

</details>

<details><summary>Indizio 2</summary>

In `man openssl-s_server`, quali opzioni dicono al server di chiedere il certificato del client, di quali CA fidarsi e di interrompere la stretta di mano se la verifica fallisce? E quale lo fa rispondere con una pagina?

</details>

<details><summary>Indizio 3</summary>

Il servizio funziona a mano ma non dallo script? Cosa succede a un programma lanciato in sottofondo quando lo script finisce (modulo 05)?

</details>

**Dopo.** Togli dal server l'opzione che interrompe la stretta di mano se la verifica fallisce: cosa succede a un client senza certificato? Come revocheresti il certificato di un client rubato? Perché i service mesh danno ai servizi certificati che durano poche ore?

---

## Problema 2 — Nessuno entra più

**Situazione.** Accendi la rete del guasto con il comando di `dati/variante.txt`: `srv` serve `https://web.lab` con mTLS, con i file di `/run/lab-tls/` (il certificato del server, la sua chiave, la catena e `fiducia.pem`, le CA di cui si fida per i client). I client usano `dati/pki/client.pem` e `dati/pki/client.key`. La documentazione dice: il server si fida della radice di `dati/pki/`; il certificato del client è valido, è per un client, e il client manda anche l'intermedia. Da stamattina nessun client entra. Sono cambiate **due** cose.

> [!info] Il contesto
> **Lo scenario.** Con mTLS un guasto si vede sempre allo stesso modo, la connessione che cade, ma la causa può stare da tutte e due le parti: nel server, che si fida delle CA sbagliate, o nel client, che manda un certificato che non va.
>
> **Perché conta.** Il server, di solito, dice al client poco o niente sul perché lo rifiuta: il motivo si legge nei messaggi del server, o controllando a mano il certificato del client con le CA del server.

**Compito.**

1. Trova le due cose cambiate e scrivile in `risposte.txt` con la chiave `cause:`, separate da uno spazio. Scegli fra:
   - `ca`: il server si fida di una CA diversa da quella documentata;
   - `catena`: il client non manda il certificato dell'intermedia;
   - `eku`: il certificato del client non è per un client;
   - `scaduto`: il certificato del client è scaduto.
2. Riparale sul posto. I file del client sono in `dati/pki/` (con la chiave dell'intermedia, per firmarne uno nuovo); quelli del server in `/run/lab-tls/`, e dopo ogni modifica il servizio si riavvia con `sudo bash dati/servizio.sh`.

Il correttore controlla le cause, poi prova `https://web.lab` da `cli` con `dati/pki/client.pem` e `client.key` (deve entrare) e senza certificato (non deve entrare).

**Verifica.** `sudo ../../../verifica.sh 16 3 2`

<details><summary>Indizio 1</summary>

Controlla il certificato del client come lo controllerebbe il server: con `openssl verify`, le CA di `fiducia.pem` e lo scopo giusto. Cerca in `man openssl-verify` come si dice lo scopo.

</details>

<details><summary>Indizio 2</summary>

Cosa contiene `client.pem`, quanti certificati e quali? E `fiducia.pem`, quale CA?

</details>

**Dopo.** Quale dei quattro guasti avrebbe colpito tutti i client, e quale solo quelli rinnovati da poco? Perché è meglio che il server si fidi dell'intermedia dei client, invece che della radice di tutta l'azienda?

---

## Diario

Domande numerate, risposte e correzioni di questa lezione.


---

← [Lezione 2](l2-laStrettaDiMano.md) · ↑ [Modulo 16](README.md) · → [Modulo 17](../17-vpn/README.md)
