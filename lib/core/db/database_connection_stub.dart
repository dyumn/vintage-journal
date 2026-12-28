import 'package:drift/drift.dart';

/// Web fallback: the journal is a Windows + Android product, so there is no
/// database on the web. Touching the store there fails with a clear error
/// instead of breaking the Chrome theme verification build.
QueryExecutor openAppDatabase(String filePath) {
  throw UnsupportedError('The journal database is only available on Windows and Android.');
}
