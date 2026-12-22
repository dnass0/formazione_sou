---
tags:
  - lezione
  - reti
aliases:
  - Reti 21.3 — AWS vero
---
# Reti 21.3 — AWS vero

L'ultima lezione del modulo esce dalla VM: lo stesso VPC delle lezioni 1 e 2, su AWS vero, descritto con **Terraform** e controllato con la CLI di AWS. Prima di creare qualunque cosa imposti un allarme di spesa; alla fine distruggi tutto e controlli che non resti niente.

```sh
cd ~/formazione_sou/studio/lab/reti
sudo ./prepara.sh 21 3 && cd palestra/m21/l3
cat dati/variante.txt
```

> [!warning] Prima di tutto: i soldi
> AWS si paga a consumo. Le risorse di questa lezione (VPC, sottoreti, internet gateway, tabelle di instradamento, security group) **non costano niente**; costano invece le istanze, gli indirizzi IPv4 pubblici e soprattutto il NAT gateway, che qui **non si creano**. Il problema 1 ti fa impostare un budget con un avviso per email prima di ogni altra cosa, e il problema 3 controlla che non sia rimasto niente. Se qualcosa va storto, `terraform destroy` e poi la console di AWS, sezione *Billing*.

> [!info] Le ipotesi di tutta la lezione
> - Hai fatto le lezioni 1 e 2, e sai usare Git: le credenziali non vanno mai in un repository.
> - **Il conto AWS**: un conto tuo, con il piano gratuito (le condizioni sono nel [README del modulo](README.md)). Sull'utente principale (*root*) hai acceso l'autenticazione a più fattori (MFA) e non lo usi per lavorare: lavori con un utente IAM (*Identity and Access Management*) tuo, con i permessi su VPC (EC2) e Budgets.
> - **Gli strumenti**: `vagrant provision reti --provision-with cloud` installa nella VM Terraform (pagina `terraform -help`, documentazione su developer.hashicorp.com) e la CLI di AWS versione 2 (`aws help`, documentazione su docs.aws.amazon.com/cli). La CLI si configura con `aws configure`; le chiavi finiscono in `~/.aws/`, fuori dal repository. Il correttore lancia la CLI e Terraform come l'utente che chiama `sudo`, quindi con le tue credenziali.
> - **Terraform**: descrivi le risorse in file `.tf` (il linguaggio si chiama HCL, *HashiCorp Configuration Language*); `terraform init` scarica il *provider* di AWS, `plan` dice cosa cambierebbe, `apply` lo fa, `destroy` toglie tutto. Lo **stato** (`terraform.tfstate`) ricorda quali risorse ha creato: resta nella palestra, ma git lo ignora.
> - La regione è `eu-central-1` (Francoforte). Ogni risorsa ha l'etichetta (*tag*) `lab = reti21`: è da lì che il correttore la riconosce.

## La mappa

| # | Problema | Tipo | Stato |
|---|---|---|---|
| 0 | Previsioni — la CLI e il piano | Previsioni | — |
| 1 | Il budget, prima di tutto | Sistema | — |
| 2 | `terraform/` — il VPC su AWS | Costruisci | — |
| 3 | Non resta niente | Sistema | — |

---

## Problema 0 — Previsioni

**Situazione.** Gli strumenti sono installati e la CLI è configurata con l'utente IAM. Prima di creare qualcosa, guardi cosa c'è già nel conto e cosa farebbe Terraform.

> [!info] Il contesto
> **Lo scenario.** In un'azienda nessuno crea risorse nel cloud a mano: le descrive in un repository (*Infrastructure as Code*, come i `pN.sh` dei moduli 01-07) e le applica dopo aver letto il piano.
> - **VPC predefinito**: ogni regione di un conto nuovo ha già un VPC, `172.31.0.0/16`, con una sottorete pubblica per zona. Non è il tuo: il tuo si chiama come vuoi tu e ha le etichette del lab.
> - **ARN** (*Amazon Resource Name*): il nome completo di una risorsa o di un utente, con il conto dentro.
>
> **Perché conta.** Leggere il piano prima di applicare è la regola che evita di cancellare la cosa sbagliata.

