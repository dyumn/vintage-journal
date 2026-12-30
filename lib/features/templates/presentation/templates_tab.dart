import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vintage_journal/core/db/app_database.dart';
import 'package:vintage_journal/core/db/database_providers.dart';
import 'package:vintage_journal/core/theme/layout_tokens.dart';
import 'package:vintage_journal/core/theme/vintage_colors.dart';
import 'package:vintage_journal/features/editor/application/editor_args.dart';
import 'package:vintage_journal/features/editor/application/quill_text.dart';
import 'package:vintage_journal/features/templates/presentation/template_builder.dart';
import 'package:vintage_journal/features/templates/presentation/template_preview.dart';

/// Converts a template row into editor arguments: template body as Delta.
EditorPrefill prefillFromTemplate(Template t) => EditorPrefill(
  title: '',
  deltaJson: decodeDelta(t.contentDeltaJson),
  sourceLabel: t.name,
);

/// Converts chosen Inspiration prompts into editor arguments: one prompt
/// per line, each followed by a blank line for the answer.
EditorPrefill prefillFromPrompts(List<String> prompts) => EditorPrefill(
  prompts: [for (final p in prompts) ...[p, '']],
  sourceLabel: 'Inspiration',
);

final templatesListProvider = FutureProvider<List<Template>>((ref) async {
  final repo = await ref.watch(templateRepositoryProvider.future);
  return repo.getVisibleTemplates();
});

/// `Templates` sub-tab: `+ New template` builder + built-in cards with
/// `Use` and `ⓘ` preview.
class TemplatesTab extends ConsumerWidget {
  const TemplatesTab({super.key, required this.onUse});

  final ValueChanged<EditorArgs> onUse;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final templates = ref.watch(templatesListProvider);
    return templates.when(
      data: (all) => ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          FilledButton.icon(
            key: const ValueKey('new-template'),
            onPressed: () async {
              final created = await showTemplateBuilder(context);
              if (created) ref.invalidate(templatesListProvider);
            },
            icon: const Icon(Icons.add),
            label: const Text('New template'),
          ),
          const SizedBox(height: 16),
          for (final t in all)
            TemplateCard(
              key: ValueKey('template-${t.id}'),
              template: t,
              onUse: () => onUse(
                EditorArgs(prefill: prefillFromTemplate(t)),
              ),
            ),
        ],
      ),
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, _) => const Center(child: Text('Could not load templates.')),
    );
  }
}

class TemplateCard extends StatelessWidget {
  const TemplateCard({super.key, required this.template, required this.onUse});

  final Template template;
  final VoidCallback onUse;

  @override
  Widget build(BuildContext context) {
    final colors = VintageColors.of(context);
    return Card(
      color: colors.bgSurface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(VintageRadii.card),
        side: BorderSide(color: colors.borderHairline),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    template.name,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                IconButton(
                  key: ValueKey('template-info-${template.id}'),
                  tooltip: 'Preview',
                  icon: const Icon(Icons.info_outline),
                  onPressed: () => showTemplatePreview(
                    context,
                    name: template.name,
                    description: template.description,
                    deltaJson: template.contentDeltaJson,
                  ),
                ),
                FilledButton(
                  key: ValueKey('template-use-${template.id}'),
                  style: FilledButton.styleFrom(backgroundColor: colors.accentPrimary),
                  onPressed: onUse,
                  child: const Text('Use'),
                ),
              ],
            ),
            Text(
              deltaPreviewText(template.contentDeltaJson, maxLines: 2),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: colors.inkSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

