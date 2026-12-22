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
| 1 | Il primo conflitto | 1 | Repository, Sessione | ✅ |
| Bonus | Due remote per lo stesso progetto (più BonusS e BonusA, facoltativi) | — (aggiunto) | Repository, Script | ✅ (BonusS e BonusA da fare) |
| 2 | Un file da cancellare dalla storia | 2 | Repository | ✅ |
| 3 | Vince l'altro ramo | 3 | Repository | ⏳ (passato; «Dopo» da fare) |
| 4 | `foo.yaml` | 4 | Repository, Sessione, Risposte a parole | — |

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

## Problema Bonus — Due remote per lo stesso progetto

**Situazione.** Il progetto `rubrica` vive su un server, e tu ne hai un clone in `pBonus`. L'azienda vuole un secondo server, per esempio GitLab accanto a GitHub o una copia di sicurezza in un'altra sede, con dentro **lo stesso identico repository**. Il secondo server deve diventare uno specchio del primo.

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

1. Prima di toccare qualcosa, prevedi e poi controlla: quanti rami ha il primo server (`remoti/origine.git`) e quanti rami **tuoi** ha il clone `pBonus`?
2. Crea il secondo server: un repository **nudo** in `palestra/l01/remoti/secondo.git`.
3. Nel clone `pBonus` aggiungi un secondo remote, chiamato `backup`, che punta al secondo server. `origin` deve restare com'è.
4. Fai in modo che `secondo.git` diventi lo specchio di `origine.git`: **tutti** i rami (anche quelli che nel tuo clone non hai), tutte le etichette, sugli stessi commit, e nessun altro riferimento.

**Verifica.** `../../verifica.sh 01 Bonus`. Se rovini qualcosa: `../../prepara.sh 01 Bonus` ricrea il clone e i due server.

> [!question]- Indizio 1
> Il tuo clone e il server non vedono gli stessi riferimenti. Fra i comandi di `git help -a` ce n'è uno che elenca i riferimenti di un repository remoto senza scaricare niente: confronta la sua uscita con quella di `git branch -a` nel clone.

> [!question]- Indizio 2
> Cerca la parola `--mirror` in `man git-push` e in `man git-clone`. Cosa manda un `push` con quell'opzione: i riferimenti del **server**, o quelli del repository da cui lo lanci?

> [!question]- Indizio 3
> Il correttore trova riferimenti estranei su `secondo.git`? Elenca tutti i riferimenti del clone `pBonus` (rami, rami remoti, etichette): quali sono finiti sul server, e perché non dovevano? Quale repository, sulla tua macchina, ha **esattamente** i riferimenti del primo server?

**Dopo.** Che differenza c'è fra `origin/devel` nel tuo clone e `devel` sul server? Cosa farebbe uno specchio se sul primo server qualcuno cancellasse un ramo? E se il secondo server ricevesse un commit che il primo non ha, alla prossima copia cosa succederebbe a quel commit?

### Facoltativo BonusS — Un push, due server

**Compito.** Configura il clone `pBonus` in modo che un solo `git push` verso `origin` scriva **su entrambi** i server, mentre `git fetch` da `origin` continua a leggere solo dal primo.

**Verifica.** `../../verifica.sh 01 BonusS`

> [!question]- Indizio
> In `man git-remote` guarda il comando `set-url` e le sue opzioni. In `man git-config` cerca `remote.<name>.pushurl`: cosa succede se ce n'è più d'uno?

### Facoltativo BonusA — Automatizzare lo specchio

**Compito.** Scrivi `palestra/l01/allinea.sh`, uno script che rende il repository DESTINAZIONE lo specchio del repository SORGENTE e che si può rilanciare ogni volta che vuoi:

```text
allinea.sh SORGENTE DESTINAZIONE
```

