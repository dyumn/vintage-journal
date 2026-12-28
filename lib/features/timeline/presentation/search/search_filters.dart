import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vintage_journal/core/theme/vintage_colors.dart';
import 'package:vintage_journal/features/timeline/application/search_providers.dart';
import 'package:vintage_journal/features/timeline/application/timeline_providers.dart';

/// Mood / Tag / Notebook filter chips of the search overlay.
class SearchFilters extends ConsumerWidget {
  const SearchFilters({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final moods = ref.watch(moodsProvider).asData?.value ?? const [];
    final tags = ref.watch(tagsProvider).asData?.value ?? const [];
    final notebooks = ref.watch(notebooksProvider).asData?.value ?? const [];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
      child: Row(
        children: [
          _FilterMenu(
            label: 'Mood',
            options: [for (final mood in moods) (id: mood.id, label: mood.label)],
            selectedId: ref.watch(searchMoodFilterProvider),
            onSelected: (id) => ref.read(searchMoodFilterProvider.notifier).set(id),
          ),
          const SizedBox(width: 8),
          _FilterMenu(
            label: 'Tag',
            options: [for (final tag in tags) (id: tag.id, label: tag.name)],
            selectedId: ref.watch(searchTagFilterProvider),
            onSelected: (id) => ref.read(searchTagFilterProvider.notifier).set(id),
          ),
          const SizedBox(width: 8),
          _FilterMenu(
            label: 'Notebook',
            options: [
              for (final notebook in notebooks)
                (id: notebook.id, label: notebook.name),
            ],
            selectedId: ref.watch(searchNotebookFilterProvider),
            onSelected: (id) =>
                ref.read(searchNotebookFilterProvider.notifier).set(id),
          ),
        ],
      ),
    );
  }
}

class _FilterMenu extends StatelessWidget {
  const _FilterMenu({
    required this.label,
    required this.options,
    required this.selectedId,
    required this.onSelected,
  });

  final String label;
  final List<({int id, String label})> options;
  final int? selectedId;
  final ValueChanged<int?> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = VintageColors.of(context);
    String? selectedLabel;
    for (final option in options) {
      if (option.id == selectedId) selectedLabel = option.label;
    }
    final active = selectedLabel != null;
    return PopupMenuButton<int?>(
      tooltip: 'Filter by ${label.toLowerCase()}',
      onSelected: onSelected,
      itemBuilder: (context) => [
        PopupMenuItem<int?>(
          value: null,
          child: Text('Any ${label.toLowerCase()}'),
        ),
        for (final option in options)
          PopupMenuItem<int?>(value: option.id, child: Text(option.label)),
      ],
      child: Chip(
        avatar: const Icon(Icons.expand_more, size: 18),
        label: Text(selectedLabel ?? label),
        backgroundColor: active ? colors.bgElevated : null,
        side: active ? BorderSide(color: colors.accentPrimary) : null,
      ),
    );
  }
}
