#!/usr/bin/env bash
#Script che fa scansione di porte per verificare quali siano in ascolto.
ip="$1"
porta1="$2"
porta2="$3"

#ip=10.0.2.3
#porta1=0
#porta2=65535

if ! [[ $ip =~ ^((2[0-5]{2}||2[0-4][1-9]||1[0-9]{2}||[1-9][0-9]||[0-9])\.){3}(2[0-5]{2}||2[0-4][1-9]||1[0-9]{2}||[1-9][0-9]||[0-9])$ ]]; then
	echo "Errore: indirizzo ipv4 errato."
	exit 1
fi

if ! [[ $# -eq 3 ]]; then
        echo "Errore: i parametri devono essere TRE."
        exit 2 
fi

if ! [[ "$2" =~ ^[1-9][0-9]*$ && "$2" -lt "$3" && "$3" =~ ^[1-9][0-9]*$ && "$3" -lt 65536 ]]; then
        echo "Errore: il secondo ed il terzo parametro devono essere numerici e consequenziali"
        echo "I parametri devono essere tra 1 e 65535"
        exit 3
fi

for i in $(seq "$porta1" "$porta2"); do
        ncat "$ip" "$i" < /dev/null 2> /dev/null && echo "la porta n. $i è aperta"
done
