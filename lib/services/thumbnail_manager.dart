import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'app_logger.dart';
import 'camera_api.dart' show cameraIp;
import 'camera_image_validator.dart';
import 'file_type_filter.dart';
import 'image_cache.dart';
import 'service_config.dart';

/// Manages thumbnail loading with concurrency limit and priority for visible items.
class ThumbnailManager {
  static final ThumbnailManager instance = ThumbnailManager._();
  ThumbnailManager._({http.Client? client})
      : _client = client ?? http.Client();

  /// Isolated manager with an injected [client] for tests only.
  /// Production code must use [instance].
  @visibleForTesting
  factory ThumbnailManager.forTesting({http.Client? client}) =>
      ThumbnailManager._(client: client);

  static const int _maxConcurrent = kMaxConcurrentThumbs;
  static const int _maxAttempts = 3;

  /// Max number of thumbnails kept in the in-memory LRU cache. Disk cache
  /// handles persistence; this just bounds RAM for very large libraries.
  static const int _maxMemCache = kMaxMemThumbs;

  /// Max total bytes kept in the in-memory cache (second RAM cap).
  static const int _maxMemBytes = kMaxMemThumbBytes;
  int _active = 0;
  int _generation = 0;
  int _networkPauseCount = 0;
  final List<_Request> _queue = [];
  // LinkedHashMap keeps insertion order — we use it for LRU by re-inserting
  // on access (see [load]).
  final Map<String, Uint8List> _cache = <String, Uint8List>{};
  // Running total of bytes held in [_cache], kept in sync on insert/evict.
  int _cacheBytes = 0;
  final Map<String, _Request> _inflight = {};
  final http.Client _client;

  int _visibleStart = 0;
  int _visibleEnd = 20;

  bool get _networkPaused => _networkPauseCount > 0;

  // Bounded, in-memory diagnostics also available in signed release builds.
  // Never record credentials, image names, full URLs or response bodies.
  final List<String> _events = [];
  int _httpRequests = 0;
  int _httpAccepted = 0;
  int _memoryHits = 0;
  int _diskHits = 0;
  int _diskErrors = 0;
  int _dropped = 0;

  void recordDiagnostic(String event) {
    _events.add('${DateTime.now().toIso8601String()} $event');
    if (_events.length > 60) _events.removeAt(0);
  }

  Map<String, String> get diagnostics => {
    'Pause count': '$_networkPauseCount',
    'Active requests': '$_active',
    'Queued requests': '${_queue.length}',
    'Waiting for disk': '${_queue.where((r) => !r.diskChecked).length}',
    'Visible range': '$_visibleStart..$_visibleEnd',
    'HTTP attempts': '$_httpRequests',
    'HTTP JPEG accepted': '$_httpAccepted',
    'Memory cache hits': '$_memoryHits',
    'Disk cache hits': '$_diskHits',
    'Disk cache errors': '$_diskErrors',
    'Dropped offscreen': '$_dropped',
    for (var i = 0; i < _events.length; i++) 'Event ${i + 1}': _events[i],
  };

  /// Update the currently visible item range so the queue can prioritize.
  void updateVisibleRange(int start, int end) {
    _visibleStart = start;
    _visibleEnd = end;
  }

  /// Pause starting new camera thumbnail HTTP requests.
  ///
  /// Pauses are reference-counted because full-screen preview and app lifecycle
  /// handling can overlap. Active requests may finish; if one fails while the
  /// network is paused, it is queued for retry instead of being reported as a
  /// permanent broken image.
  void pauseNetwork({String reason = 'unspecified'}) {
    _networkPauseCount++;
    recordDiagnostic('pause $reason count=$_networkPauseCount');
  }

  /// Release one network pause. Queued work resumes only after every owner that
  /// paused thumbnail traffic has released its pause.
  void resumeNetwork({String reason = 'unspecified'}) {
    if (_networkPauseCount == 0) return;
    _networkPauseCount--;
    recordDiagnostic('resume $reason count=$_networkPauseCount');
    if (_networkPaused) return;
    _processQueue();
  }

