import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:wifi_iot/wifi_iot.dart';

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
