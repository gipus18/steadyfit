import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'app_spacing.dart';
import 'app_typography.dart';

abstract final class AppTheme {
  static final light = _build(Brightness.light);
  static final dark = _build(Brightness.dark);

  static ThemeData _build(Brightness b) {
    final isDark = b == Brightness.dark;
    final bg = isDark ? AppColors.navy : AppColors.warmBg;
    final surface = isDark ? AppColors.surfaceDark : AppColors.white;
    final ink = isDark ? AppColors.inkDark : AppColors.navy;
    final scheme = ColorScheme.fromSeed(seedColor: AppColors.blue, brightness: b).copyWith(
      primary: isDark ? AppColors.blueDark : AppColors.blue,
      onPrimary: isDark ? AppColors.onBlueDark : AppColors.white,
      secondary: isDark ? AppColors.greenDark : AppColors.green,
      onSecondary: isDark ? AppColors.onGreenDark : AppColors.white,
      surface: surface,
      onSurface: ink,
    );
    final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md));
    const minSize = Size.fromHeight(AppSizes.button); // aksi utama = sekunder

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: bg,
      textTheme: AppTypography.textTheme(ink),
      appBarTheme: AppBarTheme(backgroundColor: bg, foregroundColor: ink, elevation: 0, scrolledUnderElevation: 0),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg)),
      ),
      filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(minimumSize: minSize, shape: shape)),
      outlinedButtonTheme: OutlinedButtonThemeData(style: OutlinedButton.styleFrom(minimumSize: minSize, shape: shape)),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: scheme.secondary,
        linearTrackColor: ink.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      navigationBarTheme: NavigationBarThemeData(backgroundColor: surface, indicatorColor: scheme.primary.withValues(alpha: 0.15)),
    );
  }
}
