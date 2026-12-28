import 'package:flutter/material.dart';
import 'package:vintage_journal/core/theme/vintage_colors.dart';

typedef Greeting = ({String text, IconData icon});

/// Time-of-day greeting (plan §3.2-1): Good morning / afternoon / evening.
Greeting greetingFor(DateTime now) {
  final hour = now.hour;
  if (hour < 12) {
    return (text: 'Good morning', icon: Icons.wb_sunny_outlined);
  }
  if (hour < 17) {
    return (text: 'Good afternoon', icon: Icons.wb_sunny);
  }
  return (text: 'Good evening', icon: Icons.nights_stay_outlined);
}

/// Feed header: greeting + icon, Search, and the stacked-layers Templates
/// button.
class TimelineHeader extends StatelessWidget {
  const TimelineHeader({
    super.key,
    required this.onSearch,
    required this.onTemplates,
  });

  final VoidCallback onSearch;
  final VoidCallback onTemplates;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = VintageColors.of(context);
    final greeting = greetingFor(DateTime.now());
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 12, 8),
      child: Row(
        children: [
          Icon(greeting.icon, color: colors.accentPrimary, size: 28),
          const SizedBox(width: 10),
          Expanded(
            child: Text(greeting.text, style: theme.textTheme.headlineSmall),
          ),
          IconButton(
            icon: const Icon(Icons.search),
            tooltip: 'Search',
            onPressed: onSearch,
          ),
          IconButton(
            icon: const Icon(Icons.layers_outlined),
            tooltip: 'Diary templates',
            onPressed: onTemplates,
          ),
        ],
      ),
    );
  }
}
