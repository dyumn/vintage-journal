import 'package:flutter/material.dart';
import 'package:vintage_journal/core/theme/layout_tokens.dart';
import 'package:vintage_journal/core/theme/shad_theme.dart';
import 'package:vintage_journal/core/theme/vintage_colors.dart';
import 'package:vintage_journal/core/theme/vintage_textures.dart';

/// Phase 3.6 editor paper: on desktop (`>= 720 px`) the canvas sits on a
/// centered 780 px folio sheet (16 px radius, hairline border, soft shadow)
/// with canvas margins around it. On mobile the paper fills the screen.
class EditorFolio extends StatelessWidget {
  const EditorFolio({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width < AppBreakpoint.expandedMin) return child;
    final colors = VintageColors.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
      child: Container(
        key: const ValueKey('editor-folio'),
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
          fit: StackFit.expand,
          children: [
            child,
            const Positioned.fill(child: PaperGrainOverlay()),
          ],
        ),
      ),
    );
  }
}
