# Размеры подписи в предпросмотре письма

8 декабря 2026 года по разрешению владельца выпущен Native API из PR #55.
Коммит приложения `e7f2df4`, merge `a3bb8685068b23da8e7acf0ef41926323436b8ef`.
Убрано принудительное ограничение ширины картинок в HTML письма.

На `10.78.3.149` развёрнут `service-desk-native:candidate-e7f2df4`
из `/opt/service-desk-native/candidate-e7f2df4/deploy/native/compose.yml`.
ID образа `sha256:8a91cc28502a4003f48e7c1a1e07f19f56d7739579583558d9794be0544c57fa`.
Отдельный тест под UID/GID 1002 прошёл. После обновления контейнер healthy.
Через рабочий коннектор проверен HTML письма Legal: размеры картинки
257 × 113 сохранены, принудительное масштабирование отсутствует.
В Chromium воспроизведено на синтетическом примере в узком окне.

Миграций и изменений данных нет. Для возврата образ
`service-desk-native:before-image-size-20261208` и прежний Compose
`/opt/service-desk-native/candidate-00eb2c3/deploy/native/compose.yml`
с прежними переменными, UID и GID. Перезагрузка ВМ не требуется.
