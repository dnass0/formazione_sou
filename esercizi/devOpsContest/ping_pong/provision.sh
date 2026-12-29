#!/usr/bin/env bash
set -e
sudo dnf -y install dnf-plugins-core
sudo dnf config-manager --add-repo https://download.docker.com/linux/rocky/docker-ce.repo
sudo dnf -y install docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
sudo systemctl enable --now docker
sudo usermod -aG docker vagrant

if ! grep -Eq '192.168.56.11|192.168.56.12' /etc/hosts; then
	echo "192.168.56.11 node1" >> /etc/hosts
	echo "192.168.56.12 node2" >> /etc/hosts
fi

if ! docker inspect eco &> /dev/null; then
	docker create --name eco -p 8080:80 ealen/echo-server
fi

sudo mv /home/vagrant/pingpong.service /etc/systemd/system/pingpong.service
restorecon /etc/systemd/system/pingpong.service
systemctl daemon-reload
systemctl enable pingpong
systemctl restart pingpong
