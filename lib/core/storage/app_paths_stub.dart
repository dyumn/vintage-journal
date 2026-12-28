/// Web fallback: the journal is a Windows + Android product with no file
/// storage on the web. Calls fail with a clear error instead of breaking the
/// Chrome theme verification build.
Future<String> resolveAppDataPath() async {
  throw UnsupportedError('App storage is only available on Windows and Android.');
}

Future<void> ensureDirectory(String path) async {
  throw UnsupportedError('App storage is only available on Windows and Android.');
}
