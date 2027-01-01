import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../constants.dart';
import '../l10n/l10n.dart';
import '../services/app_logger.dart';
import '../services/background_download_service.dart';
import '../services/camera_api.dart';
import '../services/camera_image_validator.dart';
import '../services/download_history.dart';
import '../services/gallery_library.dart';
import '../services/image_cache.dart';
import '../services/preview_download_queue.dart';
import '../services/preview_preload_plan.dart';
import '../services/service_config.dart';
import '../services/thumbnail_manager.dart';
import '../theme/olympus_theme.dart';
import '../widgets/gallery_actions.dart';
import '../widgets/preview_download_progress.dart';

/// Full-screen photo preview prefers the camera's screennail image and falls
/// back to a 1920 px resize request when screennail is unavailable.
class PhotoPreviewScreen extends StatefulWidget {
  final CameraFile file;
  final List<CameraFile> files;
  final int initialIndex;
  final CameraApi? api;
  final GalleryLibrary? library;
  final bool grouped;
  final http.Client? httpClient;
  final PreviewDownloadQueue? downloadQueue;

  const PhotoPreviewScreen({
    super.key,
    required this.file,
    required this.files,
    required this.initialIndex,
    this.api,
    this.library,
    this.grouped = false,
    this.httpClient,
    this.downloadQueue,
  });

  @override
  State<PhotoPreviewScreen> createState() => _PhotoPreviewScreenState();
}

class _PhotoPreviewScreenState extends State<PhotoPreviewScreen> {
  static const int _keepNeighbors = kPreviewKeepNeighbors;
  static const int _maxPreviewAttempts = 3;
  static const int _priorityVisiblePreview = 0;
  static const int _priorityNeighborPreload = 2;

  late PageController _pageController;
  late int _currentIndex;
  late List<CameraFile> _files;
  final Set<String> _deletedPaths = {};
  final Map<String, Uint8List?> _imageCache = {};
  final Set<String> _loading = {};
  final Map<String, Future<void>> _loadFutures = {};
  final Set<String> _error = {};
  late final http.Client _client;
  late final bool _ownsClient;
  late final CameraApi _api;
  final _PreviewCameraQueue _cameraQueue = _PreviewCameraQueue();
  late final PreviewDownloadQueue _downloadQueue;
  late final bool _ownsApi;
  bool _busy = false;
  int _preloadGeneration = 0;
  Set<String> _downloadedKeys = <String>{};

  @override
  void initState() {
    super.initState();
    _ownsApi = widget.api == null;
    _api = widget.api ?? CameraApi();
    _downloadQueue = widget.downloadQueue ?? PreviewDownloadQueue.instance;
    _downloadQueue.addListener(_onDownloadsChanged);
    BackgroundDownloadService.historyRevision.addListener(
      _onNativeDownloadsChanged,
    );
    _ownsClient = widget.httpClient == null;
    _client = widget.httpClient ?? http.Client();
    _files = List.of(widget.files);
    _currentIndex = widget.initialIndex.clamp(0, _files.length - 1);
    _pageController = PageController(initialPage: _currentIndex);
    ThumbnailManager.instance.pauseNetwork(reason: 'full preview');
    unawaited(_refreshDownloadedHistory());
    _loadAround(_currentIndex);
  }

  @override
  void dispose() {
    _downloadQueue.removeListener(_onDownloadsChanged);
    BackgroundDownloadService.historyRevision.removeListener(
      _onNativeDownloadsChanged,
    );
    _cameraQueue.dispose();
    ThumbnailManager.instance.resumeNetwork(reason: 'full preview');
    _pageController.dispose();
    if (_ownsClient) _client.close();
    if (_ownsApi) _api.dispose();
    super.dispose();
  }

  void _onDownloadsChanged() {
    if (!mounted) return;
    setState(() => _downloadedKeys.addAll(_downloadQueue.completedKeys));
  }

  void _onNativeDownloadsChanged() {
    unawaited(_refreshDownloadedHistory());
  }

