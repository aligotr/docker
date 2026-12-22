# pocketbase

Образ для PocketBase на базе `alpine:3`.

При старте контейнера: настройка прав на каталог, выполнение хуков, запуск `pocketbase serve`.

## Состав

| Файл                   | Назначение                                                |
| ---------------------- | --------------------------------------------------------- |
| `Dockerfile`           | сборка образа                                             |
| `docker-entrypoint.sh` | точка входа: chown, хуки, запуск `pocketbase serve`       |
| `hooks.sh`             | библиотека запуска хуков                                  |
| `app.sh`               | сборка образа: `./app.sh`, `-v <версия>`, `clean`, `help` |
| `example/`             | пример `compose.yaml`                                     |
| `.dockerignore`        | исключения из контекста сборки                            |

## Сборка

```sh
./app.sh                  # aligotr/pocketbase:0.43 (IMAGE_VERSION=0.43.3)
./app.sh -v 0.42.1        # сборка с другой версией PocketBase
```

Тег образа: `major.minor` (`0.43`). Версия PocketBase: build-arg `IMAGE_VERSION`.
Бинарник: загрузка с `ganigeorgiev.com`, проверка по `checksums.txt`.

`WORKDIR` образа: `/pb` (`BASE_PATH`). Каталоги PocketBase: `/pb/pb_data`, `/pb/pb_migrations`, `/pb/pb_hooks`.

## docker-entrypoint

1. Вывод баннера (`APP_UID`, `APP_GID`).
2. Смена владельца `BASE_PATH` на `APP_UID:APP_GID` (только файлы с другим владельцем или группой; режим вывода: `APP_CHOWN_VERBOSE`).
3. Запуск хуков из `APP_HOOKS_DIR`.
4. Запуск основного процесса от `APP_UID:APP_GID` (порт 8090).

## Environment

| Переменная              | По умолчанию    | Назначение                                                          |
| ----------------------- | --------------- | ------------------------------------------------------------------- |
| `APP_UID`               | `1000`          | uid владельца файлов и процесса; обычно uid хоста                   |
| `APP_GID`               | `1000`          | gid владельца файлов и процесса                                     |
| `APP_HOOKS_DIR`         | `/hooks`        | каталог хуков                                                       |
| `APP_HOOKS_STRICT`      | `true`          | `true` - ошибка хука останавливает контейнер; `false` - продолжение |
| `APP_HOOKS_ROOT_STAGES` | пусто           | стадии хуков от root через пробел (пример: `"before after"`)        |
| `APP_CHOWN_VERBOSE`     | `false`         | `true` - вывод каждого файла при chown; `false` - только счётчик    |
| `TZ`                    | `Europe/Moscow` | часовой пояс                                                        |

Не для переопределения:

- `BASE_PATH` (`/pb`) - корень приложения; цель chown.
- `HOME` (`/home/app`) - домашний каталог пользователя образа.
- `HOOK_STAGE` - переменная хука в стадийном режиме (выставляет entrypoint).

## Хуки

- Скрипты `*.sh` из `APP_HOOKS_DIR`; порядок выполнения: лексикографический (`LC_ALL=C`), рекомендуется нумерация префиксами (`10-`, `20-`).
- Права по умолчанию: пользователь `APP_UID:APP_GID` (`su-exec`), рабочий каталог `BASE_PATH`.
- `*.root.sh` - запуск от root; `*.user.sh` - запуск от пользователя (приоритет над стадией).
- `APP_HOOKS_STRICT` - реакция на ненулевой код возврата.
- `hooks.sh` поддерживает стадийный режим (`before.d`, `after.d`, вызов `run_hooks before|after`); в pocketbase вызов без стадии - все `*.sh` из `APP_HOOKS_DIR`.
