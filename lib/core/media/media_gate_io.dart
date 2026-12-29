import 'dart:io';

import 'package:exif/exif.dart';
import 'package:image_picker/image_picker.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path/path.dart' as p;
import 'package:record/record.dart';
import 'package:vintage_journal/core/media/media_gate.dart';
import 'package:vintage_journal/core/storage/media_storage.dart';

/// Windows / Android implementation: `image_picker`, `exif`, `record` and
/// `just_audio`. Constructed lazily by the providers in `media_gate.dart`;
/// nothing here runs during widget tests, which override the providers.
MediaGate createPlatformMediaGate() => IoMediaGate();
VoiceRecorder createPlatformVoiceRecorder() => IoVoiceRecorder();
AudioPlayback createPlatformAudioPlayback() => IoAudioPlayback();

class IoMediaGate extends MediaGate {
  IoMediaGate([ImagePicker? picker]) : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  @override
  Future<PickedMedia?> pickPhoto() async {
    final file = await _picker.pickImage(source: ImageSource.gallery);
    return file == null
        ? null
        : PickedMedia(kind: MediaKind.photos, path: file.path);
  }

  @override
  Future<PickedMedia?> pickVideo() async {
    final file = await _picker.pickVideo(source: ImageSource.gallery);
    return file == null
        ? null
        : PickedMedia(kind: MediaKind.video, path: file.path);
  }

  @override
  Future<DateTime?> readTakenAt(String imagePath) async {
    try {
      final tags = await readExifFromFile(File(imagePath));
      return parseExifDate(tags['EXIF DateTimeOriginal']?.printable);
    } on Exception {
      return null;
    }
  }

  @override
  Future<StoredMedia> store({
    required MediaStorage storage,
    required PickedMedia picked,
    required String id,
  }) async {
    final ext = p.extension(picked.path).replaceFirst('.', '');
    final safeExt = ext.isEmpty ? 'bin' : ext;
    final target = storage.filePath(picked.kind, id, safeExt);
    await File(picked.path).copy(target);
    // Thumbnail helper: photos also get a preview copy in `thumbs/`.
    String? thumb;
    if (picked.kind == MediaKind.photos) {
      thumb = storage.filePath(MediaKind.thumbs, id, safeExt);
      await File(picked.path).copy(thumb);
    }
    return StoredMedia(localPath: target, thumbPath: thumb ?? target);
  }
}

/// `yyyy:MM:dd HH:mm:ss` (EXIF) -> DateTime, null when unparseable.
DateTime? parseExifDate(String? printable) {
  if (printable == null) return null;
  final m = RegExp(r'^(\d{4}):(\d{2}):(\d{2}) (\d{2}):(\d{2}):(\d{2})').firstMatch(printable.trim());
  if (m == null) return null;
  return DateTime.tryParse('${m[1]}-${m[2]}-${m[3]} ${m[4]}:${m[5]}:${m[6]}');
}

class IoVoiceRecorder implements VoiceRecorder {
  final AudioRecorder _recorder = AudioRecorder();

  @override
  Future<void> start(String outputPath) async {
    await _recorder.start(const RecordConfig(encoder: AudioEncoder.aacLc), path: outputPath);
  }

  @override
  Future<String?> stop() => _recorder.stop();

  @override
  void dispose() => _recorder.dispose();
}

class IoAudioPlayback implements AudioPlayback {
  AudioPlayer? _player;

  @override
  Future<void> play(String path) async {
    _player ??= AudioPlayer();
    await _player!.setFilePath(path);
    await _player!.play();
  }

  @override
  Future<void> stop() async {
    await _player?.stop();
  }

  @override
  void dispose() {
    _player?.dispose();
    _player = null;
  }
}
