#!/usr/bin/env bash

dnf install -y httpd
systemctl enable httpd
systemctl start httpd
echo "palestra prova" > /var/www/html/index.html
firewall-cmd --permanent --add-service=http
firewall-cmd --reload
