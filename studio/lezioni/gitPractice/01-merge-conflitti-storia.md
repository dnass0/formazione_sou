---
tags:
  - lezione
  - git
aliases:
  - gitPractice 01 — Merge, conflitti e storia
---
# gitPractice 01 — Merge, conflitti e storia

I quattro esercizi Git dell'Academy, uno per problema, più un problema sui remote. Prima il conflitto fatto a mano, poi due server per lo stesso progetto, poi la storia riscritta, infine due modi di far decidere Git al posto tuo.

```sh
cd studio/lab/gitPractice && ./prepara.sh 01 && cd palestra/l01
```

## La mappa

| # | Problema | Esercizio dell'Academy | Tipo | Stato |
|---|---|---|---|---|
| 1 | Il primo conflitto | 1 | Repository, Sessione | — |
| 2 | Due remote per lo stesso progetto (più 2s e 2a, facoltativi) | — (aggiunto) | Repository, Script | — |
| 3 | Un file da cancellare dalla storia | 2 | Repository | — |
| 4 | Vince l'altro ramo | 3 | Repository | — |
| 5 | `foo.yaml` | 4 | Repository, Sessione, Risposte a parole | — |

---

## Problema 1 — Il primo conflitto

**Situazione.** Due persone lavorano sullo stesso file, ognuna sul proprio ramo, e cambiano la stessa riga in due modi diversi. Quando si riuniscono i rami, Git non sa chi ha ragione.

> [!info] Il contesto
> **Lo scenario.** Succede ogni giorno in un team: è il motivo per cui un DevOps deve saper leggere e chiudere un conflitto senza panico.
> - **Commit**: una fotografia di tutti i file, più il riferimento al commit precedente (il *genitore*). La storia è una catena di commit, ognuno legato al suo genitore.
> - **Branch** (ingl. «ramo»): non una copia dei file, ma un'etichetta mobile che indica un commit. A ogni nuovo commit sul ramo, l'etichetta avanza.
> - **Merge** (ingl. «fondere»): riunire in un ramo il lavoro di un altro. Git cerca l'ultimo commit che i due rami hanno in comune, la **base del merge**, e confronta ciascun ramo con la base: *tre* versioni, per questo si chiama merge *a tre vie*. Se ogni riga è cambiata al massimo in un ramo, Git unisce da solo e crea un **commit di merge**, che ha **due genitori**.
> - **Conflitto**: la stessa zona di un file cambiata in modo diverso in entrambi i rami. Git si ferma a metà, scrive nel file le due versioni fra dei **marcatori** e aspetta che decida tu.
>
> **Perché conta.** Un conflitto chiuso male (marcatori lasciati nel file, o il lavoro di un collega cancellato senza accorgersene) finisce in produzione con il commit successivo.

**Compito.**

1. In `palestra/l01/p1` crea tu, da zero, un repository con il ramo `master` e un secondo ramo a tua scelta. Fai in modo che i due rami cambino la stessa riga dello stesso file in modo diverso.
2. Da `master`, fai il merge dell'altro ramo: deve andare in conflitto.
3. Risolvi il conflitto e chiudi il merge con un commit. Alla fine `master` deve contenere un commit di merge e nessun file deve contenere marcatori.
4. **Prova della sessione:** l'Academy chiede di dare evidenza dell'intera sessione Git, dell'errore e della risoluzione. Registra il terminale, dalla creazione del repository al commit finale, nel file `palestra/l01/sessione-p1.txt`.

**Verifica.** `../../verifica.sh 01 1`

> [!question]- Indizio 1
> Il terminale lo registri già ogni giorno nel lab, in `~/lab.log`: con quale comando? Guarda in `man script` cosa succede se gli dai un altro nome di file.

> [!question]- Indizio 2
> Perché i rami divergano, dopo aver creato il secondo ramo serve un commit su **ciascuno** dei due. Se fai commit solo sul secondo ramo, cosa farà il merge? Leggi `FAST-FORWARD MERGE` in `man git-merge`.

