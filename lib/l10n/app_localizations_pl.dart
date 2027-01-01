// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Polish (`pl`).
class AppLocalizationsPl extends AppLocalizations {
  AppLocalizationsPl([String locale = 'pl']) : super(locale);

  @override
  String get appTitle => 'Camera WiFi Manager';

  @override
  String get checkingCamera => 'Sprawdzanie aparatu…';

  @override
  String connectingTo(Object name) {
    return 'Łączenie z $name…';
  }

  @override
  String get wifiConnected => 'Połączono z Wi-Fi, wyszukiwanie aparatu…';

  @override
  String get wifiFailed => 'Błąd połączenia Wi-Fi';

  @override
  String get cannotConnect =>
      'Nie można połączyć się z aparatem.\nNajpierw połącz się z jego siecią Wi-Fi.';

  @override
  String get retrying => 'Ponawianie…';

  @override
  String get loadingCameraInfo => 'Wczytywanie informacji o aparacie…';

  @override
  String get loadingFileList => 'Wczytywanie listy plików…';

  @override
  String get downloadFiles => 'Pobierz pliki';

  @override
  String get deleteFiles => 'Usuń pliki';

  @override
  String get downloadFirst => 'Najpierw wybierz pliki do pobrania';

  @override
  String get deleteFirst => 'Najpierw wybierz pliki do usunięcia';

  @override
  String get download => 'POBIERZ';

  @override
  String get delete => 'USUŃ';

  @override
  String get cancel => 'Anuluj';

  @override
  String get selectFiles => 'Wybierz pliki';

  @override
  String get selectAllDelete => 'Zaznacz wszystko i usuń';

  @override
  String get noFilesFound => 'Nie znaleziono plików';

  @override
  String get clearFilters => 'Wyczyść filtry';

  @override
  String get connected => 'Połączono';

  @override
  String get disconnected => 'Rozłączono';

  @override
  String get loading => 'Wczytywanie…';

  @override
  String get about => 'O aplikacji';

  @override
  String get savedCameras => 'Zapisane aparaty';

  @override
  String get noSavedCameras => 'Nie zapisano jeszcze aparatów.';

  @override
  String get selectAll => 'Zaznacz wszystko';

  @override
  String get deselectAll => 'Odznacz wszystko';

  @override
  String get selectByDates => 'Zaznacz według dat';

  @override
  String get showRaw => 'Pokaż pliki RAW';

  @override
  String get hideRaw => 'Ukryj pliki RAW';

  @override
  String get info => 'Informacje';

  @override
  String get retryConnection => 'Ponów połączenie';

  @override
  String get scanQr => 'Zeskanuj kod QR';

  @override
  String get connectWifi => 'Połącz z Wi-Fi';

  @override
  String get filterByDate => 'Filtruj według daty';

  @override
  String get allDates => 'Wszystkie daty';

  @override
  String get dateRange => 'Zakres dat';

  @override
  String get from => 'Od…';

  @override
  String get to => 'Do…';

  @override
  String get applyRange => 'Zastosuj zakres';

  @override
  String get noDatesAvailable => 'Brak dostępnych dat';

  @override
  String get downloading => 'Pobieranie…';

  @override
  String get deletingFiles => 'Usuwanie plików…';

  @override
  String get files => 'pliki';

  @override
  String get trademarkDisclaimer =>
      'Olympus i OM System są znakami towarowymi ich właścicieli. To nieoficjalna aplikacja niezwiązana z OM Digital Solutions.';

  @override
  String get rawOnly => 'Tylko RAW';

  @override
  String get jpgOnly => 'Tylko JPG';

  @override
  String get updateAvailable => 'Dostępna aktualizacja';

  @override
  String updateVersionAvailable(String value) {
    return 'Dostępna jest wersja Camera WiFi Manager $value.';
  }

  @override
  String get whatsNew => 'Co nowego';

  @override
  String get downloadUpdateBackground => 'Pobrać aktualizację w tle?';

  @override
  String get later => 'Później';

  @override
  String get update => 'Aktualizuj';

  @override
  String get allowUpdateInstall =>
      'Zezwól Camera WiFi Manager na instalowanie aktualizacji i wróć do aplikacji.';

  @override
  String get notificationsDisabled =>
      'Powiadomienia są wyłączone. Postęp i przycisk instalacji pozostaną widoczne w aplikacji.';

  @override
  String get updateStarted =>
      'Rozpoczęto pobieranie aktualizacji. Automatyczne łączenie z aparatem jest wstrzymane do zakończenia.';

