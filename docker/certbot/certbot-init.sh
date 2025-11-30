#!/bin/bash
set -e

trap 'echo "Received termination signal, exiting..."; exit 0' TERM INT

# Основные переменные
EMAIL="${CERTBOT_EMAIL}"
WEBROOT="${CERTBOT_WEBROOT:-/var/www/certbot}"
LE_PATH="/etc/letsencrypt"

# Домены для сертификата (можно добавить поддомены)
DOMAINS_LIST=(
  "${APP_DOMAIN}"
  "www.${APP_DOMAIN}"
  "grafana.${APP_DOMAIN}"   # <- добавляем поддомен Grafana
)

# Формируем аргументы для certbot
DOMAINS_ARGS=""
for DOMAIN in "${DOMAINS_LIST[@]}"; do
  DOMAINS_ARGS="$DOMAINS_ARGS -d $DOMAIN"
done

# Проверяем, есть ли уже сертификат для основного домена
if [ ! -d "$LE_PATH/live/${APP_DOMAIN}" ]; then
  echo "=== Получаем новый сертификат для: ${DOMAINS_LIST[*]} ==="
  certbot certonly --webroot \
    --webroot-path="$WEBROOT" \
    $DOMAINS_ARGS \
    --email "$EMAIL" \
    --agree-tos \
    --no-eff-email
else
  echo "=== Сертификат уже есть, обновляем ==="
  certbot renew
fi
