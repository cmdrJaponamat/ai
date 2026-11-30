# Активация и деактивация очередей портала

Дата: 30.11.2026. Портал и Native API: `spb-wiki` (`10.78.3.149`).

## Задача и изменения

По запросу пользователя кнопки изменения состояния сделаны общими для очередей. `POST /api/service-desk/registry/:queueId/activate` переводит `draft` или `paused` в `active`; `POST /:queueId/deactivate` переводит `active` в `draft`. Доступ — только администратору. Черновик без бэкенда нельзя активировать, кроме `info` с собственным обработчиком. Архивные очереди не переключаются.

Native API получил внутренний административный метод `POST /v1/queues/:queueId/enable-intake`. Перед включением он проверяет публичную категорию, начальный и конечный статусы. Метод вызывается через нейтральный коннектор до изменения реестра. На портале новые заявки в черновик запрещены; существующие данные не удаляются. Чтение почты HESK/info управляется отдельными настройками и от кнопок не зависит.

PortalAL PR #21 объединён в `0533ca44644dfcbdb9b465aa4465f3abbf485b38`. На `spb-wiki` обновлён отдельный контейнер `service-desk-native-api-1`: старые `app.mjs` и `repository.mjs` сохранены в `/opt/service-desk-native/backup/lifecycle-20261130/`, прежний образ — `service-desk-native:before-lifecycle-20261130`.

## Проверка

- Локально: `npm run build`, `npm test` — 93 теста Vitest и 5 тестов Native API прошли; 2 теста PostgreSQL пропущены без тестовой БД.
- PR CI `46409410094`, main CI `46409740879`, staging `46409931698`, production `46410130903` успешны.
- Оба контейнера healthy, `/api/health` вернул `ok=true`.
- После выпуска состояния БД не менялись: `it=active/hesk`, `legal=active/hesk`, `info=draft/unbound`, `native_test=draft/native`.

## Откат и обслуживание

- Портал: вернуть предыдущий образ `portal-al:afbc09cb28db85fb173edcb3cb8e6233a380a124` через штатную процедуру deploy.
- Native API: восстановить два файла из `/opt/service-desk-native/backup/lifecycle-20261130/`, вернуть тег `service-desk-native:local` на образ `service-desk-native:before-lifecycle-20261130` и пересоздать сервис `api` из `/opt/service-desk-native/source/deploy/native/compose.yml` с `SERVICE_DESK_ROOT=/opt/service-desk-native`, `NATIVE_RUN_UID=1002`, `NATIVE_RUN_GID=1002`.
- При выпуске перезапускались контейнеры; relogin и перезагрузка ОС не нужны. Для новой версии интерфейса может понадобиться обновление страницы браузера.
