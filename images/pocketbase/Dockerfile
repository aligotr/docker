FROM alpine:3

ARG IMAGE_VERSION=0.43.3

# Метки
LABEL project-name="pocketbase"
LABEL maintainer="Aligotr"
LABEL version="${IMAGE_VERSION}"

# Переменные
ENV \
  TZ="Europe/Moscow" \
  APP_UID=1000 \
  APP_GID=1000 \
  HOME="/home/app" \
  BASE_PATH="/pb" \
  APP_HOOKS_DIR="/hooks" \
  APP_HOOKS_STRICT="true"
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
      unzip \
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
    chown -R "$APP_UID:$APP_GID" "/home/app"

##########      Настройка основного приложения      ##########
#
ARG TARGETARCH
RUN \
  echo "--- Загрузка PocketBase v${IMAGE_VERSION} ---" && \
    arch="${TARGETARCH:-$(uname -m)}" && \
    case "$arch" in \
      amd64 | x86_64) arch=amd64 ;; \
      arm64 | aarch64) arch=arm64 ;; \
      arm | armv7 | armv7l) arch=armv7 ;; \
      ppc64le) arch=ppc64le ;; \
      s390x) arch=s390x ;; \
      *) echo "Неподдерживаемая архитектура: $arch"; exit 1 ;; \
    esac && \
    url="https://ganigeorgiev.com/meta/pocketbase/pocketbase/download/v${IMAGE_VERSION}" && \
    zip="pocketbase_${IMAGE_VERSION}_linux_${arch}.zip" && \
    curl -fsSL -o "/tmp/${zip}" "${url}/${zip}" && \
    curl -fsSL -o /tmp/checksums.txt "${url}/checksums.txt" && \
    (cd /tmp && grep " ${zip}\$" checksums.txt | sha256sum -c -) && \
    unzip -q "/tmp/${zip}" -d "$BASE_PATH" && \
    rm -f "/tmp/${zip}" /tmp/checksums.txt && \
    chmod +x "$BASE_PATH/pocketbase" && \
    mkdir -p \
      "$BASE_PATH/pb_data" \
      "$BASE_PATH/pb_migrations" \
      "$BASE_PATH/pb_hooks" && \
    chown -R \
      "$APP_UID:$APP_GID" \
      "$BASE_PATH" && \
  echo "--- Очистка системы ---" && \
    rm -rf \
      /tmp/* \
      /var/cache/apk/*

##########   Настройка и запуск основного процесса   #########
#
EXPOSE 8090/tcp

COPY --chmod=755 ./docker-entrypoint.sh /docker-entrypoint.sh
COPY --chmod=644 ./hooks.sh /hooks.sh
ENTRYPOINT ["/docker-entrypoint.sh"]
CMD ["/pb/pocketbase", "serve", "--http=0.0.0.0:8090"]
