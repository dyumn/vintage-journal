import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vintage_journal/core/navigation/app_routes.dart';
import 'package:vintage_journal/core/theme/layout_tokens.dart';
import 'package:vintage_journal/core/theme/vintage_colors.dart';
import 'package:vintage_journal/core/theme/vintage_textures.dart';
import 'package:vintage_journal/features/editor/application/editor_args.dart';
import 'package:vintage_journal/features/templates/presentation/inspiration_tab.dart';
import 'package:vintage_journal/features/templates/presentation/template_builder.dart';
import 'package:vintage_journal/features/templates/presentation/templates_header.dart';
import 'package:vintage_journal/features/templates/presentation/templates_tab.dart';

/// Diary Templates & Inspiration in a centered Vintage Folio on desktop and
/// a padded full-width column on mobile.
class TemplatesScreen extends ConsumerWidget {
  const TemplatesScreen({super.key, this.initialTab = 0});

  final int initialTab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = VintageColors.of(context);
    // Preload the Inspiration tab so switching to it shows prompts at once.
    ref.watch(inspirationCategoriesProvider);
    final desktop =
        MediaQuery.sizeOf(context).width >= AppBreakpoint.expandedMin;
    return DefaultTabController(
      length: 2,
      initialIndex: initialTab,
      animationDuration: Duration.zero,
      child: Scaffold(
        key: const ValueKey('templates-screen'),
        backgroundColor: colors.bgCanvas,
        body: desktop
            ? _desktopBody(context, ref, colors)
            : _mobileBody(context, ref, colors),
      ),
    );
  }

  Widget _desktopBody(
    BuildContext context,
    WidgetRef ref,
    VintageColors colors,
  ) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final content = _content(context, ref, colors, desktop: true);
    return Stack(
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: Stack(
              children: const [
                Positioned.fill(child: PaperGrainOverlay()),
                Positioned(
                  right: 16,
                  bottom: 20,
                  child: BotanicalIllustration(
                    VintageIllustrations.lavender,
                    key: ValueKey('templates-botanical-lavender'),
                    width: 320,
                    height: 320,
                    opacity: 0.12,
                    darkOpacity: 0.10,
                    screenBlend: true,
                  ),
                ),
              ],
            ),
          ),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 28),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 860),
                child: SizedBox.expand(
                  child: Container(
                    key: const ValueKey('templates-folio'),
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      color: colors.bgSurface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: colors.borderHairline),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(
                            alpha: dark ? 0.30 : 0.08,
                          ),
                          blurRadius: 28,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Positioned.fill(
                          child: IgnorePointer(
                            child: const PaperGrainOverlay(),
                          ),
                        ),
                        content,
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _mobileBody(
    BuildContext context,
    WidgetRef ref,
    VintageColors colors,
  ) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: _content(context, ref, colors, desktop: false),
      ),
    );
  }

  Widget _content(
    BuildContext context,
    WidgetRef ref,
    VintageColors colors, {
    required bool desktop,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TemplatesHeader(
          desktop: desktop,
          onNewTemplate: () => _newTemplate(context, ref),
        ),
        Divider(height: 1, color: colors.borderHairline),
        Expanded(
          child: TabBarView(
            children: [
              TemplatesTab(onUse: (args) => _openEditor(context, args)),
              InspirationTab(onWrite: (args) => _openEditor(context, args)),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _newTemplate(BuildContext context, WidgetRef ref) async {
    final created = await showTemplateBuilder(context);
    if (created && context.mounted) ref.invalidate(templatesListProvider);
  }

  void _openEditor(BuildContext context, EditorArgs args) {
    context.push(AppRoutes.entryNew, extra: args);
  }
}
