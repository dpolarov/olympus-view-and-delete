import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:wifi_iot/wifi_iot.dart';

import 'camera_api.dart';

/// Uses the camera network on Android devices with simultaneous Wi-Fi links.
class CameraWifiConnection {
  static const _channel = MethodChannel(
    'com.flynew.photomanager/background_download',
  );
  static String? expectedIdentity;
  static final galleryConnectionRevision = ValueNotifier<int>(0);

  static void galleryReachable() => galleryConnectionRevision.value++;

  static Future<void> openWifiSettings() =>
      _channel.invokeMethod<void>('openWifiSettings');

  static bool get _android =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  // Status display only; never used to authorize a download or bind traffic.
  static Future<bool?> isCameraLinkAvailable() async {
    if (!_android) return null;
    try {
      return await _channel.invokeMethod<bool>('cameraLinkAvailable', {
        'expected': expectedIdentity,
      });
    } catch (_) {
      return null;
    }
  }

  static Future<String?> currentIdentity() async {
    if (_android) {
      return _channel.invokeMethod<String>('cameraNetworkIdentity');
    }
    return WiFiForIoTPlugin.getSSID();
  }

  static Future<void> bindConnected(String ssid) async {
    await WiFiForIoTPlugin.forceWifiUsage(true);
    if (_android) {
      expectedIdentity = await _channel.invokeMethod<String>(
        'confirmCameraNetwork',
        {'ssid': ssid},
      );
    }
  }

  /// Save a system-managed profile before trying to reach the camera.
  /// Android 11+ requires a user confirmation in Settings.
  static Future<bool> saveSystemNetwork(
    String ssid,
    String password,
    String security,
  ) async {
    if (!_android) return true;
    return await _channel.invokeMethod<bool>('saveCameraNetwork', {
      'ssid': ssid,
      'password': password,
      'security': security,
    }) ?? false;
  }

  static Future<void> waitForCamera() async {
    final api = CameraApi();
    try {
      for (var attempt = 0; attempt < 8; attempt++) {
        if (await api.testConnection(timeout: const Duration(seconds: 2))) {
          return;
        }
        await Future<void>.delayed(const Duration(milliseconds: 500));
      }
      throw StateError('Camera did not respond with valid model information');
    } finally {
      api.dispose();
    }
  }

  static Future<bool> restore(String expected) async {
    if (_android) {
      final identity = await _channel.invokeMethod<String>(
        'bindCameraNetwork',
        {'expected': expected},
      );
      return identity == expected;
    }
    if (await currentIdentity() != expected) return false;
    await WiFiForIoTPlugin.forceWifiUsage(true);
    return true;
  }
}
