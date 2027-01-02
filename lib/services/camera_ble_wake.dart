import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';

import 'camera_api.dart';

/// BLE only prepares the camera. The existing Wi-Fi and HTTP checks must still pass.
class CameraBleWake {
  static const _channel = MethodChannel('com.flynew.photomanager/ble');
  static CameraBleWake? _owner;
  static String lastAttempt = '—';
  bool _cancelled = false;
  bool get active => identical(_owner, this);

  static bool supported(String name, String code) =>
      !kIsWeb &&
      defaultTargetPlatform == TargetPlatform.android &&
      usesPhysicalCameraEndpoint &&
      name.trim().isNotEmpty &&
      code.isNotEmpty &&
      utf8.encode(code).length <= 12;

  Future<void> cancel() async {
    if (!active) return;
    _cancelled = true;
    try {
      await _channel.invokeMethod<void>('cancel');
    } on PlatformException {
      // Native activity teardown also releases the scanner and GATT.
    } on MissingPluginException {
      // The Flutter engine has already detached.
    }
  }

  Future<String> prepare({
    required String ssid,
    required String name,
    required String passcode,
    required ValueChanged<String> onStage,
  }) async {
    if (!supported(name, passcode)) return 'skip';
    if (_owner != null) return 'busy';
    _owner = this;
    _cancelled = false;
    final stages = <String>[];
    String finish(String result) {
      final outcome = _cancelled ? 'cancelled' : result;
      lastAttempt = [...stages, outcome].join(' → ');
      return outcome;
    }

    void stage(String value) {
      if (_cancelled || !active) return;
      if (stages.isEmpty || stages.last != value) stages.add(value);
      lastAttempt = stages.join(' → ');
      onStage(value);
    }

    _channel.setMethodCallHandler((call) async {
      if (call.method == 'stage' && call.arguments is String) {
        stage(call.arguments as String);
      }
    });
    try {
      final sdk = await _channel.invokeMethod<int>('sdk');
      if (sdk == null) return 'skip';
      if (await _channel.invokeMethod<bool>('connected', ssid) == true) {
        return finish('connected');
      }
      if (_cancelled) return finish('cancelled');
      stage('scan');
      if (sdk >= 31) {
        final permissions = await [
          Permission.bluetoothScan,
          Permission.bluetoothConnect,
        ].request();
        if (permissions[Permission.bluetoothScan]?.isGranted != true ||
            permissions[Permission.bluetoothConnect]?.isGranted != true) {
          return finish('permission');
        }
      } else if (!(await Permission.location.request()).isGranted) {
        return finish('permission');
      }
      if (_cancelled) return finish('cancelled');
      final result = await _channel.invokeMethod<String>('wake', {
        'name': name,
        'passcode': passcode,
      });
      return finish(result ?? 'unavailable');
    } catch (_) {
      // Never include channel arguments, QR contents or native error text.
      return finish('unavailable');
    } finally {
      _channel.setMethodCallHandler(null);
      _owner = null;
    }
  }
}
