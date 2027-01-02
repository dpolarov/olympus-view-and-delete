// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Czech (`cs`).
class AppLocalizationsCs extends AppLocalizations {
  AppLocalizationsCs([String locale = 'cs']) : super(locale);

  @override
  String get appTitle => 'Camera WiFi Manager';

  @override
  String get checkingCamera => 'Kontrola fotoaparátu…';

  @override
  String connectingTo(Object name) {
    return 'Připojování k $name…';
  }

  @override
  String get wifiConnected => 'Wi-Fi připojena, hledání fotoaparátu…';

  @override
  String get wifiFailed => 'Připojení k Wi-Fi se nezdařilo';

  @override
  String get cannotConnect =>
      'Nelze se připojit k fotoaparátu.\nNejprve se připojte k jeho Wi-Fi.';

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
  String get noSavedCameras => 'Zatím nejsou uloženy žádné fotoaparáty.';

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
  String get trademarkDisclaimer =>
      'Olympus a OM System jsou ochranné známky příslušných vlastníků. Tato neoficiální aplikace není spojena s OM Digital Solutions.';

  @override
  String get rawOnly => 'Pouze RAW';

  @override
  String get jpgOnly => 'Pouze JPG';

  @override
  String get updateAvailable => 'Dostupná aktualizace';

  @override
  String updateVersionAvailable(String value) {
    return 'Je dostupný Camera WiFi Manager $value.';
  }

  @override
  String get whatsNew => 'Novinky';

  @override
  String get downloadUpdateBackground => 'Stáhnout aktualizaci na pozadí?';

  @override
  String get later => 'Později';

  @override
  String get update => 'Aktualizovat';

  @override
  String get allowUpdateInstall =>
      'Povolte aplikaci Camera WiFi Manager instalaci aktualizací a vraťte se do aplikace.';

  @override
  String get notificationsDisabled =>
      'Oznámení jsou vypnutá. Průběh a tlačítko instalace zůstanou v aplikaci viditelné.';

  @override
  String get updateStarted =>
      'Stahování aktualizace zahájeno. Automatické připojení fotoaparátu je do dokončení pozastaveno.';

  @override
  String get installerUnavailable =>
      'Instalátor nelze otevřít. Zkuste to znovu tlačítkem Instalovat.';

  @override
  String get backgroundDownloadFinished => 'Stahování na pozadí dokončeno.';

  @override
  String get noDownloadedFiles => 'V tomto zobrazení nejsou stažené soubory.';

  @override
  String get filesQueued => 'Soubory přidány do fronty stahování.';

  @override
  String get updateDownloaded => 'Aktualizace stažena';

  @override
  String updateReady(String value) {
    return 'Camera WiFi Manager $value je připraven k instalaci.';
  }

  @override
  String get updateDownloadFailed => 'Stažení aktualizace selhalo';

  @override
  String get apkDownloadFailed =>
      'APK se nepodařilo stáhnout. Zkontrolujte připojení k internetu a zkuste to znovu.';

  @override
  String get updatePaused => 'Aktualizace pozastavena';

  @override
  String get waitingInternet =>
      'Čekání na internet. Nepřipojujte se k Wi-Fi fotoaparátu před dokončením stahování APK.';

  @override
  String get androidDownloadPaused =>
      'Android pozastavil stahování a automaticky ho zopakuje.';

  @override
  String get downloadingUpdate => 'Stahování aktualizace';

  @override
  String get keepInternet =>
      'Zachovejte připojení k internetu. Automatické připojení fotoaparátu je dočasně vypnuté.';

  @override
  String get preparingDownload => 'Příprava stahování…';

  @override
  String installVersion(String value) {
    return 'Instalovat $value';
  }

  @override
  String get retry => 'Zkusit znovu';

  @override
  String get cancelUpdateConnect => 'Zrušit aktualizaci a připojit fotoaparát';

  @override
  String get selectDownloaded => 'Vybrat stažené';

