// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Slovak (`sk`).
class AppLocalizationsSk extends AppLocalizations {
  AppLocalizationsSk([String locale = 'sk']) : super(locale);

  @override
  String get appTitle => 'Camera WiFi Manager';

  @override
  String get checkingCamera => 'Kontrola fotoaparátu…';

  @override
  String connectingTo(Object name) {
    return 'Pripájanie k $name…';
  }

  @override
  String get wifiConnected => 'Wi-Fi pripojená, hľadanie fotoaparátu…';

  @override
  String get wifiFailed => 'Pripojenie k Wi-Fi zlyhalo';

  @override
  String get cannotConnect =>
      'Nedá sa pripojiť k fotoaparátu.\nNajprv sa pripojte k jeho Wi-Fi.';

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
  String get noSavedCameras => 'Zatiaľ nie sú uložené žiadne fotoaparáty.';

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
  String get trademarkDisclaimer =>
      'Olympus a OM System sú ochranné známky príslušných vlastníkov. Táto neoficiálna aplikácia nie je prepojená s OM Digital Solutions.';

  @override
  String get rawOnly => 'Iba RAW';

  @override
  String get jpgOnly => 'Iba JPG';

  @override
  String get updateAvailable => 'Dostupná aktualizácia';

  @override
  String updateVersionAvailable(String value) {
    return 'Je dostupný Camera WiFi Manager $value.';
  }

  @override
  String get whatsNew => 'Novinky';

  @override
  String get downloadUpdateBackground => 'Stiahnuť aktualizáciu na pozadí?';

  @override
  String get later => 'Neskôr';

  @override
  String get update => 'Aktualizovať';

  @override
  String get allowUpdateInstall =>
      'Povoľte aplikácii Camera WiFi Manager inštaláciu aktualizácií a vráťte sa do aplikácie.';

  @override
  String get notificationsDisabled =>
      'Oznámenia sú vypnuté. Priebeh a tlačidlo inštalácie zostanú v aplikácii viditeľné.';

  @override
  String get updateStarted =>
      'Sťahovanie aktualizácie sa začalo. Automatické pripojenie fotoaparátu je do dokončenia pozastavené.';

  @override
  String get installerUnavailable =>
      'Inštalátor sa nedá otvoriť. Skúste to znova tlačidlom Inštalovať.';

  @override
  String get backgroundDownloadFinished => 'Sťahovanie na pozadí dokončené.';

  @override
  String get noDownloadedFiles => 'V tomto zobrazení nie sú stiahnuté súbory.';

  @override
  String get filesQueued => 'Súbory pridané do frontu sťahovania.';

  @override
  String get updateDownloaded => 'Aktualizácia stiahnutá';

  @override
  String updateReady(String value) {
    return 'Camera WiFi Manager $value je pripravený na inštaláciu.';
  }

  @override
  String get updateDownloadFailed => 'Stiahnutie aktualizácie zlyhalo';

  @override
  String get apkDownloadFailed =>
      'APK sa nepodarilo stiahnuť. Skontrolujte internetové pripojenie a skúste to znova.';

  @override
  String get updatePaused => 'Aktualizácia pozastavená';

  @override
  String get waitingInternet =>
      'Čakanie na internet. Nepripájajte sa k Wi-Fi fotoaparátu pred dokončením sťahovania APK.';

  @override
  String get androidDownloadPaused =>
      'Android pozastavil sťahovanie a automaticky ho zopakuje.';

  @override
  String get downloadingUpdate => 'Sťahovanie aktualizácie';

  @override
  String get keepInternet =>
      'Zachovajte internetové pripojenie. Automatické pripojenie fotoaparátu je dočasne vypnuté.';

  @override
  String get preparingDownload => 'Príprava sťahovania…';

  @override
  String installVersion(String value) {
    return 'Inštalovať $value';
  }

  @override
  String get retry => 'Skúsiť znova';

  @override
  String get cancelUpdateConnect => 'Zrušiť aktualizáciu a pripojiť fotoaparát';

  @override
  String get selectDownloaded => 'Vybrať stiahnuté';

