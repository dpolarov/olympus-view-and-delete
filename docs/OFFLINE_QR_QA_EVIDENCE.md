# Offline QR — обезличенные материалы проверки

## Сборки и зависимости

- Кандидат: `210c8fba3c063287854c39c3b33a25461d53461e`, `com.flynew.photomanager`, `1.4.0+24`, `playRelease`, Flutter 3.47.5 / Dart 3.13.4. SHA‑256 APK: `dd70d79be648b446bcbb62c08eb1df3fc0140b3553cb29863772273e122ed28a`. SHA‑256 AAB: `b8ed599c59078c2d7652533ae322afc0f4052f0d0e03dfccf49cd2896ffa9cb6`.
- Исходная установка: GitHub QA с ZXing, `1.4.0+24`. Загруженный с планшета APK совпал по SHA‑256 с `releases/test/CameraWiFiManager-Test.apk`, помеченным коммитом `210c8fb`. `apksigner verify` подтвердил совпадение действующего сертификата подписи с подписью Play QA APK. `adb install -r` завершился `Success`.
- Контрольная сборка предыдущего релиза: `98446d7`, `1.4.0+24`, `playRelease`, тот же локальный Flutter. SHA‑256 APK: `ee7dde82a2b63d0a843f413ebecffb9cc95cdaaa14ef5723d7b313b832240128`. SHA‑256 AAB: `28405806834b4b0781fdf1ef5bea7cc517d84378640be07267825615358ed928`.
- Команда `gradlew.bat :app:dependencies --configuration playReleaseRuntimeClasspath --console=plain` и проверки из `scripts/check_android_telemetry_dependencies.sh` дали PASS. Артефакты сканера в дереве: `com.journeyapps:zxing-android-embedded:4.3.0` и `com.google.zxing:core:3.4.1`.
- Сторонние группы в разрешённом Android runtime: AndroidX, Kotlin/JVM, JSpecify, `com.getkeepsafe.relinker`, Guava `listenablefuture`, Okio и ZXing. Прямые Dart-зависимости по `flutter pub deps --style=compact`: `flutter`, `flutter_localizations`, `http`, `intl`, `path_provider`, `permission_handler`, `shared_preferences`, `url_launcher`, `wifi_iot`. Проверены также транзитивные зависимости и lockfile.
- `aapt dump xmltree`, объединённый XML и `bundletool dump manifest` показали `CaptureActivity` с `android:exported=false`, `allowBackup=false` и `networkSecurityConfig`. Не обнаружены `REQUEST_INSTALL_PACKAGES`, `AD_ID`, `WRITE_SETTINGS` и провайдеры/службы ML Kit, Firebase, Play Services и Data Transport. Присутствуют стандартные компоненты AndroidX Startup и ProfileInstaller.
- Аудит ZIP и DEX подтвердил класс `com.journeyapps.barcodescanner.CaptureActivity`. Совпадения `com/google/android/play/core` в DEX являются ссылками из Flutter embedding на опциональную интеграцию. `dexdump` не нашёл определений классов Play Core, а Gradle не разрешил эту зависимость. У предыдущего APK контрольный поиск нашёл классы/ресурсы семейств ML Kit, GMS, Firebase и Data Transport и три TFLite-модели.
- `bundletool validate` прошёл, один модуль `base`. `flutter analyze --no-pub` завершился без замечаний. `flutter test --no-pub` — 169 тестов пройдено. Проверены [Flutter CI](https://github.com/dpolarov/olympus-view-and-delete/actions/runs/46861833001) и [Compliance Audit](https://github.com/dpolarov/olympus-view-and-delete/actions/runs/46861832947) для того же коммита.

## Планшет и соединения

Время в выписках — CET, 2 декабря 2026 года. Имена файлов, идентификаторы камеры, SSID, пароли, QR-содержимое и тела запросов опущены.

| Время | Проверка | Наблюдение |
| --- | --- | --- |
| 12:19 | Установка | Play APK обновил GitHub QA поверх данных. UID приложения сохранился, `10339`. |
| 12:20–12:23 | Первый сетевой сеанс | PCAPdroid 2.0.5, режим VPN, фильтр `com.flynew.photomanager`, без дампа и расшифровки TLS. В списке три TCP-соединения к `192.168.0.10:80`, два завершились ошибкой. Публичных IP и доменов у приложения в списке не было. |
| 12:20:55–12:21:48 | Первый скан OM‑1 | `CONNECT` и `DISCONNECT` камеры 0 в `dumpsys media.camera`. После показа QR реквизиты появились в полях, запись камеры обновилась, локальная проба с VPN завершилась ошибкой. |
| 12:23:16–12:25:10 | Повтор OM‑1 | VPN остановлен. Повторный скан привёл к экрану «Подключено». Появились 6177 записей и 20 плиток JPG в первом окне. |
| 12:25–12:27 | Загрузка | Подтверждение завершения JPG, затем загрузка ORF. На планшете проверено наличие новых файлов в DCIM и размер: JPG 8 949 005, ORF 20 455 131 байт. `netstats` для UID приложения показал порядка 69 МБ полученных данных через дополнительный Wi‑Fi. |
| 12:27:56–12:28:42 | Сохранённая камера | Выбрана существующая запись OM‑1. Загружена подключённая галерея. |
| 12:28:50–12:28:57 | Пять циклов «Назад» | Каждый запуск открыл `CaptureActivity` и активировал камеру. Каждый «Назад» вернул `MainActivity`, активный клиент камеры исчез. |
| 12:29:28 | Поворот | Границы окна `1536×2560` → `2560×1536`, класс Activity тот же, камера активна. Политика поворота `free` восстановлена. |
| 17:04–17:05 | Холодный запуск | Validated Internet Wi‑Fi, свежий процесс Play release и активный PCAPdroid. Первое окно ожидания прервал системный запрос Wi‑Fi при попытке возобновить сохранённое подключение. Запрос закрыт, отсчёт начат заново. |
| 17:05:54–17:10:55 | Онлайн-простой | 301 с на стабильном главном экране. ADB подтвердил `MainActivity`, валидированный Internet Wi‑Fi и активный VPN на отметках 0, 60, 121, 181, 241 и 301 с. |
| 17:11 | Демо, About и возврат | Шесть образцов, подтверждение имитации скачивания, About с версией, `MainActivity` → лаунчер → `MainActivity`. Все три записи TCP в сессии относились к `192.168.0.10:80`. |
| 17:12:06–17:12:13 | Разрешение | Android `permission_deny_button` → `granted=false`, действие «Разрешить камеру» на форме → системное разрешение при использовании → `granted=true`, `CaptureActivity`. |
| 17:14:49 | Офлайн-изоляция | Автоподключение к Интернет Wi‑Fi временно выключено, профиль сохранён. Интернет Wi‑Fi отсоединён. `Active default network: none`. |
| 17:15:19–17:17:54 | Обновление с ML Kit | `install -r` предыдущего APK, сохранённая запись OM‑1 видна на предыдущей версии. `install -r` кандидата, автоматический запрос подключения из сохранённого состояния. После подключения «Выделить скачанные» выбрало два файла. |
| 17:18:39 | Сохранённая запись после обновления | Запись OM‑1 по-прежнему присутствовала в форме кандидата до контрольного скана. |
| 17:18:40–17:19:51 | Скан полностью офлайн | `CaptureActivity` запущена. Маршрут камеры исчез в 17:19:13. Пользователь показал QR, `CaptureActivity` закрылась в 17:19:39, маршрут к камере вернулся в 17:19:44, галерея подключилась в 17:19:51. На всех отметках сеть по умолчанию отсутствовала и не было валидированного Интернета. |
| 17:20 | Ручное подключение | На планшете открыта форма с двумя полями и скрытым паролем. Пользователь попросил пропустить сценарий до ввода реквизитов. |
| 17:21 | Завершение | Восстановлены исходная Интернет-сеть и её автоподключение. VPN-захват остановлен. Установлен тестовый Play APK `1.4.0+24`, доступ к камере выдан при использовании. |

Разница Android `dumpsys netstats --poll` / `dumpsys netstats detail` за 301 с. Суммированы записи `tag=0x0` для `DEFAULT` и `FOREGROUND`, без идентификаторов сетей.

| Источник | Наблюдавшаяся сеть | Получено, байт | Отправлено, байт |
| --- | --- | ---: | ---: |
| Camera WiFi Manager, UID 10339 | Wi‑Fi по умолчанию, дополнительный Wi‑Fi и VPN | 0 | 0 |
| Android / системные пакеты, UID 1000 | Wi‑Fi по умолчанию | 7 536 | 3 450 |
| Google Play Services на устройстве, UID 10144 | Wi‑Fi по умолчанию | 9 530 | 9 956 |
| Google Play Store, UID 10149 | Wi‑Fi по умолчанию | 6 629 | 4 065 |
