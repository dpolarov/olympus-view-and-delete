# Camera WiFi Manager — передача физического тестирования

Дата подготовки: 30.11.2026. Репозиторий: https://github.com/dpolarov/olympus-view-and-delete
Ветка: prepare/google-play. Draft PR: https://github.com/dpolarov/olympus-view-and-delete/pull/42

## 1. Цель и ограничения
Проверить Android на реальном телефоне и Olympus TG-6 / OM System OM-1. Не публиковать, не сливать PR, не создавать тег. Не считать CI доказательством работы камеры. Использовать только резервную карту или специально снятые тестовые кадры; не удалять оригиналы. Не выводить пароль Wi-Fi, PIN, QR-код, ключи подписи и персональные фотографии в логи или отчёт.

Последний ранее подтверждённый зелёный CI: 33201af, run 46485342623. Он не включает новые языки, Keystore, восстановление очереди. Новые коммиты: ccc00aad (языки), d74249af (Keystore), 09fabd3b (очередь). Проверить HEAD и его CI заново. Версия пока 1.3.14+23, не финальный релиз. Полная локализация ещё не доказана.

## 2. Подготовка Windows / ADB
Подключить телефон USB, включить USB debugging, подтвердить RSA. В PowerShell:

    git clone https://github.com/dpolarov/olympus-view-and-delete.git
    cd olympus-view-and-delete
    git fetch origin
    git switch --track origin/prepare/google-play
    git rev-parse HEAD
    flutter --version
    flutter pub get
    flutter analyze
    flutter test
    adb devices -l
    adb shell getprop ro.build.version.release
    adb shell getprop ro.build.version.sdk
    adb shell dumpsys package com.flynew.photomanager

Если репозиторий уже существует, не перезаписывать локальные изменения, использовать существующую ветку или отдельный worktree. Flutter CI использует 3.47.5. Скачать OlympusView-Android artifact именно успешного CI для HEAD, либо собрать flutter build apk --flavor github --release с существующим production signing key, согласно docs/GOOGLE_PLAY.md. CI APK подписан тестовым ключом, если разрешена debug release signing. Для проверки обновления нужен APK с тем же постоянным сертификатом, что установленная 1.3.14. Не использовать Play upload key для обновления GitHub APK. Не удалять приложение при несовпадении подписи: это разрушит сценарий миграции. Не пересоздавать ключи.

Для обычной локальной QA-сборки из текущей ветки теперь доступны существующие CMD-скрипты в тестовом режиме. Запускать последовательно, с прежним android/key.properties:

    .\build_release.cmd --test
    .\install.cmd --test

Тестовый APK: releases/test/CameraWiFiManager-Test.apk. Проверяется постоянный сертификат из физического QA (0d4e347b38ed19a5152f165facc3ba479e29d8c3a61c38d810f938357ace2d25) и соответствие Git HEAD. Тестовая сборка допускает локальные изменения, логи и сгенерированные файлы. Git HEAD обозначает базовый коммит, а не точное состояние всех локальных исходников; для воспроизводимого отчёта сохранять git status и diff. Скрипты без --test сохраняют обычный релизный режим. Перед установкой завершить активные скачивания. Если используется ручная установка:

    adb install -r path/to/signed-test.apk
    adb logcat -c
    adb logcat -v threadtime > qa-logcat.txt

Для независимой чистой установки использовать запасное устройство либо отдельный профиль. Не очищать данные без разрешения. Для диагностики: adb shell dumpsys meminfo com.flynew.photomanager, adb shell dumpsys activity services com.flynew.photomanager. Перед передачей логов удалить секреты и личные данные.

## 3. Матрица тестов
Статус каждого: PASS / FAIL / BLOCKED / NOT RUN. Все ниже пока NOT RUN. Повторить критичные проверки на обеих камерах; записывать версию прошивки и Android API.

