// ignore_for_file: type=lint

import 'app_localizations.dart';

class AppLocalizationsSk extends AppLocalizations {
  AppLocalizationsSk([String locale = 'sk']) : super(locale);

  @override
  String get appTitle => 'Camera WiFi Manager';

  @override
  String get checkingCamera => 'Kontrola fotoaparátu…';

  @override
  String connectingTo(Object name) => 'Pripájanie k $name…';

  @override
  String get wifiConnected => 'Wi-Fi pripojená, hľadanie fotoaparátu…';

  @override
  String get wifiFailed => 'Pripojenie k Wi-Fi zlyhalo';

  @override
  String get cannotConnect => 'Nedá sa pripojiť k fotoaparátu.\nNajprv sa pripojte k jeho Wi-Fi.';

  @override
  String get retrying => 'Opakovaný pokus…';

  @override
  String get loadingCameraInfo => 'Načítavanie informácií o fotoaparáte…';

  @override
  String get loadingFileList => 'Načítavanie zoznamu súborov…';

  @override
  String get downloadFiles => 'Stiahnuť súbory';

  @override
  String get deleteFiles => 'Odstrániť súbory';

  @override
  String get downloadFirst => 'Najprv vyberte súbory na stiahnutie';

  @override
  String get deleteFirst => 'Najprv vyberte súbory na odstránenie';

  @override
  String get download => 'STIAHNUŤ';

  @override
  String get delete => 'ODSTRÁNIŤ';

  @override
  String get cancel => 'Zrušiť';

  @override
  String get selectFiles => 'Vybrať súbory';

  @override
  String get selectAllDelete => 'Vybrať všetko a odstrániť';

  @override
  String get noFilesFound => 'Nenašli sa žiadne súbory';

  @override
  String get clearFilters => 'Vymazať filtre';

  @override
  String get connected => 'Pripojené';

  @override
  String get disconnected => 'Odpojené';

  @override
  String get loading => 'Načítavanie…';

  @override
  String get about => 'O aplikácii';

  @override
  String get savedCameras => 'Uložené fotoaparáty';

  @override
  String get selectAll => 'Vybrať všetko';

  @override
  String get deselectAll => 'Zrušiť výber';

  @override
  String get selectByDates => 'Vybrať všetko podľa dátumu';

  @override
  String get showRaw => 'Zobraziť súbory RAW';

  @override
  String get hideRaw => 'Skryť súbory RAW';

  @override
  String get info => 'Informácie';

  @override
  String get retryConnection => 'Znova skúsiť pripojenie';

  @override
  String get scanQr => 'Naskenovať QR kód';

  @override
  String get connectWifi => 'Pripojiť Wi-Fi';

  @override
  String get filterByDate => 'Filtrovať podľa dátumu';

  @override
  String get allDates => 'Všetky dátumy';

  @override
  String get dateRange => 'Rozsah dátumov';

  @override
  String get from => 'Od…';

  @override
  String get to => 'Do…';

  @override
  String get applyRange => 'Použiť rozsah';

  @override
  String get noDatesAvailable => 'Žiadne dostupné dátumy';

  @override
  String get downloading => 'Sťahovanie…';

  @override
  String get deletingFiles => 'Odstraňovanie súborov…';

  @override
  String get files => 'súbory';

  @override
  String get trademarkDisclaimer => 'Olympus a OM System sú ochranné známky príslušných vlastníkov. Táto neoficiálna aplikácia nie je prepojená s OM Digital Solutions.';
}
