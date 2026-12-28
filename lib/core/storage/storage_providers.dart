import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vintage_journal/core/storage/app_paths.dart';
import 'package:vintage_journal/core/storage/media_storage.dart';

/// `<app_data>` for this install. Throws on the web (see `app_paths.dart`).
final appDataPathProvider = FutureProvider<String>(
  (ref) => resolveAppDataPath(),
);

/// Media storage with its four folders created on first use.
final mediaStorageProvider = FutureProvider<MediaStorage>((ref) async {
  final storage = MediaStorage(
    appDataPath: await ref.watch(appDataPathProvider.future),
  );
  for (final kind in MediaKind.values) {
    await ensureDirectory(storage.folderPath(kind));
  }
  return storage;
});
