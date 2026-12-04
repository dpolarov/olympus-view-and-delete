# Camera WiFi Manager

**[Join Google Play closed testing](https://play.google.com/apps/testing/com.flynew.photomanager)**

[<img src="docs/img/google-play-testing.svg" alt="Scan to join Google Play closed testing" width="164" height="164">](https://play.google.com/apps/testing/com.flynew.photomanager)

Invited Google accounts only. Demo mode works without a camera.

Formerly known as Olympus View. Existing package identity and download folder are unchanged.

Cross-platform app to manage photos on Olympus / OM System cameras via WiFi. Works on Android, Windows, macOS, and Web.

**Open source** — you can study, modify, and build the app yourself.

## Key Advantage

Unlike the official **OI.Share** app, Camera WiFi Manager can:

- **Delete files from the camera** — OI.Share cannot do this
- **Select and download groups of files** by date in one tap
- **Download in the background on Android** while the app is minimized or the screen is off
- **Remember downloaded files** with persistent green markers across app restarts
- **Show/hide RAW (ORF)** files to remove duplicates
- **Run on Windows, macOS and in a browser**, not just on mobile
- **Fully open source** — modify it to suit your needs

## Supported Cameras

- **Olympus TG-6** (QR format OIS1)
- **OM System OM-1** (QR format OIS3)
- Other Olympus/OM System cameras with WiFi (OPC protocol)

## Features

### Connection
- QR code scanning from camera screen (Android) — automatic WiFi connection
- Decoding proprietary OIS1 and OIS3 formats
- Manual SSID/password entry (Windows, macOS, Web)
- Bluetooth info display for BLE cameras (OM-1)

### File Management
- Photo list with thumbnails (grid / list view)
- Recursive traversal of all folders on the memory card
- Filter by date or date range (DatePicker)
- File selection: one by one, select all, or **all files for selected dates**
- Download selected files with progress
- **Delete selected files** with confirmation and progress
- Show/hide RAW files (ORF, DNG) with one button

### Download
- Android: saves to `DCIM/OlympusView` — photos appear in gallery immediately
- Android: optional **background download** continues while Camera WiFi Manager is minimized or the screen is off
- Android: successfully transferred files keep a persistent green **downloaded** marker
- Windows: saves to documents folder
- macOS: saves to the sandboxed app documents folder (`~/Library/Containers/com.flynew.olympusTg6Manager/Data/Documents/OlympusView`)
- Web: browser download

### Interface
- Dark Material 3 theme
- Pull-to-refresh
- Grid/list toggle
- Camera info (model)

## Screenshots

| Photo Gallery | QR Scan & Connect |
|:---:|:---:|
| ![Gallery](docs/img/gallery.png) | ![Connect](docs/img/connect.png) |
| OM-1, 3788 files | WiFi connection screen |

## Installation

Sign in with the Google account invited to the test, opt in and install from Google Play. You can try Demo mode without a camera. If you also joined internal testing, leave it first.

### Pre-built Releases

Pre-built binaries are published with each GitHub Release:

| Platform | File |
|----------|------|
| Android  | [OlympusView-Android.apk](https://github.com/dpolarov/olympus-view-and-delete/releases/latest/download/OlympusView-Android.apk) |
| Windows  | [OlympusView-Windows.zip](https://github.com/dpolarov/olympus-view-and-delete/releases/latest/download/OlympusView-Windows.zip) |
| macOS    | [OlympusView-macOS.zip](https://github.com/dpolarov/olympus-view-and-delete/releases/latest/download/OlympusView-macOS.zip) |
| Web      | [OlympusView-Web.zip](https://github.com/dpolarov/olympus-view-and-delete/releases/latest/download/OlympusView-Web.zip) |

### Build from Source

#### Requirements
- Flutter SDK >= 3.0
- Android SDK (for Android)
- Visual Studio with C++ (for Windows)
- Xcode (for macOS)

#### Run
```bash
flutter pub get
flutter run
```

#### Build
```bash
# Android APK (GitHub / sideload flavor)
flutter build apk --flavor github --release

# Windows
flutter build windows --release

# macOS
flutter build macos --release

# Web
flutter build web --release
```

## Development

### Code Quality
- **Logging**: all diagnostics go through `lib/services/app_logger.dart` (`AppLogger.debug/info/warning/error`). Raw `print()` is forbidden and enforced as an analyzer **error** via `avoid_print`. Logs are suppressed below `warning` in release builds.
- **Error handling**: service and UI exceptions are logged with stack traces instead of being silently swallowed; user-facing failures surface as error states / snackbars.
- **Linting**: `analysis_options.yaml` extends `flutter_lints` with stricter rules — `avoid_print`, `use_build_context_synchronously`, `unawaited_futures`, `cancel_subscriptions`, `close_sinks`, `prefer_final_locals`, `directives_ordering`. Run `flutter analyze` — the codebase is clean of error-level issues.
- **Configuration**: tunable constants (network timeouts, cache/memory limits, thumbnail concurrency, history size, preview resolution) live in `lib/services/service_config.dart` as plain Dart constants, with no Flutter UI dependency.
- **Memory safety**: the in-memory thumbnail cache is bounded by both entry count (`kMaxMemThumbs`) and total bytes (`kMaxMemThumbBytes`, 32 MiB), so a handful of unusually large thumbnails can't exhaust RAM.
- **Testability**: `CameraApi` and the photo preview screen accept an optional injected `http.Client`, allowing network behaviour (404s, timeouts, malformed data) to be tested without a real camera.
- **Tests**: 82 unit/widget tests under `test/`, including network-error and localization coverage, with shared mock helpers in `test/helpers/`. Run `flutter test`.

## Usage

1. Enable WiFi on the camera
2. **Android**: scan the QR code from the camera screen — the app will connect to WiFi automatically
3. **Windows/macOS/Web**: connect to the camera's WiFi manually, enter SSID and password
4. The photo list will load automatically
5. **Long press** — enter file selection mode
6. **Date button** — select all files for the same dates
7. **RAW button** — show/hide ORF files
8. **Download button** — download selected files; on Android choose **On screen** or **Background**
9. Successfully downloaded files remain marked in green after restarting the app
10. **Delete button** — delete selected files from the camera

## Camera Protocol (OPC)

The app uses the Olympus OPC Communication Protocol:

- Camera IP: `192.168.0.10`
- File list: `GET /get_imglist.cgi?DIR=/DCIM`
- Thumbnail: `GET /get_thumbnail.cgi?DIR=<path>`
- Delete: `GET /exec_erase.cgi?DIR=<path>`
- Download: `GET /<path>`
- Play mode: `GET /switch_cammode.cgi?mode=play`
- Camera info: `GET /get_caminfo.cgi`
- Headers: `User-Agent: OI.Share v2`, `Host: 192.168.0.10`

## QR Code Decoding

### OIS1 (Olympus TG-6 etc.)
Format: `OIS1,<encoded_ssid>,<encoded_password>`

### OIS3 (OM System OM-1 etc.)
Format: `OIS3,<ver1>,<ver2>,<encoded_ssid>,<encoded_password>,<encoded_bt_name>,<encoded_bt_pass>`

Decoding algorithm: substitution cipher with a 44-character set (QR alphanumeric) and key 41.

## License

Open source. Free to use and modify.

## Disclaimer

**Olympus** and **OM System** are trademarks of their respective owners.
This is an unofficial application, not affiliated with, endorsed by, or
sponsored by OM Digital Solutions, Olympus Corporation, or OM System.

---

# Camera WiFi Manager (Українська)

**[Приєднатися до закритого тестування Google Play](https://play.google.com/apps/testing/com.flynew.photomanager)**

[<img src="docs/img/google-play-testing.svg" alt="QR-код для участі в закритому тестуванні Google Play" width="164" height="164">](https://play.google.com/apps/testing/com.flynew.photomanager)

Для запрошених облікових записів Google. Демо-режим працює без камери.

Кросплатформний додаток для керування фотографіями на камерах Olympus / OM System через WiFi. Працює на Android, Windows, macOS та Web.

**Відкритий вихідний код** — ви можете вивчити, змінити та зібрати додаток самостійно.

## Ключова перевага

На відміну від офіційного додатку **OI.Share**, Camera WiFi Manager вміє:

- **Видаляти файли з камери** — OI.Share цього не підтримує
- **Вибирати та завантажувати групи файлів** за датою одним натиском
- **Завантажувати у фоні на Android** після згортання застосунку або вимкнення екрана
- **Пам’ятати вже завантажені файли** та позначати їх зеленим між запусками
- **Показувати/приховувати RAW (ORF)** файли, щоб прибрати дублі
- **Працювати на Windows, macOS та у браузері**, а не лише на мобільних
- **Повністю відкритий вихідний код** — можна модифікувати під свої потреби

## Підтримувані камери

- **Olympus TG-6** (QR формат OIS1)
- **OM System OM-1** (QR формат OIS3)
- Інші камери Olympus/OM System з WiFi (протокол OPC)

## Можливості

### Підключення
- Сканування QR-коду з камери (Android) — автоматичне підключення до WiFi
- Декодування пропрієтарних форматів OIS1 та OIS3
- Ручне введення SSID/пароля (Windows, macOS, Web)
- Відображення Bluetooth-інформації для камер з BLE (OM-1)

### Керування файлами
- Перегляд списку фотографій з мініатюрами (сітка / список)
- Рекурсивний обхід усіх папок на карті пам'яті
- Фільтрація за датою або діапазоном дат (DatePicker)
- Вибір файлів: по одному, усі одразу, або **усі за вибрані дати**
- Завантаження вибраних файлів з прогресом
- **Видалення вибраних файлів** з підтвердженням та прогресом
- Показ/приховування RAW файлів (ORF, DNG) однією кнопкою

### Завантаження
- На Android: збереження у `DCIM/OlympusView` — фото одразу з'являються у галереї
- На Android: опційне **фонове завантаження** продовжується після згортання застосунку або вимкнення екрана
- На Android: успішно перенесені файли зберігають постійну зелену позначку **завантажено**
- На Windows: збереження у папку документів
- На macOS: збереження у теку документів застосунку в пісочниці (`~/Library/Containers/com.flynew.olympusTg6Manager/Data/Documents/OlympusView`)
- На Web: завантаження через браузер

### Інтерфейс
- Темна тема Material 3
- Pull-to-refresh
- Перемикання сітка/список
- Інформація про камеру (модель)

## Скріншоти

| Галерея фото | QR сканування |
|:---:|:---:|
| ![Gallery](docs/img/gallery.png) | ![Connect](docs/img/connect.png) |
| OM-1, 3788 файлів | Підключення до WiFi |

## Встановлення

Увійдіть у запрошений обліковий запис Google, підтвердьте участь і встановіть застосунок із Google Play. Без камери можна спробувати демонстраційний режим. Якщо ви берете участь у внутрішньому тестуванні, спочатку вийдіть із нього.

### Готові збірки

Готові збірки публікуються в кожному GitHub Release:

| Платформа | Файл |
|-----------|------|
| Android   | [OlympusView-Android.apk](https://github.com/dpolarov/olympus-view-and-delete/releases/latest/download/OlympusView-Android.apk) |
| Windows   | [OlympusView-Windows.zip](https://github.com/dpolarov/olympus-view-and-delete/releases/latest/download/OlympusView-Windows.zip) |
| macOS     | [OlympusView-macOS.zip](https://github.com/dpolarov/olympus-view-and-delete/releases/latest/download/OlympusView-macOS.zip) |
| Web       | [OlympusView-Web.zip](https://github.com/dpolarov/olympus-view-and-delete/releases/latest/download/OlympusView-Web.zip) |

### Збірка з вихідних кодів

#### Вимоги
- Flutter SDK >= 3.0
- Android SDK (для Android)
- Visual Studio з C++ (для Windows)
- Xcode (для macOS)

#### Запуск
```bash
flutter pub get
flutter run
```

#### Збірка
```bash
# Android APK (GitHub / sideload flavor)
flutter build apk --flavor github --release

# Windows
flutter build windows --release

# macOS
flutter build macos --release

# Web
flutter build web --release
```

## Використання

1. Увімкніть WiFi на камері
2. **Android**: відскануйте QR-код з екрану камери — додаток автоматично підключиться до WiFi
3. **Windows/macOS/Web**: підключіться до WiFi камери вручну, введіть SSID та пароль
4. Список фотографій завантажиться автоматично
5. **Довге натискання** — режим вибору файлів
6. **Кнопка дати** — виділити усі файли за ті самі дати
7. **Кнопка RAW** — показати/приховати ORF файли
8. **Кнопка завантаження** — завантажити вибрані файли; на Android виберіть **На екрані** або **У фоні**
9. Успішно завантажені файли залишаються позначеними зеленим після перезапуску
10. **Кнопка видалення** — видалити вибрані файли з камери

## Ліцензія

Відкритий вихідний код. Вільне використання та модифікація.

---

# Camera WiFi Manager (Русский)

**[Присоединиться к закрытому тестированию Google Play](https://play.google.com/apps/testing/com.flynew.photomanager)**

[<img src="docs/img/google-play-testing.svg" alt="QR-код для участия в закрытом тестировании Google Play" width="164" height="164">](https://play.google.com/apps/testing/com.flynew.photomanager)

Для приглашённых аккаунтов Google. Демо-режим работает без камеры.

Кроссплатформенное приложение для управления фотографиями на камерах Olympus / OM System через WiFi. Работает на Android, Windows, macOS и Web.

**Открытый исходный код** — вы можете изучить, изменить и собрать приложение самостоятельно.

## Ключевое преимущество

В отличие от официального приложения **OI.Share**, Camera WiFi Manager умеет:

- **Удалять файлы с камеры** — OI.Share этого не поддерживает
- **Выбирать и скачивать группы файлов** по дате одним нажатием
- **Скачивать в фоне на Android** после сворачивания приложения или выключения экрана
- **Помнить уже скачанные файлы** и отмечать их зелёным между запусками
- **Показывать/скрывать RAW (ORF)** файлы, чтобы убрать дубли
- **Работать на Windows, macOS и в браузере**, а не только на мобильных
- **Полностью открытый исходный код** — можно модифицировать под свои нужды

## Поддерживаемые камеры

- **Olympus TG-6** (QR формат OIS1)
- **OM System OM-1** (QR формат OIS3)
- Другие камеры Olympus/OM System с WiFi (протокол OPC)

## Возможности

### Подключение
- Сканирование QR-кода с камеры (Android) — автоматическое подключение к WiFi
- Декодирование проприетарных форматов OIS1 и OIS3
- Ручной ввод SSID/пароля (Windows, macOS, Web)
- Отображение Bluetooth-информации для камер с BLE (OM-1)

### Управление файлами
- Просмотр списка фотографий с превью (сетка / список)
- Рекурсивный обход всех папок на карте памяти
- Фильтрация по дате или диапазону дат (DatePicker)
- Выбор файлов: по одному, все сразу, или **все за выбранные даты**
- Скачивание выбранных файлов с прогрессом
- **Удаление выбранных файлов** с подтверждением и прогрессом
- Показ/скрытие RAW файлов (ORF, DNG) одной кнопкой

### Скачивание
- На Android: сохранение в `DCIM/OlympusView` — фото сразу появляются в галерее
- На Android: опциональное **фоновое скачивание** продолжается после сворачивания приложения или выключения экрана
- На Android: успешно перенесённые файлы сохраняют постоянную зелёную отметку **скачано**
- На Windows: сохранение в папку документов
- На macOS: сохранение в папку документов приложения в песочнице (`~/Library/Containers/com.flynew.olympusTg6Manager/Data/Documents/OlympusView`)
- На Web: скачивание через браузер

### Интерфейс
- Тёмная тема Material 3
- Pull-to-refresh
- Переключение сетка/список
- Информация о камере (модель)

## Скриншоты

| Галерея фото | QR сканирование |
|:---:|:---:|
| ![Gallery](docs/img/gallery.png) | ![Connect](docs/img/connect.png) |
| OM-1, 3788 файлов | Подключение к WiFi |

## Установка

Войдите в приглашённый аккаунт Google, подтвердите участие и установите приложение из Google Play. Без камеры можно попробовать демонстрационный режим. Если вы участвуете во внутреннем тестировании, сначала выйдите из него.

### Готовые сборки

Готовые сборки находятся в папке `releases/`:

| Платформа | Файл |
|-----------|------|
| Android   | [OlympusView-Android.apk](https://github.com/dpolarov/olympus-view-and-delete/releases/latest/download/OlympusView-Android.apk) |
| Windows   | [OlympusView-Windows.zip](https://github.com/dpolarov/olympus-view-and-delete/releases/latest/download/OlympusView-Windows.zip) |
| macOS     | [OlympusView-macOS.zip](https://github.com/dpolarov/olympus-view-and-delete/releases/latest/download/OlympusView-macOS.zip) |
| Web       | `releases/web/` (открыть `index.html`) |

### Сборка из исходников

#### Требования
- Flutter SDK >= 3.0
- Android SDK (для Android)
- Visual Studio с C++ (для Windows)
- Xcode (для macOS)

#### Запуск
```bash
flutter pub get
flutter run
```

#### Сборка
```bash
# Android APK (GitHub / sideload flavor)
flutter build apk --flavor github --release

# Windows
flutter build windows --release

# macOS
flutter build macos --release

# Web
flutter build web --release
```

## Использование

1. Включите WiFi на камере
2. **Android**: отсканируйте QR-код с экрана камеры — приложение автоматически подключится к WiFi
3. **Windows/macOS/Web**: подключитесь к WiFi камеры вручную, введите SSID и пароль
4. Список фотографий загрузится автоматически
5. **Долгое нажатие** — режим выбора файлов
6. **Кнопка 📅** — выделить все файлы за те же даты
7. **Кнопка RAW** — показать/скрыть ORF файлы
8. **Кнопка ⬇️** — скачать выбранные файлы; на Android выберите **На экране** или **В фоне**
9. Успешно скачанные файлы остаются отмеченными зелёным после перезапуска
10. **Кнопка 🗑️** — удалить выбранные файлы с камеры

## Протокол камеры (OPC)

Приложение использует Olympus OPC Communication Protocol:

- IP камеры: `192.168.0.10`
- Список файлов: `GET /get_imglist.cgi?DIR=/DCIM`
- Превью: `GET /get_thumbnail.cgi?DIR=<path>`
- Удаление: `GET /exec_erase.cgi?DIR=<path>`
- Скачивание: `GET /<path>`
- Режим просмотра: `GET /switch_cammode.cgi?mode=play`
- Информация о камере: `GET /get_caminfo.cgi`
- Заголовки: `User-Agent: OI.Share v2`, `Host: 192.168.0.10`

## Декодирование QR-кодов

### OIS1 (Olympus TG-6 и др.)
Формат: `OIS1,<encoded_ssid>,<encoded_password>`

### OIS3 (OM System OM-1 и др.)
Формат: `OIS3,<ver1>,<ver2>,<encoded_ssid>,<encoded_password>,<encoded_bt_name>,<encoded_bt_pass>`

Алгоритм декодирования: подстановочный шифр с набором из 44 символов (QR alphanumeric) и ключом 41.

## Лицензия

Открытый исходный код. Свободное использование и модификация.
