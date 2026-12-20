---
tags:
  - lezione
  - reti
aliases:
  - Reti 16.1 — La catena di fiducia
---
# Reti 16.1 — La catena di fiducia

Il lucchetto del browser dice due cose: la connessione è cifrata, e dall'altra parte c'è davvero il sito che hai chiesto. La seconda la garantisce un **certificato**, firmato da qualcuno di cui il tuo computer si fida. Qui leggi un certificato campo per campo, costruisci una piccola autorità di certificazione con la sua catena e impari a leggere al volo un certificato che non conosci.

```sh
cd ~/formazione_sou/studio/lab/reti
sudo ./prepara.sh 16 1 && cd palestra/m16/l1
cat dati/variante.txt
```

> [!info] Le ipotesi di tutta la lezione
> - Hai fatto il modulo 05 (TCP) e la lezione 3 del modulo 15, dove hai incontrato le firme e la catena di fiducia del DNS: qui l'idea è la stessa.
> - **La rete**: `cli` (`10.X.16.20`) e `srv` (`10.X.16.10`) su un cavo. Il nome `web.lab` è `srv`: senza un DNS, a `curl` lo dici con `--resolve web.lab:443:10.X.16.10` («per questo nome e questa porta usa questo indirizzo»).
> - **Lo strumento** è `openssl`, con i suoi sottocomandi: `req` (richieste e certificati), `x509` (leggere e firmare certificati), `verify` (controllare una catena), `pkey` (chiavi), `s_client` (un client TLS di prova). Le pagine sono `openssl-req(1)`, `openssl-x509(1)`, `openssl-verify(1)`, `openssl-s_client(1)` e `x509v3_config(5)`, per le estensioni.
> - In `dati/pki/` il kit ha messo una piccola autorità di certificazione già pronta, con tutte le chiavi: è un laboratorio, e le chiavi delle CA non sono mai così a portata di mano.

## La mappa

| # | Problema | Tipo | Stato |
|---|---|---|---|
| 0 | Previsioni — un certificato e chi lo firma | Previsioni | — |
| 1 | `p1.sh` — un'autorità di certificazione tua | Costruisci | — |
| 2 | `risposte.txt` — un certificato da leggere | Risposte | — |

---

## Problema 0 — Previsioni

**Situazione.** Accendi la rete delle Previsioni con il comando di `dati/variante.txt`: `srv` serve `https://web.lab` con i certificati di `dati/pki/`. Leggi il certificato, controllalo e collegati. Al posto di `X` metti il numero della variante.

