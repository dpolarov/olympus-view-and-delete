// ignore_for_file: type=lint

import 'app_localizations.dart';

class AppLocalizationsPl extends AppLocalizations {
  AppLocalizationsPl([String locale = 'pl']) : super(locale);

  @override
  String get appTitle => 'Camera WiFi Manager';

  @override
  String get checkingCamera => 'Sprawdzanie aparatu…';

  @override
  String connectingTo(Object name) => 'Łączenie z $name…';

  @override
  String get wifiConnected => 'Połączono z Wi-Fi, wyszukiwanie aparatu…';

  @override
  String get wifiFailed => 'Błąd połączenia Wi-Fi';

  @override
  String get cannotConnect => 'Nie można połączyć się z aparatem.\nNajpierw połącz się z jego siecią Wi-Fi.';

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
  String get trademarkDisclaimer => 'Olympus i OM System są znakami towarowymi ich właścicieli. To nieoficjalna aplikacja niezwiązana z OM Digital Solutions.';
}
