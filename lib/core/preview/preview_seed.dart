import 'dart:convert';

import 'package:vintage_journal/core/db/app_database.dart';
import 'package:vintage_journal/core/db/seed/seed_inspiration.dart';
import 'package:vintage_journal/core/db/seed/seed_moods.dart';
import 'package:vintage_journal/core/db/seed/seed_templates.dart';
import 'package:vintage_journal/core/preview/preview_state.dart';
import 'package:vintage_journal/features/editor/application/quill_text.dart';

/// Realistic vintage journal content for the web preview build.
PreviewState seededPreviewState() {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final tags = _previewTags();
  final moods = _previewMoods();
  final notebooks = _previewNotebooks(today);
  final templates = _previewTemplates();

  DateTime dayAgo(int days) => DateTime(today.year, today.month, today.day - days);
  DateTime at(DateTime day, int hour, [int minute = 0]) =>
      DateTime(day.year, day.month, day.day, hour, minute);

  Entry entry({
    required int id,
    required DateTime date,
    required String title,
    required List<String> paragraphs,
    int? moodId,
    String? weather,
    String? location,
    int? notebookId = 1,
    Set<int> tagIds = const {},
    bool favorite = false,
    int hour = 9,
    int minute = 0,
  }) {
    final stamp = at(date, hour, minute);
    final body = paragraphs.join('\n\n');
    return Entry(
      id: id,
      notebookId: notebookId,
      entryDate: date,
      title: title,
      bodyDeltaJson: encodeDelta(linesToDelta([title, '', ...paragraphs])),
      bodyPlain: body,
      moodId: moodId,
      weatherCode: weather,
      locationText: location,
      paperTheme: 'parchment',
      isFavorite: favorite,
      createdAt: stamp,
      updatedAt: stamp,
    );
  }

  final entries = <Entry>[
    entry(
      id: 1,
      date: today,
      hour: 8,
      minute: 45,
      title: 'Winter stillness by the window',
      paragraphs: [
        'A dusting of frost on the pane, steaming tea, reading through the letters that arrived in yesterday’s post.',
        'There is a particular stillness to the house at this hour, before the street wakes.',
      ],
      moodId: 1,
      weather: 'snow',
      location: 'Study window',
      tagIds: {1, 2},
      favorite: true,
    ),
    entry(
      id: 2,
      date: today,
      hour: 20,
      minute: 15,
      title: 'Afternoon reflection at the library',
      paragraphs: [
        'Gathered notes on early typography and old ink recipes, then sat by the tall windows until the lamps came on.',
        'I want to remember how quiet the reading room felt in the rain.',
      ],
      moodId: 2,
      weather: 'rain',
      location: 'City library',
      tagIds: {1, 2},
    ),
    entry(
      id: 3,
      date: dayAgo(9),
      hour: 17,
      minute: 30,
      title: 'Rain on the old pine floors',
      paragraphs: [
        'The rain softened into a quiet mist, clinging to the glass as the light faded.',
        'Spent an hour tidying the bookshelf and found an old field notebook from another season.',
      ],
      moodId: 4,
      weather: 'rain',
      location: 'Home',
      tagIds: {1},
    ),
    entry(
      id: 4,
      date: dayAgo(18),
      hour: 7,
      minute: 20,
      title: 'Morning coffee and margin notes',
      paragraphs: [
        'Wrote three pages before breakfast and underlined the passages worth keeping.',
        'The coffee went cold twice while I was reading.',
      ],
      moodId: 1,
      weather: 'partly',
      location: 'Kitchen table',
      tagIds: {2},
    ),
    entry(
      id: 5,
      date: dayAgo(34),
      hour: 18,
      minute: 10,
      title: 'A walk past the closed bookshop',
      paragraphs: [
        'Peered through the window at the stacked paperbacks and made a small list for next month.',
        'The evening air smelled of woodsmoke and wet leaves.',
      ],
      moodId: 3,
      weather: 'cloudy',
      location: 'Old town',
      tagIds: {2},
    ),
    entry(
      id: 6,
      date: dayAgo(52),
      hour: 21,
      minute: 0,
      title: 'Letters I did not send',
      paragraphs: [
        'Wrote a long letter to an old friend, then folded it into the back of the writing desk.',
        'Some thoughts are better kept for a while before they are shared.',
      ],
      moodId: 5,
      weather: 'fog',
      tagIds: {1},
    ),
    entry(
      id: 7,
      date: dayAgo(78),
      hour: 10,
      minute: 5,
      title: 'The quiet of an early Sunday',
      paragraphs: [
        'Long shadows across the linen and a second pot of tea.',
        'Made a plan for the week that feels gentle enough to keep.',
      ],
      moodId: 2,
      weather: 'sunny',
      tagIds: {2},
    ),
    entry(
      id: 8,
      date: dayAgo(110),
      hour: 16,
      minute: 40,
      title: 'Notes from the museum',
      paragraphs: [
        'Copied down the labels from the cabinet of curiosities and sketched the brass compass.',
        'The rooms were nearly empty, which made the exhibits feel like secrets.',
      ],
      moodId: 3,
      weather: 'partly',
      tagIds: {1},
    ),
  ];

  // Keep a "this day last year" page for the On This Day card.
  final lastYear = DateTime(today.year - 1, today.month, today.day);
  entries.add(
    entry(
      id: 9,
      date: lastYear,
      hour: 19,
      minute: 30,
      title: 'A page from last year',
      paragraphs: [
        'Found this date in an older notebook and remembered the same quiet light.',
      ],
      moodId: 4,
      weather: 'cloudy',
      tagIds: {1},
    ),
  );

  final comments = <EntryComment>[
    EntryComment(
      id: 1,
      entryId: 1,
      body: 'Read this again on a grey morning.',
      createdAt: at(today, 12, 10),
    ),
    EntryComment(
      id: 2,
      entryId: 2,
      body: 'Keep the list of ink recipes nearby.',
      createdAt: at(today, 21, 0),
    ),
  ];

  return PreviewState(
    entries: entries,
    comments: comments,
    media: const [],
    notebooks: notebooks,
    moods: moods,
    tags: tags,
    entryTags: {
      for (final e in entries)
        if (e.id <= 8) e.id: _tagsFor(e.id),
      9: {1},
    },
    templates: templates,
  );
}