  @override
  String get installerUnavailable =>
      'Nie można otworzyć instalatora. Spróbuj ponownie przyciskiem Zainstaluj.';

  @override
  String get backgroundDownloadFinished => 'Pobieranie w tle zakończone.';

  @override
  String get noDownloadedFiles => 'W tym widoku nie ma pobranych plików.';

  @override
  String get filesQueued => 'Pliki dodano do kolejki pobierania.';

  @override
  String get updateDownloaded => 'Aktualizacja pobrana';

  @override
  String updateReady(String value) {
    return 'Camera WiFi Manager $value jest gotowy do instalacji.';
  }

  @override
  String get updateDownloadFailed => 'Błąd pobierania aktualizacji';

  @override
  String get apkDownloadFailed =>
      'Nie można pobrać APK. Sprawdź połączenie z internetem i spróbuj ponownie.';

  @override
  String get updatePaused => 'Aktualizacja wstrzymana';

  @override
  String get waitingInternet =>
      'Oczekiwanie na internet. Nie łącz się z Wi-Fi aparatu przed pobraniem APK.';

  @override
  String get androidDownloadPaused =>
      'Android wstrzymał pobieranie i automatycznie spróbuje ponownie.';

  @override
  String get downloadingUpdate => 'Pobieranie aktualizacji';

  @override
  String get keepInternet =>
      'Utrzymuj połączenie z internetem. Automatyczne łączenie z aparatem jest tymczasowo wyłączone.';

  @override
  String get preparingDownload => 'Przygotowywanie pobierania…';

  @override
  String installVersion(String value) {
    return 'Zainstaluj $value';
  }

  @override
  String get retry => 'Spróbuj ponownie';

  @override
  String get cancelUpdateConnect => 'Anuluj aktualizację i połącz z aparatem';

  @override
  String get selectDownloaded => 'Wybierz pobrane';

  @override
  String get listView => 'Widok listy';

  @override
  String get gridView => 'Widok siatki';

  @override
  String get refreshGallery => 'Odśwież galerię';

  @override
  String get aboutApp => 'O Camera WiFi Manager';

  @override
  String get tryDemo => 'Wypróbuj tryb demonstracyjny';

  @override
  String selectedCount(String value) {
    return 'Wybrano: $value';
  }

  @override
  String get cancelSelection => 'Anuluj wybór';

  @override
  String get downloadSelected => 'Pobierz wybrane';

  @override
  String get deleteSelected => 'Usuń wybrane';

  @override
  String get connectCamera => 'Połącz z aparatem';

  @override
  String get moreActions => 'Więcej działań';

  @override
  String get connecting => 'Łączenie z aparatem…';

  @override
  String get downloadTooltip => 'Pobierz';

  @override
  String get deleteTooltip => 'Usuń';

  @override
  String get queuedForDownload => 'W kolejce pobierania';

  @override
  String queuedFile(String value) {
    return 'W kolejce: $value';
  }

  @override
  String get downloadRetry => 'Błąd pobierania. Dotknij, aby ponowić.';

  @override
  String get failedPreview => 'Nie można wczytać podglądu';

  @override
  String get loadingPreview => 'Wczytywanie podglądu…';

  @override
  String get finishDownloads =>
      'Zakończ pobieranie przed usunięciem plików z aparatu.';

  @override
  String get deleteFailed => 'Błąd usuwania';

  @override
  String deleteConfirmFile(String value) {
    return 'Usunąć $value? Tej operacji nie można cofnąć!';
  }

  @override
  String downloadConfirmCount(String value, String size) {
    return 'Pobrać pliki: $value ($size)?';
  }

  @override
  String deleteConfirmCount(String value, String size) {
    return 'Usunąć pliki: $value ($size)? Tej operacji nie można cofnąć!';
  }

  @override
  String deleteResults(String value, String failed) {
    return 'Usunięto: $value; błędy: $failed';
  }

  @override
  String get connectionFailed =>
      'Błąd połączenia. Sprawdź Wi-Fi aparatu i uprawnienia.';

  @override
  String get unknownQr => 'Nieznany format QR';

  @override
  String connectInstructions(String value) {
    return 'Połącz się z $value w ustawieniach Wi-Fi, wróć i naciśnij Gotowe.';
  }

  @override
  String get connect => 'Połącz';

  @override
  String get showInstructions => 'Pokaż instrukcje połączenia';

  @override
  String get done => 'Gotowe';

  @override
  String get password => 'Hasło';

