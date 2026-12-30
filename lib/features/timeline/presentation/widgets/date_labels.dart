const List<String> _weekdayShort = [
  'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun',
];

const List<String> _weekdayLong = [
  'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday',
];

const List<String> _monthLong = [
  'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December',
];

const List<String> _monthShort = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

/// `Mon` .. `Sun`.
String weekdayShort(DateTime date) => _weekdayShort[date.weekday - 1];

/// `Monday` .. `Sunday`.
String weekdayLongName(DateTime date) => _weekdayLong[date.weekday - 1];

/// `Jan` .. `Dec`.
String monthShort(DateTime date) => _monthShort[date.month - 1];

/// `January` .. `December`.
String monthLongName(DateTime date) => _monthLong[date.month - 1];

/// `Dec 29` — compact label for pills and cards.
String monthDayShort(DateTime date) => '${monthShort(date)} ${date.day}';

/// `DEC 2026` — month divider style.
String monthYearLabel(DateTime date) =>
    '${_monthShort[date.month - 1].toUpperCase()} ${date.year}';
