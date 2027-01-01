import 'package:flutter/material.dart';
import 'package:vintage_journal/core/theme/vintage_colors.dart';
import 'package:vintage_journal/core/theme/vintage_label.dart';
import 'package:vintage_journal/core/widgets/desktop_folio_scaffold.dart';

/// Placeholder for a screen that a later phase implements. Every tab and
/// button of the shell routes cleanly to one of these until then.
class PhaseStubScreen extends StatelessWidget {
  const PhaseStubScreen({
    super.key,
    required this.title,
    required this.phase,
    required this.description,
    this.icon = Icons.construction_outlined,
    this.detail,
  });

  final String title;
  final int phase;
  final String description;
  final IconData icon;

  /// Optional extra line, e.g. the date a new entry is for.
  final String? detail;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = VintageColors.of(context);
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: colors.inkSecondary,
    );
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: DesktopFolioScaffold(
        folioKey: const ValueKey('stub-folio'),
        padding: const EdgeInsets.fromLTRB(32, 52, 32, 52),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: colors.inkSecondary),
            const SizedBox(height: 16),
            Text(title, style: theme.textTheme.headlineSmall),
            const SizedBox(height: 8),
            VintageLabel('Arrives in Phase $phase'),
            const SizedBox(height: 12),
            Text(
              description,
              textAlign: TextAlign.center,
              style: muted,
            ),
            if (detail != null) ...[
              const SizedBox(height: 8),
              Text(detail!, style: muted),
            ],
          ],
        ),
      ),
    );
  }
}
