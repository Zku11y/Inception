# Inception · PHP-FPM practice

Get an HTTPS response from a real PHP script before adding WordPress or MariaDB. The service is called `wordpress` so your existing NGINX configuration can use `fastcgi_pass wordpress:9000`. For this exercise it runs PHP-FPM only.

## Run it

Use a computer with Docker, the Docker Compose v2 plugin, Make, curl and a POSIX shell. Leave your actual project alone and run the commands inside this extracted directory.

1. Free local port 443. If your previous test is still running as `nginx-test`, stop just that container with `docker stop nginx-test`.
2. Run `make`. It copies the public domain from `srcs/.env.example` into `srcs/.env` on the first run, then builds and starts both containers.
3. Run `make test`. It checks the PHP-FPM configuration, verifies the local HTTPS response against the container's public certificate and checks NGINX's configuration.
4. Run `make down` when finished. This stops and removes these containers and their network. The named volume remains.

Expected page content

```text
Hello from PHP-FPM!
fpm-fcgi
6 x 7 = 42
```

The test maps `mdakni.42.fr` to `127.0.0.1` for curl only. A browser uses the hosts entry on your machine. Open `https://mdakni.42.fr/` and expect a self-signed certificate warning. For this local test only, `curl -ki https://mdakni.42.fr/` skips certificate verification.

## Read these three files first

- `srcs/requirements/wordpress/tools/index.php` prints the PHP execution interface and calculates 6 × 7.
- `srcs/requirements/wordpress/conf/www.conf` defines one group of PHP worker processes called `www`. It listens on TCP port 9000 inside Docker. Workers run as `www-data` and start when a request arrives, up to five at once.
- `srcs/requirements/wordpress/Dockerfile` installs PHP-FPM, copies those two files and checks the configuration. The command `php-fpm8.2 -F` runs in the foreground as PID 1. This step needs no WordPress startup script.

## Follow a request for /index.php

1. NGINX receives HTTPS on the computer's loopback port 443.
2. NGINX checks that `/var/www/html/index.php` exists. The two services mount the same named volume at that path. NGINX has read-only access.
3. NGINX sends the file path and request details over FastCGI. Docker resolves `wordpress` on the shared network. PHP-FPM listens on port 9000. Only port 443 is published.
4. A PHP worker opens the file using the path it received. NGINX sends the result back to the browser.

Try changing just the greeting in `tools/index.php`, then run `make sync` and refresh the page. The test still expects the two lines after the greeting. Docker initially populates the empty volume with the PHP image's files. NGINX has volume copying disabled to keep its welcome page out. Rebuilding an image alone leaves an existing volume untouched, which is why this exercise provides `make sync`.

## If something fails

- Run `make logs` for recent output. If the previous NGINX container still owns port 443, stop it and run `make` again.
- A 502 usually means NGINX cannot reach PHP-FPM. Check that the service name and port match. A 404 for `/index.php` suggests the file is missing. Try `make sync`.
- A welcome page instead of PHP output suggests the old standalone NGINX configuration or another server is handling the request.

## Scope

This is a local exercise with the separate Compose project name `mdakni-fpm-lab`. The named volume `php_demo` uses Docker's default storage and contains only test data. Keep it separate from your final WordPress volume. The full 42 project still needs the VM, persistent storage layout under `/home/mdakni/data`, WordPress, MariaDB, secrets and documentation.
