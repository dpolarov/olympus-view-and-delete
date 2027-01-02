part of 'camera_api.dart';

String? _tag(String xml, String name) => RegExp(
  '<$name>\\s*([^<]+?)\\s*</$name>',
  caseSensitive: false,
).firstMatch(xml)?.group(1)?.trim();

bool _refused(String body) {
  final result = _tag(body, 'result');
  return (result != null && result.toUpperCase() != 'OK') ||
      RegExp(r'error|fail|\bNG\b', caseSensitive: false).hasMatch(body);
}

class CameraSource {
  final String? network;
  final String? serial;
  final int? slot;
  final Set<String>? commands;
  final String mode;
  final bool doubleSlot;
  final String prefix;

  CameraSource({
    this.network,
    this.serial,
    this.slot,
    this.commands,
    this.mode = '—',
    this.doubleSlot = false,
  }) : prefix = 'v2|${_id(serial ?? network)}|${slot ?? 0}|';

  // Compact local cache namespace only. Live checks compare the full identity.
  static String _id(String? identity) {
    if (identity == null) return 'session${DateTime.now().microsecondsSinceEpoch}';
    var code = 0;
    for (final unit in identity.codeUnits) {
      code = (code * 131 + unit) % 90071992547401;
    }
    return code.toString();
  }

  bool get identified => serial != null || network != null;
  bool get dual => doubleSlot || commands?.contains('get_playtargetslot') == true ||
      commands?.contains('set_playtargetslot') == true;
  bool get canSwitch => slot != null &&
      commands?.contains('set_playtargetslot') == true;
  bool get safe => identified && (!dual || slot != null);
  bool get canErase => safe && commands?.contains('exec_erase') != false;

  Map<String, String> get diagnostics => {
    'Wi-Fi': mode,
    'SD': slot?.toString() ?? '—',
    'ID': identified ? '✓' : '?',
    for (final name in [
      'exec_erase', 'get_rsvimglist', 'get_playtargetslot',
      'set_playtargetslot', 'get_movfileinfo', 'get_exif', 'get_imageinfo',
    ])
      name: switch (commands?.contains(name)) {
        true => '✓',
        false => '–',
        null => '?',
      },
  };

  static Set<String>? parseCommands(String? xml) {
    if (xml == null || !xml.contains('</oishare>')) return null;
    final entries = RegExp(
      r'''<cgi\s+[^>]*?\bname\s*=\s*["']([a-zA-Z0-9_]+)["']''',
      caseSensitive: false,
    ).allMatches(xml);
    final names = entries.map((m) => m.group(1)).whereType<String>().toSet();
    return names.isEmpty ? null : Set.unmodifiable(names);
  }
}

String? _serial(Map<String, String> info) {
  for (final entry in info.entries) {
    if (const {'serial1', 'serial', 'serialnumber'}.contains(entry.key.toLowerCase())) {
      final value = entry.value.trim();
      if (value.isNotEmpty) return value;
    }
  }
  return null;
}

enum _EraseReply { ok, refused, unknown }

extension CameraOperations on CameraApi {
  Future<String?> _read(String path) async => _body(await _response(path));

  String? _body(http.Response? response) {
    try {
      return response?.body;
    } on FormatException {
      return null;
    }
  }

  Future<http.Response?> _response(String path) async {
    try {
      final r = await _client.get(
        Uri.parse('$_cameraBase/$path'),
        headers: _headers,
      ).timeout(timeout);
      return r.statusCode == 200 ? r : null;
    } catch (_) {
      return null;
    }
  }

  Future<int?> _slot() async {
    final xml = await _read('get_playtargetslot.cgi');
    if (xml == null || _refused(xml)) return null;
    final value = _tag(xml, 'targetslot') ?? _tag(xml, 'playtargetslot') ??
        _tag(xml, 'slot');
    final n = int.tryParse(value ?? '');
    return n == 1 || n == 2 ? n : null;
  }

  Future<CameraSource> discover(Map<String, String> info) async {
    final network = await networkIdentity?.call();
    final list = CameraSource.parseCommands(await _read('get_commandlist.cgi'));
    final mode = _tag(await _read('get_connectmode.cgi') ?? '', 'connectmode');
    final doubleSlot = info.entries.any((e) =>
        e.key.toLowerCase() == 'doubleslotsupport' &&
        e.value.trim().toLowerCase() == 'available');
    final dual = doubleSlot || list?.contains('get_playtargetslot') == true ||
        list?.contains('set_playtargetslot') == true;
    if (dual) {
      try {
        await switchMode('play');
        await Future<void>.delayed(kCameraModeSwitchDelay);
      } catch (_) {
        // Still query the active slot if already in playback.
      }
    }
    return CameraSource(
      network: network,
      serial: _serial(info),
      doubleSlot: doubleSlot,
      commands: list,
      mode: mode != null && RegExp(r'^[\w -]{1,32}$').hasMatch(mode) ? mode : '—',
      slot: dual ? await _slot() : null,
    );
  }

