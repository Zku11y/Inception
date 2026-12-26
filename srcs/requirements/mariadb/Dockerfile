FROM debian:bookworm

RUN apt-get update \
    && apt-get install -y mariadb-server \
    && rm -fr /var/lib/apt/lists/*

COPY conf/mariadb.cnf /etc/mysql/mariadb.conf.d/999-inception.cnf

COPY --chmod=755 tools/startup.sh /usr/local/bin/

EXPOSE 3306

ENTRYPOINT ["/bin/sh", "/usr/local/bin/startup.sh"]
