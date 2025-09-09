#!/bin/bash
set -e

export PATH=/usr/local/bin:$PATH

PKDNS_DIR="/root/.pkdns"
LOG_FILE="$PKDNS_DIR/logs.txt"

mkdir -p "$PKDNS_DIR"
cd "$PKDNS_DIR"

# Publica zona
pkdns-cli publish >> "$LOG_FILE" 2>&1