  String _cacheKey(CameraFile file) => file.downloadHistoryKey;

  bool _isDownloaded(CameraFile file) =>
      _downloadedKeys.contains(file.downloadHistoryKey);

  Future<void> _refreshDownloadedHistory() async {
    final keys = await DownloadHistory.load();
    if (!mounted) return;
    setState(
      () => _downloadedKeys = {...keys, ..._downloadQueue.completedKeys},
    );
  }

  void _loadAround(int index) {
    final generation = ++_preloadGeneration;
    final currentKey = _cacheKey(_files[index]);
    _cameraQueue.cancelPendingPreloads(exceptKey: 'preview:$currentKey');
    // Evict far-away frames immediately. The old terminal eviction at the end
    // of `_loadAroundPrioritized` only ran after a full settle, so paging
    // faster than preloads could finish let `_imageCache` grow unbounded.
    _evictFar(index);
    unawaited(_loadAroundPrioritized(index, generation));
  }

  /// Test hook: number of full-screen previews currently held in memory.
  @visibleForTesting
  int get debugPreviewCacheCount => _imageCache.length;

  bool _isCurrentPreload(int index, int generation) =>
      mounted && index == _currentIndex && generation == _preloadGeneration;

  Future<bool> _downloadsAreRunning() async {
    if (_busy || _downloadQueue.isBusy) return true;
    try {
      return await BackgroundDownloadService.isRunning();
    } catch (e) {
      AppLogger.debug(
        'background download state unavailable: $e',
        name: 'photo_preview',
      );
      return _busy || _downloadQueue.isBusy;
    }
  }

  Future<bool> _waitForDownloadsIdle(
    int index,
    int generation, {
    bool initialDelay = false,
  }) async {
    if (initialDelay) {
      // Small idle window: if the user taps Download immediately after the
      // visible preview appears, that download wins before any neighbor fetch.
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }

    while (_isCurrentPreload(index, generation)) {
      if (!await _downloadsAreRunning()) return true;
      await Future<void>.delayed(const Duration(milliseconds: 200));
    }
    return false;
  }

  Future<void> _loadAroundPrioritized(int index, int generation) async {
    if (index < 0 || index >= _files.length) return;

    // Priority 1: the frame currently visible to the user.
    await _loadImage(index, priority: _priorityVisiblePreview);
    if (!_isCurrentPreload(index, generation)) return;

    // Priority 2: all foreground/background downloads. Neighbor previews wait
    // until those downloads are idle, then resume automatically.
    if (!await _waitForDownloadsIdle(index, generation, initialDelay: true)) {
      return;
    }

    // Priority 3: preload neighbors in distance pairs. The planner yields
    // right first, then left for each distance: (+1, -1), (+2, -2), (+3, -3).
    // Both members of a pair may use two camera connections concurrently, but
    // the next pair never starts until this pair has completed.
    final preloadPairs = buildPreviewPreloadPairs(
      center: index,
      itemCount: _files.length,
      radius: _keepNeighbors,
    );
    for (final indexes in preloadPairs) {
      if (!await _waitForDownloadsIdle(index, generation)) return;

      final pair = indexes
          .map(
            (neighbor) =>
                _loadImage(neighbor, priority: _priorityNeighborPreload),
          )
          .toList(growable: false);
      await Future.wait(pair);
      if (!_isCurrentPreload(index, generation)) return;
    }
  }

  void _evictFar(int index) {
    if (_imageCache.isEmpty) return;
    final keep = <String>{};
    final lo = (index - _keepNeighbors).clamp(0, _files.length - 1);
    final hi = (index + _keepNeighbors).clamp(0, _files.length - 1);
    for (int i = lo; i <= hi; i++) {
      keep.add(_cacheKey(_files[i]));
    }
    _imageCache.removeWhere((k, _) => !keep.contains(k));
  }