  /// Stable disk-cache identity for the low-resolution video fallback.
  ///
  /// Grid video previews normally have an explicit cache identity and use the
  /// camera's screennail endpoint. If that endpoint fails, PhotoGrid falls back
  /// to get_thumbnail.cgi without passing an imagePath. Persist that fallback
  /// too, so a problematic video never needs to re-download its tiny thumbnail
  /// on every gallery visit.
  String _effectiveImagePath(String url, String imagePath) {
    if (imagePath.isNotEmpty) return imagePath;
    final uri = Uri.tryParse(url);
    if (uri == null || !uri.path.endsWith('/get_thumbnail.cgi')) return '';
    final cameraPath = uri.queryParameters['DIR'];
    if (cameraPath == null || !isVideoCameraFile(cameraPath)) return '';
    return '$cameraPath|video-thumbnail-v1';
  }

  /// Olympus get_resizeimg is a still-image endpoint. For a movie the OPC
  /// protocol defines get_screennail as the JPEG preview and uses the movie's
  /// first frame. Keep the original URL as the in-memory/cache request key, but
  /// issue the network request to get_screennail for video files.
  String _effectiveFetchUrl(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null || !uri.path.endsWith('/get_resizeimg.cgi')) return url;
    final cameraPath = uri.queryParameters['DIR'];
    if (cameraPath == null || !isVideoCameraFile(cameraPath)) return url;
    return '${uri.scheme}://${uri.authority}/get_screennail.cgi?DIR=$cameraPath';
  }

  /// Try the preferred preview, then its alternate camera endpoint.
  /// A low-resolution fallback must not replace the preferred disk identity.
  Future<Uint8List?> loadWithFallback(
    String url,
    String fallbackUrl,
    int index, {
    String imagePath = '',
    bool Function()? isNeeded,
  }) async {
    final bytes = await load(
      url, index, imagePath: imagePath, isNeeded: isNeeded,
    );
    if (bytes != null || fallbackUrl == url || isNeeded?.call() == false) {
      return bytes;
    }
    recordDiagnostic('thumbnail fallback ${Uri.parse(fallbackUrl).path}');
    return load(
      fallbackUrl,
      index,
      imagePath: imagePath.startsWith('v2|') ? '$imagePath|fallback' : '',
      isNeeded: isNeeded,
    );
  }

  /// Request a thumbnail. Returns cached data immediately if available.
  /// [imagePath] is a stable cache identity for the camera file.
  Future<Uint8List?> load(String url, int index, {
    String imagePath = '', bool Function()? isNeeded,
  }) {
    final key = _memoryKey(url, imagePath);
    final cached = _cache.remove(key);
    if (cached != null) {
      _memoryHits++;
      // Re-insert to move to MRU end.
      _cache[key] = cached;
      return Future.value(cached);
    }
    final existing = _inflight[key];
    if (existing != null) {
      existing.addConsumer(isNeeded);
      existing.index = index;
      return existing.completer.future;
    }

    final cacheImagePath = _effectiveImagePath(url, imagePath);
    final completer = Completer<Uint8List?>();
    final request = _Request(
      url: url,
      index: index,
      completer: completer,
      imagePath: cacheImagePath,
      generation: _generation,
      // No imagePath means there is no disk lookup to wait for.
      diskChecked: cacheImagePath.isEmpty,
    )..addConsumer(isNeeded);
    _inflight[key] = request;
    _queue.add(request);

    // Try disk cache first even while network traffic is paused. This lets
    // already-cached previews remain available after the camera Wi-Fi drops.
    if (cacheImagePath.isNotEmpty) {
      unawaited(_tryDiskCache(request));
    } else {
      _processQueue();
    }
    return completer.future;
  }

  void _putInMemCache(String url, Uint8List bytes) {
    // If replacing an existing entry, drop its old size first.
    final previous = _cache.remove(url);
    if (previous != null) _cacheBytes -= previous.lengthInBytes;
    _cache[url] = bytes;
    _cacheBytes += bytes.lengthInBytes;
    // Evict oldest (LRU = first inserted) until within both caps. Keep at
    // least one entry so a single oversized thumbnail is still usable.
    while (_cache.length > 1 &&
        (_cache.length > _maxMemCache || _cacheBytes > _maxMemBytes)) {
      final oldestKey = _cache.keys.first;
      final removed = _cache.remove(oldestKey);
      if (removed != null) _cacheBytes -= removed.lengthInBytes;
    }
  }

  /// Number of thumbnails currently held in the in-memory cache.
  @visibleForTesting
  int get memCacheCount => _cache.length;

  /// Total bytes currently held in the in-memory cache.
  @visibleForTesting
  int get memCacheBytes => _cacheBytes;

  /// Test-only insertion into the in-memory LRU (bypasses the network).
  @visibleForTesting
  void debugPutInMemCache(String url, Uint8List bytes) =>
      _putInMemCache(url, bytes);

  Future<void> _tryDiskCache(_Request request) async {
    Uint8List? cached;
    try {
      cached = await ImageDiskCache.instance.get(request.imagePath, 'thumb');
    } catch (e) {
      _diskErrors++;
      recordDiagnostic('disk read error ${e.runtimeType}');
      AppLogger.debug(
        'thumb disk cache read failed: $e',
        name: 'thumbnail_manager',
      );
    } finally {
      // Always release the request into the queue, even on error — a failed
      // lookup must fall back to HTTP instead of stalling the completer.
      request.diskChecked = true;
    }

    if (request.generation != _generation) return;

    if (cached != null && isCompleteCameraJpeg(cached)) {
      _diskHits++;
      _putInMemCache(request.key, cached);
      if (!request.completer.isCompleted) request.completer.complete(cached);
      _queue.removeWhere((r) => identical(r, request));
      if (_inflight[request.key] == request) {
        _inflight.remove(request.key);
      }
      return;
    }

    if (cached != null) {
      AppLogger.debug(
        'discarding incomplete cached thumbnail for ${request.imagePath}',
        name: 'thumbnail_manager',
      );
    }
    _processQueue();
  }

  void _processQueue() {
    if (_networkPaused) return;
    // Drop requests that are very far from visible range.
    _queue.removeWhere((req) {
      if (req.hasConsumers ? !req.isNeeded : _distToVisible(req.index) > 60) {
        _dropped++;
        if (!req.completer.isCompleted) req.completer.complete(null);
        if (_inflight[req.key] == req) {
          _inflight.remove(req.key);
        }
        return true;
      }
      return false;
    });

    while (_active < _maxConcurrent && _queue.isNotEmpty) {
      // Sort: items closer to visible range first.
      _queue.sort(
          (a, b) => _distToVisible(a.index).compareTo(_distToVisible(b.index)));
      // Never start the HTTP fetch of a request whose disk-cache lookup has
      // not resolved yet: the disk read is cheap and, on a hit, makes the
      // fetch unnecessary — and a wasted slot starves the camera connection.
      final nextReady = _queue.indexWhere((req) => req.diskChecked);
      if (nextReady < 0) break;
      final req = _queue.removeAt(nextReady);
      _active++;
      unawaited(_fetch(req));
    }
  }

  int _distToVisible(int index) {
    if (index >= _visibleStart && index <= _visibleEnd) return 0;
    if (index < _visibleStart) return _visibleStart - index;
    return index - _visibleEnd;
  }

  Future<Uint8List?> _fetchValidBytes(String url) async {
    final fetchUrl = _effectiveFetchUrl(url);
    final endpoint = Uri.parse(fetchUrl).path;
    // One large-preview attempt, then let the gallery use its thumbnail fallback.
    final attempts = endpoint == '/get_thumbnail.cgi' ? _maxAttempts : 1;
    for (var attempt = 1; attempt <= attempts; attempt++) {
      try {
        _httpRequests++;
        final timer = Stopwatch()..start();
        recordDiagnostic('GET $endpoint attempt=$attempt');
        final abort = Completer<void>();
        final request = http.AbortableRequest(
          'GET',
          Uri.parse(fetchUrl),
          abortTrigger: abort.future,
        )..headers.addAll({
            'User-Agent': 'OI.Share v2',
            'Host': cameraIp,
            'Connection': 'Keep-Alive',
          });
        // A Future timeout alone leaves the underlying HTTP transfer alive.
        // Abort it before returning the slot to the gallery queue.
        final resp = await _client.send(request).then(http.Response.fromStream)
            .timeout(kCameraRequestTimeout, onTimeout: () {
          abort.complete();
          throw TimeoutException('Thumbnail request timed out');
        });

        recordDiagnostic('HTTP $endpoint status=${resp.statusCode} bytes=${resp.bodyBytes.length} expected=${resp.contentLength} ms=${timer.elapsedMilliseconds}');
        if (resp.statusCode == 200 && resp.bodyBytes.isNotEmpty) {
          final bytes = Uint8List.fromList(resp.bodyBytes);
          if (isCompleteCameraJpeg(
            bytes,
            expectedLength: resp.contentLength,
          )) {
            _httpAccepted++;
            recordDiagnostic('JPEG accepted $endpoint');
            return bytes;
          }
          recordDiagnostic('JPEG rejected $endpoint');
          AppLogger.debug(
            'incomplete thumbnail response for $fetchUrl '
            '(${bytes.lengthInBytes} bytes, attempt $attempt)',
            name: 'thumbnail_manager',
          );
        } else {
          AppLogger.debug(
            'thumbnail HTTP ${resp.statusCode} for $fetchUrl (attempt $attempt)',
            name: 'thumbnail_manager',
          );
        }
      } catch (e) {
        recordDiagnostic('GET $endpoint error=${e.runtimeType}');
        AppLogger.debug(
          'thumbnail fetch failed for $fetchUrl (attempt $attempt): $e',
          name: 'thumbnail_manager',
        );
      }

      // If the app/background lifecycle paused network traffic while this
      // request was already active, stop retrying on whatever Wi-Fi Android
      // switched to. _fetch() will park the request until the camera network is
      // verified again.
      if (_networkPaused) return null;

      if (attempt < attempts) {
        await Future.delayed(Duration(milliseconds: 150 * attempt));
      }
    }
    return null;
  }

  Future<void> _fetch(_Request req) async {
    var requeued = false;
    try {
      final bytes = await _fetchValidBytes(req.url);
      if (req.generation != _generation) return;

      if (bytes != null) {
        _putInMemCache(req.key, bytes);
        if (req.imagePath.isNotEmpty) {
          try {
            // A thumbnail is considered successfully loaded only after its
            // persistent cache write completes. If Android backgrounds the app
            // immediately afterwards, every image that was shown is already on
            // disk instead of relying on a best-effort fire-and-forget write.
            await ImageDiskCache.instance.put(req.imagePath, 'thumb', bytes);
          } catch (e) {
            _diskErrors++;
            recordDiagnostic('disk write error ${e.runtimeType}');
            AppLogger.debug(
              'thumb disk cache put failed: $e',
              name: 'thumbnail_manager',
            );
          }
        }
        if (!req.completer.isCompleted) req.completer.complete(bytes);
      } else if (_networkPaused && !req.completer.isCompleted) {
        _queue.add(req);
        requeued = true;
      } else if (!req.completer.isCompleted) {
        req.completer.complete(null);
      }
    } finally {
      _active--;
      if (_active < 0) _active = 0;
      if (!requeued && _inflight[req.key] == req) {
        _inflight.remove(req.key);
      }
      _processQueue();
    }
  }

  /// Clear all in-memory cache and pending requests.
  ///
  /// Persistent disk-cached images are intentionally retained. Active HTTP
  /// calls are allowed to finish, but [_generation] prevents their old
  /// responses from entering a freshly reloaded gallery. We intentionally keep
  /// [_active] unchanged so old requests cannot make the concurrency counter
  /// negative when they complete.
  void clear() {
    _generation++;
    _visibleStart = 0;
    _visibleEnd = 20;
    recordDiagnostic('gallery clear generation=$_generation');
    _cache.clear();
    _cacheBytes = 0;
    for (final req in _queue) {
      if (!req.completer.isCompleted) req.completer.complete(null);
    }
    _queue.clear();
    for (final request in _inflight.values) {
      if (!request.completer.isCompleted) request.completer.complete(null);
    }
    _inflight.clear();
  }
}

String _memoryKey(String url, String path) =>
    path.startsWith('v2|') ? '$path|$url' : url;

class _Request {
  String get key => _memoryKey(url, imagePath);

  final String url;
  int index;
  final List<bool Function()> _consumers = [];
  bool _unconditional = false;

  void addConsumer(bool Function()? consumer) {
    if (consumer == null) {
      _unconditional = true;
    } else {
      _consumers.add(consumer);
    }
  }

  bool get hasConsumers => _consumers.isNotEmpty;
  bool get isNeeded => _unconditional || _consumers.any((consumer) => consumer());

  final String imagePath;
  final int generation;
  final Completer<Uint8List?> completer;

  /// True once this request's disk-cache lookup has resolved. The queue must
  /// not start the HTTP fetch of an unchecked request: doing so races the
  /// (cheap) disk read and can waste a scarce camera connection on data we
  /// already have on disk.
  bool diskChecked;

  _Request({
    required this.url,
    required this.index,
    required this.completer,
    required this.generation,
    this.imagePath = '',
    this.diskChecked = true,
  });
}