  @override
  String get listView => 'Zoznam';

  @override
  String get gridView => 'Mriežka';

  @override
  String get refreshGallery => 'Obnoviť galériu';

  @override
  String get aboutApp => 'O aplikácii Camera WiFi Manager';

  @override
  String get tryDemo => 'Vyskúšať ukážku';

  @override
  String selectedCount(String value) {
    return 'Vybrané: $value';
  }

  @override
  String get cancelSelection => 'Zrušiť výber';

  @override
  String get downloadSelected => 'Stiahnuť vybrané';

  @override
  String get deleteSelected => 'Vymazať vybrané';

  @override
  String get connectCamera => 'Pripojiť fotoaparát';

  @override
  String get moreActions => 'Ďalšie akcie';

  @override
  String get connecting => 'Pripájanie fotoaparátu…';

  @override
  String get downloadTooltip => 'Stiahnuť';

  @override
  String get deleteTooltip => 'Vymazať';

  @override
  String get queuedForDownload => 'Vo fronte sťahovania';

  @override
  String queuedFile(String value) {
    return 'Vo fronte: $value';
  }

  @override
  String get downloadRetry => 'Sťahovanie zlyhalo. Ťuknutím zopakujte.';

  @override
  String get failedPreview => 'Náhľad sa nedá načítať';

  @override
  String get loadingPreview => 'Načítanie náhľadu…';

  @override
  String get finishDownloads =>
      'Pred mazaním súborov fotoaparátu dokončite sťahovanie.';

  @override
  String get deleteFailed => 'Mazanie zlyhalo';

  @override
  String deleteConfirmFile(String value) {
    return 'Vymazať $value? Túto akciu nemožno vrátiť!';
  }

  @override
  String downloadConfirmCount(String value, String size) {
    return 'Stiahnuť $value súborov ($size)?';
  }

  @override
  String deleteConfirmCount(String value, String size) {
    return 'Vymazať $value súborov ($size)? Túto akciu nemožno vrátiť!';
  }

  @override
  String deleteResults(String value, String failed) {
    return 'Vymazané: $value; chýb: $failed';
  }

  @override
  String get connectionFailed =>
      'Pripojenie zlyhalo. Skontrolujte Wi-Fi fotoaparátu a oprávnenia.';

  @override
  String get unknownQr => 'Neznámy formát QR';

  @override
  String connectInstructions(String value) {
    return 'Pripojte sa k $value v nastaveniach Wi-Fi, vráťte sa a stlačte Hotovo.';
  }

  @override
  String get connect => 'Pripojiť';

  @override
  String get showInstructions => 'Zobraziť pokyny na pripojenie';

  @override
  String get done => 'Hotovo';

  @override
  String get password => 'Heslo';

  @override
  String get cameraPermissionExplanation =>
      'Prístup ku kamere slúži iba na skenovanie QR. Môžete vybrať uložený fotoaparát alebo zadať údaje Wi-Fi.';

  @override
  String get allowCamera => 'Povoliť kameru';

  @override
  String get permissionTitle => 'Prístup k Wi-Fi fotoaparátu';

  @override
  String get nearbyExplanation =>
      'Prístup k zariadeniam v okolí umožní pripojenie fotoaparátu. Android 12 a starší vyžaduje polohu pre Wi-Fi. Aplikácia polohu neurčuje.';

  @override
  String get continueAction => 'Pokračovať';

  @override
  String get privacyPolicy => 'Ochrana súkromia';

  @override
  String get appDescription =>
      'Správca súborov cez Wi-Fi pre fotoaparáty Olympus/OM System.';

  @override
  String changelogVersion(String value) {
    return 'Zmeny v$value';
  }

  @override
  String get systemLanguage => 'Systém';

  @override
  String get demoMode => 'Ukážka';

  @override
  String get demoExplanation =>
      'Iba simulácia. Bez fotoaparátu, siete a zmien skutočných súborov.';

  @override
  String get demoDownloadComplete => 'Simulované sťahovanie dokončené';

  @override
  String get demoDeleteConfirm => 'Vymazať ukážkové súbory?';