  @override
  String get listView => 'Seznam';

  @override
  String get gridView => 'Mřížka';

  @override
  String get refreshGallery => 'Obnovit galerii';

  @override
  String get aboutApp => 'O aplikaci Camera WiFi Manager';

  @override
  String get tryDemo => 'Vyzkoušet ukázku';

  @override
  String selectedCount(String value) {
    return 'Vybráno: $value';
  }

  @override
  String get cancelSelection => 'Zrušit výběr';

  @override
  String get downloadSelected => 'Stáhnout vybrané';

  @override
  String get deleteSelected => 'Smazat vybrané';

  @override
  String get connectCamera => 'Připojit fotoaparát';

  @override
  String get moreActions => 'Další akce';

  @override
  String get connecting => 'Připojování fotoaparátu…';

  @override
  String get downloadTooltip => 'Stáhnout';

  @override
  String get deleteTooltip => 'Smazat';

  @override
  String get queuedForDownload => 'Ve frontě stahování';

  @override
  String queuedFile(String value) {
    return 'Ve frontě: $value';
  }

  @override
  String get downloadRetry => 'Stahování selhalo. Klepnutím opakujte.';

  @override
  String get failedPreview => 'Náhled nelze načíst';

  @override
  String get loadingPreview => 'Načítání náhledu…';

  @override
  String get finishDownloads =>
      'Před mazáním souborů fotoaparátu dokončete stahování.';

  @override
  String get deleteFailed => 'Mazání selhalo';

  @override
  String deleteConfirmFile(String value) {
    return 'Smazat $value? Tuto akci nelze vrátit!';
  }

  @override
  String downloadConfirmCount(String value, String size) {
    return 'Stáhnout $value souborů ($size)?';
  }

  @override
  String deleteConfirmCount(String value, String size) {
    return 'Smazat $value souborů ($size)? Tuto akci nelze vrátit!';
  }

  @override
  String deleteResults(String value, String failed) {
    return 'Smazáno: $value; chyb: $failed';
  }

  @override
  String get connectionFailed =>
      'Připojení selhalo. Zkontrolujte Wi-Fi fotoaparátu a oprávnění.';

  @override
  String get unknownQr => 'Neznámý formát QR';

  @override
  String connectInstructions(String value) {
    return 'Připojte se k $value v nastavení Wi-Fi, vraťte se a stiskněte Hotovo.';
  }

  @override
  String get connect => 'Připojit';

  @override
  String get showInstructions => 'Zobrazit pokyny k připojení';

  @override
  String get done => 'Hotovo';

  @override
  String get password => 'Heslo';

  @override
  String get cameraPermissionExplanation =>
      'Přístup ke kameře slouží jen ke skenování QR. Můžete vybrat uložený fotoaparát nebo zadat údaje Wi-Fi.';

  @override
  String get allowCamera => 'Povolit kameru';

  @override
  String get permissionTitle => 'Přístup k Wi-Fi fotoaparátu';

  @override
  String get nearbyExplanation =>
      'Přístup k okolním zařízením umožní připojení fotoaparátu. Android 12 a starší vyžaduje polohu pro Wi-Fi. Aplikace polohu neurčuje.';

  @override
  String get continueAction => 'Pokračovat';

  @override
  String get privacyPolicy => 'Zásady ochrany soukromí';

  @override
  String get appDescription =>
      'Správce souborů přes Wi-Fi pro fotoaparáty Olympus/OM System.';

  @override
  String changelogVersion(String value) {
    return 'Změny v$value';
  }

  @override
  String get systemLanguage => 'Systém';

  @override
  String get demoMode => 'Ukázka';

  @override
  String get demoExplanation =>
      'Pouze simulace. Bez fotoaparátu, sítě a změn skutečných souborů.';

  @override
  String get demoDownloadComplete => 'Simulované stahování dokončeno';

  @override
  String get demoDeleteConfirm => 'Smazat ukázkové soubory?';

