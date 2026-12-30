import 'dart:async';

import 'package:vintage_journal/core/db/app_database.dart';

/// Shared mutable state behind the in-memory web preview stores.
class PreviewState {
  PreviewState({
    required List<Entry> entries,
    required List<EntryComment> comments,
    required List<EntryMediaItem> media,
    required List<Notebook> notebooks,
    required List<Mood> moods,
    required List<Tag> tags,
    required Map<int, Set<int>> entryTags,
    required List<Template> templates,
  }) : entries = [...entries],
       comments = [...comments],
       media = [...media],
       notebooks = [...notebooks],
       moods = [...moods],
       tags = [...tags],
       entryTags = {
         for (final entry in entryTags.entries) entry.key: {...entry.value},
       },
       templates = [...templates],
       nextEntryId = _next(entries, (e) => e.id),
       nextCommentId = _next(comments, (c) => c.id),
       nextMediaId = _next(media, (m) => m.id),
       nextNotebookId = _next(notebooks, (n) => n.id),
       nextMoodId = _next(moods, (m) => m.id),
       nextTagId = _next(tags, (t) => t.id),
       nextTemplateId = _next(templates, (t) => t.id);

  final List<Entry> entries;
  final List<EntryComment> comments;
  final List<EntryMediaItem> media;
  final List<Notebook> notebooks;
  final List<Mood> moods;
  final List<Tag> tags;
  final Map<int, Set<int>> entryTags;
  final List<Template> templates;
  final Map<String, String> settings = {};

  int nextEntryId;
  int nextCommentId;
  int nextMediaId;
  int nextNotebookId;
  int nextMoodId;
  int nextTagId;
  int nextTemplateId;

  final StreamController<void> _changes = StreamController<void>.broadcast();

  static int _next<T>(Iterable<T> items, int Function(T) idOf) {
    var highest = 0;
    for (final item in items) {
      final id = idOf(item);
      if (id > highest) highest = id;
    }
    return highest + 1;
  }

  Stream<T> watch<T>(T Function() read) async* {
    yield read();
    await for (final _ in _changes.stream) {
      yield read();
    }
  }

  void notify() {
    if (!_changes.isClosed) _changes.add(null);
  }

  void dispose() {
    _changes.close();
  }
}
