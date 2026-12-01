import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

import 'filename_sanitizer.dart';

const MethodChannel _mediaStoreChannel =
    MethodChannel('com.flynew.photomanager/media_store');

Future<String> saveFileToDevice(
    String filename, List<int> bytes, String? dirPath) async {
  final safe = sanitizeFilename(filename);

  if (Platform.isAndroid) {
    return _saveAndroid(safe, bytes);
  }

  final dir = dirPath ?? await getSaveDirectory();
  await ensureDirectory(dir);
  final filePath = '$dir/$safe';
  final file = File(filePath);
  await file.writeAsBytes(bytes, flush: true);
  return filePath;
}

Future<String> _saveAndroid(String filename, List<int> bytes) async {
  Future<String> invoke() async {
    final location = await _mediaStoreChannel.invokeMethod<String>(
      'saveCameraFile',
      <String, Object>{
        'filename': filename,
        'bytes': Uint8List.fromList(bytes),
      },
    );
    if (location == null || location.isEmpty) {
      throw const FileSystemException('Android did not return a saved location');
    }
    return location;
  }

  try {
    return await invoke();
  } on PlatformException catch (error) {
    if (error.code != 'storage_permission_required') rethrow;

    final status = await Permission.storage.request();
    if (!status.isGranted) {
      throw const FileSystemException(
        'Storage permission is required on Android 9 and older',
      );
    }
    return invoke();
  }
}

Future<String> getSaveDirectory() async {
  if (Platform.isAndroid) {
    return 'DCIM/OlympusView';
  }

  final appDir = await getApplicationDocumentsDirectory();
  return '${appDir.path}/OlympusView';
}

Future<void> ensureDirectory(String path) async {
  if (Platform.isAndroid) return;

  final dir = Directory(path);
  if (!await dir.exists()) {
    await dir.create(recursive: true);
  }
}

Future<String> saveStreamToDevice(String filename, Stream<List<int>> stream,
    String? dirPath, {int? expectedSize}) async {
  final safe = sanitizeFilename(filename);
  final dir = Platform.isAndroid
      ? await getTemporaryDirectory()
      : Directory(dirPath ?? await getSaveDirectory());
  await dir.create(recursive: true);
  final staging = await dir.createTemp('.camera-transfer-');
  final temporary = File('${staging.path}/$safe');
  try {
    final sink = temporary.openWrite();
    var count = 0;
    try {
      await for (final chunk in stream) {
        count += chunk.length;
        sink.add(chunk);
        await sink.flush();
      }
    } finally {
      await sink.close();
    }
    if (count == 0 || (expectedSize != null && count != expectedSize)) {
      throw const FileSystemException('Incomplete camera download');
    }
    if (!Platform.isAndroid) {
      return (await temporary.rename('${dir.path}/$safe')).path;
    }
    Future<String> save() async {
      final result = await _mediaStoreChannel.invokeMethod<String>(
        'saveCameraFileFromPath',
        {'filename': safe, 'path': temporary.path},
      );
      if (result == null || result.isEmpty) {
        throw const FileSystemException('Android did not save file');
      }
      return result;
    }

    try {
      return await save();
    } on PlatformException catch (error) {
      if (error.code != 'storage_permission_required') rethrow;
      if (!(await Permission.storage.request()).isGranted) rethrow;
      return await save();
    }
  } finally {
    await staging.delete(recursive: true);
  }
}