  @override
  String queueProgress(String done, String total, String remaining) {
    return 'Staženo: $done z $total · zbývá: $remaining';
  }

  @override
  String queueFailed(String value) {
    return 'Chyb: $value';
  }

  @override
  String queueCurrent(String value) {
    return 'Nyní: $value';
  }

  @override
  String get resumeDownloads => 'Pokračovat ve stahování';

  @override
  String get cancelDownloads => 'Zrušit stahování';

  @override
  String get resumeFailed => 'Stahování nelze obnovit';

  @override
  String get originalCameraRequired =>
      'Připojte původní fotoaparát. Starší frontu bez identifikátoru zrušte a přidejte znovu.';

  @override
  String get nativeDownloadingTitle => 'Camera WiFi Manager — stahování';

  @override
  String get nativeCompleteTitle => 'Camera WiFi Manager — stahování dokončeno';

  @override
  String nativeFilesDownloaded(String value) {
    return 'Stažené soubory: $value';
  }

  @override
  String nativeDownloadFailures(String value, String failed) {
    return 'Staženo: $value; chyb: $failed';
  }

  @override
  String get nativeStarting => 'Zahajování stahování…';

  @override
  String get nativeProgressChannel => 'Stahování z fotoaparátu';

  @override
  String get nativeProgressDescription => 'Průběh stahování fotografií a videí';

  @override
  String get nativeCompleteChannel => 'Stahování dokončeno';

  @override
  String get nativeCompleteDescription =>
      'Oznámení po dokončení stahování z fotoaparátu';

  @override
  String get aboutChangelog => '• Camera WiFi Manager je nyní na Google Play. Na webu a v README najdete odkaz ke stažení a QR kód.';

  @override
  String get debugInformation => 'Diagnostika';

  @override
  String get refresh => 'Obnovit';

  @override
  String get debugCopied => 'Diagnostická zpráva zkopírována do schránky.';

  @override
  String get copyDebugReport => 'Kopírovat úplnou zprávu';

  @override
  String get diagnosticsFailed => 'Diagnostiku nelze získat.';

  @override
  String get diagnosticsTip =>
      'Podržením čtyř prstů na aplikaci asi 0,35 sekundy otevřete tuto obrazovku.';

  @override
  String get staleProcess =>
      'Proces byl spuštěn před aktualizací APK. Restartujte aplikaci.';

  @override
  String get versionMismatch =>
      'Verze balíčku Android neodpovídá verzi kódu Dart.';

  @override
  String versionConsistent(String value, String build) {
    return 'Verze souhlasí: $value (sestavení $build).';
  }

  @override
  String get aboutDiagnosticsHint =>
      'O aplikaci. Podržením otevřete diagnostiku.';

  @override
  String get browserWifiExplanation =>
      'Prohlížeč nemůže automaticky přepnout Wi-Fi. Připojte fotoaparát v nastavení systému a vraťte se.';

  @override
  String get nativeUpdateReady => 'Camera WiFi Manager: aktualizace připravena';

  @override
  String get nativeUpdateInstall => 'Klepnutím nainstalujte aktualizaci';

  @override
  String get nativeUpdateFailed => 'Camera WiFi Manager: aktualizace selhala';

  @override
  String get nativeUpdateRetry =>
      'Otevřete aplikaci a zkuste to znovu s internetem';

  @override
  String get nativeUpdateChannel => 'Aktualizace aplikace';

  @override
  String get nativeUpdateDescription => 'Oznámení o připravené aktualizaci';

  @override
  String get nativeUpdating => 'Stahování aktualizace aplikace';

  @override
  String get diagnosticApplication => 'Aplikace';

  @override
  String get diagnosticRuntimePackageVersion => 'Nainstalovaná verze';

  @override
  String get diagnosticDartSourceConstants => 'Verze kódu Dart';

  @override
  String get diagnosticPackageName => 'Název balíčku';

  @override
  String get diagnosticFlavor => 'Varianta aplikace';

