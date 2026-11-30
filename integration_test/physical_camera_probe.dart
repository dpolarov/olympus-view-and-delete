// Hardware probe target, never the product entry point. Defaults to read-only;
// explicit qa-request.json actions can create QA_ copies and cancel QA work.
// Uses the existing certificate; never clears data or deletes completed media.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:olympus_tg6_manager/services/background_download_service.dart';
import 'package:olympus_tg6_manager/services/camera_api.dart';
import 'package:olympus_tg6_manager/services/camera_image_validator.dart';
import 'package:olympus_tg6_manager/services/camera_wifi_connection.dart';
import 'package:olympus_tg6_manager/services/connection_history.dart';
import 'package:path_provider/path_provider.dart';
import 'package:wifi_iot/wifi_iot.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    const MaterialApp(
      home: Scaffold(body: Center(child: Text('Camera hardware QA probe'))),
    ),
  );
  final results = <String, Object?>{
    'time': DateTime.now().toUtc().toIso8601String(),
  };
  final directory = await getExternalStorageDirectory();
  final requestFile = File('${directory?.path}/qa-request.json');
  final request = await requestFile.exists()
      ? jsonDecode(await requestFile.readAsString()) as Map<String, dynamic>
      : <String, dynamic>{};
  results['action'] = request['action'] ?? 'read';
  try {
    if (request['action'] == 'credentials') {
      await _testCredentials(results);
    } else if (request['action'] == 'queue_status') {
      results['queueStatus'] = await BackgroundDownloadService.status();
    } else if (request['action'] == 'resume_offline') {
      results['queueBefore'] = await BackgroundDownloadService.status();
      try {
        await BackgroundDownloadService.start([]);
        results['resumeAccepted'] = true;
      } on PlatformException catch (error) {
        results['resumeRejected'] = error.code;
      }
      results['queueAfter'] = await BackgroundDownloadService.status();
    } else {
      await _probe(results, request);
    }
  } on PlatformException catch (error) {
    results['error'] = error.code;
  } catch (error) {
    results['error'] = error.runtimeType.toString();
  }
  if (directory != null) {
    await File('${directory.path}/qa-camera-probe.json')
        .writeAsString(const JsonEncoder.withIndent('  ').convert(results));
  }
}

Future<void> _testCredentials(Map<String, Object?> results) async {
  final before = await ConnectionHistory.load();
  results['savedCameraCountBefore'] = before.length;
  if (before.length >= 10) {
    results['blocked'] = 'history_full';
    return;
  }
  final ssid = 'physical-qa-${DateTime.now().microsecondsSinceEpoch}';
  const secret = 'qa-only-not-a-real-camera-password';
  try {
    await ConnectionHistory.save(
      SavedConnection(
        ssid: ssid,
        password: secret,
        btPasscode: 'qa-pin',
        lastConnected: DateTime.now(),
      ),
    );
    await ConnectionHistory.save(
      SavedConnection(
        ssid: ssid,
        password: '$secret-updated',
        btPasscode: 'qa-pin-updated',
        lastConnected: DateTime.now(),
      ),
    );
    final stored = (await ConnectionHistory.load())
        .where((entry) => entry.ssid == ssid)
        .toList();
    results['credentialRoundTrip'] =
        stored.length == 1 &&
        stored.single.password == '$secret-updated' &&
        stored.single.btPasscode == 'qa-pin-updated';
    await _inspectPrivatePreferences(results, secret);
  } finally {
    await ConnectionHistory.delete(ssid);
  }
  results['savedCameraCountAfter'] = (await ConnectionHistory.load()).length;
}

Future<void> _inspectPrivatePreferences(
  Map<String, Object?> results,
  String secret,
) async {
  final support = await getApplicationSupportDirectory();
  final preferences = Directory('${support.parent.path}/shared_prefs');
  final legacy = await File('${preferences.path}/FlutterSharedPreferences.xml')
      .readAsString();
  final vault = await File('${preferences.path}/camera_credential_vault.xml')
      .readAsString();
  results['legacyHistoryKeyRemoved'] = !legacy.contains(
    'name="flutter.connection_history"',
  );
  final keys = RegExp(r'<string name="([^"]+)"')
      .allMatches(vault)
      .map((match) => match[1])
      .toList();
  results['vaultContainsOnlyCiphertext'] =
      keys.length == 1 && keys.single == 'ciphertext';
  results['testSecretAbsentFromPrivatePrefs'] =
      !vault.contains(secret) && !legacy.contains(secret);
  // Only booleans leave the app. Never write preference XML, passwords or PINs.
}

