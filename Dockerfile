# syntax=docker/dockerfile:1.5
FROM --platform=$BUILDPLATFORM ubuntu:24.04

# Argumentos para multiplataforma
ARG TARGETPLATFORM
ARG PKDNS_VERSION=v0.7.1

RUN apt-get update && \
    apt-get install -y wget tar cron curl && \
    rm -rf /var/lib/apt/lists/*

# Define nome do arquivo de acordo com arquitetura
RUN set -eux; \
    case "$TARGETPLATFORM" in \
        "linux/amd64") PKDNS_FILE_NAME="pkdns-${PKDNS_VERSION}-linux-amd64" ;; \
        "linux/arm64") PKDNS_FILE_NAME="pkdns-${PKDNS_VERSION}-linux-arm64" ;; \
        *) echo "Unsupported platform $TARGETPLATFORM" >&2; exit 1 ;; \
    esac; \
    wget "https://github.com/pubky/pkdns/releases/download/${PKDNS_VERSION}/${PKDNS_FILE_NAME}.tar.gz"; \
    tar -xzf "${PKDNS_FILE_NAME}.tar.gz"; \
    mv "./${PKDNS_FILE_NAME}/pkdns-cli" /usr/local/bin/; \
    rm -rf "${PKDNS_FILE_NAME}"*

WORKDIR /root/.pkdns

# Copia scripts
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

COPY publish-zone.sh /usr/local/bin/publish-zone.sh
RUN chmod +x /usr/local/bin/publish-zone.sh

COPY update-zone.sh /usr/local/bin/update-zone.sh
RUN chmod +x /usr/local/bin/update-zone.sh

ENTRYPOINT ["/entrypoint.sh"]