> [!info] Il contesto
> **Lo scenario.** «Il certificato non è valido» è un messaggio che ogni sistemista vede ogni settimana: il certificato è scaduto, il nome non torna, manca un pezzo della catena, o il client non si fida di chi l'ha firmato. Ogni caso si legge nel certificato.
> - **Certificato X.509** (dal nome dello standard dell'ITU che ne definisce il formato): un documento che lega una chiave pubblica a un nome, firmato da chi lo garantisce. Contiene il **soggetto** (*subject*, di chi è), l'**emittente** (*issuer*, chi l'ha firmato), il periodo di validità, la chiave pubblica e delle **estensioni**.
> - **CA** (*Certificate Authority*, «autorità di certificazione»): chi firma i certificati. La **radice** (*root*) firma sé stessa e sta nell'elenco delle CA di cui un sistema si fida; di solito non firma i certificati dei siti, ma quelli delle **intermedie**, che a loro volta firmano i siti.
> - **Catena** (*chain*): il certificato del sito, quello dell'intermedia che l'ha firmato, e così via fino a una radice fidata. Il server deve mandare la catena, radice esclusa; il client ha già la radice.
> - **Le estensioni che contano**: *basicConstraints* (è una CA o no, e fino a quanti livelli sotto di lei), *keyUsage* ed *extendedKeyUsage* (a cosa serve la chiave: firmare certificati, fare da server, fare da client), *subjectAltName* (SAN, i nomi per cui il certificato vale: i client moderni guardano solo questi, non il nome comune del soggetto).
>
> **Perché conta.** Un client si fida di un certificato solo se riesce a costruire la catena fino a una radice che conosce, e ogni anello è valido: date, firme, estensioni e nome.

**Compito.** Per ogni riga scrivi **prima** cosa ti aspetti, poi lanciala.

```sh
openssl x509 -in dati/pki/web.crt -noout -text | less          # soggetto, emittente, date, estensioni?
openssl verify -CAfile dati/pki/radice.crt dati/pki/web.crt     # valido?
openssl verify -CAfile dati/pki/radice.crt -untrusted dati/pki/intermedia.crt dati/pki/web.crt   # e adesso?
sudo ip netns exec cli curl https://web.lab/ --resolve web.lab:443:10.X.16.10          # cosa dice curl?
sudo ip netns exec cli curl https://web.lab/ --resolve web.lab:443:10.X.16.10 --cacert dati/pki/radice.crt
sudo ip netns exec cli curl https://10.X.16.10/ --cacert dati/pki/radice.crt            # e con l'indirizzo al posto del nome?
sudo ip netns exec cli openssl s_client -connect 10.X.16.10:443 -servername web.lab -showcerts </dev/null | grep -E '^ *[0-9] s:|i:'
```

L'ultima riga mostra, per ogni certificato che il server manda, il soggetto (`s:`) e l'emittente (`i:`).

**Verifica.** A mano, con Claude.

**Dopo.** Perché il primo `verify` fallisce e il secondo no, se la radice è la stessa? Di quali radici si fida `curl` senza `--cacert`, e dove le trova su Rocky? Perché il certificato non vale per l'indirizzo IP? Quanti certificati manda il server, e perché non manda la radice?

---

## Problema 1 — `p1.sh`: un'autorità di certificazione tua

**Situazione.** L'azienda vuole i suoi certificati per i servizi interni, senza comprarli: serve una sua autorità di certificazione, con una radice tenuta al sicuro e un'intermedia per il lavoro di tutti i giorni. Il primo certificato è per `web.lab`.

> [!info] Il contesto
> **Lo scenario.** Le PKI aziendali (Active Directory Certificate Services, HashiCorp Vault, cert-manager in Kubernetes) fanno tutte questo: una radice spenta in un cassetto, un'intermedia che lavora, certificati brevi per i servizi.
> - **PKI** (*Public Key Infrastructure*, «infrastruttura a chiave pubblica»): l'insieme di CA, regole e certificati con cui un'organizzazione distribuisce la fiducia.
> - **Richiesta di firma** (CSR, *Certificate Signing Request*): la chiave pubblica e il nome, firmati con la chiave privata di chi chiede; la CA la trasforma in certificato aggiungendo la sua firma e le estensioni.
> - **Durata**: dal 2020 i browser non accettano certificati di siti che durino più di 398 giorni; le CA pubbliche oggi ne danno anche meno.
>
> **Perché conta.** Un'intermedia rubata si revoca e si sostituisce; una radice rubata obbliga a rifare la fiducia su ogni macchina. Per questo la radice firma solo le intermedie, e un'intermedia non deve poter creare altre CA.

**Compito.** `p1.sh` crea nella cartella `pki/` della palestra:

- `radice.crt` e `radice.key`: una CA radice, firmata da sé stessa, che può firmare certificati;
- `intermedia.crt` e `intermedia.key`: una CA firmata dalla radice, che può firmare certificati ma non altre CA;
- `web.crt` e `web.key`: il certificato di `web.lab`, firmato dall'intermedia, valido per il nome `web.lab`, per un server, non una CA, con una durata di al massimo 398 giorni;
- `catena.pem`: `web.crt` seguito da `intermedia.crt`.

`p1.sh` non costruisce la rete. Il correttore controlla ogni certificato e la catena con `openssl`. Poi accende il servizio HTTPS del kit su `srv` con i tuoi `catena.pem` e `web.key`, e prova `https://web.lab` da `cli` fidandosi solo della tua radice.

**Verifica.** `sudo ../../../verifica.sh 16 1 1`

<details><summary>Indizio 1</summary>

Comincia dalla radice: un solo comando di `openssl req` può creare la chiave e il certificato firmato da sé stesso. Come gli dici che è una CA? Cerca come aggiungere un'estensione nella riga di comando, in `man openssl-req`.

</details>

<details><summary>Indizio 2</summary>

Per l'intermedia e per `web.lab` servono due passi: la richiesta con `openssl req`, poi la firma con `openssl x509`. Dove si scrivono le estensioni che la CA aggiunge alla firma? Cerca in `man openssl-x509` l'opzione per un file di estensioni, e in `man x509v3_config` il loro formato.

</details>

**Dopo.** Cosa vedi in `openssl x509 -text` del tuo `web.crt` che non avevi scritto tu? Perché è meglio una chiave nuova per ogni certificato, invece di firmarne uno nuovo con la stessa chiave? Cosa faresti se `intermedia.key` venisse rubata?

---

## Problema 2 — `risposte.txt`: un certificato da leggere

**Situazione.** Un collega ti manda `dati/misterioso.crt` e ti chiede «di chi è, e fino a quando vale?». Lo leggi con `openssl`.

> [!info] Il contesto
> **Lo scenario.** Leggere un certificato a colpo d'occhio serve ogni volta che un servizio smette di funzionare per un certificato, e ogni volta che arriva un certificato nuovo da installare: prima di metterlo in produzione si controlla che sia quello giusto.
>
> **Perché conta.** Un certificato installato per il nome sbagliato, o che scade la settimana dopo, è un guasto programmato.

**Compito.** Aggiungi a `risposte.txt`:

| Chiave | Domanda |
|---|---|
| `soggetto` | Il nome comune (CN) del soggetto |
| `emittente` | Il nome comune (CN) dell'emittente |
| `nomi` | I nomi del *subjectAltName*, nell'ordine del certificato, separati da una virgola |
| `scadenza` | Il giorno in cui scade, in tempo universale, nella forma `AAAA-MM-GG` |
| `chiave` | Il tipo e la dimensione della chiave pubblica, nella forma `rsa-2048` o `ec-256` |
| `e_una_ca` | `si` se il certificato può firmare altri certificati, `no` se no |

**Verifica.** `sudo ../../../verifica.sh 16 1 2`

<details><summary>Indizio 1</summary>

`openssl x509 -text` mostra tutto. In `man openssl-x509`, quali opzioni mostrano solo un campo alla volta?

</details>

**Dopo.** Chi ha firmato questo certificato? Saresti in grado di verificarlo, con quello che hai? Cosa diresti al collega, se è una CA?

---

## Diario

Domande numerate, risposte e correzioni di questa lezione.


---

↑ [Modulo 16](README.md) · → [Lezione 2](l2-laStrettaDiMano.md)