| ID | Действия | Ожидаемый результат |
|---|---|---|
| A01 | Запустить без камеры, открыть Demo | Нет краша; имитация просмотра/выбора/загрузки/удаления, без настоящих файлов и разрешений камеры в демо |
| A02 | Отказать в QR camera permission, затем разрешить | Понятное сообщение; повторный запрос работает |
| A03 | Подключить OM-1 через QR, затем TG-6 | Корректная галерея, имя камеры, список файлов |
| A04 | Подключиться из сохранённой истории после перезапуска | Подключение без повторного QR |
| S01 | Установить тестовый production-signed APK поверх старой версии с сохранённой камерой | История и пароль мигрируют, подключение работает |
| S02 | На отдельной debug-сборке с тестовым паролем проверить app-private prefs через run-as (release может отказать) | Нет старого ключа flutter.connection_history, vault содержит только ciphertext; пароль/PIN не в логах. Не копировать содержимое vault в отчёт |
| S03 | Сохранить, заменить и удалить тестовую запись истории | Правильная запись после перезапуска, без дубликатов |
| S04 | Отказать в доступе к Wi-Fi/nearby/location на соответствующем API | Нет краша; объяснение и возможность повторить |
| D01 | Скачать один JPG, проверить размер и открытие | Полный файл в DCIM/OlympusView, корректная отметка |
| D02 | Быстро нажать Download у 10 кадров в просмотре, перелистывать, вернуться в галерею | Все уникальные файлы по FIFO, предыдущие не отменяются |
| D03 | Во время D02 добавить 20 файлов массово, повторить часть | Общая очередь, без дубликатов, согласованный прогресс |
| D04 | Скачать ORF и MOV/MP4 (включая >1 ГБ) | Размер совпадает с камерой, видео воспроизводится; память не растёт пропорционально размеру |
| D05 | Свернуть, выключить экран на 3–5 мин | Foreground service работает, уведомление показывает прогресс |
| D06 | Нажать Cancel downloads во время большого видео | Активная загрузка останавливается; ожидающие удалены; нет опубликованного неполного файла; завершённые сохранены |
| D07 | После D06 закрыть и открыть приложение | Отменённые задания не восстанавливаются |
| D08 | Начать несколько файлов, дождаться одного завершённого, выполнить adb shell am force-stop com.flynew.photomanager, вручную открыть приложение | Незавершённые задания доступны для восстановления, завершённые не повторяются |
| D09 | После D08 подключиться к той же камере, нажать Resume downloads | Активный незавершённый файл скачивается с начала, остальные последовательно |
| D10 | После D08 не подключать камеру, затем подключить другую камеру | Не допустить скачивания чужих файлов; если приложение позволяет запустить без проверки идентичности, FAIL (блокер) |
| D11 | Оборвать Wi-Fi во время файла; восстановить соединение | Ошибка не выдаётся за успех; остатки файла не видны; повтор загрузки возможен |
| D12 | Во время загрузки попытаться удалить тестовый файл из галереи и просмотра | Удаление блокируется; камера не изменяется |
| D13 | После завершения загрузок отменить диалог удаления, затем подтвердить только одноразовый тестовый кадр | Отмена не удаляет; подтверждение удаляет только выбранный кадр |
| D14 | Уведомления отключены, затем включены | Загрузка не падает; прогресс внутри приложения; один звук завершения при разрешённых уведомлениях |
| D15 | Заполнить накопитель до малого свободного места только на отдельном тестовом устройстве | Ошибка обработки записи, нет повреждения ранее сохранённых файлов |
| D16 | Нажать Cancel и сразу добавить новые файлы, повторить при завершении очереди | Нет зависшей очереди, потерянных задач и двойного worker |
| L01 | Переключить EN/RU/UK/DE/FR/PL/CS/SK/JA, закрыть и открыть | Выбор сохраняется; проверить каждый экран, кнопки, ошибки, уведомления, длинные строки; английский fallback отметить FAIL для полной локализации |
| P01 | Открыть Privacy Policy в About | URL работает, название и политика соответствуют приложению |
| P02 | Проверить merged Play APK через aapt dump permissions | Нет ACCESS_BACKGROUND_LOCATION, MANAGE_EXTERNAL_STORAGE, REQUEST_INSTALL_PACKAGES, READ_MEDIA_IMAGES/VIDEO; legacy location/storage ограничены SDK |
| P03 | На Android 10+ скачать JPG/ORF/MOV без разрешения чтения галереи | Сохранение работает через MediaStore |
| P04 | На Android 9 (если доступен) разрешить/отказать legacy storage | Корректное объяснение и запись при разрешении |
| P05 | Проверить Play flavor отдельно | Нет стороннего self-update, QR/галерея/загрузки работают |
| P06 | TalkBack, увеличенный шрифт, поворот экрана | Доступные кнопки, нет обрезки, очередь не теряется |

