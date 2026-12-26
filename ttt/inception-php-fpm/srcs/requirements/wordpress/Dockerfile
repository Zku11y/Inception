FROM debian:bookworm

RUN apt-get update \
    && apt-get install -y --no-install-recommends php8.2-fpm \
    && rm -rf /var/lib/apt/lists/* \
    && mkdir -p /run/php

COPY conf/www.conf /etc/php/8.2/fpm/pool.d/www.conf
COPY tools/index.php /var/www/html/index.php

RUN php-fpm8.2 -t
CMD ["php-fpm8.2", "-F"]
