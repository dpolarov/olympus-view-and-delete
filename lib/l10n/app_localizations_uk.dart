// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Ukrainian (`uk`).
class AppLocalizationsUk extends AppLocalizations {
  AppLocalizationsUk([String locale = 'uk']) : super(locale);

  @override
  String get appTitle => 'Camera WiFi Manager';

  @override
  String get checkingCamera => 'Перевірка камери...';

  @override
  String connectingTo(Object name) {
    return 'Підключення до $name...';
  }

  @override
  String get wifiConnected => 'WiFi підключено, з\'єднання з камерою...';

  @override
  String get wifiFailed => 'Помилка підключення до WiFi';

  @override
  String get cannotConnect =>
      'Не вдалося підключитися до камери.\nСпочатку підключіться до WiFi камери.';

  @override
  String get retrying => 'Повтор...';

  @override
  String get loadingCameraInfo => 'Завантаження інформації про камеру...';

  @override
  String get loadingFileList => 'Завантаження списку файлів...';

  @override
  String get downloadFiles => 'Завантажити файли';

  @override
  String get deleteFiles => 'Видалити файли';

  @override
  String get downloadFirst => 'Спочатку виберіть файли для завантаження';

  @override
  String get deleteFirst => 'Спочатку виберіть файли для видалення';

  @override
  String get download => 'ЗАВАНТАЖИТИ';

  @override
  String get delete => 'ВИДАЛИТИ';

  @override
  String get cancel => 'Скасувати';

  @override
  String get selectFiles => 'Вибрати файли';

  @override
  String get selectAllDelete => 'Вибрати всі та видалити';

  @override
  String get noFilesFound => 'Файли не знайдено';

  @override
  String get clearFilters => 'Скинути фільтри';

  @override
  String get connected => 'Підключено';

  @override
  String get disconnected => 'Немає звʼязку';

  @override
  String get loading => 'Завантаження...';

  @override
  String get about => 'Про програму';

  @override
  String get savedCameras => 'Збережені камери';

  @override
  String get noSavedCameras => 'Немає збережених камер.';

  @override
  String get selectAll => 'Вибрати все';

  @override
  String get deselectAll => 'Зняти вибір';

  @override
  String get selectByDates => 'Вибрати за датами';

  @override
  String get showRaw => 'Показати RAW-файли';

  @override
  String get hideRaw => 'Сховати RAW-файли';

  @override
  String get info => 'Інфо';

  @override
  String get retryConnection => 'Повторити підключення';

  @override
  String get scanQr => 'Сканувати QR-код';

  @override
  String get connectWifi => 'Підключити WiFi';

  @override
  String get filterByDate => 'Фільтр за датою';

  @override
  String get allDates => 'Всі дати';

  @override
  String get dateRange => 'Діапазон дат';

  @override
  String get from => 'З...';

  @override
  String get to => 'По...';

  @override
  String get applyRange => 'Застосувати діапазон';

  @override
  String get noDatesAvailable => 'Немає доступних дат';

  @override
  String get downloading => 'Завантаження...';

  @override
  String get deletingFiles => 'Видалення файлів...';

  @override
  String get files => 'файлів';

  @override
  String get trademarkDisclaimer =>
      'Olympus і OM System — торговельні марки відповідних власників. Це неофіційний застосунок, не пов\'язаний з OM Digital Solutions.';

  @override
  String get rawOnly => 'Лише RAW';

  @override
  String get jpgOnly => 'Лише JPG';

  @override
  String get updateAvailable => 'Доступне оновлення';

  @override
  String updateVersionAvailable(String value) {
    return 'Доступна версія Camera WiFi Manager $value.';
  }

  @override
  String get whatsNew => 'Що нового';

  @override
  String get downloadUpdateBackground => 'Завантажити це оновлення у фоні?';

  @override
  String get later => 'Пізніше';

  @override
  String get update => 'Оновити';

  @override
  String get allowUpdateInstall =>
      'Дозвольте Camera WiFi Manager встановлювати оновлення та поверніться до застосунку.';

  @override
  String get notificationsDisabled =>
      'Сповіщення вимкнені. Прогрес і кнопка встановлення будуть видимі прямо в Camera WiFi Manager.';

  @override
  String get updateStarted =>
      'Завантаження оновлення почалося. Автопідключення до камери призупинено до завершення.';

