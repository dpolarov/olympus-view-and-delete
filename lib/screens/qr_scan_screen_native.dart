import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:wifi_iot/wifi_iot.dart';

import '../constants.dart';
import '../l10n/ble_labels.dart';
import '../l10n/l10n.dart';
import '../services/app_logger.dart';
import '../services/camera_ble_wake.dart';
import '../services/camera_wifi_connection.dart';
import '../services/connection_history.dart';
import '../services/local_qr_scanner.dart';
import '../widgets/permission_explanation.dart';
import 'qr_models.dart';

class QrScanScreen extends StatefulWidget {
  final String? initialSsid;
  final String? initialPassword;

  const QrScanScreen({super.key, this.initialSsid, this.initialPassword});

  @override
  State<QrScanScreen> createState() => _QrScanScreenState();
}

class _QrScanScreenState extends State<QrScanScreen> {
  final _wake = CameraBleWake();
  final _ssid = TextEditingController();
  final _password = TextEditingController();
  List<SavedConnection> _history = [];
  String _status = '';
  bool _busy = false;
  bool _scannerFailed = false;
  bool _scanning = false;

  bool get _isMobile => Platform.isAndroid;

  @override
  void initState() {
    super.initState();
    _ssid.text = widget.initialSsid ?? '';
    _password.text = widget.initialPassword ?? '';
    unawaited(_loadHistory());
  }

  Future<void> _loadHistory() async {
    final history = await ConnectionHistory.load();
    if (mounted) setState(() => _history = history);
  }

  Future<void> _scanQr() async {
    if (_busy || _scanning) return;
    setState(() => _scanning = true);
    try {
      final permission = await Permission.camera.request();
      if (!mounted) return;
      setState(() => _scannerFailed = !permission.isGranted);
      if (!permission.isGranted) return;

      final raw = await LocalQrScanner.scan(prompt: context.l10n.scanQr);
      if (!mounted || raw == null) return;
      final credentials = WifiCredentials.parseAny(raw);
      if (credentials == null) {
        setState(() => _status = context.l10n.unknownQr);
        return;
      }
      _ssid.text = credentials.ssid;
      _password.text = credentials.password;
      await _connect(credentials);
    } catch (_) {
      // Never log the QR payload or credentials.
      AppLogger.warning('local QR scanner failed', name: 'qr_scan');
      if (mounted) setState(() => _status = context.l10n.connectionFailed);
    } finally {
      if (mounted) setState(() => _scanning = false);
    }
  }

  Future<void> _ensureAndroidWifiPermission() async {
    await explainPermission(context);
    final nearby = await Permission.nearbyWifiDevices.request();
    if (nearby.isGranted) return;

    // On Android 12L and older the WiFi APIs use location permission instead.
    final legacyLocation = await Permission.location.request();
    if (!legacyLocation.isGranted) {
      throw StateError('Nearby WiFi permission was not granted');
    }
  }

  Future<void> _connectManual() async {
    final ssid = _ssid.text.trim();
    if (ssid.isEmpty) return;
    await _connect(
      WifiCredentials(
        ssid: ssid,
        password: _password.text,
        security: _password.text.isEmpty ? 'NONE' : 'WPA',
      ),
    );
  }

  Future<void> _connect(WifiCredentials credentials, {bool saved = false}) async {
    var outcome = 'skip';
    if (_busy) return;
    setState(() {
      _busy = true;
      _status = context.l10n.connectingTo(credentials.ssid);
    });

    try {
      // Persist credentials independently of permissions, network availability
      // and the subsequent camera probe. A failed connection must not lose QR data.
      await ConnectionHistory.save(
        SavedConnection(
          ssid: credentials.ssid,
          password: credentials.password,
          security: credentials.security,
          btName: credentials.btName,
          btPasscode: credentials.btPasscode,
          lastConnected: DateTime.now(),
        ),
      );
      await _loadHistory();
      if (!mounted) return;

      if (Platform.isAndroid) {
        // Local camera connection must not depend on Android's optional
        // persistent-network confirmation dialog.
        await _ensureAndroidWifiPermission();
        if (!mounted) return;
        if (saved) {
          outcome = await _wake.prepare(
            ssid: credentials.ssid,
            name: credentials.btName,
            passcode: credentials.btPasscode,
            onStage: (stage) {
              if (mounted) setState(() => _status = context.l10n.wakeStage(stage));
            },
          );
          if (!mounted) return;
          if (outcome == 'cancelled' || outcome == 'busy') {
            setState(() {
              _status = '';
              _busy = false;
            });
            return;
          }
          setState(() => _status = switch (outcome) {
            'skip' || 'connected' || 'accepted' => context.l10n.connecting,
            _ => context.l10n.bleFallback,
          });
        }
        final connected = await WiFiForIoTPlugin.connect(
          credentials.ssid,
          password: credentials.password,
          security: _security(credentials.security),
          joinOnce: false,
          withInternet: false,
        );
        if (!connected) {
          throw StateError('Could not connect to camera WiFi');
        }
        await CameraWifiConnection.bindConnected(credentials.ssid);
        await CameraWifiConnection.waitForCamera();
      }

      if (!mounted) return;
      if (Platform.isAndroid) {
        setState(() {
          _busy = false;
          _status = context.l10n.connected;
        });
        await Future.delayed(kQrSuccessDelay);
        if (mounted) Navigator.pop(context, true);
      } else {
        setState(() {
          _busy = false;
          _status = context.l10n.connectInstructions(credentials.ssid);
        });
      }
    } catch (e, st) {
      AppLogger.warning(
        'camera WiFi connect failed',
        name: 'qr_scan',
        error: e,
        stackTrace: st,
      );
      if (mounted) {
        setState(() {
          _busy = false;
          _status = context.l10n.wakeFailure(outcome);
        });
        // Keep the scanned credentials available for an explicit retry.
      }
    }
  }

