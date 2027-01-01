*This project has been created as part of the 42 curriculum by mdakni.*

# Inception

## Description

The goal is to get a WordPress website running inside a virtual machine using Docker. What took me a while to understand was why I needed 3 containers for a single website.

I started with NGINX, then WordPress, then MariaDB. If I had to do it again I'd go in the exact opposite order. It's a lot easier to test WordPress when you already have a database to connect it to.

## Instructions

If you just cloned the repo, follow the [setup steps](DEV_DOC.md#first-setup) for the domain, `.env` and passwords.

Inside the VM, run these commands from the folder with the [Makefile](Makefile).

```sh
make
make ps
```

`make` starts all 8 services, including the bonus. `make ps` shows you which ones are running. Open [WordPress](https://mdakni.42.fr) or the [dashboard](https://mdakni.42.fr/wp-admin/) inside the VM. I used a self-signed certificate, so your browser might give you a warning.

To stop everything, run `make stop`. To start it again, run `make start`.

- [USER_DOC.md](USER_DOC.md) covers where to log in, which password to use and how to check if everything works.
- [DEV_DOC.md](DEV_DOC.md) covers the setup, the Makefile and where the data goes.

## Project description

### So why 3 containers?

Let's say I write a post, add a picture and publish it. Where do the post and the picture actually go?

- [MariaDB](srcs/requirements/mariadb) stores the post, who wrote it and the information about the picture.
- [WordPress](srcs/requirements/wordpress) saves the actual picture in `wp-content/uploads/`. PHP-FPM runs the PHP code that makes all of this happen.
- [NGINX](srcs/requirements/nginx) receives the browser's requests over HTTPS using TLS 1.2 or 1.3.

Now if NGINX is just going to forward the requests to PHP-FPM, why does it even need access to the WordPress files?

Turns out it doesn't forward every request. When I open the post, NGINX passes the PHP request to `wordpress:9000`. When my browser asks for the picture, NGINX reads it directly from the shared volume. That's why read-only access is enough.

```mermaid
flowchart TD
    B["Browser"] -->|"HTTPS on 443"| N["NGINX"]
    N -->|"Reads the picture"| V["WordPress files"]
    N -->|"FastCGI on 9000"| W["WordPress and PHP-FPM"]
    W -->|"Saves the picture"| V
    W -->|"SQL on 3306"| D["MariaDB"]
    W -->|"Object cache on 6379"| R["Redis"]
    F["FTP server"] -->|"Reads and writes files"| V
```

I wrote a Dockerfile for each service in [srcs/requirements](srcs/requirements). I used `debian:bookworm` because I'm familiar with Debian and can install most of what I need with `apt`. The configs are in `conf/` and the startup scripts are in `tools/`. [docker-compose.yml](srcs/docker-compose.yml) tells Docker how to build and connect everything.

### Bonus

| Service | What I use it for |
| --- | --- |
| [Redis](srcs/requirements/bonus/redis) | If WordPress already has a post cached in memory, it can reuse it and skip that database query. |
| [FTP](srcs/requirements/bonus/ftp) | I can upload, download and edit the WordPress files directly. FTP and WordPress use the same volume. |
| [Static website](srcs/requirements/bonus/website/site) | A second NGINX serves a small HTML page with links to the other services. No PHP needed here. |
| [Adminer](srcs/requirements/bonus/adminer) | I can open the database in my browser and actually see the post I just created. |
| [Portainer](srcs/requirements/bonus/portainer) | I chose Portainer so I could see all 8 containers, check their logs and restart one from the same page. |

### A few differences that helped me understand Docker

| Comparison | How it works here |
| --- | --- |
| Virtual machines vs Docker | My VM runs its own Linux kernel. All 8 containers share that kernel. |
| Secrets vs environment variables | WordPress gets the database name from `srcs/.env`. It reads the password from a file Docker mounts in `/run/secrets/`. I choose which services get that file. |
| Docker network vs host network | On the `inception_network` bridge, WordPress can reach MariaDB by its service name, `mariadb`. With host networking, the containers would share the VM's IP addresses and ports. |
| Docker volumes vs bind mounts | With a named volume I tell Docker which volume to use. With a bind mount I give it a path on the VM. Here I used named volumes with `o: bind` to keep the files under `/home/mdakni/data`. |

## Resources

- Docker's [Docs](https://docs.docker.com/) with it's docs Ai.
- [The Inception tutorial I read](https://dev.to/alejiri/docker-nginx-wordpress-mariadb-tutorial-inception42-1eok)
- Docker Compose — [networking](https://docs.docker.com/compose/how-tos/networking/), [secrets](https://docs.docker.com/compose/how-tos/use-secrets/) and [volumes](https://docs.docker.com/reference/compose-file/volumes/)
- [How NGINX handles a request](https://nginx.org/en/docs/http/request_processing.html), [PHP-FPM](https://www.php.net/manual/en/install.fpm.configuration.php), [WP-CLI](https://developer.wordpress.org/cli/commands/core/install/) and [MariaDB initialization](https://mariadb.com/docs/server/clients-and-utilities/deployment-tools/mariadb-install-db)
- [Redis Object Cache](https://github.com/rhubarbgroup/redis-cache), [vsftpd](https://manpages.debian.org/bookworm/vsftpd/vsftpd.conf.5.en.html), [Adminer](https://www.adminer.org/en/) and [Portainer](https://docs.portainer.io/advanced/cli)

### How I used AI

I used ChatGPT to go through my Dockerfiles, configs and scripts. I'd ask things like “Why do I need `exec` here?” or “What happens if WordPress starts before MariaDB is ready?” I also used it to review my Compose file, test parts of the setup, troubleshoot the bonus, quiz me for the evaluation and help write these docs.