> [!question]- Indizio 3
> Durante il conflitto, chiedi a Git a che punto è: c'è un comando che lo dice e suggerisce anche il passo successivo. Come si leggono i marcatori lo spiega `HOW CONFLICTS ARE PRESENTED` in `man git-merge`; come si chiude, `HOW TO RESOLVE CONFLICTS`.

**Dopo.** Cosa significano le tre righe di marcatori, e da quale versione viene ogni metà? Durante il conflitto, in quale stato si trovava il repository e come lo sapeva Git? Se a metà avessi cambiato idea, come saresti tornato a prima del merge? Il commit di merge che genitori ha, e in che ordine?

---

## Problema 2 — Due remote per lo stesso progetto

**Situazione.** Il progetto `rubrica` vive su un server, e tu ne hai un clone in `p2`. L'azienda vuole un secondo server, per esempio GitLab accanto a GitHub o una copia di sicurezza in un'altra sede, con dentro **lo stesso identico repository**. Il secondo server deve diventare uno specchio del primo.

> [!info] Il contesto
> **Lo scenario.** Due server per lo stesso codice: per non dipendere da un solo fornitore, per una copia di sicurezza, per migrare da una piattaforma all'altra senza perdere niente.
> - **Remote** (ingl. «remoto»): nel tuo repository, un **nome** associato a un **indirizzo** (URL) di un altro repository. `origin` è solo il nome che `git clone` dà al primo. Un repository può avere quanti remote vuoi.
> - **L'indirizzo può essere una cartella.** Per Git un altro repository sulla stessa macchina si raggiunge con il suo percorso, e i comandi sono gli stessi che con `ssh://` o `https://`. Qui i due «server» sono cartelle in `palestra/l01/remoti/`: così il correttore li può guardare, e non serve internet.
> - **Repository nudo** (*bare*): un repository senza cartella di lavoro, solo il contenuto di `.git`. È la forma dei repository sui server: nessuno ci lavora dentro, ci si fa solo `push` e `fetch`.
> - **Rami remoti** (*remote-tracking branches*, per esempio `origin/devel`): la copia, nel tuo clone, di dove stavano i rami del server all'ultimo `fetch`. Non sono rami tuoi: sono un promemoria.
> - **Mirror** (ingl. «specchio»): una copia **esatta** dei riferimenti di un repository, cioè gli stessi rami e le stesse etichette sugli stessi commit, niente di più e niente di meno. Se un ramo sparisce dall'originale, sparisce anche dallo specchio.
>
> **Perché conta.** «Ho fatto il push sul secondo server» non vuol dire «il secondo server è una copia del primo»: un `push` normale manda solo ciò che il tuo clone ha e che chiedi tu.

**Compito.**

1. Prima di toccare qualcosa, prevedi e poi controlla: quanti rami ha il primo server (`remoti/origine.git`) e quanti rami **tuoi** ha il clone `p2`?
2. Crea il secondo server: un repository **nudo** in `palestra/l01/remoti/secondo.git`.
3. Nel clone `p2` aggiungi un secondo remote, chiamato `backup`, che punta al secondo server. `origin` deve restare com'è.
4. Fai in modo che `secondo.git` diventi lo specchio di `origine.git`: **tutti** i rami (anche quelli che nel tuo clone non hai), tutte le etichette, sugli stessi commit, e nessun altro riferimento.

**Verifica.** `../../verifica.sh 01 2`. Se rovini qualcosa: `../../prepara.sh 01 2` ricrea il clone e i due server.

> [!question]- Indizio 1
> Il tuo clone e il server non vedono gli stessi riferimenti. Fra i comandi di `git help -a` ce n'è uno che elenca i riferimenti di un repository remoto senza scaricare niente: confronta la sua uscita con quella di `git branch -a` nel clone.

> [!question]- Indizio 2
> Cerca la parola `--mirror` in `man git-push` e in `man git-clone`. Cosa manda un `push` con quell'opzione: i riferimenti del **server**, o quelli del repository da cui lo lanci?

> [!question]- Indizio 3
> Il correttore trova riferimenti estranei su `secondo.git`? Elenca tutti i riferimenti del clone `p2` (rami, rami remoti, etichette): quali sono finiti sul server, e perché non dovevano? Quale repository, sulla tua macchina, ha **esattamente** i riferimenti del primo server?

