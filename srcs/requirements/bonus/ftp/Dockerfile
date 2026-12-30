FROM debian:bookworm

RUN apt-get update \
    && apt-get install -y vsftpd \
    && rm -rf /var/lib/apt/lists/*

COPY conf/vsftpd.conf /etc/vsftpd.conf

COPY --chmod=755 tools/startup.sh /usr/local/bin/startup.sh

EXPOSE 21 61620-61630

ENTRYPOINT ["/usr/local/bin/startup.sh"]
