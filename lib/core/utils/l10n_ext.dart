import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../../data/models/alarm_category.dart';
import '../../data/models/fitness_exercise.dart';
import '../../l10n/app_localizations.dart';
import '../services/tone_catalog.dart';

export '../../l10n/app_localizations.dart';

extension L10nContext on BuildContext {
  AppL10n get l10n => AppL10n.of(this);

  bool get isArabic => Localizations.localeOf(this).languageCode == 'ar';

  /// Arabic mein letterSpacing harf jorna kharab kar deta hai, is liye 0.
  double ls(double v) => isArabic ? 0 : v;
}

// ---------- Context ke baghair l10n (notifications, photo messages) ----------

/// app.dart har build par isay set karta hai.
Locale currentLocale = const Locale('en');

AppL10n l10nFor(Locale? locale) =>
    lookupAppL10n(Locale(locale?.languageCode == 'ar' ? 'ar' : 'en'));

AppL10n get currentL10n => l10nFor(currentLocale);

// ---------- Dates ----------

String weekdayShortOf(AppL10n l, DateTime d) =>
    DateFormat.E(l.localeName).format(d);
String weekdayLongOf(AppL10n l, DateTime d) =>
    DateFormat.EEEE(l.localeName).format(d);
String weekdayNarrowOf(AppL10n l, DateTime d) =>
    DateFormat.EEEEE(l.localeName).format(d);
String monthShortOf(AppL10n l, DateTime d) =>
    DateFormat.MMM(l.localeName).format(d);
String monthLongOf(AppL10n l, DateTime d) =>
    DateFormat.MMMM(l.localeName).format(d);

// ---------- Habits ----------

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

// ---------- Alarm categories ----------

String localizedCategoryTitle(AppL10n l, AlarmCategory c) {
  switch (c.name) {
    case 'simple':
      return l.catSimpleTitle;
    case 'math':
      return l.catMathTitle;
    case 'sky':
      return l.catSkyTitle;
    case 'room':
      return l.catRoomTitle;
    case 'fitness':
      return l.catFitnessTitle;
    case 'face':
      return l.catFaceTitle;
    case 'hunt':
      return l.catHuntTitle;
    case 'typing':
      return l.catTypingTitle;
    case 'shake':
      return l.catShakeTitle;
    default:
      return c.title;
  }
}

String localizedCategorySubtitle(AppL10n l, AlarmCategory c) {
  switch (c.name) {
    case 'simple':
      return l.catSimpleSub;
    case 'math':
      return l.catMathSub;
    case 'sky':
      return l.catSkySub;
    case 'room':
      return l.catRoomSub;
    case 'fitness':
      return l.catFitnessSub;
    case 'face':
      return l.catFaceSub;
    case 'hunt':
      return l.catHuntSub;
    case 'typing':
      return l.catTypingSub;
    case 'shake':
      return l.catShakeSub;
    default:
      return c.subtitle;
  }
}

/// XP events mein category ka English title save hota hai.
/// Usay wapas category se jod kar translated naam dikhata hai.
String localizedCategoryByEnglishTitle(AppL10n l, String title) {
  for (final c in AlarmCategory.values) {
    if (c.title == title) return localizedCategoryTitle(l, c);
  }
  return title;
}

// ---------- Exercises ----------

String localizedExerciseTitle(AppL10n l, FitnessExercise e) {
  switch (e.name) {
    case 'squats':
      return l.exSquats;
    case 'pushUps':
    case 'pushups':
      return l.exPushups;
    case 'situps':
      return l.exSitups;
    case 'jumpingJacks':
      return l.exJumpingJacks;
    case 'lunges':
      return l.exLunges;
    case 'plank':
      return l.exPlank;
    default:
      return e.title;
  }
}

String localizedExerciseByEnglishTitle(AppL10n l, String title) {
  for (final e in FitnessExercise.values) {
    if (e.title == title) return localizedExerciseTitle(l, e);
  }
  return title;
}

// ---------- Tones ----------

String localizedToneCategory(AppL10n l, String category) {
  switch (category) {
    case 'Sounds':
      return l.toneCatSounds;
    case 'Music':
      return l.toneCatMusic;
    case 'Nature':
      return l.toneCatNature;
    case 'Birds':
      return l.toneCatBirds;
    case 'Rain & Water':
      return l.toneCatRain;
    case 'Calm':
      return l.toneCatCalm;
    case 'Energetic':
      return l.toneCatEnergetic;
    case 'Classic':
      return l.toneCatClassic;
    case 'Islamic':
      return l.toneCatIslamic;
    case 'Funny':
      return l.toneCatFunny;
    case 'My device':
      return l.toneCatDevice;
    default:
      return category;
  }
}

String localizedToneNameByPath(AppL10n l, String path) {
  if (!ToneCatalog.isDevicePath(path)) {
    final base = path.split('/').last.split('.').first;
    switch (base) {
      case 'alarm_1':
        return l.toneClassicAlarm;
      case 'alarm_2':
        return l.toneDigitalBeep;
      case 'rooster':
        return l.toneRooster;
      case 'music_1':
        return l.toneMorningPiano;
      case 'music_2':
        return l.toneSoftGuitar;
      case 'azan':
        return l.toneAzan;
      case 'fajar':
        return l.toneFajrAzan;
      case 'azan_salah':
        return l.toneAzanSalah;
    }
  }
  return ToneCatalog.displayName(path);
}

// ---------- Prayer methods ----------

/// Istemal: localizedPrayerMethod(l, m.name, m.label)
String localizedPrayerMethod(AppL10n l, String name, String fallback) {
  switch (name) {
    case 'ummAlQura':
      return l.methodUmmAlQura;
    case 'dubai':
      return l.methodDubai;
    case 'kuwait':
      return l.methodKuwait;
    case 'qatar':
      return l.methodQatar;
    case 'karachi':
      return l.methodKarachi;
    case 'mwl':
      return l.methodMwl;
    case 'isna':
      return l.methodIsna;
    case 'egyptian':
      return l.methodEgyptian;
    default:
      return fallback;
  }
}

// ---------- Achievements ----------

/// Istemal (Rewards screen mein): achievementTitle(l, a.id)
String achievementTitle(AppL10n l, String id, String fallback) {
  switch (id) {
    case 'first':
      return l.achFirstTitle;
    case 'streak3':
      return l.achStreak3Title;
    case 'streak7':
      return l.achStreak7Title;
    case 'streak30':
      return l.achStreak30Title;
    case 'early':
      return l.achEarlyTitle;
    case 'variety':
      return l.achVarietyTitle;
    case 'habit10':
      return l.achHabit10Title;
    case 'gym5':
      return l.achGym5Title;
    case 'xp1000':
      return l.achXp1000Title;
    case 'level5':
      return l.achLevel5Title;
    default:
      return fallback;
  }
}

String achievementDesc(AppL10n l, String id, String fallback) {
  switch (id) {
    case 'first':
      return l.achFirstDesc;
    case 'streak3':
      return l.achStreak3Desc;
    case 'streak7':
      return l.achStreak7Desc;
    case 'streak30':
      return l.achStreak30Desc;
    case 'early':
      return l.achEarlyDesc;
    case 'variety':
      return l.achVarietyDesc;
    case 'habit10':
      return l.achHabit10Desc;
    case 'gym5':
      return l.achGym5Desc;
    case 'xp1000':
      return l.achXp1000Desc;
    case 'level5':
      return l.achLevel5Desc;
    default:
      return fallback;
  }
}