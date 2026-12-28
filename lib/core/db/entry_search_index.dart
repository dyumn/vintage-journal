/// FTS5 full-text index over `entries.title` + `entries.body_plain`, kept in
/// sync by triggers. It is an external-content table: the text lives only in
/// `entries`, the index stores just the tokens.
const String entrySearchIndexTable = 'entries_fts';

/// One statement each; run in order after the tables are created.
const List<String> entrySearchIndexStatements = [
  "CREATE VIRTUAL TABLE entries_fts USING fts5(title, body_plain, content='entries', content_rowid='id', tokenize='unicode61 remove_diacritics 2')",
  'CREATE TRIGGER entries_fts_after_insert AFTER INSERT ON entries BEGIN '
      'INSERT INTO entries_fts(rowid, title, body_plain) '
      'VALUES (new.id, new.title, new.body_plain); END',
  'CREATE TRIGGER entries_fts_after_delete AFTER DELETE ON entries BEGIN '
      "INSERT INTO entries_fts(entries_fts, rowid, title, body_plain) "
      "VALUES ('delete', old.id, old.title, old.body_plain); END",
  'CREATE TRIGGER entries_fts_after_update AFTER UPDATE OF title, body_plain '
      'ON entries BEGIN '
      "INSERT INTO entries_fts(entries_fts, rowid, title, body_plain) "
      "VALUES ('delete', old.id, old.title, old.body_plain); "
      'INSERT INTO entries_fts(rowid, title, body_plain) '
      'VALUES (new.id, new.title, new.body_plain); END',
];

/// Turns free text into a safe FTS5 MATCH expression: every term is quoted
/// and prefix-matched, so punctuation and SQL keywords never break the query.
String entrySearchQuery(String raw) {
  final terms = raw.split(' ').where((term) => term.isNotEmpty);
  return [
    for (final term in terms) '"${term.replaceAll('"', '""')}"*',
  ].join(' ');
}
