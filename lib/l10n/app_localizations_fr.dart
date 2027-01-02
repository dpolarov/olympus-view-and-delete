// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Camera WiFi Manager';

  @override
  String get checkingCamera => 'Vérification de l’appareil…';

  @override
  String connectingTo(Object name) {
    return 'Connexion à $name…';
  }

  @override
  String get wifiConnected => 'Wi-Fi connecté, recherche de l’appareil…';

  @override
  String get wifiFailed => 'Échec de connexion Wi-Fi';

  @override
  String get cannotConnect =>
      'Impossible de se connecter à l’appareil.\nConnectez-vous d’abord à son Wi-Fi.';

  @override
  String get retrying => 'Nouvelle tentative…';

  @override
  String get loadingCameraInfo => 'Chargement des informations…';

  @override
  String get loadingFileList => 'Chargement des fichiers…';

  @override
  String get downloadFiles => 'Télécharger les fichiers';

  @override
  String get deleteFiles => 'Supprimer les fichiers';

  @override
  String get downloadFirst => 'Sélectionnez d’abord les fichiers à télécharger';

  @override
  String get deleteFirst => 'Sélectionnez d’abord les fichiers à supprimer';

  @override
  String get download => 'TÉLÉCHARGER';

  @override
  String get delete => 'SUPPRIMER';

  @override
  String get cancel => 'Annuler';

  @override
  String get selectFiles => 'Sélectionner les fichiers';

  @override
  String get selectAllDelete => 'Tout sélectionner et supprimer';

  @override
  String get noFilesFound => 'Aucun fichier trouvé';

  @override
  String get clearFilters => 'Effacer les filtres';

  @override
  String get connected => 'Connecté';

  @override
  String get disconnected => 'Déconnecté';

  @override
  String get loading => 'Chargement…';

  @override
  String get about => 'À propos';

  @override
  String get savedCameras => 'Appareils enregistrés';

  @override
  String get noSavedCameras => 'Aucun appareil photo enregistré.';

  @override
  String get selectAll => 'Tout sélectionner';

  @override
  String get deselectAll => 'Tout désélectionner';

  @override
  String get selectByDates => 'Tout sélectionner par date';

  @override
  String get showRaw => 'Afficher les fichiers RAW';

  @override
  String get hideRaw => 'Masquer les fichiers RAW';

  @override
  String get info => 'Infos';

  @override
  String get retryConnection => 'Réessayer la connexion';

  @override
  String get scanQr => 'Scanner le code QR';

  @override
  String get connectWifi => 'Connecter le Wi-Fi';

  @override
  String get filterByDate => 'Filtrer par date';

  @override
  String get allDates => 'Toutes les dates';

  @override
  String get dateRange => 'Période';

  @override
  String get from => 'Du…';

  @override
  String get to => 'Au…';

  @override
  String get applyRange => 'Appliquer la période';

  @override
  String get noDatesAvailable => 'Aucune date disponible';

  @override
  String get downloading => 'Téléchargement…';

  @override
  String get deletingFiles => 'Suppression des fichiers…';

  @override
  String get files => 'fichiers';

  @override
  String get trademarkDisclaimer =>
      'Olympus et OM System sont des marques de leurs propriétaires respectifs. Cette application non officielle n’est pas affiliée à OM Digital Solutions.';

  @override
  String get rawOnly => 'RAW uniquement';

  @override
  String get jpgOnly => 'JPG uniquement';

  @override
  String get updateAvailable => 'Mise à jour disponible';

  @override
  String updateVersionAvailable(String value) {
    return 'Camera WiFi Manager $value est disponible.';
  }

  @override
  String get whatsNew => 'Nouveautés';

  @override
  String get downloadUpdateBackground =>
      'Télécharger cette mise à jour en arrière-plan ?';

  @override
  String get later => 'Plus tard';

  @override
  String get update => 'Mettre à jour';

  @override
  String get allowUpdateInstall =>
      'Autorisez Camera WiFi Manager à installer les mises à jour, puis revenez dans l’application.';

  @override
  String get notificationsDisabled =>
      'Les notifications sont désactivées. La progression et le bouton Installer restent visibles dans l’application.';

  @override
  String get updateStarted =>
      'Téléchargement de la mise à jour démarré. La connexion automatique à l’appareil photo est suspendue jusqu’à la fin.';

  @override
  String get installerUnavailable =>
      'Impossible d’ouvrir le programme d’installation. Réessayez avec le bouton Installer.';

  @override
  String get backgroundDownloadFinished =>
      'Téléchargement en arrière-plan terminé.';

  @override
  String get noDownloadedFiles => 'Aucun fichier téléchargé dans cette vue.';

  @override
  String get filesQueued => 'Fichiers ajoutés à la file de téléchargement.';

  @override
  String get updateDownloaded => 'Mise à jour téléchargée';

  @override
  String updateReady(String value) {
    return 'Camera WiFi Manager $value est prêt à être installé.';
  }

  @override
  String get updateDownloadFailed =>
      'Échec du téléchargement de la mise à jour';

  @override
  String get apkDownloadFailed =>
      'Impossible de télécharger l’APK. Vérifiez la connexion Internet et réessayez.';

  @override
  String get updatePaused => 'Mise à jour en pause';

  @override
  String get waitingInternet =>
      'En attente d’Internet. Ne vous connectez pas au Wi-Fi de l’appareil photo avant la fin du téléchargement de l’APK.';

  @override
  String get androidDownloadPaused =>
      'Android a suspendu le téléchargement et réessaiera automatiquement.';

  @override
  String get downloadingUpdate => 'Téléchargement de la mise à jour';

  @override
  String get keepInternet =>
      'Gardez une connexion Internet. La connexion automatique à l’appareil photo est temporairement désactivée.';

  @override
  String get preparingDownload => 'Préparation du téléchargement…';

  @override
  String installVersion(String value) {
    return 'Installer $value';
  }

  @override
  String get retry => 'Réessayer';

  @override
  String get cancelUpdateConnect =>
      'Annuler la mise à jour et connecter l’appareil photo';

  @override
  String get selectDownloaded => 'Sélectionner les fichiers téléchargés';

  @override
  String get listView => 'Vue liste';

  @override
  String get gridView => 'Vue grille';

  @override
  String get refreshGallery => 'Actualiser la galerie';

  @override
  String get aboutApp => 'À propos de Camera WiFi Manager';

  @override
  String get tryDemo => 'Essayer le mode démo';

  @override
  String selectedCount(String value) {
    return '$value sélectionné(s)';
  }

  @override
  String get cancelSelection => 'Annuler la sélection';

  @override
  String get downloadSelected => 'Télécharger la sélection';

  @override
  String get deleteSelected => 'Supprimer la sélection';

  @override
  String get connectCamera => 'Connecter l’appareil photo';

  @override
  String get moreActions => 'Autres actions';

  @override
  String get connecting => 'Connexion à l’appareil photo…';

  @override
  String get downloadTooltip => 'Télécharger';

  @override
  String get deleteTooltip => 'Supprimer';

  @override
  String get queuedForDownload => 'En attente de téléchargement';

  @override
  String queuedFile(String value) {
    return 'En attente : $value';
  }

  @override
  String get downloadRetry =>
      'Échec du téléchargement. Appuyez pour réessayer.';

  @override
  String get failedPreview => 'Impossible de charger l’aperçu';

  @override
  String get loadingPreview => 'Chargement de l’aperçu…';

  @override
  String get finishDownloads =>
      'Terminez les téléchargements avant de supprimer des fichiers de l’appareil photo.';

  @override
  String get deleteFailed => 'Échec de la suppression';

  @override
  String deleteConfirmFile(String value) {
    return 'Supprimer $value ? Cette action est irréversible !';
  }

  @override
  String downloadConfirmCount(String value, String size) {
    return 'Télécharger $value fichier(s) ($size) ?';
  }

  @override
  String deleteConfirmCount(String value, String size) {
    return 'Supprimer $value fichier(s) ($size) ? Cette action est irréversible !';
  }

  @override
  String deleteResults(String value, String failed) {
    return 'Supprimés : $value ; échecs : $failed';
  }

  @override
  String get connectionFailed =>
      'Échec de connexion. Vérifiez le Wi-Fi de l’appareil photo et les autorisations.';

  @override
  String get unknownQr => 'Format QR inconnu';

  @override
  String connectInstructions(String value) {
    return 'Connectez-vous à $value dans les paramètres Wi-Fi, revenez et appuyez sur Terminé.';
  }

  @override
  String get connect => 'Connecter';

  @override
  String get showInstructions => 'Afficher les instructions de connexion';

  @override
  String get done => 'Terminé';

  @override
  String get password => 'Mot de passe';

  @override
  String get cameraPermissionExplanation =>
      'L’accès à la caméra sert uniquement à scanner le code QR. Vous pouvez aussi choisir un appareil enregistré ou saisir les données Wi-Fi.';

  @override
  String get allowCamera => 'Autoriser la caméra';

  @override
  String get permissionTitle => 'Accès au Wi-Fi de l’appareil photo';

  @override
  String get nearbyExplanation =>
      'L’accès aux appareils à proximité permet la connexion directe. Android 12 et antérieur requiert l’autorisation de localisation pour le Wi-Fi. L’application ne détermine pas votre position.';

  @override
  String get continueAction => 'Continuer';

  @override
  String get privacyPolicy => 'Politique de confidentialité';

  @override
  String get appDescription =>
      'Gestionnaire de fichiers Wi-Fi pour appareils Olympus/OM System.';

  @override
  String changelogVersion(String value) {
    return 'Modifications v$value';
  }

  @override
  String get systemLanguage => 'Système';

  @override
  String get demoMode => 'Mode démo';

  @override
  String get demoExplanation =>
      'Simulation uniquement. Aucun accès à l’appareil photo, au réseau ou aux fichiers réels.';

  @override
  String get demoDownloadComplete => 'Téléchargement simulé terminé';

  @override
  String get demoDeleteConfirm => 'Supprimer les fichiers démo ?';

  @override
  String queueProgress(String done, String total, String remaining) {
    return 'Téléchargements : $done sur $total · $remaining restant(s)';
  }

  @override
  String queueFailed(String value) {
    return 'Échecs : $value';
  }

  @override
  String queueCurrent(String value) {
    return 'En cours : $value';
  }

  @override
  String get resumeDownloads => 'Reprendre les téléchargements';

  @override
  String get cancelDownloads => 'Annuler les téléchargements';

  @override
  String get resumeFailed => 'Impossible de reprendre les téléchargements';

  @override
  String get originalCameraRequired =>
      'Connectez l’appareil photo d’origine. Les anciennes files sans identifiant doivent être annulées et recréées.';

  @override
  String get nativeDownloadingTitle => 'Camera WiFi Manager — téléchargement';

  @override
  String get nativeCompleteTitle =>
      'Camera WiFi Manager — téléchargement terminé';

  @override
  String nativeFilesDownloaded(String value) {
    return 'Fichiers téléchargés : $value';
  }

  @override
  String nativeDownloadFailures(String value, String failed) {
    return 'Téléchargés : $value ; échecs : $failed';
  }

  @override
  String get nativeStarting => 'Démarrage du téléchargement…';

  @override
  String get nativeProgressChannel => 'Téléchargements de l’appareil photo';

  @override
  String get nativeProgressDescription =>
      'Progression des téléchargements photo et vidéo';

  @override
  String get nativeCompleteChannel => 'Téléchargement terminé';

  @override
  String get nativeCompleteDescription =>
      'Alertes de fin des téléchargements de l’appareil photo';

  @override
  String get aboutChangelog => '• Camera WiFi Manager est disponible sur Google Play. Le site et le README proposent un lien de téléchargement et un code QR.';

  @override
  String get debugInformation => 'Informations de diagnostic';

  @override
  String get refresh => 'Actualiser';

  @override
  String get debugCopied => 'Rapport de diagnostic copié.';

  @override
  String get copyDebugReport => 'Copier le rapport complet';

  @override
  String get diagnosticsFailed => 'Impossible de recueillir le diagnostic.';

  @override
  String get diagnosticsTip =>
      'Maintenez quatre doigts sur l’application environ 0,35 seconde pour ouvrir cet écran.';

  @override
  String get staleProcess =>
      'Le processus a démarré avant la mise à jour de l’APK. Redémarrez l’application.';

  @override
  String get versionMismatch =>
      'La version Android ne correspond pas à celle du code Dart.';

  @override
  String versionConsistent(String value, String build) {
    return 'Version cohérente : $value (compilation $build).';
  }

  @override
  String get aboutDiagnosticsHint => 'À propos. Maintenir pour le diagnostic.';

  @override
  String get browserWifiExplanation =>
      'Le navigateur ne peut pas changer de Wi-Fi automatiquement. Connectez l’appareil photo dans les paramètres système, puis revenez.';

  @override
  String get nativeUpdateReady => 'Camera WiFi Manager : mise à jour prête';

  @override
  String get nativeUpdateInstall => 'Appuyez pour installer la mise à jour';

  @override
  String get nativeUpdateFailed => 'Camera WiFi Manager : échec de mise à jour';

  @override
  String get nativeUpdateRetry =>
      'Ouvrez l’application et réessayez avec une connexion Internet';

  @override
  String get nativeUpdateChannel => 'Mises à jour de l’application';

  @override
  String get nativeUpdateDescription =>
      'Alertes de disponibilité des mises à jour';

  @override
  String get nativeUpdating => 'Téléchargement de la mise à jour';

  @override
  String get diagnosticApplication => 'Application';

  @override
  String get diagnosticRuntimePackageVersion => 'Version installée';

  @override
  String get diagnosticDartSourceConstants => 'Version du code Dart';

  @override
  String get diagnosticPackageName => 'Nom du paquet';

  @override
  String get diagnosticFlavor => 'Variante';

  @override
  String get diagnosticBuildType => 'Type de compilation';

  @override
  String get diagnosticExternalUpdaterEnabled =>
      'Mises à jour externes activées';

  @override
  String get diagnosticProcessStaleAfterInstall =>
      'Processus obsolète après installation';

  @override
  String get diagnosticProcessStarted => 'Démarrage du processus';

  @override
  String get diagnosticPackageLastUpdated => 'Dernière mise à jour';

  @override
  String get diagnosticPackageFirstInstalled => 'Première installation';

  @override
  String get diagnosticInstaller => 'Programme d’installation';

  @override
  String get diagnosticBuild => 'Compilation';

  @override
  String get diagnosticBuildTimeUTC => 'Heure de compilation UTC';

  @override
  String get diagnosticGitCommit => 'Commit Git';

  @override
  String get diagnosticDeviceAndroid => 'Appareil / Android';

  @override
  String get diagnosticManufacturer => 'Fabricant';

  @override
  String get diagnosticBrand => 'Marque';

  @override
  String get diagnosticModel => 'Modèle';

  @override
  String get diagnosticDevice => 'Appareil';

  @override
  String get diagnosticProduct => 'Produit';

  @override
  String get diagnosticHardware => 'Matériel';

  @override
  String get diagnosticAPILevel => 'Niveau API';

  @override
  String get diagnosticSecurityPatch => 'Correctif de sécurité';

  @override
  String get diagnosticBuildID => 'Identifiant de compilation';

  @override
  String get diagnostic64BitProcess => 'Processus 64 bits';

  @override
  String get diagnosticLocale => 'Langue système';

  @override
  String get diagnosticTimeZone => 'Fuseau horaire';

  @override
  String get diagnosticDisplayResources => 'Écran / ressources';

  @override
  String get diagnosticPhysicalDisplay => 'Résolution de l’écran';

  @override
  String get diagnosticDensity => 'Densité de pixels';

  @override
  String get diagnosticMemoryAvailable => 'Mémoire disponible';

  @override
  String get diagnosticMemoryTotal => 'Mémoire totale';

  @override
  String get diagnosticLowMemoryFlag => 'Mémoire insuffisante';

  @override
  String get diagnosticStorageAvailable => 'Stockage disponible';

  @override
  String get diagnosticStorageTotal => 'Stockage total';

  @override
  String get diagnosticBattery => 'Batterie';

  @override
  String get diagnosticIgnoringBatteryOptimizations =>
      'Optimisation batterie ignorée';

  @override
  String get diagnosticNetworkCamera => 'Réseau / appareil photo';

  @override
  String get diagnosticWiFiSSID => 'SSID Wi-Fi';

  @override
  String get diagnosticDeviceWiFiIP => 'IP Wi-Fi de l’appareil';

  @override
  String get diagnosticActiveTransports => 'Connexions actives';

  @override
  String get diagnosticNetworkValidated => 'Réseau validé';

  @override
  String get diagnosticNetworkMetered => 'Réseau limité';

  @override
  String get diagnosticCameraEndpoint => 'Adresse API de l’appareil photo';

  @override
  String get diagnosticCameraIP => 'IP de l’appareil photo';

  @override
  String get diagnosticSavedCameras => 'Appareils photo enregistrés';

  @override
  String get diagnosticApplicationState => 'État de l’application';

  @override
  String get diagnosticBackgroundDownloadRunning =>
      'Téléchargement en arrière-plan actif';

  @override
  String get diagnosticDownloadedHistoryEntries =>
      'Entrées de l’historique des téléchargements';

  @override
  String get diagnosticExternalUpdateSupportedNow =>
      'Mise à jour externe disponible';

  @override
  String get diagnosticPermissions => 'Autorisations';

  @override
  String get diagnosticProcess => 'Processus';

  @override
  String get diagnosticDeviceUptime => 'Durée de fonctionnement';

  @override
  String get diagnosticDebuggablePackage => 'Débogage autorisé';

  @override
  String get diagnosticNativeLibraryDir => 'Dossier des bibliothèques natives';

  @override
  String get diagnosticDeclaredPermissions => 'Autorisations déclarées';

  @override
  String get diagnosticUnknown => 'inconnu';

  @override
  String get diagnosticUnavailable => 'indisponible';

  @override
  String get diagnosticYes => 'oui';

  @override
  String get diagnosticNo => 'non';

  @override
  String get diagnosticGRANTED => 'AUTORISÉ';

  @override
  String get diagnosticDenied => 'refusé';

  @override
  String get diagnosticNone => 'aucun';
  @override
  String get helpTitle => 'Aide et informations';

  @override
  String get helpConnectTitle => 'Connecter un appareil photo';

  @override
  String get helpConnectBody => 'Activez le Wi-Fi de l’appareil photo et affichez son QR code de connexion. Sur Android, lancez le scanner QR, accordez les autorisations demandées et suivez les instructions. Sur ordinateur ou dans le navigateur, connectez-vous au Wi-Fi de l’appareil dans les paramètres système et réessayez.';

  @override
  String get helpDemoBody => 'Essayez le mode démo sans appareil photo : balayez les aperçus, changez de vue et filtrez par format ou date. Les téléchargements et suppressions sont simulés.';

  @override
  String get helpDownloadBody => 'Sélectionnez les fichiers à télécharger. Sur Android, suivez la progression dans la notification. Vérifiez que les téléchargements sont complets avant de supprimer les originaux. La suppression sur l’appareil est irréversible.';

  @override
  String get helpTroubleshootTitle => 'Problèmes de connexion';

  @override
  String get helpTroubleshootBody => 'Gardez l’appareil photo actif et le Wi-Fi activé. Vérifiez la connexion à son réseau même sans Internet, les autorisations Wi-Fi, puis réessayez. Vérifiez la carte mémoire si la liste des fichiers est illisible.';

  @override
  String get helpLinkFailed => 'Impossible d’ouvrir le contenu.';

  @override
  String get helpPolicyEnglish => 'La politique de confidentialité intégrée complète est en anglais.';

  @override
  String get helpOnlinePolicy => 'Ouvrir la politique en ligne';

  @override
  String get cameraTools => 'Fonctions de la caméra';

  @override
  String get favoriteShots => 'Favoris';

  @override
  String get pairedShots => 'Grouper RAW + JPEG';

  @override
  String get fileDetails => 'Détails du fichier';

  @override
  String get lockedShots => 'Protégés';

  @override
  String get missingCopy => 'Aucun téléchargement enregistré';

  @override
  String get resultUnknown => 'Non confirmé';

  @override
  String get cardChanged => 'Vérifiez la caméra et la carte SD puis actualisez';

  @override
  String get queueBusy => 'Terminez ou annulez les transferts';

  @override
  String get rawFavorites => 'Télécharger les RAW favoris';

  @override
  String get selectedOnly => 'Seuls les fichiers affichés seront supprimés.';

  @override
  String get shareMarked => 'Marqués sur la caméra';

  @override
  String get bleSearch => 'Recherche de l’appareil via Bluetooth…';

  @override
  String get bleWake => 'Réveil de l’appareil…';

  @override
  String get bleConnect => 'Connexion Bluetooth…';

  @override
  String get bleStartWifi => 'Activation du Wi-Fi de l’appareil…';

  @override
  String get bleFallback => 'Bluetooth indisponible. Essai en Wi-Fi…';

  @override
  String get bleDenied => 'Code Bluetooth refusé. Scannez à nouveau le code QR de l’appareil.';

  @override
  String get bleStandby => 'Vérifiez le Bluetooth et la veille hors tension ou activez le Wi-Fi de l’appareil manuellement.';
}
