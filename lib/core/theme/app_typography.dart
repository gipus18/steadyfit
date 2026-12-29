import 'package:flutter/material.dart';

abstract final class AppTypography {
  /// Wajib untuk semua angka kalori dan timer.
  static const tabularNums = [FontFeature.tabularFigures()];

  static TextTheme textTheme(Color color) {
    return const TextTheme(
      displayLarge: TextStyle(fontSize: 48, fontWeight: FontWeight.w800, height: 1.1, fontFeatures: tabularNums),
      headlineMedium: TextStyle(fontSize: 26, fontWeight: FontWeight.w700),
      titleLarge: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
      titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      bodyLarge: TextStyle(fontSize: 16),
      bodyMedium: TextStyle(fontSize: 14),
      labelLarge: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
    ).apply(bodyColor: color, displayColor: color);
  }
}
