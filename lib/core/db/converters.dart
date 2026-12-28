import 'package:drift/drift.dart';

/// Stores a calendar day as an ISO `yyyy-MM-dd` string so diary dates never
/// shift with time zones and sort lexicographically.
class DateConverter extends TypeConverter<DateTime, String> {
  const DateConverter();

  @override
  DateTime fromSql(String fromDb) => DateTime.parse(fromDb);

  @override
  String toSql(DateTime value) => dateKey(value);

  /// `yyyy-MM-dd` for [date].
  static String dateKey(DateTime date) =>
      '${_four(date.year)}-${_two(date.month)}-${_two(date.day)}';

  /// `MM-dd` for [date]: the same calendar day in any year.
  static String monthDayKey(DateTime date) =>
      '${_two(date.month)}-${_two(date.day)}';

  static String _two(int n) => n.toString().padLeft(2, '0');

  static String _four(int n) => n.toString().padLeft(4, '0');
}
