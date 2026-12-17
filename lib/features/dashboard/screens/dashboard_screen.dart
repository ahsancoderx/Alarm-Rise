import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/l10n_ext.dart';
import '../../../core/utils/rewards_logic.dart';
import '../../../data/database/app_database.dart';
import '../../../data/database/database_provider.dart';
import '../../../data/models/alarm_category.dart';

import '../../premium/cloud_sync.dart';
import '../../premium/premium_providers.dart';
import '../../premium/premium_screen.dart';
import '../../premium/premium_widgets.dart';
import '../../rewards/providers/rewards_providers.dart';
import '../../routine/providers/habit_providers.dart';
import '../../routine/widgets/habit_icons.dart';

import '../demo_data.dart';
import '../logic/dashboard_logic.dart';
import '../providers/dashboard_providers.dart';
import '../widgets/dashboard_guide.dart';
import '../widgets/dashboard_widgets.dart';

const _green = Color(0xFF16A34A);
const _red = Color(0xFFEF4444);

TabItem _tabItem(AppL10n l, String id, {bool pro = false}) {
  switch (id) {
    case 'alarms':
      return TabItem(l.tabAlarms, Icons.alarm_rounded, AppColors.orange,
          pro: pro);
    case 'habits':
      return TabItem(l.tabHabits, Icons.checklist_rounded, _green, pro: pro);
    case 'fitness':
      return TabItem(l.tabFitness, Icons.fitness_center_rounded, _red,
          pro: pro);
    case 'prayers':
      return TabItem(l.tabPrayers, Icons.mosque_rounded, _green, pro: pro);
    default:
      return TabItem(
          l.tabOverview, Icons.dashboard_rounded, AppColors.orange,
          pro: pro);
  }
}

/// Ye tabs sirf premium ke liye hain.
const _proTabs = {'habits', 'fitness', 'prayers'};

String _fmtMinutes(AppL10n l, num m) {
  final total = m.round();
  final h24 = (total ~/ 60) % 24;
  final h = h24 % 12 == 0 ? 12 : h24 % 12;
  final min = (total % 60).toString().padLeft(2, '0');
  return '$h:$min ${h24 < 12 ? l.am : l.pm}';
}

