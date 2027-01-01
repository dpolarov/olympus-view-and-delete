// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'Camera WiFi Manager';

  @override
  String get checkingCamera => 'Проверка камеры...';

  @override
  String connectingTo(Object name) {
    return 'Подключение к $name...';
  }

  @override
  String get wifiConnected => 'WiFi подключен, соединение с камерой...';

  @override
  String get wifiFailed => 'Ошибка подключения к WiFi';

  @override
  String get cannotConnect =>
      'Не удалось подключиться к камере.\nСначала подключитесь к WiFi камеры.';

  @override
  String get retrying => 'Повтор...';

  @override
  String get loadingCameraInfo => 'Загрузка информации о камере...';

  @override
  String get loadingFileList => 'Загрузка списка файлов...';

  @override
  String get downloadFiles => 'Скачать файлы';

  @override
  String get deleteFiles => 'Удалить файлы';

  @override
  String get downloadFirst => 'Сначала выберите файлы для скачивания';

  @override
  String get deleteFirst => 'Сначала выберите файлы для удаления';

  @override
  String get download => 'СКАЧАТЬ';

  @override
  String get delete => 'УДАЛИТЬ';

  @override
  String get cancel => 'Отмена';

  @override
  String get selectFiles => 'Выбрать файлы';

  @override
  String get selectAllDelete => 'Выбрать все и удалить';

  @override
  String get noFilesFound => 'Файлы не найдены';

  @override
  String get clearFilters => 'Сбросить фильтры';

  @override
  String get connected => 'Подключено';

  @override
  String get disconnected => 'Нет связи';

  @override
  String get loading => 'Загрузка...';

  @override
  String get about => 'О программе';

  @override
  String get savedCameras => 'Сохранённые камеры';

  @override
  String get noSavedCameras => 'Нет сохранённых камер.';

  @override
  String get selectAll => 'Выбрать всё';

  @override
  String get deselectAll => 'Снять выделение';

  @override
  String get selectByDates => 'Выделить по датам';

  @override
  String get showRaw => 'Показать RAW-файлы';

  @override
  String get hideRaw => 'Скрыть RAW-файлы';

  @override
  String get info => 'Инфо';

  @override
  String get retryConnection => 'Повторить подключение';

  @override
  String get scanQr => 'Сканировать QR-код';

  @override
  String get connectWifi => 'Подключить WiFi';

  @override
  String get filterByDate => 'Фильтр по дате';

  @override
  String get allDates => 'Все даты';

  @override
  String get dateRange => 'Диапазон дат';

  @override
  String get from => 'С...';

  @override
  String get to => 'По...';

  @override
  String get applyRange => 'Применить диапазон';

  @override
  String get noDatesAvailable => 'Нет доступных дат';

  @override
  String get downloading => 'Скачивание...';

  @override
  String get deletingFiles => 'Удаление файлов...';

  @override
  String get files => 'файлов';

  @override
  String get trademarkDisclaimer =>
      'Olympus и OM System — товарные знаки соответствующих владельцев. Это неофициальное приложение, не связанное с OM Digital Solutions.';

  @override
  String get rawOnly => 'Только RAW';

  @override
  String get jpgOnly => 'Только JPG';

  @override
  String get updateAvailable => 'Доступно обновление';

  @override
  String updateVersionAvailable(String value) {
    return 'Доступна версия Camera WiFi Manager $value.';
  }

  @override
  String get whatsNew => 'Что нового';

  @override
  String get downloadUpdateBackground => 'Скачать это обновление в фоне?';

  @override
  String get later => 'Позже';

  @override
  String get update => 'Обновить';

  @override
  String get allowUpdateInstall =>
      'Разрешите Camera WiFi Manager устанавливать обновления и вернитесь в приложение.';

  @override
  String get notificationsDisabled =>
      'Уведомления отключены. Прогресс и кнопка установки будут видны прямо в Camera WiFi Manager.';

  @override
  String get updateStarted =>
      'Скачивание обновления началось. Автоподключение к камере приостановлено до завершения.';

  @override
  String get installerUnavailable =>
      'Не удалось открыть установщик. Нажмите кнопку «Установить», чтобы повторить.';

  @override
  String get backgroundDownloadFinished => 'Фоновое скачивание завершено.';

  @override
  String get noDownloadedFiles => 'В текущем списке нет скачанных файлов.';

  @override
  String get filesQueued => 'Файлы добавлены в очередь загрузок.';

  @override
  String get updateDownloaded => 'Обновление скачано';

  @override
  String updateReady(String value) {
    return 'Camera WiFi Manager $value готов к установке.';
  }

  @override
  String get updateDownloadFailed => 'Ошибка скачивания обновления';

  @override
  String get apkDownloadFailed =>
      'Не удалось скачать APK. Проверьте подключение к интернету и повторите.';

  @override
  String get updatePaused => 'Обновление приостановлено';

  @override
  String get waitingInternet =>
      'Ожидание интернета. Не подключайтесь к Wi‑Fi камеры, пока APK не будет скачан.';

  @override
  String get androidDownloadPaused =>
      'Android приостановил скачивание и автоматически попробует снова.';

  @override
  String get downloadingUpdate => 'Скачивание обновления';

  @override
  String get keepInternet =>
      'Оставьте подключение к интернету. Автоподключение к камере временно отключено.';

  @override
  String get preparingDownload => 'Подготовка скачивания…';

  @override
  String installVersion(String value) {
    return 'Установить $value';
  }

  @override
  String get retry => 'Повторить';

  @override
  String get cancelUpdateConnect =>
      'Отменить обновление и подключиться к камере';

  @override
  String get selectDownloaded => 'Выделить скачанные';

  @override
  String get listView => 'Список';

  @override
  String get gridView => 'Сетка';

  @override
  String get refreshGallery => 'Обновить галерею';

  @override
  String get aboutApp => 'О программе';

  @override
  String get tryDemo => 'Демонстрационный режим';

  @override
  String selectedCount(String value) {
    return 'Выбрано: $value';
  }

  @override
  String get cancelSelection => 'Отменить выделение';

  @override
  String get downloadSelected => 'Скачать выбранные';

  @override
  String get deleteSelected => 'Удалить выбранные';

  @override
  String get connectCamera => 'Подключиться к камере';

  @override
  String get moreActions => 'Другие действия';

  @override
  String get connecting => 'Подключение к камере…';

  @override
  String get downloadTooltip => 'Скачать';

  @override
  String get deleteTooltip => 'Удалить';

  @override
  String get queuedForDownload => 'В очереди загрузки';

  @override
  String queuedFile(String value) {
    return 'В очереди: $value';
  }

  @override
  String get downloadRetry => 'Ошибка загрузки. Нажмите для повтора.';

  @override
  String get failedPreview => 'Не удалось загрузить превью';

  @override
  String get loadingPreview => 'Загрузка превью…';

  @override
  String get finishDownloads =>
      'Дождитесь загрузок перед удалением файлов камеры.';

  @override
  String get deleteFailed => 'Ошибка удаления';

  @override
  String deleteConfirmFile(String value) {
    return 'Удалить $value? Это нельзя отменить!';
  }

  @override
  String downloadConfirmCount(String value, String size) {
    return 'Скачать файлов: $value ($size)?';
  }

  @override
  String deleteConfirmCount(String value, String size) {
    return 'Удалить файлов: $value ($size)? Это нельзя отменить!';
  }

  @override
  String deleteResults(String value, String failed) {
    return 'Удалено: $value; ошибок: $failed';
  }

  @override
  String get connectionFailed =>
      'Не удалось подключиться. Проверьте Wi-Fi камеры и разрешения.';

  @override
  String get unknownQr => 'Неизвестный формат QR';

  @override
  String connectInstructions(String value) {
    return 'Подключитесь к $value в настройках Wi-Fi, вернитесь и нажмите «Готово».';
  }

  @override
  String get connect => 'Подключиться';

  @override
  String get showInstructions => 'Показать инструкцию подключения';

  @override
  String get done => 'Готово';

  @override
  String get password => 'Пароль';

  @override
  String get cameraPermissionExplanation =>
      'Камера нужна только для сканирования QR-кода. Можно выбрать сохранённую камеру или ввести данные Wi-Fi.';

  @override
  String get allowCamera => 'Разрешить камеру';

  @override
  String get permissionTitle => 'Доступ к Wi-Fi камеры';

  @override
  String get nearbyExplanation =>
      'Доступ к устройствам поблизости нужен для подключения к камере. На Android 12 и старше для Wi-Fi требуется разрешение геолокации. Приложение не определяет ваше местоположение.';

  @override
  String get continueAction => 'Продолжить';

  @override
  String get privacyPolicy => 'Политика конфиденциальности';

  @override
  String get appDescription => 'Wi-Fi менеджер файлов камер Olympus/OM System.';

  @override
  String changelogVersion(String value) {
    return 'Изменения v$value';
  }

  @override
  String get systemLanguage => 'Системный';

  @override
  String get demoMode => 'Деморежим';

  @override
  String get demoExplanation =>
      'Только имитация. Без камеры, сети и изменения реальных файлов.';

  @override
  String get demoDownloadComplete => 'Имитация загрузки завершена';

  @override
  String get demoDeleteConfirm => 'Удалить демофайлы?';

  @override
  String queueProgress(String done, String total, String remaining) {
    return 'Загрузка: $done из $total · осталось $remaining';
  }

  @override
  String queueFailed(String value) {
    return 'Ошибок: $value';
  }

  @override
  String queueCurrent(String value) {
    return 'Сейчас: $value';
  }

  @override
  String get resumeDownloads => 'Продолжить загрузки';

  @override
  String get cancelDownloads => 'Отменить загрузки';

  @override
  String get resumeFailed => 'Не удалось продолжить загрузки';

  @override
  String get originalCameraRequired =>
      'Для продолжения подключите исходную камеру. Старую очередь без идентификатора нужно отменить и добавить заново.';

  @override
  String get nativeDownloadingTitle => 'Camera WiFi Manager — загрузка';

  @override
  String get nativeCompleteTitle => 'Camera WiFi Manager — загрузка завершена';

  @override
  String nativeFilesDownloaded(String value) {
    return 'Скачано файлов: $value';
  }

  @override
  String nativeDownloadFailures(String value, String failed) {
    return 'Скачано: $value; ошибок: $failed';
  }

  @override
  String get nativeStarting => 'Начало загрузки…';

  @override
  String get nativeProgressChannel => 'Загрузки с камеры';

  @override
  String get nativeProgressDescription => 'Прогресс загрузки фото и видео';

  @override
  String get nativeCompleteChannel => 'Загрузка завершена';

  @override
  String get nativeCompleteDescription =>
      'Уведомления о завершении загрузок с камеры';

  @override
  String get aboutChangelog => '• Camera WiFi Manager теперь в Google Play. На сайте и в README появились ссылка и QR-код для скачивания.';

  @override
  String get debugInformation => 'Диагностика';

  @override
  String get refresh => 'Обновить';

  @override
  String get debugCopied => 'Отчёт скопирован в буфер обмена.';

  @override
  String get copyDebugReport => 'Копировать полный отчёт';

  @override
  String get diagnosticsFailed => 'Не удалось собрать диагностику.';

  @override
  String get diagnosticsTip =>
      'Удерживайте четыре пальца на экране около 0,35 секунды, чтобы открыть диагностику.';

  @override
  String get staleProcess =>
      'Процесс запущен до обновления APK. Перезапустите приложение.';

  @override
  String get versionMismatch =>
      'Версия пакета Android не совпадает с версией кода Dart.';

  @override
  String versionConsistent(String value, String build) {
    return 'Версия согласована: $value (сборка $build).';
  }

  @override
  String get aboutDiagnosticsHint =>
      'О приложении. Удерживайте для диагностики.';

  @override
  String get browserWifiExplanation =>
      'Браузер не может переключить Wi-Fi автоматически. Подключитесь к камере в настройках системы и вернитесь.';

  @override
  String get nativeUpdateReady => 'Обновление Camera WiFi Manager готово';

  @override
  String get nativeUpdateInstall => 'Нажмите для установки обновления';

  @override
  String get nativeUpdateFailed => 'Сбой обновления Camera WiFi Manager';

  @override
  String get nativeUpdateRetry =>
      'Откройте приложение и повторите при доступном интернете';

  @override
  String get nativeUpdateChannel => 'Обновления приложения';

  @override
  String get nativeUpdateDescription => 'Уведомления о готовности обновления';

  @override
  String get nativeUpdating => 'Загрузка обновления приложения';

  @override
  String get diagnosticApplication => 'Приложение';

  @override
  String get diagnosticRuntimePackageVersion => 'Установленная версия';

  @override
  String get diagnosticDartSourceConstants => 'Версия в коде Dart';

  @override
  String get diagnosticPackageName => 'Имя пакета';

  @override
  String get diagnosticFlavor => 'Вариант приложения';

  @override
  String get diagnosticBuildType => 'Тип сборки';

  @override
  String get diagnosticExternalUpdaterEnabled => 'Внешние обновления включены';

  @override
  String get diagnosticProcessStaleAfterInstall =>
      'Процесс устарел после установки';

  @override
  String get diagnosticProcessStarted => 'Запуск процесса';

  @override
  String get diagnosticPackageLastUpdated => 'Последнее обновление';

  @override
  String get diagnosticPackageFirstInstalled => 'Первая установка';

  @override
  String get diagnosticInstaller => 'Установщик';

  @override
  String get diagnosticBuild => 'Сборка';

  @override
  String get diagnosticBuildTimeUTC => 'Время сборки UTC';

  @override
  String get diagnosticGitCommit => 'Коммит Git';

  @override
  String get diagnosticDeviceAndroid => 'Устройство / Android';

  @override
  String get diagnosticManufacturer => 'Производитель';

  @override
  String get diagnosticBrand => 'Бренд';

  @override
  String get diagnosticModel => 'Модель';

  @override
  String get diagnosticDevice => 'Устройство';

  @override
  String get diagnosticProduct => 'Продукт';

  @override
  String get diagnosticHardware => 'Оборудование';

  @override
  String get diagnosticAPILevel => 'Уровень API';

  @override
  String get diagnosticSecurityPatch => 'Обновление безопасности';

  @override
  String get diagnosticBuildID => 'Идентификатор сборки';

  @override
  String get diagnostic64BitProcess => '64-битный процесс';

  @override
  String get diagnosticLocale => 'Язык системы';

  @override
  String get diagnosticTimeZone => 'Часовой пояс';

  @override
  String get diagnosticDisplayResources => 'Экран / ресурсы';

  @override
  String get diagnosticPhysicalDisplay => 'Разрешение экрана';

  @override
  String get diagnosticDensity => 'Плотность пикселей';

  @override
  String get diagnosticMemoryAvailable => 'Свободная память';

  @override
  String get diagnosticMemoryTotal => 'Всего памяти';

  @override
  String get diagnosticLowMemoryFlag => 'Нехватка памяти';

  @override
  String get diagnosticStorageAvailable => 'Свободное место';

  @override
  String get diagnosticStorageTotal => 'Объём накопителя';

  @override
  String get diagnosticBattery => 'Заряд батареи';

  @override
  String get diagnosticIgnoringBatteryOptimizations =>
      'Без ограничений батареи';

  @override
  String get diagnosticNetworkCamera => 'Сеть / камера';

  @override
  String get diagnosticWiFiSSID => 'SSID Wi-Fi';

  @override
  String get diagnosticDeviceWiFiIP => 'IP устройства в Wi-Fi';

  @override
  String get diagnosticActiveTransports => 'Активные подключения';

  @override
  String get diagnosticNetworkValidated => 'Сеть проверена';

  @override
  String get diagnosticNetworkMetered => 'Лимитный трафик';

  @override
  String get diagnosticCameraEndpoint => 'Адрес API камеры';

  @override
  String get diagnosticCameraIP => 'IP камеры';

  @override
  String get diagnosticSavedCameras => 'Сохранённые камеры';

  @override
  String get diagnosticApplicationState => 'Состояние приложения';

  @override
  String get diagnosticBackgroundDownloadRunning => 'Фоновая загрузка работает';

  @override
  String get diagnosticDownloadedHistoryEntries => 'Записей в истории загрузок';

  @override
  String get diagnosticExternalUpdateSupportedNow =>
      'Внешнее обновление доступно';

  @override
  String get diagnosticPermissions => 'Разрешения';

  @override
  String get diagnosticProcess => 'Процесс';

  @override
  String get diagnosticDeviceUptime => 'Время работы устройства';

  @override
  String get diagnosticDebuggablePackage => 'Отладка разрешена';

  @override
  String get diagnosticNativeLibraryDir => 'Каталог нативных библиотек';

  @override
  String get diagnosticDeclaredPermissions => 'Заявленные разрешения';

  @override
  String get diagnosticUnknown => 'неизвестно';

  @override
  String get diagnosticUnavailable => 'недоступно';

  @override
  String get diagnosticYes => 'да';

  @override
  String get diagnosticNo => 'нет';

  @override
  String get diagnosticGRANTED => 'РАЗРЕШЕНО';

  @override
  String get diagnosticDenied => 'запрещено';

  @override
  String get diagnosticNone => 'нет';
  @override
  String get helpTitle => 'Помощь и информация';

  @override
  String get helpConnectTitle => 'Подключение камеры';

  @override
  String get helpConnectBody => 'Включите Wi-Fi на камере и откройте её QR-код подключения. На Android выберите сканирование QR и предоставьте запрошенные разрешения. Отсканируйте экран камеры и следуйте подсказкам. На компьютере или в браузере подключитесь к Wi-Fi камеры в системных настройках и повторите подключение.';

  @override
  String get helpDemoBody => 'Выберите демо-режим для знакомства с галереей без камеры. Листайте превью, переключайте сетку и список, фильтруйте по формату и дате. Загрузка и удаление имитируются.';

  @override
  String get helpDownloadBody => 'Выберите файлы для скачивания. На Android следите за прогрессом в уведомлении. Перед удалением оригиналов убедитесь, что файлы скачаны полностью. Удаление с камеры необратимо.';

  @override
  String get helpTroubleshootTitle => 'Проблемы подключения';

  @override
  String get helpTroubleshootBody => 'Не допускайте перехода камеры в сон и выключения Wi-Fi. Убедитесь, что устройство подключено к сети камеры, даже если в ней нет Интернета. Проверьте разрешения Wi-Fi, повторите подключение и проверьте карту памяти, если список файлов не читается.';

  @override
  String get helpLinkFailed => 'Не удалось открыть содержимое.';

  @override
  String get helpPolicyEnglish => 'Полный локальный текст политики предоставлен на английском языке.';

  @override
  String get helpOnlinePolicy => 'Открыть политику на сайте';

  @override
  String get cameraTools => 'Возможности камеры';

  @override
  String get favoriteShots => 'Избранное';

  @override
  String get pairedShots => 'Объединять RAW + JPEG';

  @override
  String get fileDetails => 'Сведения о файле';

  @override
  String get lockedShots => 'Защищено';

  @override
  String get missingCopy => 'Нет отметки о скачивании';

  @override
  String get resultUnknown => 'Не подтверждено';

  @override
  String get cardChanged => 'Проверьте камеру и карту SD, затем обновите список';

  @override
  String get queueBusy => 'Сначала завершите или отмените загрузки';

  @override
  String get rawFavorites => 'Скачать RAW из избранного';

  @override
  String get selectedOnly => 'Удалятся только показанные файлы.';

  @override
  String get shareMarked => 'Отмечено на камере';

  @override
  String get bleSearch => 'Ищем камеру по Bluetooth…';

  @override
  String get bleWake => 'Пробуждаем камеру…';

  @override
  String get bleConnect => 'Подключаемся по Bluetooth…';

  @override
  String get bleStartWifi => 'Включаем Wi-Fi камеры…';

  @override
  String get bleFallback => 'Bluetooth недоступен. Пробуем Wi-Fi…';

  @override
  String get bleDenied => 'Камера отклонила код Bluetooth. Отсканируйте QR-код камеры заново.';

  @override
  String get bleStandby => 'Проверьте Bluetooth и режим ожидания при выключенном питании на камере или включите её Wi-Fi вручную.';
}
