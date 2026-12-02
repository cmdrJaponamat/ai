# PortalAL: переписка заявок в виде диалога

Дата: 02.12.2026. Сервис: PortalAL и Native Service Desk на spb-wiki; БД `service_desk` на spb-db.

## Изменено

- PortalAL PR #39, merge `dccedf270c7be5aefda9ee0d6aaf0e0a05401e88`: в карточке заявителя его сообщения справа, ответы исполнителя слева; в карточке исполнителя стороны поменяны. Для пузырей применены синий `#2F5FA8` и зелёный `#35AA92` из `BRAND_REFERENCE.md` с адаптацией к тёмной теме и узкому экрану.
- Native API сохраняет `author_role` для новых сообщений, ответов и принятых по IMAP писем, отдаёт `authorKind` через коннектор. Миграция `007_message_author_role.sql` добавила столбец и классифицировала старые сообщения. Когда старое сообщение написал пользователь, который одновременно был заявителем и исполнителем, а уведомление не отправлялось, роль невозможно восстановить однозначно: миграция относит такую запись к заявителю.
- Резерв рабочей БД до миграции: `/var/backups/service-desk-native/service_desk_before_chat_2026-12-02.dump` на spb-db (каталог pg_restore проверен, 893797 байт). Резерв sandbox: `/var/backups/service-desk-native/service_desk_sandbox_before_chat_2026-12-02.dump`.
- Исходные модули Native API сохранены в `/opt/service-desk-native/backup/chat-20261202/` на spb-wiki; предыдущий образ помечен `service-desk-native:before-chat-20261202`. Рабочий образ Native API пересобран, контейнер перезапущен.

## Проверка

- Миграция дважды проверена на `service_desk_sandbox`, два PostgreSQL интеграционных теста прошли на sandbox. Локально прошли 99 Vitest и 11 Node tests (три DB tests пропущены без локальной БД), сборка портала прошла.
- CI ветки и main, staging integration, production deploy PR #39 завершились успешно.
- Контейнеры `portal-al` и `service-desk-native-api-1` healthy. Портал работает на образе `portal-al:dccedf270c7be5aefda9ee0d6aaf0e0a05401e88`.
- На заявке `SD-202612-0004` роли четырёх записей в БД: заявитель, исполнитель, исполнитель, заявитель. Через работающий коннектор портала проверены три ответа: `operator`, `operator`, `requester`. Визуальный просмотр в браузере пользователя ещё не подтверждён.

## Возврат

- Портал: вернуть предыдущий образ через workflow развёртывания либо откатить PR #39 и повторить CI/deploy.
- Native API: `docker tag service-desk-native:before-chat-20261202 service-desk-native:local`; восстановить `commands.mjs`, `mail-inbound.mjs`, `repository.mjs` из `/opt/service-desk-native/backup/chat-20261202/`; пересоздать только API через `SERVICE_DESK_ROOT=/opt/service-desk-native NATIVE_RUN_UID=1002 NATIVE_RUN_GID=1002 docker compose -f /opt/service-desk-native/source/deploy/native/compose.yml up -d --no-build --wait api`.
- Миграция аддитивная: столбец `author_role` при откате приложения оставить, чтобы не терять данные. Полное восстановление БД из dump разрушит записи после 17:30 MSK и требует отдельного решения.
- Потребовались перезапуск контейнеров Native API и портала; повторный вход и перезагрузка ВМ не нужны.
