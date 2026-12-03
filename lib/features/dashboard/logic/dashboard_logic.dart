import 'package:flutter/material.dart';
import '../../../core/utils/rewards_logic.dart';
import '../../../data/database/app_database.dart';
import '../../routine/providers/habit_providers.dart';

enum DashPeriod { day, week, month }

const weekdayShort = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const weekdayLong = [
  'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'
];
const monthShort = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
];
const monthLong = [
  'January', 'February', 'March', 'April', 'May', 'June', 'July', 'August',
  'September', 'October', 'November', 'December'
];

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

int daysBetween(DateTime a, DateTime b) =>
    DateTime.utc(b.year, b.month, b.day)
        .difference(DateTime.utc(a.year, a.month, a.day))
        .inDays;

class DateRange {
  final DateTime start;
  final DateTime end;
  final String startKey;
  final String endKey;

  DateRange(this.start, this.end)
      : startKey = dayKey(start),
        endKey = dayKey(end);

  int get length => daysBetween(start, end) + 1;

  DateTime at(int i) => DateTime(start.year, start.month, start.day + i);

  bool containsKey(String key) =>
      key.compareTo(startKey) >= 0 && key.compareTo(endKey) <= 0;
}

DateRange rangeFor(DashPeriod p, DateTime anchor) {
  final a = dateOnly(anchor);
  switch (p) {
    case DashPeriod.day:
      return DateRange(a, a);
    case DashPeriod.week:
      final s = DateTime(a.year, a.month, a.day - (a.weekday - 1));
      return DateRange(s, DateTime(s.year, s.month, s.day + 6));
    case DashPeriod.month:
      return DateRange(
          DateTime(a.year, a.month, 1), DateTime(a.year, a.month + 1, 0));
  }
}

DateRange previousRange(DashPeriod p, DateRange r) {
  switch (p) {
    case DashPeriod.day:
      final d = DateTime(r.start.year, r.start.month, r.start.day - 1);
      return DateRange(d, d);
    case DashPeriod.week:
      final s = DateTime(r.start.year, r.start.month, r.start.day - 7);
      return DateRange(s, DateTime(s.year, s.month, s.day + 6));
    case DashPeriod.month:
      return DateRange(DateTime(r.start.year, r.start.month - 1, 1),
          DateTime(r.start.year, r.start.month, 0));
  }
}

DateTime shiftAnchor(DashPeriod p, DateTime anchor, int dir) {
  switch (p) {
    case DashPeriod.day:
      return DateTime(anchor.year, anchor.month, anchor.day + dir);
    case DashPeriod.week:
      return DateTime(anchor.year, anchor.month, anchor.day + 7 * dir);
    case DashPeriod.month:
      return DateTime(anchor.year, anchor.month + dir, 1);
  }
}

String periodWord(DashPeriod p) {
  switch (p) {
    case DashPeriod.day:
      return 'day';
    case DashPeriod.week:
      return 'week';
    case DashPeriod.month:
      return 'month';
  }
}

String rangeLabel(DashPeriod p, DateRange r, DateTime today) {
  switch (p) {
    case DashPeriod.day:
      final diff = daysBetween(r.start, today);
      if (diff == 0) return 'Today';
      if (diff == 1) return 'Yesterday';
      return '${weekdayShort[r.start.weekday - 1]}, ${r.start.day} '
          '${monthShort[r.start.month - 1]}';
    case DashPeriod.week:
      if (!today.isBefore(r.start) && !today.isAfter(r.end)) return 'This week';
      final s = r.start;
      final e = r.end;
      return s.month == e.month
          ? '${s.day} – ${e.day} ${monthShort[e.month - 1]}'
          : '${s.day} ${monthShort[s.month - 1]} – ${e.day} ${monthShort[e.month - 1]}';
    case DashPeriod.month:
      final same = r.start.year == today.year && r.start.month == today.month;
      return same
          ? 'This month'
          : '${monthLong[r.start.month - 1]} ${r.start.year}';
  }
}

// ---------------- Data classes ----------------

class DayPoint {
  final DateTime date;
  final String key;
  final int xp;
  final int alarms;
  final int habits;
  final int workouts;
  final int prayers;

  const DayPoint({
    required this.date,
    required this.key,
    required this.xp,
    required this.alarms,
    required this.habits,
    required this.workouts,
    required this.prayers,
  });
}

class NameCount {
  final String name;
  final int count;
  final int extra;
  const NameCount(this.name, this.count, [this.extra = 0]);
}

class HabitStat {
  final HabitRow habit;
  final int done;
  final int possible;
  final int streak;
  const HabitStat(this.habit, this.done, this.possible, this.streak);

  double get rate => possible == 0 ? 0 : done / possible;
}

class PrayerSummary {
  final int logged;
  final int possible;
  final Map<String, int> perPrayer;
  const PrayerSummary(this.logged, this.possible, this.perPrayer);

  double get rate => possible == 0 ? 0 : logged / possible;
}