  Future<bool> matchesSource(CameraSource? expected) async {
    if (expected == null || !expected.safe) return false;
    try {
      if (expected.network != null &&
          await networkIdentity?.call() != expected.network) {
        return false;
      }
      if (expected.serial != null &&
          _serial(await getCameraInfo()) != expected.serial) {
        return false;
      }
      return expected.slot == null || await _slot() == expected.slot;
    } catch (_) {
      return false;
    }
  }

  Future<bool> selectSlot(int slot) async {
    final current = source;
    if (current == null || !current.canSwitch || (slot != 1 && slot != 2)) {
      return false;
    }
    await switchMode('play');
    if (!await matchesSource(current)) return false;
    final reply = await _read('set_playtargetslot.cgi?targetslot=$slot');
    await Future<void>.delayed(kCameraModeSwitchDelay);
    final actual = await _slot();
    return actual == slot && reply != null && !_refused(reply);
  }

  Future<Set<String>> shareOrder(Iterable<CameraFile> files) async {
    if (!await matchesSource(source)) {
      throw const CameraListException('camera changed');
    }
    final result = <String>{};
    final paths = files.map((f) => f.fullPath).toSet();
    final folders = files.map((f) => f.directory).toSet();
    final global = await _read('get_rsvimglist.cgi');
    if (global != null && global.trimLeft().startsWith('VER')) {
      _collectMarked(global, paths, result);
      if (result.isNotEmpty) return result;
    }
    for (final dir in folders) {
      if (!_validDir(dir)) continue;
      final data = await _read('get_rsvimglist.cgi?DIR=$dir');
      if (data == null || !data.trimLeft().startsWith('VER')) {
        if (global != null && global.trimLeft().startsWith('VER')) continue;
        throw const CameraListException('Share Order');
      }
      _collectMarked(data, paths, result);
    }
    return result;
  }

  void _collectMarked(String data, Set<String> paths, Set<String> result) {
    for (final row in data.split('\n')) {
      final fields = row.trim().split(',');
      if (fields.length < 2) continue;
      final path = '${fields[0].trim()}/${fields[1].trim()}';
      if (paths.contains(path)) result.add(path);
    }
  }

  Future<Map<String, String>> mediaInfo(CameraFile file, {required bool video}) async {
    if (!_validPath(file) || !await matchesSource(file.source)) return {};
    final commands = file.source?.commands;
    final options = video ? ['get_movfileinfo'] : ['get_exif', 'get_imageinfo'];
    for (final name in options) {
      if (commands?.contains(name) != true) continue;
      final response = await _response('$name.cgi?DIR=${file.fullPath}');
      if (response == null) continue;
      if (name == 'get_exif') {
        final values = readCameraExif(response.bodyBytes);
        if (values.isNotEmpty) return values;
        if (response.headers['content-type'] == 'application/octet-stream') {
          continue;
        }
      }
      final xml = _body(response);
      if (xml == null) continue;
      final values = _xmlMediaInfo(xml);
      if (values.isNotEmpty) return values;
    }
    return {};
  }

  Map<String, String> _xmlMediaInfo(String xml) {
    if (_refused(xml)) return {};
    final values = <String, String>{};
    for (final entry in _mediaTags.entries) {
      final value = _tag(xml, entry.key);
      if (value != null && value.length <= 96) {
        values.putIfAbsent(entry.value, () => value);
      }
    }
    return values;
  }

  static const _mediaTags = {
    'moviesize': 'px',
    'imagesize': 'px',
    'playtime': '▶',
    'framerate': 'FPS',
    'isospeedvalue': 'ISO',
    'isospeedratings': 'ISO',
    'iso': 'ISO',
    'focalvalue': 'ƒ',
    'fnumber': 'ƒ',
    'shutspeedvalue': 'Tv',
    'exposuretime': 'Tv',
    'focallength': 'FL',
    'expcomp': 'EV',
    'lensmodel': 'Lens',
    'whitebalance': 'WB',
  };