  Future<void> _downloadCurrent() async {
    final file = _files[_currentIndex];
    final library = widget.library;
    final files = widget.grouped && library != null &&
        library.pairs.containsKey(file.fullPath)
        ? await chooseOriginals(context, library, [file])
        : [file];
    if (!mounted || files == null) return;
    try {
      if (widget.downloadQueue == null &&
          BackgroundDownloadService.isSupported) {
        await BackgroundDownloadService.enqueue(files);
      } else {
        var queued = false;
        for (final chosen in files) {
          if (_downloadQueue.enqueue(chosen)) queued = true;
        }
        if (!queued) return;
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.downloadError(error))));
      }
      return;
    }
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.l10n.queuedFile(files.map((f) => f.filename).join(', ')))),
    );
  }

  Future<void> _deleteCurrent() async {
    final file = _files[_currentIndex];
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: kBackgroundColor,
        title: Text(context.l10n.deleteFiles),
        content: Text(
          context.l10n.deleteConfirmFile(
            "${file.filename} (${file.sizeHuman})",
          ) + eraseWarnings(context, [file], _downloadedKeys) +
              (widget.grouped ? '\n${context.l10n.selectedOnly}' : ''),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(context.l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: kErrorColor),
            child: Text(context.l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    if (_downloadQueue.isBusy || await BackgroundDownloadService.isRunning()) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.l10n.finishDownloads)));
      }
      return;
    }
    if (!mounted) return;

    setState(() => _busy = true);
    try {
      final ok = await _api.deleteFile(file);
      if (!mounted) return;
      if (ok) {
        _deletedPaths.add(file.fullPath);
        if (widget.library?.pairs.containsKey(file.fullPath) == true) {
          Navigator.pop(context, true);
          return;
        }
        final key = _cacheKey(file);
        _imageCache.remove(key);
        _loading.remove(key);
        _error.remove(key);
        _files.removeAt(_currentIndex);
        if (_files.isEmpty) {
          Navigator.pop(context, true);
          return;
        }
        final newIndex = _currentIndex >= _files.length
            ? _files.length - 1
            : _currentIndex;
        setState(() {
          _currentIndex = newIndex;
          _busy = false;
        });
        if (_pageController.hasClients) {
          _pageController.jumpToPage(newIndex);
        }
        _loadAround(newIndex);
      } else {
        setState(() => _busy = false);
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(_api.unverified > 0
            ? context.l10n.resultUnknown
            : '${context.l10n.deleteFailed}\n${_api.lastOperation}')));
      }
    } catch (e) {
      if (mounted) {
        setState(() => _busy = false);
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(_api.unverified > 0
            ? context.l10n.resultUnknown
            : '${context.l10n.deleteFailed}\n${_api.lastOperation}')));
      }
    }
  }

  Future<Uint8List?> _fetchPreviewFromUrl(
    CameraFile file,
    String url,
    String source,
  ) async {
    for (var attempt = 1; attempt <= _maxPreviewAttempts; attempt++) {
      try {
        ThumbnailManager.instance.recordDiagnostic('preview GET $source attempt=$attempt');
        final resp = await _client
            .get(
              Uri.parse(url),
              headers: {
                'User-Agent': 'OI.Share v2',
                'Host': cameraIp,
                'Connection': 'Keep-Alive',
              },
            )
            .timeout(kPreviewLoadTimeout);

        ThumbnailManager.instance.recordDiagnostic('preview HTTP $source status=${resp.statusCode} bytes=${resp.bodyBytes.length} expected=${resp.contentLength}');
        if (resp.statusCode == 200 && resp.bodyBytes.isNotEmpty) {
          final bytes = Uint8List.fromList(resp.bodyBytes);
          if (isCompleteCameraJpeg(bytes, expectedLength: resp.contentLength)) {
            ThumbnailManager.instance.recordDiagnostic('preview JPEG accepted $source');
            return bytes;
          }
          ThumbnailManager.instance.recordDiagnostic('preview JPEG rejected $source');
          AppLogger.debug(
            'incomplete $source preview for ${file.fullPath} '
            '(${bytes.lengthInBytes} bytes, attempt $attempt)',
            name: 'photo_preview',
          );
        } else {
          AppLogger.debug(
            '$source preview HTTP ${resp.statusCode} for ${file.fullPath} '
            '(attempt $attempt)',
            name: 'photo_preview',
          );
        }
      } catch (e) {
        ThumbnailManager.instance.recordDiagnostic('preview GET $source error=${e.runtimeType}');
        AppLogger.debug(
          '$source preview fetch failed for ${file.fullPath} '
          '(attempt $attempt): $e',
          name: 'photo_preview',
        );
      }

      if (attempt < _maxPreviewAttempts) {
        await Future.delayed(Duration(milliseconds: 200 * attempt));
      }
    }
    return null;
  }

  Future<Uint8List?> _fetchPreview(CameraFile file) async {
    final screennail = await _fetchPreviewFromUrl(
      file,
      file.screennailUrl,
      'screennail',
    );
    if (screennail != null) return screennail;

    AppLogger.debug(
      'screennail unavailable for ${file.fullPath}; '
      'falling back to resize $kPreviewImageSize',
      name: 'photo_preview',
    );
    return _fetchPreviewFromUrl(
      file,
      file.resizeImgUrl(kPreviewImageSize),
      'resize-$kPreviewImageSize',
    );
  }

  Future<void> _loadImage(int index, {required int priority}) {
    if (index < 0 || index >= _files.length) return Future<void>.value();
    final file = _files[index];
    final key = _cacheKey(file);
    if (_imageCache.containsKey(key)) return Future<void>.value();

    final existing = _loadFutures[key];
    if (existing != null) {
      _cameraQueue.promote('preview:$key', priority);
      return existing;
    }

    late Future<void> future;
    future = _loadImageInternal(file, key, priority).whenComplete(() {
      if (identical(_loadFutures[key], future)) {
        _loadFutures.remove(key);
      }
    });
    _loadFutures[key] = future;
    return future;
  }

  Future<void> _loadImageInternal(
    CameraFile file,
    String key,
    int priority,
  ) async {
    if (mounted) {
      setState(() {
        _loading.add(key);
        _error.remove(key);
      });
    }

    try {
      final cached = await ImageDiskCache.instance.get(key, 'preview');
      if (!mounted) return;
      if (cached != null && isCompleteCameraJpeg(cached)) {
        setState(() {
          _imageCache[key] = cached;
          _loading.remove(key);
        });
        return;
      }
      if (cached != null) {
        AppLogger.debug(
          'discarding incomplete cached preview for ${file.fullPath}',
          name: 'photo_preview',
        );
      }

      final bytes = await _cameraQueue.schedule(
        key: 'preview:$key',
        priority: priority,
        run: () => _fetchPreview(file),
      );
      if (!mounted) return;
      if (bytes != null) {
        unawaited(
          ImageDiskCache.instance
              .put(key, 'preview', bytes)
              .catchError(
                (Object e) => AppLogger.debug(
                  'preview disk cache put failed: $e',
                  name: 'photo_preview',
                ),
              ),
        );
        setState(() {
          _imageCache[key] = bytes;
          _loading.remove(key);
        });
      } else {
        setState(() {
          _error.add(key);
          _loading.remove(key);
        });
      }
    } on _PreviewTaskCancelled {
      if (!mounted) return;
      setState(() => _loading.remove(key));
    } catch (e) {
      AppLogger.debug(
        'preview load failed for ${file.fullPath}: $e',
        name: 'photo_preview',
      );
      if (!mounted) return;
      setState(() {
        _error.add(key);
        _loading.remove(key);
      });
    }
  }

  void _onPageChanged(int index) {
    setState(() => _currentIndex = index);
    // Promote the newly visible preview over pending neighbor preloads.
    _loadAround(index);
    unawaited(_refreshDownloadedHistory());
  }

  @override
  Widget build(BuildContext context) {
    if (_files.isEmpty) {
      return const Scaffold(backgroundColor: OlympusPalette.photoBackground);
    }
    final file = _files[_currentIndex];
    final queued = _downloadQueue.isQueued(file);
    final downloadError = _downloadQueue.errorFor(file);
    return PopScope(
      canPop: !_busy,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
      },
      child: Scaffold(
        backgroundColor: OlympusPalette.photoBackground,
        appBar: AppBar(
          backgroundColor: OlympusPalette.surface,
          foregroundColor: OlympusPalette.text,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            onPressed: _busy ? null : () => Navigator.pop(context, _deletedPaths.isNotEmpty),
          ),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                file.filename,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                '${file.sizeHuman} · ${file.dateTimeStr}',
                style: const TextStyle(
                  fontSize: 11,
                  color: OlympusPalette.secondaryText,
                ),
              ),
            ],
          ),
          actions: [
            Text(
              '${_currentIndex + 1}/${_files.length}',
              style: const TextStyle(
                color: OlympusPalette.mutedText,
                fontSize: 12,
              ),
            ),
            if (_busy)
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 12),
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                ),
              )
            else ...[
              IconButton(
                icon: Icon(
                  queued
                      ? Icons.hourglass_top
                      : downloadError != null
                      ? Icons.error_outline
                      : _isDownloaded(file)
                      ? Icons.download_done
                      : Icons.download,
                  color: downloadError != null
                      ? kErrorColor
                      : _isDownloaded(file)
                      ? kAccentColor
                      : kPrimaryColor,
                ),
                tooltip: queued
                    ? context.l10n.queuedForDownload
                    : downloadError != null
                    ? context.l10n.downloadRetry
                    : _isDownloaded(file)
                    ? context.l10n.downloadTooltip
                    : context.l10n.downloadTooltip,
                onPressed: queued ? null : _downloadCurrent,
              ),
              IconButton(
                icon: Icon(file.isProtected
                    ? Icons.lock_outline
                    : Icons.delete_outline_rounded),
                color: kErrorColor,
                tooltip: file.isProtected ? context.l10n.lockedShots : context.l10n.deleteTooltip,
                onPressed: file.isProtected || file.source?.canErase == false
                    ? null : _deleteCurrent,
              ),
            ],
            const SizedBox(width: 4),
          ],
        ),
        bottomNavigationBar: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.library case final GalleryLibrary library)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    IconButton(
                      tooltip: context.l10n.favoriteShots,
                      icon: Icon(library.starred(file) ? Icons.star : Icons.star_border),
                      color: OlympusPalette.coral,
                      onPressed: _busy ? null : () async {
                        await library.toggleStar(file);
                        if (mounted) setState(() {});
                      },
                    ),
                    if (widget.grouped && library.pairs.containsKey(file.fullPath))
                      const Text('JPEG + RAW'),
                    IconButton(
                      tooltip: context.l10n.fileDetails,
                      icon: const Icon(Icons.info_outline),
                      onPressed: _busy ? null :
                          () => showFileDetails(context, _api, file, library),
                    ),
                  ],
                ),
              PreviewDownloadProgress(queue: widget.downloadQueue),
            ],
          ),
        ),
        body: PageView.builder(
          physics: _busy ? const NeverScrollableScrollPhysics() : null,
          controller: _pageController,
          itemCount: _files.length,
          onPageChanged: _onPageChanged,
          itemBuilder: (context, index) {
            final key = _cacheKey(_files[index]);
            final bytes = _imageCache[key];
            final isLoading = _loading.contains(key);
            final isError = _error.contains(key);

            if (isError && bytes == null) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.broken_image,
                      color: Colors.grey,
                      size: 64,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      context.l10n.failedPreview,
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              );
            }

            if (isLoading && bytes == null) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(
                      width: 40,
                      height: 40,
                      child: CircularProgressIndicator(
                        color: kPrimaryColor,
                        strokeWidth: 3,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      context.l10n.loadingPreview,
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              );
            }

            if (bytes != null) {
              return InteractiveViewer(
                minScale: 0.5,
                maxScale: 4.0,
                child: Center(
                  child: Image.memory(
                    bytes,
                    fit: BoxFit.contain,
                    cacheWidth: kPreviewImageSize,
                    gaplessPlayback: true,
                    filterQuality: FilterQuality.high,
                    errorBuilder: (_, __, ___) => const Center(
                      child: Icon(
                        Icons.broken_image,
                        color: Colors.grey,
                        size: 64,
                      ),
                    ),
                  ),
                ),
              );
            }

            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}

