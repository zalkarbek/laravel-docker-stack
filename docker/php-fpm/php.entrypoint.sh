#!/usr/bin/env bash
set -euo pipefail

# В проде не чистим кеш, он уже подготовлен на этапе сборки
# В dev можно чистить кеши, если нужно
if [ "${APP_ENV}" != "prod" ] && [ "${APP_ENV}" != "production" ]; then
    php "${APP_PATH}/artisan" cache:clear --no-interaction || true
    php "${APP_PATH}/artisan" config:clear --no-interaction || true
    php "${APP_PATH}/artisan" route:clear --no-interaction || true
fi

# Запускаем supervisord как PID 1 — он поднимет php-fpm и воркеры
exec /usr/bin/supervisord -c /etc/supervisor/supervisord.conf