import 'package:flutter/material.dart';

/// Clean sentence-case style for small UI chrome (mood pills, metadata chips,
/// backfill dates, timestamps, buttons and navigation labels). Uses the active
/// preset's readable body serif rather than the small-caps label face so
/// micro-copy scans effortlessly on desktop and mobile.
TextStyle uiLabelStyle(
  BuildContext context, {
  double size = 13,
  FontWeight weight = FontWeight.w500,
  Color? color,
  double letterSpacing = 0,
  double height = 1.2,
}) {
  final family = Theme.of(context).textTheme.bodyMedium?.fontFamily;
  return TextStyle(
    fontFamily: family,
    fontSize: size,
    height: height,
    fontWeight: weight,
    letterSpacing: letterSpacing,
    color: color,
  );
}
