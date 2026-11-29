import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:proven/core/theme/app_palette.dart';
import 'package:proven/core/theme/colors.dart';

abstract final class AppTheme {
  static ThemeData get dark => _build(Brightness.dark, AppPalette.dark);
  static ThemeData get light => _build(Brightness.light, AppPalette.light);

  static ThemeData _build(Brightness brightness, AppPalette p) {
    final isDark = brightness == Brightness.dark;
    final base = ThemeData(brightness: brightness, useMaterial3: true);

    OutlineInputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: c, width: w),
        );

    final scheme = isDark
        ? const ColorScheme.dark(
            primary: AppColors.inversePrimary,
            onPrimary: AppColors.primary,
            secondary: AppColors.secondaryContainer,
            surface: AppColors.tertiary,
            error: Color(0xFFFF8A80),
          )
        : const ColorScheme.light(
            primary: AppColors.brandNavy,
            onPrimary: Colors.white,
            secondary: AppColors.secondary,
            surface: AppColors.canvasBackground,
            error: AppColors.error,
          );

    return base.copyWith(
      scaffoldBackgroundColor: p.bg,
      colorScheme: scheme,
      extensions: [p],
      textTheme: GoogleFonts.ibmPlexSansTextTheme(base.textTheme)
          .apply(bodyColor: p.text, displayColor: p.text),
      appBarTheme: AppBarTheme(
        backgroundColor: p.bg,
        foregroundColor: p.text,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      dialogTheme: DialogThemeData(backgroundColor: p.card),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: p.card,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: p.card,
        contentTextStyle: TextStyle(color: p.text),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? p.card.withValues(alpha: 0.6) : p.card,
        hintStyle: TextStyle(color: p.muted),
        labelStyle: TextStyle(color: p.muted),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        border: border(p.border.withValues(alpha: 0.35)),
        enabledBorder: border(p.border.withValues(alpha: 0.35)),
        focusedBorder: border(p.accent, 1.5),
        errorBorder: border(p.error),
        focusedErrorBorder: border(p.error, 1.5),
      ),
    );
  }
}