  @override
  String queueProgress(String done, String total, String remaining) {
    return 'Stiahnuté: $done z $total · zostáva: $remaining';
  }

  @override
  String queueFailed(String value) {
    return 'Chýb: $value';
  }

  @override
  String queueCurrent(String value) {
    return 'Teraz: $value';
  }

  @override
  String get resumeDownloads => 'Pokračovať v sťahovaní';

  @override
  String get cancelDownloads => 'Zrušiť sťahovanie';

  @override
  String get resumeFailed => 'Sťahovanie sa nedá obnoviť';

  @override
  String get originalCameraRequired =>
      'Pripojte pôvodný fotoaparát. Starší front bez identifikátora zrušte a pridajte znova.';

  @override
  String get nativeDownloadingTitle => 'Camera WiFi Manager — sťahovanie';

  @override
  String get nativeCompleteTitle =>
      'Camera WiFi Manager — sťahovanie dokončené';

  @override
  String nativeFilesDownloaded(String value) {
    return 'Stiahnuté súbory: $value';
  }

  @override
  String nativeDownloadFailures(String value, String failed) {
    return 'Stiahnuté: $value; chýb: $failed';
  }

  @override
  String get nativeStarting => 'Začínanie sťahovania…';

  @override
  String get nativeProgressChannel => 'Sťahovanie z fotoaparátu';

  @override
  String get nativeProgressDescription =>
      'Priebeh sťahovania fotografií a videí';

  @override
  String get nativeCompleteChannel => 'Sťahovanie dokončené';

  @override
  String get nativeCompleteDescription =>
      'Oznámenia po dokončení sťahovania z fotoaparátu';

  @override
  String get aboutChangelog => '• Camera WiFi Manager je teraz na Google Play. Na webe a v README nájdete odkaz na stiahnutie a QR kód.';

  @override
  String get debugInformation => 'Diagnostika';

  @override
  String get refresh => 'Obnoviť';

  @override
  String get debugCopied => 'Diagnostická správa skopírovaná do schránky.';

  @override
  String get copyDebugReport => 'Kopírovať úplnú správu';

  @override
  String get diagnosticsFailed => 'Diagnostiku sa nedá získať.';

  @override
  String get diagnosticsTip =>
      'Podržaním štyroch prstov na aplikácii asi 0,35 sekundy otvoríte túto obrazovku.';

  @override
  String get staleProcess =>
      'Proces bol spustený pred aktualizáciou APK. Reštartujte aplikáciu.';

  @override
  String get versionMismatch =>
      'Verzia balíka Android nezodpovedá verzii kódu Dart.';

  @override
  String versionConsistent(String value, String build) {
    return 'Verzia súhlasí: $value (zostava $build).';
  }

  @override
  String get aboutDiagnosticsHint =>
      'O aplikácii. Podržaním otvoríte diagnostiku.';

  @override
  String get browserWifiExplanation =>
      'Prehliadač nemôže automaticky prepnúť Wi-Fi. Pripojte fotoaparát v nastaveniach systému a vráťte sa.';

  @override
  String get nativeUpdateReady =>
      'Camera WiFi Manager: aktualizácia pripravená';

  @override
  String get nativeUpdateInstall => 'Ťuknutím nainštalujte aktualizáciu';

  @override
  String get nativeUpdateFailed => 'Camera WiFi Manager: aktualizácia zlyhala';

  @override
  String get nativeUpdateRetry =>
      'Otvorte aplikáciu a skúste to znova s internetom';

  @override
  String get nativeUpdateChannel => 'Aktualizácie aplikácie';

  @override
  String get nativeUpdateDescription => 'Oznámenia o pripravenej aktualizácii';

  @override
  String get nativeUpdating => 'Sťahovanie aktualizácie aplikácie';

  @override
  String get diagnosticApplication => 'Aplikácia';

  @override
  String get diagnosticRuntimePackageVersion => 'Nainštalovaná verzia';

  @override
  String get diagnosticDartSourceConstants => 'Verzia kódu Dart';

  @override
  String get diagnosticPackageName => 'Názov balíka';

  @override
  String get diagnosticFlavor => 'Variant aplikácie';

