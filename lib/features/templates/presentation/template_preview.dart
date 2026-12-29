import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:vintage_journal/core/theme/vintage_colors.dart';

/// Plain-text preview of a template Delta (templates have no embeds).
String deltaPreviewText(String? deltaJson, {int maxLines = 12}) {
  if (deltaJson == null) return '';
  try {
    final decoded = jsonDecode(deltaJson);
    final ops = decoded is Map ? decoded['ops'] : decoded;
    if (ops is! List) return '';
    final text = ops.map((o) => (o as Map)['insert']).whereType<String>().join();
    final lines = text.split('\n').where((l) => l.trim().isNotEmpty);
    return lines.take(maxLines).join('\n');
  } on FormatException {
    return '';
  }
}

/// `ⓘ` preview: shows the template as it will land in the editor.
Future<void> showTemplatePreview(
  BuildContext context, {
  required String name,
  required String description,
  required String? deltaJson,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: VintageColors.of(context).bgSurface,
    builder: (context) => SafeArea(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 480),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: Theme.of(context).textTheme.titleLarge),
              if (description.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    description,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: VintageColors.of(context).inkSecondary,
                    ),
                  ),
                ),
              const SizedBox(height: 12),
              Flexible(
                child: SingleChildScrollView(
                  child: Text(
                    deltaPreviewText(deltaJson),
                    key: const ValueKey('template-preview-body'),
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.6),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Placeholder body for the custom template builder.
List<Map<String, dynamic>> emptyTemplateDelta() => [
  {'insert': '\n'},
];

/// Serialises a Quill document for `templates.content_delta_json`.
String encodeTemplateDelta(QuillController controller) =>
    jsonEncode(controller.document.toDelta().toJson());