  @override
  String get installerUnavailable =>
      'Не вдалося відкрити інсталятор. Натисніть «Встановити», щоб повторити.';

  @override
  String get backgroundDownloadFinished => 'Фонове завантаження завершено.';

  @override
  String get noDownloadedFiles =>
      'У поточному списку немає завантажених файлів.';

  @override
  String get filesQueued => 'Файли додано до черги завантажень.';

  @override
  String get updateDownloaded => 'Оновлення завантажено';

  @override
  String updateReady(String value) {
    return 'Camera WiFi Manager $value готовий до встановлення.';
  }

  @override
  String get updateDownloadFailed => 'Помилка завантаження оновлення';

  @override
  String get apkDownloadFailed =>
      'Не вдалося завантажити APK. Перевірте інтернет і повторіть.';

  @override
  String get updatePaused => 'Оновлення призупинено';

  @override
  String get waitingInternet =>
      'Очікування інтернету. Не підключайтеся до Wi‑Fi камери, доки APK не завантажиться.';

  @override
  String get androidDownloadPaused =>
      'Android призупинив завантаження та автоматично спробує знову.';

  @override
  String get downloadingUpdate => 'Завантаження оновлення';

  @override
  String get keepInternet =>
      'Залиште підключення до інтернету. Автопідключення до камери тимчасово вимкнено.';

  @override
  String get preparingDownload => 'Підготовка завантаження…';

  @override
  String installVersion(String value) {
    return 'Встановити $value';
  }

  @override
  String get retry => 'Повторити';

  @override
  String get cancelUpdateConnect =>
      'Скасувати оновлення і підключитися до камери';

  @override
  String get selectDownloaded => 'Вибрати завантажені';

  @override
  String get listView => 'Список';

  @override
  String get gridView => 'Сітка';

  @override
  String get refreshGallery => 'Оновити галерею';

  @override
  String get aboutApp => 'Про застосунок';

  @override
  String get tryDemo => 'Демонстраційний режим';

  @override
  String selectedCount(String value) {
    return 'Вибрано: $value';
  }

  @override
  String get cancelSelection => 'Скасувати вибір';

  @override
  String get downloadSelected => 'Завантажити вибрані';

  @override
  String get deleteSelected => 'Видалити вибрані';

  @override
  String get connectCamera => 'Підключитися до камери';

  @override
  String get moreActions => 'Інші дії';

  @override
  String get connecting => 'Підключення до камери…';

  @override
  String get downloadTooltip => 'Завантажити';

  @override
  String get deleteTooltip => 'Видалити';

  @override
  String get queuedForDownload => 'У черзі завантаження';

  @override
  String queuedFile(String value) {
    return 'У черзі: $value';
  }

  @override
  String get downloadRetry => 'Помилка завантаження. Натисніть для повтору.';

  @override
  String get failedPreview => 'Не вдалося завантажити перегляд';

  @override
  String get loadingPreview => 'Завантаження перегляду…';

  @override
  String get finishDownloads =>
      'Дочекайтеся завантажень перед видаленням файлів камери.';

  @override
  String get deleteFailed => 'Помилка видалення';

  @override
  String deleteConfirmFile(String value) {
    return 'Видалити $value? Це неможливо скасувати!';
  }

  @override
  String downloadConfirmCount(String value, String size) {
    return 'Завантажити файлів: $value ($size)?';
  }

  @override
  String deleteConfirmCount(String value, String size) {
    return 'Видалити файлів: $value ($size)? Це неможливо скасувати!';
  }

  @override
  String deleteResults(String value, String failed) {
    return 'Видалено: $value; помилок: $failed';
  }

  @override
  String get connectionFailed =>
      'Не вдалося підключитися. Перевірте Wi-Fi камери та дозволи.';

  @override
  String get unknownQr => 'Невідомий формат QR';

  @override
  String connectInstructions(String value) {
    return 'Підключіться до $value у налаштуваннях Wi-Fi, поверніться й натисніть «Готово».';
  }

  @override
  String get connect => 'Підключитися';

  @override
  String get showInstructions => 'Показати інструкцію підключення';

  @override
  String get done => 'Готово';

  @override
  String get password => 'Пароль';

