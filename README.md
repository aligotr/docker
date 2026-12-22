# Docker

Набор Docker-образов для локальной разработки: Go, Node.js, PocketBase.

## Соглашения

- Версия инструмента: `IMAGE_VERSION` в `app.sh` (build-arg `IMAGE_VERSION`), префикс образа: `IMAGE_PREFIX` (по умолчанию `aligotr`).
- Переменные `APP_*` - пользовательские настройки рантайма (задаются в `environment`).
- `BASE_PATH`, `HOME`, `HOOK_STAGE` - внутренние, не для переопределения.
- Пользовательские shell-хуки: `APP_HOOKS_DIR` (по умолчанию `/hooks`), выполняются при старте контейнера.
- Подробности по каждому образу: `images/<name>/README.md`.