Set<int> _tagsFor(int entryId) => switch (entryId) {
  1 => {1, 2},
  2 => {1, 2},
  3 => {1},
  4 => {2},
  5 => {2},
  6 => {1},
  7 => {2},
  _ => {1},
};

List<Tag> _previewTags() => const [
  Tag(id: 1, name: 'reflections', colorHex: '#DCCFF2'),
  Tag(id: 2, name: 'quiet', colorHex: '#B8E3C5'),
  Tag(id: 3, name: 'morning', colorHex: '#F7D9B8'),
];

List<Mood> _previewMoods() => [
  for (var i = 0; i < seedMoods.length; i++)
    Mood(
      id: seedMoods[i].id,
      label: seedMoods[i].label,
      iconKey: seedMoods[i].iconKey,
      colorHex: seedMoods[i].colorHex,
      scoreValue: seedMoods[i].score,
      sortOrder: i,
      isDefault: true,
    ),
];

List<Notebook> _previewNotebooks(DateTime today) => [
  Notebook(
    id: 1,
    name: 'Ordinary wonders',
    coverStyleJson: jsonEncode({'cloth': 'slate'}),
    pageStyleJson: jsonEncode({'paper': 'natural_white'}),
    yearRange: '${today.year} — ${today.year + 4}',
    sortOrder: 0,
    createdAt: today,
  ),
];

List<Template> _previewTemplates() => [
  for (final t in builtInTemplates)
    Template(
      id: t.id,
      name: t.name,
      description: t.description,
      category: t.category,
      contentDeltaJson: quillDelta(t.lines),
      isBuiltIn: true,
    ),
  for (final c in inspirationCategories)
    Template(
      id: c.id,
      name: c.category,
      description: 'Inspiration prompts',
      category: inspirationCategory,
      contentDeltaJson: promptsJson(c.prompts),
      isBuiltIn: true,
    ),
];