- SORGENTE e DESTINAZIONE sono indirizzi di repository (un percorso basta); DESTINAZIONE esiste già, anche vuoto;
- deve copiare anche le **riscritture** (un ramo riscritto sulla sorgente), le **cancellazioni** (un ramo sparito dalla sorgente sparisce dalla destinazione) e togliere dalla destinazione i rami che la sorgente non ha;
- codici di uscita: `0` riuscito, `1` errore di Git (per esempio sorgente inesistente), `2` argomenti sbagliati, con un messaggio su stderr.

**Verifica.** `../../verifica.sh 01 BonusA`: il correttore prova lo script su due server di prova usa e getta, non sui tuoi.

> [!question]- Indizio
> Dove tiene lo script la copia della sorgente fra un passaggio e l'altro? Può crearla ogni volta in una cartella temporanea (`man mktemp`) e cancellarla alla fine, anche se qualcosa va storto: come si fa nel lab di scripting?

### Altre prove sui remote (non controllate dal correttore)

Se ti avanza tempo, nel clone `pBonus`:

- scarica gli aggiornamenti da **tutti** i remote con un solo comando, poi confronta lo stesso ramo sui due server;
- fai in modo che il tuo `master` segua (*upstream*) `backup/master` invece di `origin/master`, e guarda come cambia `git status`;
- rinomina un remote, poi toglilo: cosa succede ai suoi rami remoti?
- cancella un ramo sul primo server, poi fai `fetch`: il ramo remoto resta nel clone? Come lo pulisci?
- ripeti lo specchio verso un repository vero, per esempio uno vuoto su GitHub: cosa cambia, oltre all'indirizzo?

---

## Problema 2 — Un file da cancellare dalla storia

**Situazione.** Nel repository `p2` qualcuno ha committato `credenziali.env`, con una password vera, tre commit fa. Il file è poi stato modificato su `master` e su `devel`, e c'è un'etichetta `v0.1` su un commit che lo contiene. Toglierlo dall'ultimo commit non basta: chiunque abbia il repository può tornare indietro e leggerlo.

