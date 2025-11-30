# ---------------- Переменные среды ----------------
ARG APP_ENV
ARG DOCKER_PATH

# Используем официальный образ nginx как базовый
FROM nginx:1.29.3-alpine3.22
ARG APP_ENV
ARG DOCKER_PATH

RUN apk add --no-cache nginx

RUN apk add --no-cache bash

# Устанавливаем envsubst (часть gettext)
# Nginx в Alpine Linux не включает gettext, поэтому это правильно
RUN apk add --no-cache gettext

# Устанавливаем рабочую директорию
WORKDIR /var/www

# Копируем entrypoint и даем права на выполнение
# Entrypoint должен быть скопирован первым, чтобы изменения в нем не кэшировали последующие шаги
COPY ${DOCKER_PATH}/nginx/nginx.entrypoint.sh /usr/local/bin/nginx.entrypoint.sh
RUN chmod +x /usr/local/bin/nginx.entrypoint.sh

# Указываем правильный entrypoint-скрипт
ENTRYPOINT ["/usr/local/bin/nginx.entrypoint.sh"]

# Nginx слушает 80/443
EXPOSE 80 443