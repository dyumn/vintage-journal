import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vintage_journal/core/theme/vintage_colors.dart';
import 'package:vintage_journal/features/timeline/application/search_providers.dart';
import 'package:vintage_journal/features/timeline/presentation/search/search_filters.dart';
import 'package:vintage_journal/features/timeline/presentation/search/search_result_tile.dart';

/// Full-text search overlay (plan §3.2-1 Search): instant FTS5 results for
/// the query, narrowed by mood, tag and notebook.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onQueryChanged);
  }

  void _onQueryChanged() {
    ref.read(searchQueryProvider.notifier).set(_controller.text);
  }

  @override
  void dispose() {
    _controller.removeListener(_onQueryChanged);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = VintageColors.of(context);
    final query = ref.watch(searchQueryProvider);
    final results = ref.watch(searchResultsProvider);
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: TextField(
          controller: _controller,
          autofocus: true,
          style: theme.textTheme.bodyLarge,
          decoration: InputDecoration(
            hintText: 'Search entries',
            hintStyle: TextStyle(color: colors.inkSecondary),
            border: InputBorder.none,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Close',
            icon: const Icon(Icons.close),
            onPressed: () => context.pop(),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SearchFilters(),
          const Divider(),
          Expanded(
            child: results.when(
              data: (entries) => entries.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32),
                        child: Text(
                          query.trim().isEmpty
                              ? 'Nothing matches these filters.'
                              : 'No entries match “${query.trim()}”.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colors.inkSecondary,
                          ),
                        ),
                      ),
                    )
                  : ListView.builder(
                      itemCount: entries.length,
                      itemBuilder: (context, index) =>
                          SearchResultTile(entry: entries[index]),
                    ),
              loading: () => const SizedBox.shrink(),
              error: (error, stackTrace) => Text('Search failed: $error'),
            ),
          ),
        ],
      ),
    );
  }
}
