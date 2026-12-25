#!/bin/bash
set -e
CONF=/etc/wdtt
DTLS_PORT=${DTLS_PORT:-56000}
WG_PORT=${WG_PORT:-56001}
mkdir -p "$CONF" && chmod 700 "$CONF"

# Пароль: из env или сгенерированный один раз и сохранённый в volume
if [ -z "$WDTT_PASSWORD" ]; then
  [ -s "$CONF/owner-pass" ] || tr -dc 'A-Za-z0-9' </dev/urandom | head -c 16 > "$CONF/owner-pass"
  WDTT_PASSWORD=$(cat "$CONF/owner-pass")
fi

[ -n "$PUBLIC_IP" ] || PUBLIC_IP=$(curl -4 -s -m 5 https://api.ipify.org 2>/dev/null || true)
echo "=================================================="
echo " wdtt://${PUBLIC_IP:-<IP>}:${DTLS_PORT}:${WG_PORT}:9000:${WDTT_PASSWORD}:${VK_HASH:-<VK_HASH>}"
echo "=================================================="

ARGS=(-listen "0.0.0.0:${DTLS_PORT}" -wg-port "${WG_PORT}" -config-dir "$CONF"
      -password "$WDTT_PASSWORD" -dns "${WDTT_DNS:-8.8.8.8}")
[ -n "$TG_BOT_TOKEN" ] && ARGS+=(-bot-token "$TG_BOT_TOKEN")
[ -n "$TG_ADMIN_ID" ]  && ARGS+=(-admin "$TG_ADMIN_ID")
exec wdtt-server "${ARGS[@]}"
