import 'package:flutter/material.dart';
import 'package:vintage_journal/core/db/app_database.dart';
import 'package:vintage_journal/core/theme/vintage_colors.dart';
import 'package:vintage_journal/core/theme/vintage_label.dart';

import '../widgets/date_labels.dart';

/// One search hit: day + month, title, body preview.
class SearchResultTile extends StatelessWidget {
  const SearchResultTile({super.key, required this.entry});

  final Entry entry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = VintageColors.of(context);
    final title = entry.title.isNotEmpty ? entry.title : entry.bodyPlain;
    final hasPreview = entry.title.isNotEmpty && entry.bodyPlain.isNotEmpty;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 2),
      leading: SizedBox(
        width: 44,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('${entry.entryDate.day}', style: theme.textTheme.titleLarge),
            VintageLabel(monthShort(entry.entryDate)),
          ],
        ),
      ),
      title: Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.titleSmall,
      ),
      subtitle: hasPreview
          ? Text(
              entry.bodyPlain,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(color: colors.inkSecondary),
            )
          : null,
    );
  }
}
