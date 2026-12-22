#!/usr/bin/env bash
#Questo script esamina l'indirizzo ipv4 inserito, tramite regex, per capire se è corretto.

read -p "Inserisci un indirizzo ipv4: " ip

if [[ "$ip" =~ ((2[0-5]{2}||2[0-4][1-9]||1[0-9]{2}||[1-9][0-9]||[0-9])\.){3}(2[0-5]{2}||2[0-4][1-9]||1[0-9]{2}||[1-9][0-9]||[0-9]) ]]; then
        echo "Hai inserito un indirizzo ipv4 valido!"
else
        echo "Hai inserito un indirizzo ipv4 NON valido!"
fi

