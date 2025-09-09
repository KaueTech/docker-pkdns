#!/bin/bash
set -e

PKDNS_DIR="/root/.pkdns"
SEED_FILE="$PKDNS_DIR/seed.txt"
ZONE_FILE="$PKDNS_DIR/pkarr.zone"
LOG_FILE="$PKDNS_DIR/logs.txt"

mkdir -p "$PKDNS_DIR"

# Gera seed se não existir
if [ ! -f "$SEED_FILE" ]; then
    echo "[pkdns] Nenhuma seed encontrada. Gerando nova..."
    pkdns-cli generate > "$SEED_FILE"
fi

# Cria crontab: roda a cada 5 min
echo "*/5 * * * * /usr/local/bin/update-zone.sh" > /etc/cron.d/pkdns-cron
chmod 0644 /etc/cron.d/pkdns-cron
crontab /etc/cron.d/pkdns-cron

# Inicia cron em foreground
echo "[pkdns] Iniciando cron..."
exec cron -f
