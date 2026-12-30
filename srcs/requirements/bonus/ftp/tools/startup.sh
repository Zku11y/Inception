#!/bin/sh
set -eu

mkdir -p /run/vsftpd/empty

FTP_PASSWORD=$(cat /run/secrets/ftp_password)

if [ -z "$FTP_PASSWORD" ]; then
    echo "Empty FTP password" >&2
    exit 1
fi

if ! id "$FTP_USER" >/dev/null 2>&1; then
    useradd -M -s /bin/sh "$FTP_USER"
fi

echo "$FTP_USER:$FTP_PASSWORD" | chpasswd

exec /usr/sbin/vsftpd /etc/vsftpd.conf
