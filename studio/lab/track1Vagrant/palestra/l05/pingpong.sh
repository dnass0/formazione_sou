#!/usr/bin/env bash
while true; do
	sleep 1
	if [ "$(( $(date +%-M) % 2 ))" -eq 0 ] && [ "$(hostname)" == "node1" ]; then
		docker start eco
	elif [ "$(( $(date +%-M) % 2 ))" -eq 1 ] && [ "$(hostname)" == "node2" ]; then
		docker start eco
	else
		docker stop eco
	fi
done
