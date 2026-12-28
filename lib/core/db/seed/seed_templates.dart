import 'dart:convert';

/// A built-in diary template; [lines] become a one-insert-per-line Delta.
class TemplateSeed {
  const TemplateSeed(
    this.id,
    this.name,
    this.description,
    this.category,
    this.lines,
  );

  final int id;
  final String name;
  final String description;
  final String category;
  final List<String> lines;
}

/// The 4 built-in templates (plan §3.2-4).
const List<TemplateSeed> builtInTemplates = [
  TemplateSeed(1, 'Four-panel diary', 'Morning, afternoon, evening and night in four short panels.', 'Reflection', [
    'Morning',
    '',
    'Afternoon',
    '',
    'Evening',
    '',
    'Night',
    '',
  ]),
  TemplateSeed(2, '3-2-1 Journal', 'Three good things, two worries, one hope.', 'Gratitude', [
    '3 things that went well',
    '1. ',
    '2. ',
    '3. ',
    '2 things on my mind',
    '1. ',
    '2. ',
    '1 thing I hope for',
    '',
  ]),
  TemplateSeed(3, 'Three-line diary', 'What happened, what I felt, what I take away.', 'Quick', [
    'Today ',
    'I felt ',
    'I will remember ',
  ]),
  TemplateSeed(4, 'Daily Log', 'Weather, tasks and notes for the day.', 'Daily', [
    'Weather: ',
    'To do',
    '1. ',
    '2. ',
    'Notes',
    '',
  ]),
];

final String _newline = String.fromCharCode(10);

/// Minimal Quill Delta: one plain insert op per line, each ending in a newline.
String quillDelta(Iterable<String> lines) => jsonEncode({
  'ops': [
    for (final line in lines) {'insert': '$line$_newline'},
  ],
});

/// JSON body of an Inspiration category row: `{"prompts": [...]}`.
String promptsJson(Iterable<String> prompts) =>
    jsonEncode({'prompts': prompts.toList()});
