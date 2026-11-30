// ignore_for_file: type=lint

import 'app_localizations.dart';

class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'Camera WiFi Manager';

  @override
  String get checkingCamera => 'Kamera wird geprüft…';

  @override
  String connectingTo(Object name) => 'Verbindung mit $name…';

  @override
  String get wifiConnected => 'WLAN verbunden, Kamera wird gesucht…';

  @override
  String get wifiFailed => 'WLAN-Verbindung fehlgeschlagen';

  @override
  String get cannotConnect => 'Keine Verbindung zur Kamera.\nVerbinden Sie sich zuerst mit dem Kamera-WLAN.';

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
  String get trademarkDisclaimer => 'Olympus und OM System sind Marken ihrer jeweiligen Inhaber. Dies ist eine inoffizielle App ohne Verbindung zu OM Digital Solutions.';
}
