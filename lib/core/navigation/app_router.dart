import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vintage_journal/core/navigation/app_routes.dart';
import 'package:vintage_journal/features/editor/application/editor_args.dart';
import 'package:vintage_journal/features/calendar/presentation/calendar_screen.dart';
import 'package:vintage_journal/features/editor/presentation/entry_editor_screen.dart';
import 'package:vintage_journal/features/review/presentation/review_screen.dart';
import 'package:vintage_journal/features/settings/presentation/profile_screen.dart';
import 'package:vintage_journal/features/settings/presentation/theme_preview_screen.dart';
import 'package:vintage_journal/features/shell/presentation/adaptive_shell.dart';
import 'package:vintage_journal/features/templates/presentation/templates_screen.dart';
import 'package:vintage_journal/features/timeline/presentation/search/search_screen.dart';
import 'package:vintage_journal/features/timeline/presentation/timeline_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: AppRoutes.diary,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AdaptiveShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.diary,
                builder: (context, state) => const TimelineScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.calendar,
                builder: (context, state) => const CalendarScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.review,
                builder: (context, state) => const ReviewScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.profile,
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.entryNew,
        builder: (context, state) => EntryEditorScreen(
          args: switch (state.extra) {
            EditorArgs e => e,
            _ => EditorArgs(date: _parseDate(state.uri.queryParameters['date'])),
          },
        ),
      ),
      GoRoute(
        path: '/entry/:id',
        builder: (context, state) => EntryEditorScreen(
          args: EditorArgs(entryId: int.parse(state.pathParameters['id']!)),
        ),
      ),
      GoRoute(
        path: AppRoutes.templates,
        builder: (context, state) => const TemplatesScreen(),
      ),
      GoRoute(
        path: AppRoutes.search,
        pageBuilder: (context, state) => const CustomTransitionPage(
          key: ValueKey('search'),
          child: SearchScreen(),
          transitionsBuilder: _fadeUp,
          transitionDuration: Duration(milliseconds: 220),
        ),
      ),
      GoRoute(
        path: AppRoutes.themeDesign,
        builder: (context, state) => Scaffold(
          appBar: AppBar(title: const Text('Theme design')),
          body: const ThemePreviewScreen(),
        ),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

Widget _fadeUp(
  BuildContext context,
  Animation<double> animation,
  Animation<double> secondaryAnimation,
  Widget child,
) {
  final offset = Tween<Offset>(begin: const Offset(0, 0.04), end: Offset.zero)
      .chain(CurveTween(curve: Curves.easeOutCubic));
  return FadeTransition(
    opacity: animation,
    child: SlideTransition(position: animation.drive(offset), child: child),
  );
}

DateTime? _parseDate(String? yyyyMmDd) {
  final text = yyyyMmDd ?? '';
  final parts = text.split('-');
  if (parts.length != 3) return null;
  final year = int.tryParse(parts[0]);
  final month = int.tryParse(parts[1]);
  final day = int.tryParse(parts[2]);
  if (year == null || month == null || day == null) return null;
  return DateTime(year, month, day);
}
