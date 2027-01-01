import 'dart:async';

import 'package:flutter/foundation.dart'
    show kIsWeb, defaultTargetPlatform, TargetPlatform;
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:wifi_iot/wifi_iot.dart';

import '../constants.dart';
import '../l10n/app_localizations.dart';
import '../l10n/ble_labels.dart';
import '../l10n/l10n.dart';
import '../services/app_logger.dart';
import '../services/app_update_service.dart';
import '../services/background_download_service.dart';
import '../services/camera_api.dart';
import '../services/camera_ble_wake.dart';
import '../services/camera_wifi_connection.dart';
import '../services/connection_history.dart';
import '../services/debug_info_service.dart';
import '../services/download_history.dart';
import '../services/file_type_filter.dart';
import '../services/gallery_library.dart';
import '../services/locale_controller.dart';
import '../services/preview_download_queue.dart';
import '../services/thumbnail_manager.dart';
import '../theme/olympus_theme.dart';
import '../version.dart';
import '../widgets/date_filter_sheet.dart';
import '../widgets/delete_progress_dialog.dart';
import '../widgets/gallery_actions.dart';
import '../widgets/permission_explanation.dart';
import '../widgets/photo_grid.dart';
import '../widgets/preview_download_progress.dart';
import 'debug_info_screen.dart';
import 'demo_gallery_screen.dart';
import 'help_screen.dart';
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

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  final CameraApi _api = CameraApi();

  final _library = GalleryLibrary();
  final _wake = CameraBleWake();
  bool _changingCard = false;
  bool get _grouping => _library.group && !_library.shareOnly &&
      _fileTypeFilter == FileTypeFilter.both;

  List<CameraFile> _allFiles = [];
  List<CameraFile> _filteredFiles = [];
  bool _loading = false;
  bool _connected = false;
  String Function(BuildContext)? _error;
  String _cameraModel = '';
  String Function(BuildContext)? _statusMessage;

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
  Timer? _cameraLinkTimer;
  bool _checkingCameraLink = false;
  String? _galleryIdentity;
  bool _hasCompleteGallery = false;
  bool _pausedForLostLink = false;
  AppReleaseInfo? _pendingUpdateAfterPermission;
  Timer? _appUpdatePollTimer;
  AppUpdateDownloadStatus? _appUpdateStatus;
  bool _updateInstallIntentOpened = false;

  @override
  void initState() {
    super.initState();
    _api.networkIdentity = _verifiedGalleryIdentity;
    WidgetsBinding.instance.addObserver(this);
    PreviewDownloadQueue.instance.addListener(_onPreviewDownloadsChanged);
    BackgroundDownloadService.historyRevision.addListener(
      _onNativeDownloadsChanged,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_startApp());
    });
  }

  @override
  void dispose() {
    unawaited(_wake.cancel());
    WidgetsBinding.instance.removeObserver(this);
    PreviewDownloadQueue.instance.removeListener(_onPreviewDownloadsChanged);
    BackgroundDownloadService.historyRevision.removeListener(
      _onNativeDownloadsChanged,
    );
    _downloadPollTimer?.cancel();
    _cameraLinkTimer?.cancel();
    _releaseLostLinkPause();
    _appUpdatePollTimer?.cancel();
    _batchFlushTimer?.cancel();
    _api.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _startCameraLinkMonitor();
      unawaited(_checkCameraLink());
      unawaited(_refreshDownloadedHistory());
      unawaited(_resumePendingUpdate());
      unawaited(_resumeAppUpdateMonitor());
      unawaited(_resumeBackgroundMonitor());
    } else if (state == AppLifecycleState.hidden ||
        state == AppLifecycleState.paused) {
      _cameraLinkTimer?.cancel();
      _cameraLinkTimer = null;
    }
  }

  void _startCameraLinkMonitor() {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android ||
        !usesPhysicalCameraEndpoint) {
      return;
    }
    _cameraLinkTimer ??= Timer.periodic(const Duration(seconds: 2), (_) {
      unawaited(_checkCameraLink());
    });
  }

  Future<void> _checkCameraLink() async {
    if (!mounted || !_connected || _loading || _checkingCameraLink ||
        kIsWeb || defaultTargetPlatform != TargetPlatform.android ||
        !usesPhysicalCameraEndpoint) {
      return;
    }
    _checkingCameraLink = true;
    final generation = _loadGeneration;
    try {
      final available = await CameraWifiConnection.isCameraLinkAvailable();
      if (available == false && mounted && !_loading && generation == _loadGeneration) {
        ThumbnailManager.instance.recordDiagnostic('camera link lost');
        if (!_pausedForLostLink) {
          _pausedForLostLink = true;
          ThumbnailManager.instance.pauseNetwork(reason: 'lost camera link');
        }
        setState(() {
          _connected = false;
          _error = (ctx) => ctx.l10n.cannotConnect;
        });
      }
    } finally {
      _checkingCameraLink = false;
    }
  }

  Future<void> _startApp() async {
    await _loadFileTypeFilter();
    if (!mounted) return;
    await _refreshDownloadedHistory();

    final existingUpdate = await AppUpdateService.getUpdateDownloadStatus();
    if (existingUpdate.isActive ||
        existingUpdate.isReady ||
        existingUpdate.isFailed) {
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
    if (startedUpdate.isActive ||
        startedUpdate.isReady ||
        startedUpdate.isFailed) {
      if (!mounted) return;
      setState(() => _appUpdateStatus = startedUpdate);
      if (startedUpdate.isActive) _startAppUpdateMonitor();
      if (startedUpdate.isReady) {
        unawaited(_openDownloadedUpdateInstaller());
      }
      return;
    }

    if (mounted) unawaited(_initLoad(userInitiated: false));
  }

  void _onPreviewDownloadsChanged() {
    if (!mounted) return;
    setState(() {
      _downloadedKeys.addAll(PreviewDownloadQueue.instance.completedKeys);
    });
  }

  void _onNativeDownloadsChanged() {
    unawaited(_refreshDownloadedHistory());
  }

  Future<void> _refreshDownloadedHistory() async {
    final keys = await DownloadHistory.load();
    if (!mounted) return;
    setState(
      () => _downloadedKeys = {
        ...keys,
        ...PreviewDownloadQueue.instance.completedKeys,
      },
    );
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
        return context.l10n.rawOnly;
      case FileTypeFilter.jpg:
        return context.l10n.jpgOnly;
      case FileTypeFilter.both:
        return 'RAW + JPG';
    }
  }

  Future<void> _checkForAppUpdate() async {
    final release = await AppUpdateService.checkForUpdate();
    if (release == null || !mounted) return;
    final install = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: kBackgroundColor,
        title: Text(context.l10n.updateAvailable),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520, maxHeight: 420),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.updateVersionAvailable(
                    release.version.toString(),
                  ),
                ),
                if (release.releaseNotes.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Text(
                    context.l10n.whatsNew,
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
                  context.l10n.downloadUpdateBackground,
                  style: TextStyle(color: Colors.grey[400], fontSize: 13),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(context.l10n.later),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(context.l10n.update),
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
      _showSnack(context.l10n.allowUpdateInstall);
      await AppUpdateService.openInstallSettings();
      return;
    }
    final notifications = await Permission.notification.request();
    if (!notifications.isGranted && mounted) {
      _showSnack(context.l10n.notificationsDisabled);
    }
    await AppUpdateService.startUpdateDownload(release);
    if (!mounted) return;
    _pendingUpdateAfterPermission = null;
    await _refreshAppUpdateStatus();
    if (!mounted) return;
    _startAppUpdateMonitor();
    _showSnack(context.l10n.updateStarted);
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

  Future<void> _refreshAppUpdateStatus({
    bool openInstallerWhenReady = false,
  }) async {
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
      _showSnack(context.l10n.installerUnavailable);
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
    unawaited(_initLoad(userInitiated: false));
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
      final status = await BackgroundDownloadService.status();
      if (mounted && status['recoverable'] != true) {
        _showSnack(context.l10n.backgroundDownloadFinished);
      }
    }
  }

  Future<void> _resumeBackgroundMonitor() async {
    if (!BackgroundDownloadService.isSupported) return;
    if (await BackgroundDownloadService.isRunning()) {
      _startBackgroundDownloadMonitor();
    }
  }

  void _releaseLostLinkPause() {
    if (!_pausedForLostLink) return;
    _pausedForLostLink = false;
    ThumbnailManager.instance.resumeNetwork(reason: 'lost camera link');
  }

  Future<String?> _verifiedGalleryIdentity() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return null;
    try {
      return await CameraWifiConnection.currentIdentity();
    } catch (_) {
      return null;
    }
  }

  Future<void> _finishConnection({required bool reuseGallery}) async {
    final identity = await _verifiedGalleryIdentity();
    if (!mounted) return;
    if (reuseGallery && _hasCompleteGallery && identity != null &&
        identity == _galleryIdentity && await _api.matchesSource(_api.source)) {
      if (!mounted) return;
      setState(() {
        _connected = true;
        _loading = false;
        _error = null;
      });
      _startCameraLinkMonitor();
      _releaseLostLinkPause();
      ThumbnailManager.instance.recordDiagnostic('same camera reconnected; gallery retained');
      CameraWifiConnection.galleryReachable();
      return;
    }
    if (mounted) await _loadFiles(skipConnectionTest: true);
  }

  Future<void> _initLoad({bool userInitiated = true}) async {
    final reuseGallery = !_connected && _hasCompleteGallery;
    setState(() {
      _loading = true;
      _connected = false;
      _error = null;
      _statusMessage = (ctx) => ctx.l10n.checkingCamera;
    });

    final alreadyConnected = await _api.testConnection(
      timeout: const Duration(milliseconds: kCameraConnectTimeoutMs),
    );
    if (!mounted) return;
    if (alreadyConnected) {
      await _finishConnection(reuseGallery: reuseGallery);
      return;
    }

    if (_isMobilePlatform()) {
      final history = await ConnectionHistory.load();
      if (!mounted) return;
      if (history.isNotEmpty) {
        await _connectFromSaved(history.first, allowWake: userInitiated);
        return;
      }
    }

    if (mounted) {
      setState(() {
        _loading = false;
        _error = (ctx) => ctx.l10n.cannotConnect;
      });
    }
  }

  Future<void> _loadFiles({bool skipConnectionTest = false}) async {
    _loadGeneration++;
    final generation = _loadGeneration;
    _hasCompleteGallery = false;
    _galleryIdentity = null;
    _api.source = null;
    DebugInfoService.cameraCapabilities = const {};
    _library.shared = {};
    _library.shareOnly = false;
    _library.pairs.clear();
    _selectionMode = false;
    _selectedPaths.clear();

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
          setState(() => _statusMessage = (ctx) => ctx.l10n.connecting);
        }
        for (int attempt = 0; attempt < 3; attempt++) {
          ok = await _api.testConnection();
          if (ok || !mounted || generation != _loadGeneration) break;
          if (mounted) {
            setState(
              () => _statusMessage =
                  (ctx) => '${ctx.l10n.retrying} (${attempt + 1}/3)',
            );
          }
          if (attempt < 2) {
            await Future.delayed(const Duration(seconds: 1));
          }
        }
      }
      if (!mounted || generation != _loadGeneration) return;
      setState(() => _connected = ok);
      if (ok) _startCameraLinkMonitor();
      if (!ok) {
        setState(() => _error = (ctx) => ctx.l10n.cannotConnect);
        return;
      }

      _releaseLostLinkPause();
      CameraWifiConnection.galleryReachable();
      if (mounted) {
        setState(() => _statusMessage = (ctx) => ctx.l10n.loadingCameraInfo);
      }
      var info = <String, String>{};
      try {
        info = await _api.getCameraInfo();
        if (mounted && generation == _loadGeneration) {
          final model = info['model'] ?? 'Olympus Camera';
          setState(() => _cameraModel = model);
          final history = await ConnectionHistory.load();
          if (history.isNotEmpty) {
            final latest = history.first;
            if (latest.cameraName != model) {
              await ConnectionHistory.save(
                SavedConnection(
                  ssid: latest.ssid,
                  password: latest.password,
                  security: latest.security,
                  cameraName: model,
                  btName: latest.btName,
                  btPasscode: latest.btPasscode,
                  lastConnected: latest.lastConnected,
                ),
              );
            }
          }
        }
      } catch (e) {
        AppLogger.debug(
          'getCameraInfo failed (non-fatal): $e',
          name: 'home_screen',
        );
      }

      if (mounted) {
        setState(() => _statusMessage = (ctx) => ctx.l10n.loadingFileList);
      }
      final source = await _api.discover(info);
      await _library.load();
      if (!mounted || generation != _loadGeneration) return;
      _api.source = source;
      DebugInfoService.cameraCapabilities = source.diagnostics;
      final files = await _api.listAllFiles(
        onBatch: (batch) {
          if (!mounted || generation != _loadGeneration) return;
          _pendingBatch.addAll(batch);
          _batchFlushTimer ??= Timer(
            const Duration(milliseconds: kBatchFlushMs),
            () {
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
            },
          );
        },
      );

      if (!mounted || generation != _loadGeneration) return;
      _batchFlushTimer?.cancel();
      _batchFlushTimer = null;
      _pendingBatch.clear();
      final identity = await _verifiedGalleryIdentity();
      if (!mounted || generation != _loadGeneration) return;
      if (source.network != null && identity != source.network) {
        throw const CameraListException('camera changed');
      }
      if (source.slot != null && !await _api.matchesSource(source)) {
        throw const CameraListException('SD changed');
      }
      if (!mounted || generation != _loadGeneration) return;
      _library.index(files);
      _galleryIdentity = identity;
      _hasCompleteGallery = true;
      ThumbnailManager.instance.recordDiagnostic('camera list completed files=${files.length}');
      if (files.isNotEmpty) CameraWifiConnection.galleryReachable();

      setState(() {
        _allFiles = files;
        _totalBytes = files.fold<int>(0, (s, f) => s + f.size);
        _applyFilter();
      });
    } on CameraListException catch (error) {
      if (!mounted || generation != _loadGeneration) return;
      _batchFlushTimer?.cancel();
      _batchFlushTimer = null;
      _pendingBatch.clear();
      ThumbnailManager.instance.recordDiagnostic('camera list failed: ${error.reason}');
      final reachable = await _api.testConnection();
      if (!mounted || generation != _loadGeneration) return;
      setState(() {
        _connected = reachable;
        _allFiles = [];
        _filteredFiles = [];
        _totalBytes = 0;
        _error = (ctx) => reachable ? ctx.fileListReadFailed : ctx.l10n.cannotConnect;
      });
    } catch (e) {
      if (!mounted || generation != _loadGeneration) return;
      setState(() {
        _connected = false;
        _error = (ctx) => ctx.l10n.connectionFailed;
      });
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
        .where((f) => _library.visible(f, _fileTypeFilter))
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
      _showSnack(context.l10n.noDownloadedFiles);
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
    await explainPermission(context);

    final nearby = await Permission.nearbyWifiDevices.request();
    if (nearby.isGranted) return;

    final legacyLocation = await Permission.location.request();
    if (!legacyLocation.isGranted) {
      throw StateError('Nearby WiFi permission was not granted');
    }
  }

  Future<void> _connectFromSaved(
    SavedConnection conn, {
    bool allowWake = true,
  }) async {
    if (!_isMobilePlatform()) return _loadFiles();
    if (_wake.active) return;
    final reuseGallery = !_connected && _hasCompleteGallery;
    final name = conn.cameraName.isNotEmpty ? conn.cameraName : conn.ssid;
    var outcome = 'skip';
    setState(() {
      _loading = true;
      _connected = false;
      _error = null;
      _statusMessage = (ctx) => ctx.l10n.connectingTo(name);
    });
    try {
      await _ensureAndroidWifiPermission();
      if (!mounted) return;
      if (allowWake) {
        outcome = await _wake.prepare(
          ssid: conn.ssid,
          name: conn.btName,
          passcode: conn.btPasscode,
          onStage: (stage) {
            if (mounted) {
              setState(() => _statusMessage = (ctx) => ctx.l10n.wakeStage(stage));
            }
          },
        );
      }
      if (!mounted) return;
      if (outcome == 'cancelled' || outcome == 'busy') {
        setState(() {
          _loading = false;
          _error = (ctx) => ctx.l10n.cannotConnect;
        });
        return;
      }
      setState(() {
        _statusMessage = (ctx) => switch (outcome) {
          'skip' || 'connected' || 'accepted' => ctx.l10n.connectingTo(name),
          _ => ctx.l10n.bleFallback,
        };
      });
      final connected = await WiFiForIoTPlugin.connect(
        conn.ssid,
        password: conn.password,
        security: switch (conn.security) {
          'NONE' => NetworkSecurity.NONE,
          'WEP' => NetworkSecurity.WEP,
          _ => NetworkSecurity.WPA,
        },
        joinOnce: false,
        withInternet: false,
      );
      if (!connected) throw StateError('wifi_failed');
      if (!mounted) return;
      setState(() => _statusMessage = (ctx) => ctx.l10n.wifiConnected);
      await CameraWifiConnection.bindConnected(conn.ssid);
      await CameraWifiConnection.waitForCamera();
      await ConnectionHistory.save(
        SavedConnection(
          ssid: conn.ssid,
          password: conn.password,
          security: conn.security,
          cameraName: conn.cameraName,
          btName: conn.btName,
          btPasscode: conn.btPasscode,
          lastConnected: DateTime.now(),
        ),
      );
      if (mounted) await _finishConnection(reuseGallery: reuseGallery);
    } catch (_) {
      AppLogger.warning('Saved camera connection failed', name: 'home_screen');
      if (mounted) {
        setState(() {
          _loading = false;
          _error = (ctx) => ctx.l10n.wakeFailure(outcome);
        });
        if (_allFiles.isNotEmpty) _showSnack(context.l10n.wakeFailure(outcome));
      }
    }
  }

  String _networkLabel(BuildContext context, bool forget) {
    final labels = switch (Localizations.localeOf(context).languageCode) {
      'ru' => ('Удалить сохранённую сеть камеры?', 'Системные настройки Wi-Fi'),
      'uk' => ('Видалити збережену мережу камери?', 'Системні налаштування Wi-Fi'),
      'de' => ('Gespeichertes Kamera-WLAN vergessen?', 'WLAN-Systemeinstellungen'),
      'fr' => ('Oublier le réseau enregistré ?', 'Paramètres Wi-Fi du système'),
      'pl' => ('Usunąć zapisaną sieć aparatu?', 'Ustawienia systemowe Wi-Fi'),
      'cs' => ('Zapomenout uloženou síť fotoaparátu?', 'Systémové nastavení Wi-Fi'),
      'sk' => ('Zabudnúť uloženú sieť fotoaparátu?', 'Systémové nastavenia Wi-Fi'),
      'ja' => ('保存したカメラのネットワークを削除しますか？', 'システムの Wi-Fi 設定'),
      'zh' => ('删除已保存的相机网络？', '系统 Wi-Fi 设置'),
      _ => ('Forget saved camera network?', 'System Wi-Fi settings'),
    };
    return forget ? labels.$1 : labels.$2;
  }

  Future<void> _manageSavedNetworks() async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, refresh) => AlertDialog(
          title: Text(context.l10n.savedCameras),
          content: SizedBox(
            width: 400,
            child: FutureBuilder<List<SavedConnection>>(
              future: ConnectionHistory.load(),
              builder: (context, snapshot) => SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (snapshot.connectionState == ConnectionState.waiting)
                      const LinearProgressIndicator(),
                    if (snapshot.connectionState == ConnectionState.done &&
                        !snapshot.hasError && (snapshot.data?.isEmpty ?? false)) ...[
                      Text(context.l10n.noSavedCameras),
                      if (!kIsWeb)
                        FilledButton.icon(
                          onPressed: () {
                            Navigator.pop(dialogContext);
                            unawaited(_openQrScanner());
                          },
                          icon: Icon(_isMobilePlatform() ? Icons.qr_code_scanner : Icons.wifi),
                          label: Text(_isMobilePlatform() ? context.l10n.scanQr : context.l10n.connectWifi),
                        ),
                      TextButton(
                        onPressed: () {
                          Navigator.pop(dialogContext);
                          unawaited(Navigator.of(this.context).push<void>(
                            MaterialPageRoute<void>(builder: (_) => const DemoGalleryScreen()),
                          ));
                        },
                        child: Text(context.l10n.tryDemo),
                      ),
                    ],
                    for (final conn in snapshot.data ?? <SavedConnection>[])
                      ListTile(
                        onTap: _loading || _connected ? null : () {
                          Navigator.pop(dialogContext);
                          unawaited(_connectFromSaved(conn));
                        },
                        title: Text(conn.ssid),
                        subtitle: Text(conn.cameraName),
                        trailing: IconButton(
                          tooltip: context.l10n.delete,
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () async {
                            final confirmed = await showDialog<bool>(
                              context: dialogContext,
                              builder: (ctx) => AlertDialog(
                                title: Text(_networkLabel(context, true)),
                                content: Text(conn.ssid),
                                actions: [
                                  TextButton(onPressed: () => Navigator.pop(ctx, false),
                                      child: Text(context.l10n.cancel)),
                                  TextButton(onPressed: () => Navigator.pop(ctx, true),
                                      child: Text(context.l10n.delete)),
                                ],
                              ),
                            );
                            if (confirmed != true || !dialogContext.mounted) return;
                            try {
                              await ConnectionHistory.delete(conn.ssid);
                              if (dialogContext.mounted) refresh(() {});
                            } catch (_) {
                              if (mounted) _showSnack(this.context.l10n.connectionFailed);
                            }
                          },
                        ),
                      ),
                    if (defaultTargetPlatform == TargetPlatform.android && !kIsWeb)
                      OutlinedButton.icon(
                        onPressed: CameraWifiConnection.openWifiSettings,
                        icon: const Icon(Icons.settings),
                        label: Text(_networkLabel(context, false)),
                      ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext),
                child: Text(context.l10n.cancel)),
          ],
        ),
      ),
    );
    if (mounted) setState(() {});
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

  void _openHelp() {
    unawaited(Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => const HelpScreen()),
    ));
  }

  Future<void> _showAbout() async {
    final installedVersion = await AppUpdateService.getInstalledVersion();
    if (!mounted) return;
    final disclaimer =
        AppLocalizations.of(context)?.trademarkDisclaimer ??
        'Olympus and OM System are trademarks of their respective owners. '
            'This is an unofficial app, not affiliated with or endorsed by '
            'OM Digital Solutions.';
    final changelog = context.l10n.aboutChangelog;
    showAboutDialog(
      context: context,
      applicationName: appName,
      applicationVersion: installedVersion.display,
      applicationIcon: const Icon(
        Icons.camera_alt,
        size: 48,
        color: OlympusPalette.coral,
      ),
      children: [
        const SizedBox(height: 8),
        Text(context.l10n.appDescription),
        const SizedBox(height: 16),
        Text(
          context.l10n.changelogVersion(installedVersion.versionName),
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
          onPressed: () {
            Navigator.of(context, rootNavigator: true).pop();
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) {
                unawaited(Navigator.of(context).push<void>(
                  MaterialPageRoute<void>(builder: (_) => const PrivacyPolicyScreen()),
                ));
              }
            });
          },
          icon: const Icon(Icons.privacy_tip_outlined, size: 18),
          label: Text(context.l10n.privacyPolicy),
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
          label: Text(context.l10n.debugInformation),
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
      case 'de':
        return 'Deutsch';
      case 'fr':
        return 'Français';
      case 'pl':
        return 'Polski';
      case 'cs':
        return 'Čeština';
      case 'sk':
        return 'Slovenčina';
      case 'ja':
        return '日本語';
      case 'zh':
        return '简体中文';
      case 'en':
        return 'English';
      case 'ru':
        return 'Русский';
      case 'uk':
        return 'Українська';
      default:
        return context.l10n.systemLanguage;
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
            child: Text(context.l10n.cancel),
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
    var toDownload = _filteredFiles
        .where((f) => _selectedPaths.contains(f.fullPath))
        .toList();

    if (toDownload.isEmpty) {
      _showSnack(context.l10n.downloadFirst);
      return;
    }

    if (_grouping && toDownload.any((f) => _library.pairs.containsKey(f.fullPath))) {
      final chosen = await chooseOriginals(context, _library, toDownload);
      if (!mounted || chosen == null) return;
      toDownload = chosen;
    }
    await _queueFiles(toDownload);
  }

  Future<void> _queueFiles(List<CameraFile> toDownload) async {
    final totalSize = toDownload.fold<int>(0, (sum, f) => sum + f.size);
    final sizeStr = CameraFile.formatSize(totalSize);

    final confirmed = await _confirm(
      title: context.l10n.downloadFiles,
      message: context.l10n.downloadConfirmCount(
        toDownload.length.toString(),
        sizeStr,
      ),
      confirmLabel: context.l10n.download,
      confirmColor: kAccentColor,
    );

    if (!confirmed || !mounted) return;

    try {
      if (BackgroundDownloadService.isSupported) {
        await BackgroundDownloadService.enqueue(toDownload);
        if (!mounted) return;
        _startBackgroundDownloadMonitor();
      } else {
        for (final file in toDownload) {
          PreviewDownloadQueue.instance.enqueue(file);
        }
      }
      if (!mounted) return;
      _exitSelectionMode();
      _showSnack(context.l10n.filesQueued);
    } catch (error) {
      if (mounted) _showSnack(context.downloadError(error));
    }
  }

  Future<void> _handleDelete() async {
    final selection = _filteredFiles
        .where((f) => _selectedPaths.contains(f.fullPath))
        .toList();

    final toDelete = selection.where((f) => !f.isProtected).toList();
    final skipped = selection.length - toDelete.length;
    if (skipped > 0 && toDelete.isEmpty) {
      _showSnack('🔒 ${context.l10n.lockedShots} · $skipped');
      return;
    }
    if (toDelete.isEmpty) {
      _showSnack(context.l10n.deleteFirst);
      return;
    }

    final totalSize = toDelete.fold<int>(0, (sum, f) => sum + f.size);
    final sizeStr = CameraFile.formatSize(totalSize);

    final confirmed = await _confirm(
      title: context.l10n.deleteFiles,
      message: context.l10n.deleteConfirmCount(
        toDelete.length.toString(),
        sizeStr,
      ) + eraseWarnings(context, toDelete, _downloadedKeys) +
          (skipped > 0 ? '\n🔒 ${context.l10n.lockedShots} · $skipped' : '') +
          (_grouping ? '\n${context.l10n.selectedOnly}' : ''),
      confirmLabel: context.l10n.delete,
      confirmColor: kErrorColor,
    );

    if (!confirmed || !mounted) return;

    if (PreviewDownloadQueue.instance.isBusy ||
        await BackgroundDownloadService.blocksDeletion()) {
      if (mounted) _showSnack(context.l10n.finishDownloads);
      return;
    }
    if (!mounted) return;

    if (!identical(_api.source, toDelete.first.source)) {
      _showSnack(context.l10n.cardChanged);
      return;
    }
    final result = await showDialog<({int success, int failed})>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => DeleteProgressDialog(api: _api, files: toDelete),
    );

    if (!mounted) return;
    _exitSelectionMode();

    if (result != null) {
      _showSnack(
        context.l10n.deleteResults(
          result.success.toString(),
          result.failed.toString(),
        ) + (_api.unverified > 0
            ? '\n${context.l10n.resultUnknown} · ${_api.unverified}'
            : '') + (result.failed > 0 ? '\n${_api.lastOperation}' : ''),
      );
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
      title = context.l10n.updateDownloaded;
      message = context.l10n.updateReady(status.version.toString());
      icon = Icons.system_update_alt;
    } else if (status.isFailed) {
      title = context.l10n.updateDownloadFailed;
      message = context.l10n.apkDownloadFailed;
      icon = Icons.error_outline;
    } else if (status.state == 'paused') {
      title = context.l10n.updatePaused;
      message = status.reason == 'waiting_for_network'
          ? context.l10n.waitingInternet
          : context.l10n.androidDownloadPaused;
      icon = Icons.wifi_off;
    } else {
      title = context.l10n.downloadingUpdate;
      message = context.l10n.keepInternet;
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
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                  ),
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
                        : context.l10n.preparingDownload,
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
                    label: Text(
                      context.l10n.installVersion(status.version.toString()),
                    ),
                  ),
                if (status.isFailed)
                  FilledButton.icon(
                    onPressed: _retryAppUpdate,
                    icon: const Icon(Icons.refresh),
                    label: Text(context.l10n.retry),
                  ),
                if (!status.isReady) ...[
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: _cancelAppUpdateAndConnect,
                    child: Text(context.l10n.cancelUpdateConnect),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _changeCard(int slot) async {
    if (_loading || _changingCard || slot == _api.source?.slot) return;
    setState(() => _changingCard = true);
    try {
      if (PreviewDownloadQueue.instance.isBusy ||
          await BackgroundDownloadService.isRunning()) {
        if (mounted) _showSnack(context.l10n.queueBusy);
        return;
      }
      if (!mounted) return;
      ThumbnailManager.instance.clear();
      var changed = false;
      try {
        changed = await _api.selectSlot(slot);
      } finally {
        if (mounted) await _loadFiles();
      }
      if (mounted && (!changed || _api.source?.slot != slot)) {
        _showSnack(context.l10n.cardChanged);
      }
    } catch (_) {
      if (mounted) _showSnack(context.l10n.cardChanged);
    } finally {
      if (mounted) setState(() => _changingCard = false);
    }
  }

  Future<void> _toggleShareOrder() async {
    final generation = _loadGeneration;
    if (!_library.shareOnly) {
      try {
        final shared = await _api.shareOrder(_allFiles);
        if (!mounted || generation != _loadGeneration) return;
        _library.shared = shared;
      } catch (_) {
        if (mounted) _showSnack(context.fileListReadFailed);
        return;
      }
    }
    setState(() {
      _library.shareOnly = !_library.shareOnly;
      if (_library.shareOnly) _fileTypeFilter = FileTypeFilter.both;
      _applyFilter();
    });
  }

  Future<void> _toggleGrouping() async {
    if (_grouping || !_library.group) await _library.toggleGrouping();
    if (!mounted) return;
    setState(() {
      if (_library.group) {
        _library.shareOnly = false;
        _fileTypeFilter = FileTypeFilter.both;
      }
      _applyFilter();
    });
  }

  void _onToolbarAction(String action) {
    switch (action) {
      case 'tools':
        unawaited(showCameraTools(context, _api));
        return;
      case 'sd1':
      case 'sd2':
        unawaited(_changeCard(action == 'sd1' ? 1 : 2));
        return;
      case 'starred':
        setState(() {
          _library.favoritesOnly = !_library.favoritesOnly;
          _applyFilter();
        });
        return;
      case 'star_raw':
        final raws = _allFiles.where((f) =>
            _library.starred(f) && isRawCameraFile(f.filename)).toList();
        if (raws.isNotEmpty) unawaited(_queueFiles(raws));
        return;
      case 'share':
        unawaited(_toggleShareOrder());
        return;
      case 'pairs':
        unawaited(_toggleGrouping());
        return;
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
      case 'saved_networks':
        unawaited(_manageSavedNetworks());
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
      case 'lang_de':
        unawaited(widget.localeController.setLocale(const Locale('de')));
        return;
      case 'lang_fr':
        unawaited(widget.localeController.setLocale(const Locale('fr')));
        return;
      case 'lang_pl':
        unawaited(widget.localeController.setLocale(const Locale('pl')));
        return;
      case 'lang_cs':
        unawaited(widget.localeController.setLocale(const Locale('cs')));
        return;
      case 'lang_sk':
        unawaited(widget.localeController.setLocale(const Locale('sk')));
        return;
      case 'lang_ja':
        unawaited(widget.localeController.setLocale(const Locale('ja')));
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
      case 'lang_zh':
        unawaited(widget.localeController.setLocale(const Locale('zh')));
        return;
      case 'help':
        _openHelp();
        return;
      case 'about':
        unawaited(_showAbout());
        return;
    }
  }

  List<PopupMenuEntry<String>> _toolbarMenuItems() {
    if (_selectionMode) {
      return [
        PopupMenuItem(value: 'select_all', child: Text(context.l10n.selectAll)),
        PopupMenuItem(
          value: 'deselect_all',
          child: Text(context.l10n.deselectAll),
        ),
        PopupMenuItem(
          value: 'select_downloaded',
          child: Text(context.l10n.selectDownloaded),
        ),
        PopupMenuItem(
          value: 'select_dates',
          child: Text(context.l10n.selectByDates),
        ),
      ];
    }

    return [
      PopupMenuItem(
        value: 'grid',
        child: Text(_gridView ? context.l10n.listView : context.l10n.gridView),
      ),
      PopupMenuItem(value: 'refresh', child: Text(context.l10n.refreshGallery)),
      PopupMenuItem(value: 'tools', child: Text(context.l10n.cameraTools)),
      if (_api.source?.canSwitch == true)
        for (final slot in [1, 2])
          CheckedPopupMenuItem(
            value: 'sd$slot',
            checked: _api.source?.slot == slot,
            enabled: !_loading,
            child: Text('SD $slot'),
          ),
      CheckedPopupMenuItem(
        value: 'starred',
        checked: _library.favoritesOnly,
        child: Text('★ ${context.l10n.favoriteShots}'),
      ),
      PopupMenuItem(
        value: 'star_raw',
        enabled: !_loading && _allFiles.any((f) =>
            isRawCameraFile(f.filename) && _library.starred(f)),
        child: Text(context.l10n.rawFavorites),
      ),
      if (_api.source?.commands?.contains('get_rsvimglist') == true)
        CheckedPopupMenuItem(
          value: 'share',
          enabled: !_loading,
          checked: _library.shareOnly,
          child: Text(context.l10n.shareMarked),
        ),
      CheckedPopupMenuItem(
        value: 'pairs',
        checked: _grouping,
        child: Text(context.l10n.pairedShots),
      ),
      PopupMenuItem(value: 'saved_networks', child: Text(context.l10n.savedCameras)),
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
      ..._languageMenuItems(),
      const PopupMenuDivider(),
      PopupMenuItem(value: 'help', child: Text(context.l10n.helpTitle)),
      PopupMenuItem(value: 'about', child: Text(context.l10n.aboutApp)),
    ];
  }

  List<PopupMenuEntry<String>> _languageMenuItems() {
    final currentLocale = widget.localeController.value?.languageCode;
    return [
      CheckedPopupMenuItem(
        value: 'lang_system',
        checked: currentLocale == null,
        child: Text(_localeLabel(null)),
      ),
      ...L10n.all.map(
        (locale) => CheckedPopupMenuItem<String>(
          value: 'lang_${locale.languageCode}',
          checked: currentLocale == locale.languageCode,
          child: Text(_localeLabel(locale)),
        ),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final appUpdate = _appUpdateStatus;
    if (appUpdate != null && !appUpdate.isIdle) {
      return _buildAppUpdateScreen(appUpdate);
    }

    if (_changingCard || (_loading && _allFiles.isEmpty)) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(color: kPrimaryColor),
              const SizedBox(height: 16),
              Text(
                _statusMessage?.call(context) ?? context.l10n.connecting,
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey[500]),
              ),
              if (_wake.active)
                TextButton(onPressed: _wake.cancel, child: Text(context.l10n.cancel)),
            ],
          ),
        ),
      );
    }

    if (_error != null && _allFiles.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Camera WiFi Manager'),
          actions: [
            PopupMenuButton<String>(
              tooltip: context.l10n.moreActions,
              onSelected: _onToolbarAction,
              itemBuilder: (_) => [
                ..._languageMenuItems(),
                const PopupMenuDivider(),
                PopupMenuItem(value: 'help', child: Text(context.l10n.helpTitle)),
                PopupMenuItem(
                  value: 'about',
                  child: Text(context.l10n.aboutApp),
                ),
              ],
            ),
          ],
        ),
        bottomNavigationBar: const SafeArea(child: PreviewDownloadProgress()),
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
                    const Icon(
                      Icons.photo_camera_outlined,
                      size: 64,
                      color: OlympusPalette.secondaryText,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _error?.call(context) ?? context.l10n.cannotConnect,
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
                                ? context.l10n.scanQr
                                : context.l10n.connectWifi,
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
                        label: Text(context.l10n.retryConnection),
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
                      label: Text(context.l10n.tryDemo),
                    ),
                    TextButton.icon(
                      onPressed: _manageSavedNetworks,
                      icon: const Icon(Icons.settings),
                      label: Text(context.l10n.savedCameras),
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
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.history,
                                  color: kPrimaryColor,
                                  size: 18,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  context.l10n.savedCameras,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            ...connections.map(
                              (conn) => GestureDetector(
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
                                      Icon(
                                        CameraBleWake.supported(conn.btName, conn.btPasscode)
                                            ? Icons.bluetooth
                                            : Icons.wifi,
                                        color: kAccentColor,
                                        size: 22,
                                      ),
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
                                      Icon(
                                        Icons.chevron_right,
                                        color: Colors.grey[600],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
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
        ? "${context.l10n.filterByDate}: $_filterDate"
        : (_filterFrom != null && _filterTo != null)
        ? '${_filterFrom!.toString().substring(0, 10)} — ${_filterTo!.toString().substring(0, 10)}'
        : _filterFrom != null
        ? "${context.l10n.from}: ${_filterFrom?.toString().substring(0, 10)}"
        : context.l10n.filterByDate;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _selectionMode
              ? context.l10n.selectedCount(_selectedPaths.length.toString())
              : (_cameraModel.isNotEmpty
                    ? _cameraModel + (_api.source?.slot == null ? '' : ' · SD${_api.source?.slot}')
                    : 'Camera WiFi Manager'),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        leading: _selectionMode
            ? IconButton(
                icon: const Icon(Icons.close),
                tooltip: context.l10n.cancelSelection,
                onPressed: _exitSelectionMode,
              )
            : null,
        actions: [
          if (_selectionMode) ...[
            IconButton(
              icon: const Icon(Icons.download_rounded),
              tooltip: context.l10n.downloadSelected,
              onPressed: _handleDownload,
            ),
            IconButton(
              icon: const Icon(
                Icons.delete_outline_rounded,
                color: OlympusPalette.danger,
              ),
              tooltip: context.l10n.deleteSelected,
              onPressed: !_loading && _api.source?.canErase == true ? _handleDelete : null,
            ),
          ] else
            IconButton(
              icon: const Icon(Icons.qr_code_scanner_rounded),
              tooltip: context.l10n.connectCamera,
              onPressed: kIsWeb ? null : _openQrScanner,
            ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert_rounded),
            tooltip: context.l10n.moreActions,
            onSelected: _onToolbarAction,
            itemBuilder: (_) => _toolbarMenuItems(),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        children: [
          const PreviewDownloadProgress(),
          if (_library.favoritesOnly || _library.shareOnly)
            Wrap(
              children: [
                if (_library.favoritesOnly)
                  InputChip(
                    label: Text('★ ${context.l10n.favoriteShots}'),
                    onDeleted: () => _onToolbarAction('starred'),
                  ),
                if (_library.shareOnly)
                  InputChip(
                    label: Text(context.l10n.shareMarked),
                    onDeleted: () => _onToolbarAction('share'),
                  ),
              ],
            ),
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
                          ? context.l10n.connected
                          : context.l10n.disconnected,
                      style: const TextStyle(
                        color: OlympusPalette.secondaryText,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (!_connected) ...[
                      const SizedBox(width: 8),
                      TextButton(
                        onPressed: _loading ? null : _initLoad,
                        child: Text(context.l10n.retry),
                      ),
                    ],
                    if (_wake.active) ...[
                      Expanded(child: Text(_statusMessage?.call(context) ?? '',
                          maxLines: 1, overflow: TextOverflow.ellipsis)),
                      IconButton(
                        tooltip: context.l10n.cancel,
                        icon: const Icon(Icons.close),
                        onPressed: _wake.cancel,
                      ),
                    ] else if (_allFiles.isNotEmpty) ...[
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _loading
                              ? '· ${_allFiles.length} …'
                              : '· ${_filteredFiles.length} ${context.l10n.files} · '
                                    '${CameraFile.formatSize(_totalBytes)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.end,
                          style: const TextStyle(
                            color: OlympusPalette.mutedText,
                            fontSize: 12,
                          ),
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
                        label: Text(
                          filterLabel,
                          style: const TextStyle(fontSize: 13),
                        ),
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
                        Text(
                          context.l10n.noFilesFound,
                          style: TextStyle(color: Colors.grey[500]),
                        ),
                        if (hasFilter)
                          TextButton(
                            onPressed: _clearFilter,
                            child: Text(context.l10n.clearFilters),
                          ),
                      ],
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: _loadFiles,
                    color: OlympusPalette.coral,
                    child: PhotoGrid(
                      files: _filteredFiles,
                      library: _library,
                      grouped: _grouping,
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
                              api: _api,
                              library: _library,
                              grouped: _grouping,
                            ),
                          ),
                        );
                        if (!mounted) return;
                        await _refreshDownloadedHistory();
                        if (mounted) setState(_applyFilter);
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
                    top: BorderSide(color: OlympusPalette.border, width: 0.6),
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
                          context.l10n.selectFiles,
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
                          context.l10n.selectAll,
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
