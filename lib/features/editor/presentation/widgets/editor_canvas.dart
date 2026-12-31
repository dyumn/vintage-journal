import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:vintage_journal/core/storage/media_storage.dart';
import 'package:vintage_journal/core/theme/layout_tokens.dart';
import 'package:vintage_journal/core/theme/vintage_colors.dart';
import 'package:vintage_journal/features/editor/application/editor_media_actions.dart';
import 'package:vintage_journal/features/editor/domain/editor_options.dart';
import 'package:vintage_journal/features/editor/presentation/widgets/editor_date_header.dart';
import 'package:vintage_journal/features/editor/presentation/widgets/media_widgets.dart';
import 'package:vintage_journal/features/editor/presentation/widgets/metadata_strip.dart';
import 'package:vintage_journal/features/editor/presentation/widgets/mood_picker.dart';

/// The paper: date & mood header, metadata strip, optional title, rich text
/// body and attached media. Centered in a ≤ 720 px reading column.
class EditorCanvas extends StatelessWidget {
  const EditorCanvas({
    super.key,
    required this.date,
    required this.moods,
    required this.moodId,
    required this.onSelectMood,
    required this.onPickDate,
    required this.weatherCode,
    required this.tagNames,
    required this.notebookName,
    required this.location,
    required this.onWeather,
    required this.onTags,
    required this.onNotebook,
    required this.onLocation,
    required this.titleController,
    required this.quill,
    required this.focusNode,
    required this.scrollController,
    required this.paperKey,
    required this.media,
    required this.onRemoveMedia,
  });

  final DateTime date;
  final List<MoodRow> moods;
  final int? moodId;
  final ValueChanged<int?> onSelectMood;
  final VoidCallback onPickDate;
  final String? weatherCode;
  final List<String> tagNames;
  final String? notebookName;
  final String? location;
  final VoidCallback onWeather;
  final VoidCallback onTags;
  final VoidCallback onNotebook;
  final VoidCallback onLocation;
  final TextEditingController titleController;
  final QuillController quill;
  final FocusNode focusNode;
  final ScrollController scrollController;
  final String paperKey;
  final List<MediaDraft> media;
  final ValueChanged<int> onRemoveMedia;

  static const double _gutter = 28;

  @override
  Widget build(BuildContext context) {
    final colors = VintageColors.of(context);
    final theme = Theme.of(context);
    final paper = PaperTint.byKey(paperKey).paperColor(
      colors.bgSurface,
      brightness: theme.brightness,
    );
    final desktop =
        MediaQuery.sizeOf(context).width >= AppBreakpoint.expandedMin;
    MoodRow? selectedMood;
    for (final mood in moods) {
      if (mood.id == moodId) {
        selectedMood = mood;
        break;
      }
    }
    return ColoredBox(
      key: const ValueKey('editor-paper'),
      color: paper,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(_gutter, 12, _gutter, 0),
            child: EditorDateHeader(
              date: date,
              onPickDate: onPickDate,
              compactWeekday: desktop,
              trailing: desktop
                  ? MoodTriggerPill(
                      mood: selectedMood,
                      onTap: () async {
                        final picked = await showMoodPicker(
                          context,
                          moods: moods,
                          selectedId: moodId,
                        );
                        if (picked != null) onSelectMood(picked.moodId);
                      },
                    )
                  : null,
            ),
          ),
          if (!desktop)
            Padding(
              padding: const EdgeInsets.fromLTRB(_gutter, 10, _gutter, 0),
              child: SizedBox(
                height: 84,
                child: MoodSelector(
                  moods: moods,
                  selectedId: moodId,
                  onSelect: onSelectMood,
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(_gutter, 12, _gutter, 0),
            child: MetadataStrip(
              weatherCode: weatherCode,
              tagNames: tagNames,
              notebookName: notebookName,
              location: location,
              onWeather: onWeather,
              onTags: onTags,
              onNotebook: onNotebook,
              onLocation: onLocation,
            ),
          ),
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: ReadingWidth.max),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(_gutter, 12, _gutter, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextField(
                        key: const ValueKey('editor-title'),
                        controller: titleController,
                        textCapitalization: TextCapitalization.sentences,
                        style: theme.textTheme.headlineSmall?.copyWith(color: colors.inkPrimary),
                        decoration: const InputDecoration(
                          hintText: 'Title',
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                      Expanded(
                        child: KeyedSubtree(
                          key: const ValueKey('entry-editor-quill'),
                          child: QuillEditor.basic(
                            focusNode: focusNode,
                            scrollController: scrollController,
                            configurations: QuillEditorConfigurations(
                              controller: quill,
                              placeholder: 'Start writing…',
                              padding: EdgeInsets.zero,
                              autoFocus: false,
                              minHeight: 120,
                            ),
                          ),
                        ),
                      ),
                      if (media.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        _mediaRow(),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _mediaRow() {
    final kinds = [for (final m in media) _kindOf(m.type)];
    return SizedBox(
      height: 72,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: media.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, i) => MediaThumb(
          key: ValueKey('media-thumb-$i'),
          kind: kinds[i],
          path: media[i].localPath,
          thumbPath: media[i].thumbPath,
          onRemove: () => onRemoveMedia(i),
        ),
      ),
    );
  }
}

// Imported here to keep the media row next to the canvas.
MediaKind _kindOf(String type) => switch (type) {
  'audio' => MediaKind.audio,
  'video' => MediaKind.video,
  _ => MediaKind.photos,
};