  @override
  String get diagnosticBuildType => 'Typ zostavy';

  @override
  String get diagnosticExternalUpdaterEnabled =>
      'Externé aktualizácie povolené';

  @override
  String get diagnosticProcessStaleAfterInstall =>
      'Zastaraný proces po inštalácii';

  @override
  String get diagnosticProcessStarted => 'Spustenie procesu';

  @override
  String get diagnosticPackageLastUpdated => 'Posledná aktualizácia';

  @override
  String get diagnosticPackageFirstInstalled => 'Prvá inštalácia';

  @override
  String get diagnosticInstaller => 'Inštalátor';

  @override
  String get diagnosticBuild => 'Zostava';

  @override
  String get diagnosticBuildTimeUTC => 'Čas zostavy UTC';

  @override
  String get diagnosticGitCommit => 'Commit Git';

  @override
  String get diagnosticDeviceAndroid => 'Zariadenie / Android';

  @override
  String get diagnosticManufacturer => 'Výrobca';

  @override
  String get diagnosticBrand => 'Značka';

  @override
  String get diagnosticModel => 'Model';

  @override
  String get diagnosticDevice => 'Zariadenie';

  @override
  String get diagnosticProduct => 'Produkt';

  @override
  String get diagnosticHardware => 'Hardvér';

  @override
  String get diagnosticAPILevel => 'Úroveň API';

  @override
  String get diagnosticSecurityPatch => 'Bezpečnostná oprava';

  @override
  String get diagnosticBuildID => 'ID zostavy';

  @override
  String get diagnostic64BitProcess => '64-bitový proces';

  @override
  String get diagnosticLocale => 'Jazyk systému';

  @override
  String get diagnosticTimeZone => 'Časové pásmo';

  @override
  String get diagnosticDisplayResources => 'Displej / prostriedky';

  @override
  String get diagnosticPhysicalDisplay => 'Rozlíšenie displeja';

  @override
  String get diagnosticDensity => 'Hustota pixelov';

  @override
  String get diagnosticMemoryAvailable => 'Voľná pamäť';

  @override
  String get diagnosticMemoryTotal => 'Celková pamäť';

  @override
  String get diagnosticLowMemoryFlag => 'Nedostatok pamäte';

  @override
  String get diagnosticStorageAvailable => 'Voľné miesto';

  @override
  String get diagnosticStorageTotal => 'Celkové úložisko';

  @override
  String get diagnosticBattery => 'Batéria';

  @override
  String get diagnosticIgnoringBatteryOptimizations =>
      'Výnimka z úspory batérie';

  @override
  String get diagnosticNetworkCamera => 'Sieť / fotoaparát';

  @override
  String get diagnosticWiFiSSID => 'SSID Wi-Fi';

  @override
  String get diagnosticDeviceWiFiIP => 'IP zariadenia vo Wi-Fi';

  @override
  String get diagnosticActiveTransports => 'Aktívne pripojenia';

  @override
  String get diagnosticNetworkValidated => 'Sieť overená';

  @override
  String get diagnosticNetworkMetered => 'Meraná sieť';

  @override
  String get diagnosticCameraEndpoint => 'Adresa API fotoaparátu';

  @override
  String get diagnosticCameraIP => 'IP fotoaparátu';

  @override
  String get diagnosticSavedCameras => 'Uložené fotoaparáty';

  @override
  String get diagnosticApplicationState => 'Stav aplikácie';

  @override
  String get diagnosticBackgroundDownloadRunning => 'Sťahovanie na pozadí beží';

  @override
  String get diagnosticDownloadedHistoryEntries =>
      'Záznamy histórie sťahovania';

  @override
  String get diagnosticExternalUpdateSupportedNow =>
      'Externá aktualizácia dostupná';

  @override
  String get diagnosticPermissions => 'Oprávnenia';

  @override
  String get diagnosticProcess => 'Proces';

  @override
  String get diagnosticDeviceUptime => 'Doba behu zariadenia';

  @override
  String get diagnosticDebuggablePackage => 'Ladenie povolené';

