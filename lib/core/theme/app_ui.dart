import 'package:flutter/material.dart';
import 'package:proven/core/theme/app_palette.dart';

extension ThemeFlags on BuildContext {
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
}

/// One card look for the whole app (dark: soft translucent, light: white).
BoxDecoration appCard(
  BuildContext context, {
  double radius = 18,
  Color? border,
  Color? color,
}) {
  final p = context.palette;
  final dark = context.isDark;
  return BoxDecoration(
    color: color ?? (dark ? p.card.withValues(alpha: 0.55) : p.card),
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(
      color: border ?? p.border.withValues(alpha: dark ? 0.25 : 0.7),
    ),
  );
}