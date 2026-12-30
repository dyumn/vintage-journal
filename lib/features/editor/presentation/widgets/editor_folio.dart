import 'package:flutter/material.dart';
import 'package:vintage_journal/core/theme/layout_tokens.dart';
import 'package:vintage_journal/core/theme/vintage_colors.dart';

/// Phase 3.5 editor paper: on desktop (`>= 720 px`) the canvas sits on a
/// centered folio sheet (16 px radius, hairline border, soft shadow) with
/// canvas margins around it. On mobile the paper fills the screen.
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
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
      child: Container(
        key: const ValueKey('editor-folio'),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: colors.bgSurface,
          borderRadius: BorderRadius.circular(VintageRadii.folio),
          border: Border.all(color: colors.borderHairline),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: dark ? 0.30 : 0.07),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: child,
      ),
    );
  }
}
