import 'package:flutter/material.dart';
import 'package:vintage_journal/core/theme/layout_tokens.dart';
import 'package:vintage_journal/core/theme/vintage_colors.dart';

/// Mobile: bottom sheet. Desktop (`>= 720 px`): compact centered dialog
/// capped at 420 px so pickers never stretch across a wide monitor.
Future<T?> showCompactPicker<T>(
  BuildContext context, {
  required WidgetBuilder builder,
}) {
  final colors = VintageColors.of(context);
  final desktop =
      MediaQuery.sizeOf(context).width >= AppBreakpoint.expandedMin;
  if (desktop) {
    return showDialog<T>(
      context: context,
      builder: (dialogContext) => Dialog(
        backgroundColor: colors.bgSurface,
        insetPadding: const EdgeInsets.all(24),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(VintageRadii.folio),
        ),
        child: ConstrainedBox(
          key: const ValueKey('compact-picker'),
          constraints: const BoxConstraints(
            maxWidth: DesktopPane.pickerMax,
            maxHeight: 560,
          ),
          child: builder(dialogContext),
        ),
      ),
    );
  }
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

/// Title row shared by compact picker dialogs and bottom sheets.
class PickerTitle extends StatelessWidget {
  const PickerTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
      child: Text(text, style: Theme.of(context).textTheme.titleMedium),
    );
  }
}
