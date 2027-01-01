# How to use Inception

[README](README.md) · [Developer guide](DEV_DOC.md)

## How do I start it?

If you just cloned the repo, start with the [first setup](DEV_DOC.md#first-setup).

Otherwise, open a terminal inside the VM and go to the folder with the Makefile.

```sh
make
make ps
```

The first run takes longer because the startup script downloads and installs WordPress. All 8 containers should be running. Only `mariadb`, `redis` and `wordpress` have health checks, so those are the 3 that should say `healthy`.

## Where do I go from here?

Open these links **inside the VM**. If you forget the addresses, run `make help`.

| What I want to do | Where to go |
| --- | --- |
| Read a post | [WordPress](https://mdakni.42.fr) |
| Write a post or upload a picture | [WordPress dashboard](https://mdakni.42.fr/wp-admin/) |
| See where WordPress saved my post in the database | [Adminer](http://mdakni.42.fr:8080) |
| Check a container's logs | [Portainer](https://mdakni.42.fr:9443) → local environment → **Containers** → pick a container → **Logs** |
| See the static HTML page | [Static website](http://mdakni.42.fr:3901) |

WordPress and Portainer use self-signed certificates. If your browser gives you a warning, check that you're on your own VM at the right address before continuing.

## Which password do I use?

Look up the uppercase names in `srcs/.env`. The initial passwords are in `secrets/`. For example, to find the WordPress administrator login, run these in a private terminal.

```sh
grep '^WP_ADMIN_USER=' srcs/.env
cat secrets/wordpress_root_password.txt
```

If the first command prints `WP_ADMIN_USER=owner42`, your username is `owner42`.

| Account | Username | File in `secrets/` |
| --- | --- | --- |
| WordPress administrator | `WP_ADMIN_USER` | `wordpress_root_password.txt` |
| WordPress author | `WP_USER` | `wordpress_user_password.txt` |
| Adminer | `MARIADB_USER` | `mariadb_user_password.txt` |
| FTP | `FTP_USER` | `ftp_password.txt` |
| Portainer | `admin` | `portainer_password.txt` |
| MariaDB root inside the container | `root` | `mariadb_root_password.txt` |

### Why doesn't my WordPress login work in Adminer?

Adminer logs you into MariaDB. Choose **MySQL**, enter `mariadb` as the server and use the database login from the table. For **Database**, enter the value of `MARIADB_DATABASE` from `srcs/.env`.

### What if I change a password file?

Your old password will still work in WordPress and Portainer. They only use these files to set up the accounts. Change your password under **Users → Profile** in WordPress or in your Portainer account settings.

FTP reads its password every time it starts. After editing `secrets/ftp_password.txt`, recreate the FTP container.

```sh
docker compose -f srcs/docker-compose.yml up -d --force-recreate ftp
```

For the MariaDB user, the password in MariaDB, the secret and `wp-config.php` all have to match. Keep all 6 files private and in place.

## Why would I use FTP if I can upload pictures through WordPress?

FTP lets you work directly with the site's files, even if you can't open the dashboard. Try this inside the VM.

1. Upload a picture through **Media → Add New** in WordPress.
2. Open FileZilla and connect to `127.0.0.1` on port `21` with the FTP login above. Choose plain FTP and passive mode.
3. Look in `wp-content/uploads/`. You'll find the picture you just uploaded. It's the same file, so deleting it here would remove it from the site too.

What if you do it the other way around? The file will be there, but WordPress won't automatically add it to the Media Library.

Keep FTP local because it sends passwords unencrypted. It uses ports `61620–61630` for transfers and directory listings.

## How do I know it's working?

Open the site and save a draft. Refresh the page and check **Posts → All Posts → Drafts**.

If you can open the draft again, you've just used all 3 main services. NGINX handled HTTPS, PHP-FPM ran WordPress and MariaDB saved your post.

WordPress uses Redis to keep frequently used data in memory. Check the connection with this command.

```sh
docker exec wordpress wp redis status --allow-root
```

Look for `Status: Connected`. If a container keeps restarting, run `make logs` and check [Troubleshooting](DEV_DOC.md#troubleshooting). `Ctrl+C` closes the logs and leaves the containers running.

## How do I stop it without losing my posts?

Use `make stop` and `make start` to stop and start the same containers. Even if you remove them with `make down`, you can run `make` again and your posts and pictures will still be there.

**`make fclean` deletes the database, the WordPress files and the Portainer settings.**
