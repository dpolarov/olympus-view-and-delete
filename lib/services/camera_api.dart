import 'dart:async';

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:http/http.dart' as http;

import 'app_logger.dart';
import 'file_saver.dart' as file_saver;
import 'service_config.dart';

export 'filename_sanitizer.dart' show sanitizeFilename;

const String cameraIp = '192.168.0.10';
const String baseUrl = 'http://$cameraIp';

/// Test-only endpoint override: integration tests on an emulator point the
/// app at an in-process fake camera. When set, every URL built by
/// [CameraFile] and [CameraApi] uses it instead of [baseUrl]. The Host
/// headers keep [cameraIp], mirroring the real camera. Never set this
/// outside integration tests.
@visibleForTesting
String? debugCameraBaseUrlOverride;

String get _cameraBase => debugCameraBaseUrlOverride ?? baseUrl;

/// Android native link monitoring is only meaningful for the physical camera.
bool get usesPhysicalCameraEndpoint => debugCameraBaseUrlOverride == null;
const Duration timeout = kCameraRequestTimeout;
const Duration downloadTimeout = kCameraDownloadTimeout;

/// Maximum directory recursion depth in [CameraApi.listImages].
/// Protects against cycles / malformed camera responses that could
/// otherwise blow the stack.
const int _maxDirDepth = 8;

class CameraFile {
  final String directory;
  final String filename;
  final int size;
  final int attributes;
  final int dateRaw;
  final int timeRaw;
  final DateTime date;
  bool selected;

  CameraFile({
    required this.directory,
    required this.filename,
    required this.size,
    required this.attributes,
    required this.dateRaw,
    required this.timeRaw,
    required this.date,
    this.selected = false,
  });

  String get fullPath => '$directory/$filename';
  String get thumbnailUrl => '$_cameraBase/get_thumbnail.cgi?DIR=$fullPath';
  String get screennailUrl => '$_cameraBase/get_screennail.cgi?DIR=$fullPath';
  String resizeImgUrl([int size = kPreviewImageSize]) =>
      '$_cameraBase/get_resizeimg.cgi?DIR=$fullPath&size=$size';
  String get downloadUrl => '$_cameraBase$fullPath';
  String get downloadHistoryKey => '$fullPath|$size|$dateRaw|$timeRaw';

  String get sizeHuman {
    if (size < 1024) return '$size B';
    if (size < 1024 * 1024) return '${(size / 1024).toStringAsFixed(1)} KB';
    if (size < 1024 * 1024 * 1024) {
      return '${(size / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(size / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
  }

  /// Human-readable byte count, independent of a `CameraFile` instance.
  static String formatSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
  }

  String get dateStr {
    return '${date.year.toString().padLeft(4, '0')}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
  }

  String get dateTimeStr {
    return '$dateStr '
        '${date.hour.toString().padLeft(2, '0')}:'
        '${date.minute.toString().padLeft(2, '0')}';
  }

  /// Decode FAT packed date/time. Returns `null` if the record is invalid
  /// (zero month/day, out-of-range fields) so the caller can skip it
  /// instead of silently materialising a wrapped date (e.g. month=0 → Dec prev year).
  static DateTime? decodeFatDateTime(int dateVal, int timeVal) {
    final year = ((dateVal >> 9) & 0x7F) + 1980;
    final month = (dateVal >> 5) & 0x0F;
    final day = dateVal & 0x1F;
    final hours = (timeVal >> 11) & 0x1F;
    final minutes = (timeVal >> 5) & 0x3F;
    final seconds = (timeVal & 0x1F) * 2;
    if (month < 1 || month > 12) return null;
    if (day < 1 || day > 31) return null;
    if (hours > 23 || minutes > 59 || seconds > 59) return null;
    return DateTime(year, month, day, hours, minutes, seconds);
  }
}

/// A failed directory read is not proof of an empty memory card.
class CameraListException implements Exception {
  const CameraListException(this.reason);
  final String reason;