  @override
  String get cameraPermissionExplanation =>
      'Dostęp do kamery służy tylko do skanowania QR. Możesz wybrać zapisany aparat lub wpisać dane Wi-Fi.';

  @override
  String get allowCamera => 'Zezwól na kamerę';

  @override
  String get permissionTitle => 'Dostęp do Wi-Fi aparatu';

  @override
  String get nearbyExplanation =>
      'Dostęp do urządzeń w pobliżu umożliwia połączenie z aparatem. Android 12 i starszy wymaga lokalizacji do Wi-Fi. Aplikacja nie określa Twojej pozycji.';

  @override
  String get continueAction => 'Dalej';

  @override
  String get privacyPolicy => 'Polityka prywatności';

  @override
  String get appDescription =>
      'Menedżer plików Wi-Fi aparatów Olympus/OM System.';

  @override
  String changelogVersion(String value) {
    return 'Zmiany v$value';
  }

  @override
  String get systemLanguage => 'Systemowy';

  @override
  String get demoMode => 'Tryb demonstracyjny';

  @override
  String get demoExplanation =>
      'Tylko symulacja. Bez aparatu, sieci ani zmian prawdziwych plików.';

  @override
  String get demoDownloadComplete => 'Symulowane pobieranie zakończone';

  @override
  String get demoDeleteConfirm => 'Usunąć pliki demonstracyjne?';

  @override
  String queueProgress(String done, String total, String remaining) {
    return 'Pobrano: $done z $total · pozostało: $remaining';
  }

  @override
  String queueFailed(String value) {
    return 'Błędy: $value';
  }

  @override
  String queueCurrent(String value) {
    return 'Teraz: $value';
  }

  @override
  String get resumeDownloads => 'Wznów pobieranie';

  @override
  String get cancelDownloads => 'Anuluj pobieranie';

  @override
  String get resumeFailed => 'Nie można wznowić pobierania';

  @override
  String get originalCameraRequired =>
      'Podłącz pierwotny aparat. Starszą kolejkę bez identyfikatora trzeba anulować i dodać ponownie.';

  @override
  String get nativeDownloadingTitle => 'Camera WiFi Manager — pobieranie';

  @override
  String get nativeCompleteTitle =>
      'Camera WiFi Manager — pobieranie zakończone';

  @override
  String nativeFilesDownloaded(String value) {
    return 'Pobrane pliki: $value';
  }

  @override
  String nativeDownloadFailures(String value, String failed) {
    return 'Pobrano: $value; błędy: $failed';
  }

  @override
  String get nativeStarting => 'Rozpoczynanie pobierania…';

  @override
  String get nativeProgressChannel => 'Pobieranie z aparatu';

  @override
  String get nativeProgressDescription => 'Postęp pobierania zdjęć i filmów';

  @override
  String get nativeCompleteChannel => 'Pobieranie zakończone';

  @override
  String get nativeCompleteDescription =>
      'Powiadomienia o zakończeniu pobierania z aparatu';

  @override
  String get aboutChangelog => '• Camera WiFi Manager jest już w Google Play. Na stronie i w README znajdziesz link do pobrania i kod QR.';

  @override
  String get debugInformation => 'Diagnostyka';

  @override
  String get refresh => 'Odśwież';

  @override
  String get debugCopied => 'Raport diagnostyczny skopiowano do schowka.';

  @override
  String get copyDebugReport => 'Kopiuj pełny raport';

  @override
  String get diagnosticsFailed => 'Nie można zebrać danych diagnostycznych.';

  @override
  String get diagnosticsTip =>
      'Przytrzymaj cztery palce na ekranie około 0,35 sekundy, aby otworzyć diagnostykę.';

  @override
  String get staleProcess =>
      'Proces uruchomiono przed aktualizacją APK. Uruchom aplikację ponownie.';

  @override
  String get versionMismatch =>
      'Wersja pakietu Android nie odpowiada wersji kodu Dart.';

  @override
  String versionConsistent(String value, String build) {
    return 'Wersja jest zgodna: $value (kompilacja $build).';
  }

  @override
  String get aboutDiagnosticsHint =>
      'O aplikacji. Przytrzymaj, aby otworzyć diagnostykę.';

  @override
  String get browserWifiExplanation =>
      'Przeglądarka nie przełącza Wi-Fi automatycznie. Połącz aparat w ustawieniach systemowych i wróć.';

  @override
  String get nativeUpdateReady => 'Camera WiFi Manager: aktualizacja gotowa';

  @override
  String get nativeUpdateInstall => 'Dotknij, aby zainstalować aktualizację';

