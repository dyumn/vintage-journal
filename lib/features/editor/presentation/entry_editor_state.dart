part of 'entry_editor_screen.dart';

class _EntryEditorScreenState extends ConsumerState<EntryEditorScreen>
    with _EditorActions, _EditorPersistence {
  @override
  final _focusNode = FocusNode();
  final _titleFocus = FocusNode();
  final _scrollController = ScrollController();
  @override
  late final QuillController _quill;
  @override
  late final TextEditingController _title;

  @override
  Entry? _existing;
  @override
  late DateTime _date;
  @override
  int? _moodId;
  @override
  String? _weather;
  @override
  int? _notebookId;
  @override
  String? _location;
  @override
  String _paper = PaperTint.all.first.key;
  @override
  Set<int> _tagIds = {};
  @override
  Map<int, String> _tagNames = {};
  @override
  String? _notebookName;
  @override
  List<MediaDraft> _media = [];

  /// Length of [_media] after loading an existing entry.
  @override
  int _existingMediaCount = 0;
  @override
  bool _loading = false;
  bool _zenMode = false;
  @override
  Future<void>? _loadFuture;

  @override
  void initState() {
    super.initState();
    final prefill = widget.args.prefill;
    // Document.fromJson rejects an empty Delta, so a blank editor starts
    // with Quill's minimal trailing newline.
    var initialDelta =
        prefill?.deltaJson ?? linesToDelta(prefill?.prompts ?? const []);
    if (initialDelta.isEmpty) {
      initialDelta = [
        const {'insert': '\n'},
      ];
    }
    _quill = QuillController(
      document: Document.fromJson(initialDelta),
      selection: const TextSelection.collapsed(offset: 0),
    );
    _title = TextEditingController(text: prefill?.title ?? '');
    _date = widget.args.date ?? DateTime.now();
    _quill.addListener(_onContentChanged);
    _title.addListener(_onContentChanged);
    _wordCount = _computeWordCount();
    if (widget.args.isEditing) {
      _loadFuture = _loadExisting();
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (_title.text.trim().isEmpty) {
          _titleFocus.requestFocus();
        } else {
          _focusNode.requestFocus();
        }
      });
    }
  }

  Future<void> _loadExisting() async {
    final entries = await ref.read(entryRepositoryProvider.future);
    final entry = await entries.getById(widget.args.entryId!);
    if (entry == null || !mounted) return;
    final tags = await entries.getTags(entry.id);
    final media = await entries.getMedia(entry.id);
    if (!mounted) return;
    _loading = true;
    try {
      if (_title.text.isEmpty) _title.text = entry.title;
      setState(() {
        _existing = entry;
        _date = entry.entryDate;
        _moodId = entry.moodId;
        _weather = entry.weatherCode;
        _notebookId = entry.notebookId;
        _location = entry.locationText;
        _paper = entry.paperTheme ?? _paper;
        _tagIds = {for (final t in tags) t.id};
        _tagNames = {for (final t in tags) t.id: t.name};
        _media = [
          for (final m in media)
            MediaDraft(
              type: m.type,
              localPath: m.localPath,
              thumbPath: m.thumbPath,
              exifTakenAt: m.exifTakenAt,
            ),
        ];
        _existingMediaCount = _media.length;
        // ignore: experimental_member_use
        _quill.setContents(
          Document.fromJson(decodeDelta(entry.bodyDeltaJson)).toDelta(),
          changeSource: ChangeSource.remote,
        );
        _wordCount = _computeWordCount();
        _saveStatus = EditorSaveStatus.saved;
      });
    } finally {
      _loading = false;
    }
    if (_notebookId != null) {
      final notebooks = await ref.read(notebookRepositoryProvider.future);
      final name = (await notebooks.getById(_notebookId!))?.name;
      if (mounted && name != null) setState(() => _notebookName = name);
    }
  }

  @override
  void dispose() {
    _cancelAutosave();
    _quill.removeListener(_onContentChanged);
    _title.removeListener(_onContentChanged);
    _quill.dispose();
    _focusNode.dispose();
    _titleFocus.dispose();
    _scrollController.dispose();
    _title.dispose();
    super.dispose();
  }

  void _toggleZen() => setState(() => _zenMode = !_zenMode);

  @override
  Widget build(BuildContext context) {
    final colors = VintageColors.of(context);
    final today = DateTime.now();
    final caption = isSameDay(_date, today)
        ? 'For today'
        : 'For ${weekdayShort(_date)} ${_date.day} ${monthShort(_date)} ${_date.year}';
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyS, control: true): _save,
      },
      child: Scaffold(
        key: const ValueKey('entry-editor'),
        backgroundColor: colors.bgCanvas,
        body: Column(
          children: [
            EditorTopBar(
              title: widget.args.isEditing ? 'Edit entry' : 'New entry',
              caption: caption,
              onBack: () => Navigator.of(context).maybePop(),
              onSave: _save,
              onTemplates: () => context.push(AppRoutes.templates),
              busy: _busy,
              notebookLabel: _notebookName,
              zenMode: _zenMode,
              onToggleZen: _toggleZen,
            ),
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 780),
                  child: EditorFolio(
                    child: Consumer(
                      builder: (context, ref, _) =>
                          ref.watch(moodRepositoryProvider).when(
                            data: (repo) => StreamBuilder<List<Mood>>(
                              stream: repo.watchAll(),
                              builder: (context, snap) => EditorCanvas(
                                date: _date,
                                moods: [
                                  for (final m in snap.data ?? const <Mood>[])
                                    MoodRow(
                                      id: m.id,
                                      label: m.label,
                                      colorHex: m.colorHex,
                                    ),
                                ],
                                moodId: _moodId,
                                onSelectMood: (id) =>
                                    setState(() => _moodId = id),
                                onPickDate: _pickDate,
                                weatherCode: _weather,
                                tagNames: [
                                  for (final id in _tagIds) ?_tagNames[id],
                                ],
                                notebookName: _notebookName,
                                location: _location,
                                onWeather: _pickWeather,
                                onTags: _pickTags,
                                onNotebook: _pickNotebook,
                                onLocation: _pickLocation,
                                titleController: _title,
                                titleFocusNode: _titleFocus,
                                quill: _quill,
                                focusNode: _focusNode,
                                scrollController: _scrollController,
                                paperKey: _paper,
                                media: _media,
                                onRemoveMedia: (i) =>
                                    setState(() => _media.removeAt(i)),
                                zenMode: _zenMode,
                                wordCount: _wordCount,
                                saveStatus: _saveStatus,
                              ),
                            ),
                            loading: () =>
                                const Center(child: CircularProgressIndicator()),
                            error: (_, _) =>
                                const Center(child: Text('Could not open the journal.')),
                          ),
                    ),
                  ),
                ),
              ),
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOutCubic,
              alignment: Alignment.bottomCenter,
              child: _zenMode
                  ? const SizedBox(width: double.infinity, height: 0)
                  : AnimatedOpacity(
                      duration: const Duration(milliseconds: 160),
                      opacity: _zenMode ? 0 : 1,
                      child: EditorToolbar(onTool: _onTool),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
