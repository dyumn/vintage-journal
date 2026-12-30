import 'package:drift/drift.dart' show Value;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vintage_journal/core/db/app_database.dart' show EntryMediaCompanion;
import 'package:vintage_journal/core/media/media_gate.dart';
import 'package:vintage_journal/core/storage/media_storage.dart';
import 'package:vintage_journal/core/storage/storage_providers.dart';
import 'package:vintage_journal/features/editor/application/quill_text.dart';
import 'package:vintage_journal/features/editor/presentation/widgets/audio_sheet.dart';
import 'package:vintage_journal/features/editor/presentation/widgets/media_widgets.dart';

/// One attachment held by the editor draft before Save turns it into an
/// `entry_media` row.
class MediaDraft {
  const MediaDraft({
    required this.type,
    required this.localPath,
    this.thumbPath,
    this.exifTakenAt,
  });

  /// `photo` | `video` | `audio` (matches `entry_media.type`).
  final String type;
  final String localPath;
  final String? thumbPath;
  final DateTime? exifTakenAt;

  /// Without `entryId`: the save service fills it in once the entry exists.
  EntryMediaCompanion toCompanion() => EntryMediaCompanion(
    type: Value(type),
    localPath: Value(localPath),
    thumbPath: Value(thumbPath),
    exifTakenAt: Value(exifTakenAt),
  );
}

String _newId() => DateTime.now().microsecondsSinceEpoch.toString();

const String _webMediaNotice =
    'Photo, video, and audio attachments save locally on Windows & Android.';

void _showWebMediaNotice(BuildContext context) {
  ScaffoldMessenger.maybeOf(context)?.showSnackBar(
    const SnackBar(content: Text(_webMediaNotice)),
  );
}

/// Media tool: picker → copy into `MediaStorage` → EXIF Date Recognition
/// prompt. Returns null when nothing was picked.
Future<MediaPickResult?> pickMedia(WidgetRef ref, BuildContext context, {required DateTime entryDate}) async {
  if (kIsWeb) {
    _showWebMediaNotice(context);
    return null;
  }
  final choice = await showMediaSheet(context);
  if (choice == null || !context.mounted) return null;
  final gate = ref.read(mediaGateProvider);
  final picked = switch (choice) {
    MediaChoice.photo => await gate.pickPhoto(),
    MediaChoice.video || MediaChoice.gallery => await gate.pickVideo(),
  };
  if (picked == null || !context.mounted) return null;

  final storage = await ref.read(mediaStorageProvider.future);
  final stored = await gate.store(storage: storage, picked: picked, id: _newId());
  final takenAt = picked.kind == MediaKind.photos ? await gate.readTakenAt(picked.path) : null;
  if (!context.mounted) return null;

  var date = entryDate;
  if (takenAt != null && !isSameDay(takenAt, date)) {
    final use = await showExifDatePrompt(context, takenAt);
    if (use) date = takenAt;
  }
  if (!context.mounted) return null;
  return MediaPickResult(
    draft: MediaDraft(
      type: picked.kind == MediaKind.video ? 'video' : 'photo',
      localPath: stored.localPath,
      thumbPath: stored.thumbPath,
      exifTakenAt: takenAt,
    ),
    date: date,
  );
}

class MediaPickResult {
  const MediaPickResult({required this.draft, required this.date});

  final MediaDraft draft;

  /// Entry date after the EXIF prompt (unchanged unless the user accepted).
  final DateTime date;
}

/// Audio tool: recorder + playback sheet, stored under `media/audio`.
Future<MediaDraft?> recordAudio(WidgetRef ref, BuildContext context) async {
  if (kIsWeb) {
    _showWebMediaNotice(context);
    return null;
  }
  final storage = await ref.read(mediaStorageProvider.future);
  if (!context.mounted) return null;
  final path = await showAudioSheet(
    context,
    outputPath: storage.filePath(MediaKind.audio, _newId(), 'm4a'),
  );
  if (path == null) return null;
  return MediaDraft(type: 'audio', localPath: path);
}
