import 'package:flutter/material.dart';
import 'package:vintage_journal/core/theme/layout_tokens.dart';
import 'package:vintage_journal/core/theme/vintage_colors.dart';
import 'package:vintage_journal/features/settings/presentation/theme_controls_panel.dart';
import 'package:vintage_journal/features/settings/presentation/theme_specimen.dart';

/// Phase 0 demo home screen: switch Light/Dark and the four font presets and
/// watch the specimen re-theme live. Wide layouts (desktop) keep the controls
/// in a side pane; narrow layouts (phone) stack them above the specimen.
class ThemePreviewScreen extends StatelessWidget {
  const ThemePreviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = VintageColors.of(context);
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= AppBreakpoint.expandedMin;
            if (wide) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: 320,
                    child: ColoredBox(
                      color: colors.bgElevated,
                      child: ListView(
                        padding: const EdgeInsets.all(24),
                        children: const [ThemeControlsPanel()],
                      ),
                    ),
                  ),
                  const VerticalDivider(width: 1, thickness: 1),
                  const Expanded(
                    child: _PreviewScroll(child: ThemeSpecimen()),
                  ),
                ],
              );
            }
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 32),
              children: const [
                Card(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: ThemeControlsPanel(),
                  ),
                ),
                SizedBox(height: 24),
                ThemeSpecimen(),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Centers the specimen in the plan's reading column (section 1.2).
class _PreviewScroll extends StatelessWidget {
  const _PreviewScroll({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: ReadingWidth.max),
            child: child,
          ),
        ),
      ],
    );
  }
}
