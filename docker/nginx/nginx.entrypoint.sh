#!/usr/bin/env bash
set -euo pipefail

echo "Проверка конфигурации Nginx..."
nginx -t

echo "Запуск Nginx в foreground..."
exec nginx -g 'daemon off;'
