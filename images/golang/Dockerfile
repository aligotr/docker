ARG IMAGE_VERSION=1.27
FROM golang:${IMAGE_VERSION}-alpine

# Метки
LABEL project-name="golang"
LABEL maintainer="Aligotr"

# Переменные
ENV \
  TZ="Europe/Moscow" \
  APP_UID=1000 \
  APP_GID=1000 \
  HOME="/home/app" \
  BASE_PATH="/srv/app" \
  APP_HOOKS_DIR="/hooks" \
  APP_HOOKS_STRICT="true" \
  GOTELEMETRY="off"
WORKDIR "$BASE_PATH"

##########      Настройка системы      ##########
#
RUN \
  echo "--- Установка зависимостей и дополнительных программ ---" && \
    apk add --no-cache \
      bash \
      tzdata \
      su-exec \
      nano \
      libc6-compat \
      unzip \
      make \
      git \
      curl \
      ca-certificates && \
  echo "--- Очистка системы ---" && \
    rm -rf \
      /tmp/* \
      /var/cache/apk/*

##########      Настройка пользователя      ##########
#
RUN \
  echo "--- Создание пользователя ---" && \
    addgroup -g "$APP_GID" app && \
    adduser -D -u "$APP_UID" -G app -h "/home/app" -s /bin/sh app && \
    mkdir -p "$BASE_PATH" && \
    chown -R "$APP_UID:$APP_GID" \
      "$BASE_PATH" \
      "/home/app"

##########   Настройка и запуск основного процесса   #########
#
COPY --chmod=755 ./docker-entrypoint.sh /docker-entrypoint.sh
COPY --chmod=644 ./hooks.sh /hooks.sh
ENTRYPOINT ["/docker-entrypoint.sh"]
