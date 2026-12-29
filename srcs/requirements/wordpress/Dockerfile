FROM debian:bookworm

RUN apt-get update \
    && apt-get install -y php8.2-fpm php8.2-mysql php8.2-cli php8.2-zip php8.2-redis \
        mariadb-client curl ca-certificates \
    && rm -fr /var/lib/apt/lists/*
    
RUN curl -fsSL -o /usr/local/bin/wp \
        https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar \
    && chmod +x /usr/local/bin/wp
 
COPY conf/www.conf /etc/php/8.2/fpm/pool.d/www.conf
COPY --chmod=755 tools/startup.sh /usr/local/bin/
RUN mkdir -p /run/php
 
WORKDIR /var/www/html
EXPOSE 9000
 
ENTRYPOINT ["/usr/local/bin/startup.sh"]
 
