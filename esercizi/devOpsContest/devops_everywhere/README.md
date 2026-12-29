# repo-web

Una macchina Rocky Linux che mostra il mio repository `formazione_sou` in una pagina web.
Dal browser si vedono i commit, i file e le differenze.

## Come si usa

Dalla cartella del progetto:

```sh
vagrant up
```

Poi apri: http://localhost:8080/git/

Clicca sul progetto. Con `log` vedi i commit, con `tree` i file, con `commitdiff` le differenze.

Per controllare che funzioni:

Prova: curl -f http://localhost:8080/git/

Se stampa la pagina va tutto bene. Se dà errore, no.

## Come funziona

`provision.sh` fa tutto da solo:

1. installa gitweb e gli dice dove cercare i repository
2. scarica il repository da GitHub
3. sistema le etichette SELinux, così gitweb può leggerlo
4. avvia il server web
5. apre la porta 80 nel firewall

Il repository si scarica solo la prima volta. Per avere i commit nuovi è necessario ricreare la macchina.