  String get _saveSystemLabel => switch (Localizations.localeOf(context).languageCode) {
    'ru' => 'Сохранить сеть в Android (необязательно)',
    'uk' => 'Зберегти мережу в Android (необов’язково)',
    'de' => 'WLAN in Android speichern (optional)',
    'fr' => 'Enregistrer le réseau dans Android (facultatif)',
    'pl' => 'Zapisz sieć w Androidzie (opcjonalnie)',
    'cs' => 'Uložit síť v Androidu (volitelné)',
    'sk' => 'Uložiť sieť v Androide (voliteľné)',
    'ja' => 'Android にネットワークを保存（任意）',
    'zh' => '在 Android 中保存网络（可选）',
    _ => 'Save network in Android (optional)',
  };

  Future<void> _saveSystemProfile() async {
    final ssid = _ssid.text.trim();
    if (ssid.isEmpty || _busy) return;
    final password = _password.text;
    final matching = _history.where((item) =>
        item.ssid == ssid && item.password == password);
    final security = matching.isNotEmpty
        ? matching.first.security
        : password.isEmpty ? 'NONE' : 'WPA';
    setState(() => _busy = true);
    try {
      final saved = await CameraWifiConnection.saveSystemNetwork(
        ssid, password, security,
      );
      if (mounted) setState(() => _status = saved ? context.l10n.done : '');
    } catch (_) {
      if (mounted) setState(() => _status = context.l10n.connectionFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  NetworkSecurity _security(String value) {
    switch (value.toUpperCase()) {
      case 'WEP':
        return NetworkSecurity.WEP;
      case '':
      case 'NONE':
        return NetworkSecurity.NONE;
      default:
        return NetworkSecurity.WPA;
    }
  }

  @override
  void dispose() {
    unawaited(_wake.cancel());
    _ssid.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.connectCamera)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (_isMobile)
            FilledButton.icon(
              onPressed: _busy || _scanning ? null : _scanQr,
              icon: const Icon(Icons.qr_code_scanner),
              label: Text(context.l10n.scanQr),
            ),
          if (_isMobile && _scannerFailed) ...[
            Text(context.l10n.cameraPermissionExplanation),
            TextButton(
              onPressed: _busy || _scanning ? null : () async {
                if (await Permission.camera.isPermanentlyDenied) {
                  await openAppSettings();
                } else {
                  await _scanQr();
                }
              },
              child: Text(context.l10n.allowCamera),
            ),
          ],
          if (_history.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(
              context.l10n.savedCameras,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            ..._history.map(
              (item) => ListTile(
                leading: Icon(CameraBleWake.supported(item.btName, item.btPasscode)
                    ? Icons.bluetooth : Icons.wifi),
                title: Text(item.ssid),
                subtitle: Text(item.lastConnectedStr),
                onTap: _busy || _scanning ? null : () {
                  _ssid.text = item.ssid;
                  _password.text = item.password;
                  unawaited(
                    _connect(
                      WifiCredentials(
                        ssid: item.ssid,
                        password: item.password,
                        security: item.security,
                        btName: item.btName,
                        btPasscode: item.btPasscode,
                      ),
                      saved: true,
                    ),
                  );
                },
                trailing: IconButton(
                  tooltip: '${context.l10n.deleteTooltip} ${item.ssid}',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: _busy || _scanning ? null : () async {
                    await ConnectionHistory.delete(item.ssid);
                    await _loadHistory();
                  },
                ),
              ),
            ),
          ],
          const SizedBox(height: 16),
          TextField(
            controller: _ssid,
            decoration: const InputDecoration(labelText: 'SSID'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _password,
            obscureText: true,
            decoration: InputDecoration(labelText: context.l10n.password),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _busy || _scanning ? null : _connectManual,
            child: Text(
              _isMobile ? context.l10n.connect : context.l10n.showInstructions,
            ),
          ),
          if (Platform.isAndroid)
            OutlinedButton(
              onPressed: _busy || _scanning ? null : _saveSystemProfile,
              child: Text(_saveSystemLabel),
            ),
          if (_busy) ...[
            const SizedBox(height: 16),
            const Center(child: CircularProgressIndicator()),
            if (_wake.active)
              TextButton(onPressed: _wake.cancel, child: Text(context.l10n.cancel)),
          ],
          if (_status.isNotEmpty) ...[
            const SizedBox(height: 16),
            SelectableText(_status, textAlign: TextAlign.center),
          ],
          if (!_isMobile && _status.isNotEmpty) ...[
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(context.l10n.done),
            ),
          ],
        ],
      ),
    );
  }
}