Future<void> _probe(
  Map<String, Object?> results,
  Map<String, dynamic> request,
) async {
  final model =
      request['model'] ??
      const String.fromEnvironment('QA_CAMERA_MODEL', defaultValue: 'OM-1');
  final history = await ConnectionHistory.load();
  final saved = history.where((entry) => entry.cameraName == model).firstOrNull;
  if (saved == null) throw StateError('No saved test camera');
  results['savedCameraFound'] = true;
  results['connected'] = await WiFiForIoTPlugin.connect(
    saved.ssid,
    password: saved.password,
    security: NetworkSecurity.WPA,
    withInternet: false,
    joinOnce: false,
  );
  if (results['connected'] != true) return;
  await CameraWifiConnection.bindConnected(saved.ssid);
  try {
    results['networkIdentityAvailable'] =
        await CameraWifiConnection.currentIdentity() != null;
  } on PlatformException catch (error) {
    results['identityError'] = error.code;
  }
  final api = CameraApi();
  try {
    await _inspect(api, results, request);
  } finally {
    api.dispose();
  }
}

Future<void> _inspect(
  CameraApi api,
  Map<String, Object?> results,
  Map<String, dynamic> request,
) async {
  final info = await api.getCameraInfo();
  results['cameraInfoFields'] = info.keys.toList();
  results['model'] = info['model'];
  results['firmware'] = info['version'] ?? info['firmwareversion'];
  final files = await api.listAllFiles();
  results['fileCount'] = files.length;
  results['largeVideoAvailable'] = files.any(
    (file) =>
        file.size > 1024 * 1024 * 1024 &&
        RegExp(r'\.(mov|mp4)$', caseSensitive: false).hasMatch(file.filename),
  );
  final samples = <Map<String, Object?>>[];
  results['samples'] = samples;
  for (final file in files.take(2)) {
    for (final url in [
      file.thumbnailUrl,
      file.screennailUrl,
      file.resizeImgUrl(),
    ]) {
      samples.add(await _inspectPreview(file, url));
    }
  }
  final action =
      request['action'] as String? ??
      const String.fromEnvironment('QA_ACTION', defaultValue: 'read');
  if (action == 'reference') {
    final selected = request['filenames'] as List? ?? [];
    final directory = await getExternalStorageDirectory();
    if (directory == null) return;
    for (final file in files.where(
      (file) => selected.contains(file.filename),
    )) {
      final response = await http.Client().send(
        http.Request('GET', Uri.parse(file.downloadUrl))
          ..headers.addAll({'User-Agent': 'OI.Share v2', 'Host': cameraIp}),
      );
      if (response.statusCode != 200) throw StateError('Reference HTTP error');
      final destination = File(
        '${directory.path}/qa-reference.${file.filename.split('.').last}',
      );
      await response.stream.pipe(destination.openWrite());
    }
    results['referencesSaved'] = true;
    return;
  }
  if (action != 'read') await _testDownloads(files, action, results);
}

const _downloads = MethodChannel('com.flynew.photomanager/background_download');

