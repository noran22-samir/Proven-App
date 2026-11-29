import 'package:flutter/material.dart';
import 'package:proven/core/theme/colors.dart';

@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.bg,
    required this.card,
    required this.text,
    required this.muted,
    required this.border,
    required this.accent,
    required this.error,
    required this.headerStart,
    required this.headerEnd,
    required this.headerMuted,
    required this.gold,
    required this.success,
  });

  final Color bg;          // خلفية الشاشة
  final Color card;        // الكروت والـ sheets والـ dialogs
  final Color text;        // النص الأساسي
  final Color muted;       // النص الثانوي
  final Color border;      // الحدود والفواصل
  final Color accent;      // أيقونات وعناصر مميزة
  final Color error;
  final Color headerStart; // تدرج كارت الهيدر
  final Color headerEnd;
  final Color headerMuted; // نص ثانوي فوق الهيدر
  final Color gold;
  final Color success;

  static const dark = AppPalette(
    bg: AppColors.tertiary,
    card: AppColors.tertiaryContainer,
    text: Colors.white,
    muted: AppColors.onTertiaryContainer,
    border: AppColors.outline,
    accent: AppColors.inversePrimary,
    error: Color(0xFFFF8A80),
    headerStart: AppColors.primaryContainer,
    headerEnd: AppColors.tertiaryContainer,
    headerMuted: AppColors.onPrimaryContainer,
    gold: Color(0xFFF2B84B),
    success: Color(0xFF34D399),
  );

  static const light = AppPalette(
    bg: AppColors.canvasBackground,
    card: AppColors.cardSurface,
    text: AppColors.textPrimary,
    muted: Color.fromARGB(255, 62, 66, 71),
    border: Color.fromARGB(255, 182, 181, 190),
    accent: AppColors.brandNavy,
    error: AppColors.error,
    headerStart: AppColors.primaryFixed,
    headerEnd: AppColors.cardSurface,
    headerMuted: AppColors.textSecondary,
    gold: Color(0xFFB7791F),
    success: Color(0xFF059669),
  );

  @override
  AppPalette copyWith({
    Color? bg, Color? card, Color? text, Color? muted, Color? border,
    Color? accent, Color? error, Color? headerStart, Color? headerEnd,
    Color? headerMuted, Color? gold, Color? success,
  }) => AppPalette(
        bg: bg ?? this.bg,
        card: card ?? this.card,
        text: text ?? this.text,
        muted: muted ?? this.muted,
        border: border ?? this.border,
        accent: accent ?? this.accent,
        error: error ?? this.error,
        headerStart: headerStart ?? this.headerStart,
        headerEnd: headerEnd ?? this.headerEnd,
        headerMuted: headerMuted ?? this.headerMuted,
        gold: gold ?? this.gold,
        success: success ?? this.success,
      );

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppPalette(
      bg: l(bg, other.bg),
      card: l(card, other.card),
      text: l(text, other.text),
      muted: l(muted, other.muted),
      border: l(border, other.border),
      accent: l(accent, other.accent),
      error: l(error, other.error),
      headerStart: l(headerStart, other.headerStart),
      headerEnd: l(headerEnd, other.headerEnd),
      headerMuted: l(headerMuted, other.headerMuted),
      gold: l(gold, other.gold),
      success: l(success, other.success),
    );
  }
}

extension PaletteX on BuildContext {
  AppPalette get palette => Theme.of(this).extension<AppPalette>()!;
}