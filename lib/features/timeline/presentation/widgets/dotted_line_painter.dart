import 'package:flutter/material.dart';

/// Vertical dotted line for the Axis timeline.
class DottedLinePainter extends CustomPainter {
  DottedLinePainter({
    required this.color,
    this.dotRadius = 1.4,
    this.spacing = 6,
  });

  final Color color;
  final double dotRadius;
  final double spacing;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final x = size.width / 2;
    for (var y = 0.0; y <= size.height; y += spacing) {
      canvas.drawCircle(Offset(x, y), dotRadius, paint);
    }
  }

  @override
  bool shouldRepaint(DottedLinePainter oldDelegate) =>
      oldDelegate.color != color;
}