class _PreviewCameraQueue {
  static const int _exclusivePriorityMax = 0;
  static const int _maxParallelPreloads = 2;

  final List<_QueuedPreviewTask> _pending = <_QueuedPreviewTask>[];
  bool _exclusiveRunning = false;
  int _preloadsRunning = 0;
  bool _disposed = false;
  int _order = 0;

  Future<Uint8List?> schedule({
    required String key,
    required int priority,
    required Future<Uint8List?> Function() run,
  }) {
    if (_disposed) return Future<Uint8List?>.value(null);

    for (final task in _pending) {
      if (task.key == key) {
        if (priority < task.priority) task.priority = priority;
        _pump();
        return task.completer.future;
      }
    }

    final task = _QueuedPreviewTask(
      key: key,
      priority: priority,
      order: _order++,
      run: run,
    );
    _pending.add(task);
    _pump();
    return task.completer.future;
  }

  void promote(String key, int priority) {
    for (final task in _pending) {
      if (task.key == key && priority < task.priority) {
        task.priority = priority;
        break;
      }
    }
    _pump();
  }

  void cancelPendingPreloads({String? exceptKey}) {
    final cancelled = _pending
        .where(
          (task) =>
              task.priority > _exclusivePriorityMax && task.key != exceptKey,
        )
        .toList(growable: false);
    _pending.removeWhere((task) => cancelled.contains(task));
    for (final task in cancelled) {
      if (!task.completer.isCompleted) {
        task.completer.completeError(const _PreviewTaskCancelled());
      }
    }
    _pump();
  }

