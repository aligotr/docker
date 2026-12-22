ARG IMAGE_VERSION=lts
FROM node:${IMAGE_VERSION}-alpine

# Метки
LABEL project-name="node"
LABEL maintainer="Aligotr"

# Переменные
ENV \
  TZ="Europe/Moscow" \
  APP_UID=1000 \
  APP_GID=1000 \
  BASE_PATH="/srv/app" \
  APP_HOOKS_DIR="/hooks" \
  APP_HOOKS_STRICT="true"
WORKDIR "$BASE_PATH"

##########      Настройка основного приложения      ##########
#
ENV APP_RUN_DIR="$BASE_PATH"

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
  echo "--- Создание базовых каталогов контейнера ---" && \
    mkdir -p \
      "$BASE_PATH" && \
    chown -R \
      "$APP_UID:$APP_GID" \
      "$BASE_PATH" && \
  echo "--- Очистка системы ---" && \
    rm -rf \
      /tmp/* \
      /var/cache/apk/*

##########   Настройка и запуск основного процесса   #########
#
COPY --chmod=755 ./docker-entrypoint.sh /docker-entrypoint.sh
COPY --chmod=644 ./hooks.sh /hooks.sh
ENTRYPOINT ["/docker-entrypoint.sh"]
