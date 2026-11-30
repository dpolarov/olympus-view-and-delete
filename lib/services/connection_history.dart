import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_logger.dart';
import 'service_config.dart';

class SavedConnection {
  final String ssid;
  final String password;
  final String security;
  final String cameraName;
  final String btName;
  final String btPasscode;
  final DateTime lastConnected;

  SavedConnection({
    required this.ssid,
    required this.password,
    this.security = 'WPA',
    this.cameraName = '',
    this.btName = '',
    this.btPasscode = '',
    required this.lastConnected,
  });

  Map<String, dynamic> toJson() => {
        'ssid': ssid,
        'password': password,
        'security': security,
        'cameraName': cameraName,
        'btName': btName,
        'btPasscode': btPasscode,
        'lastConnected': lastConnected.toIso8601String(),
      };

  factory SavedConnection.fromJson(Map<String, dynamic> json) {
    return SavedConnection(
      ssid: json['ssid'] ?? '',
      password: json['password'] ?? '',
      security: json['security'] ?? 'WPA',
      cameraName: json['cameraName'] ?? '',
      btName: json['btName'] ?? '',
      btPasscode: json['btPasscode'] ?? '',
      lastConnected:
          DateTime.tryParse(json['lastConnected'] ?? '') ?? DateTime.now(),
    );
  }

  String get lastConnectedStr {
    final d = lastConnected;
    return '${d.day.toString().padLeft(2, '0')}.'
        '${d.month.toString().padLeft(2, '0')}.'
        '${d.year} '
        '${d.hour.toString().padLeft(2, '0')}:'
        '${d.minute.toString().padLeft(2, '0')}';
  }
}

class ConnectionHistory {
  static const String _key = 'connection_history';

  // Serialises concurrent read-modify-write operations on the history
  // list so two simultaneous `save()` / `delete()` calls don't clobber
  // each other.
  static Future<void> _chain = Future<void>.value();

  static Future<T> _serial<T>(Future<T> Function() op) {
    final prev = _chain;
    final completer = Completer<T>();
    _chain = prev.then((_) async {
      try {
        completer.complete(await op());
      } catch (e, st) {
        completer.completeError(e, st);
      }
    });
    return completer.future;
  }

  static const _vault = MethodChannel('com.flynew.photomanager/credentials');
  static bool get _secure => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  static Future<List<SavedConnection>> load() => _serial(_load);

  static Future<List<SavedConnection>> _load() async {
    final prefs = await SharedPreferences.getInstance();
    var raw = prefs.getStringList(_key) ?? <String>[];
    if (_secure) {
      final saved = await _vault.invokeListMethod<String>('read');
      if (saved != null) {
        raw = saved;
      } else if (raw.isNotEmpty) {
        await _vault.invokeMethod<void>('write', {'entries': raw});
      }
      if (prefs.containsKey(_key)) await prefs.remove(_key);
    }
    return raw
        .map((s) {
          try {
            return SavedConnection.fromJson(jsonDecode(s));
          } catch (e) {
            AppLogger.warning('skipping corrupt saved connection: $e',
                name: 'connection_history');
            return null;
          }
        })
        .whereType<SavedConnection>()
        .toList()
      ..sort((a, b) => b.lastConnected.compareTo(a.lastConnected));
  }

  static Future<void> save(SavedConnection conn) => _serial(() async {
        final prefs = await SharedPreferences.getInstance();
        final list = await _load();

        // Remove existing entry with same SSID
        list.removeWhere((c) => c.ssid == conn.ssid);

        // Add new entry at the top
        list.insert(0, conn);

        // Keep the most recent kMaxHistory entries
        final trimmed = list.take(kMaxHistory).toList();

        await _write(prefs, trimmed);
      });

  static Future<void> _write(SharedPreferences prefs, List<SavedConnection> list) async {
    final entries = list.map((c) => jsonEncode(c.toJson())).toList();
    if (_secure) {
      await _vault.invokeMethod<void>('write', {'entries': entries});
      await prefs.remove(_key);
    } else {
      await prefs.setStringList(_key, entries);
    }
  }

  static Future<void> delete(String ssid) => _serial(() async {
        final prefs = await SharedPreferences.getInstance();
        final list = await _load();
        list.removeWhere((c) => c.ssid == ssid);
        await _write(prefs, list);
      });
}
