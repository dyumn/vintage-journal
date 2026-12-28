import 'package:vintage_journal/core/db/app_database.dart';
import 'package:vintage_journal/core/db/converters.dart';

/// One month of entries, newest first.
class TimelineGroup {
  TimelineGroup(this.month) : entries = [];

  /// First day of the month.
  final DateTime month;
  final List<Entry> entries;
}

/// Groups entries by calendar month, newest month and newest entry first.
List<TimelineGroup> groupEntriesByMonth(Iterable<Entry> entries) {
  final sorted = entries.toList()
    ..sort((a, b) => b.entryDate.compareTo(a.entryDate));
  final groups = <TimelineGroup>[];
  for (final entry in sorted) {
    final month = DateTime(entry.entryDate.year, entry.entryDate.month);
    if (groups.isEmpty || groups.last.month != month) {
      groups.add(TimelineGroup(month));
    }
    groups.last.entries.add(entry);
  }
  return groups;
}

/// "A few days to return to": the days of the [window] days before [today]
/// without an entry, newest first.
List<DateTime> blankDays({
  required DateTime today,
  required Iterable<Entry> entries,
  int window = 7,
}) {
  final written = {
    for (final entry in entries) DateConverter.dateKey(entry.entryDate),
  };
  final midnight = DateTime(today.year, today.month, today.day);
  return [
    for (var i = 1; i <= window; i++)
      if (!written.contains(
        DateConverter.dateKey(DateTime(midnight.year, midnight.month, midnight.day - i)),
      ))
        DateTime(midnight.year, midnight.month, midnight.day - i),
  ];
}
