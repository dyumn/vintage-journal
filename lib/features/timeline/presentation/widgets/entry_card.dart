import 'package:flutter/material.dart';
import 'package:vintage_journal/core/db/app_database.dart';
import 'package:vintage_journal/core/theme/vintage_label.dart';
import 'package:vintage_journal/features/timeline/presentation/widgets/entry_actions.dart';
import 'package:vintage_journal/features/timeline/presentation/widgets/entry_card_content.dart';

import 'date_labels.dart';

/// Classic layout: the date sits inside the card (day number + weekday).
class EntryCard extends StatelessWidget {
  const EntryCard({super.key, required this.entry});

  final Entry entry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 12),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 8, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text('${entry.entryDate.day}', style: theme.textTheme.headlineMedium),
                const SizedBox(width: 8),
                VintageLabel(weekdayShort(entry.entryDate)),
                const Spacer(),
                EntryActions(entry: entry),
              ],
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: EntryCardContent(entry: entry),
            ),
          ],
        ),
      ),
    );
  }
}