  @override
  String get diagnosticNativeLibraryDir => 'Adresár natívnych knižníc';

  @override
  String get diagnosticDeclaredPermissions => 'Deklarované oprávnenia';

  @override
  String get diagnosticUnknown => 'neznáme';

  @override
  String get diagnosticUnavailable => 'nedostupné';

  @override
  String get diagnosticYes => 'áno';

  @override
  String get diagnosticNo => 'nie';

  @override
  String get diagnosticGRANTED => 'POVOLENÉ';

  @override
  String get diagnosticDenied => 'zamietnuté';

  @override
  String get diagnosticNone => 'žiadne';
  @override
  String get helpTitle => 'Pomoc a informácie';

  @override
  String get helpConnectTitle => 'Pripojenie fotoaparátu';

  @override
  String get helpConnectBody => 'Zapnite Wi-Fi fotoaparátu a zobrazte jeho QR kód. V Androide otvorte skener QR, povoľte požadované oprávnenia a postupujte podľa pokynov. Na počítači alebo v prehliadači sa pripojte k Wi-Fi fotoaparátu v nastaveniach systému a skúste pripojenie znova.';

  @override
  String get helpDemoBody => 'V demo režime si prezrite galériu bez fotoaparátu, listujte náhľadmi, meňte zobrazenie a filtrujte podľa formátu alebo dátumu. Sťahovanie a mazanie sú simulované.';

  @override
  String get helpDownloadBody => 'Vyberte súbory na stiahnutie. V Androide sledujte priebeh v oznámení. Pred vymazaním originálov overte úplnosť stiahnutých súborov. Vymazanie z fotoaparátu je nezvratné.';

  @override
  String get helpTroubleshootTitle => 'Problémy s pripojením';

  @override
  String get helpTroubleshootBody => 'Nenechajte fotoaparát zaspať a ponechajte Wi-Fi zapnutú. Overte pripojenie k sieti fotoaparátu aj bez internetu a oprávnenia Wi-Fi. Skúste pripojenie znova. Ak sa zoznam súborov nedá načítať, skontrolujte pamäťovú kartu.';

  @override
  String get helpLinkFailed => 'Obsah sa nepodarilo otvoriť.';

  @override
  String get helpPolicyEnglish => 'Úplné pribalené zásady ochrany súkromia sú v angličtine.';

  @override
  String get helpOnlinePolicy => 'Otvoriť zásady online';

  @override
  String get cameraTools => 'Funkcie fotoaparátu';

  @override
  String get favoriteShots => 'Obľúbené';

  @override
  String get pairedShots => 'Zoskupiť RAW + JPEG';

  @override
  String get fileDetails => 'Podrobnosti súboru';

  @override
  String get lockedShots => 'Chránené';

  @override
  String get missingCopy => 'Bez záznamu o stiahnutí';

  @override
  String get resultUnknown => 'Nepotvrdené';

  @override
  String get cardChanged => 'Skontrolujte fotoaparát a SD kartu a obnovte zoznam';

  @override
  String get queueBusy => 'Najprv dokončite alebo zrušte prenosy';

  @override
  String get rawFavorites => 'Stiahnuť obľúbené RAW';

  @override
  String get selectedOnly => 'Odstránia sa len zobrazené súbory.';

  @override
  String get shareMarked => 'Označené vo fotoaparáte';

  @override
  String get bleSearch => 'Hľadanie fotoaparátu cez Bluetooth…';

  @override
  String get bleWake => 'Prebúdzanie fotoaparátu…';

  @override
  String get bleConnect => 'Pripájanie cez Bluetooth…';

  @override
  String get bleStartWifi => 'Zapínanie Wi-Fi fotoaparátu…';

  @override
  String get bleFallback => 'Bluetooth nie je dostupný. Skúšam Wi-Fi…';

  @override
  String get bleDenied => 'Kód Bluetooth bol odmietnutý. Znova načítajte QR kód fotoaparátu.';

  @override
  String get bleStandby => 'Skontrolujte Bluetooth a pohotovostný režim pri vypnutí alebo zapnite Wi-Fi fotoaparátu ručne.';
}