String _fmtClock(AppL10n l, DateTime t) =>
    _fmtMinutes(l, t.hour * 60 + t.minute);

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
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeGuide());
  }

  Future<void> _maybeGuide() async {
    final db = ref.read(databaseProvider);
    final s = await db.getSettings();
    if (!mounted || s['dash_guide_seen'] == '1') return;
    await db.setSetting('dash_guide_seen', '1');
    if (mounted) _showGuide();
  }

  void _showGuide() =>
      showDashboardGuide(context, onPremium: () => openPremium(context));

  void _setPeriod(DashPeriod p) => setState(() {
        _period = p;
        _anchor = null;
        _selected = null;
      });

  void _shift(DateTime anchor, int dir, DashPeriod period) => setState(() {
        _anchor = shiftAnchor(period, anchor, dir);
        _selected = null;
      });

  Future<void> _cloudTap(bool premium) async {
    if (!premium) {
      openPremium(context);
      return;
    }
    await ref.read(cloudSyncProvider.notifier).sync(full: true);
    if (!mounted) return;
    final l = context.l10n;
    final msg = switch (ref.read(cloudSyncProvider).status) {
      SyncStatus.done => l.backupDone,
      SyncStatus.needsSignIn => l.backupSignIn,
      SyncStatus.error => l.backupFailed,
      _ => null,
    };
    if (msg != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(msg)));
    }
  }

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
    final l = context.l10n;
    final todayKey = ref.watch(todayKeyProvider);
    final today = DateTime.parse(todayKey);
    final stats = ref.watch(statsProvider);
    final events = ref.watch(xpEventsProvider).value ?? const <XpEventRow>[];
    final habits = ref.watch(habitViewsProvider);
    final allPrayers =
        ref.watch(prayerLogsAllProvider).value ?? const <PrayerLogRow>[];
    final premium = ref.watch(isPremiumProvider);
    final sync = ref.watch(cloudSyncProvider);
    final anchor = _anchor ?? today;

    // Premium khatam ho jaye to Month se wapas Week par.
    final period = (!premium && _period == DashPeriod.month)
        ? DashPeriod.week
        : _period;

    final d = buildDashboard(
      l: l,
      events: events,
      habits: habits,
      prayers: allPrayers,
      period: period,
      anchor: anchor,
      today: today,
      streak: stats.streak,
    );
    final label = rangeLabel(l, period, d.range, today);
    final canNext = d.range.end.isBefore(today);

    final ids = [
      'overview',
      'alarms',
      'habits',
      'fitness',
      if (allPrayers.isNotEmpty) 'prayers',
    ];
    final tabIndex = _tab.clamp(0, ids.length - 1);
    final id = ids[tabIndex];

    var i = 0;
    Widget r(Widget w) => Reveal(index: i++, child: w);

    Widget gate(String title, String sub, Widget w) => PremiumGate(
          locked: !premium,
          title: title,
          subtitle: sub,
          onUnlock: () => openPremium(context),
          child: w,
        );

    final List<Widget> items;
    switch (id) {
      case 'alarms':
        items = [r(_AlarmCard(d: d))];
        break;
      case 'habits':
        items = [
          r(gate(l.gateHabitsTitle, l.gateHabitsSub, _HabitsCard(d: d)))
        ];
        break;
      case 'fitness':
        items = [
          r(gate(l.gateFitnessTitle, l.gateFitnessSub, _FitnessCard(d: d)))
        ];
        break;
      case 'prayers':
        items = [
          r(gate(l.gatePrayersTitle, l.gatePrayersSub, _PrayerCard(d: d)))
        ];
        break;
      default:
        items = [
          r(_HeroCard(d: d, stats: stats, label: label)),
          r(_KpiGrid(d: d)),
          r(gate(l.gateInsightsTitle, l.gateInsightsSub,
              _InsightsCard(insights: d.insights))),
          if (period == DashPeriod.day)
            r(_TimelineCard(d: d))
          else ...[
            r(_XpChartCard(
              d: d,
              selected: _selected,
              onSelect: (idx) =>
                  setState(() => _selected = _selected == idx ? null : idx),
            )),
            r(gate(l.gateActivityTitle, l.gateActivitySub,
                _CalendarCard(
                  d: d,
                  todayKey: todayKey,
                  onTap: (p) => setState(() {
                    _period = DashPeriod.day;
                    _anchor = p.date;
                    _selected = null;
                  }),
                ))),
          ],
        ];
    }

    return Scaffold(
      appBar: AppBar(
        title: GestureDetector(
          onLongPress: kDebugMode ? _demoMenu : null,
          child: Text(l.dashboardTitle),
        ),
        actions: [
          IconButton(
            tooltip: l.guide,
            icon: const Icon(Icons.help_outline_rounded),
            onPressed: _showGuide,
          ),
          _CloudAction(
            premium: premium,
            sync: sync,
            onTap: () => _cloudTap(premium),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
            child: Column(
              children: [
                PeriodSelector(
                  value: period,
                  onChanged: _setPeriod,
                  locked: premium ? const {} : const {DashPeriod.month},
                  onLockedTap: () => openPremium(context),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    _NavArrow(
                      icon: Icons.chevron_left_rounded,
                      onPressed: () => _shift(anchor, -1, period),
                    ),
                    Expanded(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 280),
                        transitionBuilder: (child, anim) => FadeTransition(
                          opacity: anim,
                          child: SlideTransition(
                            position: Tween<Offset>(
                                    begin: const Offset(0, 0.25),
                                    end: Offset.zero)
                                .animate(anim),
                            child: child,
                          ),
                        ),
                        child: Text(
                          label,
                          key: ValueKey(label),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w800),
                        ),
                      ),
                    ),
                    _NavArrow(
                      icon: Icons.chevron_right_rounded,
                      onPressed:
                          canNext ? () => _shift(anchor, 1, period) : null,
                    ),
                  ],
                ),
                SectionTabs(
                  items: [
                    for (final k in ids)
                      _tabItem(l, k, pro: !premium && _proTabs.contains(k)),
                  ],
                  selected: tabIndex,
                  onChanged: (v) => setState(() {
                    _tab = v;
                    _selected = null;
                  }),
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              switchInCurve: Curves.easeOutCubic,
              transitionBuilder: (child, anim) => FadeTransition(
                opacity: anim,
                child: SlideTransition(
                  position: Tween<Offset>(
                          begin: const Offset(0.04, 0), end: Offset.zero)
                      .animate(anim),
                  child: child,
                ),
              ),
              child: ListView(
                key: ValueKey(
                    '$id-${period.name}-${d.range.startKey}-$premium'),
                physics: const BouncingScrollPhysics(
                    parent: AlwaysScrollableScrollPhysics()),
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 40),
                children: [
                  for (final w in items)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: w,
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------- Chhote helpers ----------------

class _NavArrow extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  const _NavArrow({required this.icon, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 200),
      opacity: onPressed == null ? 0.3 : 1,
      child: IconButton(
        onPressed: onPressed,
        style: IconButton.styleFrom(
          backgroundColor: AppColors.card,
          side: const BorderSide(color: AppColors.border),
        ),
        icon: Icon(icon),
      ),
    );
  }
}

// ---------------- Cloud button ----------------

class _CloudAction extends StatelessWidget {
  final bool premium;
  final CloudSyncState sync;
  final VoidCallback onTap;
  const _CloudAction(
      {required this.premium, required this.sync, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final Widget icon = !premium
        ? const Icon(Icons.cloud_upload_outlined)
        : switch (sync.status) {
            SyncStatus.syncing => const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2.2)),
            SyncStatus.done =>
              const Icon(Icons.cloud_done_rounded, color: _green),
            SyncStatus.error ||
            SyncStatus.needsSignIn =>
              const Icon(Icons.cloud_off_rounded, color: AppColors.orange),
            _ => const Icon(Icons.cloud_upload_rounded),
          };

    return IconButton(
      tooltip: context.l10n.cloudBackup,
      onPressed: onTap,
      icon: Stack(
        clipBehavior: Clip.none,
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            transitionBuilder: (child, anim) =>
                ScaleTransition(scale: anim, child: child),
            child: KeyedSubtree(
              key: ValueKey(premium ? sync.status : 'free'),
              child: icon,
            ),
          ),
          if (!premium)
            const PositionedDirectional(
              end: -12,
              top: -9,
              child: PremiumBadge(small: true),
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
    final l = context.l10n;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          colors: [AppColors.navy, Color(0xFF1B2B66)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.navy.withValues(alpha: 0.28),
            blurRadius: 26,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Stack(
          children: [
            const Positioned.fill(child: FloatingOrbs()),
            Padding(
              padding: const EdgeInsets.all(20),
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
                          d.period == DashPeriod.day
                              ? l.heroAlarm
                              : l.heroWakeups,
                          style: const TextStyle(
                              color: Colors.white60, fontSize: 11),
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
                            Flexible(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: AlignmentDirectional.centerStart,
                                child: CountUp(
                                  value: d.xp,
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 34,
                                      fontWeight: FontWeight.w800,
                                      height: 1.1),
                                ),
                              ),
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
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Pulse(
                                amount: 0.2,
                                duration: Duration(milliseconds: 900),
                                child: Icon(
                                    Icons.local_fire_department_rounded,
                                    color: AppColors.orange,
                                    size: 18),
                              ),
                              const SizedBox(width: 5),
                              Flexible(
                                child: Text(
                                  l.streakBest(stats.streak, stats.bestStreak),
                                  style: const TextStyle(
                                      color: Colors.white70, fontSize: 12),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _KpiGrid extends StatelessWidget {
  final DashboardData d;
  const _KpiGrid({required this.d});

  List<int>? _spark(int Function(DayPoint) f) =>
      d.points.length < 2 ? null : [for (final p in d.points) f(p)];

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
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
                label: l.kpiAlarmsDone,
                spark: _spark((p) => p.alarms),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _KpiTile(
                icon: Icons.check_circle_rounded,
                color: _green,
                value: d.habitChecks,
                prev: d.prevHabitChecks,
                label: l.kpiHabitCheckIns,
                spark: _spark((p) => p.habits),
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
                color: _red,
                value: d.workouts,
                prev: d.prevWorkouts,
                label: l.kpiWorkouts,
                sub: l.repsCount(fmtNum(d.reps)),
                spark: _spark((p) => p.workouts),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _KpiTile(
                icon: Icons.monetization_on_rounded,
                color: AppColors.gold,
                value: d.coins,
                prev: d.prevCoins,
                label: l.kpiCoins,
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
  final List<int>? spark;

  const _KpiTile({
    required this.icon,
    required this.color,
    required this.value,
    required this.prev,
    required this.label,
    this.sub,
    this.spark,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              color.withValues(alpha: 0.12),
              color.withValues(alpha: 0),
            ],
          ),
        ),
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        color.withValues(alpha: 0.28),
                        color.withValues(alpha: 0.10),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(icon, color: color, size: 22),
                ),
                const Spacer(),
                DeltaChip(cur: value, prev: prev),
              ],
            ),
            const SizedBox(height: 12),
            CountUp(
              value: value,
              style:
                  const TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
            ),
            Text(label,
                style: const TextStyle(
                    color: AppColors.textSecondary, fontSize: 13)),
            if (sub != null)
              Text(sub!,
                  style: const TextStyle(
                      color: AppColors.textSecondary, fontSize: 11)),
            if (spark != null) ...[
              const SizedBox(height: 10),
              MiniSpark(values: spark!, color: color),
            ],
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
      title: context.l10n.insightsTitle,
      icon: Icons.auto_awesome_rounded,
      color: const Color(0xFF8B5CF6),
      trailing: const PremiumBadge(small: true),
      child: Column(
        children: [
          for (var k = 0; k < insights.length; k++)
            Reveal(
              index: k + 1,
              child: Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.orange.withValues(alpha: 0.07),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: AppColors.orange.withValues(alpha: 0.16),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(insights[k].icon,
                          size: 17, color: AppColors.orange),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(insights[k].text,
                          style:
                              const TextStyle(fontSize: 14, height: 1.35)),
                    ),
                  ],
                ),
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
    final l = context.l10n;
    final sel = selected;
    final info = sel == null
        ? null
        : '${l.dateLine(weekdayShortOf(l, d.points[sel].date), d.points[sel].date.day, monthShortOf(l, d.points[sel].date))}'
            ' · ${l.xpAmount(fmtNum(d.points[sel].xp))}';

    return DashCard(
      title: l.xpPerDay,
      icon: Icons.bar_chart_rounded,
      color: AppColors.gold,
      trailing: AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        transitionBuilder: (child, anim) => FadeTransition(
          opacity: anim,
          child: ScaleTransition(scale: anim, child: child),
        ),
        child: info == null
            ? const SizedBox.shrink(key: ValueKey('none'))
            : Container(
                key: ValueKey(info),
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.orange.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  info,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.orange,
                  ),
                ),
              ),
      ),
      child: BarChart(points: d.points, selected: sel, onSelect: onSelect),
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
      title: context.l10n.activityTitle,
      icon: Icons.calendar_month_rounded,
      color: const Color(0xFF0EA5E9),
      trailing: const PremiumBadge(small: true),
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
    final l = context.l10n;
    final list = d.events;
    return DashCard(
      title: l.timelineTitle,
      icon: Icons.timeline_rounded,
      color: const Color(0xFF0EA5E9),
      child: list.isEmpty
          ? EmptyState(
              icon: Icons.timeline_rounded,
              color: const Color(0xFF0EA5E9),
              text: l.nothingRecorded,
            )
          : Column(
              children: [
                for (var i = 0; i < list.length; i++)
                  Reveal(
                    index: i,
                    child: IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SizedBox(
                            width: 64,
                            child: Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(_fmtClock(l, list[i].createdAt),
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
                                  color:
                                      AppColors.orange.withValues(alpha: 0.14),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                      color: AppColors.orange
                                          .withValues(alpha: 0.3)),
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
                              padding:
                                  const EdgeInsets.only(top: 6, bottom: 16),
                              child: Text(
                                  list[i].kind == 'alarm'
                                      ? localizedCategoryByEnglishTitle(
                                          l, list[i].title)
                                      : list[i].title,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600)),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: AppColors.gold.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(l.xpPlus(list[i].xp),
                                  style: const TextStyle(
                                      color: AppColors.gold,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final Widget value;
  const _MiniStat({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: StatTile(icon: icon, color: color, label: label, value: value),
    );
  }
}

class _AlarmCard extends StatelessWidget {
  final DashboardData d;
  const _AlarmCard({required this.d});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    const big = TextStyle(fontSize: 17, fontWeight: FontWeight.w800);
    final maxMission =
        d.missions.fold<int>(1, (m, e) => e.count > m ? e.count : m);
    final hasWake = d.avgWake != null && d.earliest != null && d.latest != null;

    return DashCard(
      title: l.alarmsWakeup,
      icon: Icons.alarm_rounded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _MiniStat(
                  icon: Icons.schedule_rounded,
                  color: AppColors.orange,
                  label: l.average,
                  value: Text(
                      d.avgWake == null ? '--' : _fmtMinutes(l, d.avgWake!),
                      style: big)),
              const SizedBox(width: 8),
              _MiniStat(
                  icon: Icons.wb_twilight_rounded,
                  color: AppColors.gold,
                  label: l.earliest,
                  value: Text(
                      d.earliest == null ? '--' : _fmtMinutes(l, d.earliest!),
                      style: big)),
              const SizedBox(width: 8),
              _MiniStat(
                  icon: Icons.bedtime_rounded,
                  color: const Color(0xFF8B5CF6),
                  label: l.latest,
                  value: Text(
                      d.latest == null ? '--' : _fmtMinutes(l, d.latest!),
                      style: big)),
            ],
          ),
          if (hasWake) ...[
            const SizedBox(height: 18),
            WakeTimeline(
              avg: d.avgWake!,
              earliest: d.earliest!,
              latest: d.latest!,
              fmt: (m) => _fmtMinutes(l, m),
            ),
          ],
          const SizedBox(height: 14),
          Row(
            children: [
              const Icon(Icons.flag_rounded,
                  size: 18, color: AppColors.orange),
              const SizedBox(width: 6),
              Text(l.missionsCompleted,
                  style: const TextStyle(
                      fontWeight: FontWeight.w800, fontSize: 15)),
            ],
          ),
          const SizedBox(height: 12),
          if (d.missions.isEmpty)
            EmptyState(
              icon: Icons.alarm_off_rounded,
              color: AppColors.orange,
              text: l.noMissionsYet,
            )
          else
            for (var k = 0; k < d.missions.length; k++)
              LabeledBar(
                index: k,
                rank: k + 1,
                label:
                    localizedCategoryByEnglishTitle(l, d.missions[k].name),
                value: d.missions[k].count / maxMission,
                trailing: '${d.missions[k].count}',
                color: _missionColor(d.missions[k].name),
              ),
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
    final l = context.l10n;
    return DashCard(
      title: l.habitsTitle,
      icon: Icons.checklist_rounded,
      color: _green,
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: _green.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(l.checkInsCount(d.habitChecks),
            style: const TextStyle(
                fontSize: 12, fontWeight: FontWeight.w700, color: _green)),
      ),
      child: d.habits.isEmpty
          ? EmptyState(
              icon: Icons.checklist_rounded,
              color: _green,
              text: l.noHabitsYet,
            )
          : Column(
              children: [
                for (var k = 0; k < d.habits.length; k++)
                  LabeledBar(
                    index: k,
                    icon: habitIcon(d.habits[k].habit.icon),
                    label: localizedHabitName(
                        l, d.habits[k].habit.icon, d.habits[k].habit.name),
                    value: d.habits[k].rate,
                    color: _green,
                    trailing: d.habits[k].possible == 0
                        ? l.labelNew
                        : '${(d.habits[k].rate * 100).round()}%  ·  ${d.habits[k].done}/${d.habits[k].possible}',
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
    final l = context.l10n;
    const big = TextStyle(fontSize: 20, fontWeight: FontWeight.w800);
    final gymAlarms = d.missions
        .where((m) => m.name == AlarmCategory.fitness.title)
        .fold<int>(0, (s, m) => s + m.count);
    final maxReps =
        d.exercises.fold<int>(1, (m, e) => e.count > m ? e.count : m);

    return DashCard(
      title: l.fitnessTitle,
      icon: Icons.fitness_center_rounded,
      color: _red,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Bara reps banner
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  _red.withValues(alpha: 0.20),
                  _red.withValues(alpha: 0.05),
                ],
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: _red.withValues(alpha: 0.2)),
            ),
            child: Row(
              children: [
                Pulse(
                  amount: 0.1,
                  child: Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: _red,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: _red.withValues(alpha: 0.4),
                          blurRadius: 14,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: const Icon(Icons.fitness_center_rounded,
                        color: Colors.white, size: 26),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CountUp(
                        value: d.reps,
                        style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w800,
                            color: _red,
                            height: 1.1),
                      ),
                      Text(l.totalReps,
                          style: const TextStyle(
                              color: AppColors.textSecondary, fontSize: 13)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _MiniStat(
                  icon: Icons.local_fire_department_rounded,
                  color: _red,
                  label: l.kpiWorkouts,
                  value: CountUp(value: d.workouts, style: big)),
              const SizedBox(width: 8),
              _MiniStat(
                  icon: Icons.alarm_rounded,
                  color: AppColors.orange,
                  label: l.gymAlarms,
                  value: CountUp(value: gymAlarms, style: big)),
            ],
          ),
          const SizedBox(height: 18),
          if (d.exercises.isEmpty)
            EmptyState(
              icon: Icons.fitness_center_rounded,
              color: _red,
              text: l.noWorkoutsYet,
            )
          else
            for (var k = 0; k < d.exercises.length; k++)
              LabeledBar(
                index: k,
                rank: k + 1,
                label: localizedExerciseByEnglishTitle(
                    l, d.exercises[k].name),
                value: d.exercises[k].count / maxReps,
                color: _red,
                trailing:
                    l.repsSessions(d.exercises[k].count, d.exercises[k].extra),
              ),
        ],
      ),
    );
  }
}

class _PrayerCard extends StatelessWidget {
  final DashboardData d;
  const _PrayerCard({required this.d});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final names = {
      'fajr': l.prayerFajr,
      'dhuhr': l.prayerDhuhr,
      'asr': l.prayerAsr,
      'maghrib': l.prayerMaghrib,
      'isha': l.prayerIsha,
    };
    final p = d.prayer;
    final entries = names.entries.toList();
    return DashCard(
      title: l.prayersTitle,
      icon: Icons.mosque_rounded,
      color: _green,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          ProgressRing(
            progress: p.rate,
            size: 96,
            stroke: 10,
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
                for (var k = 0; k < entries.length; k++)
                  LabeledBar(
                    index: k,
                    label: entries[k].value,
                    value: d.elapsed == 0
                        ? 0
                        : (p.perPrayer[entries[k].key] ?? 0) / d.elapsed,
                    color: _green,
                    trailing:
                        '${p.perPrayer[entries[k].key] ?? 0}/${d.elapsed}',
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}