**Dopo.** Che differenza c'è fra `origin/devel` nel tuo clone e `devel` sul server? Cosa farebbe uno specchio se sul primo server qualcuno cancellasse un ramo? E se il secondo server ricevesse un commit che il primo non ha, alla prossima copia cosa succederebbe a quel commit?

### Facoltativo 2s — Un push, due server

**Compito.** Configura il clone `p2` in modo che un solo `git push` verso `origin` scriva **su entrambi** i server, mentre `git fetch` da `origin` continua a leggere solo dal primo.

**Verifica.** `../../verifica.sh 01 2s`

> [!question]- Indizio
> In `man git-remote` guarda il comando `set-url` e le sue opzioni. In `man git-config` cerca `remote.<name>.pushurl`: cosa succede se ce n'è più d'uno?

### Facoltativo 2a — Automatizzare lo specchio

**Compito.** Scrivi `palestra/l01/allinea.sh`, uno script che rende il repository DESTINAZIONE lo specchio del repository SORGENTE e che si può rilanciare ogni volta che vuoi:

```text
allinea.sh SORGENTE DESTINAZIONE
```

- SORGENTE e DESTINAZIONE sono indirizzi di repository (un percorso basta); DESTINAZIONE esiste già, anche vuoto;
- deve copiare anche le **riscritture** (un ramo riscritto sulla sorgente), le **cancellazioni** (un ramo sparito dalla sorgente sparisce dalla destinazione) e togliere dalla destinazione i rami che la sorgente non ha;
- codici di uscita: `0` riuscito, `1` errore di Git (per esempio sorgente inesistente), `2` argomenti sbagliati, con un messaggio su stderr.

**Verifica.** `../../verifica.sh 01 2a`: il correttore prova lo script su due server di prova usa e getta, non sui tuoi.

> [!question]- Indizio
> Dove tiene lo script la copia della sorgente fra un passaggio e l'altro? Può crearla ogni volta in una cartella temporanea (`man mktemp`) e cancellarla alla fine, anche se qualcosa va storto: come si fa nel lab di scripting?

### Altre prove sui remote (non controllate dal correttore)

Se ti avanza tempo, nel clone `p2`:

- scarica gli aggiornamenti da **tutti** i remote con un solo comando, poi confronta lo stesso ramo sui due server;
- fai in modo che il tuo `master` segua (*upstream*) `backup/master` invece di `origin/master`, e guarda come cambia `git status`;
- rinomina un remote, poi toglilo: cosa succede ai suoi rami remoti?
- cancella un ramo sul primo server, poi fai `fetch`: il ramo remoto resta nel clone? Come lo pulisci?
- ripeti lo specchio verso un repository vero, per esempio uno vuoto su GitHub: cosa cambia, oltre all'indirizzo?

---

## Problema 3 — Un file da cancellare dalla storia

**Situazione.** Nel repository `p3` qualcuno ha committato `credenziali.env`, con una password vera, tre commit fa. Il file è poi stato modificato su `master` e su `devel`, e c'è un'etichetta `v0.1` su un commit che lo contiene. Toglierlo dall'ultimo commit non basta: chiunque abbia il repository può tornare indietro e leggerlo.

