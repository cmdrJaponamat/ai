# WoW Forever: установка аддонов

Дата: 2026-11-29. Тип: system work, пользовательский клиент игры через PortProton.

## Задача и исходное состояние

Пользователь попросил поставить предложенные аддоны. Взяты первые восемь из рекомендованного списка; CatQuest требует отдельного пакета голосов. Папка AddOns до начала работы была пустой. Клиент: `wowf` 1.60.1.71139, локаль текста и звука `ruRU`.

Путь: `/home/admin-al/PortProton/data/prefixes/BATTLE_NET/drive_c/Program Files (x86)/World of Warcraft/_forever_/Interface/AddOns`.

## Что сделано

Архивы скачаны из официального CDN CurseForge `mediafilez.forgecdn.net`. На страницах файлов CurseForge подтверждены flavor Forever и версия игры 1.60.1. Распакованы:

| Аддон | Версия | File ID | Каталоги |
| --- | --- | ---: | --- |
| Details! | 20261124.15450.172 | 9801507 | `Details`, `Details_Compare2`, `Details_DataStorage`, `Details_EncounterDetails`, `Details_RaidCheck`, `Details_Streamer`, `Details_TinyThreat`, `Details_Vanguard` |
| Questie | 12.16.0 | 9866011 | `Questie` |
| QuestieDB | 1.1.7 Forever | 9865870 | `QuestieDB` |
| Leatrix Maps | 1.60.38-forever | 9820757 | `Leatrix_Maps` |
| TomTom | 4.4.1-release | 9493883 | `TomTom` |
| HandyNotes | 1.6.32 | 9414756 | `HandyNotes` |
| CatQuest | 2.0.5 | 9822514 | `CatQuest` |
| CatQuest Voices | 2.1.0 | 9755001 | `CatQuest_Voices` |
| GatherMate2 | 1.52.7 | 9600843 | `GatherMate2` |

Необязательный `QuestieTrace` из архива Questie не устанавливался: он собирает диагностические данные. Из архива GatherMate2 не устанавливались три хранилища для Retail.

## Проверка

Все ZIP прошли проверку CRC, проверку путей и наличие верхнеуровневого `.toc`. В AddOns обнаружены все 16 ожидаемых каталогов; `CatQuest_Voices.toc` указывает Interface 16001 и зависимость от CatQuest. Размер установленных файлов: около 1,7 ГБ. Клиент во время установки был запущен, поэтому загрузка аддонов внутри игры не проверялась.

После полного выхода и повторного запуска WoW проверить меню AddOns на экране персонажа, затем `/cq selftest`: ожидается «пак квестов загружен». Для Questie проверить маркеры заданий; для GatherMate2 — `/gathermate`. Команда `/reload` недостаточна для новых звуков CatQuest.

## Откат и обслуживание

Остановить WoW и удалить только перечисленные выше каталоги из `_forever_/Interface/AddOns`. До установки каталог был пуст, поэтому иных аддонов и настроек не затрагивали. Файлы WTF и SavedVariables не менялись. Обновления этих аддонов нужно выполнять вручную или через менеджер с выбором flavor Forever.

Повторный вход в сеанс ОС и перезагрузка ПК не нужны; нужен полный перезапуск игры.