  @override
  String get diagnosticBuildType => 'Typ sestavení';

  @override
  String get diagnosticExternalUpdaterEnabled => 'Externí aktualizace povoleny';

  @override
  String get diagnosticProcessStaleAfterInstall =>
      'Zastaralý proces po instalaci';

  @override
  String get diagnosticProcessStarted => 'Spuštění procesu';

  @override
  String get diagnosticPackageLastUpdated => 'Poslední aktualizace';

  @override
  String get diagnosticPackageFirstInstalled => 'První instalace';

  @override
  String get diagnosticInstaller => 'Instalátor';

  @override
  String get diagnosticBuild => 'Sestavení';

  @override
  String get diagnosticBuildTimeUTC => 'Čas sestavení UTC';

  @override
  String get diagnosticGitCommit => 'Commit Git';

  @override
  String get diagnosticDeviceAndroid => 'Zařízení / Android';

  @override
  String get diagnosticManufacturer => 'Výrobce';

  @override
  String get diagnosticBrand => 'Značka';

  @override
  String get diagnosticModel => 'Model';

  @override
  String get diagnosticDevice => 'Zařízení';

  @override
  String get diagnosticProduct => 'Produkt';

  @override
  String get diagnosticHardware => 'Hardware';

  @override
  String get diagnosticAPILevel => 'Úroveň API';

  @override
  String get diagnosticSecurityPatch => 'Bezpečnostní oprava';

  @override
  String get diagnosticBuildID => 'ID sestavení';

  @override
  String get diagnostic64BitProcess => '64bitový proces';

  @override
  String get diagnosticLocale => 'Jazyk systému';

  @override
  String get diagnosticTimeZone => 'Časové pásmo';

  @override
  String get diagnosticDisplayResources => 'Displej / prostředky';

  @override
  String get diagnosticPhysicalDisplay => 'Rozlišení displeje';

  @override
  String get diagnosticDensity => 'Hustota pixelů';

  @override
  String get diagnosticMemoryAvailable => 'Volná paměť';

  @override
  String get diagnosticMemoryTotal => 'Celková paměť';

  @override
  String get diagnosticLowMemoryFlag => 'Nedostatek paměti';

  @override
  String get diagnosticStorageAvailable => 'Volné místo';

  @override
  String get diagnosticStorageTotal => 'Celkové úložiště';

  @override
  String get diagnosticBattery => 'Baterie';

  @override
  String get diagnosticIgnoringBatteryOptimizations =>
      'Výjimka z úspory baterie';

  @override
  String get diagnosticNetworkCamera => 'Síť / fotoaparát';

  @override
  String get diagnosticWiFiSSID => 'SSID Wi-Fi';

  @override
  String get diagnosticDeviceWiFiIP => 'IP zařízení ve Wi-Fi';

  @override
  String get diagnosticActiveTransports => 'Aktivní připojení';

  @override
  String get diagnosticNetworkValidated => 'Síť ověřena';

  @override
  String get diagnosticNetworkMetered => 'Měřená síť';

  @override
  String get diagnosticCameraEndpoint => 'Adresa API fotoaparátu';

  @override
  String get diagnosticCameraIP => 'IP fotoaparátu';

  @override
  String get diagnosticSavedCameras => 'Uložené fotoaparáty';

  @override
  String get diagnosticApplicationState => 'Stav aplikace';

  @override
  String get diagnosticBackgroundDownloadRunning => 'Stahování na pozadí běží';

  @override
  String get diagnosticDownloadedHistoryEntries => 'Záznamy historie stahování';

  @override
  String get diagnosticExternalUpdateSupportedNow =>
      'Externí aktualizace dostupná';

  @override
  String get diagnosticPermissions => 'Oprávnění';

  @override
  String get diagnosticProcess => 'Proces';

  @override
  String get diagnosticDeviceUptime => 'Doba běhu zařízení';

  @override
  String get diagnosticDebuggablePackage => 'Ladění povoleno';

