import 'package:flutter/material.dart';

/// Quiet hover-state helper used across desktop tactile surfaces.
class HoverLift extends StatefulWidget {
  const HoverLift({
    super.key,
    required this.builder,
    this.lift = 2,
    this.duration = const Duration(milliseconds: 150),
  });

  final Widget Function(BuildContext context, bool hovered) builder;
  final double lift;
  final Duration duration;

  @override
  State<HoverLift> createState() => _HoverLiftState();
}

class _HoverLiftState extends State<HoverLift> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: _hovered ? -widget.lift : 0),
        duration: widget.duration,
        curve: Curves.easeOutCubic,
        builder: (context, offset, child) =>
            Transform.translate(offset: Offset(0, offset), child: child),
        child: widget.builder(context, _hovered),
      ),
    );
  }
}
