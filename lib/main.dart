import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:vintage_journal/app.dart';
import 'package:vintage_journal/core/preview/preview_overrides.dart';

void main() {
  runApp(
    ProviderScope(
      // The web preview has no native SQLite: serve a seeded in-memory journal.
      overrides: kIsWeb ? previewOverrides : const [],
      child: const VintageJournalApp(),
    ),
  );
}
