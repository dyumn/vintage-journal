import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vintage_journal/core/db/app_database.dart';
import 'package:vintage_journal/core/db/database_providers.dart';
import 'package:vintage_journal/core/theme/vintage_colors.dart';
import 'package:vintage_journal/features/editor/presentation/widgets/picker_layout.dart';

/// Multi-select tag picker with inline "create". Returns the chosen tag ids.
Future<Set<int>?> showTagsSheet(
  BuildContext context, {
  required Set<int> selectedIds,
}) {
  return showCompactPicker<Set<int>>(
    context,
    builder: (context) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: SizedBox(
          height: 420,
          child: _TagsSheet(initial: selectedIds),
        ),
      ),
    ),
  );
}

class _TagsSheet extends ConsumerStatefulWidget {
  const _TagsSheet({required this.initial});

  final Set<int> initial;

  @override
  ConsumerState<_TagsSheet> createState() => _TagsSheetState();
}

class _TagsSheetState extends ConsumerState<_TagsSheet> {
  late final Set<int> _selected = {...widget.initial};
  final _newController = TextEditingController();

  @override
  void dispose() {
    _newController.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    final name = _newController.text.trim();
    if (name.isEmpty) return;
    final repo = await ref.read(tagRepositoryProvider.future);
    final all = await repo.getAll();
    final match = all.where((t) => t.name.toLowerCase() == name.toLowerCase());
    final id = match.isEmpty
        ? await repo.insert(TagsCompanion.insert(name: name, colorHex: const Value(null)))
        : match.first.id;
    setState(() {
      _selected.add(id);
      _newController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = VintageColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const PickerTitle('Tags'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  key: const ValueKey('new-tag-input'),
                  controller: _newController,
                  decoration: const InputDecoration(
                    hintText: 'New tag',
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                  ),
                  onSubmitted: (_) => _create(),
                ),
              ),
              IconButton(
                key: const ValueKey('new-tag-add'),
                tooltip: 'Create tag',
                color: colors.accentPrimary,
                icon: const Icon(Icons.add),
                onPressed: _create,
              ),
            ],
          ),
        ),
        Expanded(
          child: Consumer(
            builder: (context, ref, _) {
              final tagsAsync = ref.watch(tagRepositoryProvider);
              return tagsAsync.when(
                data: (repo) => StreamBuilder<List<Tag>>(
                  stream: repo.watchAll(),
                  builder: (context, snap) {
                    final tags = snap.data ?? const <Tag>[];
                    return ListView(
                      shrinkWrap: true,
                      children: [
                        for (final t in tags)
                          CheckboxListTile(
                            key: ValueKey('tag-${t.id}'),
                            dense: true,
                            contentPadding:
                                const EdgeInsets.symmetric(horizontal: 12),
                            activeColor: colors.accentPrimary,
                            value: _selected.contains(t.id),
                            title: Text(t.name),
                            onChanged: (v) => setState(
                              () => v == true
                                  ? _selected.add(t.id)
                                  : _selected.remove(t.id),
                            ),
                          ),
                        if (tags.isEmpty)
                          const Padding(
                            padding: EdgeInsets.all(20),
                            child: Text('No tags yet — type one above.'),
                          ),
                      ],
                    );
                  },
                ),
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, _) => const SizedBox.shrink(),
              );
            },
          ),
        ),
        const Divider(height: 1, thickness: 1),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
          child: Row(
            children: [
              Text('Selected ${_selected.length}',
                  style: Theme.of(context).textTheme.bodySmall),
              const Spacer(),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              const SizedBox(width: 6),
              FilledButton(
                key: const ValueKey('tags-done'),
                style: FilledButton.styleFrom(
                  backgroundColor: colors.accentPrimary,
                  foregroundColor: Theme.of(context).colorScheme.onPrimary,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 9,
                  ),
                  shape: const StadiumBorder(),
                ),
                onPressed: () => Navigator.pop(context, {..._selected}),
                child: const Text('Done'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
