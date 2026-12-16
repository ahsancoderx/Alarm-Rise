import 'package:flutter/material.dart';

// l10n helper file ka path apne project ke mutabiq rakhein.
import '../../../core/utils/l10n_ext.dart';

enum Prayer { fajr, dhuhr, asr, maghrib, isha }

extension PrayerInfo on Prayer {
  /// English naam. Database/alarm label mein save hota hai, is liye badla nahi.
  /// Screen par dikhane ke liye `localizedTitle(l10n)` istemal karein.
  String get title => switch (this) {
        Prayer.fajr => 'Fajr',
        Prayer.dhuhr => 'Dhuhr',
        Prayer.asr => 'Asr',
        Prayer.maghrib => 'Maghrib',
        Prayer.isha => 'Isha',
      };

  /// Screen par dikhane wala translate kiya hua naam.
  String localizedTitle(AppL10n l10n) => switch (this) {
        Prayer.fajr => l10n.rewardsFajr,
        Prayer.dhuhr => l10n.rewardsDhuhr,
        Prayer.asr => l10n.rewardsAsr,
        Prayer.maghrib => l10n.rewardsMaghrib,
        Prayer.isha => l10n.rewardsIsha,
      };

  String get arabic => switch (this) {
        Prayer.fajr => 'الفجر',
        Prayer.dhuhr => 'الظهر',
        Prayer.asr => 'العصر',
        Prayer.maghrib => 'المغرب',
        Prayer.isha => 'العشاء',
      };

  IconData get icon => switch (this) {
        Prayer.fajr => Icons.nights_stay_rounded,
        Prayer.dhuhr => Icons.wb_sunny_rounded,
        Prayer.asr => Icons.wb_cloudy_rounded,
        Prayer.maghrib => Icons.wb_twilight_rounded,
        Prayer.isha => Icons.bedtime_rounded,
      };

  int get xp => this == Prayer.fajr ? 20 : 10;
}

enum Madhab {
  hanafi('Hanafi'),
  shafii("Shafi'i"),
  maliki('Maliki'),
  hanbali('Hanbali');

  final String label;
  const Madhab(this.label);

  /// Screen par dikhane wala translate kiya hua naam.
  String localizedLabel(AppL10n l10n) => switch (this) {
        Madhab.hanafi => l10n.madhabHanafi,
        Madhab.shafii => l10n.madhabShafii,
        Madhab.maliki => l10n.madhabMaliki,
        Madhab.hanbali => l10n.madhabHanbali,
      };
}