**Compito.** Per ogni riga scrivi **prima** cosa ti aspetti, poi lanciala.

```sh
aws sts get-caller-identity                                           # chi sei, per AWS? in quale conto?
aws ec2 describe-vpcs --region eu-central-1 --query 'Vpcs[].[VpcId,CidrBlock,IsDefault]' --output table   # quali VPC ci sono già?
aws ec2 describe-availability-zones --region eu-central-1 --query 'AvailabilityZones[].ZoneName'           # quante zone?
aws budgets describe-budgets --account-id $(aws sts get-caller-identity --query Account --output text)    # c'è già un budget?
```

Poi, nella cartella `terraform/`, un file `main.tf` con il solo provider di AWS per `eu-central-1` e un VPC `10.X.0.0/16`, e:

```sh
terraform -chdir=terraform init                # cosa scarica, e dove lo mette?
terraform -chdir=terraform plan                # cosa creerebbe? cosa vuol dire «known after apply»?
```

**Verifica.** A mano, con Claude.

**Dopo.** Perché il piano non conosce ancora l'identificativo del VPC? Cosa succederebbe se due persone lanciassero `apply` sullo stesso progetto con due stati diversi?

---

## Problema 1 — Il budget, prima di tutto

**Situazione.** Prima di creare una risorsa, imposti un allarme: se la spesa del mese si avvicina a qualche dollaro, ricevi un'email.

