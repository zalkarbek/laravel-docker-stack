# Переменные среды
ARG APP_ENV
ARG HOST_DOCKER_DIR
ARG CONTAINER_BACKEND_DIR

FROM php:8.4
ARG APP_ENV
ARG HOST_DOCKER_DIR
ARG CONTAINER_BACKEND_DIR

ENV APP_ENV=${APP_ENV}
ENV CONTAINER_BACKEND_DIR=${CONTAINER_BACKEND_DIR}

WORKDIR ${CONTAINER_BACKEND_DIR}

# Устанавливаем системные зависимости, PHP-расширения и инструменты
RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
        git curl wget unzip bash gnupg ca-certificates \
        libpng-dev libjpeg-dev libwebp-dev libfreetype6-dev \
        libicu-dev libzip-dev libonig-dev libpq-dev \
        build-essential autoconf pkg-config procps; \
    \
    docker-php-ext-configure gd --with-jpeg --with-webp --with-freetype; \
    docker-php-ext-install -j"$(nproc)" \
        pdo_mysql pdo_pgsql intl mbstring zip bcmath opcache gd pcntl; \
    \
    pecl install redis && docker-php-ext-enable redis; \
    \
    rm -rf /var/lib/apt/lists/*

# Устанавливаем Node.js LTS (например, Node 22)
RUN curl -fsSL https://deb.nodesource.com/setup_22.x | bash - \
    && apt-get install -y nodejs \
    && node -v \
    && npm -v

# Устанавливаем Composer
RUN curl -sS https://getcomposer.org/installer | php -- --install-dir=/usr/local/bin --filename=composer

# Создаём директории для Laravel
RUN mkdir -p ./bootstrap/cache \
    && mkdir -p ./storage

# Копируем entrypoint скрипт и делаем его исполняемым
COPY ${HOST_DOCKER_DIR}/php-dev/php.entrypoint.sh /usr/local/bin/php.entrypoint.sh
RUN chmod +x /usr/local/bin/php.entrypoint.sh

WORKDIR ${CONTAINER_BACKEND_DIR}

EXPOSE 9000

ENTRYPOINT ["/usr/local/bin/php.entrypoint.sh"]
