const List<String> _weekdayShort = [
  'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun',
];

const List<String> _monthShort = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

/// `Mon` .. `Sun`.
String weekdayShort(DateTime date) => _weekdayShort[date.weekday - 1];

/// `Jan` .. `Dec`.
String monthShort(DateTime date) => _monthShort[date.month - 1];

/// `DEC 2026` — month divider style.
String monthYearLabel(DateTime date) =>
    '${_monthShort[date.month - 1].toUpperCase()} ${date.year}';
