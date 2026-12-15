import 'package:flutter/widgets.dart';
import '../../l10n/app_localizations.dart';

export '../../l10n/app_localizations.dart';

extension L10nContext on BuildContext {
  AppL10n get l10n => AppL10n.of(this);

  bool get isArabic => Localizations.localeOf(this).languageCode == 'ar';

  /// Arabic mein letterSpacing harf jorna kharab kar deta hai, is liye 0.
  double ls(double v) => isArabic ? 0 : v;
}

/// Default habits ke naam DB mein English mein save hain.
/// Agar user ne naam nahi badla to translated naam dikhao.
String localizedHabitName(AppL10n l, String icon, String name) {
  switch ((icon, name)) {
    case ('water', 'Drink water'):
      return l.habitDrinkWater;
    case ('quran', 'Read Quran'):
      return l.habitReadQuran;
    case ('run', 'Exercise'):
      return l.habitExercise;
    case ('sleep', 'Sleep before 11 PM'):
      return l.habitSleepEarly;
    default:
      return name;
  }
}