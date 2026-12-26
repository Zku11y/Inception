#!/bin/sh
set -eu

# Use this lab's public certificate for this curl call only.
cert=$(mktemp)
trap 'rm -f "$cert"' EXIT
# On the first boot, OpenSSL can take a moment to create the certificate.
for attempt in 1 2 3 4 5 6 7 8 9 10; do
    if docker compose -p mdakni-fpm-lab --env-file srcs/.env -f srcs/docker-compose.yml \
        exec -T nginx cat /etc/nginx/ssl/nginx.crt > "$cert" 2>/dev/null && [ -s "$cert" ]; then
        break
    fi
    sleep 1
done
if [ ! -s "$cert" ]; then
    echo "No certificate yet. Run make logs to inspect NGINX." >&2
    exit 1
fi

response=$(curl --fail --silent --show-error --noproxy '*' \
    --retry 4 --retry-delay 1 --retry-connrefused --max-time 10 \
    --cacert "$cert" --resolve mdakni.42.fr:443:127.0.0.1 \
    https://mdakni.42.fr/)

printf '%s\n' "$response"
printf '%s\n' "$response" | grep -Fxq 'fpm-fcgi'
printf '%s\n' "$response" | grep -Fxq '6 x 7 = 42'
echo "PASS — NGINX reached PHP-FPM over FastCGI."
