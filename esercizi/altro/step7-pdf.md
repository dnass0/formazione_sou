# Step 7 – Esercizi dei PDF

Esercizi dei due PDF dello Step 7, svolti sulla VM Rocky 9.8 del lab (utente `dnasso`, directory `~/test`) il 14 e il 15/12/2026.

## `shell_linux.pdf` (slide 34)

### 1. Numero di file in `/bin` la cui prima lettera è «c»

```
ls /bin | grep ^c | wc -l
```

### 2. File con i nomi dei primi 7 file di `/etc`

```
ls /etc | head -n 7 > elenconomi.txt
```

### 3. Numero dei file della directory corrente il cui nome contiene «string»

```
ls | grep -c 'string'
```

### 4. File con 10 comandi di `/bin` ordinati per ultimo accesso

```
ls -tu /usr/bin | head -n 10 > accessi.txt
```

### 5. File con i primi 7 e gli ultimi 6 file di `/etc`

```
ls /etc | head -n 7 > primi_ultimi.txt
ls /etc | tail -n 6 >> primi_ultimi.txt
```

### 6. File con 8 file di `/usr/sbin` ordinati per ultima modifica

```
ls -t /usr/sbin | head -n 8 > modifiche.txt
```

## `15-soluzioni.pdf` (Lezione 15, *File system: uso*)

### 1. Metadati di `$HOME`, `/tmp/.X11-unix/X0`, `/dev/sda1`, `/dev/tty0`

```
stat $HOME /run/udev/control /dev/sda1 /dev/tty0
```

`/tmp/.X11-unix/X0` non esiste sulla VM: al suo posto `/run/udev/control`. Tipi: `d`, `s`, `b`, `c`.

### 2. File vuoto con i timestamp al 1/1/1970, ore 00:00

```
touch nullo
touch -t 197001010000 nullo
stat nullo
```

### 3. Gerarchia `dir1/dir2/dir3`

```
mkdir -p dir1/dir2/dir3
```

### 4. Cancellare file in modo forzato, non interattivo

```
rm -f protetto
```

### 5. Cosa fa in più `cp -a` rispetto a `--preserve=all`

`-a` equivale a `-dR --preserve=all`: `-R` copia ricorsivamente; con `-d` copia il link simbolico, senza copia il file a cui punta.

### 6. Stampare un file al contrario

```
tac primi_ultimi.txt
```

### 7. I cinque file più recenti in formato lungo

```
ls -lt | head -n6 | tail -n5
```

### 8.

Non presente nel PDF.

### 9. File con gli username e le loro shell

```
awk -F":" '{ print $1 ":" $7 }' /etc/passwd > ~/test/utenti-shell.txt
```

### 10. `/etc/passwd` ordinato per GID, numerico crescente

```
sort -t: -k4 -n /etc/passwd
```

### 11. Tutti i file di log del sistema

```
find / -name '*.log' 2> /dev/null
```

### 12. Tutti i file HTML del sistema

```
find / -iname '*.htm' -o -iname '*.html' 2> /dev/null
```

### 13. Tutti i file più grandi di 1 MB

```
find / -size +1M
find / -size +1000000c
```

### 14. Top ten dei file più grandi

```
find / -ls 2> /dev/null | awk '{ print $7 " " $NF }' | sort -nr | head -10
```

### 15. Trovare e cancellare forzatamente i file `.trace` e `.strace`

```
find . -name '*.trace' -delete -o -name '*.strace' -delete
```

Svolto in `~/test/trace`.

### 16. Numeri interi delle chiamate di sistema in `/usr/include`

```
grep -nRHi syscall /usr/include
```

Definizioni `__NR_nomechiamata`; per x86_64 in `/usr/include/asm/unistd_64.h`, dove `read` è 0.
