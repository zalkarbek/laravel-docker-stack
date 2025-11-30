# Текущий режим приложения: dev или prod
ARG APP_ENV

# Имя папки проекта внутри контейнера (например: /var/www/laraapp)
ARG APP_PATH

# Путь к исходному коду проекта на хостовой машине (например: ./src)
ARG SOURCE_PATH

# Путь к директории с Docker-конфигурациями и сервисами (nginx, php, postgres и др.)
ARG DOCKER_PATH

FROM php:8.4-fpm-alpine3.22
ARG APP_ENV
ARG APP_PATH
ARG SOURCE_PATH
ARG DOCKER_PATH

# Передаём режим приложения в окружение контейнера
ENV APP_ENV=${APP_ENV}
ENV APP_PATH=${APP_PATH}

# Устанавливаем рабочую директорию внутри контейнера
WORKDIR ${APP_PATH}

# Устанавливаем системные зависимости, PHP-расширения и инструменты
RUN set -eux; \
    apk add --no-cache --virtual .build-deps \
        build-base autoconf libpng-dev libjpeg-turbo-dev libwebp-dev freetype-dev \
        zlib-dev libzip-dev icu-dev oniguruma-dev postgresql-dev $PHPIZE_DEPS; \
    \
    apk add --no-cache \
        bash curl ca-certificates git supervisor gettext \
        libpng libjpeg-turbo libwebp freetype zlib libzip icu-libs postgresql-libs; \
    \
    docker-php-ext-configure gd --with-jpeg --with-webp --with-freetype; \
    docker-php-ext-install -j"$(getconf _NPROCESSORS_ONLN)" \
        pdo_mysql pdo_pgsql intl mbstring zip bcmath opcache gd pcntl; \
    \
    pecl install redis && docker-php-ext-enable redis; \
    \
    apk del .build-deps; \
    rm -rf /var/cache/apk/* /tmp/* /var/tmp/*

# Устанавливаем Node.js
RUN apk add --no-cache nodejs npm

# Установка Composer
RUN curl -sS https://getcomposer.org/installer | php -- --install-dir=/usr/bin --filename=composer

# --- Копируем только composer файлы для кэширования ---
COPY ${SOURCE_PATH}/composer.json ${SOURCE_PATH}/composer.lock ./

# --- Установка PHP-зависимостей ---
RUN composer install --no-dev --no-interaction --prefer-dist --optimize-autoloader --no-progress

# --- Копируем проект ---
COPY ${SOURCE_PATH}/ ./

# --- Установка Node зависимостей и сборка фронтенда ---
RUN npm ci --silent && npm run build

# --- Создание доп. папок ---
RUN mkdir -p ./bootstrap/cache
RUN mkdir -p ./storage

# --- Сборка кешей Laravel ---
RUN if [ "$APP_ENV" = "prod" ] || [ "$APP_ENV" = "production" ]; then \
        php artisan config:cache && \
        php artisan route:cache; \
    fi

# Копируем entrypoint скрипт и делаем его исполняемым
COPY ${DOCKER_PATH}/php-fpm/php.entrypoint.sh /usr/local/bin/php.entrypoint.sh
RUN chmod +x /usr/local/bin/php.entrypoint.sh

# Устанавливаем рабочую директорию (повтор для ясности в runtime)
WORKDIR ${APP_PATH}

# Открываем порт для php-fpm (для связки с nginx)
EXPOSE 9000

# ENTRYPOINT запускает подготовительные шаги
ENTRYPOINT ["/usr/local/bin/php.entrypoint.sh"]
