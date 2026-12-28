import 'package:flutter/material.dart';
import 'package:vintage_journal/core/theme/vintage_label.dart';

import 'date_labels.dart';

/// Month divider, e.g. `DEC 2026`.
class MonthHeader extends StatelessWidget {
  const MonthHeader({super.key, required this.month});

  final DateTime month;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
      child: VintageLabel(monthYearLabel(month)),
    );
  }
}
