---
tags:
  - lezione
  - reti
aliases:
  - Reti 16.2 — La stretta di mano
---
# Reti 16.2 — La stretta di mano

Prima di cifrare, client e server si mettono d'accordo: quale versione di TLS, quali algoritmi, quale chiave, e chi è il server. È la **stretta di mano** (*handshake*). Qui guardi cosa ne passa in chiaro sul filo, prevedi i messaggi di TLS 1.2 e di TLS 1.3 e ripari un servizio HTTPS che i client rifiutano.

```sh
cd ~/formazione_sou/studio/lab/reti
sudo ./prepara.sh 16 2 && cd palestra/m16/l2
cat dati/variante.txt
```

> [!info] Le ipotesi di tutta la lezione
> - Hai fatto la lezione 1: la rete e i certificati sono gli stessi, in `dati/pki/`.
> - **TLS** (*Transport Layer Security*, «sicurezza dello strato di trasporto»; si chiamava SSL): il protocollo che cifra e autentica una connessione TCP. Le versioni in uso sono la 1.2 (RFC 5246) e la 1.3 (RFC 8446).
> - Il servizio HTTPS di `srv` è un piccolo programma del kit, che usa il TLS di Python; nella lezione non dà biglietti di sessione, così ogni connessione fa la stretta di mano intera.
> - Per catturare c'è `tcpdump`; i messaggi di TLS li legge il correttore, oppure `tshark` (pacchetto `wireshark-cli`) se vuoi vederli tu. La pagina di `openssl s_client` spiega le opzioni per scegliere la versione.

## La mappa

| # | Problema | Tipo | Stato |
|---|---|---|---|
| 0 | Previsioni — cosa si vede sul filo | Previsioni | — |
| 1 | `previsione.txt` — i messaggi in chiaro di TLS 1.2 e 1.3 | Previsione del filo | — |
| 2 | Il servizio che i client rifiutano (due guasti) | Guasto | — |

---

## Problema 0 — Previsioni

**Situazione.** Accendi la rete delle Previsioni con il comando di `dati/variante.txt`. Ti colleghi a `https://web.lab` una volta con TLS 1.2 e una con TLS 1.3, catturando, e cerchi nelle catture le parole che riconosci. Al posto di `X` metti il numero della variante.

> [!info] Il contesto
> **Lo scenario.** «Con TLS nessuno vede niente» è vero solo in parte: chi osserva una rete vede a chi ti colleghi, quando e quanto. I firewall che filtrano i siti per nome, i sistemi che controllano il traffico aziendale e la censura di alcuni paesi lavorano proprio su ciò che resta in chiaro.
> - **ClientHello** e **ServerHello**: i primi due messaggi della stretta di mano, sempre in chiaro. Nel ClientHello il client elenca ciò che sa fare e scrive, nell'estensione **SNI** (*Server Name Indication*), il nome del sito che vuole: così un server con molti siti sa quale certificato mandare.
> - **Record**: l'unità con cui TLS manda i dati sul filo. Ogni record ha un tipo (*handshake*, *change_cipher_spec*, *alert*, *application_data*); dopo l'accordo sulle chiavi i record sono cifrati.
>
> **Perché conta.** In TLS 1.2 il certificato del server viaggia in chiaro, in TLS 1.3 no: chi diagnostica una connessione deve sapere cosa può leggere sul filo, e cosa no.

**Compito.** Per ogni riga scrivi **prima** cosa ti aspetti, poi lanciala.

```sh
for v in 1.2 1.3; do
  sudo ip netns exec srv timeout 5 tcpdump -i eth0 -w /tmp/tls$v.pcap tcp port 443 & sleep 1
  sudo ip netns exec cli curl -s https://web.lab/ --resolve web.lab:443:10.X.16.10 \
       --cacert dati/pki/radice.crt --tlsv$v --tls-max $v
  sleep 5
done
strings /tmp/tls1.2.pcap | grep -i lab        # quali parole riconosci in TLS 1.2?
strings /tmp/tls1.3.pcap | grep -i lab        # e in TLS 1.3?
sudo ip netns exec cli openssl s_client -connect 10.X.16.10:443 -servername web.lab -CAfile dati/pki/radice.crt -tls1_2 -brief </dev/null
sudo ip netns exec cli openssl s_client -connect 10.X.16.10:443 -servername web.lab -CAfile dati/pki/radice.crt -tls1_3 -brief </dev/null
```

`strings` stampa le sequenze di caratteri leggibili di un file qualsiasi.

**Verifica.** A mano, con Claude.

**Dopo.** Da dove viene, in TLS 1.3, l'unico `web.lab` che resta leggibile? E in TLS 1.2, cosa si legge in più, e in quale messaggio sta? Quale algoritmo di scambio delle chiavi e quale cifrario hanno scelto client e server, nelle due versioni? Cosa propone l'ECH (*Encrypted Client Hello*) per nascondere anche il nome?

---

## Problema 1 — I messaggi in chiaro di TLS 1.2 e 1.3

**Situazione.** Il kit accende il servizio di `srv` e fa due connessioni da `cli` a `https://web.lab`: la prima con TLS 1.2, la seconda con TLS 1.3. Cattura su `srv` e legge i record. Prima di guardare, scrivi quali messaggi passeranno in chiaro, e in che ordine.