  @override
  String get cameraPermissionExplanation =>
      'Камера потрібна лише для сканування QR-коду. Можна вибрати збережену камеру або ввести дані Wi-Fi.';

  @override
  String get allowCamera => 'Дозволити камеру';

  @override
  String get permissionTitle => 'Доступ до Wi-Fi камери';

  @override
  String get nearbyExplanation =>
      'Доступ до пристроїв поблизу потрібен для підключення до камери. На Android 12 і старіших для Wi-Fi потрібен дозвіл геолокації. Застосунок не визначає ваше місцезнаходження.';

  @override
  String get continueAction => 'Продовжити';

  @override
  String get privacyPolicy => 'Політика конфіденційності';

  @override
  String get appDescription => 'Wi-Fi менеджер файлів камер Olympus/OM System.';

  @override
  String changelogVersion(String value) {
    return 'Зміни v$value';
  }

  @override
  String get systemLanguage => 'Системна';

  @override
  String get demoMode => 'Деморежим';

  @override
  String get demoExplanation =>
      'Лише імітація. Без камери, мережі та змін реальних файлів.';

  @override
  String get demoDownloadComplete => 'Імітацію завантаження завершено';

  @override
  String get demoDeleteConfirm => 'Видалити демофайли?';

  @override
  String queueProgress(String done, String total, String remaining) {
    return 'Завантаження: $done із $total · залишилось $remaining';
  }

  @override
  String queueFailed(String value) {
    return 'Помилок: $value';
  }

  @override
  String queueCurrent(String value) {
    return 'Зараз: $value';
  }

  @override
  String get resumeDownloads => 'Продовжити завантаження';

  @override
  String get cancelDownloads => 'Скасувати завантаження';

  @override
  String get resumeFailed => 'Не вдалося продовжити завантаження';

  @override
  String get originalCameraRequired =>
      'Для продовження підключіть початкову камеру. Стару чергу без ідентифікатора потрібно скасувати й додати знову.';

  @override
  String get nativeDownloadingTitle => 'Camera WiFi Manager — завантаження';

  @override
  String get nativeCompleteTitle =>
      'Camera WiFi Manager — завантаження завершено';

  @override
  String nativeFilesDownloaded(String value) {
    return 'Завантажено файлів: $value';
  }

  @override
  String nativeDownloadFailures(String value, String failed) {
    return 'Завантажено: $value; помилок: $failed';
  }

  @override
  String get nativeStarting => 'Початок завантаження…';

  @override
  String get nativeProgressChannel => 'Завантаження з камери';

  @override
  String get nativeProgressDescription => 'Перебіг завантаження фото та відео';

  @override
  String get nativeCompleteChannel => 'Завантаження завершено';

  @override
  String get nativeCompleteDescription =>
      'Сповіщення про завершення завантажень з камери';

  @override
  String get aboutChangelog => '• Camera WiFi Manager тепер у Google Play. На сайті та в README є посилання й QR-код для завантаження.';

  @override
  String get debugInformation => 'Діагностика';

  @override
  String get refresh => 'Оновити';

  @override
  String get debugCopied => 'Звіт скопійовано до буфера обміну.';

  @override
  String get copyDebugReport => 'Копіювати повний звіт';

  @override
  String get diagnosticsFailed => 'Не вдалося зібрати діагностику.';

  @override
  String get diagnosticsTip =>
      'Утримуйте чотири пальці на екрані близько 0,35 секунди, щоб відкрити діагностику.';

  @override
  String get staleProcess =>
      'Процес запущено до оновлення APK. Перезапустіть застосунок.';

  @override
  String get versionMismatch =>
      'Версія пакета Android не збігається з версією коду Dart.';

  @override
  String versionConsistent(String value, String build) {
    return 'Версія узгоджена: $value (збірка $build).';
  }

  @override
  String get aboutDiagnosticsHint =>
      'Про застосунок. Утримуйте для діагностики.';

  @override
  String get browserWifiExplanation =>
      'Браузер не може перемкнути Wi-Fi автоматично. Підключіться до камери в налаштуваннях системи та поверніться.';

  @override
  String get nativeUpdateReady => 'Оновлення Camera WiFi Manager готове';

  @override
  String get nativeUpdateInstall => 'Натисніть для встановлення оновлення';

