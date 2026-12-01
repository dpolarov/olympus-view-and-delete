/// Stub - should never be imported directly
Future<String> saveFileToDevice(
    String filename, List<int> bytes, String? dirPath) async {
  throw UnsupportedError('Platform not supported');
}

Future<String> getSaveDirectory() async {
  throw UnsupportedError('Platform not supported');
}

Future<void> ensureDirectory(String path) async {
  throw UnsupportedError('Platform not supported');
}

Future<String> saveStreamToDevice(String filename, Stream<List<int>> stream,
    String? dirPath, {int? expectedSize}) async {
  throw UnsupportedError('Platform not supported');
}
