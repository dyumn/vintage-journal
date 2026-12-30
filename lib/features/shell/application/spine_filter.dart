import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The year and optional month selected in the desktop spine jumper.
class SpineFilter {
  const SpineFilter({required this.year, this.month});

  final int year;

  /// 1-12, or null to show the whole year.
  final int? month;
}

class SpineFilterNotifier extends Notifier<SpineFilter> {
  @override
  SpineFilter build() => SpineFilter(year: DateTime.now().year);

  void previousYear() {
    state = SpineFilter(year: state.year - 1, month: state.month);
  }

  void nextYear() {
    state = SpineFilter(year: state.year + 1, month: state.month);
  }

  void toggleMonth(int month) {
    state = SpineFilter(
      year: state.year,
      month: state.month == month ? null : month,
    );
  }
}

final spineFilterProvider =
    NotifierProvider<SpineFilterNotifier, SpineFilter>(
      SpineFilterNotifier.new,
    );
