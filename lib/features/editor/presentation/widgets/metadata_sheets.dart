import 'package:flutter/material.dart';
import 'package:vintage_journal/core/db/app_database.dart';
import 'package:vintage_journal/core/theme/vintage_colors.dart';
import 'package:vintage_journal/features/editor/domain/editor_options.dart';
import 'package:vintage_journal/features/editor/presentation/widgets/picker_layout.dart';

/// Weather, Notebook and Location pickers for the metadata strip.

Future<Weather?> showWeatherSheet(BuildContext context, String? selected) {
  return _sheet<Weather>(
    context,
    title: 'Weather',
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final w in Weather.all)
          _PickerTile(
            key: ValueKey('weather-${w.code}'),
            icon: w.icon,
            label: w.label,
            selected: w.code == selected,
            onTap: () => Navigator.pop(context, w),
          ),
      ],
    ),
  );
}

Future<Notebook?> showNotebookSheet(
  BuildContext context, {
  required List<Notebook> notebooks,
  required int? selectedId,
}) async {
  return _sheet<Notebook>(
    context,
    title: 'Notebook',
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final n in notebooks)
          _PickerTile(
            key: ValueKey('notebook-${n.id}'),
            icon: Icons.menu_book_outlined,
            label: n.name,
            selected: n.id == selectedId,
            onTap: () => Navigator.pop(context, n),
          ),
        _PickerTile(
          key: const ValueKey('notebook-none'),
          icon: Icons.clear,
          label: 'No notebook',
          onTap: () => Navigator.pop(context),
        ),
      ],
    ),
  );
}

/// Text dialog for the free-form location field. Returns null when cleared.
Future<String?> showLocationDialog(BuildContext context, String? current) async {
  final result = await showCompactPicker<String>(
    context,
    builder: (_) => _LocationPicker(current: current),
  );
  final trimmed = result?.trim();
  return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
}

class _LocationPicker extends StatefulWidget {
  const _LocationPicker({required this.current});

  final String? current;

  @override
  State<_LocationPicker> createState() => _LocationPickerState();
}

class _LocationPickerState extends State<_LocationPicker> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.current ?? '');

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = VintageColors.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const PickerTitle('Add location'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: TextField(
              key: const ValueKey('location-input'),
              controller: _controller,
              autofocus: true,
              decoration: const InputDecoration(
                hintText: 'City, place…',
                isDense: true,
              ),
              onSubmitted: (value) => Navigator.pop(context, value),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  key: const ValueKey('location-done'),
                  style: FilledButton.styleFrom(
                    backgroundColor: colors.accentPrimary,
                    foregroundColor: Theme.of(context).colorScheme.onPrimary,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 22,
                      vertical: 10,
                    ),
                    shape: const StadiumBorder(),
                  ),
                  onPressed: () => Navigator.pop(context, _controller.text),
                  child: const Text('Done'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

Future<T?> _sheet<T>(
  BuildContext context, {
  required String title,
  required Widget child,
}) {
  return showCompactPicker<T>(
    context,
    builder: (context) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PickerTitle(title),
        Flexible(child: SingleChildScrollView(child: child)),
        const SizedBox(height: 8),
      ],
    ),
  );
}

class _PickerTile extends StatelessWidget {
  const _PickerTile({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.selected = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final colors = VintageColors.of(context);
    final theme = Theme.of(context);
    return ListTile(
      dense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 2),
      leading: Icon(icon, size: 20, color: colors.inkSecondary),
      title: Text(
        label,
        style: theme.textTheme.bodyMedium?.copyWith(color: colors.inkPrimary),
      ),
      trailing: selected
          ? Icon(Icons.check, size: 18, color: colors.accentPrimary)
          : null,
      onTap: onTap,
    );
  }
}
