#!/usr/bin/env bash
while true; do
	sleep 1
	via=0
	if [ -f /home/vagrant/via ]; then
		via=$(cat /home/vagrant/via)
	fi
	adesso="$(date +%s)"
	minuti="$(( (adesso - via) / 60 ))"
	
	if [ "$(( $minuti % 2 ))" -eq 0 ] && [ "$(hostname)" == "node1" ]; then
		if ! curl -f -m 1 http://node2:8080/ &> /dev/null; then
			docker start eco
		fi
	elif [ "$(( $minuti % 2 ))" -eq 1 ] && [ "$(hostname)" == "node2" ]; then
		if ! curl -f -m 1 http://node1:8080/ &> /dev/null; then
			docker start eco
		fi
	else
		docker stop eco
	fi
done
