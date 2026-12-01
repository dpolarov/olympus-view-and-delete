import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:olympus_tg6_manager/services/camera_image_validator.dart';

void main() {
  test('accepts a complete JPEG response', () {
    final bytes = Uint8List.fromList(<int>[
      0xFF,
      0xD8,
      0xff,
      0xda,
      0,
      2,
      0x01,
      0x02,
      0x03,
      0xFF,
      0xD9,
    ]);

    expect(isCompleteCameraJpeg(bytes), isTrue);
    expect(isCompleteCameraJpeg(bytes, expectedLength: bytes.length), isTrue);
  });

  test('rejects a truncated JPEG without EOI marker', () {
    final bytes = Uint8List.fromList(<int>[
      0xFF,
      0xD8,
      0xff,
      0xda,
      0,
      2,
      0x01,
      0x02,
      0x03,
    ]);

    expect(isCompleteCameraJpeg(bytes), isFalse);
  });

  test('rejects a non-JPEG HTTP body', () {
    final bytes = Uint8List.fromList('ERROR'.codeUnits);

    expect(isCompleteCameraJpeg(bytes), isFalse);
  });

  test('rejects content-length mismatch', () {
    final bytes = Uint8List.fromList(<int>[
      0xFF,
      0xD8,
      0xff,
      0xda,
      0,
      2,
      0x01,
      0x02,
      0xFF,
      0xD9,
    ]);

    expect(
      isCompleteCameraJpeg(bytes, expectedLength: bytes.length + 10),
      isFalse,
    );
  });

  test('accepts OM-1 screennail padding beyond 66 bytes', () {
    final bytes = Uint8List.fromList(<int>[
      0xFF,
      0xD8,
      0xff,
      0xda,
      0,
      2,
      0x01,
      0x02,
      0xFF,
      0xD9,
      ...List.filled(4096, 0),
    ]);

    expect(isCompleteCameraJpeg(bytes), isTrue);
  });
  test('embedded thumbnail EOI does not complete a truncated main image', () {
    final bytes = Uint8List.fromList([
      0xff,
      0xd8,
      0xff,
      0xe1,
      0,
      6,
      0xff,
      0xd8,
      0xff,
      0xd9,
      0xff,
      0xda,
      0,
      2,
      1,
      2,
      3,
    ]);
    expect(isCompleteCameraJpeg(bytes), isFalse);
  });

  test('accepts stuffed bytes, restart markers and progressive scans', () {
    final bytes = Uint8List.fromList([
      0xff,
      0xd8,
      0xff,
      0xda,
      0,
      2,
      1,
      0xff,
      0,
      2,
      0xff,
      0xd0,
      3,
      0xff,
      0xda,
      0,
      2,
      4,
      0xff,
      0xd9,
      ...List.filled(1024, 0),
    ]);
    expect(isCompleteCameraJpeg(bytes), isTrue);
  });

  test('rejects invalid segment lengths even if body contains EOI', () {
    final bytes = Uint8List.fromList([
      0xff,
      0xd8,
      0xff,
      0xe1,
      0xff,
      0xff,
      0xff,
      0xd9,
    ]);
    expect(isCompleteCameraJpeg(bytes), isFalse);
  });
}
