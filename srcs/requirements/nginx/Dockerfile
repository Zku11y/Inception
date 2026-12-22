FROM debian:bookworm

RUN apt-get update \
    && apt-get install -y nginx openssl \
    && rm -fr /var/lib/apt/lists/*


COPY conf/tmp_nginx.conf /etc/nginx/nginx.conf

COPY tools/start.sh /start.sh

EXPOSE 443

ENTRYPOINT ["/bin/sh", "/start.sh"]