## 4. Отчёт для передачи разработчику
Создать docs/PHYSICAL_QA_RESULTS.md либо отдельный файл вне репозитория, если логи конфиденциальны. Не отмечать PASS без фактического прогона.

    Date/time:
    Tester:
    Git commit:
    CI run URL:
    APK SHA256 / signing certificate SHA256:
    Flavor / version / build:
    Phone / Android API:
    Camera / firmware / test card:
    Free storage:
    Test ID | PASS/FAIL/BLOCKED/NOT RUN | actual behavior | evidence
    Totals: PASS=0 FAIL=0 BLOCKED=0 NOT RUN=0
    Verdict: NOT TESTED / BLOCKED / READY FOR NEXT QA STAGE

На каждый дефект: ID, шаги воспроизведения, ожидание/факт, частота, камера/устройство, очищенный logcat, скриншот без QR и секретов. Severity P0 потеря данных/неверная камера/утечка, P1 краш/зависание/неполные файлы/нерабочая очередь, P2 интерфейс/локализация. При P0 остановить разрушительные тесты.

## 5. Незакрытые ворота
- Последний HEAD должен пройти Flutter CI и compliance; не подменять реальные результаты старым зелёным запуском.
- Проверить Android Keystore и миграцию на устройстве; защищённое хранение вне Android не реализовано.
- Очередь Android сохраняется, отмена всей очереди; точное возобновление по байтам не реализовано. Проверить идентификацию камеры, завершение/отмену и остатки MediaStore после force-stop.
- Девять ARB локалей есть, полная локализация hardcoded UI и native notifications ещё требует проверки и доработки.
- Data Safety, FGS declaration, IARC, developer contact, 12 testers/14 days, signed Play AAB и актуальные скриншоты остаются обязательными.
- После исправлений повторить все затронутые тесты. Не публиковать без согласования владельца.

## Дополнительный регрессионный тест QR / Wi-Fi (30.11.2026)

- На Android 11+ забыть тестовую сеть и удалить запись приложения (не затрагивать остальные сети).
- Сканировать QR, подтвердить системное сохранение сети с переданным паролем. Проверить наличие профиля в Android Settings, даже если отключить камеру до HTTP-проверки. В истории приложения данные остаются после отказа/ошибки соединения; повторить через QR/сохранённую запись без ручного ввода пароля.
- Отменить системное подтверждение: галерея не открывается, сохранённая запись приложения остаётся; системный профиль не считается сохранённым. Повторить и подтвердить.
- Подключиться к OM-1 и TG-6: переход в галерею только после валидного HTTP 200 get_caminfo.cgi с model. Проверить новые JPG/ORF миниатюры, сворачивание, возврат из настроек Wi-Fi. Android 10 и ниже: прежний способ подключения, системное сохранение этим API недоступно.
- Статус: NOT RUN. Не считать наличие списка файлов доказательством исправления миниатюр.

### Lenovo Android 14: inaccessible system save dialog
Owner screenshot: ACTION_WIFI_ADD_NETWORKS bottom sheet actions hidden below tablet taskbar. Try rotating / changing system navigation, cancel with Back if inaccessible. QR credentials must remain in the vault. On return, use Copy password and open Wi-Fi; manually select camera SSID, paste password, save and return, then Network saved — connect. This is explicit user-confirmed manual saving, not programmatic proof of a system profile. Test valid camera response and new previews; never open gallery on failed HTTP probe. Do not copy secrets into logs. Status NOT RUN for fallback.

### QR regression correction — restore direct local connection
The mandatory ACTION_WIFI_ADD_NETWORKS gate and clipboard workaround introduced on 30 November are superseded. Default QR flow saves credentials in the vault, connects via wifi_iot with withInternet=false as in stable 1.3.14, verifies camera response, then opens gallery. System profile saving is optional via a separate button, and cancellation must not block a later normal connection. Test fresh QR, saved reconnect, uncached JPG/ORF, shade/settings resume, and reject wrong-camera download restoration. Permanent system Wi-Fi profile is not guaranteed by local-only connection. NOT RUN on hardware.

### Thumbnail regression diagnostics
After reproducing missing previews, open Debug information and Copy debug report. The Thumbnail diagnostics section contains pause owners, queue size, pending disk reads, HTTP attempts/status/length, JPEG verdict, cache hits, lifecycle events and full-screen preview events. It excludes filenames, response bodies and credentials. Do not clear the application cache before collecting the report. Compare RAW and JPG and include the base Git commit. RAW grid now requests screennail instead of resize (observed OM-1 HTTP 520); inactive focus loss no longer pauses thumbnails, hidden/paused still do. Check TG-6 compatibility and full-preview pause ownership. Hardware status NOT RUN.
