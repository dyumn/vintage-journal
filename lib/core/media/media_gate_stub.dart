import 'package:vintage_journal/core/media/media_gate.dart';
import 'package:vintage_journal/core/storage/media_storage.dart';

/// Web build: no picker, microphone or EXIF. Every call reports "nothing
/// picked" so the editor stays usable without media.
MediaGate createPlatformMediaGate() => _StubMediaGate();
VoiceRecorder createPlatformVoiceRecorder() => _StubRecorder();
AudioPlayback createPlatformAudioPlayback() => _StubPlayback();

class _StubMediaGate implements MediaGate {
  @override
  Future<PickedMedia?> pickPhoto() async => null;

  @override
  Future<PickedMedia?> pickVideo() async => null;

  @override
  Future<DateTime?> readTakenAt(String imagePath) async => null;

  @override
  Future<StoredMedia> store({
    required MediaStorage storage,
    required PickedMedia picked,
    required String id,
  }) async => StoredMedia(localPath: picked.path);
}

class _StubRecorder implements VoiceRecorder {
  @override
  Future<void> start(String outputPath) async {}

  @override
  Future<String?> stop() async => null;

  @override
  void dispose() {}
}

class _StubPlayback implements AudioPlayback {
  @override
  Future<void> play(String path) async {}

  @override
  Future<void> stop() async {}

  @override
  void dispose() {}
}