> [!info] Il contesto
> **Lo scenario.** Le bollette inattese del cloud nascono quasi sempre da una risorsa dimenticata accesa. Un budget non blocca niente, ma avvisa: è il minimo per chiunque abbia un conto.
> - **AWS Budgets**: un tetto di spesa (mensile, qui) con delle **notifiche** a una soglia (per esempio l'80%), a uno o più indirizzi email (*subscriber*).
>
> **Perché conta.** Chi lavora nel cloud risponde anche dei costi: un budget è parte della configurazione, come un firewall.

**Compito.** Nel conto c'è un budget **mensile** di **al massimo 5 USD**, con almeno una notifica a un tuo indirizzo email. Puoi crearlo dalla console, con la CLI o con Terraform: conta il risultato.

Il correttore chiede ad AWS, con la CLI, i budget del conto e le loro notifiche.

**Verifica.** `sudo ../../../verifica.sh 21 3 1`

<details><summary>Indizio 1</summary>

Nella documentazione di AWS Budgets, la guida *Creating a cost budget* mostra i passi nella console; `aws budgets create-budget help` mostra i parametri della CLI, compresi quelli delle notifiche.

</details>

**Dopo.** Un budget avvisa: cosa servirebbe per *fermare* le risorse quando si supera la soglia (cerca *Budget actions*)?

---

## Problema 2 — Il VPC su AWS

**Situazione.** Il VPC della lezione 1, senza le parti che costano: niente istanze, niente Elastic IP, niente NAT gateway. Restano le sottoreti, l'internet gateway, le tabelle di instradamento e i security group della lezione 2.

> [!info] Il contesto
> **Lo scenario.** È la base di ogni progetto su AWS, scritta una volta e riusata: le istanze e i database arriveranno dopo, dentro questo VPC.
> - **Risorse di Terraform per AWS**: ogni oggetto di AWS ha la sua risorsa (il VPC si chiama `aws_vpc`, e le altre seguono la stessa regola), descritta nella documentazione del provider (*AWS Provider* sul *Terraform Registry*). Una risorsa si riferisce a un'altra con il suo nome, per esempio l'identificativo del VPC dentro una sottorete. Per le rotte e le regole dei security group ci sono due modi, dentro la risorsa o in risorse a parte: il correttore li accetta tutti e due.
>
> **Perché conta.** Una tabella di instradamento non associata, un security group aperto sulla 22: in Terraform si vedono nel codice, prima ancora di esistere.

**Compito.** Nella cartella `terraform/` scrivi il progetto che crea, in `eu-central-1`, con l'etichetta `lab = reti21` su ogni risorsa che la accetta:

- un VPC `10.X.0.0/16`; una sottorete pubblica `10.X.1.0/24` e una privata `10.X.2.0/24`, nella stessa zona; la privata non dà indirizzi pubblici alle istanze;
- un internet gateway attaccato al VPC;
- una tabella di instradamento per la sottorete pubblica, che manda `0.0.0.0/0` all'internet gateway, e una per la privata, senza uscita verso internet, ognuna associata alla sua sottorete;
- il security group `lab-web` (la 80 da chiunque; la 22 solo dall'indirizzo pubblico del tuo ufficio o di casa, non da tutti) e il security group `lab-db` (solo la 5432, solo da chi ha `lab-web`).

Poi `terraform apply`. Il correttore controlla che il progetto sia valido, legge lo stato di Terraform e chiede ad AWS se il VPC con l'etichetta c'è davvero.

**Verifica.** `sudo ../../../verifica.sh 21 3 2`

<details><summary>Indizio 1</summary>

Comincia dal VPC e da una sottorete: `plan`, `apply`, poi guarda nella console cosa è comparso. Aggiungi una risorsa alla volta, e rileggi il piano ogni volta.

</details>

<details><summary>Indizio 2</summary>

La sottorete pubblica non esce? Una tabella di instradamento non vale finché non è associata: quale risorsa fa l'associazione? E la rotta verso internet, dove la scrivi?

</details>

<details><summary>Indizio 3</summary>

Il security group di `db` deve fidarsi di quello di `web`, non di un indirizzo: nella risorsa del security group, come si scrive una regola in entrata che ha come sorgente un altro security group?

</details>

**Dopo.** Cosa cambierebbe nel codice per avere le sottoreti in due zone diverse? Perché il correttore non ti chiede il NAT gateway? Se cancelli a mano, dalla console, una regola di un security group, cosa dice il `plan` successivo?

---

## Problema 3 — Non resta niente

**Situazione.** Il lavoro è finito: tutto quello che hai creato va tolto, e va controllato che sia stato tolto davvero.

> [!info] Il contesto
> **Lo scenario.** «Pulire» nel cloud vuol dire due cose: togliere ciò che hai creato e controllare con uno strumento diverso da quello con cui l'hai creato che non sia rimasto niente.
>
> **Perché conta.** Una risorsa rimasta accesa costa ogni ora, e una dimenticata nessuno la spegne.

**Compito.** `terraform destroy` nella cartella `terraform/`. Il budget del problema 1 può restare.

Il correttore chiede ad AWS se restano VPC, sottoreti, internet gateway, security group o tabelle di instradamento con l'etichetta `lab = reti21`, e controlla che lo stato di Terraform sia vuoto.

**Verifica.** `sudo ../../../verifica.sh 21 3 3`

<details><summary>Indizio 1</summary>

`destroy` si ferma con un errore di dipendenza? Qualcosa creato fuori da Terraform (un'istanza, un'interfaccia) tiene occupato il VPC: cercalo con la CLI, filtrando per VPC.

</details>

**Dopo.** Cosa avresti dovuto spegnere, oltre a queste risorse, se avessi creato anche il NAT gateway e un'istanza? Dove controlli, dopo qualche giorno, che la spesa sia davvero zero?

---

## Diario

Domande numerate, risposte e correzioni di questa lezione.


---

← [Lezione 2](l2-securityGroupENacl.md) · ↑ [Modulo 21](README.md) · → [Modulo 22](../22-sicurezza/README.md)
