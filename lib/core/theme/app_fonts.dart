/// Font family names exactly as declared under `flutter: fonts:` in
/// pubspec.yaml. All families are bundled offline (OFL licensed) so rendering
/// is identical on Windows and Android.
abstract final class AppFonts {
  static const String imFellEnglish = 'IM Fell English';
  static const String imFellEnglishSC = 'IM Fell English SC';
  static const String baskervville = 'Baskervville';
  static const String sortsMillGoudy = 'Sorts Mill Goudy';
  static const String oldStandardTT = 'Old Standard TT';

  /// Every bundled family; guarded against pubspec.yaml by tests.
  static const List<String> all = [
    imFellEnglish,
    imFellEnglishSC,
    baskervville,
    sortsMillGoudy,
    oldStandardTT,
  ];
}
