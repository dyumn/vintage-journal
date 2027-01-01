import 'dart:math' as math;
import 'dart:ui' show PointMode;

import 'package:flutter/material.dart';
import 'package:vintage_journal/core/theme/vintage_colors.dart';

part 'botanical_illustration.dart';

/// Bundled illustration paths (registered in pubspec assets).
abstract final class VintageIllustrations {
  static const String sprig = 'assets/illustrations/botanical_sprig.png';
  static const String lavender = 'assets/illustrations/botanical_lavender.png';
  static const String ginkgo = 'assets/illustrations/botanical_ginkgo.png';
  static const String quietMomentLight =
      'assets/illustrations/quiet_moment_window.png';
  static const String quietMomentDark =
      'assets/illustrations/quiet_moment_window_dark.png';
}

/// Tactile deterministic paper grain at ~8.5% opacity. Non-interactive.
class PaperGrainOverlay extends StatelessWidget {
  const PaperGrainOverlay({super.key, this.opacity = 0.085, this.child});

  final double opacity;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _PaperGrainPainter(
            color: dark ? const Color(0xFFE4E2DD) : const Color(0xFF5B4A35),
            opacity: opacity,
          ),
          child: child ?? const SizedBox.expand(),
        ),
      ),
    );
  }
}

class _PaperGrainPainter extends CustomPainter {
  const _PaperGrainPainter({required this.color, required this.opacity});

  final Color color;
  final double opacity;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final rng = math.Random(73);
    final points = <Offset>[];
    final count = (size.width * size.height / 1400).clamp(80, 1400).toInt();
    for (var i = 0; i < count; i++) {
      points.add(
        Offset(rng.nextDouble() * size.width, rng.nextDouble() * size.height),
      );
    }
    final paint = Paint()
      ..color = color.withValues(alpha: opacity)
      ..strokeWidth = 1.0
      ..strokeCap = StrokeCap.round;
    canvas.drawPoints(PointMode.points, points, paint);
  }

  @override
  bool shouldRepaint(covariant _PaperGrainPainter old) =>
      old.color != color || old.opacity != opacity;
}

/// Cloth spine surface: subtle vertical / cross linen weave plus a soft
/// 7px hardcover hinge shadow on the right edge.
class LinenSpineSurface extends StatelessWidget {
  const LinenSpineSurface({
    super.key,
    required this.color,
    required this.child,
  });

  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _LinenPaintPainter(color: color),
      foregroundPainter: const _SpineEdgeShadowPainter(),
      child: child,
    );
  }
}

class _LinenPaintPainter extends CustomPainter {
  const _LinenPaintPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final light = Paint()
      ..color = Colors.white.withValues(alpha: 0.09)
      ..strokeWidth = 0.8;
    final dark = Paint()
      ..color = Colors.black.withValues(alpha: 0.10)
      ..strokeWidth = 0.8;
    for (double x = 0; x < size.width; x += 4) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), light);
    }
    for (double y = 0; y < size.height; y += 4) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), dark);
    }
  }

  @override
  bool shouldRepaint(covariant _LinenPaintPainter old) => old.color != color;
}

class _SpineEdgeShadowPainter extends CustomPainter {
  const _SpineEdgeShadowPainter();

  @override
  void paint(Canvas canvas, Size size) {
    const hinge = 7.0;
    if (size.width < hinge) return;
    final rect = Rect.fromLTWH(size.width - hinge, 0, hinge, size.height);
    final paint = Paint()
      ..shader = LinearGradient(
        colors: [Colors.transparent, Colors.black.withValues(alpha: 0.22)],
      ).createShader(rect);
    canvas.drawRect(rect, paint);
  }

  @override
  bool shouldRepaint(covariant _SpineEdgeShadowPainter old) => false;
}

/// Crisp hanging V-notched bookmark ribbon for the top-right card edge.
class VNotchBookmarkRibbon extends StatelessWidget {
  const VNotchBookmarkRibbon({
    super.key,
    this.width = 14,
    this.height = 34,
    this.color,
  });

  final double width;
  final double height;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final ribbon =
        color ?? (dark ? const Color(0xFF7EA38F) : const Color(0xFF4E6E5D));
    return IgnorePointer(
      child: SizedBox(
        width: width,
        height: height,
        child: CustomPaint(painter: _RibbonPainter(color: ribbon)),
      ),
    );
  }
}

class _RibbonPainter extends CustomPainter {
  const _RibbonPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(size.width / 2, size.height * 0.72)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
    final sheen = Paint()
      ..color = Colors.white.withValues(alpha: 0.10)
      ..strokeWidth = 1;
    canvas.drawLine(
      Offset(size.width * 0.28, 0),
      Offset(size.width * 0.28, size.height * 0.82),
      sheen,
    );
  }

  @override
  bool shouldRepaint(covariant _RibbonPainter old) => old.color != color;
}

