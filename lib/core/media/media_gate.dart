import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vintage_journal/core/storage/media_storage.dart';

import 'media_gate_io.dart' if (dart.library.html) 'media_gate_stub.dart';

/// A file the user just picked, before it is copied into [MediaStorage].
class PickedMedia {
  const PickedMedia({required this.kind, required this.path, this.takenAt});

  final MediaKind kind;

  /// Temporary source path (or, on web, a blob/asset path).
  final String path;

  /// EXIF `DateTimeOriginal`, when the file carries one.
  final DateTime? takenAt;
}

/// A file after it has been copied into `<app_data>/media`.
class StoredMedia {
  const StoredMedia({required this.localPath, this.thumbPath});

  final String localPath;
  final String? thumbPath;
}

/// Photo / video picking, EXIF reading and import. Everything that touches a
/// platform channel lives behind this interface so widget tests run on the
/// desktop VM with a fake.
abstract class MediaGate {
  Future<PickedMedia?> pickPhoto();

  Future<PickedMedia?> pickVideo();

  /// Reads the EXIF capture date of an image, null when absent/unreadable.
  Future<DateTime?> readTakenAt(String imagePath);

  /// Copies [picked] into [storage]; [id] names the stored file.
  Future<StoredMedia> store({
    required MediaStorage storage,
    required PickedMedia picked,
    required String id,
  });
}

/// Microphone recorder; writes to the path given to [start].
abstract class VoiceRecorder {
  Future<void> start(String outputPath);

  /// Ends recording and returns the finished file path.
  Future<String?> stop();

  void dispose();
}

/// Playback of a recorded clip.
abstract class AudioPlayback {
  Future<void> play(String path);

  Future<void> stop();

  void dispose();
}

MediaGate createMediaGate() => createPlatformMediaGate();
VoiceRecorder createVoiceRecorder() => createPlatformVoiceRecorder();
AudioPlayback createAudioPlayback() => createPlatformAudioPlayback();

/// Overridable in tests (`mediaGateProvider.overrideWithValue(fake)`).
final mediaGateProvider = Provider<MediaGate>((ref) => createMediaGate());

final voiceRecorderProvider = Provider<VoiceRecorder>(
  (ref) => createVoiceRecorder(),
);

final audioPlaybackProvider = Provider<AudioPlayback>(
  (ref) => createPlatformAudioPlayback(),
);
