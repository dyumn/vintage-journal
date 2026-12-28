import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vintage_journal/core/db/app_database.dart';
import 'package:vintage_journal/core/db/database_providers.dart';
import 'package:vintage_journal/features/timeline/application/timeline_logic.dart';

/// "Today", overridable in tests.
final nowProvider = Provider<DateTime>((ref) => DateTime.now());

final entriesProvider = StreamProvider<List<Entry>>((ref) async* {
  final repo = await ref.watch(entryRepositoryProvider.future);
  yield* repo.watchActive();
});

final moodsProvider = StreamProvider<List<Mood>>((ref) async* {
  final repo = await ref.watch(moodRepositoryProvider.future);
  yield* repo.watchAll();
});

final notebooksProvider = StreamProvider<List<Notebook>>((ref) async* {
  final repo = await ref.watch(notebookRepositoryProvider.future);
  yield* repo.watchAll();
});

final tagsProvider = StreamProvider<List<Tag>>((ref) async* {
  final repo = await ref.watch(tagRepositoryProvider.future);
  yield* repo.watchAll();
});

/// Moods by id, for badges and filters.
final moodByIdProvider = Provider<AsyncValue<Map<int, Mood>>>((ref) {
  return ref.watch(moodsProvider).whenData(
    (moods) => {for (final mood in moods) mood.id: mood},
  );
});

/// Mood badge of [entry], or null when it has none.
Mood? moodFor(WidgetRef ref, Entry entry) {
  final moodId = entry.moodId;
  if (moodId == null) return null;
  return ref.watch(moodByIdProvider).asData?.value[moodId];
}

final timelineGroupsProvider = Provider<AsyncValue<List<TimelineGroup>>>((
  ref,
) {
  return ref.watch(entriesProvider).whenData(groupEntriesByMonth);
});

final blankDaysProvider = Provider<AsyncValue<List<DateTime>>>((ref) {
  final today = ref.watch(nowProvider);
  return ref.watch(entriesProvider).whenData(
    (entries) => blankDays(today: today, entries: entries),
  );
});

/// Comments of one entry, oldest first (the last one is the preview).
final entryCommentsProvider = StreamProvider.family<List<EntryComment>, int>((
  ref,
  entryId,
) async* {
  final repo = await ref.watch(entryRepositoryProvider.future);
  yield* repo.watchComments(entryId);
});

/// Whether the "A few days to return to" strip is collapsed.
class StripCollapsedNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void toggle() => state = !state;
}

final stripCollapsedProvider =
    NotifierProvider<StripCollapsedNotifier, bool>(StripCollapsedNotifier.new);
