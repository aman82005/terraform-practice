#!/bin/bash
apt-get update -y 
apt-get install nginx -y 
echo "welcome to nginx from $(hostname)" > /var/www/html/index.html

