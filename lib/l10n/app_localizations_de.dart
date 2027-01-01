// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'Camera WiFi Manager';

  @override
  String get checkingCamera => 'Kamera wird geprüft…';

  @override
  String connectingTo(Object name) {
    return 'Verbindung mit $name…';
  }

  @override
  String get wifiConnected => 'WLAN verbunden, Kamera wird gesucht…';

  @override
  String get wifiFailed => 'WLAN-Verbindung fehlgeschlagen';

  @override
  String get cannotConnect =>
      'Keine Verbindung zur Kamera.\nVerbinden Sie sich zuerst mit dem Kamera-WLAN.';

  @override
  String get retrying => 'Erneuter Versuch…';

  @override
  String get loadingCameraInfo => 'Kamerainformationen werden geladen…';

  @override
  String get loadingFileList => 'Dateiliste wird geladen…';

  @override
  String get downloadFiles => 'Dateien herunterladen';

  @override
  String get deleteFiles => 'Dateien löschen';

  @override
  String get downloadFirst => 'Zuerst Dateien zum Herunterladen auswählen';

  @override
  String get deleteFirst => 'Zuerst Dateien zum Löschen auswählen';

  @override
  String get download => 'HERUNTERLADEN';

  @override
  String get delete => 'LÖSCHEN';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get selectFiles => 'Dateien auswählen';

  @override
  String get selectAllDelete => 'Alle auswählen und löschen';

  @override
  String get noFilesFound => 'Keine Dateien gefunden';

  @override
  String get clearFilters => 'Filter zurücksetzen';

  @override
  String get connected => 'Verbunden';

  @override
  String get disconnected => 'Getrennt';

  @override
  String get loading => 'Wird geladen…';

  @override
  String get about => 'Über die App';

  @override
  String get savedCameras => 'Gespeicherte Kameras';

  @override
  String get noSavedCameras => 'Noch keine Kameras gespeichert.';

  @override
  String get selectAll => 'Alle auswählen';

  @override
  String get deselectAll => 'Auswahl aufheben';

  @override
  String get selectByDates => 'Alle nach Datum auswählen';

  @override
  String get showRaw => 'RAW-Dateien anzeigen';

  @override
  String get hideRaw => 'RAW-Dateien ausblenden';

  @override
  String get info => 'Info';

  @override
  String get retryConnection => 'Verbindung erneut versuchen';

  @override
  String get scanQr => 'QR-Code scannen';

  @override
  String get connectWifi => 'WLAN verbinden';

  @override
  String get filterByDate => 'Nach Datum filtern';

  @override
  String get allDates => 'Alle Daten';

  @override
  String get dateRange => 'Datumsbereich';

  @override
  String get from => 'Von…';

  @override
  String get to => 'Bis…';

  @override
  String get applyRange => 'Bereich anwenden';

  @override
  String get noDatesAvailable => 'Keine Daten verfügbar';

  @override
  String get downloading => 'Download läuft…';

  @override
  String get deletingFiles => 'Dateien werden gelöscht…';

  @override
  String get files => 'Dateien';

  @override
  String get trademarkDisclaimer =>
      'Olympus und OM System sind Marken ihrer jeweiligen Inhaber. Dies ist eine inoffizielle App ohne Verbindung zu OM Digital Solutions.';

  @override
  String get rawOnly => 'Nur RAW';

  @override
  String get jpgOnly => 'Nur JPG';

  @override
  String get updateAvailable => 'Update verfügbar';

  @override
  String updateVersionAvailable(String value) {
    return 'Camera WiFi Manager $value ist verfügbar.';
  }

  @override
  String get whatsNew => 'Neuigkeiten';

  @override
  String get downloadUpdateBackground =>
      'Dieses Update im Hintergrund herunterladen?';

  @override
  String get later => 'Später';

  @override
  String get update => 'Aktualisieren';

  @override
  String get allowUpdateInstall =>
      'Erlauben Sie Camera WiFi Manager die Installation von Updates und kehren Sie zur App zurück.';

  @override
  String get notificationsDisabled =>
      'Benachrichtigungen sind deaktiviert. Fortschritt und Installieren bleiben in der App sichtbar.';

  @override
  String get updateStarted =>
      'Update wird heruntergeladen. Die automatische Kameraverbindung ist bis zum Abschluss pausiert.';

  @override
  String get installerUnavailable =>
      'Das Installationsprogramm konnte nicht geöffnet werden. Versuchen Sie es mit Installieren erneut.';

  @override
  String get backgroundDownloadFinished => 'Hintergrunddownload abgeschlossen.';

  @override
  String get noDownloadedFiles =>
      'In dieser Ansicht sind keine heruntergeladenen Dateien.';

  @override
  String get filesQueued => 'Dateien zur Downloadwarteschlange hinzugefügt.';

  @override
  String get updateDownloaded => 'Update heruntergeladen';

  @override
  String updateReady(String value) {
    return 'Camera WiFi Manager $value kann installiert werden.';
  }

  @override
  String get updateDownloadFailed =>
      'Update konnte nicht heruntergeladen werden';

  @override
  String get apkDownloadFailed =>
      'APK konnte nicht heruntergeladen werden. Prüfen Sie die Internetverbindung und versuchen Sie es erneut.';

  @override
  String get updatePaused => 'Update pausiert';

  @override
  String get waitingInternet =>
      'Warten auf Internet. Verbinden Sie sich erst nach dem APK-Download mit dem Kamera-WLAN.';

  @override
  String get androidDownloadPaused =>
      'Android hat den Download pausiert und versucht es automatisch erneut.';

  @override
  String get downloadingUpdate => 'Update wird heruntergeladen';

  @override
  String get keepInternet =>
      'Internetverbindung aufrechterhalten. Die automatische Kameraverbindung ist vorübergehend deaktiviert.';

  @override
  String get preparingDownload => 'Download wird vorbereitet…';

  @override
  String installVersion(String value) {
    return '$value installieren';
  }

  @override
  String get retry => 'Erneut versuchen';

  @override
  String get cancelUpdateConnect => 'Update abbrechen und Kamera verbinden';

  @override
  String get selectDownloaded => 'Heruntergeladene auswählen';

  @override
  String get listView => 'Listenansicht';

  @override
  String get gridView => 'Rasteransicht';

  @override
  String get refreshGallery => 'Galerie aktualisieren';

  @override
  String get aboutApp => 'Über Camera WiFi Manager';

  @override
  String get tryDemo => 'Demomodus ausprobieren';

  @override
  String selectedCount(String value) {
    return '$value ausgewählt';
  }

  @override
  String get cancelSelection => 'Auswahl abbrechen';

  @override
  String get downloadSelected => 'Ausgewählte herunterladen';

  @override
  String get deleteSelected => 'Ausgewählte löschen';

  @override
  String get connectCamera => 'Mit Kamera verbinden';

  @override
  String get moreActions => 'Weitere Aktionen';

  @override
  String get connecting => 'Verbindung zur Kamera…';

  @override
  String get downloadTooltip => 'Herunterladen';

  @override
  String get deleteTooltip => 'Löschen';

  @override
  String get queuedForDownload => 'Zum Download vorgemerkt';

  @override
  String queuedFile(String value) {
    return 'Vorgemerkt: $value';
  }

  @override
  String get downloadRetry =>
      'Download fehlgeschlagen. Zum Wiederholen tippen.';

  @override
  String get failedPreview => 'Vorschau konnte nicht geladen werden';

  @override
  String get loadingPreview => 'Vorschau wird geladen…';

  @override
  String get finishDownloads =>
      'Beenden Sie Downloads, bevor Sie Kameradateien löschen.';

  @override
  String get deleteFailed => 'Löschen fehlgeschlagen';

  @override
  String deleteConfirmFile(String value) {
    return '$value löschen? Dies kann nicht rückgängig gemacht werden!';
  }

  @override
  String downloadConfirmCount(String value, String size) {
    return '$value Datei(en) herunterladen ($size)?';
  }

  @override
  String deleteConfirmCount(String value, String size) {
    return '$value Datei(en) löschen ($size)? Dies kann nicht rückgängig gemacht werden!';
  }

  @override
  String deleteResults(String value, String failed) {
    return 'Gelöscht: $value; fehlgeschlagen: $failed';
  }

  @override
  String get connectionFailed =>
      'Verbindung fehlgeschlagen. Prüfen Sie Kamera-WLAN und Berechtigungen.';

  @override
  String get unknownQr => 'Unbekanntes QR-Format';

  @override
  String connectInstructions(String value) {
    return 'Verbinden Sie sich in den WLAN-Einstellungen mit $value, kehren Sie zurück und wählen Sie Fertig.';
  }

  @override
  String get connect => 'Verbinden';

  @override
  String get showInstructions => 'Verbindungsanleitung anzeigen';

  @override
  String get done => 'Fertig';

  @override
  String get password => 'Passwort';

  @override
  String get cameraPermissionExplanation =>
      'Kamerazugriff wird nur zum Scannen des QR-Codes benötigt. Sie können auch eine gespeicherte Kamera wählen oder WLAN-Daten eingeben.';

  @override
  String get allowCamera => 'Kamerazugriff erlauben';

  @override
  String get permissionTitle => 'Zugriff auf Kamera-WLAN';

  @override
  String get nearbyExplanation =>
      'Geräte in der Nähe ermöglicht die direkte Kameraverbindung. Android 12 und älter benötigt für WLAN eine Standortberechtigung. Die App ermittelt keinen Standort.';

  @override
  String get continueAction => 'Weiter';

  @override
  String get privacyPolicy => 'Datenschutzerklärung';

  @override
  String get appDescription =>
      'WLAN-Dateimanager für Olympus/OM-System-Kameras.';

  @override
  String changelogVersion(String value) {
    return 'Änderungen v$value';
  }

  @override
  String get systemLanguage => 'System';

  @override
  String get demoMode => 'Demomodus';

  @override
  String get demoExplanation =>
      'Nur Simulation. Keine Kamera-, Netzwerk- oder echten Dateiänderungen.';

  @override
  String get demoDownloadComplete => 'Simulierter Download abgeschlossen';

  @override
  String get demoDeleteConfirm => 'Demodateien löschen?';

  @override
  String queueProgress(String done, String total, String remaining) {
    return 'Downloads: $done von $total · $remaining verbleibend';
  }

  @override
  String queueFailed(String value) {
    return 'Fehlgeschlagen: $value';
  }

  @override
  String queueCurrent(String value) {
    return 'Aktuell: $value';
  }

  @override
  String get resumeDownloads => 'Downloads fortsetzen';

  @override
  String get cancelDownloads => 'Downloads abbrechen';

  @override
  String get resumeFailed => 'Downloads konnten nicht fortgesetzt werden';

  @override
  String get originalCameraRequired =>
      'Verbinden Sie die ursprüngliche Kamera. Ältere Warteschlangen ohne Kennung müssen abgebrochen und neu hinzugefügt werden.';

  @override
  String get nativeDownloadingTitle => 'Camera WiFi Manager — Download';

  @override
  String get nativeCompleteTitle =>
      'Camera WiFi Manager — Download abgeschlossen';

  @override
  String nativeFilesDownloaded(String value) {
    return 'Dateien heruntergeladen: $value';
  }

  @override
  String nativeDownloadFailures(String value, String failed) {
    return 'Heruntergeladen: $value; fehlgeschlagen: $failed';
  }

  @override
  String get nativeStarting => 'Download wird gestartet…';

  @override
  String get nativeProgressChannel => 'Kamera-Downloads';

  @override
  String get nativeProgressDescription =>
      'Downloadfortschritt für Fotos und Videos';

  @override
  String get nativeCompleteChannel => 'Download abgeschlossen';

  @override
  String get nativeCompleteDescription =>
      'Meldungen nach Abschluss der Kamera-Downloads';

  @override
  String get aboutChangelog => '• Camera WiFi Manager ist jetzt bei Google Play verfügbar. Website und README enthalten einen Downloadlink und einen QR-Code.';

  @override
  String get debugInformation => 'Diagnoseinformationen';

  @override
  String get refresh => 'Aktualisieren';

  @override
  String get debugCopied => 'Diagnosebericht in die Zwischenablage kopiert.';

  @override
  String get copyDebugReport => 'Vollständigen Diagnosebericht kopieren';

  @override
  String get diagnosticsFailed => 'Diagnose konnte nicht erfasst werden.';

  @override
  String get diagnosticsTip =>
      'Halten Sie vier Finger etwa 0,35 Sekunden auf die App, um diese Ansicht zu öffnen.';

  @override
  String get staleProcess =>
      'Der Prozess wurde vor dem APK-Update gestartet. Starten Sie die App neu.';

  @override
  String get versionMismatch =>
      'Android-Paketversion und Dart-Quellversion stimmen nicht überein.';

  @override
  String versionConsistent(String value, String build) {
    return 'Version stimmt überein: $value (Build $build).';
  }

  @override
  String get aboutDiagnosticsHint =>
      'Über die App. Für Diagnose gedrückt halten.';

  @override
  String get browserWifiExplanation =>
      'Browser können WLAN nicht automatisch wechseln. Verbinden Sie die Kamera in den Systemeinstellungen und kehren Sie zurück.';

  @override
  String get nativeUpdateReady => 'Camera WiFi Manager: Update bereit';

  @override
  String get nativeUpdateInstall => 'Tippen, um das Update zu installieren';

  @override
  String get nativeUpdateFailed => 'Camera WiFi Manager: Update fehlgeschlagen';

  @override
  String get nativeUpdateRetry =>
      'Öffnen Sie die App und versuchen Sie es mit Internet erneut';

  @override
  String get nativeUpdateChannel => 'App-Updates';

  @override
  String get nativeUpdateDescription => 'Meldungen zu verfügbaren App-Updates';

  @override
  String get nativeUpdating => 'App-Update wird heruntergeladen';

  @override
  String get diagnosticApplication => 'Anwendung';

  @override
  String get diagnosticRuntimePackageVersion => 'Installierte Version';

  @override
  String get diagnosticDartSourceConstants => 'Dart-Quellversion';

  @override
  String get diagnosticPackageName => 'Paketname';

  @override
  String get diagnosticFlavor => 'App-Variante';

  @override
  String get diagnosticBuildType => 'Build-Typ';

  @override
  String get diagnosticExternalUpdaterEnabled => 'Externe Updates aktiviert';

  @override
  String get diagnosticProcessStaleAfterInstall =>
      'Prozess nach Installation veraltet';

  @override
  String get diagnosticProcessStarted => 'Prozess gestartet';

  @override
  String get diagnosticPackageLastUpdated => 'Letztes Update';

  @override
  String get diagnosticPackageFirstInstalled => 'Erstinstallation';

  @override
  String get diagnosticInstaller => 'Installationsquelle';

  @override
  String get diagnosticBuild => 'Build';

  @override
  String get diagnosticBuildTimeUTC => 'Build-Zeit UTC';

  @override
  String get diagnosticGitCommit => 'Git-Commit';

  @override
  String get diagnosticDeviceAndroid => 'Gerät / Android';

  @override
  String get diagnosticManufacturer => 'Hersteller';

  @override
  String get diagnosticBrand => 'Marke';

  @override
  String get diagnosticModel => 'Modell';

  @override
  String get diagnosticDevice => 'Gerät';

  @override
  String get diagnosticProduct => 'Produkt';

  @override
  String get diagnosticHardware => 'Hardware';

  @override
  String get diagnosticAPILevel => 'API-Stufe';

  @override
  String get diagnosticSecurityPatch => 'Sicherheitspatch';

  @override
  String get diagnosticBuildID => 'Build-ID';

  @override
  String get diagnostic64BitProcess => '64-Bit-Prozess';

  @override
  String get diagnosticLocale => 'Systemsprache';

  @override
  String get diagnosticTimeZone => 'Zeitzone';

  @override
  String get diagnosticDisplayResources => 'Anzeige / Ressourcen';

  @override
  String get diagnosticPhysicalDisplay => 'Bildschirmauflösung';

  @override
  String get diagnosticDensity => 'Pixeldichte';

  @override
  String get diagnosticMemoryAvailable => 'Freier Arbeitsspeicher';

  @override
  String get diagnosticMemoryTotal => 'Gesamter Arbeitsspeicher';

  @override
  String get diagnosticLowMemoryFlag => 'Speichermangel';

  @override
  String get diagnosticStorageAvailable => 'Freier Speicherplatz';

  @override
  String get diagnosticStorageTotal => 'Gesamter Speicherplatz';

  @override
  String get diagnosticBattery => 'Akkuladung';

  @override
  String get diagnosticIgnoringBatteryOptimizations =>
      'Akkuoptimierung ausgenommen';

  @override
  String get diagnosticNetworkCamera => 'Netzwerk / Kamera';

  @override
  String get diagnosticWiFiSSID => 'WLAN-SSID';

  @override
  String get diagnosticDeviceWiFiIP => 'Geräte-IP im WLAN';

  @override
  String get diagnosticActiveTransports => 'Aktive Verbindungen';

  @override
  String get diagnosticNetworkValidated => 'Netzwerk validiert';

  @override
  String get diagnosticNetworkMetered => 'Getaktetes Netzwerk';

  @override
  String get diagnosticCameraEndpoint => 'Kamera-API-Adresse';

  @override
  String get diagnosticCameraIP => 'Kamera-IP';

  @override
  String get diagnosticSavedCameras => 'Gespeicherte Kameras';

  @override
  String get diagnosticApplicationState => 'Anwendungsstatus';

  @override
  String get diagnosticBackgroundDownloadRunning => 'Hintergrunddownload aktiv';

  @override
  String get diagnosticDownloadedHistoryEntries => 'Download-Historieneinträge';

  @override
  String get diagnosticExternalUpdateSupportedNow =>
      'Externes Update verfügbar';

  @override
  String get diagnosticPermissions => 'Berechtigungen';

  @override
  String get diagnosticProcess => 'Prozess';

  @override
  String get diagnosticDeviceUptime => 'Gerätelaufzeit';

  @override
  String get diagnosticDebuggablePackage => 'Debugging erlaubt';

  @override
  String get diagnosticNativeLibraryDir => 'Verzeichnis nativer Bibliotheken';

  @override
  String get diagnosticDeclaredPermissions => 'Deklarierte Berechtigungen';

  @override
  String get diagnosticUnknown => 'unbekannt';

  @override
  String get diagnosticUnavailable => 'nicht verfügbar';

  @override
  String get diagnosticYes => 'ja';

  @override
  String get diagnosticNo => 'nein';

  @override
  String get diagnosticGRANTED => 'ERLAUBT';

  @override
  String get diagnosticDenied => 'verweigert';

  @override
  String get diagnosticNone => 'keine';
  @override
  String get helpTitle => 'Hilfe und Informationen';

  @override
  String get helpConnectTitle => 'Kamera verbinden';

  @override
  String get helpConnectBody => 'Aktivieren Sie WLAN an der Kamera und zeigen Sie den Verbindungs-QR-Code an. Wählen Sie unter Android den QR-Scanner, erlauben Sie die angeforderten Berechtigungen und folgen Sie den Hinweisen. Am Computer oder im Browser verbinden Sie sich in den Systemeinstellungen mit dem Kamera-WLAN und versuchen Sie es erneut.';

  @override
  String get helpDemoBody => 'Im Demomodus können Sie ohne Kamera blättern, Raster und Liste wechseln und nach Format oder Datum filtern. Downloads und Löschvorgänge werden simuliert.';

  @override
  String get helpDownloadBody => 'Wählen Sie Dateien zum Download aus. Unter Android zeigt die Benachrichtigung den Fortschritt. Prüfen Sie die Vollständigkeit der Downloads vor dem Löschen der Originale. Das Löschen auf der Kamera ist endgültig.';

  @override
  String get helpTroubleshootTitle => 'Verbindungsprobleme';

  @override
  String get helpTroubleshootBody => 'Halten Sie die Kamera wach und WLAN aktiv. Prüfen Sie die Verbindung zum Kamera-WLAN auch ohne Internet, die Berechtigungen und versuchen Sie es erneut. Prüfen Sie die Speicherkarte, falls die Dateiliste nicht lesbar ist.';

  @override
  String get helpLinkFailed => 'Inhalt konnte nicht geöffnet werden.';

  @override
  String get helpPolicyEnglish => 'Die vollständige integrierte Datenschutzerklärung ist auf Englisch.';

  @override
  String get helpOnlinePolicy => 'Online-Datenschutzerklärung öffnen';

  @override
  String get cameraTools => 'Kamerafunktionen';

  @override
  String get favoriteShots => 'Favoriten';

  @override
  String get pairedShots => 'RAW + JPEG gruppieren';

  @override
  String get fileDetails => 'Dateidetails';

  @override
  String get lockedShots => 'Geschützt';

  @override
  String get missingCopy => 'Kein Download vermerkt';

  @override
  String get resultUnknown => 'Unbestätigt';

  @override
  String get cardChanged => 'Kamera und SD-Karte prüfen und Liste aktualisieren';

  @override
  String get queueBusy => 'Zuerst Übertragung beenden oder abbrechen';

  @override
  String get rawFavorites => 'RAW-Favoriten laden';

  @override
  String get selectedOnly => 'Nur die angezeigten Dateien werden gelöscht.';

  @override
  String get shareMarked => 'Auf der Kamera markiert';

  @override
  String get bleSearch => 'Kamera per Bluetooth suchen…';

  @override
  String get bleWake => 'Kamera aufwecken…';

  @override
  String get bleConnect => 'Bluetooth-Verbindung herstellen…';

  @override
  String get bleStartWifi => 'Kamera-WLAN starten…';

  @override
  String get bleFallback => 'Bluetooth nicht verfügbar. WLAN wird versucht…';

  @override
  String get bleDenied => 'Bluetooth-Code abgelehnt. QR-Code der Kamera erneut scannen.';

  @override
  String get bleStandby => 'Bluetooth und Ausschalt-Standby prüfen oder Kamera-WLAN manuell starten.';
}
