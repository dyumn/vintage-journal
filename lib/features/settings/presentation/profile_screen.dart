import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:vintage_journal/core/navigation/app_routes.dart';
import 'package:vintage_journal/core/theme/vintage_colors.dart';
import 'package:vintage_journal/core/theme/vintage_label.dart';
import 'package:vintage_journal/features/timeline/presentation/timeline_layout_toggle.dart';

/// Tab 5 — Profile. Phase 2 exposes the appearance settings that exist so
/// far (theme design, timeline style); the rest of the plan §3.2-6 items
/// are listed as coming in later phases.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          const VintageLabel('Appearance'),
          const SizedBox(height: 4),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.palette_outlined),
            title: const Text('Theme design'),
            subtitle: const Text('Light / Dark and the four font presets'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push(AppRoutes.themeDesign),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.view_timeline_outlined),
            title: const Text('Timeline style'),
            subtitle: const Padding(
              padding: EdgeInsets.only(top: 8),
              child: TimelineLayoutToggle(),
            ),
          ),
          const SizedBox(height: 24),
          const VintageLabel('Coming later'),
          const SizedBox(height: 4),
          const _ComingTile(
            icon: Icons.auto_stories_outlined,
            title: 'The Shelf and notebooks',
            phase: 4,
          ),
          const _ComingTile(
            icon: Icons.tag_outlined,
            title: 'Tags and moods',
            phase: 5,
          ),
          const _ComingTile(
            icon: Icons.lock_outline,
            title: 'Backup, export and app lock',
            phase: 6,
          ),
          SizedBox(
            height: 24,
            child: Text(
              'Vintage Journal · Phase 2 build',
              style: theme.textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}

class _ComingTile extends StatelessWidget {
  const _ComingTile({
    required this.icon,
    required this.title,
    required this.phase,
  });

  final IconData icon;
  final String title;
  final int phase;

  @override
  Widget build(BuildContext context) {
    final colors = VintageColors.of(context);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      enabled: false,
      leading: Icon(icon, color: colors.inkSecondary),
      title: Text(title, style: TextStyle(color: colors.inkSecondary)),
      trailing: VintageLabel('Phase $phase'),
    );
  }
}
