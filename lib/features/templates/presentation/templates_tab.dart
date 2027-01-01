import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vintage_journal/core/db/app_database.dart';
import 'package:vintage_journal/core/db/database_providers.dart';
import 'package:vintage_journal/core/theme/layout_tokens.dart';
import 'package:vintage_journal/core/theme/vintage_colors.dart';
import 'package:vintage_journal/features/editor/application/editor_args.dart';
import 'package:vintage_journal/features/editor/application/quill_text.dart';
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

/// `Templates` sub-tab: a 2-column stationery card grid on desktop and a
/// single column on mobile.
class TemplatesTab extends ConsumerWidget {
  const TemplatesTab({super.key, required this.onUse});

  final ValueChanged<EditorArgs> onUse;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final templates = ref.watch(templatesListProvider);
    final desktop =
        MediaQuery.sizeOf(context).width >= AppBreakpoint.expandedMin;
    return templates.when(
      data: (all) => GridView.builder(
        key: const ValueKey('templates-grid'),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: desktop ? 2 : 1,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          mainAxisExtent: 214,
        ),
        itemCount: all.length,
        itemBuilder: (context, index) {
          final template = all[index];
          return TemplateCard(
            key: ValueKey('template-${template.id}'),
            template: template,
            onUse: () => onUse(
              EditorArgs(prefill: prefillFromTemplate(template)),
            ),
          );
        },
      ),
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, _) => const Center(child: Text('Could not load templates.')),
    );
  }
}

/// Index-card style template tile with a 150ms hover lift.
class TemplateCard extends StatefulWidget {
  const TemplateCard({super.key, required this.template, required this.onUse});

  final Template template;
  final VoidCallback onUse;

  @override
  State<TemplateCard> createState() => _TemplateCardState();
}

class _TemplateCardState extends State<TemplateCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = VintageColors.of(context);
    final dark = theme.brightness == Brightness.dark;
    final template = widget.template;
    final snippet = deltaPreviewText(template.contentDeltaJson, maxLines: 4);
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOutCubic,
        transform: Matrix4.translationValues(0, _hovered ? -2 : 0, 0),
        decoration: BoxDecoration(
          color: colors.bgSurface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: colors.borderHairline.withValues(
              alpha: _hovered ? 0.95 : 0.75,
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(
                alpha: _hovered ? (dark ? 0.30 : 0.10) : (dark ? 0.18 : 0.04),
              ),
              blurRadius: _hovered ? 18 : 10,
              offset: Offset(0, _hovered ? 6 : 2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                template.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Expanded(
                child: Text(
                  snippet.isEmpty ? template.description : snippet,
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.inkSecondary,
                    height: 1.45,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Divider(height: 1, color: colors.borderHairline),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton.icon(
                    key: ValueKey('template-info-${template.id}'),
                    onPressed: () => showTemplatePreview(
                      context,
                      name: template.name,
                      description: template.description,
                      deltaJson: template.contentDeltaJson,
                    ),
                    style: TextButton.styleFrom(
                      foregroundColor: colors.inkSecondary,
                      minimumSize: const Size(0, 32),
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      visualDensity: VisualDensity.compact,
                      textStyle: theme.textTheme.labelMedium?.copyWith(
                        fontSize: 12,
                      ),
                    ),
                    icon: const Icon(Icons.info_outline, size: 15),
                    label: const Text('Preview'),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    key: ValueKey('template-use-${template.id}'),
                    onPressed: widget.onUse,
                    style: FilledButton.styleFrom(
                      backgroundColor: colors.accentPrimary,
                      foregroundColor: theme.colorScheme.onPrimary,
                      elevation: 0,
                      minimumSize: const Size(0, 32),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      visualDensity: VisualDensity.compact,
                      shape: const StadiumBorder(),
                      textStyle: theme.textTheme.labelMedium?.copyWith(
                        fontSize: 12,
                      ),
                    ),
                    child: const Text('Use'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
