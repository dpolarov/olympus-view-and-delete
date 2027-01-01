import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';

import 'camera_api.dart';

class BackgroundDownloadService {
  BackgroundDownloadService._();

  static const MethodChannel _channel = MethodChannel(
    'com.flynew.photomanager/background_download',
  );

  // HomeScreen refreshes downloaded-file history before asking whether the
  // native service is still running. The native worker writes the final
  // history key immediately before it switches isRunning to false, so without
  // a short completion grace the UI can observe the old history snapshot and
  // then stop polling on the same tick. Keep reporting "running" briefly after
  // the first native false transition; the next polling tick then refreshes the
  // final key before the monitor is allowed to stop.
  static const Duration _completionGrace = Duration(seconds: 5);
  static bool _observedRunning = false;
  static DateTime? _completionGraceUntil;
  static final ValueNotifier<int> historyRevision = ValueNotifier(0);
  static int _nativeRevision = -1;

  static bool get isSupported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  static Future<Map<String, dynamic>> status() async {
    if (!isSupported) return {};
    final state =
        await _channel.invokeMapMethod<String, dynamic>('queueStatus') ?? {};
    final revision =
        state['historyRevision'] as int? ?? state['done'] as int? ?? 0;
    if (revision != _nativeRevision) {
      _nativeRevision = revision;
      historyRevision.value++;
    }
    return state;
  }

  static Future<void> enqueue(List<CameraFile> files) async {
    if (!await isRunning()) await Permission.notification.request();
    try {
      await start(files);
    } on PlatformException catch (error) {
      if (error.code != 'storage_permission_required') rethrow;
      if (!(await Permission.storage.request()).isGranted) rethrow;
      await start(files);
    }
  }

  static Future<void> cancelQueue() =>
      _channel.invokeMethod<void>('cancelQueue');

  static Future<void> resumeQueue() => enqueue([]);

  static Future<void> start(List<CameraFile> files) async {
    if (!isSupported) {
      throw UnsupportedError('Background downloads are Android-only');
    }

    if (files.any((file) => file.source?.safe == false)) {
      throw PlatformException(code: 'camera_mismatch');
    }
    final items = files
        .map(
          (file) => <String, Object>{
            'url': file.downloadUrl,
            'filename': file.filename,
            'historyKey': file.downloadHistoryKey,
            'size': file.size,
            'dateRaw': file.dateRaw,
            'timeRaw': file.timeRaw,
            if (file.source?.slot case final int slot) 'slot': slot,
            if (file.source?.network case final String id) 'expectedNetwork': id,
          },
        )
        .toList(growable: false);

    await _channel.invokeMethod<void>('start', <String, String>{
      'itemsJson': jsonEncode(items),
    });
    _observedRunning = true;
    _completionGraceUntil = null;
  }

  static Future<bool> blocksDeletion() async {
    if (!isSupported) return false;
    try {
      return await isRunning() ||
          await _channel.invokeMethod<bool>('hasPendingDownloads') == true;
    } catch (_) {
      return true;
    }
  }

  static Future<bool> isRunning() async {
    if (!isSupported) return false;
    final nativeRunning =
        await _channel.invokeMethod<bool>('isRunning') ?? false;
    if (nativeRunning) {
      _observedRunning = true;
      _completionGraceUntil = null;
      return true;
    }

    final now = DateTime.now();
    if (_observedRunning) {
      _observedRunning = false;
      _completionGraceUntil = now.add(_completionGrace);
    }

    final graceUntil = _completionGraceUntil;
    if (graceUntil != null && now.isBefore(graceUntil)) return true;
    _completionGraceUntil = null;
    return false;
  }
}
