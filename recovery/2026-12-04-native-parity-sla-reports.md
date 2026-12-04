# Native Service Desk: оценки, автоназначение, SLA и отчёты

Дата: 04.12.2026. Проект PortalAL, PR #49, коммит `baf0cbc`.

## Область и порядок

- Добавочная миграция `008_sla_targets.sql` создаёт только `service_desk.ticket_sla_targets`. Рабочие HESK БД ИТ/Legal, корреспонденция и привязка очередей не меняются.
- Сначала дамп рабочей `service_desk` и миграция 008 на сервере БД `10.78.3.2`; затем обновление Native API на `10.78.3.149`; после CI и staging — выпуск портала.
- Существующие заявки `native_test` не получают выдуманного срока SLA. Новые заявки фиксируют срок по действующему нормативу категории.

## Проверки до выпуска

- На `service_desk_sandbox` сделан дамп `/var/backups/service-desk/service_desk_sandbox_pre_008_20261204.dump` на сервере БД. Миграция 008 применена.
- Интеграционные тесты в отдельном контейнере sandbox прошли: SMTP/IMAP, запись, права, SLA, оценки, автоназначение, сортировка, отчёт. После теста в sandbox 0 очередей, 0 заявок и 0 сроков SLA.
- Локально `npm test -- --run` и `npm run build` прошли. CI PR #49 прошёл; PR объединён с `main` коммитом `c5899624fb4cdc0ff721bd06a2fd2ade43f1ada2`.

## Рабочее применение

- Дамп рабочей БД: `/var/backups/service-desk/service_desk_pre_008_20261204.dump` на `10.78.3.2`, PostgreSQL custom format, 895827 байт, права `0600` под `postgres`; каталог доступен только `postgres`.
- Миграция 008 применена к `service_desk` с `ON_ERROR_STOP=1`, завершилась `COMMIT`. Таблица пока содержит 0 строк; существующие четыре заявки `native_test` не менялись.
- Предыдущий образ API сохранён тегом `service-desk-native:pre-parity-20261204` (`sha256:331add6ea6164c0a7cf7034d26f80b03bb5f6f6ab1c59588c9f68925182dd61d`); исходники сохранены в `/opt/service-desk-native/backup/source-before-parity-20261204`.
- Рабочий API обновлён до `sha256:eecb05264846d71270bb33ce553fea0365061952b3888940b591257a79491d65`, контейнер healthy, `/health` HTTP 200. ИТ и Legal по-прежнему HESK.
- CI `main` для `c589962` и staging integration прошли; production deploy прошёл. Портал работает на `portal-al:c5899624fb4cdc0ff721bd06a2fd2ade43f1ada2`, контейнер healthy, `/api/health` HTTP 200.
- Отображение фактического SLA в общей карточке исполнителя выпущено отдельным PR #50 (`3182dd7`, merge `afbe64096b04b3e1126b278ae7e14bc366d67c2e`). CI, staging integration и production deploy прошли. Портал работает на `portal-al:afbe64096b04b3e1126b278ae7e14bc366d67c2e`, контейнер healthy, `/api/health` HTTP 200; Native API healthy. Ручная проверка в браузере под исполнителем ещё не проводилась.

## Возврат

- Если новый Native API не работает, вернуть исходники из `/opt/service-desk-native/backup/source-before-parity-20261204`, выполнить `docker tag service-desk-native:pre-parity-20261204 service-desk-native:local`, затем `SERVICE_DESK_ROOT=/opt/service-desk-native NATIVE_RUN_UID=1002 NATIVE_RUN_GID=1002 docker compose -f /opt/service-desk-native/source/deploy/native/compose.yml up -d --no-build --force-recreate api`. Миграцию 008 можно оставить: старый код её не использует.
- Для возврата только отображения SLA вернуть `portal-al:c5899624fb4cdc0ff721bd06a2fd2ade43f1ada2` в `/opt/portal-al/.env` и выполнить `docker compose up -d --no-build portal` из `/opt/portal-al`. Для возврата всего выпуска PR #49 вернуть `portal-al:c797bebc5337ce59e28cdf3143118697d0cfd435` тем же способом.
- Восстановление всей БД из дампа допускается только после остановки записей и проверки дельты; иначе потеряются новые заявки. Новая миграция данных не удаляет.
- Перезагрузка ОС и повторный вход пользователей не требуются; обновление контейнеров вызывает краткий перезапуск соответствующего сервиса.
