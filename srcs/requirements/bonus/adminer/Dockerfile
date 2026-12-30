FROM debian:bookworm

RUN apt-get update \
    && apt-get install -y --no-install-recommends php8.2-cli php8.2-mysql curl ca-certificates \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /var/www/html

RUN curl -fsSL -o index.php \
    https://github.com/vrana/adminer/releases/download/v6.3.4/adminer-6.3.4-mysql.php

EXPOSE 8080

USER www-data

CMD ["php", "-S", "0.0.0.0:8080"]
