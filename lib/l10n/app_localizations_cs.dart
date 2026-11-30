// ignore_for_file: type=lint

import 'app_localizations.dart';

class AppLocalizationsCs extends AppLocalizations {
  AppLocalizationsCs([String locale = 'cs']) : super(locale);

  @override
  String get appTitle => 'Camera WiFi Manager';

  @override
  String get checkingCamera => 'Kontrola fotoaparátu…';

  @override
  String connectingTo(Object name) => 'Připojování k $name…';

  @override
  String get wifiConnected => 'Wi-Fi připojena, hledání fotoaparátu…';

  @override
  String get wifiFailed => 'Připojení k Wi-Fi se nezdařilo';

  @override
  String get cannotConnect => 'Nelze se připojit k fotoaparátu.\nNejprve se připojte k jeho Wi-Fi.';

  @override
  String get retrying => 'Opakování…';

  @override
  String get loadingCameraInfo => 'Načítání informací o fotoaparátu…';

  @override
  String get loadingFileList => 'Načítání seznamu souborů…';

  @override
  String get downloadFiles => 'Stáhnout soubory';

  @override
  String get deleteFiles => 'Smazat soubory';

  @override
  String get downloadFirst => 'Nejprve vyberte soubory ke stažení';

  @override
  String get deleteFirst => 'Nejprve vyberte soubory ke smazání';

  @override
  String get download => 'STÁHNOUT';

  @override
  String get delete => 'SMAZAT';

  @override
  String get cancel => 'Zrušit';

  @override
  String get selectFiles => 'Vybrat soubory';

  @override
  String get selectAllDelete => 'Vybrat vše a smazat';

  @override
  String get noFilesFound => 'Nebyly nalezeny žádné soubory';

  @override
  String get clearFilters => 'Zrušit filtry';

  @override
  String get connected => 'Připojeno';

  @override
  String get disconnected => 'Odpojeno';

  @override
  String get loading => 'Načítání…';

  @override
  String get about => 'O aplikaci';

  @override
  String get savedCameras => 'Uložené fotoaparáty';

  @override
  String get selectAll => 'Vybrat vše';

  @override
  String get deselectAll => 'Zrušit výběr';

  @override
  String get selectByDates => 'Vybrat vše podle data';

  @override
  String get showRaw => 'Zobrazit soubory RAW';

  @override
  String get hideRaw => 'Skrýt soubory RAW';

  @override
  String get info => 'Informace';

  @override
  String get retryConnection => 'Zkusit připojení znovu';

  @override
  String get scanQr => 'Naskenovat QR kód';

  @override
  String get connectWifi => 'Připojit Wi-Fi';

  @override
  String get filterByDate => 'Filtrovat podle data';

  @override
  String get allDates => 'Všechna data';

  @override
  String get dateRange => 'Rozsah dat';

  @override
  String get from => 'Od…';

  @override
  String get to => 'Do…';

  @override
  String get applyRange => 'Použít rozsah';

  @override
  String get noDatesAvailable => 'Žádná dostupná data';

  @override
  String get downloading => 'Stahování…';

  @override
  String get deletingFiles => 'Mazání souborů…';

  @override
  String get files => 'soubory';

  @override
  String get trademarkDisclaimer => 'Olympus a OM System jsou ochranné známky příslušných vlastníků. Tato neoficiální aplikace není spojena s OM Digital Solutions.';
}
