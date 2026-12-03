# PortalAL: самостоятельное закрытие заявки заявителем

Дата: 2026-12-03. Задача: одинаковая возможность закрыть собственную заявку в каждой заявочной очереди.

## План и откат до изменения Native API

- Код: PortalAL PR #41, ветка `fix/native-requester-close-20261203`.
- Native API на spb-wiki: сохранить `/opt/service-desk-native/source/native-service-desk/commands.mjs` в `/opt/service-desk-native/backup/requester-close-20261203/`, текущий образ `service-desk-native:local` пометить `service-desk-native:before-requester-close-20261203`.
- После сборки и пересоздания только контейнера `service-desk-native-api-1` проверить health. Портал выпускается штатным CI/staging/deploy после merge PR.
- Откат API: вернуть резервный `commands.mjs`, пометить `service-desk-native:before-requester-close-20261203` как `service-desk-native:local`, выполнить `SERVICE_DESK_ROOT=/opt/service-desk-native NATIVE_RUN_UID=1002 NATIVE_RUN_GID=1002 docker compose -f /opt/service-desk-native/source/deploy/native/compose.yml up -d --no-build --wait api` на spb-wiki.
- Откат портала: revert PR #41 и дождаться штатного CI/staging/deploy либо развернуть предыдущий образ портала. Изменений схемы БД нет. Повторный вход и перезагрузка ВМ не требуются; контейнеры API/портала заменяются.

## Проверка до рабочего выпуска

- Локальные `npm run build`, `npm test` и целевой тест маршрута прошли.
- Интеграционный тест Native API с изменённым `commands.mjs` прошёл на изолированной `service_desk_sandbox`; он проверил закрытие собственной, отказ для чужой и уже закрытой заявки.
- PR CI прошёл.

## Итог

- PR #41 объединён в `b82e4a5eea8e060cefb23df8ba907ce85826a25d`. PR CI, main CI, staging integration и production deploy прошли.
- Рабочий Native API на spb-wiki пересобран после замены только `commands.mjs`; контейнер `service-desk-native-api-1` healthy. Контрольная сумма файла в контейнере: `115cd3ee664ac8e1fbec53d85f824fbba460221a0b5cb86417d2522ebeb5d0c8`.
- Портал работает с образом `portal-al:b82e4a5eea8e060cefb23df8ba907ce85826a25d`, health `healthy`.
- Проверка Native API на `service_desk_sandbox` прошла в отдельном временном образе с новым кодом; тест подтвердил закрытие собственной заявки без настроенного перехода и отказ для чужой и уже закрытой. Первая попытка подменить код в работающем sandbox-контейнере не изменила его: корневая ФС read-only. Временный тестовый образ и файлы удалены.
- Настройки переходов `native_test` не менялись. Код сам выбирает конечный статус; та же операция будет работать для будущих Native-очередей после их активации.
- В браузере под ролью заявителя после выпуска ещё не проверено; серверные проверки и интеграционный тест прошли. Схема БД и данные существующих заявок не менялись.
