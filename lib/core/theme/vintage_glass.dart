import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:vintage_journal/core/theme/layout_tokens.dart';
import 'package:vintage_journal/core/theme/vintage_colors.dart';

/// Warm frosted-glass surface tuned to Light Parchment (`#FDFBF7`) and
/// Obsidian Dark (`#1E1E20`). Blurs whatever sits behind it, then lays a
/// translucent warm tint, soft sheen and hairline edge on top.
class VintageGlassSurface extends StatelessWidget {
  const VintageGlassSurface({
    super.key,
    required this.child,
    this.borderRadius,
    this.blur = 18,
    this.opacity,
    this.tint,
    this.padding,
    this.margin,
    this.border,
    this.shadows,
    this.duration = Duration.zero,
  });

  final Widget child;
  final BorderRadius? borderRadius;
  final double blur;
  final double? opacity;
  final Color? tint;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final BoxBorder? border;
  final List<BoxShadow>? shadows;
  final Duration duration;

  /// Gentle default tint alpha per mode.
  static double defaultOpacity(Brightness brightness) =>
      brightness == Brightness.dark ? 0.72 : 0.78;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = VintageColors.of(context);
    final brightness = theme.brightness;
    final dark = brightness == Brightness.dark;
    final radius =
        borderRadius ?? BorderRadius.circular(VintageRadii.folio);
    final base = tint ?? colors.bgSurface;
    final alpha = (opacity ?? defaultOpacity(brightness)).clamp(0.0, 1.0);
    final highlight =
        Color.lerp(base, Colors.white, dark ? 0.06 : 0.04)!
            .withValues(alpha: alpha);
    final mid = base.withValues(alpha: alpha);
    final low = Color.lerp(base, Colors.black, dark ? 0.08 : 0.03)!
        .withValues(alpha: (alpha - 0.04).clamp(0.0, 1.0));
    final edge =
        border ??
        Border.all(
          color: colors.borderHairline.withValues(alpha: dark ? 0.9 : 0.85),
        );
    final shadow =
        shadows ??
        [
          BoxShadow(
            color: Colors.black.withValues(alpha: dark ? 0.34 : 0.09),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ];
    return Padding(
      padding: margin ?? EdgeInsets.zero,
      child: DecoratedBox(
        decoration: BoxDecoration(borderRadius: radius, boxShadow: shadow),
        child: ClipRRect(
          borderRadius: radius,
          child: BackdropFilter(
            filter: ui.ImageFilter.blur(sigmaX: blur, sigmaY: blur),
            child: AnimatedContainer(
              duration: duration,
              curve: Curves.easeOutCubic,
              decoration: BoxDecoration(
                borderRadius: radius,
                border: edge,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [highlight, mid, low],
                ),
              ),
              child: Padding(
                padding: padding ?? EdgeInsets.zero,
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Subtle gradient strip that lets content dissolve into the paper canvas
/// beneath sticky headers and floating toolbars.
class FrostedFadeEdge extends StatelessWidget {
  const FrostedFadeEdge({
    super.key,
    this.height = 18,
    this.fromTop = true,
    this.color,
    this.opacity = 0.94,
  });

  final double height;

  /// `true`: canvas at the top fading to transparent at the bottom (backing
  /// behind a top header). `false`: transparent at the top fading to canvas at
  /// the bottom (footing below a pill or above a bottom bar).
  final bool fromTop;
  final Color? color;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    final colors = VintageColors.of(context);
    final base = color ?? colors.bgCanvas;
    final solid = base.withValues(alpha: opacity.clamp(0.0, 1.0));
    final soft = base.withValues(alpha: 0);
    return IgnorePointer(
      child: SizedBox(
        width: double.infinity,
        height: height,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: fromTop ? Alignment.topCenter : Alignment.bottomCenter,
              end: fromTop ? Alignment.bottomCenter : Alignment.topCenter,
              stops: const [0, 0.45, 1],
              colors: [solid, base.withValues(alpha: solid.a * 0.45), soft],
            ),
          ),
        ),
      ),
    );
  }
}
