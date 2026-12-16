// lib/features/prayer/models/prayer_l10n.dart
import '../../../core/utils/l10n_ext.dart';
import '../../../core/utils/prayer_calc.dart';
import 'prayer.dart';

String prayerName(AppL10n l, Prayer p) => switch (p) {
      Prayer.fajr => l.prayerFajr,
      Prayer.dhuhr => l.prayerDhuhr,
      Prayer.asr => l.prayerAsr,
      Prayer.maghrib => l.prayerMaghrib,
      Prayer.isha => l.prayerIsha,
    };

String madhabName(AppL10n l, Madhab m) => switch (m) {
      Madhab.hanafi => l.madhabHanafi,
      Madhab.shafii => l.madhabShafii,
      Madhab.maliki => l.madhabMaliki,
      Madhab.hanbali => l.madhabHanbali,
    };

String clockText(AppL10n l, DateTime d) =>
    fmtClock(d).replaceAll('AM', l.am).replaceAll('PM', l.pm);

/// DB mein naam English mein save hota hai, sirf dikhate waqt translate.
String locationLabel(AppL10n l, String name) {
  if (name == 'My location') return l.myLocation;
  if (name.startsWith('Near ')) return l.nearCity(name.substring(5));
  return name;
}