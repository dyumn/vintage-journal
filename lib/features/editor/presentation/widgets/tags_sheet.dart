import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vintage_journal/core/db/app_database.dart';
import 'package:vintage_journal/core/db/database_providers.dart';
import 'package:vintage_journal/core/theme/vintage_colors.dart';

/// Multi-select tag sheet with inline "create". Returns the chosen tag ids.
Future<Set<int>?> showTagsSheet(
  BuildContext context, {
  required Set<int> selectedIds,
}) async {
  return showModalBottomSheet<Set<int>>(
    context: context,
    isScrollControlled: true,
    backgroundColor: VintageColors.of(context).bgSurface,
    showDragHandle: true,
    builder: (context) => _TagsSheet(initial: selectedIds),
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
    final existing = await repo.getAll();
    final match = existing.where((t) => t.name.toLowerCase() == name.toLowerCase());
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
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: SizedBox(
          height: 420,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: Text('Tags', style: Theme.of(context).textTheme.titleMedium),
              ),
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
                        ),
                        onSubmitted: (_) => _create(),
                      ),
                    ),
                    IconButton(
                      key: const ValueKey('new-tag-add'),
                      tooltip: 'Create tag',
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
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                child: Row(
                  children: [
                    Text('Selected ${_selected.length}',
                        style: Theme.of(context).textTheme.bodySmall),
                    const Spacer(),
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancel'),
                    ),
                    FilledButton(
                      key: const ValueKey('tags-done'),
                      style: FilledButton.styleFrom(
                        backgroundColor: colors.accentPrimary,
                      ),
                      onPressed: () => Navigator.pop(context, {..._selected}),
                      child: const Text('Done'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
