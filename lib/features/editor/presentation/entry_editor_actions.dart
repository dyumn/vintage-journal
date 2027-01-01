part of 'entry_editor_screen.dart';

/// Date, metadata, media and formatting-tool actions for the editor.
mixin _EditorActions on ConsumerState<EntryEditorScreen> {
  QuillController get _quill;
  FocusNode get _focusNode;
  DateTime get _date;
  set _date(DateTime value);
  String? get _weather;
  set _weather(String? value);
  int? get _notebookId;
  set _notebookId(int? value);
  set _notebookName(String? value);
  String? get _location;
  set _location(String? value);
  Set<int> get _tagIds;
  set _tagIds(Set<int> value);
  set _tagNames(Map<int, String> value);
  String get _paper;
  set _paper(String value);
  List<MediaDraft> get _media;

  Future<void> _pickDate() async {
    final picked = await pickEntryDate(context, _date);
    if (picked != null && mounted) setState(() => _date = picked);
  }

  Future<void> _pickWeather() async {
    final code = await pickWeatherCode(context, _weather);
    if (code != null && mounted) setState(() => _weather = code);
  }

  Future<void> _pickTags() async {
    final result = await pickTags(ref, context, _tagIds);
    if (result != null && mounted) {
      setState(() {
        _tagIds = result.ids;
        _tagNames = result.names;
      });
    }
  }

  Future<void> _pickNotebook() async {
    final result = await pickNotebook(ref, context, _notebookId);
    if (result == null || !mounted) return;
    setState(() {
      _notebookId = result.notebook?.id;
      _notebookName = result.notebook?.name;
    });
  }

  Future<void> _pickLocation() async {
    final text = await pickLocation(context, _location);
    if (mounted) setState(() => _location = text);
  }

  Future<void> _onTool(EditorTool tool) async {
    switch (tool) {
      case EditorTool.textStyle:
        await showTextStyleSheet(context, _quill);
      case EditorTool.paper:
        final tint = await showPaperSheet(context, _paper);
        if (tint != null && mounted) setState(() => _paper = tint.key);
      case EditorTool.lists:
        await showListsSheet(context, _quill);
      case EditorTool.media:
        final result = await pickMedia(ref, context, entryDate: _date);
        if (result != null && mounted) {
          setState(() {
            _media.add(result.draft);
            _date = result.date;
          });
        }
      case EditorTool.audio:
        final draft = await recordAudio(ref, context);
        if (draft != null && mounted) setState(() => _media.add(draft));
      case EditorTool.timestamp:
        _focusNode.requestFocus();
        insertTimestamp(_quill, timestampLine(DateTime.now()));
      case EditorTool.align:
        await showAlignSheet(context, _quill);
    }
  }
}
