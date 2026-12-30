import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart' show Value;
import 'package:vintage_journal/core/db/app_database.dart';
import 'package:vintage_journal/core/db/database_providers.dart';
import 'package:vintage_journal/core/theme/layout_tokens.dart';
import 'package:vintage_journal/core/theme/vintage_colors.dart';
import 'package:vintage_journal/features/templates/presentation/template_preview.dart';

/// `+ New template` builder: name, description and a Quill body.
Future<bool> showTemplateBuilder(BuildContext context) async {
  final created = await Navigator.of(context).push<bool>(
    MaterialPageRoute(builder: (context) => const TemplateBuilderScreen()),
  );
  return created ?? false;
}

class TemplateBuilderScreen extends ConsumerStatefulWidget {
  const TemplateBuilderScreen({super.key});

  @override
  ConsumerState<TemplateBuilderScreen> createState() => _TemplateBuilderState();
}

class _TemplateBuilderState extends ConsumerState<TemplateBuilderScreen> {
  final _name = TextEditingController();
  final _description = TextEditingController();
  final _quill = QuillController.basic();
  final _focusNode = FocusNode();
  final _scroll = ScrollController();

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _quill.dispose();
    _focusNode.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    if (name.isEmpty) return;
    final repo = await ref.read(templateRepositoryProvider.future);
    await repo.insert(
      TemplatesCompanion.insert(
        name: name,
        description: Value(_description.text.trim()),
        contentDeltaJson: Value(encodeTemplateDelta(_quill)),
        isBuiltIn: const Value(false),
      ),
    );
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final colors = VintageColors.of(context);
    return Scaffold(
      key: const ValueKey('template-builder'),
      backgroundColor: colors.bgCanvas,
      appBar: AppBar(
        title: const Text('New template'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(false),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(
              children: [
                TextField(
                  key: const ValueKey('template-name'),
                  controller: _name,
                  decoration: const InputDecoration(labelText: 'Template name'),
                ),
                TextField(
                  key: const ValueKey('template-description'),
                  controller: _description,
                  decoration: const InputDecoration(labelText: 'Description (optional)'),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.bgSurface,
                      borderRadius: BorderRadius.circular(VintageRadii.card),
                      border: Border.all(color: colors.borderHairline),
                    ),
                    child: QuillEditor.basic(
                      focusNode: _focusNode,
                      scrollController: _scroll,
                      configurations: QuillEditorConfigurations(
                        controller: _quill,
                        placeholder: 'Write the template…',
                        padding: const EdgeInsets.all(16),
                        autoFocus: false,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  key: const ValueKey('template-save'),
                  onPressed: _save,
                  child: const Text('Save template'),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
