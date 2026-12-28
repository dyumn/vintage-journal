import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:vintage_journal/core/db/app_database.dart';
import 'package:vintage_journal/core/db/repositories/entry_repository.dart';

import 'test_support.dart';

void main() {
  late AppDatabase db;
  late EntryRepository entries;

  setUp(() async {
    db = openTestDatabase();
    entries = await seededEntryRepository(db);
  });
  tearDown(() => db.close());

  test('insert, read, replace and favorite', () async {
    final id = await entries.insert(testEntry(
      title: 'A page, a pause',
      body: 'Window light and a little time to read.',
      moodId: 1,
    ));

    final stored = await entries.getById(id);
    expect(stored!.title, 'A page, a pause');
    expect(stored.bodyPlain, 'Window light and a little time to read.');
    expect(stored.entryDate, DateTime(2026, 12, 27));
    expect(stored.notebookId, 1);
    expect(stored.moodId, 1);
    expect(stored.isFavorite, isFalse);
    expect(stored.deletedAt, isNull);

    await entries.replace(stored.copyWith(title: 'A page'));
    expect((await entries.getById(id))!.title, 'A page');

    await entries.setFavorite(id, value: true);
    expect((await entries.getById(id))!.isFavorite, isTrue);
  });

  test('watchActive lists newest first and can filter by notebook', () async {
    await entries.insert(testEntry(title: 'older', date: DateTime(2026, 12, 20)));
    await entries.insert(testEntry(title: 'newer', date: DateTime(2026, 12, 27)));
    final trips = await db.into(db.notebooks).insert(
      NotebooksCompanion.insert(name: 'Trips'),
    );
    await entries.insert(testEntry(
      title: 'trip', date: DateTime(2026, 12, 25), notebookId: trips,
    ));

    expect((await entries.watchActive().first).map((e) => e.title),
        ['newer', 'trip', 'older']);
    expect(
      (await entries.watchActive(notebookId: trips).first).map((e) => e.title),
      ['trip'],
    );
  });

  test('soft delete moves to Recycle Bin, restore brings back, purge erases',
      () async {
    final a = await entries.insert(testEntry(title: 'a'));
    final b = await entries.insert(testEntry(title: 'b'));
    await entries.addComment(a, 'Later: still true.');
    await entries.addMedia(EntryMediaCompanion.insert(
      entryId: a, type: 'photo', localPath: 'media/photos/x.jpg',
    ));

    await entries.moveToRecycleBin(a);
    expect((await entries.watchActive().first).map((e) => e.id), [b]);
    expect((await entries.watchRecycleBin().first).map((e) => e.id), [a]);
    expect(await entries.getById(a), isNotNull, reason: 'soft delete keeps the row');

    await entries.restoreFromRecycleBin(a);
    expect(await entries.watchRecycleBin().first, isEmpty);
    expect((await entries.watchActive().first).map((e) => e.id).toSet(), {a, b});

    await entries.moveToRecycleBin(a);
    await entries.purge(a);
    expect(await entries.getById(a), isNull);
    expect(await db.select(db.entryComments).get(), isEmpty);
    expect(await db.select(db.entryMedia).get(), isEmpty);

    await entries.moveToRecycleBin(b);
    await entries.emptyRecycleBin();
    expect(await db.select(db.entries).get(), isEmpty);
  });

  test('full-text search over title and body', () async {
    final kitchen = await entries.insert(testEntry(
      title: 'Kitchen cinnamon',
      body: 'The kitchen smelled of cinnamon. We stayed at the table.',
    ));
    await entries.insert(testEntry(
      title: 'Walk', body: 'A long walk with no destination.',
    ));

    expect((await entries.search('cinnamon').first).map((e) => e.id), [kitchen]);
    expect((await entries.search('CINN').first).map((e) => e.id), [kitchen],
        reason: 'prefix match, case-insensitive');
    expect((await entries.search('cinnamon table').first).map((e) => e.id),
        [kitchen], reason: 'all terms must match');
    expect(await entries.search('cinnamon bread').first, isEmpty);
    expect(await entries.search('   ').first, isEmpty);
    expect(await entries.search('" AND -or').first, isEmpty,
        reason: 'hostile input must not throw');

    final stored = (await entries.getById(kitchen))!;
    await entries.replace(stored.copyWith(
      title: 'Quiet morning', bodyPlain: 'Coffee by the window.',
    ));
    expect(await entries.search('cinnamon').first, isEmpty, reason: 're-indexed');
    expect((await entries.search('coffee').first).map((e) => e.id), [kitchen]);

    await entries.moveToRecycleBin(kitchen);
    expect(await entries.search('coffee').first, isEmpty,
        reason: 'trashed entries are hidden');
  });

  test('tags, comments and media follow their entry', () async {
    final e = await entries.insert(testEntry());
    final family = await db.into(db.tags).insert(TagsCompanion.insert(
      name: 'family', colorHex: const Value('#4E7496'),
    ));
    final trip = await db.into(db.tags).insert(TagsCompanion.insert(name: 'trip'));

    await entries.setTags(e, {trip, family});
    expect((await entries.watchTags(e).first).map((t) => t.name), ['family', 'trip']);
    await entries.setTags(e, {family});
    expect((await entries.watchTags(e).first).map((t) => t.name), ['family']);

    final comment = await entries.addComment(e, 'Addendum');
    expect((await entries.watchComments(e).first).single.id, comment);
    await entries.deleteComment(comment);
    expect(await entries.watchComments(e).first, isEmpty);

    final media = await entries.addMedia(EntryMediaCompanion.insert(
      entryId: e, type: 'audio', localPath: 'media/audio/a.m4a',
    ));
    expect((await entries.watchMedia(e).first).single.id, media);
    await entries.removeMedia(media);
    expect(await entries.watchMedia(e).first, isEmpty);
  });

  test('foreign keys are enforced', () {
    expect(
      entries.insert(EntriesCompanion.insert(
        entryDate: DateTime.now(), notebookId: const Value(999),
      )),
      throwsA(anything),
    );
  });
}