  @override
  String get diagnosticNativeLibraryDir => 'Adresář nativních knihoven';

  @override
  String get diagnosticDeclaredPermissions => 'Deklarovaná oprávnění';

  @override
  String get diagnosticUnknown => 'neznámé';

  @override
  String get diagnosticUnavailable => 'nedostupné';

  @override
  String get diagnosticYes => 'ano';

  @override
  String get diagnosticNo => 'ne';

  @override
  String get diagnosticGRANTED => 'POVOLENO';

  @override
  String get diagnosticDenied => 'zamítnuto';

  @override
  String get diagnosticNone => 'žádné';
  @override
  String get helpTitle => 'Nápověda a informace';

  @override
  String get helpConnectTitle => 'Připojení fotoaparátu';

  @override
  String get helpConnectBody => 'Zapněte Wi-Fi fotoaparátu a zobrazte jeho QR kód. V Androidu otevřete skener QR, povolte požadovaná oprávnění a postupujte podle pokynů. Na počítači nebo v prohlížeči se připojte k Wi-Fi fotoaparátu v nastavení systému a zkuste připojení znovu.';

  @override
  String get helpDemoBody => 'V demo režimu si prohlédněte galerii bez fotoaparátu, listujte náhledy, měňte zobrazení a filtrujte podle formátu či data. Stahování a mazání jsou simulované.';

  @override
  String get helpDownloadBody => 'Vyberte soubory ke stažení. V Androidu sledujte průběh v oznámení. Před smazáním originálů ověřte úplnost stažených souborů. Smazání z fotoaparátu je nevratné.';

  @override
  String get helpTroubleshootTitle => 'Problémy s připojením';

  @override
  String get helpTroubleshootBody => 'Nenechte fotoaparát usnout a ponechte Wi-Fi zapnutou. Ověřte připojení k síti fotoaparátu i bez internetu a oprávnění Wi-Fi. Zkuste připojení znovu. Pokud nelze načíst seznam souborů, zkontrolujte paměťovou kartu.';

  @override
  String get helpLinkFailed => 'Obsah nelze otevřít.';

  @override
  String get helpPolicyEnglish => 'Úplné přiložené zásady ochrany soukromí jsou v angličtině.';

  @override
  String get helpOnlinePolicy => 'Otevřít zásady online';

  @override
  String get cameraTools => 'Funkce fotoaparátu';

  @override
  String get favoriteShots => 'Oblíbené';

  @override
  String get pairedShots => 'Seskupit RAW + JPEG';

  @override
  String get fileDetails => 'Podrobnosti souboru';

  @override
  String get lockedShots => 'Chráněné';

  @override
  String get missingCopy => 'Bez záznamu o stažení';

  @override
  String get resultUnknown => 'Nepotvrzeno';

  @override
  String get cardChanged => 'Zkontrolujte fotoaparát a SD kartu a obnovte seznam';

  @override
  String get queueBusy => 'Nejprve dokončete nebo zrušte přenosy';

  @override
  String get rawFavorites => 'Stáhnout oblíbené RAW';

  @override
  String get selectedOnly => 'Smažou se jen zobrazené soubory.';

  @override
  String get shareMarked => 'Označeno ve fotoaparátu';

  @override
  String get bleSearch => 'Hledání fotoaparátu přes Bluetooth…';

  @override
  String get bleWake => 'Probouzení fotoaparátu…';

  @override
  String get bleConnect => 'Připojování přes Bluetooth…';

  @override
  String get bleStartWifi => 'Zapínání Wi-Fi fotoaparátu…';

  @override
  String get bleFallback => 'Bluetooth není k dispozici. Zkouším Wi-Fi…';

  @override
  String get bleDenied => 'Kód Bluetooth byl odmítnut. Znovu načtěte QR kód fotoaparátu.';

  @override
  String get bleStandby => 'Zkontrolujte Bluetooth a pohotovostní režim při vypnutí nebo zapněte Wi-Fi fotoaparátu ručně.';
}