> [!info] Il contesto
> **Lo scenario.** Una password, una chiave, un file enorme committato per sbaglio: va tolto da **tutta** la storia, non solo dall'ultima fotografia.
> - **Oggetti e identificativi**: Git salva ogni file, ogni cartella e ogni commit come un *oggetto* in `.git/objects`, con un nome calcolato dal contenuto (l'*hash*). Il nome di un commit dipende anche dal nome del genitore: cambiare un commit vecchio cambia il nome di **tutti** quelli che vengono dopo. Per questo «togliere un file dalla storia» vuol dire **riscriverla**: si creano commit nuovi.
> - **Riferimenti** (*ref*): i nomi che indicano un commit, cioè rami (`refs/heads/...`) ed etichette (*tag*, `refs/tags/...`). Un oggetto resta «vivo» finché qualcosa lo raggiunge.
> - **Raggiungibile**: un oggetto è raggiungibile se, partendo da un riferimento e andando di genitore in genitore, ci si arriva. Ciò che nessuno raggiunge più non si vede in `git log`, ma può restare su disco ancora a lungo.
>
> **Perché conta.** Un segreto rimasto in un oggetto irraggiungibile è ancora lì, e chi copia la cartella `.git` può recuperarlo. Su un repository condiviso, poi, riscrivere la storia obbliga tutti i colleghi a riallinearsi.

**Compito.** Nel repository `palestra/l01/p2`:

- `credenziali.env` non deve comparire in **nessun** commit raggiungibile da `master`, da `devel` e dall'etichetta `v0.1`;
- tutto il resto resta com'era: gli altri file, i messaggi dei commit, i due rami e l'etichetta;
- alla fine nessuna versione di `credenziali.env` deve essere ancora recuperabile dentro `.git`.

Prima di cominciare, guarda la storia di tutti i rami e annota quali commit contengono il file.

**Verifica.** `../../verifica.sh 01 2`. Se rovini il repository: `../../prepara.sh 01 2`.

> [!question]- Indizio 1
> Il compito chiede di cambiare molti commit in un colpo, su più rami. Fra i comandi di `git help -a`, quale ha un nome che parla di «filtrare» i rami? Leggi la sezione `WARNING` della sua pagina di manuale: cosa consiglia, e perché quel consiglio sulla VM non si può seguire?

> [!question]- Indizio 2
> Quel comando può lavorare sui file di ogni commit oppure solo sull'indice (la lista dei file pronti per il commit). Quale dei due filtri è più rapido, secondo la sezione `EXAMPLES`? E come gli dici di lavorare su **tutti** i riferimenti, non solo sul ramo corrente?

> [!question]- Indizio 3
> Dopo la riscrittura il correttore dice che il file è ancora raggiungibile, o ancora recuperabile? Elenca **tutti** i riferimenti del repository: ce n'è qualcuno che non hai creato tu? E oltre ai riferimenti, cosa ricorda Git di dove sono stati i tuoi rami? La sezione `CHECKLIST FOR SHRINKING A REPOSITORY` di `man git-filter-branch` elenca chi tiene in vita i vecchi oggetti.

**Dopo.** Perché tutti i commit dopo quello «sporco» hanno cambiato identificativo, anche quelli che non toccavano il file? Chi aveva già clonato il repository, cosa vede al prossimo `git pull`? Se il repository fosse già su GitHub, cosa serve per sostituire la storia remota, e perché la password andrebbe comunque cambiata?

---

## Problema 3 — Vince l'altro ramo

**Situazione.** Nel repository `p3`, `master` e `feature` hanno cambiato entrambi `config.ini`. In alcune righe solo uno dei due rami ha cambiato qualcosa; in altre li hanno cambiate entrambi. Il responsabile decide: si fa il merge di `feature` in `master` e, **dove c'è disaccordo, vince `feature`**. Il resto del lavoro di `master` deve restare.

> [!info] Il contesto
> **Lo scenario.** Un ramo che porta la versione «ufficiale» di una configurazione, che deve sovrascrivere le modifiche locali senza fermarsi a chiedere riga per riga.
> - **Strategia di merge**: l'algoritmo con cui Git riunisce i rami. Quello predefinito si chiama `ort`.
> - **Opzione di strategia**: un'istruzione passata alla strategia, che ne cambia il comportamento su un punto preciso (per esempio come trattare i conflitti), lasciando invariato tutto il resto.
> - **Ours / theirs** (ingl. «nostro / loro»): nel merge, «nostro» è il ramo su cui sei (quello di HEAD), «loro» è il ramo che stai riunendo.
>
> **Perché conta.** Ci sono più modi per «far vincere un ramo», e alcuni buttano via in silenzio tutto il lavoro dell'altro, non solo le righe contese.

**Compito.** Nel repository `palestra/l01/p3`, stando su `master`, fai il merge di `feature` con **un solo comando**, senza che Git si fermi per un conflitto e senza modificare file a mano. Risultato:

- l'ultimo commit di `master` è un merge, con genitori il vecchio `master` e `feature`;
- nelle righe di `config.ini` cambiate da entrambi i rami vince la versione di `feature`;
- le righe cambiate solo da `master`, e i file aggiunti da `feature`, restano.

**Verifica.** `../../verifica.sh 01 3`. Se rovini il repository: `../../prepara.sh 01 3`.

> [!question]- Indizio 1
> Prima di decidere, confronta i due rami con la loro base: quali righe di `config.ini` ha cambiato ciascuno? Un comando di Git ti dice qual è il commit base dei due rami; `git diff` confronta due commit qualsiasi.

> [!question]- Indizio 2
> In `man git-merge`, `OPTIONS`, ci sono due opzioni vicine: una sceglie la **strategia**, l'altra passa un'**opzione alla strategia**. Leggi poi `MERGE STRATEGIES`: sotto `ort` ci sono due voci con nomi quasi uguali a quelli di una strategia intera. Che differenza c'è?

**Dopo.** Cosa sarebbe successo con la strategia intera dal nome simile, invece che con l'opzione? E se avessi fatto il merge normale e poi, durante il conflitto, preso per intero il file di `feature`? Prova a prevederlo, poi verificalo con `../../prepara.sh 01 3`.

---

## Problema 4 — `foo.yaml`

**Situazione.** Nel repository `p4` i rami `master` e `devel` hanno lo stesso `foo.yaml`, ma indentato in modo diverso. Su `master`:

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

**Compito.** Nel repository `palestra/l01/p4`, registrando il terminale in `palestra/l01/sessione-p4.txt`:

1. da `master`, fai il merge di `devel` e mostra il conflitto;
2. annulla quel merge;
3. trova l'opzione da riga di comando che fa risolvere a Git **automaticamente** il conflitto, e chiudi il merge con quella;
4. in `palestra/l01/risposte-p4.md` rispondi con parole tue alla domanda dell'Academy: **è pratica raccomandabile evitare tali conflitti? In quali condizioni? Motiva la risposta.**

**Verifica.** `../../verifica.sh 01 4`; la risposta a parole la discutiamo insieme. Se rovini il repository: `../../prepara.sh 01 4`.

> [!question]- Indizio 1
> Il conflitto riguarda solo una certa categoria di caratteri. In `man git-merge`, `MERGE STRATEGIES`, fra le opzioni della strategia `ort` cerca quelle che parlano proprio di quei caratteri. Nota cosa succede quando solo uno dei due rami cambia anche il **contenuto** di una riga.

> [!question]- Indizio 2
> Per la domanda a parole: leggi i due `foo.yaml` come farebbe un programma che legge YAML. Sotto quale chiave sta `macintosh` su `master`, e sotto quale su `devel`? I due file dicono la stessa cosa?

**Dopo.** Quale versione di `foo.yaml` è finita nel commit di merge, e perché quella? Se l'opzione l'avessi lanciata stando su `devel`, cosa avresti ottenuto? Che differenza c'è fra l'opzione che hai usato e far vincere sempre il ramo corrente, come nel problema 3?

---

## Diario

Domande numerate, risposte e correzioni di questa lezione.

### Problema 1 — 21/12/2026

Sulla VM Rocky; identità di Git impostata con `--global` (nome, e-mail, `init.defaultBranch master`), comandi dati da Claude su richiesta. Sessione registrata con `script -faq sessione-p1.txt`, chiusa con `exit`. Repository `p1` con il file `testMerge1` e il ramo `test1`; `verifica.sh 01 1` passato al primo lancio fuori da `script`.

Errori e cosa me li ha fatti capire:

- `git branch test1` creato ma non raggiunto: la modifica fatta «su `test1`» era su `master`, non committata. Lo ha capito da solo; `git status`, `git branch` e `git log --oneline --graph --all` hanno mostrato un solo commit con tre etichette sopra e `M testMerge1` portato da `git switch`: una modifica non committata non è di nessun ramo e segue lo `switch`.
- Creato `test2` per avere il secondo lato del conflitto: il secondo lato è `master` stesso, perché il merge si fa da lì.
- Merge lanciato con il commit solo su `test1`: *fast-forward*, `master` spostato in avanti, nessun conflitto (previsto giusto: «Git unisce da solo»). Tornato indietro con `git reset --hard 9f182c7`; spiegati hash, `git reflog` e `ORIG_HEAD`.
- Secondo fast-forward: `git commit` su `master` senza aver cambiato il file («non c'è nulla di cui eseguire il commit»). Capito rileggendo il messaggio di Git.
- `../../verifica.sh` lanciato da `p1` dentro `script`: «File o directory non esistente». Non è colpa di `script` ma della directory corrente della shell figlia (`cd p1` vale solo per lei); dopo `exit` la madre era ancora in `l01`.

> **D1.** Da quale versione viene ciascuna metà dei marcatori, e perché c'è scritto `HEAD` e non `master`?
> **R.** «`HEAD` è il puntatore dove si trovava prima della biforcazione»; `=======` «dice dove sta `master`». ❌ Spiegato su richiesta: `HEAD` è la posizione attuale (`ref: refs/heads/master`, quindi `ce30054`), sopra `=======` la versione del ramo corrente, sotto quella del ramo unito; la base compare solo con `merge.conflictStyle=diff3`.

> **D2.** Durante il conflitto, come sapeva Git di essere a metà merge?
> **R.** «Stava nello status del file»: giusto a metà (l'indice tiene tre versioni del file in conflitto). Dopo l'indizio sui file `MERGE_` in `.git`: «contiene il secondo genitore» ◐. È `.git/MERGE_HEAD`, con l'hash del commit unito; il primo genitore è `HEAD`.

> **D3.** A metà conflitto, come torni a prima del merge, e cosa succede a `MERGE_HEAD`, indice e file?
> **R.** «`git reset`»: da solo lascia i marcatori nel file; con `--hard` funziona ma butta ogni modifica non committata. ◐ Il comando apposta è `git merge --abort`, suggerito da `git status` durante il conflitto.

> **D4.** Genitori del commit di merge e ordine?
> **R.** Prima `master`, poi `test1`. ✅ Il primo è `HEAD` al momento del merge, il secondo `MERGE_HEAD`.

### Problema Bonus — 21/12/2026

Sessione in `sessione-pBonus.txt` (il primo `script` senza trattino aveva scritto nel file `faq`). `verifica.sh 01 Bonus` bocciava «il remote backup punta a remoti/secondo.git» con un `backup` giusto ma relativo (`../remoti/secondo.git`): difetto del correttore, che risolveva il percorso dalla cartella di lancio invece che da `pBonus`. Corretto e collaudato (giusto passa; `backup` sbagliato e `backup` assente bocciati); poi 5/5.

Errori e cosa me li ha fatti capire:

- Previsione dei rami: non sapeva come vederli; con `git branch`, `git branch -a`, `git ls-remote`: 3 rami sul server, 1 suo nel clone.
- `git branch` lanciato in `remoti/` risponde `* main`: Git sale fino a `formazione_sou`. Stesso errore dopo, con `git push` lanciato da `clone/`.
- `git init --bare secondo` senza il suffisso `.git` chiesto dal compito: corretto prima di lanciare.
- `git remote add` composto copiando tutta la `SYNOPSIS` (`-t`, `--mirror=fetch`, nome sbagliato): spiegata la grammatica di `[ ]`, `< >`, `( | )`. Previsto che `--mirror=fetch` copiasse da `pBonus` verso il server: è il contrario (`man git-remote`, righe 56–59).
- Previsto che `git push --mirror` dal clone desse uno specchio («`devel` arriva come ramo», «non arriva niente in più»): con `git ls-remote` sui due server ha visto i `refs/remotes/origin/...` e `devel` non fra i rami. Sorgente giusta: `origine.git` o un `clone --mirror`.
- `git push --mirror backup` dal clone nudo: `backup` esiste solo in `pBonus`; poi due destinazioni (`backup` e percorso), lette come refspec.

> **D1.** Commit nuovo su `devel` del server, nessun `fetch`: dove stanno `devel` e `origin/devel`, e cosa li riallinea?
> **R.** Un commit di distanza ✅; «clone, pull o fetch, che cancellerebbe i nuovi dati». ◐ `fetch` sposta solo i promemoria, non cancella niente e non tocca i rami propri; spiegato su richiesta passo per passo.

> **D2.** Ramo cancellato sul primo server, specchio rifatto: cosa succede su `secondo.git`?
> **R.** «Rimane, il mirror non si aggiorna da solo»; con l'indizio sulle righe `[deleted]`: viene cancellato. ◐

> **D3.** Commit fatto solo su `secondo.git`, specchio rifatto: cosa succede?
> **R.** Prima «rimane» (domanda fraintesa, chiesto di non contarla); poi: si perde. ✅

### Problema 2 — 21/12/2026

Sessione in `sessione-p2.txt`. `verifica.sh 01 2` passato al primo lancio (11/11).

Errori e cosa me li ha fatti capire:

- `git log -- credenziali.env` senza `--all`: due commit, rami non chiari; con `--all --graph`: tre commit, su `master` e `devel`.
- Commit che **cambiano** il file contro commit che lo **contengono**: arrivato da solo a cinque, dopo la domanda su `ca2d374` e `d6b196f`.
- `filter-repo` non usabile «perché siamo su rami separati»: il motivo è che sulla VM non è installato (non fa parte di Git).
- Fra `--tree-filter` e `--index-filter` «credo il primo»: spiegata la differenza (file estratti su disco contro solo indice) e il perché di `--ignore-unmatch`.
- `HEAD` in fondo riscrive solo `master` ✅; composizione del comando in tre tentativi: segnaposto `filename` rimasto, `--tag-name-filter` senza il comando (`cat` spiegato su richiesta), poi giusto.
- Numeri di riga del manuale presi da Claude a 100 colonne: sul terminale a 75 non corrispondevano; da qui in poi la ricerca con `/`.
- `refs/original/` letti come «nuovi»: confrontando gli hash, sono i commit vecchi. I tre comandi della `CHECKLIST` dati su richiesta («dimmi tu»), con il perché dell'ordine; copiati dal manuale con gli a capo, avvisato prima di lanciarli.

> **D1.** Perché è cambiato anche l'hash di `ca2d374`, che non toccava il file?
> **R.** «L'hash si calcola da quello prima» ◐: giusto il genitore; precisato che `7cdb3f3` non cambia e che anche l'albero di `ca2d374` era diverso.

> **D2.** Cosa vede al `pull` un collega con un clone vecchio?
> **R.** «Storie completamente diverse, non coincide nulla» ◐: in comune resta `7cdb3f3`; rami divergenti, e un merge rimetterebbe la password nella storia.

> **D3.** Cosa serve per sostituire la storia su GitHub, e perché cambiare la password?
> **R.** Password: «non sappiamo chi l'ha scaricata» ✅; server: rifiuta perché non è un fast-forward ✅, l'opzione per forzare non trovata (data da Claude: `--force`, o `--mirror` dal repository pulito). ◐

### Problema 3 — 21/12/2026

Senza registrazione (non richiesta dall'Academy per questo esercizio). `verifica.sh 01 3` passato al primo lancio (7/7). Il confronto iniziale dei rami con la base è stato saltato. Domande del «Dopo» rimandate al 22/12.

Errori e cosa me li ha fatti capire:

- «Se uso `ort` stando su `feature` dà priorità a quello», `git merge -s`: `ort` è già la strategia predefinita e il merge va fatto da `master`; serve un'opzione della strategia, non un'altra strategia (`man git-merge`, `-s` e `-X`, `MERGE STRATEGIES`).
- «La strategia `theirs` per `ort`»: è un'opzione (`-X theirs`); spiegato che `-s ours` butta via tutto l'altro ramo e che una strategia `theirs` non esiste.
- `git merge --strategy-option=theirs` senza il ramo da unire; poi `--into-name feature`, che cambia solo il messaggio: con la `SYNOPSIS` (`[<commit>...]`) il comando giusto.
- Previsione prima del lancio giusta: nessuna fermata, merge con due genitori.


---

← [Il percorso](00-percorso.md) · ↑ [Il percorso](00-percorso.md)