  @override
  String get nativeUpdateFailed => 'Camera WiFi Manager: błąd aktualizacji';

  @override
  String get nativeUpdateRetry =>
      'Otwórz aplikację i ponów z dostępem do internetu';

  @override
  String get nativeUpdateChannel => 'Aktualizacje aplikacji';

  @override
  String get nativeUpdateDescription => 'Powiadomienia o gotowej aktualizacji';

  @override
  String get nativeUpdating => 'Pobieranie aktualizacji aplikacji';

  @override
  String get diagnosticApplication => 'Aplikacja';

  @override
  String get diagnosticRuntimePackageVersion => 'Zainstalowana wersja';

  @override
  String get diagnosticDartSourceConstants => 'Wersja kodu Dart';

  @override
  String get diagnosticPackageName => 'Nazwa pakietu';

  @override
  String get diagnosticFlavor => 'Wariant aplikacji';

  @override
  String get diagnosticBuildType => 'Typ kompilacji';

  @override
  String get diagnosticExternalUpdaterEnabled =>
      'Aktualizacje zewnętrzne włączone';

  @override
  String get diagnosticProcessStaleAfterInstall =>
      'Nieaktualny proces po instalacji';

  @override
  String get diagnosticProcessStarted => 'Uruchomienie procesu';

  @override
  String get diagnosticPackageLastUpdated => 'Ostatnia aktualizacja';

  @override
  String get diagnosticPackageFirstInstalled => 'Pierwsza instalacja';

  @override
  String get diagnosticInstaller => 'Instalator';

  @override
  String get diagnosticBuild => 'Kompilacja';

  @override
  String get diagnosticBuildTimeUTC => 'Czas kompilacji UTC';

  @override
  String get diagnosticGitCommit => 'Commit Git';

  @override
  String get diagnosticDeviceAndroid => 'Urządzenie / Android';

  @override
  String get diagnosticManufacturer => 'Producent';

  @override
  String get diagnosticBrand => 'Marka';

  @override
  String get diagnosticModel => 'Model';

  @override
  String get diagnosticDevice => 'Urządzenie';

  @override
  String get diagnosticProduct => 'Produkt';

  @override
  String get diagnosticHardware => 'Sprzęt';

  @override
  String get diagnosticAPILevel => 'Poziom API';

  @override
  String get diagnosticSecurityPatch => 'Poprawka zabezpieczeń';

  @override
  String get diagnosticBuildID => 'Identyfikator kompilacji';

  @override
  String get diagnostic64BitProcess => 'Proces 64-bitowy';

  @override
  String get diagnosticLocale => 'Język systemu';

  @override
  String get diagnosticTimeZone => 'Strefa czasowa';

  @override
  String get diagnosticDisplayResources => 'Ekran / zasoby';

  @override
  String get diagnosticPhysicalDisplay => 'Rozdzielczość ekranu';

  @override
  String get diagnosticDensity => 'Gęstość pikseli';

  @override
  String get diagnosticMemoryAvailable => 'Wolna pamięć';

  @override
  String get diagnosticMemoryTotal => 'Całkowita pamięć';

  @override
  String get diagnosticLowMemoryFlag => 'Mało pamięci';

  @override
  String get diagnosticStorageAvailable => 'Wolne miejsce';

  @override
  String get diagnosticStorageTotal => 'Całkowite miejsce';

  @override
  String get diagnosticBattery => 'Bateria';

  @override
  String get diagnosticIgnoringBatteryOptimizations =>
      'Bez optymalizacji baterii';

  @override
  String get diagnosticNetworkCamera => 'Sieć / aparat';

  @override
  String get diagnosticWiFiSSID => 'SSID Wi-Fi';

  @override
  String get diagnosticDeviceWiFiIP => 'IP urządzenia w Wi-Fi';

  @override
  String get diagnosticActiveTransports => 'Aktywne połączenia';

  @override
  String get diagnosticNetworkValidated => 'Sieć zweryfikowana';

  @override
  String get diagnosticNetworkMetered => 'Sieć taryfowa';

  @override
  String get diagnosticCameraEndpoint => 'Adres API aparatu';

  @override
  String get diagnosticCameraIP => 'IP aparatu';

  @override
  String get diagnosticSavedCameras => 'Zapisane aparaty';

  @override
  String get diagnosticApplicationState => 'Stan aplikacji';

  @override
  String get diagnosticBackgroundDownloadRunning => 'Pobieranie w tle aktywne';

