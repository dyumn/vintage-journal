import 'package:path/path.dart' as p;

/// Binary asset kinds stored outside the database (plan §4).
enum MediaKind { photos, thumbs, audio, video }

/// Resolves media paths under `<app_data>/media/{photos,thumbs,audio,video}/`.
/// Pure path logic with no platform channels, safe to construct anywhere;
/// `storage_providers.dart` creates the folders on first use.
class MediaStorage {
  MediaStorage({required this.appDataPath});

  /// `<app_data>` on this device.
  final String appDataPath;

  static const String rootName = 'media';

  String get rootPath => p.join(appDataPath, rootName);

  String folderPath(MediaKind kind) => p.join(rootPath, kind.name);

  /// `<folder>/<id>.<extension>` for a stored asset.
  String filePath(MediaKind kind, String id, String extension) =>
      p.join(folderPath(kind), '$id.$extension');
}
