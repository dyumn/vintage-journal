import 'package:flutter/material.dart';
import 'package:vintage_journal/core/theme/layout_tokens.dart';
import 'package:vintage_journal/core/storage/media_storage.dart';
import 'package:vintage_journal/features/editor/presentation/widgets/picker_layout.dart';

import 'media_preview_stub.dart' if (dart.library.io) 'media_preview_io.dart';

/// Media tool sheet: photo / video picker + gallery shortcut.
Future<MediaChoice?> showMediaSheet(BuildContext context) {
  return showCompactPicker<MediaChoice>(
    context,
    builder: (context) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const PickerTitle('Add media'),
        for (final (choice, icon, label) in const [
          (MediaChoice.photo, Icons.add_a_photo_outlined, 'Add photo'),
          (MediaChoice.video, Icons.videocam_outlined, 'Add video'),
          (MediaChoice.gallery, Icons.photo_library_outlined, 'Open gallery'),
        ])
          ListTile(
            key: ValueKey('media-${choice.name}'),
            leading: Icon(icon),
            title: Text(label),
            onTap: () => Navigator.pop(context, choice),
          ),
      ],
    ),
  );
}

enum MediaChoice { photo, video, gallery }

/// EXIF Date Recognition prompt: offer to move the entry to the photo's
/// capture date. Returns true to use [takenAt].
Future<bool> showExifDatePrompt(BuildContext context, DateTime takenAt) async {
  final use = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Date recognition'),
      content: Text(
        'This photo was taken on ${takenAt.day}/${takenAt.month}/${takenAt.year}. '
        'Write this entry for that day instead?',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Keep date'),
        ),
        FilledButton(
          key: const ValueKey('exif-use-date'),
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Use photo date'),
        ),
      ],
    ),
  );
  return use ?? false;
}

/// Thumbnail helper: square preview with a remove button for media already
/// attached to the draft (photos via file, audio via icon).
class MediaThumb extends StatelessWidget {
  const MediaThumb({
    super.key,
    required this.kind,
    required this.path,
    required this.thumbPath,
    this.onRemove,
  });

  final MediaKind kind;
  final String path;
  final String? thumbPath;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final isAudio = kind == MediaKind.audio;
    return Stack(
      children: [
        Container(
          width: 64,
          height: 64,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(VintageRadii.card),
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
          ),
          child: isAudio
              ? const Icon(Icons.audiotrack, size: 28)
              : Stack(
                  fit: StackFit.expand,
                  children: [
                    _preview(thumbPath ?? path),
                    if (kind == MediaKind.video)
                      const Center(child: Icon(Icons.play_circle_outline)),
                  ],
                ),
        ),
        if (onRemove != null)
          Positioned(
            top: -4,
            right: -4,
            child: IconButton(
              visualDensity: VisualDensity.compact,
              tooltip: 'Remove',
              iconSize: 18,
              style: IconButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.surface,
              ),
              icon: const Icon(Icons.close),
              onPressed: onRemove,
            ),
          ),
      ],
    );
  }

  Widget _preview(String file) => thumbnailImage(file);
}
