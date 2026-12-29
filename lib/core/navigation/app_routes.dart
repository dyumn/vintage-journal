import 'package:vintage_journal/core/db/converters.dart';

/// App routes. The first four are the primary views of the adaptive shell
/// (in branch order); the rest are pushed on top of it.
abstract final class AppRoutes {
  static const String diary = '/diary';
  static const String calendar = '/calendar';
  static const String review = '/review';
  static const String profile = '/profile';

  static const String entryNew = '/entry/new';
  static const String templates = '/templates';

  /// Editor route for an existing entry.
  static String entryEdit(int id) => '/entry/$id';
  static const String search = '/search';
  static const String themeDesign = '/profile/theme';

  /// New-entry route pre-filled with a calendar day (`?date=yyyy-MM-dd`).
  static String entryNewFor(DateTime day) => Uri(
    path: entryNew,
    queryParameters: {'date': DateConverter.dateKey(day)},
  ).toString();
}
