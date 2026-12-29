import 'dart:convert';

/// Pure Delta helpers (no widgets) shared by the editor, templates and tests.

/// `body_plain` for a Delta JSON list: embeds become a space, every line
/// break becomes `\n` (Quill stores them as `\n` inside inserts).
String deltaToPlain(List<dynamic>? deltaJson) {
  if (deltaJson == null) return '';
  final buffer = StringBuffer();
  for (final op in deltaJson) {
    final insert = (op as Map)['insert'];
    if (insert is String) {
      buffer.write(insert);
    } else {
      buffer.write(' ');
    }
  }
  // A fresh Quill document is exactly "\n"; strip trailing breaks only.
  final text = buffer.toString();
  return text.replaceFirst(RegExp(r'\n+$'), '');
}

String encodeDelta(List<dynamic> deltaJson) => jsonEncode(deltaJson);

List<dynamic> decodeDelta(String? json) {
  if (json == null || json.trim().isEmpty) return [ {'insert': '\n'} ];
  try {
    final decoded = jsonDecode(json);
    if (decoded is List) return decoded;
    if (decoded is Map && decoded['ops'] is List) {
      return decoded['ops'] as List;
    }
    return [ {'insert': '\n'} ];
  } on FormatException {
    return [ {'insert': '\n'}];
  }
}

/// A Delta of one paragraph per [lines], ending with Quill's trailing `\n`.
List<Map<String, dynamic>> linesToDelta(Iterable<String> lines) {
  // An empty insert op is rejected by Document.fromJson; keep Quill's
  // minimal trailing newline for a blank document.
  final text = lines.isEmpty ? '\n' : '${lines.join('\n')}\n';
  return [
    {'insert': text},
  ];
}

/// `HH:mm` timestamp line inserted by the toolbar.
String timestampLine(DateTime time, {String prefix = '— '}) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '$prefix${two(time.hour)}:${two(time.minute)} ';
}

/// Year-month label in the plan's `YYYY.MM` form.
String yearMonth(DateTime date, {String separator = '.'}) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${date.year}$separator${two(date.month)}';
}

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;
