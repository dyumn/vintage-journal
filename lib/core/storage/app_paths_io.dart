import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// `<app_data>`: the per-user application support folder, created on first
/// use. Native (Windows / Android) implementation; never compiled for web.
Future<String> resolveAppDataPath() async {
  final dir = await getApplicationSupportDirectory();
  await dir.create(recursive: true);
  return dir.path;
}

/// Creates [path] (and parents) if missing.
Future<void> ensureDirectory(String path) =>
    Directory(path).create(recursive: true);
