import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:vintage_journal/core/theme/font_preset.dart';
import 'package:vintage_journal/core/theme/layout_tokens.dart';
import 'package:vintage_journal/core/theme/shad_theme.dart';
import 'package:vintage_journal/core/theme/vintage_colors.dart';
import 'package:vintage_journal/core/theme/vintage_typography.dart';

/// Mobile: bottom sheet. Desktop (`>= 720 px`): compact centered [ShadDialog]
/// capped at 420 px with a hairline border, soft shadow, outside-tap and
/// Escape dismissal.
Future<T?> showCompactPicker<T>(
  BuildContext context, {
  required WidgetBuilder builder,
}) {
  final colors = VintageColors.of(context);
  final brightness = Theme.of(context).brightness;
  final desktop =
      MediaQuery.sizeOf(context).width >= AppBreakpoint.expandedMin;
  if (!desktop) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: colors.bgSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(VintageRadii.folio),
        ),
      ),
      builder: builder,
    );
  }

  final barrierColor = Colors.black.withValues(
    alpha: brightness == Brightness.dark ? 0.56 : 0.26,
  );
  final dialog = _PickerDialog(builder: builder);
  if (ShadTheme.maybeOf(context) != null) {
    return showShadDialog<T>(
      context: context,
      barrierColor: barrierColor,
      builder: (_) => dialog,
    );
  }
  // Direct widget tests can mount a picker under a plain MaterialApp. Supply
  // the same vintage ShadTheme locally instead of assuming an ancestor.
  return showDialog<T>(
    context: context,
    barrierDismissible: true,
    barrierColor: barrierColor,
    builder: (dialogContext) {
      final theme = Theme.of(dialogContext);
      final preset = theme.extension<VintageTypography>()?.preset ??
          FontPreset.defaultPreset;
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: ShadTheme(
            data: buildShadTheme(
              brightness: theme.brightness,
              fontPreset: preset,
            ),
            child: dialog,
          ),
        ),
      );
    },
  );
}

class _PickerDialog extends StatelessWidget {
  const _PickerDialog({required this.builder});

  final WidgetBuilder builder;

  @override
  Widget build(BuildContext context) {
    final colors = VintageColors.of(context);
    final brightness = Theme.of(context).brightness;
    const constraints = BoxConstraints(
      maxWidth: DesktopPane.pickerMax,
      maxHeight: 560,
    );
    return ShadDialog(
      radius: BorderRadius.circular(VintageRadii.folio),
      backgroundColor: colors.bgSurface,
      border: Border.all(color: colors.borderHairline),
      shadows: vintageSheetShadow(brightness),
      padding: EdgeInsets.zero,
      closeIcon: Icon(Icons.close, size: 18, color: colors.inkSecondary),
      constraints: constraints,
      child: Material(
        type: MaterialType.transparency,
        child: ConstrainedBox(
          key: const ValueKey('compact-picker'),
          constraints: constraints,
          child: builder(context),
        ),
      ),
    );
  }
}

/// Title row shared by compact picker dialogs and bottom sheets.
class PickerTitle extends StatelessWidget {
  const PickerTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 44, 10),
      child: Text(
        text,
        style: theme.textTheme.titleMedium?.copyWith(
          color: VintageColors.of(context).inkPrimary,
        ),
      ),
    );
  }
}

/// Soft divider used between compact picker rows.
class PickerDivider extends StatelessWidget {
  const PickerDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      thickness: 1,
      indent: 20,
      endIndent: 20,
      color: VintageColors.of(context).borderHairline,
    );
  }
}