  @override
  String get diagnosticDownloadedHistoryEntries => 'Wpisy historii pobierania';

  @override
  String get diagnosticExternalUpdateSupportedNow =>
      'Dostępna aktualizacja zewnętrzna';

  @override
  String get diagnosticPermissions => 'Uprawnienia';

  @override
  String get diagnosticProcess => 'Proces';

  @override
  String get diagnosticDeviceUptime => 'Czas pracy urządzenia';

  @override
  String get diagnosticDebuggablePackage => 'Debugowanie dozwolone';

  @override
  String get diagnosticNativeLibraryDir => 'Katalog bibliotek natywnych';

  @override
  String get diagnosticDeclaredPermissions => 'Zadeklarowane uprawnienia';

  @override
  String get diagnosticUnknown => 'nieznane';

  @override
  String get diagnosticUnavailable => 'niedostępne';

  @override
  String get diagnosticYes => 'tak';

  @override
  String get diagnosticNo => 'nie';

  @override
  String get diagnosticGRANTED => 'DOZWOLONE';

  @override
  String get diagnosticDenied => 'odmowa';

  @override
  String get diagnosticNone => 'brak';
  @override
  String get helpTitle => 'Pomoc i informacje';

  @override
  String get helpConnectTitle => 'Połącz aparat';

  @override
  String get helpConnectBody => 'Włącz Wi-Fi w aparacie i wyświetl kod QR połączenia. Na Androidzie uruchom skaner QR, przyznaj wymagane uprawnienia i postępuj zgodnie z instrukcjami. Na komputerze lub w przeglądarce połącz się z Wi-Fi aparatu w ustawieniach systemu i ponów próbę.';

  @override
  String get helpDemoBody => 'Tryb demo pozwala przeglądać galerię bez aparatu, przewijać podglądy, zmieniać widok i filtrować według formatu lub daty. Pobieranie i usuwanie są symulowane.';

  @override
  String get helpDownloadBody => 'Wybierz pliki do pobrania. Na Androidzie śledź postęp w powiadomieniu. Przed usunięciem oryginałów sprawdź kompletność pobranych plików. Usuwanie z aparatu jest nieodwracalne.';

  @override
  String get helpTroubleshootTitle => 'Problemy z połączeniem';

  @override
  String get helpTroubleshootBody => 'Nie pozwól aparatowi zasnąć i pozostaw włączone Wi-Fi. Sprawdź połączenie z siecią aparatu nawet bez Internetu oraz uprawnienia Wi-Fi i ponów próbę. Sprawdź kartę pamięci, jeśli lista plików jest niedostępna.';

  @override
  String get helpLinkFailed => 'Nie można otworzyć zawartości.';

  @override
  String get helpPolicyEnglish => 'Pełna wbudowana polityka prywatności jest dostępna po angielsku.';

  @override
  String get helpOnlinePolicy => 'Otwórz politykę online';

  @override
  String get cameraTools => 'Funkcje aparatu';

  @override
  String get favoriteShots => 'Ulubione';

  @override
  String get pairedShots => 'Grupuj RAW + JPEG';

  @override
  String get fileDetails => 'Szczegóły pliku';

  @override
  String get lockedShots => 'Chronione';

  @override
  String get missingCopy => 'Brak zapisu pobrania';

  @override
  String get resultUnknown => 'Niepotwierdzone';

  @override
  String get cardChanged => 'Sprawdź aparat i kartę SD, a następnie odśwież';

  @override
  String get queueBusy => 'Najpierw zakończ lub anuluj przesyłanie';

  @override
  String get rawFavorites => 'Pobierz ulubione RAW';

  @override
  String get selectedOnly => 'Usunięte zostaną tylko widoczne pliki.';

  @override
  String get shareMarked => 'Oznaczone w aparacie';

  @override
  String get bleSearch => 'Wyszukiwanie aparatu przez Bluetooth…';

  @override
  String get bleWake => 'Wybudzanie aparatu…';

  @override
  String get bleConnect => 'Łączenie przez Bluetooth…';

  @override
  String get bleStartWifi => 'Włączanie Wi-Fi aparatu…';

  @override
  String get bleFallback => 'Bluetooth niedostępny. Próba połączenia przez Wi-Fi…';

  @override
  String get bleDenied => 'Odrzucono kod Bluetooth. Zeskanuj ponownie kod QR aparatu.';

  @override
  String get bleStandby => 'Sprawdź Bluetooth i tryb czuwania po wyłączeniu lub włącz Wi-Fi aparatu ręcznie.';
}
