import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:vintage_journal/core/storage/media_storage.dart';

void main() {
  final storage = MediaStorage(appDataPath: r'C:\Users\me\AppData\journal');

  test('keeps every kind in its own folder under <app_data>/media', () {
    final root = p.join(r'C:\Users\me\AppData\journal', 'media');
    expect(storage.rootPath, root);
    for (final kind in MediaKind.values) {
      expect(storage.folderPath(kind), p.join(root, kind.name));
    }
    expect(
      MediaKind.values.map((k) => k.name).toList(),
      ['photos', 'thumbs', 'audio', 'video'],
    );
  });

  test('builds asset file paths from id and extension', () {
    expect(
      storage.filePath(MediaKind.photos, 'abc', 'jpg'),
      p.join(storage.folderPath(MediaKind.photos), 'abc.jpg'),
    );
    expect(
      storage.filePath(MediaKind.audio, 'abc', 'm4a'),
      p.join(storage.folderPath(MediaKind.audio), 'abc.m4a'),
    );
  });
}
