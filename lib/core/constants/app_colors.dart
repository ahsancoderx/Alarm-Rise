import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Brand: same in both themes (Dayspark: orange + gold on navy)
  static const orange = Color(0xFFFF7A1A);
  static const gold = Color(0xFFE5A100);
  static const navy = Color(0xFF0B1530);

  // New-style names (aliases of the brand colors)
  static const primary = orange;
  static const spark = gold;
  static const ember = Color(0xFFFF5A1F); // deeper orange for gradients
  static const ink = navy;

  static const danger = Color(0xFFE5484D);
  static const success = Color(0xFF16A34A);

  // Light
  static const lightBg = Color(0xFFF6F7FB);
  static const lightCard = Color(0xFFFFFFFF);
  static const lightLine = Color(0xFFE4E7F0);
  static const lightInk = Color(0xFF0F1222);

  // Dark
  static const darkBg = Color(0xFF0D0F17);
  static const darkCard = Color(0xFF161924);
  static const darkLine = Color(0xFF262A3A);
  static const darkInk = Color(0xFFF4F5F9);

  // Look fine on both themes (mid-tone / light transparent)
  static const textSecondary = Color(0xFF737A90);
  static const card = Color(0x14808CA8);
  static const border = Color(0x2E808CA8);

  // Old names. Do not use in new code.
  static const background = lightBg;
  static const textPrimary = lightInk;
}

extension AppThemeX on BuildContext {
  bool get isDark => Theme.of(this).brightness == Brightness.dark;

  /// Main text color: dark on light theme, white on dark theme.
  Color get ink => Theme.of(this).colorScheme.onSurface;
}