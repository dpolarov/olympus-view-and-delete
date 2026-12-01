import 'dart:typed_data';

/// Olympus thumbnail/resize endpoints return JPEG data. A camera can close a
/// Wi-Fi response early while still leaving us with a non-empty HTTP body, so
/// do a cheap structural check before putting bytes into persistent cache.
bool isCompleteCameraJpeg(Uint8List bytes, {int? expectedLength}) {
  if (expectedLength != null &&
      expectedLength > 0 &&
      bytes.lengthInBytes != expectedLength) {
    return false;
  }
  if (bytes.lengthInBytes < 4) return false;

  // JPEG SOI marker.
  if (bytes[0] != 0xFF || bytes[1] != 0xD8) return false;

  return _hasMainImageEnd(bytes);
}

bool _hasMainImageEnd(Uint8List bytes) {
  var offset = 2;
  while (offset + 1 < bytes.length) {
    if (bytes[offset] != 0xff) return false;
    while (offset + 1 < bytes.length && bytes[offset + 1] == 0xff) {
      offset++;
    }
    if (offset + 1 >= bytes.length) return false;
    final marker = bytes[offset + 1];
    offset += 2;
    if (marker == 0xd9) return true;
    if (offset + 1 >= bytes.length) return false;
    final length = (bytes[offset] << 8) | bytes[offset + 1];
    if (length < 2 || offset + length > bytes.length) return false;
    offset += length;
    if (marker == 0xda) offset = _scanEntropyEnd(bytes, offset);
  }
  return false;
}

// Skip APP/EXIF segments by length: a thumbnail EOI is not the main image EOI.
// OM-1 pads screennails well past the main EOI. Validate structure and HTTP
// length rather than imposing an arbitrary distance from the end of the body.
int _scanEntropyEnd(Uint8List bytes, int offset) {
  while (offset + 1 < bytes.length) {
    if (bytes[offset++] != 0xff) continue;
    final markerOffset = offset - 1;
    while (offset < bytes.length && bytes[offset] == 0xff) {
      offset++;
    }
    if (offset >= bytes.length) return bytes.length;
    final marker = bytes[offset++];
    if (marker == 0 || (marker >= 0xd0 && marker <= 0xd7)) continue;
    return markerOffset;
  }
  return bytes.length;
}