  @override
  String toString() => 'Camera list read failed: $reason';
}

class CameraApi {
  /// Creates a camera API client. Pass [client] to inject a mock/fake
  /// `http.Client` in tests; production code uses the default real client.
  CameraApi({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Map<String, String> get _headers => {
    'User-Agent': 'OI.Share v2',
    'Host': cameraIp,
    'Connection': 'Keep-Alive',
  };

  /// Test if camera is reachable.
  ///
  /// [timeout] controls how long to wait for a reply. Use a short value
  /// (e.g. 1.5s) for the initial startup probe so the error screen appears
  /// quickly when no camera is on the network.
  Future<bool> testConnection({Duration timeout = kCameraProbeTimeout}) async {
    try {
      final response = await _client
          .get(Uri.parse('$_cameraBase/get_caminfo.cgi'), headers: _headers)
          .timeout(timeout);
      return response.statusCode == 200 &&
          RegExp(r'<model>\s*[^<\s][^<]*</model>', caseSensitive: false)
              .hasMatch(response.body);
    } catch (e) {
      AppLogger.debug('testConnection failed: $e', name: 'camera_api');
      return false;
    }
  }

  /// Get camera model info
  Future<Map<String, String>> getCameraInfo() async {
    final resp = await _client
        .get(Uri.parse('$_cameraBase/get_caminfo.cgi'), headers: _headers)
        .timeout(timeout);
    final info = <String, String>{};
    // Parse simple XML tags
    final regex = RegExp(r'<(\w+)>([^<]*)</\1>');
    for (final match in regex.allMatches(resp.body)) {
      info[match.group(1)!] = match.group(2)!;
    }
    return info;
  }

  /// Switch camera mode: play, rec, shutter
  Future<void> switchMode(String mode) async {
    await _client
        .get(
          Uri.parse('$_cameraBase/switch_cammode.cgi?mode=$mode'),
          headers: _headers,
        )
        .timeout(timeout);
  }

  /// Recursively list images starting from a directory (like olympus-wifi)
  /// Uses get_imglist.cgi; directories (attrib & 16) are traversed recursively.
  /// If [onBatch] is provided, each directory's files are reported immediately
  /// so the UI can display them progressively.
  /// [depth] guards against pathologically deep / cyclic responses.
  Future<List<CameraFile>> listImages(
    String dir, {
    void Function(List<CameraFile>)? onBatch,
    int depth = 0,
  }) async {
    if (depth > _maxDirDepth) {
      throw const CameraListException('directory depth exceeded');
    }
    http.Response resp;
    try {
      resp = await _client
          .get(
            Uri.parse('$_cameraBase/get_imglist.cgi?DIR=$dir'),
            headers: _headers,
          )
          .timeout(timeout);
    } catch (e) {
      AppLogger.warning(
        'listImages($dir) request failed: $e',
        name: 'camera_api',
      );
      throw CameraListException('transport ${e.runtimeType}');
    }

    if (resp.statusCode != 200) {
      throw CameraListException('HTTP ${resp.statusCode}');
    }

    final files = <CameraFile>[];
    final immediateFiles = <CameraFile>[];
    final subDirs = <String>[];
    final lines = resp.body.trim().split(RegExp(r'\r?\n'));
    var recognized = false;

    for (final line in lines) {
      final trimmed = line.trim();
      if (trimmed.isEmpty) continue;
      if (RegExp(r'^VER[_, ]?\d', caseSensitive: false).hasMatch(trimmed)) {
        recognized = true;
        continue;
      }

      final parts = trimmed.split(',');
      if (parts.length < 6) continue;

      try {
        final dirName = parts[0].trim();
        final fileName = parts[1].trim();
        final size = int.parse(parts[2].trim());
        final attrib = int.parse(parts[3].trim());
        final dateRaw = int.parse(parts[4].trim());
        final timeRaw = int.parse(parts[5].trim());
        recognized = true;

        // Skip hidden (2), system (4), volume (8)
        if (attrib & 2 != 0 || attrib & 4 != 0 || attrib & 8 != 0) continue;

        if (attrib & 16 != 0) {
          // Directory — queue for recursive traversal
          subDirs.add('$dirName/$fileName');
        } else {
          final date = CameraFile.decodeFatDateTime(dateRaw, timeRaw);
          if (date == null) continue; // skip corrupt date records
          // Regular file
          final file = CameraFile(
            directory: dirName,
            filename: fileName,
            size: size,
            attributes: attrib,
            dateRaw: dateRaw,
            timeRaw: timeRaw,
            date: date,
          );
          immediateFiles.add(file);
        }
      } catch (e) {
        AppLogger.debug(
          'skipping malformed imglist record: $e',
          name: 'camera_api',
        );
        continue;
      }
    }

    if (!recognized) {
      throw const CameraListException('unrecognized directory response');
    }

    // Report this directory's files immediately
    if (immediateFiles.isNotEmpty) {
      files.addAll(immediateFiles);
      onBatch?.call(immediateFiles);
    }

    // Then recurse into subdirectories
    for (final subDir in subDirs) {
      final subFiles = await listImages(
        subDir,
        onBatch: onBatch,
        depth: depth + 1,
      );
      files.addAll(subFiles);
    }

    return files;
  }

  /// List all files on the camera.
  /// If [onBatch] is provided, files are reported progressively as each
  /// directory is scanned, allowing the UI to show results immediately.
  Future<List<CameraFile>> listAllFiles({
    void Function(List<CameraFile>)? onBatch,
  }) async {
    try {
      await switchMode('play');
    } catch (e, st) {
      // Non-fatal: camera may already be in play mode. Log for diagnostics.
      AppLogger.warning(
        'switchMode(play) failed (continuing)',
        name: 'camera_api',
        error: e,
        stackTrace: st,
      );
    }

    await Future.delayed(kCameraModeSwitchDelay);

    for (var attempt = 0; ; attempt++) {
      var emitted = false;
      try {
        final allFiles = await listImages('/DCIM', onBatch: (batch) {
          emitted = true;
          onBatch?.call(batch);
        });
        // A valid empty directory is allowed after the wake retries.
        if (allFiles.isNotEmpty || attempt >= 2) {
          allFiles.sort((a, b) => b.date.compareTo(a.date));
          return allFiles;
        }
      } on CameraListException {
        // Never replay batches after a partial listing has been emitted.
        if (emitted || attempt >= 2) rethrow;
      }
      await Future<void>.delayed(const Duration(milliseconds: 500));
    }
  }

  /// Delete a single file. Returns `true` only on HTTP 200.
  Future<bool> deleteFile(CameraFile file) async {
    try {
      final resp = await _client
          .get(
            Uri.parse('$_cameraBase/exec_erase.cgi?DIR=${file.fullPath}'),
            headers: _headers,
          )
          .timeout(timeout);
      // Olympus returns 200 on success; 403/500 etc on failure.
      if (resp.statusCode != 200) return false;
      // Some firmware responds with a body containing error text — treat as failure.
      final body = resp.body.toLowerCase();
      if (body.contains('error') || body.contains('fail')) return false;
      return true;
    } catch (e) {
      AppLogger.warning(
        'deleteFile(${file.fullPath}) failed: $e',
        name: 'camera_api',
      );
      return false;
    }
  }

  /// Delete multiple files with progress callback
  Future<({int success, int failed})> deleteFiles(
    List<CameraFile> files, {
    void Function(int done, int total, String filename)? onProgress,
  }) async {
    int success = 0;
    int failed = 0;
    for (int i = 0; i < files.length; i++) {
      onProgress?.call(i + 1, files.length, files[i].filename);
      final ok = await deleteFile(files[i]);
      if (ok) {
        success++;
      } else {
        failed++;
      }
      if (i < files.length - 1) {
        await Future.delayed(const Duration(milliseconds: 200));
      }
    }
    return (success: success, failed: failed);
  }

  /// Download file bytes
  ///
  /// Throws on a non-200 response so callers never save a camera error page
  /// (HTML, empty body) as if it were the photo.
  Future<List<int>> downloadFile(CameraFile file) async {
    final resp = await _client
        .get(Uri.parse(file.downloadUrl), headers: _headers)
        .timeout(downloadTimeout);
    if (resp.statusCode != 200) {
      AppLogger.warning(
        'downloadFile(${file.fullPath}) failed: HTTP ${resp.statusCode}',
        name: 'camera_api',
      );
      throw Exception('HTTP ${resp.statusCode}');
    }
    return resp.bodyBytes;
  }

  Future<String> downloadAndSave(CameraFile file, String directory) async {
    final request = http.Request('GET', Uri.parse(file.downloadUrl))
      ..headers.addAll(_headers);
    final response = await _client.send(request).timeout(downloadTimeout);
    if (response.statusCode != 200) {
      await response.stream.listen(null).cancel();
      throw StateError('HTTP ${response.statusCode}');
    }
    return file_saver.saveStreamToDevice(
      file.filename,
      response.stream.timeout(downloadTimeout),
      directory,
      expectedSize: file.size > 0 ? file.size : response.contentLength,
    );
  }

  /// Download multiple files with progress callback
  /// Returns (success, failed, savedPaths)
  Future<({int success, int failed, List<String> savedPaths})> downloadFiles(
    List<CameraFile> files,
    String saveDirPath, {
    void Function(int done, int total, String filename)? onProgress,
    Future<void> Function(CameraFile file, String savedPath)? onFileSaved,
  }) async {
    int success = 0;
    int failed = 0;
    final savedPaths = <String>[];
    for (int i = 0; i < files.length; i++) {
      onProgress?.call(i, files.length, files[i].filename);
      try {
        final savedPath = await downloadAndSave(files[i], saveDirPath);
        savedPaths.add(savedPath);
        if (onFileSaved != null) {
          try {
            await onFileSaved(files[i], savedPath);
          } catch (e, st) {
            AppLogger.warning(
              'download history update failed for ${files[i].filename}',
              name: 'camera_api',
              error: e,
              stackTrace: st,
            );
          }
        }
        success++;
      } catch (e, st) {
        AppLogger.warning(
          'download/save failed for ${files[i].filename}',
          name: 'camera_api',
          error: e,
          stackTrace: st,
        );
        failed++;
      }
      onProgress?.call(i + 1, files.length, files[i].filename);
    }
    return (success: success, failed: failed, savedPaths: savedPaths);
  }

  /// Get unique date strings from files
  static List<String> getUniqueDates(List<CameraFile> files) {
    final dates = <String>{};
    for (final f in files) {
      dates.add(f.dateStr);
    }
    final sorted = dates.toList()..sort();
    return sorted.reversed.toList();
  }

  /// Filter files by date string "YYYY-MM-DD"
  static List<CameraFile> filterByDate(List<CameraFile> files, String date) {
    return files.where((f) => f.dateStr == date).toList();
  }

  /// Filter files by date range
  static List<CameraFile> filterByDateRange(
    List<CameraFile> files,
    DateTime? from,
    DateTime? to,
  ) {
    return files.where((f) {
      final fd = DateTime(f.date.year, f.date.month, f.date.day);
      if (from != null) {
        final fromDay = DateTime(from.year, from.month, from.day);
        if (fd.isBefore(fromDay)) return false;
      }
      if (to != null) {
        final toDay = DateTime(to.year, to.month, to.day);
        if (fd.isAfter(toDay)) return false;
      }
      return true;
    }).toList();
  }

  void dispose() {
    _client.close();
  }
}