class Insight {
  final IconData icon;
  final String text;
  const Insight(this.icon, this.text);
}

class DashboardData {
  final DashPeriod period;
  final DateRange range;
  final int elapsed; // is period ke kitne din ab tak guzre
  final int xp, prevXp;
  final int coins, prevCoins;
  final int alarms, prevAlarms;
  final int habitChecks, prevHabitChecks;
  final int workouts, prevWorkouts;
  final int reps;
  final int wakeDays;
  final double? avgWake, prevAvgWake; // minutes since midnight
  final int? earliest, latest;
  final List<DayPoint> points;
  final List<NameCount> missions;
  final List<NameCount> exercises; // count = reps, extra = sessions
  final List<HabitStat> habits;
  final PrayerSummary prayer;
  final List<XpEventRow> events;
  final List<Insight> insights;

  const DashboardData({
    required this.period,
    required this.range,
    required this.elapsed,
    required this.xp,
    required this.prevXp,
    required this.coins,
    required this.prevCoins,
    required this.alarms,
    required this.prevAlarms,
    required this.habitChecks,
    required this.prevHabitChecks,
    required this.workouts,
    required this.prevWorkouts,
    required this.reps,
    required this.wakeDays,
    required this.avgWake,
    required this.prevAvgWake,
    required this.earliest,
    required this.latest,
    required this.points,
    required this.missions,
    required this.exercises,
    required this.habits,
    required this.prayer,
    required this.events,
    required this.insights,
  });

  double get wakeRate => elapsed == 0 ? 0 : (wakeDays / elapsed).clamp(0.0, 1.0);
}

// ---------------- Hisab ----------------

class _Totals {
  int xp = 0;
  int coins = 0;
  int alarms = 0;
  int habits = 0;
  int workouts = 0;
  int reps = 0;
  final missions = <String, int>{};
  final sessions = <String, int>{};
  final repsBy = <String, int>{};
  final firstAlarm = <String, int>{}; // din -> pehle alarm ka waqt (minutes)

  double? get avgWake => firstAlarm.isEmpty
      ? null
      : firstAlarm.values.reduce((a, b) => a + b) / firstAlarm.length;
}

final _repsRe = RegExp(r'\s*×\s*(\d+)\s*$');

_Totals _totals(List<XpEventRow> events, DateRange r) {
  final t = _Totals();
  for (final e in events) {
    if (!r.containsKey(e.day)) continue;
    t.xp += e.xp;
    t.coins += e.coins;
    if (e.kind == 'alarm') {
      t.alarms++;
      t.missions[e.title] = (t.missions[e.title] ?? 0) + 1;
      final m = e.createdAt.hour * 60 + e.createdAt.minute;
      final cur = t.firstAlarm[e.day];
      if (cur == null || m < cur) t.firstAlarm[e.day] = m;
    } else if (e.kind == 'habit') {
      t.habits++;
    } else if (e.kind == 'workout') {
      t.workouts++;
      final m = _repsRe.firstMatch(e.title);
      final reps = m == null ? 0 : int.parse(m.group(1)!);
      final name = e.title.replaceFirst(_repsRe, '').trim();
      t.reps += reps;
      t.sessions[name] = (t.sessions[name] ?? 0) + 1;
      t.repsBy[name] = (t.repsBy[name] ?? 0) + reps;
    }
  }
  return t;
}

