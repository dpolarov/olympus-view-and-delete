import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:olympus_tg6_manager/services/background_download_service.dart';
import 'package:olympus_tg6_manager/services/camera_wifi_connection.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const native = MethodChannel('com.flynew.photomanager/background_download');
  const wifi = MethodChannel('wifi_iot');
  final calls = <MethodCall>[];
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  setUp(() {
    calls.clear();
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    CameraWifiConnection.expectedIdentity = null;
    messenger.setMockMethodCallHandler(wifi, (call) async {
      expect(call.method, 'forceWifiUsage');
      return true;
    });
    messenger.setMockMethodCallHandler(native, (call) async {
      calls.add(call);
      return 'verified-camera';
    });
  });

  tearDown(() {
    messenger.setMockMethodCallHandler(native, null);
    messenger.setMockMethodCallHandler(wifi, null);
    debugDefaultTargetPlatformOverride = null;
    CameraWifiConnection.expectedIdentity = null;
  });

  test(
    'confirms the explicitly connected SSID, never the latest history entry',
    () async {
      await CameraWifiConnection.bindConnected('QA-OM1');
      expect(calls.single.method, 'confirmCameraNetwork');
      expect(calls.single.arguments, {'ssid': 'QA-OM1'});
      expect(CameraWifiConnection.expectedIdentity, 'verified-camera');
    },
  );

  test('UI link status checks expected identity without rebinding', () async {
    CameraWifiConnection.expectedIdentity = 'verified-camera';
    messenger.setMockMethodCallHandler(native, (call) async {
      calls.add(call);
      return false;
    });
    expect(await CameraWifiConnection.isCameraLinkAvailable(), isFalse);
    expect(calls.single.method, 'cameraLinkAvailable');
    expect(calls.single.arguments, {'expected': 'verified-camera'});
  });

  test('resume asks native code to verify the original fingerprint', () async {
    expect(await CameraWifiConnection.restore('verified-camera'), isTrue);
    expect(calls.single.arguments, {'expected': 'verified-camera'});
  });

  test('different camera identity cannot satisfy resume', () async {
    expect(await CameraWifiConnection.restore('other-camera'), isFalse);
  });

  test('a paused native queue protects the source from deletion', () async {
    messenger.setMockMethodCallHandler(
      native,
      (call) async => call.method == 'hasPendingDownloads',
    );
    expect(await BackgroundDownloadService.blocksDeletion(), isTrue);
  });

  test('native completion refreshes badges even when two queues have the same count', () async {
    var revision = 101;
    messenger.setMockMethodCallHandler(
      native,
      (_) async => {'done': 2, 'historyRevision': revision},
    );
    final before = BackgroundDownloadService.historyRevision.value;
    await BackgroundDownloadService.status();
    revision++;
    await BackgroundDownloadService.status();
    await BackgroundDownloadService.status();
    expect(BackgroundDownloadService.historyRevision.value, before + 2);
  });

  test(
    'identity read uses the camera network channel rather than primary Wi-Fi',
    () async {
      expect(await CameraWifiConnection.currentIdentity(), 'verified-camera');
      expect(calls.single.method, 'cameraNetworkIdentity');
    },
  );
}
