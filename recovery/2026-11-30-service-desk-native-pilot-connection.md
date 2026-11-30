# Подключение тестового портала к native Service Desk

Дата: 30.11.2026. Узел: `spb-wiki`, `10.78.3.149`.

## Задача и исходное состояние

После объединения ветки `refactor/service-desk-boundary` с `main` подключить портал к уже работающему native API, не переключая рабочие ИТ и Legal. Native API работает в `service-desk-sandbox-api-1` и использует только БД `service_desk_sandbox`; рабочий портал использует образ из `main`.

## Изменения

- В PortalAL коммит `fbf3ece` добавил отдельный Compose-проект `deploy/native-pilot/compose.yml` и инструкцию. Образ `portal-al:fbf3ece-native-pilot` собран из точного архива этого коммита.
- На сервере создан закрытый каталог `/opt/portal-al-native-pilot` с исходниками, `config/native.env` и копией закрытого ключа подписи. URL API указывает на контейнер в сети `service-desk-sandbox_default`; токен и ID ключа взяты из закрытого конфига sandbox API. Открытый ключ проверен по закрытому. Секреты в Git и вывод команд не попали; файлы имеют режим 0600, каталог 0700.
- Пилотный портал использует только `portal_al_stage`; миграции Service Desk доведены там до версии 10 (`010_native_backend.sql`). Рабочую `portal_al` не меняли.
- Compose-проект `portal-al-native-pilot` запущен отдельно от рабочего портала. Порт интерфейса опубликован только на `127.0.0.1:5182`. Новую очередь не создавали: по решению владельца она будет создана вручную для теста.

## Проверка

- `portal-al-native-pilot-portal-1` и `service-desk-sandbox-api-1` — `healthy`.
- `GET http://127.0.0.1:5182/api/health` вернул `ok=true`, режим `mock`; главная страница — HTTP 200.
- Внутри пилотного контейнера `createNativeAdapter().getCapabilities()` подписал запрос к API. Для ещё не созданной `pilotprobe` получен ожидаемый `not_found`; это подтверждает DNS, сеть, служебный токен и подпись. Карточки и очереди проверкой не создавались.
- Версия схемы `portal_al_stage` — 10. Рабочий `GET http://127.0.0.1:5180/api/health` вернул `ok=true`, режим `spnego`.

## Доступ и откат

С этого ПК: `ssh -L 5182:127.0.0.1:5182 a.kuznetsov@10.78.3.149`, затем `http://127.0.0.1:5182`. В тестовом портале mock-аутентификация, поэтому порт нельзя открывать наружу.

Остановка пилота без удаления БД:

```sh
PILOT_ROOT=/opt/portal-al-native-pilot PILOT_STAGE_ROOT=/opt/portal-al-staging \
PILOT_PORTAL_IMAGE=portal-al:fbf3ece-native-pilot \
PILOT_RUN_UID=$(id -u) PILOT_RUN_GID=$(id -g) \
docker compose -f /opt/portal-al-native-pilot/source/deploy/native-pilot/compose.yml down
```

Миграция 010 в тестовой БД остаётся; обратное изменение схемы не требуется для остановки. Для удаления каталога с секретами нужна отдельная проверка, что пилот остановлен. Рабочий контейнер не перезапускался; повторный вход и перезагрузка ОС не нужны. Следующий шаг — вручную создать тестовую очередь, настроить её группу доступа и проверить экран заявителя и исполнителя.
