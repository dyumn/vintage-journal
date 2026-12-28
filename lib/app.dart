import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vintage_journal/core/navigation/app_router.dart';
import 'package:vintage_journal/core/theme/theme_settings.dart';

/// Root widget. Theme comes from the persisted Theme Design settings; the
/// adaptive shell owns navigation.
class VintageJournalApp extends ConsumerWidget {
  const VintageJournalApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(appThemeDataProvider);
    final router = ref.watch(routerProvider);
    return MaterialApp.router(
      title: 'Vintage Journal',
      debugShowCheckedModeBanner: false,
      theme: theme,
      routerConfig: router,
    );
  }
}
