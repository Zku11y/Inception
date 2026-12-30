FROM debian:bookworm

RUN apt-get update \
    && apt-get install -y curl ca-certificates \
    && rm -rf /var/lib/apt/lists/*

RUN curl -fsSL https://github.com/portainer/portainer/releases/download/2.45.6/portainer-2.45.6-linux-amd64.tar.gz \
    | tar -xz -C /usr/local/bin
EXPOSE 9443

CMD ["/usr/local/bin/portainer/portainer", \
     "--assets", "/usr/local/bin/portainer", \
     "--data", "/data", \
     "--host", "unix:///var/run/docker.sock", \
     "--admin-password-file", "/run/secrets/portainer_password"]
