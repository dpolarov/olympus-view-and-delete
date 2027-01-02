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
  var permissionRequests = 0;
  late Future<String> Function() nativeWake;

  Future<void> emitStage(String value) async {
    await messenger.handlePlatformMessage(
      native.name,
      native.codec.encodeMethodCall(MethodCall('stage', value)),
      null,
    );
  }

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
    permissionRequests = 0;
    nativeWake = () async => 'accepted';
    messenger.setMockMethodCallHandler(native, (call) async {
      calls.add(call);
      return switch (call.method) {
        'sdk' => 34,
        'connected' => connected,
        'wake' => await nativeWake(),
        _ => null,
      };
    });
    messenger.setMockMethodCallHandler(permissions, (call) async {
      permissionRequests++;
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
    expect(permissionRequests, 0);
  });

  test('Android Wi-Fi-only profile never requests BLE access', () async {
    final result = await wake.prepare(
      ssid: 'camera-ssid',
      name: '',
      passcode: '',
      onStage: stages.add,
    );
    expect(result, 'skip');
    expect(calls, isEmpty);
    expect(permissionRequests, 0);
    expect(wake.active, isFalse);
  });

  test('adapter absent or disabled before first scan reports off', () async {
    nativeWake = () async => 'off';
    expect(await runWake(), 'off');
    expect(stages, ['scan']);
    expect(CameraBleWake.lastAttempt, 'scan → off');
    expect(wake.active, isFalse);
  });

  for (final action in ['power', 'wifi']) {
    test('standby $action records a single scan in diagnostics', () async {
      final path = ['scan', 'warm', 'rescan', 'connect', 'auth', action, 'settle'];
      nativeWake = () async {
        for (final stage in path) {
          await emitStage(stage);
        }
        return 'accepted';
      };
      expect(await runWake(), 'accepted');
      // Flutter announces scan before permissions, then Android starts scanning.
      expect(stages, anyOf(equals(path), equals(['scan', ...path])));
      expect(calls.where((call) => call.method == 'wake'), hasLength(1));
      expect(CameraBleWake.lastAttempt, [...path, 'accepted'].join(' → '));
      expect(wake.active, isFalse);
    });
  }

  test('radio lost during rescan releases the attempt for retry', () async {
    final scanning = Completer<void>();
    final radio = Completer<String>();
    nativeWake = () async {
      await emitStage('warm');
      await emitStage('rescan');
      scanning.complete();
      return radio.future;
    };
    final pending = runWake();
    await scanning.future;
    expect(wake.active, isTrue);
    expect(await runWake(), 'busy');
    radio.complete('off');
    expect(await pending, 'off');
    expect(CameraBleWake.lastAttempt, 'scan → warm → rescan → off');
    expect(wake.active, isFalse);
    nativeWake = () async => 'accepted';
    expect(await runWake(), 'accepted');
    expect(CameraBleWake.lastAttempt, 'scan → accepted');
  });

  for (final outcome in ['off', 'timeout', 'scanFailed', 'disconnected']) {
    test('BLE $outcome after success clears old state and allows retry', () async {
      expect(await runWake(), 'accepted');
      final interrupted = outcome == 'disconnected';
      nativeWake = () async {
        if (interrupted) await emitStage('connect');
        return outcome;
      };
      stages.clear();
      expect(await runWake(), outcome);
      final path = ['scan', if (interrupted) 'connect'];
      expect(stages, path);
      expect(CameraBleWake.lastAttempt, [...path, outcome].join(' → '));
      expect(wake.active, isFalse);
      await emitStage('auth');
      expect(stages, path);

      nativeWake = () async => 'accepted';
      expect(await runWake(), 'accepted');
      expect(CameraBleWake.lastAttempt, 'scan → accepted');
      expect(calls.where((call) => call.method == 'wake'), hasLength(3));
      expect(wake.active, isFalse);
    });
  }

  test('turning off BLE after wake does not start a scan on camera Wi-Fi', () async {
    expect(await runWake(), 'accepted');
    connected = true;
    granted = false;
    nativeWake = () async => 'off';
    calls.clear();
    stages.clear();
    expect(await runWake(), 'connected');
    expect(calls.map((call) => call.method), ['sdk', 'connected']);
    expect(permissionRequests, 1);
    expect(stages, isEmpty);
    expect(CameraBleWake.lastAttempt, 'connected');
  });

  test('permission revoked after success prevents a second native wake', () async {
    expect(await runWake(), 'accepted');
    granted = false;
    expect(await runWake(), 'permission');
    expect(CameraBleWake.lastAttempt, 'scan → permission');
    expect(calls.where((call) => call.method == 'wake'), hasLength(1));
    granted = true;
    expect(await runWake(), 'accepted');
    expect(wake.active, isFalse);
  });

  test('cancel during GATT ignores late stages and late success', () async {
    final started = Completer<void>();
    final reply = Completer<String>();
    nativeWake = () async {
      await emitStage('connect');
      started.complete();
      return reply.future;
    };
    final pending = runWake();
    await started.future;
    expect(await runWake(), 'busy');
    await wake.cancel();
    await emitStage('auth');
    reply.complete('accepted');
    expect(await pending, 'cancelled');
    expect(stages, ['scan', 'connect']);
    expect(CameraBleWake.lastAttempt, 'scan → connect → cancelled');
    expect(wake.active, isFalse);
    nativeWake = () async => 'accepted';
    expect(await runWake(), 'accepted');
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
