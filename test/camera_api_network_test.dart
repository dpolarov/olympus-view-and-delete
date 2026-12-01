import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:olympus_tg6_manager/services/camera_api.dart';

CameraApi _apiReturning(
  FutureOr<http.Response> Function(http.Request request) handler,
) => CameraApi(client: MockClient((req) async => handler(req)));

CameraFile _file(String name) => CameraFile(
  directory: '/DCIM/100OLYMP',
  filename: name,
  size: 100,
  attributes: 0,
  dateRaw: 0,
  timeRaw: 0,
  date: DateTime(2024, 1, 1),
);

void main() {
  test('connection probe requires HTTP 200 and camera model XML', () async {
    for (final status in [403, 404, 520]) {
      final api = _apiReturning((_) => http.Response('<model>OM-1</model>', status));
      expect(await api.testConnection(), isFalse);
      api.dispose();
    }
    final invalid = _apiReturning((_) => http.Response('<html>Login</html>', 200));
    expect(await invalid.testConnection(), isFalse);
    invalid.dispose();
    final valid = _apiReturning((_) => http.Response('<caminfo><model>OM-1</model></caminfo>', 200));
    expect(await valid.testConnection(), isTrue);
    valid.dispose();
  });

  test('listAllFiles retries a temporarily unavailable camera directory after wake', () async {
    var attempts = 0;
    final batches = <CameraFile>[];
    final api = _apiReturning((request) {
      if (request.url.path == '/switch_cammode.cgi') {
        return http.Response('', 200);
      }
      attempts++;
      return attempts == 1
          ? http.Response('Camera busy', 520)
          : http.Response(
              'VER_100\n/DCIM/100OLYMP,QA.JPG,100,0,22735,29642',
              200,
            );
    });
    final files = await api.listAllFiles(onBatch: batches.addAll);
    expect(attempts, 2);
    expect(files.single.filename, 'QA.JPG');
    expect(batches, hasLength(1));
    api.dispose();
  });
  group('CameraApi.listImages — network errors', () {
    test('non-200 responses are not empty directories', () async {
      for (final status in [404, 403, 520]) {
        final api = _apiReturning((_) => http.Response('', status));
        await expectLater(api.listImages('/DCIM'), throwsA(isA<CameraListException>()));
        api.dispose();
      }
    });

    test('transport failures propagate as list errors', () async {
      final api = _apiReturning((_) => throw const SocketExceptionLike());
      await expectLater(api.listImages('/DCIM'), throwsA(isA<CameraListException>()));
      api.dispose();
    });

    test('invalid HTTP 200 response is not an empty directory', () async {
      for (final body in ['', '<html>Camera error</html>']) {
        final api = _apiReturning((_) => http.Response(body, 200));
        await expectLater(api.listImages('/DCIM'), throwsA(isA<CameraListException>()));
        api.dispose();
      }
    });

    test('valid header-only response represents an empty directory', () async {
      final api = _apiReturning((_) => http.Response('VER_100', 200));
      expect(await api.listImages('/DCIM'), isEmpty);
      api.dispose();
    });
  });

  group('CameraApi.listImages — parsing', () {
    test('parses valid records and skips malformed/short lines', () async {
      const date = (44 << 9) | (6 << 5) | 15;
      const time = (12 << 11);
      final body = [
        'VER,100',
        '/DCIM/100OLYMP,P1.JPG,2048,0,$date,$time',
        'too,few,fields',
        '/DCIM/100OLYMP,BAD.JPG,notanumber,0,$date,$time',
        '/DCIM/100OLYMP,HID.JPG,100,2,$date,$time',
      ].join('\r\n');

      final api = _apiReturning((_) => http.Response(body, 200));
      final files = await api.listImages('/DCIM');
      expect(files.map((f) => f.filename), ['P1.JPG']);
      expect(files.first.size, 2048);
    });

    test('skips records with corrupt FAT dates', () async {
      const badDate = (44 << 9) | 1;
      const body = '/DCIM/100OLYMP,X.JPG,100,0,$badDate,0';
      final api = _apiReturning((_) => http.Response(body, 200));
      expect(await api.listImages('/DCIM'), isEmpty);
    });
  });

  group('CameraApi.deleteFile', () {
    test('returns true on HTTP 200 with clean body', () async {
      final api = _apiReturning((_) => http.Response('OK', 200));
      expect(await api.deleteFile(_file('P1.JPG')), isTrue);
    });

    test('returns false on non-200 status', () async {
      final api = _apiReturning((_) => http.Response('', 403));
      expect(await api.deleteFile(_file('P1.JPG')), isFalse);
    });

    test('returns false when 200 body contains error text', () async {
      final api = _apiReturning((_) => http.Response('ERROR: locked', 200));
      expect(await api.deleteFile(_file('P1.JPG')), isFalse);
    });

    test('returns false when the request throws', () async {
      final api = _apiReturning((_) => throw const SocketExceptionLike());
      expect(await api.deleteFile(_file('P1.JPG')), isFalse);
    });
  });

  group('CameraApi.deleteFiles', () {
    test('aggregates success and failure counts', () async {
      final api = _apiReturning((req) {
        if (req.url.toString().contains('P2.JPG')) {
          return http.Response('', 500);
        }
        return http.Response('OK', 200);
      });
      final result = await api.deleteFiles([
        _file('P1.JPG'),
        _file('P2.JPG'),
        _file('P3.JPG'),
      ]);
      expect(result.success, 2);
      expect(result.failed, 1);
    });
  });
}

class SocketExceptionLike implements Exception {
  const SocketExceptionLike();
  @override
  String toString() => 'SocketExceptionLike: simulated network failure';
}