  @override
  String get nativeUpdateFailed => 'Збій оновлення Camera WiFi Manager';

  @override
  String get nativeUpdateRetry =>
      'Відкрийте застосунок і повторіть за наявності інтернету';

  @override
  String get nativeUpdateChannel => 'Оновлення застосунку';

  @override
  String get nativeUpdateDescription => 'Сповіщення про готовність оновлення';

  @override
  String get nativeUpdating => 'Завантаження оновлення застосунку';

  @override
  String get diagnosticApplication => 'Застосунок';

  @override
  String get diagnosticRuntimePackageVersion => 'Встановлена версія';

  @override
  String get diagnosticDartSourceConstants => 'Версія в коді Dart';

  @override
  String get diagnosticPackageName => 'Назва пакета';

  @override
  String get diagnosticFlavor => 'Варіант застосунку';

  @override
  String get diagnosticBuildType => 'Тип збірки';

  @override
  String get diagnosticExternalUpdaterEnabled => 'Зовнішні оновлення ввімкнено';

  @override
  String get diagnosticProcessStaleAfterInstall =>
      'Процес застарів після встановлення';

  @override
  String get diagnosticProcessStarted => 'Запуск процесу';

  @override
  String get diagnosticPackageLastUpdated => 'Останнє оновлення';

  @override
  String get diagnosticPackageFirstInstalled => 'Перше встановлення';

  @override
  String get diagnosticInstaller => 'Інсталятор';

  @override
  String get diagnosticBuild => 'Збірка';

  @override
  String get diagnosticBuildTimeUTC => 'Час збірки UTC';

  @override
  String get diagnosticGitCommit => 'Коміт Git';

  @override
  String get diagnosticDeviceAndroid => 'Пристрій / Android';

  @override
  String get diagnosticManufacturer => 'Виробник';

  @override
  String get diagnosticBrand => 'Бренд';

  @override
  String get diagnosticModel => 'Модель';

  @override
  String get diagnosticDevice => 'Пристрій';

  @override
  String get diagnosticProduct => 'Продукт';

  @override
  String get diagnosticHardware => 'Обладнання';

  @override
  String get diagnosticAPILevel => 'Рівень API';

  @override
  String get diagnosticSecurityPatch => 'Оновлення безпеки';

  @override
  String get diagnosticBuildID => 'Ідентифікатор збірки';

  @override
  String get diagnostic64BitProcess => '64-бітний процес';

  @override
  String get diagnosticLocale => 'Мова системи';

  @override
  String get diagnosticTimeZone => 'Часовий пояс';

  @override
  String get diagnosticDisplayResources => 'Екран / ресурси';

  @override
  String get diagnosticPhysicalDisplay => 'Роздільність екрана';

  @override
  String get diagnosticDensity => 'Щільність пікселів';

  @override
  String get diagnosticMemoryAvailable => 'Вільна пам’ять';

  @override
  String get diagnosticMemoryTotal => 'Усього пам’яті';

  @override
  String get diagnosticLowMemoryFlag => 'Нестача пам’яті';

  @override
  String get diagnosticStorageAvailable => 'Вільне місце';

  @override
  String get diagnosticStorageTotal => 'Обсяг накопичувача';

  @override
  String get diagnosticBattery => 'Заряд батареї';

  @override
  String get diagnosticIgnoringBatteryOptimizations => 'Без обмежень батареї';

  @override
  String get diagnosticNetworkCamera => 'Мережа / камера';

  @override
  String get diagnosticWiFiSSID => 'SSID Wi-Fi';

  @override
  String get diagnosticDeviceWiFiIP => 'IP пристрою у Wi-Fi';

  @override
  String get diagnosticActiveTransports => 'Активні підключення';

  @override
  String get diagnosticNetworkValidated => 'Мережу перевірено';

  @override
  String get diagnosticNetworkMetered => 'Обмежений трафік';

  @override
  String get diagnosticCameraEndpoint => 'Адреса API камери';

  @override
  String get diagnosticCameraIP => 'IP камери';

  @override
  String get diagnosticSavedCameras => 'Збережені камери';

  @override
  String get diagnosticApplicationState => 'Стан застосунку';

  @override
  String get diagnosticBackgroundDownloadRunning =>
      'Фонове завантаження працює';

