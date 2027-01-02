import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:olympus_tg6_manager/services/camera_api.dart';

void main() {
  for (final raw in [false, true]) {
    test('reads camera EXIF from ${raw ? 'ORF' : 'JPEG'} bytes', () async {
      final api = _cameraReturning(_exifResponse(raw));
      addTearDown(api.dispose);

      expect(await api.mediaInfo(_photo(raw), video: false), {
        'px': '5184 × 3888',
        'ISO': '400',
        'ƒ': '2.8',
      });
    });
  }

  test('truncated EXIF falls back to the advertised image info', () async {
    final api = _cameraReturning(_exifResponse(false).sublist(0, 20));
    addTearDown(api.dispose);

    expect(await api.mediaInfo(_photo(false), video: false), {'ISO': '200'});
  });
}

CameraApi _cameraReturning(List<int> bytes) {
  return CameraApi(
    client: MockClient((req) async {
      if (req.url.path == '/get_exif.cgi') {
        return http.Response.bytes(
          bytes,
          200,
          headers: {'content-type': 'application/octet-stream'},
        );
      }
      expect(req.url.path, '/get_imageinfo.cgi');
      return http.Response('<info><ISO>200</ISO></info>', 200);
    }),
  )..networkIdentity = () async => 'test';
}

CameraFile _photo(bool raw) => CameraFile(
  source: CameraSource(
    network: 'test',
    commands: {'get_exif', 'get_imageinfo'},
  ),
  directory: '/DCIM/100OMSYS',
  filename: raw ? 'QA.ORF' : 'QA.JPG',
  size: 4000,
  attributes: 32,
  dateRaw: 22960,
  timeRaw: 123,
  date: DateTime(2026, 12, 1),
);

List<int> _exifResponse(bool raw) {
  final tiff = ByteData(102)
    ..setUint16(0, 0x4949)
    ..setUint16(2, raw ? 0x4f52 : 42, Endian.little)
    ..setUint32(4, 8, Endian.little)
    ..setUint16(8, 3, Endian.little)
    ..setUint16(50, 3, Endian.little)
    ..setUint32(94, 28, Endian.little)
    ..setUint32(98, 10, Endian.little);
  _field(tiff, 10, 0x0100, 4, 5184);
  _field(tiff, 22, 0x0101, 4, 3888);
  _field(tiff, 34, 0x8769, 4, 50);
  _field(tiff, 52, 0x8827, 3, 400);
  _field(tiff, 64, 0x829d, 5, 94);
  _field(tiff, 76, 0xa431, 4, 123456);
  final bytes = tiff.buffer.asUint8List();
  return raw
      ? bytes
      : [0xff, 0xd8, 0xff, 0xe1, 0, 110, ...'Exif\x00\x00'.codeUnits, ...bytes];
}

void _field(ByteData tiff, int offset, int tag, int type, int value) {
  tiff
    ..setUint16(offset, tag, Endian.little)
    ..setUint16(offset + 2, type, Endian.little)
    ..setUint32(offset + 4, 1, Endian.little)
    ..setUint32(offset + 8, value, Endian.little);
}
