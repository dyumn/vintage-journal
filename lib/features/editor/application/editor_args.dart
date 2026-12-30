/// Pre-filled content handed to the editor by a Template or an Inspiration
/// bundle. Exactly one of [deltaJson] / [prompts] is normally set.
class EditorPrefill {
  const EditorPrefill({
    this.title,
    this.deltaJson,
    this.prompts = const [],
    this.sourceLabel,
  });

  final String? title;

  /// Quill Delta as the JSON list stored in `body_delta_json`.
  final List<dynamic>? deltaJson;

  /// Reflection prompts, inserted one per line.
  final List<String> prompts;

  /// Shown as a caption ("From: 3-2-1 Journal") until the body is edited.
  final String? sourceLabel;

  bool get isEmpty =>
      (title ?? '').isEmpty && (deltaJson?.isEmpty ?? true) && prompts.isEmpty;
}

/// Route arguments for [EntryEditorScreen].
class EditorArgs {
  const EditorArgs({this.entryId, this.date, this.prefill, this.moodId});

  /// Existing entry to edit; null creates a new one.
  final int? entryId;

  /// Day a new entry is for; null for today.
  final DateTime? date;

  /// Mood chosen before opening the editor (e.g. desktop mood pills).
  final int? moodId;

  final EditorPrefill? prefill;

  static const EditorArgs today = EditorArgs();

  bool get isEditing => entryId != null;
}