  bool _validDir(String dir) =>
      RegExp(r'^/DCIM(?:/[A-Za-z0-9_-]+)+$').hasMatch(dir);

  bool _validPath(CameraFile file) => _validDir(file.directory) &&
      RegExp(r'^[a-zA-Z0-9_-]+\.[a-zA-Z0-9]+$').hasMatch(file.filename);

  // The normal gallery tolerates bad records. An erase check must not mistake
  // a truncated or unrecognised response for an empty directory.
  Future<Map<String, String>?> _snapshot(String dir) async {
    final body = await _read('get_imglist.cgi?DIR=$dir');
    if (body == null) return null;
    final rows = body.trim().split(RegExp(r'\r?\n'));
    if (!RegExp(r'^VER[_, ]?\d+$').hasMatch(rows.first.trim())) return null;
    final entries = <String, String>{};
    for (final row in rows.skip(1)) {
      final fields = row.split(',').map((s) => s.trim()).toList();
      if (fields.length < 6 || fields[0] != dir || fields[1].isEmpty ||
          entries.containsKey(fields[1]) ||
          fields.skip(2).take(4).any((s) => int.tryParse(s) == null)) {
        return null;
      }
      entries[fields[1]] = fields.sublist(2, 6).join('|');
    }
    return entries;
  }

  Future<_EraseReply> _eraseOnce(CameraFile file) async {
    final request = http.Request(
      'GET', Uri.parse('$_cameraBase/exec_erase.cgi?DIR=${file.fullPath}'),
    )..followRedirects = false;
    request.headers.addAll(_headers);
    try {
      final reply = await _client.send(request).then(http.Response.fromStream)
          .timeout(timeout);
      final body = reply.body.trim();
      lastOperation = 'exec_erase HTTP ${reply.statusCode}';
      if (_refused(body) || reply.statusCode == 403) {
        lastOperation += ' NG';
        return _EraseReply.refused;
      }
      if (reply.statusCode == 200 &&
          (_tag(body, 'result') ?? body).toUpperCase() == 'OK') {
        lastOperation += ' OK';
        return _EraseReply.ok;
      }
    } catch (_) {
      lastOperation = 'exec_erase • ?';
    }
    return _EraseReply.unknown;
  }

  Future<int> _eraseSelection(
    List<CameraFile> files,
    void Function(int, int, String)? progress,
  ) async {
    unverified = 0;
    lastOperation = 'exec_erase • —';
    final current = source;
    if (current == null || !current.canErase || files.isEmpty) return 0;
    if (!await matchesSource(current)) {
      lastOperation = 'SD / Wi-Fi ≠';
      return 0;
    }
    try {
      await switchMode('play');
      await Future<void>.delayed(kCameraModeSwitchDelay);
    } catch (_) {
      lastOperation = 'play • NG';
      return 0;
    }
    final groups = <String, List<CameraFile>>{};
    for (final file in files) {
      if (file.source != current || file.isProtected || !_validPath(file)) {
        continue;
      }
      (groups[file.directory] ??= []).add(file);
    }
    var deleted = 0;
    var index = 0;
    for (final group in groups.entries) {
      final before = await _snapshot(group.key);
      if (before == null) {
        lastOperation = 'get_imglist • ?';
        break;
      }
      final sent = <String>{};
      var stop = false;
      for (final f in group.value) {
        progress?.call(++index, files.length, f.filename);
        final expected = '${f.size}|${f.attributes}|${f.dateRaw}|${f.timeRaw}';
        if (before[f.filename] != expected || sent.contains(f.filename)) {
          lastOperation = 'get_imglist • ≠';
          continue;
        }
        if (!await matchesSource(current)) {
          lastOperation = 'SD / Wi-Fi ≠';
          stop = true;
          break;
        }
        final reply = await _eraseOnce(f);
        if (reply != _EraseReply.refused) sent.add(f.filename);
        if (reply == _EraseReply.unknown) {
          stop = true;
          break;
        }
        await Future<void>.delayed(const Duration(milliseconds: 200));
      }
      if (sent.isNotEmpty) {
        final after = await _snapshot(group.key);
        if (after == null || !await matchesSource(current) ||
            before.keys.any((name) => !sent.contains(name) && !after.containsKey(name))) {
          unverified += sent.length;
          lastOperation += ' • ?';
          break;
        }
        deleted += sent.where((name) => !after.containsKey(name)).length;
      }
      if (stop) break;
    }
    lastOperation += ' • $deleted/${files.length}';
    return deleted;
  }
}
