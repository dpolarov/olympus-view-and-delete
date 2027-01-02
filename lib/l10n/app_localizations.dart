import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_cs.dart';
import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_pl.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_sk.dart';
import 'app_localizations_uk.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('cs'),
    Locale('de'),
    Locale('en'),
    Locale('fr'),
    Locale('ja'),
    Locale('pl'),
    Locale('ru'),
    Locale('sk'),
    Locale('uk'),
    Locale('zh'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Camera WiFi Manager'**
  String get appTitle;

  /// No description provided for @checkingCamera.
  ///
  /// In en, this message translates to:
  /// **'Checking camera...'**
  String get checkingCamera;

  /// No description provided for @connectingTo.
  ///
  /// In en, this message translates to:
  /// **'Connecting to {name}...'**
  String connectingTo(Object name);

  /// No description provided for @wifiConnected.
  ///
  /// In en, this message translates to:
  /// **'WiFi connected, reaching camera...'**
  String get wifiConnected;

  /// No description provided for @wifiFailed.
  ///
  /// In en, this message translates to:
  /// **'WiFi connection failed'**
  String get wifiFailed;

  /// No description provided for @cannotConnect.
  ///
  /// In en, this message translates to:
  /// **'Cannot connect to camera.\nConnect to camera WiFi first.'**
  String get cannotConnect;

  /// No description provided for @retrying.
  ///
  /// In en, this message translates to:
  /// **'Retrying...'**
  String get retrying;

  /// No description provided for @loadingCameraInfo.
  ///
  /// In en, this message translates to:
  /// **'Loading camera info...'**
  String get loadingCameraInfo;

  /// No description provided for @loadingFileList.
  ///
  /// In en, this message translates to:
  /// **'Loading file list...'**
  String get loadingFileList;

  /// No description provided for @downloadFiles.
  ///
  /// In en, this message translates to:
  /// **'Download Files'**
  String get downloadFiles;

  /// No description provided for @deleteFiles.
  ///
  /// In en, this message translates to:
  /// **'Delete Files'**
  String get deleteFiles;

  /// No description provided for @downloadFirst.
  ///
  /// In en, this message translates to:
  /// **'Select files to download first'**
  String get downloadFirst;

  /// No description provided for @deleteFirst.
  ///
  /// In en, this message translates to:
  /// **'Select files to delete first'**
  String get deleteFirst;

  /// No description provided for @download.
  ///
  /// In en, this message translates to:
  /// **'DOWNLOAD'**
  String get download;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'DELETE'**
  String get delete;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @selectFiles.
  ///
  /// In en, this message translates to:
  /// **'Select files'**
  String get selectFiles;

  /// No description provided for @selectAllDelete.
  ///
  /// In en, this message translates to:
  /// **'Select All & Delete'**
  String get selectAllDelete;

  /// No description provided for @noFilesFound.
  ///
  /// In en, this message translates to:
  /// **'No files found'**
  String get noFilesFound;

  /// No description provided for @clearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get clearFilters;

  /// No description provided for @connected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get connected;

  /// No description provided for @disconnected.
  ///
  /// In en, this message translates to:
  /// **'Disconnected'**
  String get disconnected;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @savedCameras.
  ///
  /// In en, this message translates to:
  /// **'Saved cameras'**
  String get savedCameras;

  /// Help & information
  String get helpTitle;

  /// Connect a camera
  String get helpConnectTitle;

  /// Enable Wi-Fi on your camera and display its connection QR code. On Android, select Scan QR and allow the requested permissions. Scan the camera screen and follow the connection prompts. On desktop or Web, connect to the camera Wi-Fi in system settings and retry the connection.
  String get helpConnectBody;

  /// Choose Try Demo to explore the gallery without a camera. Swipe previews, switch grid/list views and filter by format or date. Downloads and deletion are simulated.
  String get helpDemoBody;

  /// Select files to download. On Android, follow the download progress in the notification. Before deleting originals, verify that your downloaded files are complete. Camera deletion cannot be undone.
  String get helpDownloadBody;

  /// Connection problems
  String get helpTroubleshootTitle;

  /// Keep the camera awake and Wi-Fi enabled. Check that the device is connected to the camera network, even if it has no Internet access. Check Wi-Fi permissions, retry the connection and check the memory card if the file list cannot be read.
  String get helpTroubleshootBody;

  /// Unable to open the requested content.
  String get helpLinkFailed;

  /// The complete bundled privacy policy is provided in English.
  String get helpPolicyEnglish;

  /// Open online policy
  String get helpOnlinePolicy;

  /// No description provided for @noSavedCameras.
  ///
  /// In en, this message translates to:
  /// **'No cameras saved yet.'**
  String get noSavedCameras;

  /// No description provided for @selectAll.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get selectAll;

  /// No description provided for @deselectAll.
  ///
  /// In en, this message translates to:
  /// **'Deselect all'**
  String get deselectAll;

  /// No description provided for @selectByDates.
  ///
  /// In en, this message translates to:
  /// **'Select by dates'**
  String get selectByDates;

  /// No description provided for @showRaw.
  ///
  /// In en, this message translates to:
  /// **'Show RAW files'**
  String get showRaw;

  /// No description provided for @hideRaw.
  ///
  /// In en, this message translates to:
  /// **'Hide RAW files'**
  String get hideRaw;

  /// No description provided for @info.
  ///
  /// In en, this message translates to:
  /// **'Info'**
  String get info;

  /// No description provided for @retryConnection.
  ///
  /// In en, this message translates to:
  /// **'Retry Connection'**
  String get retryConnection;

  /// No description provided for @scanQr.
  ///
  /// In en, this message translates to:
  /// **'Scan QR Code'**
  String get scanQr;

  /// No description provided for @connectWifi.
  ///
  /// In en, this message translates to:
  /// **'Connect WiFi'**
  String get connectWifi;

  /// No description provided for @filterByDate.
  ///
  /// In en, this message translates to:
  /// **'Filter by Date'**
  String get filterByDate;

  /// No description provided for @allDates.
  ///
  /// In en, this message translates to:
  /// **'All dates'**
  String get allDates;

  /// No description provided for @dateRange.
  ///
  /// In en, this message translates to:
  /// **'Date Range'**
  String get dateRange;

  /// No description provided for @from.
  ///
  /// In en, this message translates to:
  /// **'From...'**
  String get from;

  /// No description provided for @to.
  ///
  /// In en, this message translates to:
  /// **'To...'**
  String get to;

  /// No description provided for @applyRange.
  ///
  /// In en, this message translates to:
  /// **'Apply Range'**
  String get applyRange;

  /// No description provided for @noDatesAvailable.
  ///
  /// In en, this message translates to:
  /// **'No dates available'**
  String get noDatesAvailable;

  /// No description provided for @downloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading...'**
  String get downloading;

  /// No description provided for @deletingFiles.
  ///
  /// In en, this message translates to:
  /// **'Deleting files...'**
  String get deletingFiles;

  /// No description provided for @files.
  ///
  /// In en, this message translates to:
  /// **'files'**
  String get files;

  /// No description provided for @trademarkDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Olympus and OM System are trademarks of their respective owners. This is an unofficial app, not affiliated with or endorsed by OM Digital Solutions.'**
  String get trademarkDisclaimer;

  /// No description provided for @rawOnly.
  ///
  /// In en, this message translates to:
  /// **'RAW only'**
  String get rawOnly;

  /// No description provided for @jpgOnly.
  ///
  /// In en, this message translates to:
  /// **'JPG only'**
  String get jpgOnly;

  /// No description provided for @updateAvailable.
  ///
  /// In en, this message translates to:
  /// **'Update available'**
  String get updateAvailable;

  /// No description provided for @updateVersionAvailable.
  ///
  /// In en, this message translates to:
  /// **'Camera WiFi Manager {value} is available.'**
  String updateVersionAvailable(String value);

  /// No description provided for @whatsNew.
  ///
  /// In en, this message translates to:
  /// **'What\'s new'**
  String get whatsNew;

  /// No description provided for @downloadUpdateBackground.
  ///
  /// In en, this message translates to:
  /// **'Download this update in the background?'**
  String get downloadUpdateBackground;

  /// No description provided for @later.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get later;

  /// No description provided for @update.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get update;

  /// No description provided for @allowUpdateInstall.
  ///
  /// In en, this message translates to:
  /// **'Allow Camera WiFi Manager to install updates, then return to the app.'**
  String get allowUpdateInstall;

  /// No description provided for @notificationsDisabled.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off. Download progress and the Install button will remain visible in Camera WiFi Manager.'**
  String get notificationsDisabled;

  /// No description provided for @updateStarted.
  ///
  /// In en, this message translates to:
  /// **'Update download started. Camera auto-connect is paused until it finishes.'**
  String get updateStarted;

  /// No description provided for @installerUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The installer could not be opened. Use the Install button to try again.'**
  String get installerUnavailable;

  /// No description provided for @backgroundDownloadFinished.
  ///
  /// In en, this message translates to:
  /// **'Background download finished.'**
  String get backgroundDownloadFinished;

  /// No description provided for @noDownloadedFiles.
  ///
  /// In en, this message translates to:
  /// **'No downloaded files in the current view.'**
  String get noDownloadedFiles;

  /// No description provided for @filesQueued.
  ///
  /// In en, this message translates to:
  /// **'Files added to download queue.'**
  String get filesQueued;

  /// No description provided for @updateDownloaded.
  ///
  /// In en, this message translates to:
  /// **'Update downloaded'**
  String get updateDownloaded;

  /// No description provided for @updateReady.
  ///
  /// In en, this message translates to:
  /// **'Camera WiFi Manager {value} is ready to install.'**
  String updateReady(String value);

  /// No description provided for @updateDownloadFailed.
  ///
  /// In en, this message translates to:
  /// **'Update download failed'**
  String get updateDownloadFailed;

  /// No description provided for @apkDownloadFailed.
  ///
  /// In en, this message translates to:
  /// **'The APK could not be downloaded. Check the internet connection and retry.'**
  String get apkDownloadFailed;

  /// No description provided for @updatePaused.
  ///
  /// In en, this message translates to:
  /// **'Update paused'**
  String get updatePaused;

  /// No description provided for @waitingInternet.
  ///
  /// In en, this message translates to:
  /// **'Waiting for internet. Do not connect to the camera Wi-Fi until the APK finishes downloading.'**
  String get waitingInternet;

  /// No description provided for @androidDownloadPaused.
  ///
  /// In en, this message translates to:
  /// **'Android paused the download and will retry automatically.'**
  String get androidDownloadPaused;

  /// No description provided for @downloadingUpdate.
  ///
  /// In en, this message translates to:
  /// **'Downloading update'**
  String get downloadingUpdate;

  /// No description provided for @keepInternet.
  ///
  /// In en, this message translates to:
  /// **'Keep an internet connection. Camera auto-connect is temporarily disabled.'**
  String get keepInternet;

  /// No description provided for @preparingDownload.
  ///
  /// In en, this message translates to:
  /// **'Preparing download…'**
  String get preparingDownload;

  /// No description provided for @installVersion.
  ///
  /// In en, this message translates to:
  /// **'Install {value}'**
  String installVersion(String value);

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @cancelUpdateConnect.
  ///
  /// In en, this message translates to:
  /// **'Cancel update and connect to camera'**
  String get cancelUpdateConnect;

  /// No description provided for @selectDownloaded.
  ///
  /// In en, this message translates to:
  /// **'Select downloaded'**
  String get selectDownloaded;

  /// No description provided for @listView.
  ///
  /// In en, this message translates to:
  /// **'List view'**
  String get listView;

  /// No description provided for @gridView.
  ///
  /// In en, this message translates to:
  /// **'Grid view'**
  String get gridView;

  /// No description provided for @refreshGallery.
  ///
  /// In en, this message translates to:
  /// **'Refresh gallery'**
  String get refreshGallery;

  /// No description provided for @aboutApp.
  ///
  /// In en, this message translates to:
  /// **'About Camera WiFi Manager'**
  String get aboutApp;

  /// No description provided for @tryDemo.
  ///
  /// In en, this message translates to:
  /// **'Try demo mode'**
  String get tryDemo;

  /// No description provided for @selectedCount.
  ///
  /// In en, this message translates to:
  /// **'{value} selected'**
  String selectedCount(String value);

  /// No description provided for @cancelSelection.
  ///
  /// In en, this message translates to:
  /// **'Cancel selection'**
  String get cancelSelection;

  /// No description provided for @downloadSelected.
  ///
  /// In en, this message translates to:
  /// **'Download selected'**
  String get downloadSelected;

  /// No description provided for @deleteSelected.
  ///
  /// In en, this message translates to:
  /// **'Delete selected'**
  String get deleteSelected;

  /// No description provided for @connectCamera.
  ///
  /// In en, this message translates to:
  /// **'Connect to camera'**
  String get connectCamera;

  /// No description provided for @moreActions.
  ///
  /// In en, this message translates to:
  /// **'More actions'**
  String get moreActions;

  /// No description provided for @connecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting to camera…'**
  String get connecting;

  /// No description provided for @downloadTooltip.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get downloadTooltip;

  /// No description provided for @deleteTooltip.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteTooltip;

  /// No description provided for @queuedForDownload.
  ///
  /// In en, this message translates to:
  /// **'Queued for download'**
  String get queuedForDownload;

  /// No description provided for @queuedFile.
  ///
  /// In en, this message translates to:
  /// **'Queued: {value}'**
  String queuedFile(String value);

  /// No description provided for @downloadRetry.
  ///
  /// In en, this message translates to:
  /// **'Download failed. Tap to retry.'**
  String get downloadRetry;

  /// No description provided for @failedPreview.
  ///
  /// In en, this message translates to:
  /// **'Failed to load preview'**
  String get failedPreview;

  /// No description provided for @loadingPreview.
  ///
  /// In en, this message translates to:
  /// **'Loading preview…'**
  String get loadingPreview;

  /// No description provided for @finishDownloads.
  ///
  /// In en, this message translates to:
  /// **'Finish downloads before deleting camera files.'**
  String get finishDownloads;

  /// No description provided for @deleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Deletion failed'**
  String get deleteFailed;

  /// No description provided for @deleteConfirmFile.
  ///
  /// In en, this message translates to:
  /// **'Delete {value}? This cannot be undone!'**
  String deleteConfirmFile(String value);

  /// No description provided for @downloadConfirmCount.
  ///
  /// In en, this message translates to:
  /// **'Download {value} file(s) ({size})?'**
  String downloadConfirmCount(String value, String size);

  /// No description provided for @deleteConfirmCount.
  ///
  /// In en, this message translates to:
  /// **'Delete {value} file(s) ({size})? This cannot be undone!'**
  String deleteConfirmCount(String value, String size);

  /// No description provided for @deleteResults.
  ///
  /// In en, this message translates to:
  /// **'Deleted: {value}; failed: {failed}'**
  String deleteResults(String value, String failed);

  /// No description provided for @connectionFailed.
  ///
  /// In en, this message translates to:
  /// **'Connection failed. Check camera Wi-Fi and permissions.'**
  String get connectionFailed;

  /// No description provided for @unknownQr.
  ///
  /// In en, this message translates to:
  /// **'Unknown QR format'**
  String get unknownQr;

  /// No description provided for @connectInstructions.
  ///
  /// In en, this message translates to:
  /// **'Connect to {value} in system Wi-Fi settings, then return and press Done.'**
  String connectInstructions(String value);

  /// No description provided for @connect.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get connect;

  /// No description provided for @showInstructions.
  ///
  /// In en, this message translates to:
  /// **'Show connection instructions'**
  String get showInstructions;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @cameraPermissionExplanation.
  ///
  /// In en, this message translates to:
  /// **'Camera access is used only to scan the camera’s QR code. You can also use saved cameras or enter Wi-Fi details.'**
  String get cameraPermissionExplanation;

  /// No description provided for @allowCamera.
  ///
  /// In en, this message translates to:
  /// **'Allow camera access'**
  String get allowCamera;

  /// No description provided for @permissionTitle.
  ///
  /// In en, this message translates to:
  /// **'Camera Wi-Fi access'**
  String get permissionTitle;

  /// No description provided for @nearbyExplanation.
  ///
  /// In en, this message translates to:
  /// **'Nearby devices access connects directly to the camera. Android 12 and older use location permission for Wi-Fi. The app does not determine your physical location.'**
  String get nearbyExplanation;

  /// No description provided for @continueAction.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueAction;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @appDescription.
  ///
  /// In en, this message translates to:
  /// **'Wi-Fi file manager for Olympus/OM System cameras.'**
  String get appDescription;

  /// No description provided for @changelogVersion.
  ///
  /// In en, this message translates to:
  /// **'Changelog v{value}'**
  String changelogVersion(String value);

  /// No description provided for @systemLanguage.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get systemLanguage;

  /// No description provided for @demoMode.
  ///
  /// In en, this message translates to:
  /// **'Demo mode'**
  String get demoMode;

  /// No description provided for @demoExplanation.
  ///
  /// In en, this message translates to:
  /// **'Simulation only. No camera, network or real file changes.'**
  String get demoExplanation;

  /// No description provided for @demoDownloadComplete.
  ///
  /// In en, this message translates to:
  /// **'Simulated download complete'**
  String get demoDownloadComplete;

  /// No description provided for @demoDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete demo files?'**
  String get demoDeleteConfirm;

  /// No description provided for @queueProgress.
  ///
  /// In en, this message translates to:
  /// **'Downloads: {done} of {total} · {remaining} remaining'**
  String queueProgress(String done, String total, String remaining);

  /// No description provided for @queueFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed: {value}'**
  String queueFailed(String value);

  /// No description provided for @queueCurrent.
  ///
  /// In en, this message translates to:
  /// **'Now: {value}'**
  String queueCurrent(String value);

  /// No description provided for @resumeDownloads.
  ///
  /// In en, this message translates to:
  /// **'Resume downloads'**
  String get resumeDownloads;

  /// No description provided for @cancelDownloads.
  ///
  /// In en, this message translates to:
  /// **'Cancel downloads'**
  String get cancelDownloads;

  /// No description provided for @resumeFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not resume downloads'**
  String get resumeFailed;

  /// No description provided for @originalCameraRequired.
  ///
  /// In en, this message translates to:
  /// **'Connect to the original camera to resume this queue. Unidentified older queues must be cancelled and added again.'**
  String get originalCameraRequired;

  /// No description provided for @nativeDownloadingTitle.
  ///
  /// In en, this message translates to:
  /// **'Camera WiFi Manager — downloading'**
  String get nativeDownloadingTitle;

  /// No description provided for @nativeCompleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Camera WiFi Manager — download complete'**
  String get nativeCompleteTitle;

  /// No description provided for @nativeFilesDownloaded.
  ///
  /// In en, this message translates to:
  /// **'Files downloaded: {value}'**
  String nativeFilesDownloaded(String value);

  /// No description provided for @nativeDownloadFailures.
  ///
  /// In en, this message translates to:
  /// **'Downloaded: {value}; failed: {failed}'**
  String nativeDownloadFailures(String value, String failed);

  /// No description provided for @nativeStarting.
  ///
  /// In en, this message translates to:
  /// **'Starting download…'**
  String get nativeStarting;

  /// No description provided for @nativeProgressChannel.
  ///
  /// In en, this message translates to:
  /// **'Camera downloads'**
  String get nativeProgressChannel;

  /// No description provided for @nativeProgressDescription.
  ///
  /// In en, this message translates to:
  /// **'Photo and video download progress'**
  String get nativeProgressDescription;

  /// No description provided for @nativeCompleteChannel.
  ///
  /// In en, this message translates to:
  /// **'Download completed'**
  String get nativeCompleteChannel;

  /// No description provided for @nativeCompleteDescription.
  ///
  /// In en, this message translates to:
  /// **'Alerts when camera downloads finish'**
  String get nativeCompleteDescription;

  /// No description provided for @aboutChangelog.
  ///
  /// In en, this message translates to:
  /// **'• Camera WiFi Manager is now on Google Play. The website and README include a download link and QR code.'**
  String get aboutChangelog;

  /// No description provided for @debugInformation.
  ///
  /// In en, this message translates to:
  /// **'Debug information'**
  String get debugInformation;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @debugCopied.
  ///
  /// In en, this message translates to:
  /// **'Debug report copied to clipboard.'**
  String get debugCopied;

  /// No description provided for @copyDebugReport.
  ///
  /// In en, this message translates to:
  /// **'Copy full debug report'**
  String get copyDebugReport;

  /// No description provided for @diagnosticsFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not collect diagnostics.'**
  String get diagnosticsFailed;

  /// No description provided for @diagnosticsTip.
  ///
  /// In en, this message translates to:
  /// **'Hold four fingers on the app for about 0.35 seconds to open this screen.'**
  String get diagnosticsTip;

  /// No description provided for @staleProcess.
  ///
  /// In en, this message translates to:
  /// **'The running process started before the installed APK was updated. Restart the app.'**
  String get staleProcess;

  /// No description provided for @versionMismatch.
  ///
  /// In en, this message translates to:
  /// **'Android package version and Dart source version do not match.'**
  String get versionMismatch;

  /// No description provided for @versionConsistent.
  ///
  /// In en, this message translates to:
  /// **'Runtime version is consistent: {value} (build {build}).'**
  String versionConsistent(String value, String build);

  /// No description provided for @aboutDiagnosticsHint.
  ///
  /// In en, this message translates to:
  /// **'About. Hold for diagnostics.'**
  String get aboutDiagnosticsHint;

  /// No description provided for @browserWifiExplanation.
  ///
  /// In en, this message translates to:
  /// **'Browsers cannot switch Wi-Fi automatically. Connect to the camera in system settings, then return here.'**
  String get browserWifiExplanation;

  /// No description provided for @nativeUpdateReady.
  ///
  /// In en, this message translates to:
  /// **'Camera WiFi Manager update ready'**
  String get nativeUpdateReady;

  /// No description provided for @nativeUpdateInstall.
  ///
  /// In en, this message translates to:
  /// **'Tap to install the downloaded update'**
  String get nativeUpdateInstall;

  /// No description provided for @nativeUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'Camera WiFi Manager update failed'**
  String get nativeUpdateFailed;

  /// No description provided for @nativeUpdateRetry.
  ///
  /// In en, this message translates to:
  /// **'Open the app and retry when internet is available'**
  String get nativeUpdateRetry;

  /// No description provided for @nativeUpdateChannel.
  ///
  /// In en, this message translates to:
  /// **'Application updates'**
  String get nativeUpdateChannel;

  /// No description provided for @nativeUpdateDescription.
  ///
  /// In en, this message translates to:
  /// **'Alerts when an application update is ready'**
  String get nativeUpdateDescription;

  /// No description provided for @nativeUpdating.
  ///
  /// In en, this message translates to:
  /// **'Downloading application update'**
  String get nativeUpdating;

  /// No description provided for @diagnosticApplication.
  ///
  /// In en, this message translates to:
  /// **'Application'**
  String get diagnosticApplication;

  /// No description provided for @diagnosticRuntimePackageVersion.
  ///
  /// In en, this message translates to:
  /// **'Runtime package version'**
  String get diagnosticRuntimePackageVersion;

  /// No description provided for @diagnosticDartSourceConstants.
  ///
  /// In en, this message translates to:
  /// **'Dart source constants'**
  String get diagnosticDartSourceConstants;

  /// No description provided for @diagnosticPackageName.
  ///
  /// In en, this message translates to:
  /// **'Package name'**
  String get diagnosticPackageName;

  /// No description provided for @diagnosticFlavor.
  ///
  /// In en, this message translates to:
  /// **'Flavor'**
  String get diagnosticFlavor;

  /// No description provided for @diagnosticBuildType.
  ///
  /// In en, this message translates to:
  /// **'Build type'**
  String get diagnosticBuildType;

  /// No description provided for @diagnosticExternalUpdaterEnabled.
  ///
  /// In en, this message translates to:
  /// **'External updater enabled'**
  String get diagnosticExternalUpdaterEnabled;

  /// No description provided for @diagnosticProcessStaleAfterInstall.
  ///
  /// In en, this message translates to:
  /// **'Process stale after install'**
  String get diagnosticProcessStaleAfterInstall;

  /// No description provided for @diagnosticProcessStarted.
  ///
  /// In en, this message translates to:
  /// **'Process started'**
  String get diagnosticProcessStarted;

  /// No description provided for @diagnosticPackageLastUpdated.
  ///
  /// In en, this message translates to:
  /// **'Package last updated'**
  String get diagnosticPackageLastUpdated;

  /// No description provided for @diagnosticPackageFirstInstalled.
  ///
  /// In en, this message translates to:
  /// **'Package first installed'**
  String get diagnosticPackageFirstInstalled;

  /// No description provided for @diagnosticInstaller.
  ///
  /// In en, this message translates to:
  /// **'Installer'**
  String get diagnosticInstaller;

  /// No description provided for @diagnosticBuild.
  ///
  /// In en, this message translates to:
  /// **'Build'**
  String get diagnosticBuild;

  /// No description provided for @diagnosticBuildTimeUTC.
  ///
  /// In en, this message translates to:
  /// **'Build time UTC'**
  String get diagnosticBuildTimeUTC;

  /// No description provided for @diagnosticGitCommit.
  ///
  /// In en, this message translates to:
  /// **'Git commit'**
  String get diagnosticGitCommit;

  /// No description provided for @diagnosticDeviceAndroid.
  ///
  /// In en, this message translates to:
  /// **'Device / Android'**
  String get diagnosticDeviceAndroid;

  /// No description provided for @diagnosticManufacturer.
  ///
  /// In en, this message translates to:
  /// **'Manufacturer'**
  String get diagnosticManufacturer;

  /// No description provided for @diagnosticBrand.
  ///
  /// In en, this message translates to:
  /// **'Brand'**
  String get diagnosticBrand;

  /// No description provided for @diagnosticModel.
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get diagnosticModel;

  /// No description provided for @diagnosticDevice.
  ///
  /// In en, this message translates to:
  /// **'Device'**
  String get diagnosticDevice;

  /// No description provided for @diagnosticProduct.
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get diagnosticProduct;

  /// No description provided for @diagnosticHardware.
  ///
  /// In en, this message translates to:
  /// **'Hardware'**
  String get diagnosticHardware;

  /// No description provided for @diagnosticAPILevel.
  ///
  /// In en, this message translates to:
  /// **'API level'**
  String get diagnosticAPILevel;

  /// No description provided for @diagnosticSecurityPatch.
  ///
  /// In en, this message translates to:
  /// **'Security patch'**
  String get diagnosticSecurityPatch;

  /// No description provided for @diagnosticBuildID.
  ///
  /// In en, this message translates to:
  /// **'Build ID'**
  String get diagnosticBuildID;

  /// No description provided for @diagnostic64BitProcess.
  ///
  /// In en, this message translates to:
  /// **'64-bit process'**
  String get diagnostic64BitProcess;

  /// No description provided for @diagnosticLocale.
  ///
  /// In en, this message translates to:
  /// **'Locale'**
  String get diagnosticLocale;

  /// No description provided for @diagnosticTimeZone.
  ///
  /// In en, this message translates to:
  /// **'Time zone'**
  String get diagnosticTimeZone;

  /// No description provided for @diagnosticDisplayResources.
  ///
  /// In en, this message translates to:
  /// **'Display / resources'**
  String get diagnosticDisplayResources;

  /// No description provided for @diagnosticPhysicalDisplay.
  ///
  /// In en, this message translates to:
  /// **'Physical display'**
  String get diagnosticPhysicalDisplay;

  /// No description provided for @diagnosticDensity.
  ///
  /// In en, this message translates to:
  /// **'Density'**
  String get diagnosticDensity;

  /// No description provided for @diagnosticMemoryAvailable.
  ///
  /// In en, this message translates to:
  /// **'Memory available'**
  String get diagnosticMemoryAvailable;

  /// No description provided for @diagnosticMemoryTotal.
  ///
  /// In en, this message translates to:
  /// **'Memory total'**
  String get diagnosticMemoryTotal;

  /// No description provided for @diagnosticLowMemoryFlag.
  ///
  /// In en, this message translates to:
  /// **'Low-memory flag'**
  String get diagnosticLowMemoryFlag;

  /// No description provided for @diagnosticStorageAvailable.
  ///
  /// In en, this message translates to:
  /// **'Storage available'**
  String get diagnosticStorageAvailable;

  /// No description provided for @diagnosticStorageTotal.
  ///
  /// In en, this message translates to:
  /// **'Storage total'**
  String get diagnosticStorageTotal;

  /// No description provided for @diagnosticBattery.
  ///
  /// In en, this message translates to:
  /// **'Battery'**
  String get diagnosticBattery;

  /// No description provided for @diagnosticIgnoringBatteryOptimizations.
  ///
  /// In en, this message translates to:
  /// **'Ignoring battery optimizations'**
  String get diagnosticIgnoringBatteryOptimizations;

  /// No description provided for @diagnosticNetworkCamera.
  ///
  /// In en, this message translates to:
  /// **'Network / camera'**
  String get diagnosticNetworkCamera;

  /// No description provided for @diagnosticWiFiSSID.
  ///
  /// In en, this message translates to:
  /// **'Wi-Fi SSID'**
  String get diagnosticWiFiSSID;

  /// No description provided for @diagnosticDeviceWiFiIP.
  ///
  /// In en, this message translates to:
  /// **'Device Wi-Fi IP'**
  String get diagnosticDeviceWiFiIP;

  /// No description provided for @diagnosticActiveTransports.
  ///
  /// In en, this message translates to:
  /// **'Active transports'**
  String get diagnosticActiveTransports;

  /// No description provided for @diagnosticNetworkValidated.
  ///
  /// In en, this message translates to:
  /// **'Network validated'**
  String get diagnosticNetworkValidated;

  /// No description provided for @diagnosticNetworkMetered.
  ///
  /// In en, this message translates to:
  /// **'Network metered'**
  String get diagnosticNetworkMetered;

  /// No description provided for @diagnosticCameraEndpoint.
  ///
  /// In en, this message translates to:
  /// **'Camera endpoint'**
  String get diagnosticCameraEndpoint;

  /// No description provided for @diagnosticCameraIP.
  ///
  /// In en, this message translates to:
  /// **'Camera IP'**
  String get diagnosticCameraIP;

  /// No description provided for @diagnosticSavedCameras.
  ///
  /// In en, this message translates to:
  /// **'Saved cameras'**
  String get diagnosticSavedCameras;

  /// No description provided for @diagnosticApplicationState.
  ///
  /// In en, this message translates to:
  /// **'Application state'**
  String get diagnosticApplicationState;

  /// No description provided for @diagnosticBackgroundDownloadRunning.
  ///
  /// In en, this message translates to:
  /// **'Background download running'**
  String get diagnosticBackgroundDownloadRunning;

  /// No description provided for @diagnosticDownloadedHistoryEntries.
  ///
  /// In en, this message translates to:
  /// **'Downloaded-history entries'**
  String get diagnosticDownloadedHistoryEntries;

  /// No description provided for @diagnosticExternalUpdateSupportedNow.
  ///
  /// In en, this message translates to:
  /// **'External update supported now'**
  String get diagnosticExternalUpdateSupportedNow;

  /// No description provided for @diagnosticPermissions.
  ///
  /// In en, this message translates to:
  /// **'Permissions'**
  String get diagnosticPermissions;

  /// No description provided for @diagnosticProcess.
  ///
  /// In en, this message translates to:
  /// **'Process'**
  String get diagnosticProcess;

  /// No description provided for @diagnosticDeviceUptime.
  ///
  /// In en, this message translates to:
  /// **'Device uptime'**
  String get diagnosticDeviceUptime;

  /// No description provided for @diagnosticDebuggablePackage.
  ///
  /// In en, this message translates to:
  /// **'Debuggable package'**
  String get diagnosticDebuggablePackage;

  /// No description provided for @diagnosticNativeLibraryDir.
  ///
  /// In en, this message translates to:
  /// **'Native library dir'**
  String get diagnosticNativeLibraryDir;

  /// No description provided for @diagnosticDeclaredPermissions.
  ///
  /// In en, this message translates to:
  /// **'Declared permissions'**
  String get diagnosticDeclaredPermissions;

  /// No description provided for @diagnosticUnknown.
  ///
  /// In en, this message translates to:
  /// **'unknown'**
  String get diagnosticUnknown;

  /// No description provided for @diagnosticUnavailable.
  ///
  /// In en, this message translates to:
  /// **'unavailable'**
  String get diagnosticUnavailable;

  /// No description provided for @diagnosticYes.
  ///
  /// In en, this message translates to:
  /// **'yes'**
  String get diagnosticYes;

  /// No description provided for @diagnosticNo.
  ///
  /// In en, this message translates to:
  /// **'no'**
  String get diagnosticNo;

  /// No description provided for @diagnosticGRANTED.
  ///
  /// In en, this message translates to:
  /// **'GRANTED'**
  String get diagnosticGRANTED;

  /// No description provided for @diagnosticDenied.
  ///
  /// In en, this message translates to:
  /// **'denied'**
  String get diagnosticDenied;

  /// No description provided for @diagnosticNone.
  ///
  /// In en, this message translates to:
  /// **'none'**
  String get diagnosticNone;

  String get cameraTools;

  String get favoriteShots;

  String get pairedShots;

  String get fileDetails;

  String get lockedShots;

  String get missingCopy;

  String get resultUnknown;

  String get cardChanged;

  String get queueBusy;

  String get rawFavorites;

  String get selectedOnly;

  String get shareMarked;

  String get bleSearch;

  String get bleWake;

  String get bleConnect;

  String get bleStartWifi;

  String get bleFallback;

  String get bleDenied;

  String get bleStandby;

}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'cs',
    'de',
    'en',
    'fr',
    'ja',
    'pl',
    'ru',
    'sk',
    'uk',
    'zh',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'cs':
      return AppLocalizationsCs();
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
    case 'ja':
      return AppLocalizationsJa();
    case 'pl':
      return AppLocalizationsPl();
    case 'ru':
      return AppLocalizationsRu();
    case 'sk':
      return AppLocalizationsSk();
    case 'uk':
      return AppLocalizationsUk();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
