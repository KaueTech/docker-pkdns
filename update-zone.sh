#!/bin/bash
set -e

PKDNS_DIR="/root/.pkdns"
ZONE_FILE="$PKDNS_DIR/pkarr.zone"
LOG_FILE="$PKDNS_DIR/logs.txt"

mkdir -p "$PKDNS_DIR"
cd "$PKDNS_DIR"

if [ -n "$PKDNS_IP" ]; then
    NEWIP="$PKDNS_IP"
else
    NEWIP=$(curl -s --max-time 10 ifconfig.me || echo "")
    if [ -z "$NEWIP" ]; then
        echo "[pkdns] Erro ao obter IP público" >> "$LOG_FILE"
        exit 0
    fi
fi

# IP antigo do zone (se existir)
OLDIP=$(grep -oE '[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+' "$ZONE_FILE" 2>/dev/null || echo "")

# Se for fixo via PKDNS_IP, sempre sobrescreve o zone
# Se não, só atualiza se mudou
if [ -n "$PKDNS_IP" ]; then
    echo "[pkdns] Usando IP fixo $NEWIP definido em PKDNS_IP" >> "$LOG_FILE"
    echo "@ IN A $NEWIP" > "$ZONE_FILE"
else
    if [ "$NEWIP" != "$OLDIP" ]; then
        echo "[pkdns] IP mudou de $OLDIP para $NEWIP, atualizando zone..." >> "$LOG_FILE"
        echo "@ IN A $NEWIP" > "$ZONE_FILE"
    fi
fi

# Publica zona
/usr/local/bin/pkdns-cli publish >> "$LOG_FILE" 2>&1
