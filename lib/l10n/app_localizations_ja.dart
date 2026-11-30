// ignore_for_file: type=lint

import 'app_localizations.dart';

class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get appTitle => 'Camera WiFi Manager';

  @override
  String get checkingCamera => 'カメラを確認中…';

  @override
  String connectingTo(Object name) => '$name に接続中…';

  @override
  String get wifiConnected => 'Wi-Fi 接続済み、カメラを検索中…';

  @override
  String get wifiFailed => 'Wi-Fi 接続に失敗しました';

  @override
  String get cannotConnect => 'カメラに接続できません。\n先にカメラの Wi-Fi に接続してください。';

  @override
  String get retrying => '再試行中…';

  @override
  String get loadingCameraInfo => 'カメラ情報を読み込み中…';

  @override
  String get loadingFileList => 'ファイル一覧を読み込み中…';

  @override
  String get downloadFiles => 'ファイルをダウンロード';

  @override
  String get deleteFiles => 'ファイルを削除';

  @override
  String get downloadFirst => '先にダウンロードするファイルを選択してください';

  @override
  String get deleteFirst => '先に削除するファイルを選択してください';

  @override
  String get download => 'ダウンロード';

  @override
  String get delete => '削除';

  @override
  String get cancel => 'キャンセル';

  @override
  String get selectFiles => 'ファイルを選択';

  @override
  String get selectAllDelete => 'すべて選択して削除';

  @override
  String get noFilesFound => 'ファイルが見つかりません';

  @override
  String get clearFilters => 'フィルターを解除';

  @override
  String get connected => '接続済み';

  @override
  String get disconnected => '未接続';

  @override
  String get loading => '読み込み中…';

  @override
  String get about => 'アプリについて';

  @override
  String get savedCameras => '保存済みカメラ';

  @override
  String get selectAll => 'すべて選択';

  @override
  String get deselectAll => '選択を解除';

  @override
  String get selectByDates => '日付で一括選択';

  @override
  String get showRaw => 'RAW ファイルを表示';

  @override
  String get hideRaw => 'RAW ファイルを非表示';

  @override
  String get info => '情報';

  @override
  String get retryConnection => '接続を再試行';

  @override
  String get scanQr => 'QR コードを読み取る';

  @override
  String get connectWifi => 'Wi-Fi に接続';

  @override
  String get filterByDate => '日付で絞り込む';

  @override
  String get allDates => 'すべての日付';

  @override
  String get dateRange => '日付範囲';

  @override
  String get from => '開始日…';

  @override
  String get to => '終了日…';

  @override
  String get applyRange => '範囲を適用';

  @override
  String get noDatesAvailable => '利用可能な日付がありません';

  @override
  String get downloading => 'ダウンロード中…';

  @override
  String get deletingFiles => 'ファイルを削除中…';

  @override
  String get files => 'ファイル';

  @override
  String get trademarkDisclaimer => 'Olympus と OM System は各所有者の商標です。本アプリは非公式であり、OM Digital Solutions とは関係ありません。';
}