DashboardData buildDashboard({
  required List<XpEventRow> events,
  required List<HabitView> habits,
  required List<PrayerLogRow> prayers,
  required DashPeriod period,
  required DateTime anchor,
  required DateTime today,
  required int streak,
}) {
  final range = rangeFor(period, anchor);
  final prev = previousRange(period, range);
  final cur = _totals(events, range);
  final old = _totals(events, prev);

  final lastDay = today.isBefore(range.end) ? today : range.end;
  final elapsed =
      lastDay.isBefore(range.start) ? 0 : daysBetween(range.start, lastDay) + 1;

  // Din ba din
  final xpBy = <String, int>{};
  final alarmBy = <String, int>{};
  final habitBy = <String, int>{};
  final workBy = <String, int>{};
  final prayBy = <String, int>{};
  final inRange = <XpEventRow>[];

  for (final e in events) {
    if (!range.containsKey(e.day)) continue;
    inRange.add(e);
    xpBy[e.day] = (xpBy[e.day] ?? 0) + e.xp;
    if (e.kind == 'alarm') alarmBy[e.day] = (alarmBy[e.day] ?? 0) + 1;
    if (e.kind == 'habit') habitBy[e.day] = (habitBy[e.day] ?? 0) + 1;
    if (e.kind == 'workout') workBy[e.day] = (workBy[e.day] ?? 0) + 1;
  }
  inRange.sort((a, b) => a.createdAt.compareTo(b.createdAt));

  const prayerNames = ['fajr', 'dhuhr', 'asr', 'maghrib', 'isha'];
  final perPrayer = {for (final n in prayerNames) n: 0};
  var prayerLogged = 0;
  for (final p in prayers) {
    if (!range.containsKey(p.day) || !perPrayer.containsKey(p.prayer)) continue;
    perPrayer[p.prayer] = perPrayer[p.prayer]! + 1;
    prayBy[p.day] = (prayBy[p.day] ?? 0) + 1;
    prayerLogged++;
  }

  final points = <DayPoint>[
    for (var i = 0; i < range.length; i++)
      DayPoint(
        date: range.at(i),
        key: dayKey(range.at(i)),
        xp: xpBy[dayKey(range.at(i))] ?? 0,
        alarms: alarmBy[dayKey(range.at(i))] ?? 0,
        habits: habitBy[dayKey(range.at(i))] ?? 0,
        workouts: workBy[dayKey(range.at(i))] ?? 0,
        prayers: prayBy[dayKey(range.at(i))] ?? 0,
      ),
  ];

  // Habits
  final habitStats = <HabitStat>[];
  for (final v in habits) {
    final created = dateOnly(v.habit.createdAt);
    final from = created.isAfter(range.start) ? created : range.start;
    final possible = lastDay.isBefore(from) ? 0 : daysBetween(from, lastDay) + 1;
    final fromKey = dayKey(from);
    final toKey = dayKey(lastDay);
    final done = possible == 0
        ? 0
        : v.days
            .where((d) => d.compareTo(fromKey) >= 0 && d.compareTo(toKey) <= 0)
            .length;
    habitStats.add(HabitStat(v.habit, done, possible, v.streak(dayKey(today))));
  }
  habitStats.sort((a, b) => b.rate.compareTo(a.rate));

  // Wake-up
  final times = cur.firstAlarm.values.toList()..sort();

  // Insights
  final insights = <Insight>[];
  if (period != DashPeriod.day) {
    DayPoint? best;
    for (final p in points) {
      if (p.xp > 0 && (best == null || p.xp > best.xp)) best = p;
    }
    if (best != null) {
      insights.add(Insight(
        Icons.emoji_events_rounded,
        'Best day: ${weekdayLong[best.date.weekday - 1]}, ${best.date.day} '
        '${monthShort[best.date.month - 1]} with ${fmtNum(best.xp)} XP.',
      ));
    }
  }
  if (cur.avgWake != null && old.avgWake != null) {
    final diff = (cur.avgWake! - old.avgWake!).round();
    if (diff.abs() >= 5) {
      insights.add(Insight(
        diff < 0 ? Icons.wb_twilight_rounded : Icons.bedtime_rounded,
        'You woke up ${diff.abs()} min ${diff < 0 ? 'earlier' : 'later'} '
        'than last ${periodWord(period)}.',
      ));
    }
  }
  final rated = habitStats.where((s) => s.possible >= 2).toList();
  if (rated.isNotEmpty && rated.first.rate > 0) {
    insights.add(Insight(
      Icons.check_circle_rounded,
      '"${rated.first.habit.name}" is your most consistent habit '
      '(${(rated.first.rate * 100).round()}%).',
    ));
  }
  if (rated.length > 1 && rated.last.rate < 0.5) {
    insights.add(Insight(
      Icons.flag_rounded,
      '"${rated.last.habit.name}" needs attention: only '
      '${(rated.last.rate * 100).round()}% done.',
    ));
  }
  if (streak >= 3) {
    insights.add(Insight(Icons.local_fire_department_rounded,
        'You are on a $streak day streak. Keep it going!'));
  }
  if (insights.isEmpty) {
    insights.add(const Insight(Icons.lightbulb_rounded,
        'Complete an alarm mission or check in a habit to start building your report.'));
  }

  return DashboardData(
    period: period,
    range: range,
    elapsed: elapsed,
    xp: cur.xp,
    prevXp: old.xp,
    coins: cur.coins,
    prevCoins: old.coins,
    alarms: cur.alarms,
    prevAlarms: old.alarms,
    habitChecks: cur.habits,
    prevHabitChecks: old.habits,
    workouts: cur.workouts,
    prevWorkouts: old.workouts,
    reps: cur.reps,
    wakeDays: cur.firstAlarm.length,
    avgWake: cur.avgWake,
    prevAvgWake: old.avgWake,
    earliest: times.isEmpty ? null : times.first,
    latest: times.isEmpty ? null : times.last,
    points: points,
    missions: (cur.missions.entries
        .map((e) => NameCount(e.key, e.value))
        .toList()
      ..sort((a, b) => b.count.compareTo(a.count))),
    exercises: (cur.repsBy.entries
        .map((e) => NameCount(e.key, e.value, cur.sessions[e.key] ?? 0))
        .toList()
      ..sort((a, b) => b.count.compareTo(a.count))),
    habits: habitStats,
    prayer: PrayerSummary(prayerLogged, elapsed * 5, perPrayer),
    events: inRange,
    insights: insights.take(4).toList(),
  );
}