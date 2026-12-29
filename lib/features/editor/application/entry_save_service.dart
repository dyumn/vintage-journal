import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vintage_journal/core/db/app_database.dart';
import 'package:vintage_journal/core/db/database_providers.dart';
import 'package:vintage_journal/core/db/repositories/entry_repository.dart';
import 'package:vintage_journal/features/editor/application/quill_text.dart';

/// Everything the editor form holds when Save is pressed.
class EntryDraft {
  EntryDraft({
    required this.date,
    required this.title,
    required this.deltaJson,
    this.moodId,
    this.weatherCode,
    this.notebookId,
    this.locationText,
    this.paperTheme,
    Set<int> tagIds = const {},
    List<EntryMediaCompanion> media = const [],
  }) : tagIds = Set.unmodifiable(tagIds),
       media = List.unmodifiable(media);

  final DateTime date;
  final String title;

  /// Quill Delta as the JSON list stored in `body_delta_json`.
  final List<dynamic> deltaJson;
  final int? moodId;
  final String? weatherCode;
  final int? notebookId;
  final String? locationText;
  final String? paperTheme;

  /// Tags attached on save (replaces the entry's tag set).
  final Set<int> tagIds;

  /// Media rows to attach (paths already inside `MediaStorage`). Only new
  /// rows are passed when editing; existing ones are left untouched.
  final List<EntryMediaCompanion> media;

  bool get isEmpty =>
      title.trim().isEmpty && deltaToPlain(deltaJson).trim().isEmpty;
}

/// Creates / updates an entry together with its tags and media rows. The
/// FTS5 index is maintained by database triggers, so nothing extra is needed.
class EntrySaveService {
  EntrySaveService(this._entries);

  final EntryRepository _entries;

  /// Returns the entry id. [existing] null creates a new entry.
  Future<int> save({Entry? existing, required EntryDraft draft}) async {
    final plain = deltaToPlain(draft.deltaJson);
    final deltaJson = encodeDelta(draft.deltaJson);
    final title = draft.title.trim();

    final int id;
    if (existing == null) {
      id = await _entries.insert(
        EntriesCompanion.insert(
          notebookId: Value(draft.notebookId),
          entryDate: draft.date,
          title: Value(title),
          bodyDeltaJson: Value(deltaJson),
          bodyPlain: Value(plain),
          moodId: Value(draft.moodId),
          weatherCode: Value(draft.weatherCode),
          locationText: Value(draft.locationText),
          paperTheme: Value(draft.paperTheme),
        ),
      );
    } else {
      id = existing.id;
      await _entries.replace(
        existing.copyWith(
          notebookId: Value(draft.notebookId),
          entryDate: draft.date,
          title: title,
          bodyDeltaJson: Value(deltaJson),
          bodyPlain: plain,
          moodId: Value(draft.moodId),
          weatherCode: Value(draft.weatherCode),
          locationText: Value(draft.locationText),
          paperTheme: Value(draft.paperTheme),
        ),
      );
    }

    await _entries.setTags(id, draft.tagIds);
    for (var i = 0; i < draft.media.length; i++) {
      await _entries.addMedia(
        draft.media[i].copyWith(entryId: Value(id), sortOrder: Value(i)),
      );
    }
    return id;
  }
}

final entrySaveServiceProvider = FutureProvider<EntrySaveService>(
  (ref) async => EntrySaveService(await ref.watch(entryRepositoryProvider.future)),
);
