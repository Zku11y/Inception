# Setting up Inception from scratch

[README](README.md) · [User guide](USER_DOC.md)

## First setup

Use an x86-64 Linux VM since the Portainer Dockerfile downloads the AMD64 version. Your user needs permission to create folders under `/home/mdakni/data`.

**Already have the data?** Restore your original `srcs/.env` and `secrets/` and skip steps 3 and 4. New password files won't change the passwords already saved in MariaDB.

### 1. Get the tools and clone the repo

On Debian, install [Docker Engine with Compose and Buildx](https://docs.docker.com/engine/install/debian/). Then run these commands.

```sh
sudo apt-get update
sudo apt-get install -y git make openssl curl
docker version
docker compose version
docker buildx version
```

`docker version` should show both **Client** and **Server**. If you get a permission error on `docker.sock`, see [how to run Docker without sudo](https://docs.docker.com/engine/install/linux-postinstall/).

Clone the project inside the VM.

```sh
git clone https://github.com/Zku11y/Inception.git
cd Inception
```

Run everything else from this folder. You'll need internet access for the build and the first install.

### 2. Set up mdakni.42.fr

Run `sudoedit /etc/hosts` inside the VM and add this line.

```text
127.0.0.1 mdakni.42.fr
```

`getent hosts mdakni.42.fr` should now show `127.0.0.1`. That's how the browser inside the VM knows where to find the site.

### 3. Create srcs/.env

Here's an example you can use for a fresh install.

```dotenv
DOMAIN_NAME=mdakni.42.fr
MARIADB_DATABASE=wordpress
MARIADB_USER=wpuser
WP_TITLE="Inception"
WP_ADMIN_USER=owner42
WP_ADMIN_EMAIL=owner@example.com
WP_USER=writer42
WP_USER_EMAIL=writer@example.com
FTP_USER=sitefiles
```

How can I set `MARIADB_DATABASE` if I haven't even created the database yet? All I'm doing here is giving it a name. The [MariaDB script](srcs/requirements/mariadb/tools) creates it later.

Match the domain in [nginx.conf](srcs/requirements/nginx/conf/nginx.conf) and `/etc/hosts`. Give the 2 WordPress users different names and emails. Keep `admin` out of the administrator's username, even in uppercase.

### 4. Create the passwords

Paste this into the terminal. It creates 6 password files and skips any that already exist.

```sh
(
    set -e
    umask 077
    mkdir -p secrets
    for name in mariadb_root mariadb_user wordpress_root wordpress_user ftp portainer
    do
        file="secrets/${name}_password.txt"
        if [ ! -e "$file" ]; then
            openssl rand -hex 24 > "$file"
        fi
    done
)
```

Why is the `.txt` missing inside the container? [Compose](srcs/docker-compose.yml) uses the secret's name. For example, both WordPress and MariaDB read `secrets/mariadb_user_password.txt` as `/run/secrets/mariadb_user_password`. See the [list of accounts](USER_DOC.md#which-password-do-i-use).

### 5. Check the files and start everything

```sh
git check-ignore srcs/.env secrets/*.txt
docker compose -f srcs/docker-compose.yml config -q
```

Git should list `srcs/.env` and all 6 password files. Compose should print nothing. Now start the project.

```sh
make
make ps
```

The [Makefile](Makefile) creates 3 folders and runs `docker compose -f srcs/docker-compose.yml up -d`. Each service has `pull_policy: build` so Compose builds it from its Dockerfile.

Once those folders exist, you can also run Compose directly.

```sh
docker compose -f srcs/docker-compose.yml up -d --build
```

## Why does WordPress have to wait for MariaDB?

Let's say I put `sleep 10` in the WordPress script and MariaDB takes 15 seconds to set up. WordPress would try to connect 5 seconds too early. That's why I used health checks.

1. MariaDB's check logs in with the same account WordPress uses and runs `SELECT 1` on the site's database. Redis checks for a reply to `PING`.
2. Once both are healthy, WordPress starts. It creates `wp-config.php` if needed. You can have that file and still have an empty database, so I use `wp core is-installed` to check if WP-CLI needs to install the site.
3. WordPress adds the author if needed, enables Redis and starts PHP-FPM. NGINX and FTP wait for PHP-FPM to accept connections on port `9000`.

Adminer only waits for MariaDB. Portainer and the static website can start on their own.

Try logging in to the [WordPress dashboard](https://mdakni.42.fr/wp-admin/). You can check the users and Redis from the terminal too.

```sh
docker exec wordpress wp user list --fields=user_login,roles --allow-root
docker exec wordpress wp redis status --allow-root
```

You should see an administrator, an author and `Status: Connected`.

## How do I get inside a running container?

```sh
make shell SERVICE=wordpress
```

Replace `wordpress` with any running service. `exit` closes the shell and leaves the service running.

Here's how to check MariaDB's logs and open Bash once it's running.

```sh
docker compose -f srcs/docker-compose.yml logs --tail=50 mariadb
docker compose -f srcs/docker-compose.yml exec mariadb /bin/bash
```

Use `make logs` for all the services, `make ps` for their status and `make help` for the addresses.

## I changed a startup script. Why is it still running the old one?

`COPY` saved the script in the image at build time. `make stop` and `make start` reuse the same container. Run `make up` to rebuild with your changes.

## Where does my data actually go?

| Volume | Inside the VM | Inside the container |
| --- | --- | --- |
| `db` | `/home/mdakni/data/mariadb` | `/var/lib/mysql` in MariaDB |
| `wordpress` | `/home/mdakni/data/wordpress` | `/var/www/html` in WordPress, FTP and NGINX. NGINX can only read it. |
| `portainer` | `/home/mdakni/data/portainer` | `/data` in Portainer |

I used named volumes with `o: bind` to pick the folders on the VM. Here's how to find them.

```sh
docker volume ls
docker inspect wordpress --format '{{range .Mounts}}{{println .Name .Destination}}{{end}}'
docker volume inspect srcs_wordpress
```

If your volume has a different name, use the one printed next to `/var/www/html`.

Portainer uses `/var/run/docker.sock` to control Docker. Only give trusted admins access to Portainer.

### What gets deleted?

| Command | What happens |
| --- | --- |
| `make down` | Removes the containers and network. The data stays. |
| `make clean` | Also removes the images and named volumes. With this setup the files in the 3 VM folders stay. |
| `make re` | Runs `make clean` then `make up`. |
| `make fclean` | Runs `make clean` and **deletes all 3 data folders** using `sudo`. Back them up first. |

To test this, save a draft and upload a picture. Run `make down` then `make up`. If you can still edit the draft and open the picture, both volumes kept their data.

## Troubleshooting

| Problem | What I'd check first |
| --- | --- |
| Compose says a file is missing | Did you create `srcs/.env` and all 6 secrets? `make` only creates the data folders. |
| MariaDB stays unhealthy after cloning again | Do the database name, user and password match the ones from the first install? |
| NGINX is waiting for WordPress | Run `make ps` and check the logs of the first unhealthy service. |
| WordPress opens but Adminer and Portainer don't | Are you using the browser inside the VM? Both ports are only published on `127.0.0.1`. |
