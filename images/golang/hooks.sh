#!/usr/bin/env sh
# Библиотека пользовательских хуков (подключается через `.`).
#
# Режимы запуска:
#   run_hooks <stage>   -> $APP_HOOKS_DIR/<stage>.d/*.sh   (стадийный режим: before/after)
#   run_hooks           -> $APP_HOOKS_DIR/*.sh             (без стадий)
#
# Права запуска:
#   по умолчанию      - от пользователя APP_UID:APP_GID (через su-exec);
#   *.root.sh         - от root;
#   *.user.sh         - от пользователя (сильнее стадии);
#   APP_HOOKS_ROOT_STAGES - список стадий, целиком выполняемых от root.

export APP_HOOKS_DIR="${APP_HOOKS_DIR:-/hooks}"
# Приведение относительного пути к абсолютному
case "$APP_HOOKS_DIR" in
/*) ;;
*) APP_HOOKS_DIR="$(pwd)/$APP_HOOKS_DIR" ;;
esac
export APP_HOOKS_DIR
export APP_HOOKS_STRICT="${APP_HOOKS_STRICT:-true}"
export APP_HOOKS_ROOT_STAGES="${APP_HOOKS_ROOT_STAGES:-}"

is_true() {
  case "$1" in
  1 | true | TRUE | True | yes | YES | on | ON) return 0 ;;
  *) return 1 ;;
  esac
}

run_hooks() {
  hook_stage="${1-}"
  if [ -n "$hook_stage" ]; then
    hook_dir="$APP_HOOKS_DIR/$hook_stage.d"
  else
    hook_dir="$APP_HOOKS_DIR"
  fi
  hook_label="${hook_stage:-hooks}"
  hook_started=0

  [ -d "$hook_dir" ] || return 0

  old_lc_all="${LC_ALL-}"
  LC_ALL=C
  for hook_file in "$hook_dir"/*.sh; do
    [ -f "$hook_file" ] || continue

    hook_name="${hook_file##*/}"

    # Права запуска: сначала стадия, затем суффикс файла (сильнее)
    hook_as_root=0
    if [ -n "$hook_stage" ]; then
      case " $APP_HOOKS_ROOT_STAGES " in
      *" $hook_stage "*) hook_as_root=1 ;;
      esac
    fi
    case "$hook_name" in
    *.root.sh) hook_as_root=1 ;;
    *.user.sh) hook_as_root=0 ;;
    esac

    if [ "$hook_started" -eq 0 ]; then
      echo "🪝 Хуки [$hook_label]: $hook_dir"
      hook_started=1
    fi

    if [ "$hook_as_root" -eq 1 ]; then
      echo "▶ [$hook_label] $hook_name (root)"
    else
      echo "▶ [$hook_label] $hook_name (user $APP_UID:$APP_GID)"
    fi

    if [ -n "$hook_stage" ]; then
      export HOOK_STAGE="$hook_stage"
    fi

    set +e
    if [ "$hook_as_root" -eq 1 ]; then
      if [ -d "$BASE_PATH" ]; then
        (cd "$BASE_PATH" && sh "$hook_file")
      else
        sh "$hook_file"
      fi
    else
      if [ -d "$BASE_PATH" ]; then
        (cd "$BASE_PATH" && su-exec "$APP_UID:$APP_GID" sh "$hook_file")
      else
        su-exec "$APP_UID:$APP_GID" sh "$hook_file"
      fi
    fi
    hook_rc=$?
    set -e

    if [ "$hook_rc" -ne 0 ]; then
      if is_true "$APP_HOOKS_STRICT"; then
        echo "❌ [$hook_label] $hook_name: код $hook_rc"
        exit "$hook_rc"
      fi
      echo "⚠️ [$hook_label] $hook_name: код $hook_rc (APP_HOOKS_STRICT=false, продолжаем)"
    fi
  done
  if [ -n "$old_lc_all" ]; then
    LC_ALL="$old_lc_all"
  else
    unset LC_ALL
  fi

  if [ "$hook_started" -eq 1 ]; then
    echo "────────────────────────────────────"
  fi
}
