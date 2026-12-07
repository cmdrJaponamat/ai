# Подготовка выпуска для переноса Legal

7 декабря 2026 года подготовлен PR PortalAL #52 с базой `main`. Он включает
коммиты #51 и изменения импортёра. Порядок выпуска, остановки Legal,
переключения и восстановления описан в `deploy/LEGAL_HESK_CUTOVER.md`.

- На `10.78.3.149` собран `service-desk-native:candidate-2e46654` из
  `2e46654daeb4e89f743bbc7a91d623b0c9dfbd23` (в следующем коммите только
  инструкция). ID образа
  `sha256:b3c47252bea39c115f518948c43625ac9a935ed4c09c4b44f80d6d85be077625`.
  Исходники кандидата в `/opt/service-desk-native/candidate-2e46654`.
  Одноразовый запуск без сети успешно загрузил модули API и импортёра.
- Тег прежнего образа для восстановления
  `service-desk-native:before-legal-20261207`, ID
  `sha256:eecb05264846d71270bb33ce553fea0365061952b3888940b591257a79491d65`.
  Контейнеры портала и Native подтвердили `healthy`.
- На `10.78.3.2` создан архив
  `/var/backups/service-desk-native/before-legal-release-20261207.RuDbXU.dump`.
  Каталог `pg_restore -l` читается. SHA-256
  `de71bc67e99f613e18b0fb1fcf9e8eb627568a7f108e03a71ba8cfdb4b96911d`.
- Рабочая привязка `legal|active|hesk|legal`. В `service_desk` работает
  `native_test`. Миграции Native 009 и 010 остаются этапом выпуска.
  Способ адресного удержания доставки LegalDesk ещё требуется проверить.
