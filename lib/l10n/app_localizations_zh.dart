// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => 'Camera WiFi Manager';

  @override
  String get checkingCamera => '正在检查相机…';

  @override
  String connectingTo(Object name) {
    return '正在连接到 $name…';
  }

  @override
  String get wifiConnected => 'Wi-Fi 已连接，正在连接相机…';

  @override
  String get wifiFailed => 'Wi-Fi 连接失败';

  @override
  String get cannotConnect => '无法连接相机。\n请先连接相机的 Wi-Fi。';

  @override
  String get retrying => '正在重试…';

  @override
  String get loadingCameraInfo => '正在读取相机信息…';

  @override
  String get loadingFileList => '正在读取文件列表…';

  @override
  String get downloadFiles => '下载文件';

  @override
  String get deleteFiles => '删除文件';

  @override
  String get downloadFirst => '请先选择要下载的文件';

  @override
  String get deleteFirst => '请先选择要删除的文件';

  @override
  String get download => '下载';

  @override
  String get delete => '删除';

  @override
  String get cancel => '取消';

  @override
  String get selectFiles => '选择文件';

  @override
  String get selectAllDelete => '全选并删除';

  @override
  String get noFilesFound => '未找到文件';

  @override
  String get clearFilters => '清除筛选';

  @override
  String get connected => '已连接';

  @override
  String get disconnected => '未连接';

  @override
  String get loading => '加载中…';

  @override
  String get about => '关于';

  @override
  String get savedCameras => '已保存的相机';

  @override
  String get noSavedCameras => '尚未保存相机。';

  @override
  String get selectAll => '全选';

  @override
  String get deselectAll => '取消全选';

  @override
  String get selectByDates => '按日期选择';

  @override
  String get showRaw => '显示 RAW 文件';

  @override
  String get hideRaw => '隐藏 RAW 文件';

  @override
  String get info => '信息';

  @override
  String get retryConnection => '重试连接';

  @override
  String get scanQr => '扫描二维码';

  @override
  String get connectWifi => '连接 Wi-Fi';

  @override
  String get filterByDate => '按日期筛选';

  @override
  String get allDates => '所有日期';

  @override
  String get dateRange => '日期范围';

  @override
  String get from => '开始日期';

  @override
  String get to => '结束日期';

  @override
  String get applyRange => '应用范围';

  @override
  String get noDatesAvailable => '没有可用日期';

  @override
  String get downloading => '正在下载…';

  @override
  String get deletingFiles => '正在删除文件…';

  @override
  String get files => '个文件';

  @override
  String get trademarkDisclaimer =>
      'Olympus 和 OM System 是各自所有者的商标。本应用为非官方应用，与 OM Digital Solutions 无关联，也未获其认可。';

  @override
  String get rawOnly => '仅 RAW';

  @override
  String get jpgOnly => '仅 JPG';

  @override
  String get updateAvailable => '有可用更新';

  @override
  String updateVersionAvailable(String value) {
    return 'Camera WiFi Manager $value 已发布。';
  }

  @override
  String get whatsNew => '更新内容';

  @override
  String get downloadUpdateBackground => '在后台下载此更新？';

  @override
  String get later => '稍后';

  @override
  String get update => '更新';

  @override
  String get allowUpdateInstall => '请允许 Camera WiFi Manager 安装更新，然后返回应用。';

  @override
  String get notificationsDisabled =>
      '通知已关闭。下载进度和「安装」按钮仍会显示在 Camera WiFi Manager 中。';

  @override
  String get updateStarted => '已开始下载更新。下载完成前将暂停自动连接相机。';

  @override
  String get installerUnavailable => '无法打开安装程序。请点按「安装」按钮重试。';

  @override
  String get backgroundDownloadFinished => '后台下载已完成。';

  @override
  String get noDownloadedFiles => '当前视图内没有已下载的文件。';

  @override
  String get filesQueued => '文件已加入下载队列。';

  @override
  String get updateDownloaded => '更新已下载';

  @override
  String updateReady(String value) {
    return 'Camera WiFi Manager $value 已可安装。';
  }

  @override
  String get updateDownloadFailed => '更新下载失败';

  @override
  String get apkDownloadFailed => '无法下载 APK。请检查网络连接后重试。';

  @override
  String get updatePaused => '更新已暂停';

  @override
  String get waitingInternet => '正在等待网络。APK 下载完成前请勿连接相机 Wi-Fi。';

  @override
  String get androidDownloadPaused => 'Android 已暂停下载，稍后会自动重试。';

  @override
  String get downloadingUpdate => '正在下载更新';

  @override
  String get keepInternet => '请保持网络连接。相机自动连接功能已暂时停用。';

  @override
  String get preparingDownload => '正在准备下载…';

  @override
  String installVersion(String value) {
    return '安装 $value';
  }

  @override
  String get retry => '重试';

  @override
  String get cancelUpdateConnect => '取消更新并连接相机';

  @override
  String get selectDownloaded => '选择已下载文件';

  @override
  String get listView => '列表视图';

  @override
  String get gridView => '网格视图';

  @override
  String get refreshGallery => '刷新图库';

  @override
  String get aboutApp => '关于 Camera WiFi Manager';

  @override
  String get tryDemo => '体验演示模式';

  @override
  String selectedCount(String value) {
    return '已选择 $value 项';
  }

  @override
  String get cancelSelection => '取消选择';

  @override
  String get downloadSelected => '下载所选文件';

  @override
  String get deleteSelected => '删除所选文件';

  @override
  String get connectCamera => '连接相机';

  @override
  String get moreActions => '更多操作';

  @override
  String get connecting => '正在连接相机…';

  @override
  String get downloadTooltip => '下载';

  @override
  String get deleteTooltip => '删除';

  @override
  String get queuedForDownload => '已加入下载队列';

  @override
  String queuedFile(String value) {
    return '已加入队列：$value';
  }

  @override
  String get downloadRetry => '下载失败，点按重试。';

  @override
  String get failedPreview => '预览加载失败';

  @override
  String get loadingPreview => '正在加载预览…';

  @override
  String get finishDownloads => '请先完成下载，再删除相机中的文件。';

  @override
  String get deleteFailed => '删除失败';

  @override
  String deleteConfirmFile(String value) {
    return '删除 $value？此操作无法撤销！';
  }

  @override
  String downloadConfirmCount(String value, String size) {
    return '下载 $value 个文件（$size）？';
  }

  @override
  String deleteConfirmCount(String value, String size) {
    return '删除 $value 个文件（$size）？此操作无法撤销！';
  }

  @override
  String deleteResults(String value, String failed) {
    return '已删除：$value；失败：$failed';
  }

  @override
  String get connectionFailed => '连接失败。请检查相机 Wi-Fi 和权限。';

  @override
  String get unknownQr => '无法识别的二维码格式';

  @override
  String connectInstructions(String value) {
    return '请在系统 Wi-Fi 设置中连接 $value，然后返回并点按「完成」。';
  }

  @override
  String get connect => '连接';

  @override
  String get showInstructions => '显示连接说明';

  @override
  String get done => '完成';

  @override
  String get password => '密码';

  @override
  String get cameraPermissionExplanation =>
      '相机权限仅用于扫描相机屏幕上的二维码。你也可以使用已保存的相机或手动输入 Wi-Fi 信息。';

  @override
  String get allowCamera => '允许访问相机';

  @override
  String get permissionTitle => '相机 Wi-Fi 访问权限';

  @override
  String get nearbyExplanation =>
      '「附近的设备」权限用于直接连接相机。Android 12 及更早版本通过位置权限管理 Wi-Fi。本应用不会获取你的实际位置。';

  @override
  String get continueAction => '继续';

  @override
  String get privacyPolicy => '隐私政策';

  @override
  String get appDescription => '适用于 Olympus/OM System 相机的 Wi-Fi 文件管理器。';

  @override
  String changelogVersion(String value) {
    return 'v$value 更新记录';
  }

  @override
  String get systemLanguage => '跟随系统';

  @override
  String get demoMode => '演示模式';

  @override
  String get demoExplanation => '仅为模拟，不会连接相机、更改网络或实际文件。';

  @override
  String get demoDownloadComplete => '模拟下载已完成';

  @override
  String get demoDeleteConfirm => '删除演示文件？';

  @override
  String queueProgress(String done, String total, String remaining) {
    return '下载：$done/$total · 剩余 $remaining';
  }

  @override
  String queueFailed(String value) {
    return '失败：$value';
  }

  @override
  String queueCurrent(String value) {
    return '当前：$value';
  }

  @override
  String get resumeDownloads => '继续下载';

  @override
  String get cancelDownloads => '取消下载';

  @override
  String get resumeFailed => '无法继续下载';

  @override
  String get originalCameraRequired => '请连接原来的相机以恢复此队列。无法识别相机的旧队列需要取消后重新添加。';

  @override
  String get nativeDownloadingTitle => 'Camera WiFi Manager — 正在下载';

  @override
  String get nativeCompleteTitle => 'Camera WiFi Manager — 下载完成';

  @override
  String nativeFilesDownloaded(String value) {
    return '已下载文件：$value';
  }

  @override
  String nativeDownloadFailures(String value, String failed) {
    return '已下载：$value；失败：$failed';
  }

  @override
  String get nativeStarting => '正在开始下载…';

  @override
  String get nativeProgressChannel => '相机下载';

  @override
  String get nativeProgressDescription => '照片和视频的下载进度';

  @override
  String get nativeCompleteChannel => '下载完成';

  @override
  String get nativeCompleteDescription => '相机下载完成时提醒';

  @override
  String get aboutChangelog => '• Camera WiFi Manager 现已在 Google Play 上架。网站和 README 新增了下载链接和二维码。';

  @override
  String get debugInformation => '诊断信息';

  @override
  String get refresh => '刷新';

  @override
  String get debugCopied => '诊断报告已复制到剪贴板。';

  @override
  String get copyDebugReport => '复制完整诊断报告';

  @override
  String get diagnosticsFailed => '无法收集诊断信息。';

  @override
  String get diagnosticsTip => '在应用上四指同时按住约 0.35 秒即可打开此界面。';

  @override
  String get staleProcess => '当前运行的进程在 APK 更新前启动。请重启应用。';

  @override
  String get versionMismatch => 'Android 包版本与 Dart 源码版本不一致。';

  @override
  String versionConsistent(String value, String build) {
    return '运行版本一致：$value（构建 $build）。';
  }

  @override
  String get aboutDiagnosticsHint => '关于。长按查看诊断信息。';

  @override
  String get browserWifiExplanation => '浏览器无法自动切换 Wi-Fi。请在系统设置中连接相机，然后回到这里。';

  @override
  String get nativeUpdateReady => 'Camera WiFi Manager 更新已就绪';

  @override
  String get nativeUpdateInstall => '点按安装已下载的更新';

  @override
  String get nativeUpdateFailed => 'Camera WiFi Manager 更新失败';

  @override
  String get nativeUpdateRetry => '联网后请打开应用重试';

  @override
  String get nativeUpdateChannel => '应用更新';

  @override
  String get nativeUpdateDescription => '应用更新就绪时提醒';

  @override
  String get nativeUpdating => '正在下载应用更新';

  @override
  String get diagnosticApplication => '应用';

  @override
  String get diagnosticRuntimePackageVersion => '运行时包版本';

  @override
  String get diagnosticDartSourceConstants => 'Dart 源码版本常量';

  @override
  String get diagnosticPackageName => '包名';

  @override
  String get diagnosticFlavor => '应用类型';

  @override
  String get diagnosticBuildType => '构建类型';

  @override
  String get diagnosticExternalUpdaterEnabled => '已启用外部更新程序';

  @override
  String get diagnosticProcessStaleAfterInstall => '安装后进程已过期';

  @override
  String get diagnosticProcessStarted => '进程启动时间';

  @override
  String get diagnosticPackageLastUpdated => '包最后更新时间';

  @override
  String get diagnosticPackageFirstInstalled => '包首次安装时间';

  @override
  String get diagnosticInstaller => '安装来源';

  @override
  String get diagnosticBuild => '构建版本';

  @override
  String get diagnosticBuildTimeUTC => '构建时间（UTC）';

  @override
  String get diagnosticGitCommit => 'Git 提交';

  @override
  String get diagnosticDeviceAndroid => '设备 / Android';

  @override
  String get diagnosticManufacturer => '制造商';

  @override
  String get diagnosticBrand => '品牌';

  @override
  String get diagnosticModel => '型号';

  @override
  String get diagnosticDevice => '设备';

  @override
  String get diagnosticProduct => '产品';

  @override
  String get diagnosticHardware => '硬件';

  @override
  String get diagnosticAPILevel => 'API 级别';

  @override
  String get diagnosticSecurityPatch => '安全补丁';

  @override
  String get diagnosticBuildID => '构建 ID';

  @override
  String get diagnostic64BitProcess => '64 位进程';

  @override
  String get diagnosticLocale => '系统语言';

  @override
  String get diagnosticTimeZone => '时区';

  @override
  String get diagnosticDisplayResources => '显示 / 资源';

  @override
  String get diagnosticPhysicalDisplay => '物理分辨率';

  @override
  String get diagnosticDensity => '像素密度';

  @override
  String get diagnosticMemoryAvailable => '可用内存';

  @override
  String get diagnosticMemoryTotal => '内存总量';

  @override
  String get diagnosticLowMemoryFlag => '低内存标记';

  @override
  String get diagnosticStorageAvailable => '可用存储';

  @override
  String get diagnosticStorageTotal => '存储总量';

  @override
  String get diagnosticBattery => '电池';

  @override
  String get diagnosticIgnoringBatteryOptimizations => '已忽略电池优化';

  @override
  String get diagnosticNetworkCamera => '网络 / 相机';

  @override
  String get diagnosticWiFiSSID => 'Wi-Fi 名称';

  @override
  String get diagnosticDeviceWiFiIP => '设备 Wi-Fi IP';

  @override
  String get diagnosticActiveTransports => '活动传输方式';

  @override
  String get diagnosticNetworkValidated => '网络已验证';

  @override
  String get diagnosticNetworkMetered => '按流量计费网络';

  @override
  String get diagnosticCameraEndpoint => '相机接口地址';

  @override
  String get diagnosticCameraIP => '相机 IP';

  @override
  String get diagnosticSavedCameras => '已保存的相机';

  @override
  String get diagnosticApplicationState => '应用状态';

  @override
  String get diagnosticBackgroundDownloadRunning => '后台下载运行中';

  @override
  String get diagnosticDownloadedHistoryEntries => '下载历史条数';

  @override
  String get diagnosticExternalUpdateSupportedNow => '当前支持外部更新';

  @override
  String get diagnosticPermissions => '权限';

  @override
  String get diagnosticProcess => '进程';

  @override
  String get diagnosticDeviceUptime => '设备运行时长';

  @override
  String get diagnosticDebuggablePackage => '可调试包';

  @override
  String get diagnosticNativeLibraryDir => '原生库目录';

  @override
  String get diagnosticDeclaredPermissions => '已声明权限';

  @override
  String get diagnosticUnknown => '未知';

  @override
  String get diagnosticUnavailable => '不可用';

  @override
  String get diagnosticYes => '是';

  @override
  String get diagnosticNo => '否';

  @override
  String get diagnosticGRANTED => '已授予';

  @override
  String get diagnosticDenied => '已拒绝';

  @override
  String get diagnosticNone => '无';
  @override
  String get helpTitle => '帮助与信息';

  @override
  String get helpConnectTitle => '连接相机';

  @override
  String get helpConnectBody => '开启相机 Wi-Fi 并显示连接二维码。在 Android 上打开二维码扫描器，授予所需权限并按提示操作。在电脑或浏览器上，通过系统设置连接相机 Wi-Fi 后重试。';

  @override
  String get helpDemoBody => '在演示模式中无需相机即可浏览图库、滑动预览、切换网格或列表，并按格式或日期筛选。下载和删除均为模拟操作。';

  @override
  String get helpDownloadBody => '选择要下载的文件。在 Android 上可通过通知查看进度。删除原始文件前，请确认下载完整。从相机删除文件后无法撤销。';

  @override
  String get helpTroubleshootTitle => '连接问题';

  @override
  String get helpTroubleshootBody => '保持相机唤醒并开启 Wi-Fi。即使没有互联网，也应确认设备已连接相机网络，检查 Wi-Fi 权限并重试。如果无法读取文件列表，请检查存储卡。';

  @override
  String get helpLinkFailed => '无法打开内容。';

  @override
  String get helpPolicyEnglish => '内置的完整隐私政策以英文提供。';

  @override
  String get helpOnlinePolicy => '打开在线隐私政策';

  @override
  String get cameraTools => '相机功能';

  @override
  String get favoriteShots => '收藏';

  @override
  String get pairedShots => '合并 RAW + JPEG';

  @override
  String get fileDetails => '文件详情';

  @override
  String get lockedShots => '已保护';

  @override
  String get missingCopy => '无下载记录';

  @override
  String get resultUnknown => '未确认';

  @override
  String get cardChanged => '请检查相机和 SD 卡并刷新';

  @override
  String get queueBusy => '请先完成或取消传输';

  @override
  String get rawFavorites => '下载收藏的 RAW';

  @override
  String get selectedOnly => '仅删除显示的文件。';

  @override
  String get shareMarked => '相机已标记';

  @override
  String get bleSearch => '正在通过蓝牙搜索相机…';

  @override
  String get bleWake => '正在唤醒相机…';

  @override
  String get bleConnect => '正在连接蓝牙…';

  @override
  String get bleStartWifi => '正在开启相机 Wi-Fi…';

  @override
  String get bleFallback => '蓝牙不可用，正在尝试 Wi-Fi…';

  @override
  String get bleDenied => '蓝牙验证失败，请重新扫描相机上的二维码。';

  @override
  String get bleStandby => '请检查相机的蓝牙和关机待机设置，或手动开启相机 Wi-Fi。';
}
