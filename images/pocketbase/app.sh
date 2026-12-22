#!/usr/bin/env sh
set -eu

# Переменные
PROJECT_NAME="pocketbase"
IMAGE_PREFIX="${IMAGE_PREFIX:-aligotr}"
IMAGE_VERSION="0.43.3"
PLATFORMS="${PLATFORMS:-linux/amd64,linux/arm64}"

#
build() {
  tag=$(printf '%s' "$IMAGE_VERSION" | cut -d. -f1-2)
  image="${IMAGE_PREFIX}/${PROJECT_NAME}"
  docker build --build-arg IMAGE_VERSION="${IMAGE_VERSION}" \
    -t "${image}:${tag}" \
    -t "${image}:latest" \
    "$@" .
}

#
default() {
  build
}

# Сборка и публикация из GitHub Actions
github() {
  build --platform "${PLATFORMS}" --push
}

# Вспомогательные функции
clean() {
  echo "ВНИМАНИЕ! Команда удалит не используемые docker-ресурсы:"
  echo "${clean_details}"
  prompt
  docker system prune --volumes --force
}

# Утилиты
prompt() {
  printf "Продолжить? [y/n] "
  read -r choice
  case "$choice" in
  [Yy]*) ;;
  *) exit 0 ;;
  esac
}

help() {
  cat <<EOF
────────────────────────────────────
                             O o
                                o
 ______   ______   ______  [O]__GK
|""""""|_|""""""|_|""""""|_|======}
'-0--0-'"'-0--0-'"'-0--0-'"'000--o\.
────────────────────────────────────
Проект: ${PROJECT_NAME}
Тип: docker
Версия: ${IMAGE_VERSION}
────────────────────────────────────
Собрать образ: ./app.sh
Собрать с версией: ./app.sh -v 0.42.1
Собрать для GitHub Actions: ./app.sh github
Удалить не используемые docker-ресурсы: ./app.sh clean
Справка: ./app.sh help
${clean_details}
────────────────────────────────────
EOF
}

clean_details=$(
  cat <<EOF
- Остановленные контейнеры;
- Неиспользуемые образы;
- Неиспользуемые тома;
- Неиспользуемые сети;
- Кэш сборки.
EOF
)

# Сопоставление: Аргумент-Функция
if [ $# -eq 0 ]; then
  default
fi

while [ $# -gt 0 ]; do
  case "$1" in
  -v)
    if [ -z "${2-}" ]; then
      echo "Текущая версия: ${IMAGE_VERSION}"
      echo "Для сборки с нужной версией используйте номер, вместе с аргументом, например: -v 0.42.1"
      exit 0
    fi
    IMAGE_VERSION="$2"
    echo "Версия сборки: ${IMAGE_VERSION}"
    default
    shift 2
    ;;
  github)
    github
    exit 0
    ;;
  clean|clear)
    clean
    exit 0
    ;;
  -h|--help|help)
    help
    exit 0
    ;;
  *)
    echo "────────────────────────────────────"
    echo "Неизвестный аргумент: $1"
    help
    exit 1
    ;;
  esac
done
