#!/usr/bin/env bash

vagrant ssh node2 -c 'docker stop eco' && vagrant ssh node2 -c 'docker rm eco' && vagrant ssh node1 -c 'docker run --name eco -p 8080:80 -d ealen/echo-server'

