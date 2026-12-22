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

# Домашний каталог (кэш Go)
if [ -d "$HOME" ]; then
  if [ "$(stat -c '%u' "$HOME" 2>/dev/null || echo "$APP_UID")" != "$APP_UID" ]; then
    echo "⚠️ $HOME принадлежит не $APP_UID:$APP_GID - возможны проблемы с кэшем Go"
  fi
fi

echo "────────────────────────────────────"

# Пользовательские хуки
run_hooks

# Контейнер остаётся активным для ручного запуска команд
echo "🛠️  Режим окружения: приложение не запускается автоматически"
exec tail -f /dev/null
