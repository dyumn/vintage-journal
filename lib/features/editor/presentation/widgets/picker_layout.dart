import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:vintage_journal/core/theme/font_preset.dart';
import 'package:vintage_journal/core/theme/layout_tokens.dart';
import 'package:vintage_journal/core/theme/shad_theme.dart';
import 'package:vintage_journal/core/theme/vintage_colors.dart';
import 'package:vintage_journal/core/theme/vintage_glass.dart';
import 'package:vintage_journal/core/theme/vintage_typography.dart';

/// Mobile: bottom sheet. Desktop (`>= 720 px`): compact centered [ShadDialog]
/// capped at 420 px with a hairline border, soft shadow, outside-tap and
/// Escape dismissal.
Future<T?> showCompactPicker<T>(
  BuildContext context, {
  required WidgetBuilder builder,
}) {
  final brightness = Theme.of(context).brightness;
  final desktop = MediaQuery.sizeOf(context).width >= AppBreakpoint.expandedMin;
  if (!desktop) {
    const radius = BorderRadius.vertical(
      top: Radius.circular(VintageRadii.folio),
    );
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Colors.transparent,
      elevation: 0,
      shape: const RoundedRectangleBorder(borderRadius: radius),
      builder: (_) => VintageGlassSurface(
        borderRadius: radius,
        shadows: const [],
        padding: EdgeInsets.zero,
        child: Builder(builder: builder),
      ),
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
      builder: (dialogContext) => _PickerEscapeScope(
        onEscape: () => Navigator.of(dialogContext).maybePop(),
        child: dialog,
      ),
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
      final preset =
          theme.extension<VintageTypography>()?.preset ??
          FontPreset.defaultPreset;
      return _PickerEscapeScope(
        onEscape: () => Navigator.of(dialogContext).maybePop(),
        child: Center(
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
        ),
      );
    },
  );
}

/// Pulls keyboard focus into the picker route and guarantees Escape dismisses
/// it even when the editor behind the dialog holds title focus.
class _PickerEscapeScope extends StatefulWidget {
  const _PickerEscapeScope({required this.onEscape, required this.child});

  final VoidCallback onEscape;
  final Widget child;

  @override
  State<_PickerEscapeScope> createState() => _PickerEscapeScopeState();
}

class _PickerEscapeScopeState extends State<_PickerEscapeScope> {
  final _focusNode = FocusNode(debugLabel: 'compact-picker');

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): widget.onEscape,
      },
      child: Focus(focusNode: _focusNode, child: widget.child),
    );
  }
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
    return _PickerMotion(
      child: ShadDialog(
        radius: BorderRadius.circular(VintageRadii.folio),
        backgroundColor: Colors.transparent,
        border: Border.all(color: colors.borderHairline),
        shadows: vintageSheetShadow(brightness),
        padding: EdgeInsets.zero,
        closeIcon: Icon(Icons.close, size: 18, color: colors.inkSecondary),
        constraints: constraints,
        child: VintageGlassSurface(
          borderRadius: BorderRadius.circular(VintageRadii.folio),
          border: const Border(),
          shadows: const [],
          child: Material(
            type: MaterialType.transparency,
            child: ConstrainedBox(
              key: const ValueKey('compact-picker'),
              constraints: constraints,
              child: builder(context),
            ),
          ),
        ),
      ),
    );
  }
}

/// Date picker wrapped in the same quiet 180ms entrance as compact pickers.
Future<DateTime?> showFramedDatePicker(
  BuildContext context, {
  required DateTime initialDate,
  required DateTime firstDate,
  required DateTime lastDate,
}) {
  final brightness = Theme.of(context).brightness;
  final barrierColor = Colors.black.withValues(
    alpha: brightness == Brightness.dark ? 0.56 : 0.26,
  );
  final barrierLabel = MaterialLocalizations.of(
    context,
  ).modalBarrierDismissLabel;
  return showGeneralDialog<DateTime>(
    context: context,
    barrierDismissible: true,
    barrierColor: barrierColor,
    barrierLabel: barrierLabel,
    transitionDuration: const Duration(milliseconds: 180),
    pageBuilder: (context, animation, secondaryAnimation) {
      var selected = initialDate;
      return Center(
        child: VintageGlassSurface(
          borderRadius: BorderRadius.circular(VintageRadii.folio),
          shadows: vintageSheetShadow(brightness),
          child: Material(
            type: MaterialType.transparency,
            child: StatefulBuilder(
              builder: (context, setState) => Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(width: 326, height: 336, child: CalendarDatePicker(
                    initialDate: initialDate, firstDate: firstDate, lastDate: lastDate,
                    onDateChanged: (d) => setState(() => selected = d),
                  )),
                  Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Cancel'),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.of(context).pop(selected),
                        child: const Text('OK'),
                      ),
                      const SizedBox(width: 12),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      final curved = animation.drive(CurveTween(curve: Curves.easeOutCubic));
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.96, end: 1.0).animate(curved),
          child: AnimatedBuilder(
            animation: curved,
            child: child,
            builder: (context, child) => Transform.translate(
              offset: Offset(0, 6 * (1 - curved.value)),
              child: child,
            ),
          ),
        ),
      );
    },
  );
}

/// 180ms quiet dialog entrance: fade + scale 0.96->1.0 + 6px rise.
class _PickerMotion extends StatelessWidget {
  const _PickerMotion({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      child: child,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, 6 * (1 - t)),
          child: Transform.scale(scale: 0.96 + 0.04 * t, child: child),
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
