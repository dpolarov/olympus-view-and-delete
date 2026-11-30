import 'dart:async';

import 'package:flutter/foundation.dart'
    show kIsWeb, defaultTargetPlatform, TargetPlatform;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show PlatformException;
import 'package:permission_handler/permission_handler.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:wifi_iot/wifi_iot.dart';

import '../constants.dart';
import '../l10n/app_localizations.dart';
import '../l10n/l10n.dart';
import '../services/app_logger.dart';
import '../services/app_update_service.dart';
import '../services/background_download_service.dart';
import '../services/camera_api.dart';
import '../services/connection_history.dart';
import '../services/download_history.dart';
import '../services/file_saver.dart' as file_saver;
import '../services/file_type_filter.dart';
import '../services/locale_controller.dart';
import '../services/preview_download_queue.dart';
import '../services/thumbnail_manager.dart';
import '../theme/olympus_theme.dart';
import '../version.dart';
import '../widgets/date_filter_sheet.dart';
import '../widgets/delete_progress_dialog.dart';
import '../widgets/download_progress_dialog.dart';
import '../widgets/photo_grid.dart';
import '../widgets/preview_download_progress.dart';
import 'debug_info_screen.dart';
import 'demo_gallery_screen.dart';
import 'photo_preview_screen.dart';
import 'qr_scan_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.localeController,
    this.onOpenDiagnostics,
  });

  final LocaleController localeController;
  final VoidCallback? onOpenDiagnostics;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with WidgetsBindingObserver {
  final CameraApi _api = CameraApi();

  List<CameraFile> _allFiles = [];
  List<CameraFile> _filteredFiles = [];
  bool _loading = false;
  bool _connected = false;
  String? _error;
  String _cameraModel = '';
  String _statusMessage = AppStrings.checkingCamera;

  bool _selectionMode = false;
  final Set<String> _selectedPaths = {};

  String? _filterDate;
  DateTime? _filterFrom;
  DateTime? _filterTo;

  bool _gridView = true;
  FileTypeFilter _fileTypeFilter = FileTypeFilter.jpg;

  int _loadGeneration = 0;
  Timer? _batchFlushTimer;
  final List<CameraFile> _pendingBatch = [];
  int _totalBytes = 0;
  Set<String> _downloadedKeys = <String>{};
  Timer? _downloadPollTimer;
  AppReleaseInfo? _pendingUpdateAfterPermission;
  Timer? _appUpdatePollTimer;
  AppUpdateDownloadStatus? _appUpdateStatus;
  bool _updateInstallIntentOpened = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    PreviewDownloadQueue.instance.addListener(_onPreviewDownloadsChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_startApp());
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    PreviewDownloadQueue.instance.removeListener(_onPreviewDownloadsChanged);
    _downloadPollTimer?.cancel();
    _appUpdatePollTimer?.cancel();
    _batchFlushTimer?.cancel();
    _api.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_refreshDownloadedHistory());
      unawaited(_resumePendingUpdate());
      unawaited(_resumeAppUpdateMonitor());
      unawaited(_resumeBackgroundMonitor());
    }
  }

  Future<void> _startApp() async {
    await _loadFileTypeFilter();
    if (!mounted) return;
    await _refreshDownloadedHistory();

    final existingUpdate = await AppUpdateService.getUpdateDownloadStatus();
    if (existingUpdate.isActive || existingUpdate.isReady || existingUpdate.isFailed) {
      if (!mounted) return;
      setState(() => _appUpdateStatus = existingUpdate);
      if (existingUpdate.isActive) _startAppUpdateMonitor();
      if (existingUpdate.isReady) {
        unawaited(_openDownloadedUpdateInstaller());
      }
      return;
    }

    await _checkForAppUpdate();
    final startedUpdate = await AppUpdateService.getUpdateDownloadStatus();
    if (startedUpdate.isActive || startedUpdate.isReady || startedUpdate.isFailed) {
      if (!mounted) return;
      setState(() => _appUpdateStatus = startedUpdate);
      if (startedUpdate.isActive) _startAppUpdateMonitor();
      if (startedUpdate.isReady) {
        unawaited(_openDownloadedUpdateInstaller());
      }
      return;
    }

    if (mounted) unawaited(_initLoad());
  }

  void _onPreviewDownloadsChanged() {
    if (!mounted) return;
    setState(() {
      _downloadedKeys.addAll(PreviewDownloadQueue.instance.completedKeys);
    });
  }

  Future<void> _refreshDownloadedHistory() async {
    final keys = await DownloadHistory.load();
    if (!mounted) return;
    setState(() => _downloadedKeys = {
          ...keys,
          ...PreviewDownloadQueue.instance.completedKeys,
        });
  }

  Future<void> _loadFileTypeFilter() async {
    final filter = await FileTypeFilterPreferences.load();
    if (!mounted) return;
    setState(() => _fileTypeFilter = filter);
  }

  Future<void> _setFileTypeFilter(FileTypeFilter filter) async {
    if (filter == _fileTypeFilter) return;
    setState(() {
      _fileTypeFilter = filter;
      _applyFilter();
    });
    await FileTypeFilterPreferences.save(filter);
  }

  String _fileTypeFilterLabel(FileTypeFilter filter) {
    switch (filter) {
      case FileTypeFilter.raw:
        return _localizedText(
          en: 'RAW only', ru: 'Только RAW', uk: 'Лише RAW');
      case FileTypeFilter.jpg:
        return _localizedText(
          en: 'JPG only', ru: 'Только JPG', uk: 'Лише JPG');
      case FileTypeFilter.both:
        return 'RAW + JPG';
    }
  }

  String _localizedText({
    required String en,
    required String ru,
    required String uk,
  }) {
    switch (Localizations.localeOf(context).languageCode) {
      case 'ru':
        return ru;
      case 'uk':
        return uk;
      default:
        return en;
    }
  }

  Future<void> _checkForAppUpdate() async {
    final release = await AppUpdateService.checkForUpdate();
    if (release == null || !mounted) return;
    final install = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: kBackgroundColor,
        title: Text(_localizedText(
          en: 'Update available',
          ru: 'Доступно обновление',
          uk: 'Доступне оновлення',
        )),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520, maxHeight: 420),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_localizedText(
                  en: 'Camera WiFi Manager ${release.version} is available.',
                  ru: 'Доступна версия Camera WiFi Manager ${release.version}.',
                  uk: 'Доступна версія Camera WiFi Manager ${release.version}.',
                )),
                if (release.releaseNotes.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Text(
                    _localizedText(
                      en: "What's new",
                      ru: 'Что нового',
                      uk: 'Що нового',
                    ),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SelectableText(
                    release.releaseNotes,
                    style: const TextStyle(fontSize: 13, height: 1.35),
                  ),
                ],
                const SizedBox(height: 16),
                Text(
                  _localizedText(
                    en: 'Download this update in the background?',
                    ru: 'Скачать это обновление в фоне?',
                    uk: 'Завантажити це оновлення у фоні?',
                  ),
                  style: TextStyle(color: Colors.grey[400], fontSize: 13),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(_localizedText(
              en: 'Later', ru: 'Позже', uk: 'Пізніше')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(_localizedText(
              en: 'Update', ru: 'Обновить', uk: 'Оновити')),
          ),
        ],
      ),
    );
    if (install == true && mounted) await _beginUpdate(release);
  }

  Future<void> _beginUpdate(AppReleaseInfo release) async {
    final allowed = await AppUpdateService.canInstallUnknownApps();
    if (!mounted) return;
    if (!allowed) {
      _pendingUpdateAfterPermission = release;
      _showSnack(_localizedText(
        en: 'Allow Camera WiFi Manager to install updates, then return to the app.',
        ru: 'Разрешите Camera WiFi Manager устанавливать обновления и вернитесь в приложение.',
        uk: 'Дозвольте Camera WiFi Manager встановлювати оновлення та поверніться до застосунку.',
      ));
      await AppUpdateService.openInstallSettings();
      return;
    }
    final notifications = await Permission.notification.request();
    if (!notifications.isGranted && mounted) {
      _showSnack(_localizedText(
        en: 'Notifications are off. Download progress and the Install button will remain visible in Camera WiFi Manager.',
        ru: 'Уведомления отключены. Прогресс и кнопка установки будут видны прямо в Camera WiFi Manager.',
        uk: 'Сповіщення вимкнені. Прогрес і кнопка встановлення будуть видимі прямо в Camera WiFi Manager.',
      ));
    }
    await AppUpdateService.startUpdateDownload(release);
    if (!mounted) return;
    _pendingUpdateAfterPermission = null;
    await _refreshAppUpdateStatus();
    _startAppUpdateMonitor();
    _showSnack(_localizedText(
      en: 'Update download started. Camera auto-connect is paused until it finishes.',
      ru: 'Скачивание обновления началось. Автоподключение к камере приостановлено до завершения.',
      uk: 'Завантаження оновлення почалося. Автопідключення до камери призупинено до завершення.',
    ));
  }

  Future<void> _resumePendingUpdate() async {
    final release = _pendingUpdateAfterPermission;
    if (release == null || !AppUpdateService.supportsExternalUpdates) return;
    if (await AppUpdateService.canInstallUnknownApps()) {
      await _beginUpdate(release);
    }
  }

  void _startAppUpdateMonitor() {
    _appUpdatePollTimer?.cancel();
    _appUpdatePollTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      unawaited(_refreshAppUpdateStatus(openInstallerWhenReady: true));
    });
  }

  Future<void> _refreshAppUpdateStatus({bool openInstallerWhenReady = false}) async {
    final status = await AppUpdateService.getUpdateDownloadStatus();
    if (!mounted) return;

    setState(() {
      _appUpdateStatus = status.isIdle ? null : status;
    });

    if (status.isActive) return;
    _appUpdatePollTimer?.cancel();
    _appUpdatePollTimer = null;

    if (status.isReady && openInstallerWhenReady) {
      await _openDownloadedUpdateInstaller();
    }
  }

  Future<void> _resumeAppUpdateMonitor() async {
    final status = await AppUpdateService.getUpdateDownloadStatus();
    if (!mounted || status.isIdle) return;
    setState(() => _appUpdateStatus = status);
    if (status.isActive) {
      _startAppUpdateMonitor();
    } else if (status.isReady) {
      await _openDownloadedUpdateInstaller();
    }
  }

  Future<void> _openDownloadedUpdateInstaller() async {
    if (_updateInstallIntentOpened) return;
    _updateInstallIntentOpened = true;
    final opened = await AppUpdateService.installDownloadedUpdate();
    if (!opened && mounted) {
      _updateInstallIntentOpened = false;
      _showSnack(_localizedText(
        en: 'The installer could not be opened. Use the Install button to try again.',
        ru: 'Не удалось открыть установщик. Нажмите кнопку «Установить», чтобы повторить.',
        uk: 'Не вдалося відкрити інсталятор. Натисніть «Встановити», щоб повторити.',
      ));
    }
  }

  Future<void> _cancelAppUpdateAndConnect() async {
    _appUpdatePollTimer?.cancel();
    _appUpdatePollTimer = null;
    await AppUpdateService.cancelUpdateDownload();
    if (!mounted) return;
    setState(() {
      _appUpdateStatus = null;
      _updateInstallIntentOpened = false;
    });
    unawaited(_initLoad());
  }

  Future<void> _retryAppUpdate() async {
    await AppUpdateService.cancelUpdateDownload();
    if (!mounted) return;
    setState(() {
      _appUpdateStatus = null;
      _updateInstallIntentOpened = false;
    });
    await _checkForAppUpdate();
    await _refreshAppUpdateStatus();
    if (_appUpdateStatus?.isActive == true) {
      _startAppUpdateMonitor();
    }
  }

  void _startBackgroundDownloadMonitor() {
    _downloadPollTimer?.cancel();
    _downloadPollTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      unawaited(_pollBackgroundDownload());
    });
  }

  Future<void> _pollBackgroundDownload() async {
    await _refreshDownloadedHistory();
    final running = await BackgroundDownloadService.isRunning();
    if (!running) {
      _downloadPollTimer?.cancel();
      _downloadPollTimer = null;
      if (mounted) {
        _showSnack(_localizedText(
          en: 'Background download finished.',
          ru: 'Фоновое скачивание завершено.',
          uk: 'Фонове завантаження завершено.',
        ));
      }
    }
  }

  Future<void> _resumeBackgroundMonitor() async {
    if (!BackgroundDownloadService.isSupported) return;
    if (await BackgroundDownloadService.isRunning()) {
      _startBackgroundDownloadMonitor();
    }
  }

  Future<void> _initLoad() async {
    setState(() {
      _loading = true;
      _error = null;
      _statusMessage = AppStrings.checkingCamera;
    });

    final alreadyConnected = await _api.testConnection(
      timeout: const Duration(milliseconds: kCameraConnectTimeoutMs),
    );
    if (!mounted) return;
    if (alreadyConnected) {
      unawaited(_loadFiles(skipConnectionTest: true));
      return;
    }

    if (_isMobilePlatform()) {
      final history = await ConnectionHistory.load();
      if (history.isNotEmpty) {
        final last = history.first;
        final name = last.cameraName.isNotEmpty ? last.cameraName : last.ssid;
        setState(() => _statusMessage = '${AppStrings.connectingTo} $name...');
        try {
          await _ensureAndroidWifiPermission();
          final wifiOk = await WiFiForIoTPlugin.connect(
            last.ssid,
            password: last.password,
            security: last.security == 'NONE'
                ? NetworkSecurity.NONE
                : last.security == 'WEP'
                    ? NetworkSecurity.WEP
                    : NetworkSecurity.WPA,
            joinOnce: false,
            withInternet: false,
          );
          if (wifiOk && mounted) {
            setState(() => _statusMessage = AppStrings.wifiConnected);
            await WiFiForIoTPlugin.forceWifiUsage(true);
            await ConnectionHistory.save(SavedConnection(
              ssid: last.ssid,
              password: last.password,
              security: last.security,
              cameraName: last.cameraName,
              btName: last.btName,
              btPasscode: last.btPasscode,
              lastConnected: DateTime.now(),
            ));
            if (mounted) {
              unawaited(_loadFiles());
              return;
            }
          } else if (mounted) {
            setState(() => _statusMessage = AppStrings.wifiFailed);
          }
        } catch (e, st) {
          AppLogger.warning('auto-connect attempt failed',
              name: 'home_screen', error: e, stackTrace: st);
        }
      }
    }

    if (mounted) {
      setState(() {
        _loading = false;
        _error = AppStrings.cannotConnect;
      });
    }
  }

  Future<void> _loadFiles({bool skipConnectionTest = false}) async {
    _loadGeneration++;
    final generation = _loadGeneration;

    setState(() {
      _loading = true;
      _error = null;
      _allFiles = [];
      _filteredFiles = [];
      _totalBytes = 0;
    });
    _batchFlushTimer?.cancel();
    _pendingBatch.clear();
    ThumbnailManager.instance.clear();

    try {
      bool ok = skipConnectionTest;
      if (!skipConnectionTest) {
        if (mounted) {
          setState(() => _statusMessage = AppStrings.connectingTo);
        }
        for (int attempt = 0; attempt < 3; attempt++) {
          ok = await _api.testConnection();
          if (ok || !mounted || generation != _loadGeneration) break;
          if (mounted) {
            setState(() =>
                _statusMessage = '${AppStrings.retrying} (${attempt + 1}/3)');
          }
          if (attempt < 2) {
            await Future.delayed(const Duration(seconds: 1));
          }
        }
      }
      if (!mounted || generation != _loadGeneration) return;
      setState(() => _connected = ok);
      if (!ok) {
        setState(() => _error = AppStrings.cannotConnect);
        return;
      }

      if (mounted) {
        setState(() => _statusMessage = AppStrings.loadingCameraInfo);
      }
      try {
        final info = await _api.getCameraInfo();
        if (mounted && generation == _loadGeneration) {
          final model = info['model'] ?? 'Olympus Camera';
          setState(() => _cameraModel = model);
          final history = await ConnectionHistory.load();
          if (history.isNotEmpty) {
            final latest = history.first;
            if (latest.cameraName != model) {
              await ConnectionHistory.save(SavedConnection(
                ssid: latest.ssid,
                password: latest.password,
                security: latest.security,
                cameraName: model,
                btName: latest.btName,
                btPasscode: latest.btPasscode,
                lastConnected: latest.lastConnected,
              ));
            }
          }
        }
      } catch (e) {
        AppLogger.debug('getCameraInfo failed (non-fatal): $e',
            name: 'home_screen');
      }

      if (mounted) {
        setState(() => _statusMessage = AppStrings.loadingFileList);
      }
      final files = await _api.listAllFiles(
        onBatch: (batch) {
          if (!mounted || generation != _loadGeneration) return;
          _pendingBatch.addAll(batch);
          _batchFlushTimer ??=
              Timer(const Duration(milliseconds: kBatchFlushMs), () {
            _batchFlushTimer = null;
            if (!mounted || generation != _loadGeneration) {
              _pendingBatch.clear();
              return;
            }
            final toApply = List<CameraFile>.from(_pendingBatch);
            _pendingBatch.clear();
            setState(() {
              _allFiles.addAll(toApply);
              for (final f in toApply) {
                _totalBytes += f.size;
              }
              _applyFilter();
            });
          });
        },
      );

      if (!mounted || generation != _loadGeneration) return;
      _batchFlushTimer?.cancel();
      _batchFlushTimer = null;
      _pendingBatch.clear();

      setState(() {
        _allFiles = files;
        _totalBytes = files.fold<int>(0, (s, f) => s + f.size);
        _applyFilter();
      });
    } catch (e) {
      if (!mounted || generation != _loadGeneration) return;
      setState(() => _error = e.toString());
    } finally {
      if (mounted && generation == _loadGeneration) {
        setState(() => _loading = false);
      }
    }
  }

  void _applyFilter() {
    List<CameraFile> files;
    if (_filterDate != null) {
      files = CameraApi.filterByDate(_allFiles, _filterDate!);
    } else if (_filterFrom != null || _filterTo != null) {
      files = CameraApi.filterByDateRange(_allFiles, _filterFrom, _filterTo);
    } else {
      files = List.from(_allFiles);
    }
    files = files
        .where((f) => fileMatchesTypeFilter(f.filename, _fileTypeFilter))
        .toList();
    _filteredFiles = files;
  }

  void _toggleSelect(CameraFile file) {
    if (!_selectionMode) return;
    setState(() {
      if (_selectedPaths.contains(file.fullPath)) {
        _selectedPaths.remove(file.fullPath);
      } else {
        _selectedPaths.add(file.fullPath);
      }
    });
  }

  void _enterSelectionMode(CameraFile file) {
    setState(() {
      _selectionMode = true;
      _selectedPaths.clear();
      _selectedPaths.add(file.fullPath);
    });
  }

  void _exitSelectionMode() {
    setState(() {
      _selectionMode = false;
      _selectedPaths.clear();
    });
  }

  void _selectAll() {
    setState(() {
      _selectedPaths.clear();
      for (final f in _filteredFiles) {
        _selectedPaths.add(f.fullPath);
      }
    });
  }

  void _deselectAll() {
    setState(() => _selectedPaths.clear());
  }

  void _selectDownloaded() {
    final downloadedPaths = _filteredFiles
        .where((file) => _downloadedKeys.contains(file.downloadHistoryKey))
        .map((file) => file.fullPath)
        .toSet();

    setState(() {
      _selectedPaths
        ..clear()
        ..addAll(downloadedPaths);
    });

    if (downloadedPaths.isEmpty) {
      _showSnack(_localizedText(
        en: 'No downloaded files in the current view.',
        ru: 'В текущем списке нет скачанных файлов.',
        uk: 'У поточному списку немає завантажених файлів.',
      ));
    }
  }

  void _selectByDates() {
    final selectedDates = <String>{};
    for (final f in _filteredFiles) {
      if (_selectedPaths.contains(f.fullPath)) {
        selectedDates.add(f.dateStr);
      }
    }
    if (selectedDates.isEmpty) return;
    setState(() {
      for (final f in _filteredFiles) {
        if (selectedDates.contains(f.dateStr)) {
          _selectedPaths.add(f.fullPath);
        }
      }
    });
  }

  bool _isMobilePlatform() {
    if (kIsWeb) return false;
    return defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS;
  }

  Future<void> _ensureAndroidWifiPermission() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;

    final nearby = await Permission.nearbyWifiDevices.request();
    if (nearby.isGranted) return;

    final legacyLocation = await Permission.location.request();
    if (!legacyLocation.isGranted) {
      throw StateError('Nearby WiFi permission was not granted');
    }
  }

  Future<void> _connectFromSaved(SavedConnection conn) async {
    if (_isMobilePlatform()) {
      setState(() {
        _loading = true;
        _error = null;
      });
      try {
        await _ensureAndroidWifiPermission();
        final connected = await WiFiForIoTPlugin.connect(
          conn.ssid,
          password: conn.password,
          security: conn.security == 'NONE'
              ? NetworkSecurity.NONE
              : conn.security == 'WEP'
                  ? NetworkSecurity.WEP
                  : NetworkSecurity.WPA,
          joinOnce: false,
          withInternet: false,
        );
        if (connected) {
          await WiFiForIoTPlugin.forceWifiUsage(true);
          await ConnectionHistory.save(SavedConnection(
            ssid: conn.ssid,
            password: conn.password,
            security: conn.security,
            cameraName: conn.cameraName,
            btName: conn.btName,
            btPasscode: conn.btPasscode,
            lastConnected: DateTime.now(),
          ));
          if (mounted) unawaited(_loadFiles());
        } else if (mounted) {
          setState(() {
            _loading = false;
            _error = 'Failed to connect to ${conn.ssid}';
          });
        }
      } catch (e, st) {
        AppLogger.warning('connectFromSaved failed',
            name: 'home_screen', error: e, stackTrace: st);
        if (mounted) {
          setState(() {
            _loading = false;
            _error = 'Connection error: $e';
          });
        }
      }
    } else {
      unawaited(_loadFiles());
    }
  }

  void _openDebugInfo() {
    final rootHandler = widget.onOpenDiagnostics;
    if (rootHandler != null) {
      rootHandler();
      return;
    }
    unawaited(
      Navigator.of(context).push<void>(
        MaterialPageRoute<void>(builder: (_) => const DebugInfoScreen()),
      ),
    );
  }

  Future<void> _showAbout() async {
    final installedVersion = await AppUpdateService.getInstalledVersion();
    if (!mounted) return;
    final disclaimer = AppLocalizations.of(context)?.trademarkDisclaimer ??
        'Olympus and OM System are trademarks of their respective owners. '
            'This is an unofficial app, not affiliated with or endorsed by '
            'OM Digital Solutions.';
    final changelog = _localizedText(
      en: '• New graphite camera-shell UI with coral actions, no purple tones\n'
          '• Compact toolbar, adaptive gallery and restyled dialogs\n'
          '• Download requests in full-screen preview are queued in FIFO order\n'
          '• Swiping or leaving preview no longer cancels queued downloads\n'
          '• Repeated Download taps do not duplicate an in-progress file\n'
          '• Overall progress shows completed/total, remaining and current file\n'
          '• Queue progress and failures remain visible in the main gallery\n'
          '• Failed downloads can be retried without stopping later files\n'
          '• Android plays one default notification sound when the queue ends\n'
          '• Progress is per completed file; force-closing the app stops the queue',
      ru: '• Новый графитовый интерфейс с коралловыми кнопками, без фиолетового\n'
          '• Компактная панель, адаптивная галерея и новые диалоги\n'
          '• Загрузки из просмотра идут по очереди, в порядке нажатий\n'
          '• Перелистывание и выход из просмотра не отменяют очередь\n'
          '• Повторное нажатие Download не создаёт дубликат задания\n'
          '• Общий прогресс: скачано/всего, осталось и текущий файл\n'
          '• Прогресс и ошибки видны также в основной галерее\n'
          '• Ошибочный файл можно повторить, остальные продолжат скачиваться\n'
          '• Android подаёт один системный звук после завершения очереди\n'
          '• Прогресс по файлам; принудительное закрытие прерывает очередь',
      uk: '• Новий графітовий інтерфейс із кораловими кнопками, без фіолетового\n'
          '• Компактна панель, адаптивна галерея й оновлені діалоги\n'
          '• Завантаження з перегляду йдуть у черзі в порядку натискань\n'
          '• Гортання та вихід із перегляду не скасовують чергу\n'
          '• Повторне натискання Download не дублює завдання\n'
          '• Загальний прогрес: завершено/всього, залишилось і поточний файл\n'
          '• Прогрес і помилки видно також в основній галереї\n'
          '• Невдалий файл можна повторити, решта завантажуються далі\n'
          '• Android відтворює один системний звук після завершення черги\n'
          '• Прогрес за файлами; примусове закриття перериває чергу',
    );
    showAboutDialog(
      context: context,
      applicationName: appName,
      applicationVersion: installedVersion.display,
      applicationIcon:
          const Icon(Icons.camera_alt, size: 48, color: OlympusPalette.coral),
      children: [
        const SizedBox(height: 8),
        const Text('WiFi Camera Manager for Olympus/OM System cameras.'),
        const SizedBox(height: 16),
        Text(
          'Changelog v${installedVersion.versionName}:',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
        const SizedBox(height: 8),
        Text(changelog, style: const TextStyle(fontSize: 13)),
        const SizedBox(height: 16),
        GestureDetector(
          onTap: () => launchUrl(
            Uri.parse('https://dpolarov.github.io/olympus-view-and-delete/'),
            mode: LaunchMode.externalApplication,
          ),
          child: const Text(
            'dpolarov.github.io/olympus-view-and-delete',
            style: TextStyle(
              color: OlympusPalette.coral,
              decoration: TextDecoration.underline,
              decorationColor: OlympusPalette.coral,
              fontSize: 13,
            ),
          ),
        ),
        const SizedBox(height: 8),
        TextButton.icon(
          onPressed: () => launchUrl(
            Uri.parse(
              'https://dpolarov.github.io/olympus-view-and-delete/privacy.html',
            ),
            mode: LaunchMode.externalApplication,
          ),
          icon: const Icon(Icons.privacy_tip_outlined, size: 18),
          label: const Text('Privacy Policy'),
        ),
        const SizedBox(height: 8),
        TextButton.icon(
          onPressed: () {
            Navigator.of(context, rootNavigator: true).pop();
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) _openDebugInfo();
            });
          },
          icon: const Icon(Icons.bug_report_outlined, size: 18),
          label: const Text('Debug information'),
        ),
        const SizedBox(height: 8),
        const Divider(height: 1),
        const SizedBox(height: 12),
        Text(
          disclaimer,
          style: const TextStyle(fontSize: 11, color: Colors.white60),
        ),
      ],
    );
  }

  String _localeLabel(Locale? locale) {
    switch (locale?.languageCode) {
      case 'en':
        return 'English';
      case 'ru':
        return 'Русский';
      case 'uk':
        return 'Українська';
      default:
        return 'System';
    }
  }

  Future<void> _openQrScanner() async {
    final connected = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const QrScanScreen()),
    );
    if (connected == true && mounted) {
      unawaited(_loadFiles());
    }
  }

  void _clearFilter() {
    setState(() {
      _filterDate = null;
      _filterFrom = null;
      _filterTo = null;
      _applyFilter();
    });
  }

  void _showDateFilter() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: OlympusPalette.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => DateFilterSheet(
        files: _allFiles,
        selectedDate: _filterDate,
        dateFrom: _filterFrom,
        dateTo: _filterTo,
        onDateSelected: (date) {
          Navigator.pop(ctx);
          setState(() {
            _filterDate = date;
            _filterFrom = null;
            _filterTo = null;
            _applyFilter();
            _exitSelectionMode();
          });
        },
        onRangeSelected: (from, to) {
          Navigator.pop(ctx);
          setState(() {
            _filterDate = null;
            _filterFrom = from;
            _filterTo = to;
            _applyFilter();
            _exitSelectionMode();
          });
        },
        onClear: () {
          Navigator.pop(ctx);
          _clearFilter();
        },
      ),
    );
  }

  void _showSnack(String message, {Duration? duration}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: duration ?? const Duration(seconds: 4),
      ),
    );
  }

  Future<bool> _confirm({
    required String title,
    required String message,
    required String confirmLabel,
    required Color confirmColor,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: kBackgroundColor,
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(AppStrings.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: confirmColor),
            child: Text(confirmLabel),
          ),
        ],
      ),
    );
    return confirmed == true;
  }

  Future<void> _handleDownload() async {
    final toDownload = _filteredFiles
        .where((f) => _selectedPaths.contains(f.fullPath))
        .toList();

    if (toDownload.isEmpty) {
      _showSnack(AppStrings.downloadFirst);
      return;
    }

    final totalSize = toDownload.fold<int>(0, (sum, f) => sum + f.size);
    final sizeStr = CameraFile.formatSize(totalSize);

    final confirmed = await _confirm(
      title: AppStrings.downloadFiles,
      message:
          '${AppStrings.downloadFiles} ${toDownload.length} file(s) ($sizeStr)?',
      confirmLabel: AppStrings.download,
      confirmColor: kAccentColor,
    );

    if (!confirmed || !mounted) return;

    if (PreviewDownloadQueue.instance.isBusy ||
        await BackgroundDownloadService.isRunning()) {
      if (mounted) _showSnack('Wait for the current download to finish.');
      return;
    }
    if (!mounted) return;

    if (BackgroundDownloadService.isSupported) {
      final background = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: kBackgroundColor,
          title: Text(_localizedText(
            en: 'Download mode',
            ru: 'Режим скачивания',
            uk: 'Режим завантаження',
          )),
          content: Text(_localizedText(
            en: 'Background mode keeps downloading if you switch to another app or turn the screen off.',
            ru: 'Фоновый режим продолжит скачивание, если открыть другое приложение или выключить экран.',
            uk: 'Фоновий режим продовжить завантаження, якщо відкрити інший застосунок або вимкнути екран.',
          )),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text(AppStrings.cancel),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(_localizedText(
                en: 'On screen', ru: 'На экране', uk: 'На екрані')),
            ),
            FilledButton.icon(
              onPressed: () => Navigator.pop(ctx, true),
              icon: const Icon(Icons.downloading),
              label: Text(_localizedText(
                en: 'Background', ru: 'В фоне', uk: 'У фоні')),
            ),
          ],
        ),
      );
      if (!mounted || background == null) return;
      if (background) {
        await Permission.notification.request();
        try {
          await BackgroundDownloadService.start(toDownload);
        } on PlatformException catch (error) {
          if (error.code == 'storage_permission_required') {
            final storage = await Permission.storage.request();
            if (!storage.isGranted) {
              if (mounted) _showSnack('Storage permission is required.');
              return;
            }
            await BackgroundDownloadService.start(toDownload);
          } else {
            if (mounted) {
              _showSnack(error.message ?? 'Could not start background download.');
            }
            return;
          }
        }
        if (!mounted) return;
        _exitSelectionMode();
        _showSnack(_localizedText(
          en: 'Background download started. Progress is shown in notifications.',
          ru: 'Фоновое скачивание запущено. Прогресс виден в уведомлении.',
          uk: 'Фонове завантаження запущено. Прогрес видно у сповіщенні.',
        ));
        _startBackgroundDownloadMonitor();
        return;
      }
    }

    final saveDirPath = await file_saver.getSaveDirectory();
    await file_saver.ensureDirectory(saveDirPath);
    if (!mounted) return;

    final result =
        await showDialog<({int success, int failed, List<String> savedPaths})>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => DownloadProgressDialog(
        api: _api,
        files: toDownload,
        saveDirPath: saveDirPath,
      ),
    );

    if (!mounted) return;
    _exitSelectionMode();

    if (result != null) {
      await _refreshDownloadedHistory();
      if (!mounted) return;
      _showSnack(
        'Downloaded: ${result.success}, Failed: ${result.failed}'
        '${kIsWeb ? '' : '\nSaved to: $saveDirPath'}',
      );
    }
  }

  Future<void> _handleDelete() async {
    final toDelete = _filteredFiles
        .where((f) => _selectedPaths.contains(f.fullPath))
        .toList();

    if (toDelete.isEmpty) {
      _showSnack(AppStrings.deleteFirst);
      return;
    }

    final totalSize = toDelete.fold<int>(0, (sum, f) => sum + f.size);
    final sizeStr = CameraFile.formatSize(totalSize);

    final confirmed = await _confirm(
      title: AppStrings.deleteFiles,
      message:
          '${AppStrings.deleteFiles} ${toDelete.length} file(s) ($sizeStr)?\n\nThis cannot be undone!',
      confirmLabel: AppStrings.delete,
      confirmColor: kErrorColor,
    );

    if (!confirmed || !mounted) return;

    if (PreviewDownloadQueue.instance.isBusy ||
        await BackgroundDownloadService.isRunning()) {
      if (mounted) _showSnack('Finish downloads before deleting camera files.');
      return;
    }
    if (!mounted) return;

    final result = await showDialog<({int success, int failed})>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => DeleteProgressDialog(
        api: _api,
        files: toDelete,
      ),
    );

    if (!mounted) return;
    _exitSelectionMode();

    if (result != null) {
      _showSnack('Deleted: ${result.success}, Failed: ${result.failed}');
      unawaited(_loadFiles());
    }
  }

  String _formatUpdateBytes(int value) {
    if (value <= 0) return '0 MB';
    return '${(value / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  Widget _buildAppUpdateScreen(AppUpdateDownloadStatus status) {
    final progress = status.progress;
    final percent = progress == null ? null : (progress * 100).round();

    String title;
    String message;
    IconData icon;
    if (status.isReady) {
      title = _localizedText(
        en: 'Update downloaded',
        ru: 'Обновление скачано',
        uk: 'Оновлення завантажено',
      );
      message = _localizedText(
        en: 'Camera WiFi Manager ${status.version} is ready to install.',
        ru: 'Camera WiFi Manager ${status.version} готов к установке.',
        uk: 'Camera WiFi Manager ${status.version} готовий до встановлення.',
      );
      icon = Icons.system_update_alt;
    } else if (status.isFailed) {
      title = _localizedText(
        en: 'Update download failed',
        ru: 'Ошибка скачивания обновления',
        uk: 'Помилка завантаження оновлення',
      );
      message = _localizedText(
        en: 'The APK could not be downloaded. Check the internet connection and retry.',
        ru: 'Не удалось скачать APK. Проверьте подключение к интернету и повторите.',
        uk: 'Не вдалося завантажити APK. Перевірте інтернет і повторіть.',
      );
      icon = Icons.error_outline;
    } else if (status.state == 'paused') {
      title = _localizedText(
        en: 'Update paused',
        ru: 'Обновление приостановлено',
        uk: 'Оновлення призупинено',
      );
      message = status.reason == 'waiting_for_network'
          ? _localizedText(
              en: 'Waiting for internet. Do not connect to the camera Wi-Fi until the APK finishes downloading.',
              ru: 'Ожидание интернета. Не подключайтесь к Wi‑Fi камеры, пока APK не будет скачан.',
              uk: 'Очікування інтернету. Не підключайтеся до Wi‑Fi камери, доки APK не завантажиться.',
            )
          : _localizedText(
              en: 'Android paused the download and will retry automatically.',
              ru: 'Android приостановил скачивание и автоматически попробует снова.',
              uk: 'Android призупинив завантаження та автоматично спробує знову.',
            );
      icon = Icons.wifi_off;
    } else {
      title = _localizedText(
        en: 'Downloading update',
        ru: 'Скачивание обновления',
        uk: 'Завантаження оновлення',
      );
      message = _localizedText(
        en: 'Keep an internet connection. Camera auto-connect is temporarily disabled.',
        ru: 'Оставьте подключение к интернету. Автоподключение к камере временно отключено.',
        uk: 'Залиште підключення до інтернету. Автопідключення до камери тимчасово вимкнено.',
      );
      icon = Icons.downloading;
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Camera WiFi Manager')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 64, color: kPrimaryColor),
                const SizedBox(height: 20),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 12),
                Text(message, textAlign: TextAlign.center),
                const SizedBox(height: 24),
                if (status.isActive) ...[
                  LinearProgressIndicator(value: progress),
                  const SizedBox(height: 10),
                  Text(
                    status.totalBytes > 0
                        ? '${_formatUpdateBytes(status.downloadedBytes)} / ${_formatUpdateBytes(status.totalBytes)}${percent == null ? '' : '  ($percent%)'}'
                        : _localizedText(
                            en: 'Preparing download…',
                            ru: 'Подготовка скачивания…',
                            uk: 'Підготовка завантаження…',
                          ),
                    style: TextStyle(color: Colors.grey[400]),
                  ),
                ],
                const SizedBox(height: 28),
                if (status.isReady)
                  FilledButton.icon(
                    onPressed: () {
                      _updateInstallIntentOpened = false;
                      unawaited(_openDownloadedUpdateInstaller());
                    },
                    icon: const Icon(Icons.install_mobile),
                    label: Text(_localizedText(
                      en: 'Install ${status.version}',
                      ru: 'Установить ${status.version}',
                      uk: 'Встановити ${status.version}',
                    )),
                  ),
                if (status.isFailed)
                  FilledButton.icon(
                    onPressed: _retryAppUpdate,
                    icon: const Icon(Icons.refresh),
                    label: Text(_localizedText(
                      en: 'Retry', ru: 'Повторить', uk: 'Повторити')),
                  ),
                if (!status.isReady) ...[
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: _cancelAppUpdateAndConnect,
                    child: Text(_localizedText(
                      en: 'Cancel update and connect to camera',
                      ru: 'Отменить обновление и подключиться к камере',
                      uk: 'Скасувати оновлення і підключитися до камери',
                    )),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _onToolbarAction(String action) {
    switch (action) {
      case 'select_all':
        _selectAll();
        return;
      case 'deselect_all':
        _deselectAll();
        return;
      case 'select_downloaded':
        _selectDownloaded();
        return;
      case 'select_dates':
        _selectByDates();
        return;
      case 'grid':
        setState(() => _gridView = !_gridView);
        return;
      case 'refresh':
        unawaited(_loadFiles());
        return;
      case 'filter_raw':
        unawaited(_setFileTypeFilter(FileTypeFilter.raw));
        return;
      case 'filter_jpg':
        unawaited(_setFileTypeFilter(FileTypeFilter.jpg));
        return;
      case 'filter_both':
        unawaited(_setFileTypeFilter(FileTypeFilter.both));
        return;
      case 'lang_system':
        unawaited(widget.localeController.setLocale(null));
        return;
      case 'lang_en':
        unawaited(widget.localeController.setLocale(const Locale('en')));
        return;
      case 'lang_ru':
        unawaited(widget.localeController.setLocale(const Locale('ru')));
        return;
      case 'lang_uk':
        unawaited(widget.localeController.setLocale(const Locale('uk')));
        return;
      case 'about':
        unawaited(_showAbout());
        return;
    }
  }

  List<PopupMenuEntry<String>> _toolbarMenuItems() {
    if (_selectionMode) {
      return [
        PopupMenuItem(
          value: 'select_all',
          child: Text(_localizedText(
            en: 'Select all', ru: 'Выделить всё', uk: 'Вибрати все')),
        ),
        PopupMenuItem(
          value: 'deselect_all',
          child: Text(_localizedText(
            en: 'Deselect all', ru: 'Снять выделение', uk: 'Зняти вибір')),
        ),
        PopupMenuItem(
          value: 'select_downloaded',
          child: Text(_localizedText(
            en: 'Select downloaded',
            ru: 'Выделить скачанные',
            uk: 'Вибрати завантажені')),
        ),
        PopupMenuItem(
          value: 'select_dates',
          child: Text(_localizedText(
            en: 'Select by dates',
            ru: 'Выделить по датам',
            uk: 'Вибрати за датами')),
        ),
      ];
    }

    final currentLocale = widget.localeController.value?.languageCode;
    return [
      PopupMenuItem(
        value: 'grid',
        child: Text(_gridView
            ? _localizedText(en: 'List view', ru: 'Список', uk: 'Список')
            : _localizedText(en: 'Grid view', ru: 'Сетка', uk: 'Сітка')),
      ),
      PopupMenuItem(
        value: 'refresh',
        child: Text(_localizedText(
          en: 'Refresh gallery', ru: 'Обновить галерею',
          uk: 'Оновити галерею')),
      ),
      const PopupMenuDivider(),
      CheckedPopupMenuItem(
        value: 'filter_jpg',
        checked: _fileTypeFilter == FileTypeFilter.jpg,
        child: Text(_fileTypeFilterLabel(FileTypeFilter.jpg)),
      ),
      CheckedPopupMenuItem(
        value: 'filter_raw',
        checked: _fileTypeFilter == FileTypeFilter.raw,
        child: Text(_fileTypeFilterLabel(FileTypeFilter.raw)),
      ),
      CheckedPopupMenuItem(
        value: 'filter_both',
        checked: _fileTypeFilter == FileTypeFilter.both,
        child: Text(_fileTypeFilterLabel(FileTypeFilter.both)),
      ),
      const PopupMenuDivider(),
      CheckedPopupMenuItem(
        value: 'lang_system',
        checked: currentLocale == null,
        child: Text(_localeLabel(null)),
      ),
      ...L10n.all.map((locale) => CheckedPopupMenuItem<String>(
        value: 'lang_${locale.languageCode}',
        checked: currentLocale == locale.languageCode,
        child: Text(_localeLabel(locale)),
      )),
      const PopupMenuDivider(),
      PopupMenuItem(
        value: 'about',
        child: Text(_localizedText(
          en: 'About Camera WiFi Manager',
          ru: 'О программе',
          uk: 'Про застосунок')),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final appUpdate = _appUpdateStatus;
    if (appUpdate != null && !appUpdate.isIdle) {
      return _buildAppUpdateScreen(appUpdate);
    }

    if (_loading && _allFiles.isEmpty) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(color: kPrimaryColor),
              const SizedBox(height: 16),
              Text(
                _statusMessage.isNotEmpty
                    ? _statusMessage
                    : AppStrings.connectingTo,
                style: TextStyle(color: Colors.grey[500]),
              ),
            ],
          ),
        ),
      );
    }

    if (_error != null && _allFiles.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Camera WiFi Manager')),
        body: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight,
                minWidth: constraints.maxWidth,
              ),
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const Icon(Icons.photo_camera_outlined,
                        size: 64, color: OlympusPalette.secondaryText),
                    const SizedBox(height: 16),
                    Text(
                      _error!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 16),
                    ),
                    const SizedBox(height: 32),
                    if (!kIsWeb) ...[
                      SizedBox(
                        width: 220,
                        child: ElevatedButton.icon(
                          onPressed: _openQrScanner,
                          icon: Icon(
                            _isMobilePlatform()
                                ? Icons.qr_code_scanner
                                : Icons.wifi,
                            color: OlympusPalette.onCoral,
                          ),
                          label: Text(
                            _isMobilePlatform()
                                ? AppStrings.scanQr
                                : AppStrings.connectWifi,
                            style: const TextStyle(
                              color: OlympusPalette.onCoral,
                              fontSize: 16,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: kPrimaryColor,
                            foregroundColor: OlympusPalette.onCoral,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    SizedBox(
                      width: 220,
                      child: OutlinedButton.icon(
                        onPressed: _initLoad,
                        icon: const Icon(Icons.refresh),
                        label: const Text(AppStrings.retryConnection),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          side: BorderSide(color: Colors.grey[600]!),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: () => Navigator.of(context).push<void>(
                        MaterialPageRoute<void>(
                          builder: (_) => const DemoGalleryScreen(),
                        ),
                      ),
                      icon: const Icon(Icons.photo_library_outlined),
                      label: Text(_localizedText(
                        en: 'Try demo mode',
                        ru: 'Демонстрационный режим',
                        uk: 'Демонстраційний режим',
                      )),
                    ),
                    FutureBuilder<List<SavedConnection>>(
                      future: ConnectionHistory.load(),
                      builder: (context, snapshot) {
                        final connections = snapshot.data ?? [];
                        if (connections.isEmpty) {
                          return const SizedBox.shrink();
                        }
                        return Column(
                          children: [
                            const SizedBox(height: 32),
                            const Divider(color: kBorderColor),
                            const SizedBox(height: 16),
                            const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.history,
                                    color: kPrimaryColor, size: 18),
                                SizedBox(width: 8),
                                Text(
                                  AppStrings.savedCameras,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            ...connections.map((conn) => GestureDetector(
                                  onTap: () => _connectFromSaved(conn),
                                  child: Container(
                                    width: double.infinity,
                                    margin: const EdgeInsets.only(bottom: 8),
                                    padding: const EdgeInsets.all(14),
                                    decoration: BoxDecoration(
                                      color: kBackgroundColor,
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(color: kBorderColor),
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(Icons.wifi,
                                            color: kAccentColor, size: 22),
                                        const SizedBox(width: 14),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                conn.cameraName.isNotEmpty
                                                    ? conn.cameraName
                                                    : conn.ssid,
                                                style: const TextStyle(
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                conn.cameraName.isNotEmpty
                                                    ? '${conn.ssid} · ${conn.lastConnectedStr}'
                                                    : conn.lastConnectedStr,
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color: Colors.grey[500],
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Icon(Icons.chevron_right,
                                            color: Colors.grey[600]),
                                      ],
                                    ),
                                  ),
                                )),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    final hasFilter =
        _filterDate != null || _filterFrom != null || _filterTo != null;
    final filterLabel = _filterDate != null
        ? 'Date: $_filterDate'
        : (_filterFrom != null && _filterTo != null)
            ? '${_filterFrom!.toString().substring(0, 10)} — ${_filterTo!.toString().substring(0, 10)}'
            : _filterFrom != null
                ? 'From: ${_filterFrom!.toString().substring(0, 10)}'
                : 'Filter by date';

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _selectionMode
              ? _localizedText(
                  en: '${_selectedPaths.length} selected',
                  ru: 'Выбрано: ${_selectedPaths.length}',
                  uk: 'Вибрано: ${_selectedPaths.length}')
              : (_cameraModel.isNotEmpty ? _cameraModel : 'Camera WiFi Manager'),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        leading: _selectionMode
            ? IconButton(
                icon: const Icon(Icons.close),
                tooltip: _localizedText(
                  en: 'Cancel selection',
                  ru: 'Отменить выделение',
                  uk: 'Скасувати вибір'),
                onPressed: _exitSelectionMode,
              )
            : null,
        actions: [
          if (_selectionMode) ...[
            IconButton(
              icon: const Icon(Icons.download_rounded),
              tooltip: _localizedText(
                en: 'Download selected',
                ru: 'Скачать выбранные',
                uk: 'Завантажити вибрані'),
              onPressed: _handleDownload,
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline_rounded,
                  color: OlympusPalette.danger),
              tooltip: _localizedText(
                en: 'Delete selected',
                ru: 'Удалить выбранные',
                uk: 'Видалити вибрані'),
              onPressed: _handleDelete,
            ),
          ] else
            IconButton(
              icon: const Icon(Icons.qr_code_scanner_rounded),
              tooltip: _localizedText(
                en: 'Connect to camera',
                ru: 'Подключиться к камере',
                uk: 'Підключитися до камери'),
              onPressed: kIsWeb ? null : _openQrScanner,
            ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert_rounded),
            tooltip: _localizedText(
              en: 'More actions', ru: 'Другие действия',
              uk: 'Інші дії'),
            onSelected: _onToolbarAction,
            itemBuilder: (_) => _toolbarMenuItems(),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        children: [
          const PreviewDownloadProgress(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: const BoxDecoration(
              color: OlympusPalette.surface,
              border: Border(
                bottom: BorderSide(color: OlympusPalette.border, width: 0.6),
              ),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _connected
                            ? OlympusPalette.success
                            : OlympusPalette.danger,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      _connected
                          ? _localizedText(
                              en: 'Connected', ru: 'Подключено',
                              uk: 'Підключено')
                          : _localizedText(
                              en: 'Disconnected', ru: 'Нет связи',
                              uk: 'Немає звʼязку'),
                      style: const TextStyle(
                        color: OlympusPalette.secondaryText,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (_allFiles.isNotEmpty) ...[
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _loading
                              ? '· ${_allFiles.length} …'
                              : '· ${_filteredFiles.length} files · '
                                  '${CameraFile.formatSize(_totalBytes)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.end,
                          style: const TextStyle(
                            color: OlympusPalette.mutedText, fontSize: 12),
                        ),
                      ),
                    ] else
                      const Spacer(),
                    if (_loading && _allFiles.isNotEmpty) ...[
                      const SizedBox(width: 10),
                      const SizedBox(
                        width: 12,
                        height: 12,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.calendar_month, size: 16),
                        label: Text(filterLabel,
                            style: const TextStyle(fontSize: 13)),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: hasFilter
                              ? OlympusPalette.coral
                              : OlympusPalette.secondaryText,
                          side: BorderSide(
                            color: hasFilter
                                ? OlympusPalette.coral
                                : OlympusPalette.border,
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                        ),
                        onPressed: _showDateFilter,
                      ),
                    ),
                    if (hasFilter) ...[
                      const SizedBox(width: 8),
                      IconButton(
                        icon: const Icon(Icons.close, size: 18),
                        style: IconButton.styleFrom(
                          backgroundColor: OlympusPalette.raised,
                        ),
                        onPressed: _clearFilter,
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: _filteredFiles.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('No files found',
                            style: TextStyle(color: Colors.grey[500])),
                        if (hasFilter)
                          TextButton(
                            onPressed: _clearFilter,
                            child: const Text('Clear filters'),
                          ),
                      ],
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: _loadFiles,
                    color: OlympusPalette.coral,
                    child: PhotoGrid(
                      files: _filteredFiles,
                      gridView: _gridView,
                      selectionMode: _selectionMode,
                      selectedPaths: _selectedPaths,
                      downloadedKeys: _downloadedKeys,
                      onTap: _toggleSelect,
                      onLongPress: _enterSelectionMode,
                      onPreview: (file, index) async {
                        final deleted = await Navigator.push<bool>(
                          context,
                          MaterialPageRoute(
                            builder: (_) => PhotoPreviewScreen(
                              file: file,
                              files: _filteredFiles,
                              initialIndex: index,
                            ),
                          ),
                        );
                        if (!mounted) return;
                        await _refreshDownloadedHistory();
                        if (deleted == true && mounted) {
                          unawaited(_loadFiles());
                        }
                      },
                    ),
                  ),
          ),
        ],
      ),
      bottomNavigationBar: !_selectionMode && _allFiles.isNotEmpty
          ? SafeArea(
              top: false,
              child: Container(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                decoration: const BoxDecoration(
                  color: OlympusPalette.surface,
                  border: Border(
                    top: BorderSide(
                      color: OlympusPalette.border, width: 0.6),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () {
                          setState(() {
                            _selectionMode = true;
                            _selectedPaths.clear();
                          });
                        },
                        icon: const Icon(Icons.checklist_rounded, size: 19),
                        label: Text(
                          _localizedText(
                            en: 'Select files',
                            ru: 'Выбрать файлы',
                            uk: 'Вибрати файли',
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          _selectAll();
                          setState(() => _selectionMode = true);
                        },
                        icon: const Icon(Icons.select_all_rounded, size: 19),
                        label: Text(
                          _localizedText(
                            en: 'Select all',
                            ru: 'Выбрать всё',
                            uk: 'Вибрати все',
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
          : null,
    );
  }
}
