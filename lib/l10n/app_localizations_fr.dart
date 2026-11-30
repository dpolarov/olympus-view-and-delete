// ignore_for_file: type=lint

import 'app_localizations.dart';

class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Camera WiFi Manager';

  @override
  String get checkingCamera => 'Vérification de l’appareil…';

  @override
  String connectingTo(Object name) => 'Connexion à $name…';

  @override
  String get wifiConnected => 'Wi-Fi connecté, recherche de l’appareil…';

  @override
  String get wifiFailed => 'Échec de connexion Wi-Fi';

  @override
  String get cannotConnect => 'Impossible de se connecter à l’appareil.\nConnectez-vous d’abord à son Wi-Fi.';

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
  String get trademarkDisclaimer => 'Olympus et OM System sont des marques de leurs propriétaires respectifs. Cette application non officielle n’est pas affiliée à OM Digital Solutions.';
}
