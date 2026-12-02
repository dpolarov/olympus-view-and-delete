import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:olympus_tg6_manager/screens/qr_models.dart';
import 'package:olympus_tg6_manager/services/local_qr_scanner.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('com.flynew.photomanager/local_qr');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  test('local capture returns unchanged QR text to the existing parser', () async {
    const raw = 'WIFI:T:WPA;S:TEST-CAMERA;P:fixture-password;;';
    messenger.setMockMethodCallHandler(channel, (call) async {
      expect(call.method, 'scan');
      expect(call.arguments, {'prompt': 'Scan QR Code'});
      return raw;
    });
    final result = await LocalQrScanner.scan(prompt: 'Scan QR Code');
    expect(result, raw);
    expect(WifiCredentials.parseAny(result ?? '')?.ssid, 'TEST-CAMERA');
  });

  test('cancellation returns null without a connection request', () async {
    messenger.setMockMethodCallHandler(channel, (_) async => null);
    expect(await LocalQrScanner.scan(prompt: 'Scan QR Code'), isNull);
  });

  test('non-camera QR text is rejected by the existing parser', () async {
    messenger.setMockMethodCallHandler(channel, (_) async => 'https://example.org/');
    final raw = await LocalQrScanner.scan(prompt: 'Scan QR Code');
    expect(WifiCredentials.parseAny(raw ?? ''), isNull);
  });
}