> [!info] Il contesto
> **Lo scenario.** Le differenze fra TLS 1.2 e 1.3 si vedono in un minuto, con una cattura: meno messaggi in chiaro, un viaggio di andata e ritorno in meno prima dei dati. Saperle prevedere aiuta a capire una cattura vera, e un errore a metà stretta di mano.
> - **Messaggi della stretta di mano** in TLS 1.2 (RFC 5246, sezione 7.3): `client_hello`, `server_hello`, `certificate`, `server_key_exchange` (i parametri dello scambio delle chiavi), `server_hello_done`, `client_key_exchange`; poi ognuno manda `change_cipher_spec` («da qui in poi cifro») e un messaggio `finished`, già cifrato.
> - **TLS 1.3** (RFC 8446, sezione 2) cifra tutto quello che viene dopo il `server_hello`, certificato compreso. Per non confondere i vecchi apparati di rete, i due lati mandano lo stesso un `change_cipher_spec` finto (*middlebox compatibility mode*, appendice D.4).
>
> **Perché conta.** Un errore a metà della stretta di mano si capisce solo sapendo cosa doveva venire dopo l'ultimo messaggio arrivato.

**Compito.** In `previsione.txt` scrivi una riga per ogni messaggio in chiaro che passerà sul filo, prima per la connessione TLS 1.2 e poi per quella TLS 1.3, nell'ordine in cui passa:

```text
VERSIONE DA MESSAGGIO
```

- `VERSIONE` è `tls1.2` o `tls1.3`; `DA` è chi lo manda (`cli` o `srv`).
- `MESSAGGIO` è il nome di un messaggio della stretta di mano scritto come nel riquadro (per esempio `client_hello`), oppure `change_cipher_spec`.
- I record cifrati non si contano: il correttore li scarta.

**Verifica.** `sudo ../../../verifica.sh 16 2 1`

<details><summary>Indizio 1</summary>

Nelle Previsioni, in quale delle due catture si leggeva il nome dell'intermedia? Quale messaggio lo porta?

</details>

<details><summary>Indizio 2</summary>

In TLS 1.2 il server manda quattro messaggi di fila prima di aspettare il client. Quali? E il client, cosa manda prima di cifrare?

</details>

**Dopo.** Quanti viaggi di andata e ritorno servono, nelle due versioni, prima che il client possa mandare la sua richiesta HTTP? Cosa cambierebbe con i biglietti di sessione accesi? E con 0-RTT di TLS 1.3, che rischio si corre?

---

## Problema 2 — Il servizio che i client rifiutano

**Situazione.** Accendi la rete del guasto con il comando di `dati/variante.txt`: `srv` serve `https://web.lab` con la configurazione di `/run/lab-tls/servizio.conf` (il certificato con la catena, la chiave, la versione minima). La documentazione dice: certificato per `web.lab` firmato dall'intermedia di `dati/pki/`, con la catena intera, valido oggi, e TLS 1.2 e 1.3 accettati. I client si rifiutano di collegarsi. Sono cambiate **due** cose.

> [!info] Il contesto
> **Lo scenario.** È il lunedì mattina dopo un rinnovo dei certificati fatto di fretta: un certificato nuovo per il nome sbagliato, la catena dimenticata, un vecchio certificato rimesso al suo posto, una versione minima alzata «per sicurezza» che taglia fuori i client vecchi.
>
> **Perché conta.** Ogni errore dà un messaggio diverso nel client: chi li sa leggere ripara in cinque minuti.

**Compito.**

1. Trova le due cose cambiate e scrivile in `risposte.txt` con la chiave `cause:`, separate da uno spazio. Scegli fra:
   - `scaduto`: il certificato servito è scaduto;
   - `nome`: il certificato servito non vale per `web.lab`;
   - `catena`: il servizio non manda il certificato dell'intermedia;
   - `versione`: il servizio non accetta TLS 1.2.
2. Riparale sul posto. I file del servizio sono in `/run/lab-tls/` (c'è anche la chiave dell'intermedia, per firmare un certificato nuovo); dopo ogni modifica il servizio si riavvia con `sudo bash dati/servizio.sh`.

Il correttore controlla le cause, poi prova `https://web.lab` da `cli` con TLS 1.2 e con TLS 1.3, fidandosi solo della radice di `dati/pki/`, e controlla che il certificato servito non scada entro un giorno.

**Verifica.** `sudo ../../../verifica.sh 16 2 2`

<details><summary>Indizio 1</summary>

Cosa dice `curl -v`, e cosa dice `openssl s_client` con e senza `-tls1_2`? Ogni errore ha un nome preciso.

</details>

<details><summary>Indizio 2</summary>

`openssl s_client -showcerts` mostra ciò che il server manda davvero: quanti certificati, per quale nome, con quali date?

</details>

**Dopo.** Quale dei quattro guasti non avrebbe visto un browser recente, e chi invece sì? Come ti accorgeresti in anticipo che un certificato sta per scadere, su cento servizi? Perché un servizio che manda la catena sbagliata funziona lo stesso su alcuni computer?

---

## Diario

Domande numerate, risposte e correzioni di questa lezione.


---

← [Lezione 1](l1-laCatenaDiFiducia.md) · ↑ [Modulo 16](README.md) · → [Lezione 3](l3-mtls.md)
