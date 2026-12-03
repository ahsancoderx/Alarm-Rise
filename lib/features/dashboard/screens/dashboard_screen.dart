import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/rewards_logic.dart';
import '../../../data/database/app_database.dart';
import '../../../data/database/database_provider.dart';
import '../../../data/models/alarm_category.dart';

import '../../alarms/providers/alarms_provider.dart';
import '../../rewards/providers/rewards_providers.dart';
import '../../routine/providers/habit_providers.dart';
import '../../routine/widgets/habit_icons.dart';

import '../demo_data.dart';
import '../logic/dashboard_logic.dart';
import '../providers/dashboard_providers.dart';
import '../widgets/dashboard_widgets.dart';


const _gap = SizedBox(height: 14);
const _green = Color(0xFF16A34A);

String _fmtMinutes(num m) {
  final total = m.round();
  final h24 = (total ~/ 60) % 24;
  final h = h24 % 12 == 0 ? 12 : h24 % 12;
  final min = (total % 60).toString().padLeft(2, '0');
  return '$h:$min ${h24 < 12 ? 'AM' : 'PM'}';
}

String _fmtClock(DateTime t) => _fmtMinutes(t.hour * 60 + t.minute);

Color _missionColor(String title) {
  for (final c in AlarmCategory.values) {
    if (c.title == title) return c.color;
  }
  return AppColors.orange;
}

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  DashPeriod _period = DashPeriod.week;
  DateTime? _anchor; // null = hamesha aaj
  int? _selected;

  void _setPeriod(DashPeriod p) => setState(() {
        _period = p;
        _anchor = null;
        _selected = null;
      });

  void _shift(DateTime anchor, int dir) => setState(() {
        _anchor = shiftAnchor(_period, anchor, dir);
        _selected = null;
      });

  Future<void> _demoMenu() async {
    final db = ref.read(databaseProvider);
    final action = await showDialog<String>(
      context: context,
      builder: (dialogContext) => SimpleDialog(
        title: const Text('Demo data (debug only)'),
        children: [
          SimpleDialogOption(
            onPressed: () => Navigator.pop(dialogContext, 'add'),
            child: const Text('Add 5 weeks of demo data'),
          ),
          SimpleDialogOption(
            onPressed: () => Navigator.pop(dialogContext, 'clear'),
            child: const Text('Remove demo data'),
          ),
        ],
      ),
    );
    if (action == 'add') await addDemoData(db);
    if (action == 'clear') await clearDemoData(db);
  }

  @override
  Widget build(BuildContext context) {
    final todayKey = ref.watch(todayKeyProvider);
    final today = DateTime.parse(todayKey);
    final stats = ref.watch(statsProvider);
    final events = ref.watch(xpEventsProvider).value ?? const <XpEventRow>[];
    final habits = ref.watch(habitViewsProvider);
    final allPrayers =
        ref.watch(prayerLogsAllProvider).value ?? const <PrayerLogRow>[];
    final alarms = ref.watch(alarmsProvider);
    final anchor = _anchor ?? today;

    final d = buildDashboard(
      events: events,
      habits: habits,
      prayers: allPrayers,
      period: _period,
      anchor: anchor,
      today: today,
      streak: stats.streak,
    );
    final label = rangeLabel(_period, d.range, today);
    final canNext = d.range.end.isBefore(today);

    var i = 0;
    Widget r(Widget w) => Reveal(index: i++, child: w);

    return Scaffold(
      appBar: AppBar(
        title: GestureDetector(
          onLongPress: kDebugMode ? _demoMenu : null,
          child: const Text('Dashboard'),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 40),
        children: [
          PeriodSelector(value: _period, onChanged: _setPeriod),
          const SizedBox(height: 8),
          Row(
            children: [
              IconButton(
                onPressed: () => _shift(anchor, -1),
                icon: const Icon(Icons.chevron_left_rounded),
              ),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  transitionBuilder: (child, anim) =>
                      FadeTransition(opacity: anim, child: child),
                  child: Text(
                    label,
                    key: ValueKey(label),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              IconButton(
                onPressed: canNext ? () => _shift(anchor, 1) : null,
                icon: const Icon(Icons.chevron_right_rounded),
              ),
            ],
          ),
          const SizedBox(height: 6),
          KeyedSubtree(
            // period ya tareekh badle to animations dobara chalen
            key: ValueKey('${_period.name}-${d.range.startKey}'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                r(_HeroCard(d: d, stats: stats, label: label)),
                _gap,
                r(_KpiGrid(d: d)),
                _gap,
                r(_InsightsCard(insights: d.insights)),
                _gap,
                if (_period == DashPeriod.day)
                  r(_TimelineCard(d: d))
                else ...[
                  r(_XpChartCard(
                    d: d,
                    selected: _selected,
                    onSelect: (i) => setState(
                        () => _selected = _selected == i ? null : i),
                  )),
                  _gap,
                  r(_CalendarCard(
                    d: d,
                    todayKey: todayKey,
                    onTap: (p) => setState(() {
                      _period = DashPeriod.day;
                      _anchor = p.date;
                      _selected = null;
                    }),
                  )),
                ],
                _gap,
                r(_AlarmCard(
                  d: d,
                  totalAlarms: alarms.length,
                  activeAlarms: alarms.where((a) => a.enabled).length,
                )),
                _gap,
                r(_HabitsCard(d: d)),
                _gap,
                r(_FitnessCard(d: d)),
                if (allPrayers.isNotEmpty) ...[
                  _gap,
                  r(_PrayerCard(d: d)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------- Sections ----------------

class _HeroCard extends StatelessWidget {
  final DashboardData d;
  final RewardStats stats;
  final String label;
  const _HeroCard({required this.d, required this.stats, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          colors: [AppColors.navy, Color(0xFF1B2B66)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.navy.withValues(alpha: 0.25),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Row(
        children: [
          ProgressRing(
            progress: d.wakeRate,
            size: 112,
            stroke: 11,
            track: Colors.white12,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CountUp(
                  value: (d.wakeRate * 100).round(),
                  suffix: '%',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.w800),
                ),
                Text(
                  d.period == DashPeriod.day ? 'alarm' : 'wake-ups',
                  style: const TextStyle(color: Colors.white60, fontSize: 11),
                ),
              ],
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                        fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    CountUp(
                      value: d.xp,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 34,
                          fontWeight: FontWeight.w800,
                          height: 1.1),
                    ),
                    const SizedBox(width: 6),
                    const Padding(
                      padding: EdgeInsets.only(bottom: 4),
                      child: Text('XP',
                          style: TextStyle(
                              color: AppColors.gold,
                              fontSize: 16,
                              fontWeight: FontWeight.w700)),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                DeltaChip(cur: d.xp, prev: d.prevXp, onDark: true),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(Icons.local_fire_department_rounded,
                        color: AppColors.orange, size: 18),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        '${stats.streak} day streak · best ${stats.bestStreak}',
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _KpiGrid extends StatelessWidget {
  final DashboardData d;
  const _KpiGrid({required this.d});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _KpiTile(
                icon: Icons.alarm_on_rounded,
                color: AppColors.orange,
                value: d.alarms,
                prev: d.prevAlarms,
                label: 'Alarms done',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _KpiTile(
                icon: Icons.check_circle_rounded,
                color: _green,
                value: d.habitChecks,
                prev: d.prevHabitChecks,
                label: 'Habit check-ins',
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _KpiTile(
                icon: Icons.fitness_center_rounded,
                color: const Color(0xFFEF4444),
                value: d.workouts,
                prev: d.prevWorkouts,
                label: 'Workouts',
                sub: '${fmtNum(d.reps)} reps',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _KpiTile(
                icon: Icons.monetization_on_rounded,
                color: AppColors.gold,
                value: d.coins,
                prev: d.prevCoins,
                label: 'Coins earned',
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _KpiTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final int value;
  final int prev;
  final String label;
  final String? sub;

  const _KpiTile({
    required this.icon,
    required this.color,
    required this.value,
    required this.prev,
    required this.label,
    this.sub,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: color, size: 21),
                ),
                const Spacer(),
                DeltaChip(cur: value, prev: prev),
              ],
            ),
            const SizedBox(height: 12),
            CountUp(
              value: value,
              style:
                  const TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
            ),
            Text(label,
                style: const TextStyle(
                    color: AppColors.textSecondary, fontSize: 13)),
            if (sub != null)
              Text(sub!,
                  style: const TextStyle(
                      color: AppColors.textSecondary, fontSize: 11)),
          ],
        ),
      ),
    );
  }
}

class _InsightsCard extends StatelessWidget {
  final List<Insight> insights;
  const _InsightsCard({required this.insights});

  @override
  Widget build(BuildContext context) {
    return DashCard(
      title: 'Insights',
      icon: Icons.auto_awesome_rounded,
      color: const Color(0xFF8B5CF6),
      child: Column(
        children: [
          for (final s in insights)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(s.icon, size: 18, color: AppColors.orange),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(s.text,
                        style: const TextStyle(fontSize: 14, height: 1.35)),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _XpChartCard extends StatelessWidget {
  final DashboardData d;
  final int? selected;
  final ValueChanged<int> onSelect;
  const _XpChartCard(
      {required this.d, required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final sel = selected;
    final info = sel == null
        ? 'Tap a bar for details'
        : '${weekdayShort[d.points[sel].date.weekday - 1]}, '
            '${d.points[sel].date.day} ${monthShort[d.points[sel].date.month - 1]}'
            ' · ${fmtNum(d.points[sel].xp)} XP';

    return DashCard(
      title: 'XP per day',
      icon: Icons.bar_chart_rounded,
      color: AppColors.gold,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: Text(
              info,
              key: ValueKey(info),
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: sel == null ? AppColors.textSecondary : AppColors.orange,
              ),
            ),
          ),
          const SizedBox(height: 12),
          BarChart(points: d.points, selected: sel, onSelect: onSelect),
        ],
      ),
    );
  }
}

class _CalendarCard extends StatelessWidget {
  final DashboardData d;
  final String todayKey;
  final ValueChanged<DayPoint> onTap;
  const _CalendarCard(
      {required this.d, required this.todayKey, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return DashCard(
      title: 'Activity',
      icon: Icons.calendar_month_rounded,
      color: const Color(0xFF0EA5E9),
      trailing: const Text('Tap a day',
          style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
      child: CalendarHeat(points: d.points, todayKey: todayKey, onTap: onTap),
    );
  }
}

class _TimelineCard extends StatelessWidget {
  final DashboardData d;
  const _TimelineCard({required this.d});

  IconData _icon(String kind) {
    switch (kind) {
      case 'alarm':
        return Icons.alarm_rounded;
      case 'workout':
        return Icons.fitness_center_rounded;
      case 'habit':
        return Icons.check_circle_rounded;
      case 'prayer':
        return Icons.mosque_rounded;
      default:
        return Icons.bolt_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final list = d.events;
    return DashCard(
      title: 'Timeline',
      icon: Icons.timeline_rounded,
      color: const Color(0xFF0EA5E9),
      child: list.isEmpty
          ? const Text('Nothing recorded on this day yet.',
              style: TextStyle(color: AppColors.textSecondary))
          : Column(
              children: [
                for (var i = 0; i < list.length; i++)
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SizedBox(
                          width: 64,
                          child: Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(_fmtClock(list[i].createdAt),
                                style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textSecondary)),
                          ),
                        ),
                        Column(
                          children: [
                            Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: AppColors.orange.withValues(alpha: 0.14),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(_icon(list[i].kind),
                                  size: 16, color: AppColors.orange),
                            ),
                            if (i != list.length - 1)
                              Expanded(
                                child: Container(
                                    width: 2, color: AppColors.border),
                              ),
                          ],
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 6, bottom: 16),
                            child: Text(list[i].title,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600)),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text('+${list[i].xp} XP',
                              style: const TextStyle(
                                  color: AppColors.gold,
                                  fontWeight: FontWeight.w700)),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final Widget value;
  const _MiniStat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          value,
          const SizedBox(height: 2),
          Text(label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 11, color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}

class _AlarmCard extends StatelessWidget {
  final DashboardData d;
  final int totalAlarms;
  final int activeAlarms;
  const _AlarmCard(
      {required this.d, required this.totalAlarms, required this.activeAlarms});

  @override
  Widget build(BuildContext context) {
    const big = TextStyle(fontSize: 18, fontWeight: FontWeight.w800);
    final maxMission =
        d.missions.fold<int>(1, (m, e) => e.count > m ? e.count : m);

    String compare = '';
    if (d.avgWake != null && d.prevAvgWake != null) {
      final diff = (d.avgWake! - d.prevAvgWake!).round();
      if (diff.abs() >= 5) {
        compare = diff < 0
            ? '${diff.abs()} min earlier than the previous ${periodWord(d.period)}'
            : '${diff.abs()} min later than the previous ${periodWord(d.period)}';
      }
    }

    return DashCard(
      title: 'Alarms & wake-up',
      icon: Icons.alarm_rounded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _MiniStat(
                  label: 'Average',
                  value: Text(
                      d.avgWake == null ? '--' : _fmtMinutes(d.avgWake!),
                      style: big)),
              _MiniStat(
                  label: 'Earliest',
                  value: Text(
                      d.earliest == null ? '--' : _fmtMinutes(d.earliest!),
                      style: big)),
              _MiniStat(
                  label: 'Latest',
                  value: Text(d.latest == null ? '--' : _fmtMinutes(d.latest!),
                      style: big)),
            ],
          ),
          if (compare.isNotEmpty) ...[
            const SizedBox(height: 10),
            Center(
              child: Text(compare,
                  style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary)),
            ),
          ],
          const SizedBox(height: 18),
          const Text('Missions completed',
              style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          if (d.missions.isEmpty)
            const Text('No alarm missions completed in this period yet.',
                style: TextStyle(color: AppColors.textSecondary))
          else
            for (final m in d.missions)
              LabeledBar(
                label: m.name,
                value: m.count / maxMission,
                trailing: '${m.count}',
                color: _missionColor(m.name),
              ),
          const SizedBox(height: 4),
          Text('$totalAlarms alarms set · $activeAlarms active',
              style: const TextStyle(
                  fontSize: 12, color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}

class _HabitsCard extends StatelessWidget {
  final DashboardData d;
  const _HabitsCard({required this.d});

  @override
  Widget build(BuildContext context) {
    return DashCard(
      title: 'Habits',
      icon: Icons.checklist_rounded,
      color: _green,
      trailing: Text('${d.habitChecks} check-ins',
          style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.textSecondary)),
      child: d.habits.isEmpty
          ? const Text('No habits yet. Add some in the Routine tab.',
              style: TextStyle(color: AppColors.textSecondary))
          : Column(
              children: [
                for (final h in d.habits)
                  LabeledBar(
                    icon: habitIcon(h.habit.icon),
                    label: h.habit.name,
                    value: h.rate,
                    color: _green,
                    trailing: h.possible == 0
                        ? 'New'
                        : '${(h.rate * 100).round()}%  ·  ${h.done}/${h.possible}',
                  ),
              ],
            ),
    );
  }
}

class _FitnessCard extends StatelessWidget {
  final DashboardData d;
  const _FitnessCard({required this.d});

  @override
  Widget build(BuildContext context) {
    const big = TextStyle(fontSize: 20, fontWeight: FontWeight.w800);
    final gymAlarms = d.missions
        .where((m) => m.name == AlarmCategory.fitness.title)
        .fold<int>(0, (s, m) => s + m.count);
    final maxReps =
        d.exercises.fold<int>(1, (m, e) => e.count > m ? e.count : m);

    return DashCard(
      title: 'Fitness',
      icon: Icons.fitness_center_rounded,
      color: const Color(0xFFEF4444),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _MiniStat(
                  label: 'Workouts',
                  value: CountUp(value: d.workouts, style: big)),
              _MiniStat(
                  label: 'Total reps',
                  value: CountUp(value: d.reps, style: big)),
              _MiniStat(
                  label: 'Gym alarms',
                  value: CountUp(value: gymAlarms, style: big)),
            ],
          ),
          const SizedBox(height: 18),
          if (d.exercises.isEmpty)
            const Text(
                'No quick workouts in this period. Try one from Routine, Fitness.',
                style: TextStyle(color: AppColors.textSecondary))
          else
            for (final e in d.exercises)
              LabeledBar(
                label: e.name,
                value: e.count / maxReps,
                color: const Color(0xFFEF4444),
                trailing: '${e.count} reps · ${e.extra}x',
              ),
        ],
      ),
    );
  }
}

class _PrayerCard extends StatelessWidget {
  final DashboardData d;
  const _PrayerCard({required this.d});

  static const _names = {
    'fajr': 'Fajr',
    'dhuhr': 'Dhuhr',
    'asr': 'Asr',
    'maghrib': 'Maghrib',
    'isha': 'Isha',
  };

  @override
  Widget build(BuildContext context) {
    final p = d.prayer;
    return DashCard(
      title: 'Prayers',
      icon: Icons.mosque_rounded,
      color: _green,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          ProgressRing(
            progress: p.rate,
            size: 92,
            stroke: 9,
            colors: const [_green, Color(0xFF4ADE80)],
            child: CountUp(
              value: (p.rate * 100).round(),
              suffix: '%',
              style:
                  const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              children: [
                for (final e in _names.entries)
                  LabeledBar(
                    label: e.value,
                    value: d.elapsed == 0
                        ? 0
                        : (p.perPrayer[e.key] ?? 0) / d.elapsed,
                    color: _green,
                    trailing: '${p.perPrayer[e.key] ?? 0}/${d.elapsed}',
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}