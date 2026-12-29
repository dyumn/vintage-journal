import 'package:flutter/material.dart';
import 'package:vintage_journal/core/db/app_database.dart';
import 'package:vintage_journal/core/theme/vintage_colors.dart';
import 'package:vintage_journal/features/editor/domain/editor_options.dart';

/// Bottom sheets for the metadata strip: Weather, Notebook, Location.

Future<Weather?> showWeatherSheet(BuildContext context, String? selected) async {
  return _sheet<Weather>(
    context,
    title: 'Weather',
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final w in Weather.all)
          ListTile(
            key: ValueKey('weather-${w.code}'),
            leading: Icon(w.icon),
            title: Text(w.label),
            trailing: w.code == selected ? const Icon(Icons.check) : null,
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
          ListTile(
            key: ValueKey('notebook-${n.id}'),
            leading: const Icon(Icons.menu_book_outlined),
            title: Text(n.name),
            trailing: n.id == selectedId ? const Icon(Icons.check) : null,
            onTap: () => Navigator.pop(context, n),
          ),
        ListTile(
          key: const ValueKey('notebook-none'),
          leading: const Icon(Icons.clear),
          title: const Text('No notebook'),
          onTap: () => Navigator.pop(context),
        ),
      ],
    ),
  );
}

/// Text dialog for the free-form location field. Returns null when cleared.
Future<String?> showLocationDialog(BuildContext context, String? current) async {
  final result = await showDialog<String>(
    context: context,
    builder: (_) => _LocationDialog(current: current),
  );
  final trimmed = result?.trim();
  return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
}

class _LocationDialog extends StatefulWidget {
  const _LocationDialog({required this.current});

  final String? current;

  @override
  State<_LocationDialog> createState() => _LocationDialogState();
}

class _LocationDialogState extends State<_LocationDialog> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.current ?? '');

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add location'),
      content: TextField(
        key: const ValueKey('location-input'),
        controller: _controller,
        autofocus: true,
        decoration: const InputDecoration(hintText: 'City, place…'),
        onSubmitted: (value) => Navigator.pop(context, value),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _controller.text),
          child: const Text('Done'),
        ),
      ],
    );
  }
}

Future<T?> _sheet<T>(BuildContext context, {required String title, required Widget child}) {
  final colors = VintageColors.of(context);
  return showModalBottomSheet<T>(
    context: context,
    backgroundColor: colors.bgSurface,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Text(title, style: Theme.of(context).textTheme.titleMedium),
          ),
          Flexible(child: SingleChildScrollView(child: child)),
        ],
      ),
    ),
  );
}
