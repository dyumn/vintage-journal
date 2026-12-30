import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vintage_journal/core/db/app_database.dart';
import 'package:vintage_journal/core/db/database_providers.dart';
import 'package:vintage_journal/core/theme/vintage_colors.dart';
import 'package:vintage_journal/features/editor/application/editor_args.dart';
import 'package:vintage_journal/features/editor/application/editor_media_actions.dart';
import 'package:vintage_journal/features/editor/application/editor_metadata_actions.dart';
import 'package:vintage_journal/features/editor/application/entry_save_service.dart';
import 'package:vintage_journal/features/editor/application/quill_text.dart';
import 'package:vintage_journal/features/editor/domain/editor_options.dart';
import 'package:vintage_journal/features/editor/presentation/widgets/editor_canvas.dart';
import 'package:vintage_journal/features/editor/presentation/widgets/editor_date_header.dart';
import 'package:vintage_journal/features/editor/presentation/widgets/editor_folio.dart';
import 'package:vintage_journal/features/editor/presentation/widgets/editor_top_bar.dart';
import 'package:vintage_journal/features/editor/presentation/widgets/editor_toolbar.dart';
import 'package:vintage_journal/features/editor/presentation/widgets/toolbar_sheets.dart';
import 'package:vintage_journal/features/timeline/presentation/widgets/date_labels.dart';

/// Rich entry editor (plan §3.2-3). New entry, edit existing
/// ([EditorArgs.entryId]) or pre-filled from a Template / Inspiration bundle.
class EntryEditorScreen extends ConsumerStatefulWidget {
  const EntryEditorScreen({super.key, this.args = EditorArgs.today});

  final EditorArgs args;

  @override
  ConsumerState<EntryEditorScreen> createState() => _EntryEditorScreenState();
}

class _EntryEditorScreenState extends ConsumerState<EntryEditorScreen> {
  final _focusNode = FocusNode();
  final _scrollController = ScrollController();
  late final QuillController _quill;
  late final TextEditingController _title;

  Entry? _existing;
  late DateTime _date;
  int? _moodId;
  String? _weather;
  int? _notebookId;
  String? _location;
  String _paper = PaperTint.all.first.key;
  Set<int> _tagIds = {};
  Map<int, String> _tagNames = {};
  String? _notebookName;
  List<MediaDraft> _media = [];

  /// Length of [_media] after loading an existing entry.
  int _existingMediaCount = 0;
  bool _busy = false;
  Future<void>? _loadFuture;

  @override
  void initState() {
    super.initState();
    final prefill = widget.args.prefill;
    // Document.fromJson rejects an empty Delta, so a blank editor starts
    // with Quill's minimal trailing newline.
    var initialDelta = prefill?.deltaJson ?? linesToDelta(prefill?.prompts ?? const []);
    if (initialDelta.isEmpty) initialDelta = [const {'insert': '\n'}];
    _quill = QuillController(
      document: Document.fromJson(initialDelta),
      selection: const TextSelection.collapsed(offset: 0),
    );
    _title = TextEditingController(text: prefill?.title ?? '');
    _date = widget.args.date ?? DateTime.now();
    if (widget.args.isEditing) _loadFuture = _loadExisting();
  }

  Future<void> _loadExisting() async {
    final entries = await ref.read(entryRepositoryProvider.future);
    final entry = await entries.getById(widget.args.entryId!);
    if (entry == null || !mounted) return;
    final tags = await entries.getTags(entry.id);
    final media = await entries.getMedia(entry.id);
    if (!mounted) return;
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
          MediaDraft(type: m.type, localPath: m.localPath, thumbPath: m.thumbPath, exifTakenAt: m.exifTakenAt),
      ];
      _existingMediaCount = _media.length;
      // ignore: experimental_member_use
      _quill.setContents(
        Document.fromJson(decodeDelta(entry.bodyDeltaJson)).toDelta(),
        changeSource: ChangeSource.remote,
      );
    });
    if (_notebookId != null) {
      final notebooks = await ref.read(notebookRepositoryProvider.future);
      final name = (await notebooks.getById(_notebookId!))?.name;
      if (mounted && name != null) setState(() => _notebookName = name);
    }
  }

  @override
  void dispose() {
    _quill.dispose();
    _focusNode.dispose();
    _scrollController.dispose();
    _title.dispose();
    super.dispose();
  }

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
              busy: _busy,
              moodLabel: _moodId == null ? null : 'Mood',
              notebookLabel: _notebookName,
            ),
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 780),
                  child: EditorFolio(
                    child: Consumer(
                    builder: (context, ref, _) => ref.watch(moodRepositoryProvider).when(
                      data: (repo) => StreamBuilder<List<Mood>>(
                        stream: repo.watchAll(),
                        builder: (context, snap) => EditorCanvas(
                          date: _date,
                          moods: [
                            for (final m in snap.data ?? const <Mood>[])
                              MoodRow(id: m.id, label: m.label, colorHex: m.colorHex),
                          ],
                          moodId: _moodId,
                          onSelectMood: (id) => setState(() => _moodId = id),
                          onPickDate: _pickDate,
                          weatherCode: _weather,
                          tagNames: [for (final id in _tagIds) ?_tagNames[id]],
                          notebookName: _notebookName,
                          location: _location,
                          onWeather: _pickWeather,
                          onTags: _pickTags,
                          onNotebook: _pickNotebook,
                          onLocation: _pickLocation,
                          titleController: _title,
                          quill: _quill,
                          focusNode: _focusNode,
                          scrollController: _scrollController,
                          paperKey: _paper,
                          media: _media,
                          onRemoveMedia: (i) => setState(() => _media.removeAt(i)),
                        ),
                      ),
                      loading: () => const Center(child: CircularProgressIndicator()),
                      error: (_, _) => const Center(child: Text('Could not open the journal.')),
                    ),
                  ),
                  ),
                ),
              ),
            ),
            EditorToolbar(onTool: _onTool),
          ],
        ),
      ),
    );
  }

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

  Future<void> _save() async {
    if (_busy) return;
    if (widget.args.isEditing && _existing == null) {
      await (_loadFuture ?? Future<void>.value());
    }
    if (!mounted) return;
    final delta = _quill.document.toDelta().toJson();
    final title = _title.text;
    if (title.trim().isEmpty && deltaToPlain(delta).trim().isEmpty && _media.isEmpty) {
      Navigator.of(context).maybePop();
      return;
    }
    setState(() => _busy = true);
    final service = await ref.read(entrySaveServiceProvider.future);
    final id = await service.save(
      existing: _existing,
      draft: EntryDraft(
        date: _date,
        title: title,
        deltaJson: delta,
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
      ),
    );
    debugPrint('saved entry #$id');
    if (mounted) Navigator.of(context).maybePop();
  }
}
