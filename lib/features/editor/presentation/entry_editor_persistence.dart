part of 'entry_editor_screen.dart';

/// Live word count, save state, debounced silent autosave and explicit save.
mixin _EditorPersistence on ConsumerState<EntryEditorScreen> {
  TextEditingController get _title;
  QuillController get _quill;
  DateTime get _date;
  int? get _moodId;
  String? get _weather;
  int? get _notebookId;
  String? get _location;
  String get _paper;
  Set<int> get _tagIds;
  List<MediaDraft> get _media;
  Entry? get _existing;
  int get _existingMediaCount;
  set _existingMediaCount(int value);
  bool get _loading;
  Future<void>? get _loadFuture;

  static const _autosaveDelay = Duration(seconds: 2);

  EditorSaveStatus _saveStatus = EditorSaveStatus.draft;
  int _wordCount = 0;
  bool _busy = false;
  Timer? _autosaveTimer;

  int _computeWordCount() {
    final body = deltaToPlain(_quill.document.toDelta().toJson());
    final text = '${_title.text} $body'.trim();
    if (text.isEmpty) return 0;
    return text.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;
  }

  void _onContentChanged() {
    if (_loading) return;
    final words = _computeWordCount();
    final editing = widget.args.isEditing && _existing != null;
    if (words != _wordCount ||
        (editing && _saveStatus != EditorSaveStatus.draft)) {
      if (!mounted) return;
      setState(() {
        _wordCount = words;
        if (editing) _saveStatus = EditorSaveStatus.draft;
      });
    }
    if (editing) _scheduleAutosave();
  }

  void _scheduleAutosave() {
    _autosaveTimer?.cancel();
    _autosaveTimer = Timer(_autosaveDelay, _autosave);
  }

  void _cancelAutosave() {
    _autosaveTimer?.cancel();
    _autosaveTimer = null;
  }

  Future<void> _autosave() async {
    _autosaveTimer = null;
    if (!mounted || _busy || !widget.args.isEditing || _existing == null) {
      return;
    }
    if (_saveStatus != EditorSaveStatus.draft) return;
    setState(() => _saveStatus = EditorSaveStatus.saving);
    final ok = await _persist();
    if (!mounted) return;
    setState(
      () => _saveStatus = ok
          ? EditorSaveStatus.saved
          : EditorSaveStatus.draft,
    );
  }

  EntryDraft _buildDraft() {
    return EntryDraft(
      date: _date,
      title: _title.text,
      deltaJson: _quill.document.toDelta().toJson(),
      moodId: _moodId,
      weatherCode: _weather,
      notebookId: _notebookId,
      locationText: _location,
      paperTheme: _paper,
      tagIds: _tagIds,
      // Only attachments added in this session are inserted; rows loaded
      // from the entry already exist.
      media: [
        for (final m in _media.skip(_existingMediaCount)) m.toCompanion(),
      ],
    );
  }

  Future<bool> _persist() async {
    try {
      final service = await ref.read(entrySaveServiceProvider.future);
      if (!mounted) return false;
      await service.save(existing: _existing, draft: _buildDraft());
      _existingMediaCount = _media.length;
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> _save() async {
    _cancelAutosave();
    if (_busy) return;
    if (widget.args.isEditing && _existing == null) {
      await (_loadFuture ?? Future<void>.value());
    }
    if (!mounted) return;
    final delta = _quill.document.toDelta().toJson();
    final title = _title.text;
    if (title.trim().isEmpty &&
        deltaToPlain(delta).trim().isEmpty &&
        _media.isEmpty) {
      Navigator.of(context).maybePop();
      return;
    }
    setState(() => _busy = true);
    final ok = await _persist();
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).maybePop();
    } else {
      setState(() {
        _busy = false;
        _saveStatus = EditorSaveStatus.draft;
      });
    }
  }
}
