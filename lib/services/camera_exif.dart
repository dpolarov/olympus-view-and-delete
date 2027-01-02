import 'dart:typed_data';

/// Reads the displayable fields from the camera's partial JPEG or ORF payload.
Map<String, String> readCameraExif(Uint8List bytes) {
  final data = _exifData(ByteData.sublistView(bytes));
  if (data == null || data.lengthInBytes < 8) return {};
  final order = switch (data.getUint32(0)) {
    0x49492a00 || 0x4949524f => Endian.little,
    0x4d4d002a => Endian.big,
    _ => null,
  };
  if (order == null) return {};
  return _ExifFields(data, order).read();
}

ByteData? _exifData(ByteData data) {
  if (data.lengthInBytes < 2) return null;
  if (data.getUint16(0) != 0xffd8) return data;
  // JPEG segment lengths include the two-byte length field.
  for (var start = 2; start + 4 <= data.lengthInBytes;) {
    final marker = data.getUint16(start);
    if (marker < 0xffc0 || marker == 0xffda || marker == 0xffd9) break;
    final length = data.getUint16(start + 2);
    final end = start + 2 + length;
    if (length < 2 || end > data.lengthInBytes) break;
    if (marker == 0xffe1 &&
        length >= 8 &&
        data.getUint32(start + 4) == 0x45786966 &&
        data.getUint16(start + 8) == 0) {
      return ByteData.sublistView(data, start + 10, end);
    }
    start = end;
  }
  return null;
}

class _ExifFields {
  final ByteData data;
  final Endian order;

  const _ExifFields(this.data, this.order);

  Map<String, String> read() {
    final image = _directory(data.getUint32(4, order));
    final exif = _directory(_integer(image[0x8769]));
    final dimensions = _dimensions(image, exif);
    final iso = _integer(exif[0x8827]);
    final aperture = _ratio(exif[0x829d]);
    final exposure = _ratio(exif[0x829a]);
    final focalLength = _ratio(exif[0x920a]);
    final bias = _ratio(exif[0x9204]);
    final lens = _ascii(exif[0xa434]);
    return {
      'px': ?dimensions,
      if (iso != null) 'ISO': '$iso',
      if (aperture != null) 'ƒ': _decimal(aperture.value),
      if (exposure != null) 'Tv': '${exposure.text} s',
      if (focalLength != null) 'FL': '${_decimal(focalLength.value)} mm',
      if (bias != null) 'EV': _decimal(bias.value),
      'Lens': ?lens,
    };
  }

  String? _dimensions(Map<int, int> image, Map<int, int> exif) {
    final width = _integer(exif[0xa002]) ?? _integer(image[0x0100]);
    final height = _integer(exif[0xa003]) ?? _integer(image[0x0101]);
    return width != null && height != null ? '$width × $height' : null;
  }

  Map<int, int> _directory(int? start) {
    if (start == null || start < 8 || !_contains(start, 2)) return {};
    final count = data.getUint16(start, order);
    final entries = start + 2;
    if (!_contains(entries, count * 12)) return {};
    return {
      for (var offset = entries; offset < entries + count * 12; offset += 12)
        data.getUint16(offset, order): offset,
    };
  }

  int? _integer(int? entry) {
    if (entry == null || data.getUint32(entry + 4, order) != 1) return null;
    return switch (data.getUint16(entry + 2, order)) {
      3 => data.getUint16(entry + 8, order),
      4 => data.getUint32(entry + 8, order),
      _ => null,
    };
  }

  _Ratio? _ratio(int? entry) {
    if (entry == null || data.getUint32(entry + 4, order) != 1) return null;
    final type = data.getUint16(entry + 2, order);
    final offset = data.getUint32(entry + 8, order);
    if ((type != 5 && type != 10) || !_contains(offset, 8)) return null;
    final read = type == 10 ? data.getInt32 : data.getUint32;
    final denominator = read(offset + 4, order);
    return denominator == 0 ? null : _Ratio(read(offset, order), denominator);
  }

  String? _ascii(int? entry) {
    if (entry == null || data.getUint16(entry + 2, order) != 2) return null;
    final length = data.getUint32(entry + 4, order);
    final offset = length <= 4 ? entry + 8 : data.getUint32(entry + 8, order);
    if (length == 0 || length > 96 || !_contains(offset, length)) return null;
    final bytes = Uint8List.sublistView(data, offset, offset + length);
    final value = bytes.takeWhile((byte) => byte != 0);
    if (value.any((byte) => byte < 32 || byte > 126)) return null;
    final text = String.fromCharCodes(value).trim();
    return text.isEmpty ? null : text;
  }

  bool _contains(int offset, int length) =>
      offset <= data.lengthInBytes - length;
}

class _Ratio {
  final int numerator;
  final int denominator;

  const _Ratio(this.numerator, this.denominator);

  double get value => numerator / denominator;

  String get text {
    final divisor = numerator.gcd(denominator);
    final reduced = denominator ~/ divisor;
    return reduced == 1
        ? '${numerator ~/ divisor}'
        : '${numerator ~/ divisor}/$reduced';
  }
}

String _decimal(double value) =>
    value.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');
