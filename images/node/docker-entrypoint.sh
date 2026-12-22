#!/usr/bin/env sh
set -eu

# Библиотека пользовательских хуков (is_true, run_hooks)
. "$(dirname "$0")/hooks.sh"

cat <<EOF
────────────────────────────────────
                             O o
                                o
 ______   ______   ______  [O]__GK
|""""""|_|""""""|_|""""""|_|======}
'-0--0-'"'-0--0-'"'-0--0-'"'000--o\.
────────────────────────────────────
UID:  $APP_UID
GID:  $APP_GID
────────────────────────────────────
EOF

# Изменение владельца рабочей папки
case "$APP_HOOKS_DIR/" in
"${BASE_PATH%/}"/*)
  echo "⚠️ APP_HOOKS_DIR внутри BASE_PATH, chown может затронуть хуки: $APP_HOOKS_DIR"
  ;;
esac

if [ -d "$BASE_PATH" ]; then
  echo "📂 Проверка прав: $BASE_PATH"
  if is_true "${APP_CHOWN_VERBOSE:-false}"; then
    find "$BASE_PATH" \( ! -user "$APP_UID" -o ! -group "$APP_GID" \) -print \
      -exec chown "$APP_UID:$APP_GID" {} + | sed 's/^/chown: /'
  else
    changed=$(
      find "$BASE_PATH" \( ! -user "$APP_UID" -o ! -group "$APP_GID" \) -print \
        -exec chown "$APP_UID:$APP_GID" {} + | wc -l
    )
    if [ "$changed" -gt 0 ]; then
      echo "chown: исправлено файлов: $changed"
    fi
  fi
else
  echo "Путь не найден, пропускаем: $BASE_PATH"
fi

echo "────────────────────────────────────"

# Запуск основного процесса
export APP_RUN_DIR="${APP_RUN_DIR:-$BASE_PATH}"
# Приведение относительного пути к абсолютному
case "$APP_RUN_DIR" in
/*) ;;
*) APP_RUN_DIR="$(pwd)/$APP_RUN_DIR" ;;
esac
export APP_RUN_DIR

NODE_MODULES="$APP_RUN_DIR/node_modules"
PACKAGE_JSON="$APP_RUN_DIR/package.json"

if [ -f "$PACKAGE_JSON" ]; then
  echo "📦 Установка npm-пакетов"
  cd "$APP_RUN_DIR" && su-exec "$APP_UID:$APP_GID" npm install
  echo "────────────────────────────────────"
fi

# Пользовательские хуки
run_hooks

if [ -d "$NODE_MODULES" ] && [ -f "$PACKAGE_JSON" ]; then
  echo "🚀 Режим разработки: запуск dev-процесса (npm run dev)"
  cd "$APP_RUN_DIR" && exec su-exec "$APP_UID:$APP_GID" npm run dev

else
  echo "⚠️ Не найдены зависимости (node_modules/package.json) в: $APP_RUN_DIR"
  echo "   Контейнер останется активным для отладки..."
  exec tail -f /dev/null
fi
