import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Brand: dono themes mein same
  static const orange = Color(0xFFFF7A1A);
  static const gold = Color(0xFFE5A100);
  static const navy = Color(0xFF0B1530);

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

  // Ye teeno dono themes par theek dikhte hain (mid-tone / halka transparent)
  static const textSecondary = Color(0xFF737A90);
  static const card = Color(0x14808CA8);
  static const border = Color(0x2E808CA8);

  // Purane naam. Naye code mein use na karein.
  static const background = lightBg;
  static const textPrimary = lightInk;
}

extension AppThemeX on BuildContext {
  bool get isDark => Theme.of(this).brightness == Brightness.dark;

  /// Main text color: light mein kala, dark mein safed.
  Color get ink => Theme.of(this).colorScheme.onSurface;
}