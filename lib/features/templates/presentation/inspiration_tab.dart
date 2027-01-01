import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vintage_journal/core/db/app_database.dart';
import 'package:vintage_journal/core/db/database_providers.dart';
import 'package:vintage_journal/core/db/repositories/template_repository.dart';
import 'package:vintage_journal/core/theme/layout_tokens.dart';
import 'package:vintage_journal/core/theme/vintage_colors.dart';
import 'package:vintage_journal/features/editor/application/editor_args.dart';

IconData iconFor(String category) => switch (category.toLowerCase()) {
  'study' => Icons.school_outlined,
  'work' => Icons.work_outline,
  'life' => Icons.local_florist,
  'emotions' => Icons.favorite_outline,
  'sports' => Icons.directions_run,
  _ => Icons.lightbulb_outline,
};

/// Multi-select state shared by the Inspiration tab and its footer.
class SelectedPrompts extends Notifier<Set<String>> {
  @override
  Set<String> build() => const {};

  void toggle(String prompt) {
    final next = {...state};
    next.contains(prompt) ? next.remove(prompt) : next.add(prompt);
    state = next;
  }

  void clear() => state = const {};
}

final selectedPromptsProvider =
    NotifierProvider<SelectedPrompts, Set<String>>(SelectedPrompts.new);

/// One Inspiration category (a `templates` row) with its prompt list.
typedef PromptCategory = ({Template template, List<String> prompts});

PromptCategory toPromptCategory(Template t) =>
    (template: t, prompts: TemplateRepository.promptsOf(t));

final inspirationCategoriesProvider = FutureProvider<List<Template>>((ref) async {
  final repo = await ref.watch(templateRepositoryProvider.future);
  return repo.getInspiration();
});

/// `Inspiration` sub-tab: category pills, selectable prompt cards in a
/// responsive grid, and a footer pinned inside the folio width.
class InspirationTab extends ConsumerStatefulWidget {
  const InspirationTab({super.key, required this.onWrite});

  final ValueChanged<EditorArgs> onWrite;

  @override
  ConsumerState<InspirationTab> createState() => _InspirationTabState();
}

class _InspirationTabState extends ConsumerState<InspirationTab> {
  String? _category;
  List<PromptCategory> _categories = const [];

  @override
  Widget build(BuildContext context) {
    final colors = VintageColors.of(context);
    final desktop =
        MediaQuery.sizeOf(context).width >= AppBreakpoint.expandedMin;
    return Column(
      children: [
        Expanded(
          child: ref.watch(inspirationCategoriesProvider).when(
            data: (rows) {
              _categories = [for (final t in rows) toPromptCategory(t)];
              final active = _category ?? _categories.firstOrNull?.template.name;
              final current = _categories
                  .where((c) => c.template.name == active)
                  .firstOrNull;
              final prompts = current?.prompts ?? const <String>[];
              final selected = ref.watch(selectedPromptsProvider);
              return Column(
                children: [
                  _pillRow(context, active),
                  Expanded(
                    child: GridView.builder(
                      key: const ValueKey('inspiration-grid'),
                      padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: desktop ? 2 : 1,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        mainAxisExtent: 108,
                      ),
                      itemCount: prompts.length,
                      itemBuilder: (context, index) {
                        final prompt = prompts[index];
                        return _PromptCard(
                          key: ValueKey('prompt-$prompt'),
                          prompt: prompt,
                          selected: selected.contains(prompt),
                          onTap: () => ref
                              .read(selectedPromptsProvider.notifier)
                              .toggle(prompt),
                        );
                      },
                    ),
                  ),
                ],
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) => const Center(child: Text('Could not load prompts.')),
          ),
        ),
        _footer(context, colors),
      ],
    );
  }

  Widget _pillRow(BuildContext context, String? active) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
      child: Row(
        children: [
          for (final c in _categories)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                key: ValueKey('inspiration-${c.template.name}'),
                avatar: Icon(iconFor(c.template.name), size: 18),
                label: Text(c.template.name),
                selected: c.template.name == active,
                onSelected: (_) => setState(() => _category = c.template.name),
              ),
            ),
        ],
      ),
    );
  }

  Widget _footer(BuildContext context, VintageColors colors) {
    final selected = ref.watch(selectedPromptsProvider);
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: colors.borderHairline)),
      ),
      child: Material(
        key: const ValueKey('inspiration-footer'),
        color: colors.bgSurface,
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Selected topics (${selected.length})',
                    key: const ValueKey('selected-count'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
                const SizedBox(width: 12),
                FilledButton(
                  key: const ValueKey('inspiration-write'),
                  style: FilledButton.styleFrom(
                    backgroundColor: colors.accentPrimary,
                    foregroundColor: theme.colorScheme.onPrimary,
                    elevation: 0,
                    minimumSize: const Size(0, 38),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    shape: const StadiumBorder(),
                    textStyle: theme.textTheme.labelMedium,
                  ),
                  onPressed: selected.isEmpty
                      ? null
                      : () => widget.onWrite(_args(selected)),
                  child: const Text('Use selected'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Selected prompts in category order, one per line with a blank answer line.
  EditorArgs _args(Set<String> selected) {
    final prompts = [
      for (final c in _categories)
        for (final p in c.prompts)
          if (selected.contains(p)) p,
    ];
    ref.read(selectedPromptsProvider.notifier).clear();
    return EditorArgs(
      prefill: EditorPrefill(
        prompts: [for (final p in prompts) ...[p, '']],
        sourceLabel: 'Inspiration',
      ),
    );
  }
}

class _PromptCard extends StatelessWidget {
  const _PromptCard({
    super.key,
    required this.prompt,
    required this.selected,
    required this.onTap,
  });

  final String prompt;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = VintageColors.of(context);
    final radius = BorderRadius.circular(14);
    return Material(
      color: selected ? colors.bgElevated : colors.bgSurface,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(
          color: selected ? colors.accentPrimary : colors.borderHairline,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                selected ? Icons.check_circle : Icons.circle_outlined,
                size: 20,
                color: selected ? colors.accentPrimary : colors.inkSecondary,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  prompt,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(height: 1.4),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
