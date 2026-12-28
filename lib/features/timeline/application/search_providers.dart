import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vintage_journal/core/db/app_database.dart';
import 'package:vintage_journal/core/db/database_providers.dart';

class SearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void set(String value) => state = value;
}

final searchQueryProvider =
    NotifierProvider<SearchQueryNotifier, String>(SearchQueryNotifier.new);

/// One active filter (mood / tag / notebook id), or null for "any".
class SearchFilterNotifier extends Notifier<int?> {
  @override
  int? build() => null;

  void set(int? value) => state = value;
}

final searchMoodFilterProvider =
    NotifierProvider<SearchFilterNotifier, int?>(SearchFilterNotifier.new);
final searchTagFilterProvider =
    NotifierProvider<SearchFilterNotifier, int?>(SearchFilterNotifier.new);
final searchNotebookFilterProvider =
    NotifierProvider<SearchFilterNotifier, int?>(SearchFilterNotifier.new);

/// Ids of entries carrying [tagId].
final tagEntryIdsProvider = StreamProvider.family<Set<int>, int>((
  ref,
  tagId,
) async* {
  final tags = await ref.watch(tagRepositoryProvider.future);
  yield* tags.watchEntryIds(tagId);
});

/// Results of the search overlay: FTS5 matches for the query (or every
/// active entry when the query is empty), narrowed by the mood, tag and
/// notebook filters.
final searchResultsProvider = StreamProvider<List<Entry>>((ref) async* {
  final repo = await ref.watch(entryRepositoryProvider.future);
  final query = ref.watch(searchQueryProvider).trim();
  final moodId = ref.watch(searchMoodFilterProvider);
  final tagId = ref.watch(searchTagFilterProvider);
  final notebookId = ref.watch(searchNotebookFilterProvider);
  final tagged =
      tagId == null ? null : ref.watch(tagEntryIdsProvider(tagId)).asData?.value;

  final source = query.isEmpty ? repo.watchActive() : repo.search(query);
  yield* source.map(
    (entries) => [
      for (final entry in entries)
        if ((moodId == null || entry.moodId == moodId) &&
            (notebookId == null || entry.notebookId == notebookId) &&
            (tagId == null || (tagged?.contains(entry.id) ?? false)))
          entry,
    ],
  );
});
