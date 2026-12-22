# Docker

Набор Docker-образов для локальной разработки: Go, Node.js, PocketBase.

## Соглашения

- Версия инструмента: build-arg `IMAGE_VERSION` (в `.env`: `APP_IMAGE_VERSION`), тег образа: `APP_IMAGE_TAG`.
- Переменные `APP_*` - пользовательские настройки рантайма (задаются в `environment`).
- `BASE_PATH`, `HOME`, `HOOK_STAGE` - внутренние, не для переопределения.
- Пользовательские shell-хуки: `APP_HOOKS_DIR` (по умолчанию `/hooks`), выполняются при старте контейнера.
- Подробности по каждому образу: `images/<name>/README.md`.
