#!/bin/sh

set -eu 

mkdir -p /etc/nginx/ssl
cd /etc/nginx/ssl

if [ ! -s nginx.key ] || [ ! -s nginx.crt ]; then

    openssl req -x509 -newkey rsa:3072 -noenc -days 365 \
        -subj "/CN=$DOMAIN_NAME" \
        -addext "subjectAltName=DNS:$DOMAIN_NAME" \
        -addext "basicConstraints=critical,CA:FALSE" \
        -keyout nginx.key -out nginx.crt

    chmod 600 nginx.key
fi

exec nginx -g 'daemon off;'
