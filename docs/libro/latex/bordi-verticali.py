#!/usr/bin/env python3
# Aggiunge i filetti verticali alle tabelle del .tex prodotto da pandoc:
# pandoc scrive le colonne come {@{} col col col @{}}; qui diventano {| col | col | col |}.
# Aggiunge anche un filetto orizzontale fra una riga e l'altra del corpo.
# Uso: python3 bordi-verticali.py file.tex   (modifica il file sul posto)
import re, sys

p = sys.argv[1]
s = open(p, encoding='utf-8').read()

def bordi(m):
    colonne = re.findall(r'>\{[^\n]*?\}p\{[^\n]*?\}\}|[lcr]', m.group(1).replace('\n', ' ').strip()) \
        if '>{' not in m.group(1) else re.findall(r'>\{\\raggedright\\arraybackslash\}p\{.*?\\real\{[0-9.]+\}\}', m.group(1))
    return '\\begin{longtable}[]{|' + '|'.join(colonne) + '|}'

s, n = re.subn(r'\\begin\{longtable\}\[\]\{@\{\}(.*?)@\{\}\}', bordi, s, flags=re.S)

# Filetto orizzontale dopo ogni riga del corpo (l'ultima ha già quello di chiusura).
def righe(m):
    corpo = m.group(2)
    fine = ''
    if corpo.endswith('\\\\\n'):        # l'ultima riga: niente filetto in più
        corpo, fine = corpo[:-3], '\\\\\n'
    righe = corpo.split('\\\\\n')
    return m.group(1) + '\\\\ \\hline\n'.join(righe) + fine + m.group(3)

s = re.sub(r'(\\endlastfoot\n)(.*?)(\\end\{longtable\})', righe, s, flags=re.S)
open(p, 'w', encoding='utf-8').write(s)
print(f'{p}: filetti verticali in {n} tabelle')
