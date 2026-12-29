#!/usr/bin/env bash
set -e
dnf install -y gitweb
sed -i 's/^#our $projectroot/our $projectroot/' /etc/gitweb.conf
if [ ! -d /var/lib/git/formazione_sou ]; then
	git clone https://github.com/dnass0/formazione_sou.git /var/lib/git/formazione_sou
fi
restorecon -R /var/lib/git
dnf install -y httpd
systemctl enable httpd
systemctl start httpd
firewall-cmd --permanent --add-service=http
firewall-cmd --reload
