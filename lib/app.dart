import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:vintage_journal/core/navigation/app_router.dart';
import 'package:vintage_journal/core/theme/shad_theme.dart';
import 'package:vintage_journal/core/theme/theme_settings.dart';

/// Root widget. Theme comes from the persisted Theme Design settings; the
/// adaptive shell owns navigation. [ShadTheme] wraps only the navigator child
/// through MaterialApp's builder so Material and flutter_quill stay intact.
class VintageJournalApp extends ConsumerWidget {
  const VintageJournalApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(appThemeDataProvider);
    final settings = ref.watch(themeSettingsProvider);
    final router = ref.watch(routerProvider);
    final shadTheme = buildShadTheme(
      brightness: settings.brightness,
      fontPreset: settings.fontPreset,
    );
    return MaterialApp.router(
      title: 'Vintage Journal',
      debugShowCheckedModeBanner: false,
      theme: theme,
      themeAnimationDuration: const Duration(milliseconds: 240),
      themeAnimationCurve: Curves.easeOutCubic,
      scrollBehavior: const VintageScrollBehavior(),
      routerConfig: router,
      builder: (context, child) =>
          ShadTheme(data: shadTheme, child: child ?? const SizedBox.shrink()),
    );
  }
}

/// Buttery, weighted scroll feel on every platform with always-scrollable
/// containers so short folios still respond gently to drags.
class VintageScrollBehavior extends MaterialScrollBehavior {
  const VintageScrollBehavior();

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) =>
      const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics());
}