  @override
  String get diagnosticDownloadedHistoryEntries =>
      'Записів в історії завантажень';

  @override
  String get diagnosticExternalUpdateSupportedNow =>
      'Зовнішнє оновлення доступне';

  @override
  String get diagnosticPermissions => 'Дозволи';

  @override
  String get diagnosticProcess => 'Процес';

  @override
  String get diagnosticDeviceUptime => 'Час роботи пристрою';

  @override
  String get diagnosticDebuggablePackage => 'Налагодження дозволено';

  @override
  String get diagnosticNativeLibraryDir => 'Каталог нативних бібліотек';

  @override
  String get diagnosticDeclaredPermissions => 'Заявлені дозволи';

  @override
  String get diagnosticUnknown => 'невідомо';

  @override
  String get diagnosticUnavailable => 'недоступно';

  @override
  String get diagnosticYes => 'так';

  @override
  String get diagnosticNo => 'ні';

  @override
  String get diagnosticGRANTED => 'ДОЗВОЛЕНО';

  @override
  String get diagnosticDenied => 'заборонено';

  @override
  String get diagnosticNone => 'немає';
  @override
  String get helpTitle => 'Допомога та інформація';

  @override
  String get helpConnectTitle => 'Підключення камери';

  @override
  String get helpConnectBody => 'Увімкніть Wi-Fi на камері та відкрийте QR-код підключення. На Android виберіть сканування QR і надайте запитані дозволи. Відскануйте екран камери та дотримуйтеся підказок. На комп’ютері або у браузері підключіться до Wi-Fi камери в системних налаштуваннях і повторіть підключення.';

  @override
  String get helpDemoBody => 'Виберіть деморежим, щоб переглянути галерею без камери. Гортайте прев’ю, перемикайте сітку та список, фільтруйте за форматом і датою. Завантаження й видалення імітуються.';

  @override
  String get helpDownloadBody => 'Виберіть файли для завантаження. На Android стежте за прогресом у сповіщенні. Перед видаленням оригіналів перевірте повноту завантажених файлів. Видалення з камери незворотне.';

  @override
  String get helpTroubleshootTitle => 'Проблеми підключення';

  @override
  String get helpTroubleshootBody => 'Не допускайте засинання камери та вимкнення Wi-Fi. Переконайтеся, що пристрій підключений до мережі камери, навіть без Інтернету. Перевірте дозволи Wi-Fi, повторіть підключення та перевірте карту пам’яті, якщо список файлів не читається.';

  @override
  String get helpLinkFailed => 'Не вдалося відкрити вміст.';

  @override
  String get helpPolicyEnglish => 'Повний локальний текст політики наведено англійською мовою.';

  @override
  String get helpOnlinePolicy => 'Відкрити політику на сайті';

  @override
  String get cameraTools => 'Можливості камери';

  @override
  String get favoriteShots => 'Вибране';

  @override
  String get pairedShots => 'Об’єднувати RAW + JPEG';

  @override
  String get fileDetails => 'Відомості про файл';

  @override
  String get lockedShots => 'Захищено';

  @override
  String get missingCopy => 'Немає запису про завантаження';

  @override
  String get resultUnknown => 'Не підтверджено';

  @override
  String get cardChanged => 'Перевірте камеру й SD-карту та оновіть список';

  @override
  String get queueBusy => 'Спершу завершіть або скасуйте завантаження';

  @override
  String get rawFavorites => 'Завантажити вибрані RAW';

  @override
  String get selectedOnly => 'Буде видалено лише показані файли.';

  @override
  String get shareMarked => 'Позначено на камері';

  @override
  String get bleSearch => 'Шукаємо камеру через Bluetooth…';

  @override
  String get bleWake => 'Пробуджуємо камеру…';

  @override
  String get bleConnect => 'Підключаємося через Bluetooth…';

  @override
  String get bleStartWifi => 'Вмикаємо Wi-Fi камери…';

  @override
  String get bleFallback => 'Bluetooth недоступний. Пробуємо Wi-Fi…';

  @override
  String get bleDenied => 'Камера відхилила код Bluetooth. Знову відскануйте QR-код камери.';

  @override
  String get bleStandby => 'Перевірте Bluetooth і режим очікування після вимкнення камери або увімкніть Wi-Fi вручну.';
}
