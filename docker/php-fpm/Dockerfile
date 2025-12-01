# Текущий режим приложения: dev или prod
ARG APP_ENV

# Путь к директории с Docker-конфигурациями и сервисами (nginx, php, postgres и др.)
ARG HOST_DOCKER_DIR

# Путь к исходному коду проекта на хостовой машине (например: ./app/backend)
ARG HOST_BACKEND_DIR

# Имя папки проекта внутри контейнера (например: /var/www/laraapp)
ARG CONTAINER_BACKEND_DIR

FROM php:8.4-fpm-alpine3.22
ARG APP_ENV
ARG HOST_DOCKER_DIR
ARG HOST_BACKEND_DIR
ARG CONTAINER_BACKEND_DIR

# Передаём режим приложения в окружение контейнера
ENV APP_ENV=${APP_ENV}

# Устанавливаем рабочую директорию внутри контейнера
WORKDIR ${CONTAINER_BACKEND_DIR}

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
COPY ${HOST_BACKEND_DIR}/composer.json ${HOST_BACKEND_DIR}/composer.lock ./

# --- Установка PHP-зависимостей ---
RUN composer install --no-dev --no-interaction --prefer-dist --optimize-autoloader --no-progress

# --- Копируем проект ---
COPY ${HOST_BACKEND_DIR}/ ./

# --- Установка Node зависимостей и сборка фронтенда ---
RUN npm ci --silent && npm run build

# --- Создание доп. папок ---
RUN mkdir -p ./bootstrap/cache
RUN mkdir -p ./storage

# --- Сборка кешей Laravel ---
RUN php artisan config:cache && \
    php artisan route:cache

# Копируем entrypoint скрипт и делаем его исполняемым
COPY ${HOST_DOCKER_DIR}/php-fpm/php.entrypoint.sh /usr/local/bin/php.entrypoint.sh
RUN chmod +x /usr/local/bin/php.entrypoint.sh

# Устанавливаем рабочую директорию (повтор для ясности в runtime)
WORKDIR ${CONTAINER_BACKEND_DIR}

# Открываем порт для php-fpm (для связки с nginx)
EXPOSE 9000

# ENTRYPOINT запускает подготовительные шаги
ENTRYPOINT ["/usr/local/bin/php.entrypoint.sh"]
