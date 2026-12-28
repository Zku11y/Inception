#!/bin/sh
set -eu

DB_PASSWORD=$(cat /run/secrets/mariadb_user_password)
ADMIN_PASSWORD=$(cat /run/secrets/wordpress_root_password)
USER_PASSWORD=$(cat /run/secrets/wordpress_user_password)

if [ ! -f wp-config.php ]; then
    wp core download --allow-root --force
    wp config create --allow-root \
        --dbname="$MARIADB_DATABASE" \
        --dbuser="$MARIADB_USER" \
        --dbpass="$DB_PASSWORD" \
        --dbhost=mariadb
fi

if ! wp core is-installed --allow-root; then
    wp core install --allow-root \
        --url="https://$DOMAIN_NAME" \
        --title="$WP_TITLE" \
        --admin_user="$WP_ADMIN_USER" \
        --admin_password="$ADMIN_PASSWORD" \
        --admin_email="$WP_ADMIN_EMAIL" \
        --skip-email
fi

if ! wp user get "$WP_USER" --allow-root >/dev/null 2>&1; then
    wp user create "$WP_USER" "$WP_USER_EMAIL" --allow-root \
        --role=author \
        --user_pass="$USER_PASSWORD"
fi

chown -R www-data:www-data /var/www/html

exec php-fpm8.2 -F
