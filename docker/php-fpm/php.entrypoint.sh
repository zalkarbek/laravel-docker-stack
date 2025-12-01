#!/usr/bin/env bash
set -euo pipefail

# Запускаем supervisord как PID 1 — он поднимет php-fpm и воркеры
exec /usr/bin/supervisord -c /etc/supervisor/supervisord.conf