> [!info] Il contesto
> **Lo scenario.** Una password, una chiave, un file enorme committato per sbaglio: va tolto da **tutta** la storia, non solo dall'ultima fotografia.
> - **Oggetti e identificativi**: Git salva ogni file, ogni cartella e ogni commit come un *oggetto* in `.git/objects`, con un nome calcolato dal contenuto (l'*hash*). Il nome di un commit dipende anche dal nome del genitore: cambiare un commit vecchio cambia il nome di **tutti** quelli che vengono dopo. Per questo «togliere un file dalla storia» vuol dire **riscriverla**: si creano commit nuovi.
> - **Riferimenti** (*ref*): i nomi che indicano un commit, cioè rami (`refs/heads/...`) ed etichette (*tag*, `refs/tags/...`). Un oggetto resta «vivo» finché qualcosa lo raggiunge.
> - **Raggiungibile**: un oggetto è raggiungibile se, partendo da un riferimento e andando di genitore in genitore, ci si arriva. Ciò che nessuno raggiunge più non si vede in `git log`, ma può restare su disco ancora a lungo.
>
> **Perché conta.** Un segreto rimasto in un oggetto irraggiungibile è ancora lì, e chi copia la cartella `.git` può recuperarlo. Su un repository condiviso, poi, riscrivere la storia obbliga tutti i colleghi a riallinearsi.

**Compito.** Nel repository `palestra/l01/p3`:

- `credenziali.env` non deve comparire in **nessun** commit raggiungibile da `master`, da `devel` e dall'etichetta `v0.1`;
- tutto il resto resta com'era: gli altri file, i messaggi dei commit, i due rami e l'etichetta;
- alla fine nessuna versione di `credenziali.env` deve essere ancora recuperabile dentro `.git`.

Prima di cominciare, guarda la storia di tutti i rami e annota quali commit contengono il file.

**Verifica.** `../../verifica.sh 01 3`. Se rovini il repository: `../../prepara.sh 01 3`.

> [!question]- Indizio 1
> Il compito chiede di cambiare molti commit in un colpo, su più rami. Fra i comandi di `git help -a`, quale ha un nome che parla di «filtrare» i rami? Leggi la sezione `WARNING` della sua pagina di manuale: cosa consiglia, e perché quel consiglio sulla VM non si può seguire?

> [!question]- Indizio 2
> Quel comando può lavorare sui file di ogni commit oppure solo sull'indice (la lista dei file pronti per il commit). Quale dei due filtri è più rapido, secondo la sezione `EXAMPLES`? E come gli dici di lavorare su **tutti** i riferimenti, non solo sul ramo corrente?

> [!question]- Indizio 3
> Dopo la riscrittura il correttore dice che il file è ancora raggiungibile, o ancora recuperabile? Elenca **tutti** i riferimenti del repository: ce n'è qualcuno che non hai creato tu? E oltre ai riferimenti, cosa ricorda Git di dove sono stati i tuoi rami? La sezione `CHECKLIST FOR SHRINKING A REPOSITORY` di `man git-filter-branch` elenca chi tiene in vita i vecchi oggetti.

**Dopo.** Perché tutti i commit dopo quello «sporco» hanno cambiato identificativo, anche quelli che non toccavano il file? Chi aveva già clonato il repository, cosa vede al prossimo `git pull`? Se il repository fosse già su GitHub, cosa serve per sostituire la storia remota, e perché la password andrebbe comunque cambiata?

---

## Problema 4 — Vince l'altro ramo

**Situazione.** Nel repository `p4`, `master` e `feature` hanno cambiato entrambi `config.ini`. In alcune righe solo uno dei due rami ha cambiato qualcosa; in altre li hanno cambiate entrambi. Il responsabile decide: si fa il merge di `feature` in `master` e, **dove c'è disaccordo, vince `feature`**. Il resto del lavoro di `master` deve restare.

> [!info] Il contesto
> **Lo scenario.** Un ramo che porta la versione «ufficiale» di una configurazione, che deve sovrascrivere le modifiche locali senza fermarsi a chiedere riga per riga.
> - **Strategia di merge**: l'algoritmo con cui Git riunisce i rami. Quello predefinito si chiama `ort`.
> - **Opzione di strategia**: un'istruzione passata alla strategia, che ne cambia il comportamento su un punto preciso (per esempio come trattare i conflitti), lasciando invariato tutto il resto.
> - **Ours / theirs** (ingl. «nostro / loro»): nel merge, «nostro» è il ramo su cui sei (quello di HEAD), «loro» è il ramo che stai riunendo.
>
> **Perché conta.** Ci sono più modi per «far vincere un ramo», e alcuni buttano via in silenzio tutto il lavoro dell'altro, non solo le righe contese.

**Compito.** Nel repository `palestra/l01/p4`, stando su `master`, fai il merge di `feature` con **un solo comando**, senza che Git si fermi per un conflitto e senza modificare file a mano. Risultato:

- l'ultimo commit di `master` è un merge, con genitori il vecchio `master` e `feature`;
- nelle righe di `config.ini` cambiate da entrambi i rami vince la versione di `feature`;
- le righe cambiate solo da `master`, e i file aggiunti da `feature`, restano.

**Verifica.** `../../verifica.sh 01 4`. Se rovini il repository: `../../prepara.sh 01 4`.

> [!question]- Indizio 1
> Prima di decidere, confronta i due rami con la loro base: quali righe di `config.ini` ha cambiato ciascuno? Un comando di Git ti dice qual è il commit base dei due rami; `git diff` confronta due commit qualsiasi.

> [!question]- Indizio 2
> In `man git-merge`, `OPTIONS`, ci sono due opzioni vicine: una sceglie la **strategia**, l'altra passa un'**opzione alla strategia**. Leggi poi `MERGE STRATEGIES`: sotto `ort` ci sono due voci con nomi quasi uguali a quelli di una strategia intera. Che differenza c'è?

**Dopo.** Cosa sarebbe successo con la strategia intera dal nome simile, invece che con l'opzione? E se avessi fatto il merge normale e poi, durante il conflitto, preso per intero il file di `feature`? Prova a prevederlo, poi verificalo con `../../prepara.sh 01 4`.

---

## Problema 5 — `foo.yaml`

**Situazione.** Nel repository `p5` i rami `master` e `devel` hanno lo stesso `foo.yaml`, ma indentato in modo diverso. Su `master`:

```yaml
fruit:
  apple:
    macintosh:
  pear:
```

Su `devel`:

```yaml
fruit:
    apple:
  macintosh:
  pear:
```

> [!info] Il contesto
> **Lo scenario.** Due editor configurati in modo diverso, o un formattatore automatico lanciato da un solo collega: i file cambiano solo negli spazi, e i merge vanno in conflitto su righe che «sembrano» uguali.
> - **Spazi bianchi** (*whitespace*): spazi, tabulazioni, fine riga. Per Git una riga con uno spazio in più è una riga diversa.
> - **YAML** (*YAML Ain't Markup Language*): un formato per file di configurazione (Ansible, Kubernetes, GitHub Actions). Non usa parentesi: la **struttura la decide l'indentazione**. Una chiave più rientrata della precedente le appartiene; una allo stesso rientro è sua sorella.
>
> **Perché conta.** In molti linguaggi gli spazi sono solo estetica; in YAML no. Ignorare gli spazi in un merge può cambiare il significato del file senza che nessuno se ne accorga.

**Compito.** Nel repository `palestra/l01/p5`, registrando il terminale in `palestra/l01/sessione-p5.txt`:

1. da `master`, fai il merge di `devel` e mostra il conflitto;
2. annulla quel merge;
3. trova l'opzione da riga di comando che fa risolvere a Git **automaticamente** il conflitto, e chiudi il merge con quella;
4. in `palestra/l01/risposte-p5.md` rispondi con parole tue alla domanda dell'Academy: **è pratica raccomandabile evitare tali conflitti? In quali condizioni? Motiva la risposta.**

**Verifica.** `../../verifica.sh 01 5`; la risposta a parole la discutiamo insieme. Se rovini il repository: `../../prepara.sh 01 5`.

> [!question]- Indizio 1
> Il conflitto riguarda solo una certa categoria di caratteri. In `man git-merge`, `MERGE STRATEGIES`, fra le opzioni della strategia `ort` cerca quelle che parlano proprio di quei caratteri. Nota cosa succede quando solo uno dei due rami cambia anche il **contenuto** di una riga.

> [!question]- Indizio 2
> Per la domanda a parole: leggi i due `foo.yaml` come farebbe un programma che legge YAML. Sotto quale chiave sta `macintosh` su `master`, e sotto quale su `devel`? I due file dicono la stessa cosa?

**Dopo.** Quale versione di `foo.yaml` è finita nel commit di merge, e perché quella? Se l'opzione l'avessi lanciata stando su `devel`, cosa avresti ottenuto? Che differenza c'è fra l'opzione che hai usato e far vincere sempre il ramo corrente, come nel problema 4?

---

## Diario

Domande numerate, risposte e correzioni di questa lezione.


---

← [Il percorso](00-percorso.md) · ↑ [Il percorso](00-percorso.md)
