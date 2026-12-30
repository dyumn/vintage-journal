import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vintage_journal/core/db/database_providers.dart';
import 'package:vintage_journal/core/preview/preview_catalog_stores.dart';
import 'package:vintage_journal/core/preview/preview_entry_store.dart';
import 'package:vintage_journal/core/preview/preview_seed.dart';
import 'package:vintage_journal/core/preview/preview_state.dart';

final previewStateProvider = Provider<PreviewState>((ref) {
  final state = seededPreviewState();
  ref.onDispose(state.dispose);
  return state;
});

/// Repository overrides that replace native Drift SQLite with the seeded
/// in-memory journal when the app runs on the web preview (`kIsWeb`).
final previewOverrides = [
  entryRepositoryProvider.overrideWith(
    (ref) async => PreviewEntryStore(ref.watch(previewStateProvider)),
  ),
  notebookRepositoryProvider.overrideWith(
    (ref) async => PreviewNotebookStore(ref.watch(previewStateProvider)),
  ),
  moodRepositoryProvider.overrideWith(
    (ref) async => PreviewMoodStore(ref.watch(previewStateProvider)),
  ),
  tagRepositoryProvider.overrideWith(
    (ref) async => PreviewTagStore(ref.watch(previewStateProvider)),
  ),
  templateRepositoryProvider.overrideWith(
    (ref) async => PreviewTemplateStore(ref.watch(previewStateProvider)),
  ),
  settingsRepositoryProvider.overrideWith(
    (ref) async => PreviewSettingsStore(ref.watch(previewStateProvider)),
  ),
];
