import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:olympus_tg6_manager/services/camera_ble_wake.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const native = MethodChannel('com.flynew.photomanager/ble');
  const permissions = MethodChannel('flutter.baseflow.com/permissions/methods');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final calls = <MethodCall>[];
  final stages = <String>[];
  final wake = CameraBleWake();
  var connected = false;
  var granted = true;

  Future<String> runWake() => wake.prepare(
    ssid: 'camera-ssid',
    name: 'camera-bt',
    passcode: 'test-secret',
    onStage: stages.add,
  );

  setUp(() {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    calls.clear();
    stages.clear();
    connected = false;
    granted = true;
    messenger.setMockMethodCallHandler(native, (call) async {
      calls.add(call);
      return switch (call.method) {
        'sdk' => 34,
        'connected' => connected,
        'wake' => 'accepted',
        _ => null,
      };
    });
    messenger.setMockMethodCallHandler(permissions, (call) async {
      final keys = (call.arguments as List).cast<int>();
      return {for (final key in keys) key: granted ? 1 : 0};
    });
  });
  tearDown(() {
    messenger.setMockMethodCallHandler(native, null);
    messenger.setMockMethodCallHandler(permissions, null);
    debugDefaultTargetPlatformOverride = null;
  });

  test('Wi-Fi-only registrations and other platforms skip Bluetooth', () async {
    expect(CameraBleWake.supported('', 'abc'), isFalse);
    expect(CameraBleWake.supported('cam', ''), isFalse);
    expect(CameraBleWake.supported('cam', '1234567890123'), isFalse);
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    expect(await runWake(), 'skip');
    expect(calls, isEmpty);
  });

  test('the connected camera skips discovery and authentication', () async {
    connected = true;
    expect(await runWake(), 'connected');
    expect(calls.last.arguments, 'camera-ssid');
    expect(stages, isEmpty);
  });

  test('denied permission leaves Wi-Fi available without sending a code', () async {
    granted = false;
    expect(await runWake(), 'permission');
    expect(calls.map((call) => call.method), ['sdk', 'connected']);
    expect(wake.active, isFalse);
  });

  test('only the selected profile reaches BLE and diagnostics omit secrets', () async {
    expect(await runWake(), 'accepted');
    expect(calls.last.method, 'wake');
    expect(calls.last.arguments, {'name': 'camera-bt', 'passcode': 'test-secret'});
    expect(CameraBleWake.lastAttempt, 'scan → accepted');
    expect(wake.active, isFalse);
  });

  test('cancel before discovery prevents a late authentication', () async {
    final sdk = Completer<int>();
    messenger.setMockMethodCallHandler(native, (call) async {
      calls.add(call);
      if (call.method == 'sdk') return sdk.future;
      return null;
    });
    final first = runWake();
    expect(await runWake(), 'busy');
    await wake.cancel();
    sdk.complete(34);
    expect(await first, 'cancelled');
    expect(calls.any((call) => call.method == 'wake'), isFalse);
    expect(wake.active, isFalse);
  });
}
