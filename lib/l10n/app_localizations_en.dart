// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Camera WiFi Manager';

  @override
  String get checkingCamera => 'Checking camera...';

  @override
  String connectingTo(Object name) {
    return 'Connecting to $name...';
  }

  @override
  String get wifiConnected => 'WiFi connected, reaching camera...';

  @override
  String get wifiFailed => 'WiFi connection failed';

  @override
  String get cannotConnect =>
      'Cannot connect to camera.\nConnect to camera WiFi first.';

  @override
  String get retrying => 'Retrying...';

  @override
  String get loadingCameraInfo => 'Loading camera info...';

  @override
  String get loadingFileList => 'Loading file list...';

  @override
  String get downloadFiles => 'Download Files';

  @override
  String get deleteFiles => 'Delete Files';

  @override
  String get downloadFirst => 'Select files to download first';

  @override
  String get deleteFirst => 'Select files to delete first';

  @override
  String get download => 'DOWNLOAD';

  @override
  String get delete => 'DELETE';

  @override
  String get cancel => 'Cancel';

  @override
  String get selectFiles => 'Select files';

  @override
  String get selectAllDelete => 'Select All & Delete';

  @override
  String get noFilesFound => 'No files found';

  @override
  String get clearFilters => 'Clear filters';

  @override
  String get connected => 'Connected';

  @override
  String get disconnected => 'Disconnected';

  @override
  String get loading => 'Loading...';

  @override
  String get about => 'About';

  @override
  String get savedCameras => 'Saved cameras';

  @override
  String get noSavedCameras => 'No cameras saved yet.';

  @override
  String get selectAll => 'Select all';

  @override
  String get deselectAll => 'Deselect all';

  @override
  String get selectByDates => 'Select by dates';

  @override
  String get showRaw => 'Show RAW files';

  @override
  String get hideRaw => 'Hide RAW files';

  @override
  String get info => 'Info';

  @override
  String get retryConnection => 'Retry Connection';

  @override
  String get scanQr => 'Scan QR Code';

  @override
  String get connectWifi => 'Connect WiFi';

  @override
  String get filterByDate => 'Filter by Date';

  @override
  String get allDates => 'All dates';

  @override
  String get dateRange => 'Date Range';

  @override
  String get from => 'From...';

  @override
  String get to => 'To...';

  @override
  String get applyRange => 'Apply Range';

  @override
  String get noDatesAvailable => 'No dates available';

  @override
  String get downloading => 'Downloading...';

  @override
  String get deletingFiles => 'Deleting files...';

  @override
  String get files => 'files';

  @override
  String get trademarkDisclaimer =>
      'Olympus and OM System are trademarks of their respective owners. This is an unofficial app, not affiliated with or endorsed by OM Digital Solutions.';

  @override
  String get rawOnly => 'RAW only';

  @override
  String get jpgOnly => 'JPG only';

  @override
  String get updateAvailable => 'Update available';

  @override
  String updateVersionAvailable(String value) {
    return 'Camera WiFi Manager $value is available.';
  }

  @override
  String get whatsNew => 'What\'s new';

  @override
  String get downloadUpdateBackground =>
      'Download this update in the background?';

  @override
  String get later => 'Later';

  @override
  String get update => 'Update';

  @override
  String get allowUpdateInstall =>
      'Allow Camera WiFi Manager to install updates, then return to the app.';

  @override
  String get notificationsDisabled =>
      'Notifications are off. Download progress and the Install button will remain visible in Camera WiFi Manager.';

  @override
  String get updateStarted =>
      'Update download started. Camera auto-connect is paused until it finishes.';

  @override
  String get installerUnavailable =>
      'The installer could not be opened. Use the Install button to try again.';

  @override
  String get backgroundDownloadFinished => 'Background download finished.';

  @override
  String get noDownloadedFiles => 'No downloaded files in the current view.';

  @override
  String get filesQueued => 'Files added to download queue.';

  @override
  String get updateDownloaded => 'Update downloaded';

  @override
  String updateReady(String value) {
    return 'Camera WiFi Manager $value is ready to install.';
  }

  @override
  String get updateDownloadFailed => 'Update download failed';

  @override
  String get apkDownloadFailed =>
      'The APK could not be downloaded. Check the internet connection and retry.';

  @override
  String get updatePaused => 'Update paused';

  @override
  String get waitingInternet =>
      'Waiting for internet. Do not connect to the camera Wi-Fi until the APK finishes downloading.';

  @override
  String get androidDownloadPaused =>
      'Android paused the download and will retry automatically.';

  @override
  String get downloadingUpdate => 'Downloading update';

  @override
  String get keepInternet =>
      'Keep an internet connection. Camera auto-connect is temporarily disabled.';

  @override
  String get preparingDownload => 'Preparing download…';

  @override
  String installVersion(String value) {
    return 'Install $value';
  }

  @override
  String get retry => 'Retry';

  @override
  String get cancelUpdateConnect => 'Cancel update and connect to camera';

  @override
  String get selectDownloaded => 'Select downloaded';

  @override
  String get listView => 'List view';

  @override
  String get gridView => 'Grid view';

  @override
  String get refreshGallery => 'Refresh gallery';

  @override
  String get aboutApp => 'About Camera WiFi Manager';

  @override
  String get tryDemo => 'Try demo mode';

  @override
  String selectedCount(String value) {
    return '$value selected';
  }

  @override
  String get cancelSelection => 'Cancel selection';

  @override
  String get downloadSelected => 'Download selected';

  @override
  String get deleteSelected => 'Delete selected';

  @override
  String get connectCamera => 'Connect to camera';

  @override
  String get moreActions => 'More actions';

  @override
  String get connecting => 'Connecting to camera…';

  @override
  String get downloadTooltip => 'Download';

  @override
  String get deleteTooltip => 'Delete';

  @override
  String get queuedForDownload => 'Queued for download';

  @override
  String queuedFile(String value) {
    return 'Queued: $value';
  }

  @override
  String get downloadRetry => 'Download failed. Tap to retry.';

  @override
  String get failedPreview => 'Failed to load preview';

  @override
  String get loadingPreview => 'Loading preview…';

  @override
  String get finishDownloads =>
      'Finish downloads before deleting camera files.';

  @override
  String get deleteFailed => 'Deletion failed';

  @override
  String deleteConfirmFile(String value) {
    return 'Delete $value? This cannot be undone!';
  }

  @override
  String downloadConfirmCount(String value, String size) {
    return 'Download $value file(s) ($size)?';
  }

  @override
  String deleteConfirmCount(String value, String size) {
    return 'Delete $value file(s) ($size)? This cannot be undone!';
  }

  @override
  String deleteResults(String value, String failed) {
    return 'Deleted: $value; failed: $failed';
  }

  @override
  String get connectionFailed =>
      'Connection failed. Check camera Wi-Fi and permissions.';

  @override
  String get unknownQr => 'Unknown QR format';

  @override
  String connectInstructions(String value) {
    return 'Connect to $value in system Wi-Fi settings, then return and press Done.';
  }

  @override
  String get connect => 'Connect';

  @override
  String get showInstructions => 'Show connection instructions';

  @override
  String get done => 'Done';

  @override
  String get password => 'Password';

  @override
  String get cameraPermissionExplanation =>
      'Camera access is used only to scan the camera’s QR code. You can also use saved cameras or enter Wi-Fi details.';

  @override
  String get allowCamera => 'Allow camera access';

  @override
  String get permissionTitle => 'Camera Wi-Fi access';

  @override
  String get nearbyExplanation =>
      'Nearby devices access connects directly to the camera. Android 12 and older use location permission for Wi-Fi. The app does not determine your physical location.';

  @override
  String get continueAction => 'Continue';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get appDescription =>
      'Wi-Fi file manager for Olympus/OM System cameras.';

  @override
  String changelogVersion(String value) {
    return 'Changelog v$value';
  }

  @override
  String get systemLanguage => 'System';

  @override
  String get demoMode => 'Demo mode';

  @override
  String get demoExplanation =>
      'Simulation only. No camera, network or real file changes.';

  @override
  String get demoDownloadComplete => 'Simulated download complete';

  @override
  String get demoDeleteConfirm => 'Delete demo files?';

  @override
  String queueProgress(String done, String total, String remaining) {
    return 'Downloads: $done of $total · $remaining remaining';
  }

  @override
  String queueFailed(String value) {
    return 'Failed: $value';
  }

  @override
  String queueCurrent(String value) {
    return 'Now: $value';
  }

  @override
  String get resumeDownloads => 'Resume downloads';

  @override
  String get cancelDownloads => 'Cancel downloads';

  @override
  String get resumeFailed => 'Could not resume downloads';

  @override
  String get originalCameraRequired =>
      'Connect to the original camera to resume this queue. Unidentified older queues must be cancelled and added again.';

  @override
  String get nativeDownloadingTitle => 'Camera WiFi Manager — downloading';

  @override
  String get nativeCompleteTitle => 'Camera WiFi Manager — download complete';

  @override
  String nativeFilesDownloaded(String value) {
    return 'Files downloaded: $value';
  }

  @override
  String nativeDownloadFailures(String value, String failed) {
    return 'Downloaded: $value; failed: $failed';
  }

  @override
  String get nativeStarting => 'Starting download…';

  @override
  String get nativeProgressChannel => 'Camera downloads';

  @override
  String get nativeProgressDescription => 'Photo and video download progress';

  @override
  String get nativeCompleteChannel => 'Download completed';

  @override
  String get nativeCompleteDescription => 'Alerts when camera downloads finish';

  @override
  String get aboutChangelog => '• Camera WiFi Manager is now on Google Play. The website and README include a download link and QR code.';

  @override
  String get debugInformation => 'Debug information';

  @override
  String get refresh => 'Refresh';

  @override
  String get debugCopied => 'Debug report copied to clipboard.';

  @override
  String get copyDebugReport => 'Copy full debug report';

  @override
  String get diagnosticsFailed => 'Could not collect diagnostics.';

  @override
  String get diagnosticsTip =>
      'Hold four fingers on the app for about 0.35 seconds to open this screen.';

  @override
  String get staleProcess =>
      'The running process started before the installed APK was updated. Restart the app.';

  @override
  String get versionMismatch =>
      'Android package version and Dart source version do not match.';

  @override
  String versionConsistent(String value, String build) {
    return 'Runtime version is consistent: $value (build $build).';
  }

  @override
  String get aboutDiagnosticsHint => 'About. Hold for diagnostics.';

  @override
  String get browserWifiExplanation =>
      'Browsers cannot switch Wi-Fi automatically. Connect to the camera in system settings, then return here.';

  @override
  String get nativeUpdateReady => 'Camera WiFi Manager update ready';

  @override
  String get nativeUpdateInstall => 'Tap to install the downloaded update';

  @override
  String get nativeUpdateFailed => 'Camera WiFi Manager update failed';

  @override
  String get nativeUpdateRetry =>
      'Open the app and retry when internet is available';

  @override
  String get nativeUpdateChannel => 'Application updates';

  @override
  String get nativeUpdateDescription =>
      'Alerts when an application update is ready';

  @override
  String get nativeUpdating => 'Downloading application update';

  @override
  String get diagnosticApplication => 'Application';

  @override
  String get diagnosticRuntimePackageVersion => 'Runtime package version';

  @override
  String get diagnosticDartSourceConstants => 'Dart source constants';

  @override
  String get diagnosticPackageName => 'Package name';

  @override
  String get diagnosticFlavor => 'Flavor';

  @override
  String get diagnosticBuildType => 'Build type';

  @override
  String get diagnosticExternalUpdaterEnabled => 'External updater enabled';

  @override
  String get diagnosticProcessStaleAfterInstall =>
      'Process stale after install';

  @override
  String get diagnosticProcessStarted => 'Process started';

  @override
  String get diagnosticPackageLastUpdated => 'Package last updated';

  @override
  String get diagnosticPackageFirstInstalled => 'Package first installed';

  @override
  String get diagnosticInstaller => 'Installer';

  @override
  String get diagnosticBuild => 'Build';

  @override
  String get diagnosticBuildTimeUTC => 'Build time UTC';

  @override
  String get diagnosticGitCommit => 'Git commit';

  @override
  String get diagnosticDeviceAndroid => 'Device / Android';

  @override
  String get diagnosticManufacturer => 'Manufacturer';

  @override
  String get diagnosticBrand => 'Brand';

  @override
  String get diagnosticModel => 'Model';

  @override
  String get diagnosticDevice => 'Device';

  @override
  String get diagnosticProduct => 'Product';

  @override
  String get diagnosticHardware => 'Hardware';

  @override
  String get diagnosticAPILevel => 'API level';

  @override
  String get diagnosticSecurityPatch => 'Security patch';

  @override
  String get diagnosticBuildID => 'Build ID';

  @override
  String get diagnostic64BitProcess => '64-bit process';

  @override
  String get diagnosticLocale => 'Locale';

  @override
  String get diagnosticTimeZone => 'Time zone';

  @override
  String get diagnosticDisplayResources => 'Display / resources';

  @override
  String get diagnosticPhysicalDisplay => 'Physical display';

  @override
  String get diagnosticDensity => 'Density';

  @override
  String get diagnosticMemoryAvailable => 'Memory available';

  @override
  String get diagnosticMemoryTotal => 'Memory total';

  @override
  String get diagnosticLowMemoryFlag => 'Low-memory flag';

  @override
  String get diagnosticStorageAvailable => 'Storage available';

  @override
  String get diagnosticStorageTotal => 'Storage total';

  @override
  String get diagnosticBattery => 'Battery';

  @override
  String get diagnosticIgnoringBatteryOptimizations =>
      'Ignoring battery optimizations';

  @override
  String get diagnosticNetworkCamera => 'Network / camera';

  @override
  String get diagnosticWiFiSSID => 'Wi-Fi SSID';

  @override
  String get diagnosticDeviceWiFiIP => 'Device Wi-Fi IP';

  @override
  String get diagnosticActiveTransports => 'Active transports';

  @override
  String get diagnosticNetworkValidated => 'Network validated';

  @override
  String get diagnosticNetworkMetered => 'Network metered';

  @override
  String get diagnosticCameraEndpoint => 'Camera endpoint';

  @override
  String get diagnosticCameraIP => 'Camera IP';

  @override
  String get diagnosticSavedCameras => 'Saved cameras';

  @override
  String get diagnosticApplicationState => 'Application state';

  @override
  String get diagnosticBackgroundDownloadRunning =>
      'Background download running';

  @override
  String get diagnosticDownloadedHistoryEntries => 'Downloaded-history entries';

  @override
  String get diagnosticExternalUpdateSupportedNow =>
      'External update supported now';

  @override
  String get diagnosticPermissions => 'Permissions';

  @override
  String get diagnosticProcess => 'Process';

  @override
  String get diagnosticDeviceUptime => 'Device uptime';

  @override
  String get diagnosticDebuggablePackage => 'Debuggable package';

  @override
  String get diagnosticNativeLibraryDir => 'Native library dir';

  @override
  String get diagnosticDeclaredPermissions => 'Declared permissions';

  @override
  String get diagnosticUnknown => 'unknown';

  @override
  String get diagnosticUnavailable => 'unavailable';

  @override
  String get diagnosticYes => 'yes';

  @override
  String get diagnosticNo => 'no';

  @override
  String get diagnosticGRANTED => 'GRANTED';

  @override
  String get diagnosticDenied => 'denied';

  @override
  String get diagnosticNone => 'none';
  @override
  String get helpTitle => 'Help & information';

  @override
  String get helpConnectTitle => 'Connect a camera';

  @override
  String get helpConnectBody => 'Enable Wi-Fi on your camera and display its connection QR code. On Android, select Scan QR and allow the requested permissions. Scan the camera screen and follow the connection prompts. On desktop or Web, connect to the camera Wi-Fi in system settings and retry the connection.';

  @override
  String get helpDemoBody => 'Choose Try Demo to explore the gallery without a camera. Swipe previews, switch grid/list views and filter by format or date. Downloads and deletion are simulated.';

  @override
  String get helpDownloadBody => 'Select files to download. On Android, follow the download progress in the notification. Before deleting originals, verify that your downloaded files are complete. Camera deletion cannot be undone.';

  @override
  String get helpTroubleshootTitle => 'Connection problems';

  @override
  String get helpTroubleshootBody => 'Keep the camera awake and Wi-Fi enabled. Check that the device is connected to the camera network, even if it has no Internet access. Check Wi-Fi permissions, retry the connection and check the memory card if the file list cannot be read.';

  @override
  String get helpLinkFailed => 'Unable to open the requested content.';

  @override
  String get helpPolicyEnglish => 'The complete bundled privacy policy is provided in English.';

  @override
  String get helpOnlinePolicy => 'Open online policy';

  @override
  String get cameraTools => 'Camera capabilities';

  @override
  String get favoriteShots => 'Favorites';

  @override
  String get pairedShots => 'Group RAW + JPEG';

  @override
  String get fileDetails => 'File details';

  @override
  String get lockedShots => 'Protected';

  @override
  String get missingCopy => 'No download record';

  @override
  String get resultUnknown => 'Unverified';

  @override
  String get cardChanged => 'Check camera and SD card, then refresh';

  @override
  String get queueBusy => 'Finish or cancel transfers first';

  @override
  String get rawFavorites => 'Download favorite RAWs';

  @override
  String get selectedOnly => 'Only the displayed files will be deleted.';

  @override
  String get shareMarked => 'Marked on camera';

  @override
  String get bleSearch => 'Looking for the camera via Bluetooth…';

  @override
  String get bleWake => 'Waking the camera…';

  @override
  String get bleConnect => 'Connecting via Bluetooth…';

  @override
  String get bleStartWifi => 'Starting camera Wi-Fi…';

  @override
  String get bleFallback => 'Bluetooth unavailable. Trying Wi-Fi…';

  @override
  String get bleDenied => 'Bluetooth authentication failed. Scan the camera QR code again.';

  @override
  String get bleStandby => 'Check Bluetooth and Power-off Standby on the camera, or start its Wi-Fi manually.';
}
