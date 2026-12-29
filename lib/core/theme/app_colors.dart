import 'package:flutter/material.dart';

abstract final class AppColors {
  static const navy = Color(0xFF132117);
  static const blue = Color(0xFF2E7D32);
  static const green = Color(0xFF558B2F);
  static const warmBg = Color(0xFFF4F8F0);
  static const white = Color(0xFFFFFFFF);

  // Versi terang agar kontras cukup di atas navy (dark mode).
  static const blueDark = Color(0xFF9CD08F); // desaturasi, bukan neon
  static const greenDark = Color(0xFFB5DC7A);
  static const surfaceDark = Color(0xFF1B2C1F);
  // Teks dark mode: off-white netral. Navy hanya untuk latar dan surface.
  static const inkDark = Color(0xFFE6E9EC);
  static const onBlueDark = Color(0xFF0B2A10);
  static const onGreenDark = Color(0xFF1D2E06);

  // Penanda makro, hanya untuk grafik dan titik legenda (selalu pakai label teks).
  static const protein = blue;
  static const carbs = Color(0xFFC98A12);
  static const fat = Color(0xFFB4533C);
}
