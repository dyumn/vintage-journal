import 'package:flutter/material.dart';
import 'package:vintage_journal/core/theme/layout_tokens.dart';
import 'package:vintage_journal/core/theme/shad_theme.dart';
import 'package:vintage_journal/core/theme/vintage_colors.dart';
import 'package:vintage_journal/core/theme/vintage_textures.dart';

/// Shared centered elevated folio for desktop (`width >= 720 px`) and a
/// comfortably padded, scrollable full-width column on mobile. Used by content
/// tabs that are not the three-pane Home or the editor (Profile, Calendar,
/// Review) so no screen stretches edge-to-edge on a wide monitor.
class DesktopFolioScaffold extends StatelessWidget {
  const DesktopFolioScaffold({
    super.key,
    required this.child,
    this.maxWidth = 820,
    this.folioKey,
    this.padding = const EdgeInsets.fromLTRB(32, 26, 32, 32),
    this.mobilePadding = const EdgeInsets.fromLTRB(20, 12, 20, 32),
  });

  final Widget child;
  final double maxWidth;
  final Key? folioKey;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry mobilePadding;

  @override
  Widget build(BuildContext context) {
    final colors = VintageColors.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final desktop =
        MediaQuery.sizeOf(context).width >= AppBreakpoint.expandedMin;
    if (!desktop) {
      return SingleChildScrollView(
        padding: mobilePadding,
        child: child,
      );
    }
    return Stack(
      children: [
        const Positioned.fill(child: PaperGrainOverlay()),
        SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxWidth),
              child: Container(
                key: folioKey ?? const ValueKey('desktop-folio-sheet'),
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: colors.bgSurface,
                  borderRadius: BorderRadius.circular(VintageRadii.folio),
                  border: Border.all(color: colors.borderHairline),
                  boxShadow: vintageSheetShadow(
                    dark ? Brightness.dark : Brightness.light,
                  ),
                ),
                child: Stack(
                  children: [
                    Padding(padding: padding, child: child),
                    const Positioned.fill(child: PaperGrainOverlay()),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
