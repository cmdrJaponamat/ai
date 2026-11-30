# Подключение рабочего портала к native Service Desk

Дата: 30.11.2026. Портал `spb-wiki` (`10.78.3.149`), PostgreSQL `10.78.3.2`.

## Причина и исходное состояние

Первоначально портал был подключён только в отдельном тестовом контейнере. Пользователь уточнил, что требуется подключить **действующий портал** к отдельному рабочему API и БД; ИТ и Legal пока остаются на HESK. До работы у рабочего портала был образ `portal-al:2cb2afb...`, а БД `service_desk` не существовала.

## Что сделано

- На сервере БД создана отдельная пустая `service_desk` из `template0`. Применены `001_initial.sql`, `002_stored_files.sql`, `003_api_runtime.sql` из проектных миграций; 34 таблицы в схеме `service_desk`. Создана роль `service_desk_api` с доступом только к этой БД и её схеме; у `PUBLIC` отозван `CONNECT`. Очередей и заявок — 0.
- На сервере портала развёрнут отдельный Compose-проект `/opt/service-desk-native/source/deploy/native/compose.yml`. API работает в `service-desk-native-api-1`, только в Docker-сети `portal-al_default`, без публикации порта на хосте/nginx. Секреты находятся в закрытых файлах `/opt/service-desk-native/config/native.env` и `/opt/service-desk-native/secrets/`, ключ портала — в `/opt/portal-al/runtime/service-desk/actor-private.pem` (0600). Перед изменением `.env` сохранён `/opt/portal-al/.env.before-native-20261130` (0600).
- На сервере БД установлены `service-desk-db-backup.service/timer` и `/usr/local/sbin/backup-service-desk-db`. Ежедневный запуск около 04:05 MSK с хранением 14 дней. Первый архив создан в `/var/backups/service-desk/`, `pg_restore -l` прошёл.
- PortalAL PR #19 объединён с `main` в коммит `7547e6af0c386328aa6fe06d74e6363b47e116bf`. CI `46390106842`, автоматический staging `46390372342`, production `46390648169` завершились успешно. В рабочей `portal_al` применена миграция Service Desk 010. Рабочий контейнер `portal-al` теперь использует образ `portal-al:7547e6af...`.
- Временный портал native-пилота на `127.0.0.1:5182` остановлен; его тестовые БД и каталог оставлены для дальнейшей разработки.

## Проверка

- `portal-al` и `service-desk-native-api-1` — `healthy`; рабочий `/api/health` возвращает `ok=true`, `authMode=spnego`.
- Подписанный вызов через native-адаптер **из рабочего контейнера** получил ожидаемый `not_found` для несуществующей очереди: служебный токен, ключ, DNS, сеть и БД API работают. Очередь проверкой не создавалась.
- В `portal_al`: версия схемы 10; `it` и `legal` — `connector_kind=hesk`, `state=active`; `info` — `unbound` в реестре Service Desk и продолжает отдельный коннектор корреспонденции. Оба HESK bridge ответили `available=true`, версия 3.4.6.
- Staging проверил синтетические ИТ и Legal: чтение, назначение, ответ с вложением, параллельное закрытие, ровно одно уведомление на действие. Рабочую заявку не меняли.

## Откат и дальнейшая работа

Если портал нужно вернуть на прежний образ, использовать существующий образ `portal-al:2cb2afb74a61d68bea39aacf67c1b4eabbdbdff7`, прежний `/opt/portal-al/.env.before-native-20261130` и прежний `compose.yml` без mount ключа. Миграцию 010 (расширение допустимых видов бэкенда) и пустую БД можно оставить. API останавливается отдельно командой `SERVICE_DESK_ROOT=/opt/service-desk-native NATIVE_RUN_UID=1002 NATIVE_RUN_GID=1002 docker compose -f /opt/service-desk-native/source/deploy/native/compose.yml down`. Не удалять БД, пока не проверено отсутствие нужных данных. Перезапускался только контейнер портала; повторный вход и перезагрузка ОС не требуются.

Следующий этап — создавать новую очередь через интерфейс и проверять её функциональность. Перенос ИТ/Legal на native требует отдельного тестирования и импорта.
