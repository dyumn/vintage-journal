import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vintage_journal/core/navigation/app_routes.dart';
import 'package:vintage_journal/core/theme/vintage_colors.dart';
import 'package:vintage_journal/features/editor/application/editor_args.dart';
import 'package:vintage_journal/features/templates/presentation/inspiration_tab.dart';
import 'package:vintage_journal/features/templates/presentation/templates_tab.dart';

/// Diary Templates & Inspiration: two sub-tabs reached from the Timeline
/// header. `Use` / the write CTA open the Entry Editor pre-filled.
class TemplatesScreen extends ConsumerWidget {
  const TemplatesScreen({super.key, this.initialTab = 0});

  final int initialTab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = VintageColors.of(context);
    // Preload the Inspiration tab so switching to it shows prompts at once.
    ref.watch(inspirationCategoriesProvider);
    return DefaultTabController(
      length: 2,
      initialIndex: initialTab,
      animationDuration: Duration.zero,
      child: Scaffold(
        key: const ValueKey('templates-screen'),
        backgroundColor: colors.bgCanvas,
        appBar: AppBar(
          leading: IconButton(
            tooltip: 'Back',
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          title: const Text('Diary Templates'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Templates'),
              Tab(text: 'Inspiration'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            TemplatesTab(onUse: (args) => _openEditor(context, args)),
            InspirationTab(onWrite: (args) => _openEditor(context, args)),
          ],
        ),
      ),
    );
  }

  void _openEditor(BuildContext context, EditorArgs args) {
    context.push(AppRoutes.entryNew, extra: args);
  }
}
