import 'package:flutter/material.dart';
import 'package:vintage_journal/core/theme/vintage_colors.dart';

/// Folio top bar: back arrow, serif title, compact Templates/Inspiration
/// segmented pill toggle and a sage `+ New template` pill.
class TemplatesHeader extends StatelessWidget {
  const TemplatesHeader({
    super.key,
    required this.desktop,
    required this.onNewTemplate,
  });

  final bool desktop;
  final VoidCallback onNewTemplate;

  @override
  Widget build(BuildContext context) {
    final colors = VintageColors.of(context);
    final theme = Theme.of(context);
    final controller = DefaultTabController.of(context);
    final back = IconButton(
      tooltip: 'Back',
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints.tightFor(width: 36, height: 36),
      icon: const Icon(Icons.arrow_back, size: 20),
      onPressed: () => Navigator.of(context).maybePop(),
    );
    final title = Text(
      'Diary Templates',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: theme.textTheme.headlineSmall?.copyWith(fontSize: 24),
    );
    final toggle = _SegmentedTabs(controller: controller);
    final newButton = FilledButton(
      key: const ValueKey('new-template'),
      onPressed: onNewTemplate,
      style: FilledButton.styleFrom(
        backgroundColor: colors.accentPrimary,
        foregroundColor: theme.colorScheme.onPrimary,
        elevation: 0,
        minimumSize: const Size(0, 34),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        shape: const StadiumBorder(),
        textStyle: theme.textTheme.labelMedium?.copyWith(fontSize: 12),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.add, size: 15),
          SizedBox(width: 5),
          Text('New template'),
        ],
      ),
    );
    final horizontal = desktop ? const EdgeInsets.fromLTRB(14, 12, 18, 12) : const EdgeInsets.fromLTRB(0, 8, 0, 10);
    return Padding(
      padding: horizontal,
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth >= 700) {
            return Row(
              children: [
                back,
                const SizedBox(width: 4),
                Expanded(child: title),
                const SizedBox(width: 16),
                toggle,
                const SizedBox(width: 12),
                newButton,
              ],
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  back,
                  const SizedBox(width: 4),
                  Expanded(child: title),
                  const SizedBox(width: 8),
                  newButton,
                ],
              ),
              const SizedBox(height: 6),
              Align(alignment: Alignment.centerLeft, child: toggle),
            ],
          );
        },
      ),
    );
  }
}

class _SegmentedTabs extends StatelessWidget {
  const _SegmentedTabs({required this.controller});

  final TabController controller;

  @override
  Widget build(BuildContext context) {
    final colors = VintageColors.of(context);
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        return Container(
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: colors.bgElevated,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: colors.borderHairline.withValues(alpha: 0.6),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _Segment(
                key: const ValueKey('templates-segment-templates'),
                label: 'Templates',
                selected: controller.index == 0,
                onTap: () => controller.index = 0,
              ),
              const SizedBox(width: 2),
              _Segment(
                key: const ValueKey('templates-segment-inspiration'),
                label: 'Inspiration',
                selected: controller.index == 1,
                onTap: () => controller.index = 1,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = VintageColors.of(context);
    return Material(
      color: selected ? colors.accentPrimary : Colors.transparent,
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 6),
          child: Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              fontSize: 12,
              color: selected
                  ? theme.colorScheme.onPrimary
                  : colors.inkSecondary,
            ),
          ),
        ),
      ),
    );
  }
}
