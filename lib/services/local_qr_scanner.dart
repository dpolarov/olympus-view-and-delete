import 'package:flutter/services.dart';

/// Local Android QR capture. The platform returns only decoded text, never an
/// image, file or network result. Callers must not log the returned payload.
class LocalQrScanner {
  LocalQrScanner._();

  static const _channel = MethodChannel('com.flynew.photomanager/local_qr');

  static Future<String?> scan({required String prompt}) =>
      _channel.invokeMethod<String>('scan', {'prompt': prompt});
}