Future<void> _testDownloads(
  List<CameraFile> files,
  String action,
  Map<String, Object?> results,
) async {
  final before = await BackgroundDownloadService.status();
  results['queueBefore'] = before;
  if (action == 'resume' || action == 'wrong_camera') {
    if (before['recoverable'] != true) return;
    try {
      await BackgroundDownloadService.start([]);
      results['resumeAccepted'] = true;
    } on PlatformException catch (error) {
      results['resumeRejected'] = error.code;
    }
    if (action == 'wrong_camera' || results['resumeAccepted'] != true) return;
    await _waitForQueue(results);
    return;
  }
  if (before['running'] == true || before['recoverable'] == true) return;
  final selected = action == 'force_stop_after_one'
      ? [
          files.where((file) => file.filename.endsWith('.JPG')).first,
          (List.of(files)..sort((a, b) => b.size.compareTo(a.size))).first,
        ]
      : action == 'burst'
      ? files.where((file) => file.filename.endsWith('.JPG')).take(20).toList()
      : action == 'download'
      ? [
          for (final extension in ['JPG', 'ORF'])
            files
                .where((file) => file.filename.endsWith('.$extension'))
                .firstOrNull,
        ].whereType<CameraFile>().toList()
      : (List.of(
          files,
        )..sort((a, b) => b.size.compareTo(a.size))).take(2).toList();
  results['downloadSizes'] = selected.map((file) => file.size).toList();
  final items = selected
      .map(
        (file) => {
          'url': file.downloadUrl,
          'filename': 'QA_${file.filename}',
          'historyKey': 'physical-qa|${file.downloadHistoryKey}',
          'size': file.size,
        },
      )
      .toList();
  if (action == 'burst') {
    await _downloads.invokeMethod<void>('start', {
      'itemsJson': jsonEncode(items.take(10).toList()),
    });
  }
  await _downloads.invokeMethod<void>('start', {
    'itemsJson': jsonEncode(items),
  });
  if (action == 'burst') {
    await _downloads.invokeMethod<void>('start', {
      'itemsJson': jsonEncode(items.take(5).toList()),
    });
  }
  await Future<void>.delayed(const Duration(milliseconds: 300));
  results['queueActive'] = await BackgroundDownloadService.status();
  if (action == 'force_stop_after_one') {
    for (var attempt = 0; attempt < 120; attempt++) {
      final state = await BackgroundDownloadService.status();
      if ((state['done'] as int? ?? 0) >= 1 && state['running'] == true) {
        results['queueActive'] = state;
        return;
      }
      await Future<void>.delayed(const Duration(milliseconds: 200));
    }
    results['didNotReachCheckpoint'] = true;
    return;
  }
  if (action == 'force_stop' || action == 'network_loss') return;
  if (action == 'cancel' || action == 'cancel_reenqueue') {
    final timer = Stopwatch()..start();
    await BackgroundDownloadService.cancelQueue();
    results['cancelCallMilliseconds'] = timer.elapsedMilliseconds;
    if (action == 'cancel_reenqueue') {
      await _downloads.invokeMethod<void>('start', {
        'itemsJson': jsonEncode(items),
      });
      await Future<void>.delayed(const Duration(milliseconds: 100));
      await BackgroundDownloadService.cancelQueue();
    }
  }
  await _waitForQueue(results);
}

Future<void> _waitForQueue(Map<String, Object?> results) async {
  for (var attempt = 0; attempt < 600; attempt++) {
    final status = await BackgroundDownloadService.status();
    if (status['running'] != true) {
      results['queueAfter'] = status;
      return;
    }
    await Future<void>.delayed(const Duration(milliseconds: 500));
  }
  results['queueTimeout'] = true;
}

Future<Map<String, Object?>> _inspectPreview(
  CameraFile file,
  String url,
) async {
  final timer = Stopwatch()..start();
  final result = <String, Object?>{
    'extension': file.filename.split('.').last,
    'endpoint': Uri.parse(url).path,
  };
  try {
    final response = await http
        .get(
          Uri.parse(url),
          headers: {
            'User-Agent': 'OI.Share v2',
            'Host': cameraIp,
            'Connection': 'close',
          },
        )
        .timeout(const Duration(seconds: 10));
    result.addAll({
      'status': response.statusCode,
      'bytes': response.bodyBytes.length,
      'contentLength': response.contentLength,
      'completeJpeg': isCompleteCameraJpeg(response.bodyBytes),
    });
    final codec = await ui.instantiateImageCodec(response.bodyBytes);
    final frame = await codec.getNextFrame();
    result.addAll({'width': frame.image.width, 'height': frame.image.height});
    frame.image.dispose();
    codec.dispose();
  } catch (error) {
    result['error'] = error.runtimeType.toString();
  }
  result['milliseconds'] = timer.elapsedMilliseconds;
  return result;
}
