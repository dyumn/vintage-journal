// Picks the journal database connection for the current platform.
export 'database_connection_stub.dart'
    if (dart.library.io) 'database_connection_native.dart';
