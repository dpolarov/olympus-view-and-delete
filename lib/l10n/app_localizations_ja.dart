// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get appTitle => 'Camera WiFi Manager';

  @override
  String get checkingCamera => 'カメラを確認中…';

  @override
  String connectingTo(Object name) {
    return '$name に接続中…';
  }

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
  String get noSavedCameras => '保存されたカメラはまだありません。';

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
  String get trademarkDisclaimer =>
      'Olympus と OM System は各所有者の商標です。本アプリは非公式であり、OM Digital Solutions とは関係ありません。';

  @override
  String get rawOnly => 'RAWのみ';

  @override
  String get jpgOnly => 'JPGのみ';

  @override
  String get updateAvailable => '更新があります';

  @override
  String updateVersionAvailable(String value) {
    return 'Camera WiFi Manager $valueを利用できます。';
  }

  @override
  String get whatsNew => '更新内容';

  @override
  String get downloadUpdateBackground => 'この更新をバックグラウンドでダウンロードしますか？';

  @override
  String get later => '後で';

  @override
  String get update => '更新';

  @override
  String get allowUpdateInstall =>
      'Camera WiFi Managerによる更新のインストールを許可してから、アプリに戻ってください。';

  @override
  String get notificationsDisabled => '通知はオフです。進行状況とインストールボタンはアプリ内に表示されます。';

  @override
  String get updateStarted => '更新のダウンロードを開始しました。完了するまでカメラへの自動接続を一時停止します。';

  @override
  String get installerUnavailable => 'インストーラーを開けませんでした。インストールボタンで再試行してください。';

  @override
  String get backgroundDownloadFinished => 'バックグラウンドのダウンロードが完了しました。';

  @override
  String get noDownloadedFiles => 'この表示にはダウンロード済みのファイルがありません。';

  @override
  String get filesQueued => 'ファイルをダウンロードキューに追加しました。';

  @override
  String get updateDownloaded => '更新をダウンロードしました';

  @override
  String updateReady(String value) {
    return 'Camera WiFi Manager $valueをインストールできます。';
  }

  @override
  String get updateDownloadFailed => '更新をダウンロードできませんでした';

  @override
  String get apkDownloadFailed => 'APKをダウンロードできませんでした。インターネット接続を確認して再試行してください。';

  @override
  String get updatePaused => '更新を一時停止しました';

  @override
  String get waitingInternet =>
      'インターネット接続を待っています。APKのダウンロードが完了するまでカメラのWi-Fiに接続しないでください。';

  @override
  String get androidDownloadPaused => 'Androidがダウンロードを一時停止しました。自動的に再試行します。';

  @override
  String get downloadingUpdate => '更新をダウンロード中';

  @override
  String get keepInternet => 'インターネット接続を維持してください。カメラへの自動接続は一時的に無効です。';

  @override
  String get preparingDownload => 'ダウンロードを準備中…';

  @override
  String installVersion(String value) {
    return '$valueをインストール';
  }

  @override
  String get retry => '再試行';

  @override
  String get cancelUpdateConnect => '更新を中止してカメラに接続';

  @override
  String get selectDownloaded => 'ダウンロード済みを選択';

  @override
  String get listView => 'リスト表示';

  @override
  String get gridView => 'グリッド表示';

  @override
  String get refreshGallery => 'ギャラリーを更新';

  @override
  String get aboutApp => 'Camera WiFi Managerについて';

  @override
  String get tryDemo => 'デモを試す';

  @override
  String selectedCount(String value) {
    return '$value件選択中';
  }

  @override
  String get cancelSelection => '選択を解除';

  @override
  String get downloadSelected => '選択したファイルをダウンロード';

  @override
  String get deleteSelected => '選択したファイルを削除';

  @override
  String get connectCamera => 'カメラに接続';

  @override
  String get moreActions => 'その他の操作';

  @override
  String get connecting => 'カメラに接続中…';

  @override
  String get downloadTooltip => 'ダウンロード';

  @override
  String get deleteTooltip => '削除';

  @override
  String get queuedForDownload => 'ダウンロード待ち';

  @override
  String queuedFile(String value) {
    return 'キューに追加：$value';
  }

  @override
  String get downloadRetry => 'ダウンロードに失敗しました。タップして再試行。';

  @override
  String get failedPreview => 'プレビューを読み込めませんでした';

  @override
  String get loadingPreview => 'プレビューを読み込み中…';

  @override
  String get finishDownloads => 'カメラのファイルを削除する前にダウンロードを完了してください。';

  @override
  String get deleteFailed => '削除に失敗しました';

  @override
  String deleteConfirmFile(String value) {
    return '$valueを削除しますか？この操作は取り消せません！';
  }

  @override
  String downloadConfirmCount(String value, String size) {
    return '$value件（$size）をダウンロードしますか？';
  }

  @override
  String deleteConfirmCount(String value, String size) {
    return '$value件（$size）を削除しますか？この操作は取り消せません！';
  }

  @override
  String deleteResults(String value, String failed) {
    return '削除済み：$value、失敗：$failed';
  }

  @override
  String get connectionFailed => '接続に失敗しました。カメラのWi-Fiと権限を確認してください。';

  @override
  String get unknownQr => '未対応のQR形式です';

  @override
  String connectInstructions(String value) {
    return 'システムのWi-Fi設定で$valueに接続し、戻って「完了」を押してください。';
  }

  @override
  String get connect => '接続';

  @override
  String get showInstructions => '接続手順を表示';

  @override
  String get done => '完了';

  @override
  String get password => 'パスワード';

  @override
  String get cameraPermissionExplanation =>
      'カメラへのアクセスはQRコードの読み取りにのみ使います。保存済みカメラの選択やWi-Fi情報の入力もできます。';

  @override
  String get allowCamera => 'カメラへのアクセスを許可';

  @override
  String get permissionTitle => 'カメラのWi-Fiへのアクセス';

  @override
  String get nearbyExplanation =>
      '付近のデバイスへのアクセスでカメラに直接接続します。Android 12以前ではWi-Fiに位置情報の権限が必要です。アプリは実際の位置を取得しません。';

  @override
  String get continueAction => '続ける';

  @override
  String get privacyPolicy => 'プライバシーポリシー';

  @override
  String get appDescription => 'Olympus/OM Systemカメラ用のWi-Fiファイルマネージャー。';

  @override
  String changelogVersion(String value) {
    return 'v$valueの変更内容';
  }

  @override
  String get systemLanguage => 'システム設定';

  @override
  String get demoMode => 'デモモード';

  @override
  String get demoExplanation => 'シミュレーションです。カメラ、ネットワーク、実際のファイルは変更しません。';

  @override
  String get demoDownloadComplete => 'ダウンロードのシミュレーションが完了しました';

  @override
  String get demoDeleteConfirm => 'デモファイルを削除しますか？';

  @override
  String queueProgress(String done, String total, String remaining) {
    return 'ダウンロード：$total件中$done件、残り$remaining件';
  }

  @override
  String queueFailed(String value) {
    return '失敗：$value';
  }

  @override
  String queueCurrent(String value) {
    return '現在：$value';
  }

  @override
  String get resumeDownloads => 'ダウンロードを再開';

  @override
  String get cancelDownloads => 'ダウンロードを中止';

  @override
  String get resumeFailed => 'ダウンロードを再開できませんでした';

  @override
  String get originalCameraRequired =>
      '元のカメラに接続してください。識別情報のない古いキューは中止して追加し直してください。';

  @override
  String get nativeDownloadingTitle => 'Camera WiFi Manager — ダウンロード中';

  @override
  String get nativeCompleteTitle => 'Camera WiFi Manager — ダウンロード完了';

  @override
  String nativeFilesDownloaded(String value) {
    return 'ダウンロード済み：$value件';
  }

  @override
  String nativeDownloadFailures(String value, String failed) {
    return 'ダウンロード済み：$value、失敗：$failed';
  }

  @override
  String get nativeStarting => 'ダウンロードを開始中…';

  @override
  String get nativeProgressChannel => 'カメラからのダウンロード';

  @override
  String get nativeProgressDescription => '写真と動画のダウンロードの進行状況';

  @override
  String get nativeCompleteChannel => 'ダウンロード完了';

  @override
  String get nativeCompleteDescription => 'カメラからのダウンロード完了時の通知';

  @override
  String get aboutChangelog => '• Google Play で Camera WiFi Manager を公開しました。ウェブサイトと README にダウンロードリンクと QR コードを追加しました。';

  @override
  String get debugInformation => '診断情報';

  @override
  String get refresh => '更新';

  @override
  String get debugCopied => '診断レポートをクリップボードにコピーしました。';

  @override
  String get copyDebugReport => '診断レポート全体をコピー';

  @override
  String get diagnosticsFailed => '診断情報を取得できませんでした。';

  @override
  String get diagnosticsTip => 'アプリ上で4本の指を約0.35秒間押し続けると、この画面を開けます。';

  @override
  String get staleProcess => '実行中のプロセスはAPK更新前に起動されました。アプリを再起動してください。';

  @override
  String get versionMismatch => 'AndroidパッケージとDartコードのバージョンが一致しません。';

  @override
  String versionConsistent(String value, String build) {
    return 'バージョンは一致しています：$value（ビルド$build）。';
  }

  @override
  String get aboutDiagnosticsHint => 'アプリについて。長押しで診断情報。';

  @override
  String get browserWifiExplanation =>
      'ブラウザはWi-Fiを自動で切り替えられません。システム設定でカメラに接続してから戻ってください。';

  @override
  String get nativeUpdateReady => 'Camera WiFi Managerの更新を準備できました';

  @override
  String get nativeUpdateInstall => 'タップして更新をインストール';

  @override
  String get nativeUpdateFailed => 'Camera WiFi Managerの更新に失敗しました';

  @override
  String get nativeUpdateRetry => 'インターネットに接続してアプリから再試行してください';

  @override
  String get nativeUpdateChannel => 'アプリの更新';

  @override
  String get nativeUpdateDescription => 'アプリ更新の準備完了通知';

  @override
  String get nativeUpdating => 'アプリの更新をダウンロード中';

  @override
  String get diagnosticApplication => 'アプリ';

  @override
  String get diagnosticRuntimePackageVersion => 'インストール済みバージョン';

  @override
  String get diagnosticDartSourceConstants => 'Dartコードのバージョン';

  @override
  String get diagnosticPackageName => 'パッケージ名';

  @override
  String get diagnosticFlavor => 'アプリの種類';

  @override
  String get diagnosticBuildType => 'ビルドの種類';

  @override
  String get diagnosticExternalUpdaterEnabled => '外部更新が有効';

  @override
  String get diagnosticProcessStaleAfterInstall => 'インストール後の古いプロセス';

  @override
  String get diagnosticProcessStarted => 'プロセス起動日時';

  @override
  String get diagnosticPackageLastUpdated => '最終更新日時';

  @override
  String get diagnosticPackageFirstInstalled => '初回インストール日時';

  @override
  String get diagnosticInstaller => 'インストーラー';

  @override
  String get diagnosticBuild => 'ビルド';

  @override
  String get diagnosticBuildTimeUTC => 'ビルド日時（UTC）';

  @override
  String get diagnosticGitCommit => 'Gitコミット';

  @override
  String get diagnosticDeviceAndroid => 'デバイス / Android';

  @override
  String get diagnosticManufacturer => 'メーカー';

  @override
  String get diagnosticBrand => 'ブランド';

  @override
  String get diagnosticModel => 'モデル';

  @override
  String get diagnosticDevice => 'デバイス';

  @override
  String get diagnosticProduct => '製品';

  @override
  String get diagnosticHardware => 'ハードウェア';

  @override
  String get diagnosticAPILevel => 'APIレベル';

  @override
  String get diagnosticSecurityPatch => 'セキュリティパッチ';

  @override
  String get diagnosticBuildID => 'ビルドID';

  @override
  String get diagnostic64BitProcess => '64ビットプロセス';

  @override
  String get diagnosticLocale => 'システム言語';

  @override
  String get diagnosticTimeZone => 'タイムゾーン';

  @override
  String get diagnosticDisplayResources => '画面 / リソース';

  @override
  String get diagnosticPhysicalDisplay => '画面解像度';

  @override
  String get diagnosticDensity => '画素密度';

  @override
  String get diagnosticMemoryAvailable => '利用可能なメモリ';

  @override
  String get diagnosticMemoryTotal => 'メモリ合計';

  @override
  String get diagnosticLowMemoryFlag => 'メモリ不足';

  @override
  String get diagnosticStorageAvailable => '空きストレージ';

  @override
  String get diagnosticStorageTotal => 'ストレージ合計';

  @override
  String get diagnosticBattery => 'バッテリー';

  @override
  String get diagnosticIgnoringBatteryOptimizations => 'バッテリー最適化の除外';

  @override
  String get diagnosticNetworkCamera => 'ネットワーク / カメラ';

  @override
  String get diagnosticWiFiSSID => 'Wi-FiのSSID';

  @override
  String get diagnosticDeviceWiFiIP => 'デバイスのWi-Fi IP';

  @override
  String get diagnosticActiveTransports => '有効な接続';

  @override
  String get diagnosticNetworkValidated => 'ネットワーク検証済み';

  @override
  String get diagnosticNetworkMetered => '従量制ネットワーク';

  @override
  String get diagnosticCameraEndpoint => 'カメラAPIのアドレス';

  @override
  String get diagnosticCameraIP => 'カメラのIP';

  @override
  String get diagnosticSavedCameras => '保存済みカメラ';

  @override
  String get diagnosticApplicationState => 'アプリの状態';

  @override
  String get diagnosticBackgroundDownloadRunning => 'バックグラウンドダウンロード中';

  @override
  String get diagnosticDownloadedHistoryEntries => 'ダウンロード履歴の件数';

  @override
  String get diagnosticExternalUpdateSupportedNow => '外部更新を利用可能';

  @override
  String get diagnosticPermissions => '権限';

  @override
  String get diagnosticProcess => 'プロセス';

  @override
  String get diagnosticDeviceUptime => 'デバイスの稼働時間';

  @override
  String get diagnosticDebuggablePackage => 'デバッグ可能';

  @override
  String get diagnosticNativeLibraryDir => 'ネイティブライブラリの場所';

  @override
  String get diagnosticDeclaredPermissions => '宣言された権限';

  @override
  String get diagnosticUnknown => '不明';

  @override
  String get diagnosticUnavailable => '利用不可';

  @override
  String get diagnosticYes => 'はい';

  @override
  String get diagnosticNo => 'いいえ';

  @override
  String get diagnosticGRANTED => '許可';

  @override
  String get diagnosticDenied => '拒否';

  @override
  String get diagnosticNone => 'なし';
  @override
  String get helpTitle => 'ヘルプと情報';

  @override
  String get helpConnectTitle => 'カメラの接続';

  @override
  String get helpConnectBody => 'カメラの Wi-Fi を有効にし、接続用 QR コードを表示します。Android では QR スキャナーを開き、必要な権限を許可して案内に従います。パソコンやブラウザーではシステム設定からカメラの Wi-Fi に接続し、再試行してください。';

  @override
  String get helpDemoBody => 'デモモードではカメラなしでギャラリーを確認できます。プレビューをスワイプし、表示形式やファイル形式・日付のフィルターを変更できます。ダウンロードと削除はシミュレーションです。';

  @override
  String get helpDownloadBody => 'ダウンロードするファイルを選択します。Android では通知で進捗を確認できます。元のファイルを削除する前にダウンロードが完了していることを確認してください。カメラからの削除は元に戻せません。';

  @override
  String get helpTroubleshootTitle => '接続の問題';

  @override
  String get helpTroubleshootBody => 'カメラがスリープしないようにし、Wi-Fi を有効にしてください。インターネット接続がなくてもカメラのネットワークに接続されていることと権限を確認し、再試行してください。ファイル一覧が読み込めない場合はメモリーカードを確認してください。';

  @override
  String get helpLinkFailed => 'コンテンツを開けませんでした。';

  @override
  String get helpPolicyEnglish => '同梱のプライバシーポリシー全文は英語です。';

  @override
  String get helpOnlinePolicy => 'オンラインポリシーを開く';

  @override
  String get cameraTools => 'カメラの機能';

  @override
  String get favoriteShots => 'お気に入り';

  @override
  String get pairedShots => 'RAW + JPEGをまとめる';

  @override
  String get fileDetails => 'ファイル情報';

  @override
  String get lockedShots => '保護済み';

  @override
  String get missingCopy => 'ダウンロード記録なし';

  @override
  String get resultUnknown => '未確認';

  @override
  String get cardChanged => 'カメラとSDカードを確認して更新してください';

  @override
  String get queueBusy => '先に転送を完了またはキャンセルしてください';

  @override
  String get rawFavorites => 'お気に入りのRAWを保存';

  @override
  String get selectedOnly => '表示されたファイルのみ削除します。';

  @override
  String get shareMarked => 'カメラで選択済み';

  @override
  String get bleSearch => 'Bluetooth でカメラを検索中…';

  @override
  String get bleWake => 'カメラを起動中…';

  @override
  String get bleConnect => 'Bluetooth で接続中…';

  @override
  String get bleStartWifi => 'カメラの Wi-Fi を起動中…';

  @override
  String get bleFallback => 'Bluetooth を利用できません。Wi-Fi で接続します…';

  @override
  String get bleDenied => 'Bluetooth 認証に失敗しました。カメラの QR コードを再度読み取ってください。';

  @override
  String get bleStandby => 'カメラの Bluetooth とバックグラウンド通信を確認するか、手動で Wi-Fi をオンにしてください。';
}
