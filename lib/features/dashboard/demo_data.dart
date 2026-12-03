import 'dart:math';
import 'package:drift/drift.dart' show UpdateKind, Value;
import '../../core/utils/rewards_logic.dart';
import '../../data/database/app_database.dart';

/// 35 din ka nakli data. refKey "demo:" se shuru hota hai, taake hata saken.
Future<void> addDemoData(AppDatabase db) async {
  final rng = Random(7);
  final now = DateTime.now();
  const missions = [
    'Math Quest', 'Simple Alarm', 'Eyes & Smile', 'Fitness / Gym', 'Sky Photo'
  ];
  const exercises = ['Squats', 'Jumping Jacks', 'Push-ups'];
  const habitNames = ['Drink water', 'Read Quran', 'Exercise'];

  for (var i = 0; i < 35; i++) {
    final date = DateTime(now.year, now.month, now.day - i);
    final day = dayKey(date);

    if (rng.nextDouble() < 0.8) {
      final hour = 5 + rng.nextInt(3);
      final xp = 25 + rng.nextInt(50);
      await db.insertXp(XpEventsTableCompanion.insert(
        kind: 'alarm',
        title: missions[rng.nextInt(missions.length)],
        xp: xp,
        day: day,
        refKey: 'demo:alarm:$day',
        coins: Value(xp ~/ 10),
        hour: Value(hour),
        createdAt:
            Value(DateTime(date.year, date.month, date.day, hour, rng.nextInt(60))),
      ));
    }

    for (final h in habitNames) {
      if (rng.nextDouble() < 0.55) {
        await db.insertXp(XpEventsTableCompanion.insert(
          kind: 'habit',
          title: h,
          xp: 15,
          day: day,
          refKey: 'demo:habit:$h:$day',
          coins: const Value(1),
          hour: const Value(9),
          createdAt: Value(DateTime(date.year, date.month, date.day, 9 + rng.nextInt(10))),
        ));
      }
    }

    if (rng.nextDouble() < 0.3) {
      final reps = 8 + rng.nextInt(10);
      await db.insertXp(XpEventsTableCompanion.insert(
        kind: 'workout',
        title: '${exercises[rng.nextInt(exercises.length)]} ×$reps',
        xp: reps * 4,
        day: day,
        refKey: 'demo:workout:$day',
        coins: Value(reps * 4 ~/ 10),
        hour: const Value(18),
        createdAt: Value(DateTime(date.year, date.month, date.day, 18)),
      ));
    }
  }
}

Future<void> clearDemoData(AppDatabase db) async {
  await db.customUpdate(
    "DELETE FROM xp_events WHERE ref_key LIKE 'demo:%'",
    updates: {db.xpEventsTable},
    updateKind: UpdateKind.delete,
  );
}