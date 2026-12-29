#!/usr/bin/env bash

vagrant up

via=$(date +%s)
vagrant ssh node2 -c "echo $via > /home/vagrant/via"
vagrant ssh node1 -c "echo $via > /home/vagrant/via"

prima=""

while true; do
	adesso=""

	if curl -f -m 1 http://192.168.56.11:8080/ &> /dev/null; then
		adesso="NODO 1"
	fi

	if curl -f -m 1 http://192.168.56.12:8080/ &> /dev/null; then
                adesso="NODO 2"
        fi

	if [[ "$adesso" == "" ]] || [[ "$prima" == "$adesso" ]]; then
		echo -n "."
	else
		echo ""
		echo -n "$adesso"
	prima="$adesso"
	fi

	sleep 1
done

