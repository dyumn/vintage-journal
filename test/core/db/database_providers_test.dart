import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:vintage_journal/core/db/database_providers.dart';
import 'package:vintage_journal/core/db/repositories/settings_repository.dart';
import 'package:vintage_journal/core/storage/media_storage.dart';
import 'package:vintage_journal/core/storage/storage_providers.dart';

import 'test_support.dart';

void main() {
  test('providers open a seeded journal.db under <app_data> and create the '
      'media folders', () async {
    final appData = await Directory.systemTemp.createTemp('vintage_journal');
    final container = ProviderContainer(
      overrides: [appDataPathProvider.overrideWith((ref) async => appData.path)],
    );
    addTearDown(() async {
      container.dispose();
      // Give the background isolate a moment to release the file on Windows.
      await Future<void>.delayed(const Duration(milliseconds: 500));
      await appData.delete(recursive: true);
    });

    final db = await container.read(appDatabaseProvider.future);
    expect(await db.select(db.moods).get(), hasLength(8));
    expect(File(p.join(appData.path, databaseFileName)).existsSync(), isTrue);

    final entries = await container.read(entryRepositoryProvider.future);
    final id = await entries.insert(testEntry(title: 'from the provider'));
    expect((await entries.watchActive().first).map((e) => e.id), [id]);

    final settings = await container.read(settingsRepositoryProvider.future);
    expect(await settings.read(SettingsRepository.themeSettingsKey), isNull);

    final storage = await container.read(mediaStorageProvider.future);
    expect(MediaKind.values.every((k) => Directory(storage.folderPath(k)).existsSync()), isTrue);
  });
}
