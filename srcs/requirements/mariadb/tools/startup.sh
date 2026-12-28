#!/bin/sh
set -eu

mkdir -p /run/mysqld
chown mysql:mysql /run/mysqld /var/lib/mysql
chmod 700 /run/mysqld /var/lib/mysql


if [ ! -f "/run/secrets/mariadb_user_password" ] || [ ! -s "/run/secrets/mariadb_user_password" ] ||
   [ ! -f "/run/secrets/mariadb_root_password" ] || [ ! -s "/run/secrets/mariadb_root_password" ]; then
    if [ ! -d "/var/lib/mysql/$MARIADB_DATABASE" ]; then
        echo "Missing secrets with no database, please include all secret files\n"
        exit 1;
    fi
fi

if [ ! -d "/var/lib/mysql/$MARIADB_DATABASE" ]; then

    if [ ! -d "/var/lib/mysql/mysql" ]; then
        mariadb-install-db --user=mysql --datadir=/var/lib/mysql --skip-test-db
    fi

    MARIADB_USER_PASSWORD=$(cat '/run/secrets/mariadb_user_password')
    MARIADB_ROOT_PASSWORD=$(cat '/run/secrets/mariadb_root_password')

    mariadbd --user=mysql --bootstrap <<EOF
FLUSH PRIVILEGES;
CREATE USER IF NOT EXISTS '${MARIADB_USER}'@'%' IDENTIFIED BY '${MARIADB_USER_PASSWORD}';
GRANT ALL PRIVILEGES ON \`${MARIADB_DATABASE}\`.* TO '${MARIADB_USER}'@'%';
SET PASSWORD FOR 'root'@'localhost' = PASSWORD('${MARIADB_ROOT_PASSWORD}');
CREATE DATABASE IF NOT EXISTS \`${MARIADB_DATABASE}\`;
FLUSH PRIVILEGES;
EOF

fi

exec mariadbd --user=mysql
