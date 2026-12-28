import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';

/// Native (Windows / Android) journal database connection. Never compiled
/// for the web; see `database_connection.dart`.
QueryExecutor openAppDatabase(String filePath) {
  final file = File(filePath);
  file.parent.createSync(recursive: true);
  return NativeDatabase.createInBackground(file);
}
