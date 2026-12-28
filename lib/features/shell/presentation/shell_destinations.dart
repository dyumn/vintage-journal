import 'package:flutter/material.dart';
import 'package:vintage_journal/core/navigation/app_routes.dart';

/// One primary view of the adaptive shell, in router branch order.
class ShellDestination {
  const ShellDestination({
    required this.label,
    required this.route,
    required this.icon,
    required this.selectedIcon,
  });

  final String label;
  final String route;
  final IconData icon;
  final IconData selectedIcon;
}

/// Diary, Calendar, Review, Profile — branch indexes 0-3.
const List<ShellDestination> shellDestinations = [
  ShellDestination(
    label: 'Diary',
    route: AppRoutes.diary,
    icon: Icons.menu_book_outlined,
    selectedIcon: Icons.menu_book,
  ),
  ShellDestination(
    label: 'Calendar',
    route: AppRoutes.calendar,
    icon: Icons.calendar_month_outlined,
    selectedIcon: Icons.calendar_month,
  ),
  ShellDestination(
    label: 'Review',
    route: AppRoutes.review,
    icon: Icons.insights_outlined,
    selectedIcon: Icons.insights,
  ),
  ShellDestination(
    label: 'Profile',
    route: AppRoutes.profile,
    icon: Icons.person_outline,
    selectedIcon: Icons.person,
  ),
];
