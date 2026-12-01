import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:wifi_iot/wifi_iot.dart';

import '../constants.dart';
import '../l10n/l10n.dart';
import '../services/app_logger.dart';
import '../services/camera_wifi_connection.dart';
import '../services/connection_history.dart';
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
  MobileScannerController? _scanner;
  final _ssid = TextEditingController();
  final _password = TextEditingController();
  List<SavedConnection> _history = [];
  String _status = '';
  bool _busy = false;
  bool _scannerFailed = false;

  bool get _isMobile => Platform.isAndroid || Platform.isIOS;

  @override
  void initState() {
    super.initState();
    _ssid.text = widget.initialSsid ?? '';
    _password.text = widget.initialPassword ?? '';
    unawaited(_loadHistory());
    if (_isMobile) unawaited(_initScanner());
  }

  Future<void> _loadHistory() async {
    final history = await ConnectionHistory.load();
    if (mounted) setState(() => _history = history);
  }

  Future<void> _initScanner() async {
    final cameraPermission = await Permission.camera.request();
    if (!cameraPermission.isGranted) {
      if (mounted) setState(() => _scannerFailed = true);
      return;
    }

    try {
      _scanner = MobileScannerController(
        detectionSpeed: DetectionSpeed.normal,
        facing: CameraFacing.back,
      );
      if (mounted) setState(() => _scannerFailed = false);
    } catch (e, st) {
      AppLogger.warning(
        'scanner init failed',
        name: 'qr_scan',
        error: e,
        stackTrace: st,
      );
      if (mounted) setState(() => _scannerFailed = true);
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

  Future<void> _handleBarcode(BarcodeCapture capture) async {
    if (_busy) return;
    for (final barcode in capture.barcodes) {
      final raw = barcode.rawValue;
      if (raw == null) continue;
      final credentials = WifiCredentials.parseAny(raw);
      if (credentials == null) {
        if (mounted) setState(() => _status = context.l10n.unknownQr);
        return;
      }
      _ssid.text = credentials.ssid;
      _password.text = credentials.password;
      await _connect(credentials);
      return;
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

  Future<void> _connect(WifiCredentials credentials) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _status = context.l10n.connectingTo(credentials.ssid);
    });

    try {
      await _scanner?.stop();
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
          _status = context.l10n.connectionFailed;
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
      await _scanner?.stop();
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
    _scanner?.dispose();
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
          if (_isMobile && !_scannerFailed)
            SizedBox(
              height: 280,
              child: _scanner == null
                  ? const Center(child: CircularProgressIndicator())
                  : MobileScanner(
                      controller: _scanner!,
                      onDetect: _handleBarcode,
                    ),
            ),
          if (_isMobile && _scannerFailed) ...[
            Text(context.l10n.cameraPermissionExplanation),
            TextButton(
              onPressed: () async {
                if (await Permission.camera.isPermanentlyDenied) {
                  await openAppSettings();
                } else {
                  await _initScanner();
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
                leading: const Icon(Icons.wifi),
                title: Text(item.ssid),
                subtitle: Text(item.lastConnectedStr),
                onTap: () {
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
                    ),
                  );
                },
                trailing: IconButton(
                  tooltip: '${context.l10n.deleteTooltip} ${item.ssid}',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () async {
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
            onPressed: _busy ? null : _connectManual,
            child: Text(
              _isMobile ? context.l10n.connect : context.l10n.showInstructions,
            ),
          ),
          if (Platform.isAndroid)
            OutlinedButton(
              onPressed: _busy ? null : _saveSystemProfile,
              child: Text(_saveSystemLabel),
            ),
          if (_busy) ...[
            const SizedBox(height: 16),
            const Center(child: CircularProgressIndicator()),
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