  void _pump() {
    if (_disposed || _exclusiveRunning) return;
    _pending.sort((a, b) {
      final priorityCompare = a.priority.compareTo(b.priority);
      if (priorityCompare != 0) return priorityCompare;
      return a.order.compareTo(b.order);
    });

    final exclusiveIndex = _pending.indexWhere(
      (task) => task.priority <= _exclusivePriorityMax,
    );
    if (exclusiveIndex >= 0) {
      // Visible previews are exclusive camera operations. If a
      // preload pair is already in flight, let that pair finish, then the new
      // high-priority task starts before any further preload.
      if (_preloadsRunning > 0) return;
      final task = _pending.removeAt(exclusiveIndex);
      _exclusiveRunning = true;
      unawaited(_runTask(task, preload: false));
      return;
    }

    while (_preloadsRunning < _maxParallelPreloads && _pending.isNotEmpty) {
      final task = _pending.removeAt(0);
      _preloadsRunning++;
      unawaited(_runTask(task, preload: true));
    }
  }

  Future<void> _runTask(
    _QueuedPreviewTask task, {
    required bool preload,
  }) async {
    try {
      final value = await task.run();
      if (!task.completer.isCompleted) task.completer.complete(value);
    } catch (error, stackTrace) {
      if (!task.completer.isCompleted) {
        task.completer.completeError(error, stackTrace);
      }
    } finally {
      if (preload) {
        _preloadsRunning--;
      } else {
        _exclusiveRunning = false;
      }
      _pump();
    }
  }

  void dispose() {
    _disposed = true;
    for (final task in _pending) {
      if (!task.completer.isCompleted) task.completer.complete(null);
    }
    _pending.clear();
  }
}

class _PreviewTaskCancelled implements Exception {
  const _PreviewTaskCancelled();
}

class _QueuedPreviewTask {
  _QueuedPreviewTask({
    required this.key,
    required this.priority,
    required this.order,
    required this.run,
  });

  final String key;
  int priority;
  final int order;
  final Future<Uint8List?> Function() run;
  final Completer<Uint8List?> completer = Completer<Uint8List?>();
}
