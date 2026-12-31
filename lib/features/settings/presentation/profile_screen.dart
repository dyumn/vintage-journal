import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:vintage_journal/core/navigation/app_routes.dart';
import 'package:vintage_journal/core/theme/layout_tokens.dart';
import 'package:vintage_journal/core/theme/shad_theme.dart';
import 'package:vintage_journal/core/theme/vintage_colors.dart';
import 'package:vintage_journal/core/theme/vintage_label.dart';
import 'package:vintage_journal/features/timeline/presentation/timeline_layout_toggle.dart';

/// Tab 5 — Profile. Phase 3.6 polishes the appearance cards and segmented
/// timeline control; later-phase settings stay listed as coming soon.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = VintageColors.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const VintageLabel('Appearance'),
                  const SizedBox(height: 8),
                  ShadCard(
                    key: const ValueKey('profile-appearance-card'),
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
                    backgroundColor: colors.bgSurface,
                    radius: BorderRadius.circular(VintageRadii.card),
                    border: vintageCardBorder(colors),
                    columnCrossAxisAlignment: CrossAxisAlignment.stretch,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(
                            Icons.palette_outlined,
                            color: colors.accentPrimary,
                          ),
                          title: const Text('Theme design'),
                          subtitle: const Text(
                            'Light, dark and the four vintage typefaces',
                          ),
                          trailing: Icon(
                            Icons.chevron_right,
                            color: colors.inkSecondary,
                          ),
                          onTap: () => context.push(AppRoutes.themeDesign),
                        ),
                        Divider(height: 1, color: colors.borderHairline),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(0, 14, 0, 4),
                          child: Row(
                            children: [
                              Icon(
                                Icons.view_timeline_outlined,
                                color: colors.accentPrimary,
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Timeline style',
                                      style: theme.textTheme.titleMedium,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Classic cards or the Axis timeline',
                                      style: theme.textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Align(
                          alignment: Alignment.centerLeft,
                          child: TimelineLayoutToggle(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  const VintageLabel('Coming later'),
                  const SizedBox(height: 8),
                  ShadCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    backgroundColor: colors.bgSurface,
                    radius: BorderRadius.circular(VintageRadii.card),
                    border: vintageCardBorder(colors),
                    columnCrossAxisAlignment: CrossAxisAlignment.stretch,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        _ComingTile(
                          icon: Icons.auto_stories_outlined,
                          title: 'The Shelf and notebooks',
                          phase: 4,
                        ),
                        Divider(height: 1),
                        _ComingTile(
                          icon: Icons.tag_outlined,
                          title: 'Tags and moods',
                          phase: 5,
                        ),
                        Divider(height: 1),
                        _ComingTile(
                          icon: Icons.lock_outline,
                          title: 'Backup, export and app lock',
                          phase: 6,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Center(
                    child: Text(
                      'Vintage Journal',
                      style: theme.textTheme.bodySmall?.copyWith(
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                ],
              ),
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
