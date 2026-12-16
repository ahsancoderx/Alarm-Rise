import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/services/alarm_scheduler.dart';
import '../../../core/utils/l10n_ext.dart';
import '../../../core/utils/rewards_logic.dart';
import '../../../core/widgets/language_picker.dart';
import '../../../data/models/alarm.dart';
import '../../alarms/providers/alarms_provider.dart';
import '../../auth/services/auth_service.dart';
import '../../premium/premium_providers.dart';
import '../../premium/premium_screen.dart';
import '../../rewards/providers/rewards_providers.dart';
import '../../routine/providers/habit_providers.dart';
import '../../routine/widgets/habit_icons.dart';
import '../providers/clock_provider.dart';
import '../../prayer/providers/prayer_providers.dart';
import '../../prayer/widgets/next_prayer_card.dart';
import '../../prayer/widgets/prayer_alarm_sync.dart';
import '../../dashboard/widgets/dashboard_entry_card.dart';
import '../../dashboard/widgets/dashboard_widgets.dart' show Reveal;

// ───────────────────────── Helpers ─────────────────────────

String _greeting(AppL10n l, int hour) {
  if (hour < 5) return l.greetingNight;
  if (hour < 12) return l.greetingMorning;
  if (hour < 17) return l.greetingAfternoon;
  if (hour < 21) return l.greetingEvening;
  return l.greetingNight;
}

String _countdown(AppL10n l, Duration d) {
  final days = d.inDays;
  final hours = d.inHours % 24;
  final minutes = d.inMinutes % 60;
  if (days > 0) return l.countdownDaysHours(days, hours);
  if (hours > 0) return l.countdownHoursMinutes(hours, minutes);
  if (minutes > 0) return l.countdownMinutes(minutes);
  return l.countdownLessMinute;
}

bool _reduceMotion(BuildContext c) => MediaQuery.of(c).disableAnimations;

/// Dark/light dono mein sahi dikhne wala secondary text color.
Color _muted(BuildContext c) =>
    Theme.of(c).colorScheme.onSurface.withValues(alpha: 0.6);

/// Progress tracks (rings / bars) ka color.
Color _track(BuildContext c) =>
    Theme.of(c).colorScheme.onSurface.withValues(alpha: 0.10);

/// Number ko 0 se target tak ginta hua dikhata hai.
class _CountUp extends StatelessWidget {
  final int value;
  final TextStyle? style;
  final String Function(int)? format;
  const _CountUp(this.value, {this.style, this.format});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value.toDouble()),
      duration: _reduceMotion(context)
          ? Duration.zero
          : const Duration(milliseconds: 900),
      curve: Curves.easeOutCubic,
      builder: (_, v, __) {
        final n = v.round();
        return Text(format != null ? format!(n) : '$n', style: style);
      },
    );
  }
}

/// Press karne par halka sa dab jata hai (game/fitness feel).
class _Tap extends StatefulWidget {
  final VoidCallback onTap;
  final Widget child;
  const _Tap({required this.onTap, required this.child});

  @override
  State<_Tap> createState() => _TapState();
}

class _TapState extends State<_Tap> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _down = true),
      onTapCancel: () => setState(() => _down = false),
      onTapUp: (_) => setState(() => _down = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _down ? 0.96 : 1,
        duration: const Duration(milliseconds: 120),
        child: widget.child,
      ),
    );
  }
}

// ───────────────────────── Screen ─────────────────────────

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Purchase listener shuru rakhta hai (pending purchases pakarne ke liye)
    ref.read(purchaseProvider);

    final l = context.l10n;
    final now = ref.watch(clockProvider).value ?? DateTime.now();
    final alarms = ref.watch(alarmsProvider);
    final stats = ref.watch(statsProvider);
    final habits = ref.watch(habitViewsProvider);
    final today = ref.watch(todayKeyProvider);
    final prayersDone = ref.watch(prayersDoneTodayProvider);
    final user = ref.watch(authStateProvider).value;
    final premium = ref.watch(isPremiumProvider);

    Alarm? next;
    DateTime? nextTime;
    for (final a in alarms.where((a) => a.enabled)) {
      final t = AlarmScheduler.nextOccurrence(a, now);
      if (t != null && (nextTime == null || t.isBefore(nextTime))) {
        next = a;
        nextTime = t;
      }
    }

    final loc = Localizations.localeOf(context).toString();
    final date = l.dateLine(
      DateFormat.EEEE(loc).format(now),
      now.day,
      DateFormat.MMMM(loc).format(now),
    );
    final firstName = user?.displayName?.trim().split(' ').first;

    final questsTotal = 2 + habits.length;
    final questsDone = (stats.alarmToday ? 1 : 0) +
        (prayersDone >= 5 ? 1 : 0) +
        habits.where((x) => x.doneOn(today)).length;

    var i = 0;
    Widget r(Widget w) => Reveal(index: i++, child: w);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
          children: [
            const PrayerAlarmSync(),
            r(_Header(
              greeting: _greeting(l, now.hour),
              name: (firstName == null || firstName.isEmpty) ? null : firstName,
              photoUrl: user?.photoURL,
              date: date,
              premium: premium,
              onAvatar: () => context.go('/profile'), // route alag ho to badal dein
            )),
            const SizedBox(height: 22),
            r(_ClockHeroCard(
              now: now,
              alarm: next,
              remaining: nextTime?.difference(now),
              onAdd: () => context.go('/alarms'),
            )),
            if (!premium) ...[
              const SizedBox(height: 14),
              r(_PremiumBanner(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    fullscreenDialog: true,
                    builder: (_) => const PremiumScreen(),
                  ),
                ),
              )),
            ],
            const SizedBox(height: 14),
            r(_ActivityRingsCard(
              questsDone: questsDone,
              questsTotal: questsTotal,
              prayersDone: prayersDone,
              stats: stats,
              onTap: () => context.go('/rewards'),
            )),
            const SizedBox(height: 14),
            r(const NextPrayerCard()),
            const SizedBox(height: 14),
            r(Row(
              children: [
                Expanded(
                  child: _StatCard(
                    icon: Icons.local_fire_department_rounded,
                    value: stats.streak,
                    label: l.dayStreak,
                    color: AppColors.orange,
                    pulse: true,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatCard(
                    icon: Icons.bolt_rounded,
                    value: stats.totalXp,
                    label: l.totalXp,
                    color: AppColors.gold,
                    format: fmtNum,
                  ),
                ),
              ],
            )),
            const SizedBox(height: 12),
            r(_LevelBar(stats: stats, onTap: () => context.go('/rewards'))),
            const SizedBox(height: 12),
            r(const DashboardEntryCard()),
            const SizedBox(height: 28),
            r(_SectionHeader(
              title: l.todaysQuests,
              done: questsDone,
              total: questsTotal,
            )),
            const SizedBox(height: 14),
            _QuestTile(
              icon: Icons.alarm_rounded,
              title: l.questAlarmMission,
              done: stats.alarmToday,
              trailing: stats.alarmToday ? null : '',
              onTap: () => context.go('/alarms'),
            ),
            _QuestTile(
              icon: Icons.mosque_rounded,
              title: l.questPrayAll(prayersDone),
              done: prayersDone >= 5,
              trailing: prayersDone >= 5 ? null : '',
              onTap: () => context.go('/routine'),
            ),
            for (final v in habits)
              _QuestTile(
                icon: habitIcon(v.habit.icon),
                title: localizedHabitName(l, v.habit.icon, v.habit.name),
                done: v.doneOn(today),
                trailing: l.xpPlus(v.habit.xp),
                onTap: () => ref
                    .read(rewardsServiceProvider)
                    .toggleHabit(v.habit, today, !v.doneOn(today)),
              ),
            if (habits.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  l.addHabitsHint,
                  style: TextStyle(color: _muted(context)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ───────────────────────── Header + language ─────────────────────────

class _Header extends StatelessWidget {
  final String greeting;
  final String? name;
  final String? photoUrl;
  final String date;
  final bool premium;
  final VoidCallback onAvatar;

  const _Header({
    required this.greeting,
    required this.name,
    required this.photoUrl,
    required this.date,
    required this.premium,
    required this.onAvatar,
  });

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(date.toUpperCase(),
                  style: TextStyle(
                      color: _muted(context),
                      fontSize: 11,
                      letterSpacing: context.ls(1.3),
                      fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text(
                name == null ? greeting : l.greetingWithName(greeting, name!),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    letterSpacing: context.ls(-0.4)),
              ),
            ],
          ),
        ),
        if (premium)
          Container(
            margin: const EdgeInsetsDirectional.only(end: 10),
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                  colors: [AppColors.gold, AppColors.orange]),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Text('PRO',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    letterSpacing: 0.6,
                    fontWeight: FontWeight.w800)),
          ),
        const LanguageButton(),
        const SizedBox(width: 8),
        GestureDetector(
          onTap: onAvatar,
          child: Container(
            padding: const EdgeInsets.all(2.5),
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient:
                  LinearGradient(colors: [AppColors.gold, AppColors.orange]),
            ),
            child: CircleAvatar(
              radius: 20,
              backgroundColor: Theme.of(context).scaffoldBackgroundColor,
              backgroundImage:
                  photoUrl != null ? NetworkImage(photoUrl!) : null,
              child: photoUrl == null
                  ? (name == null
                      ? const Icon(Icons.person_rounded,
                          color: AppColors.orange)
                      : Text(name![0].toUpperCase(),
                          style: const TextStyle(
                              color: AppColors.orange,
                              fontWeight: FontWeight.w800,
                              fontSize: 17)))
                  : null,
            ),
          ),
        ),
      ],
    );
  }
}

// ───────────────────────── Clock hero (clock-app style) ─────────────────────────

class _Glow extends StatelessWidget {
  final Color color;
  final double size;
  final double alpha;
  const _Glow(this.color, this.size, this.alpha);

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [color.withValues(alpha: alpha), Colors.transparent],
          ),
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  final IconData icon;
  final String text;
  const _Pill({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.white70),
          const SizedBox(width: 5),
          Text(text,
              style: TextStyle(
                  color: Colors.white70,
                  fontSize: 11,
                  letterSpacing: context.ls(0.8),
                  fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class _ClockHeroCard extends StatelessWidget {
  final DateTime now;
  final Alarm? alarm;
  final Duration? remaining;
  final VoidCallback onAdd;

  const _ClockHeroCard({
    required this.now,
    required this.alarm,
    required this.remaining,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final loc = Localizations.localeOf(context).toString();
    final a = alarm;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: const LinearGradient(
          colors: [AppColors.navy, Color(0xFF1B2B66)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
        boxShadow: [
          BoxShadow(
            color: AppColors.navy.withValues(alpha: 0.28),
            blurRadius: 28,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: Stack(
          children: [
            const PositionedDirectional(
                end: -50, top: -50, child: _Glow(AppColors.orange, 200, 0.35)),
            const PositionedDirectional(
                start: -50, bottom: -80, child: _Glow(AppColors.gold, 170, 0.18)),
            Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _Pill(icon: Icons.alarm_rounded, text: l.nextAlarm),
                      const Spacer(),
                      if (a != null && remaining != null)
                        _Pill(
                            icon: Icons.schedule_rounded,
                            text: _countdown(l, remaining!)),
                    ],
                  ),
                  const SizedBox(height: 18),
                  // Analog clock + digital time
                  Row(
                    children: [
                      TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: 1),
                        duration: _reduceMotion(context)
                            ? Duration.zero
                            : const Duration(milliseconds: 900),
                        curve: Curves.easeOutBack,
                        builder: (_, t, __) => Transform.rotate(
                          angle: (1 - t) * -math.pi / 2,
                          child: Opacity(
                            opacity: t.clamp(0.0, 1.0),
                            child: SizedBox.square(
                              dimension: 128,
                              child: CustomPaint(
                                painter: _ClockPainter(now),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 18),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: AlignmentDirectional.centerStart,
                              child: Text(
                                DateFormat.jm(loc).format(now),
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 38,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -1,
                                    height: 1),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              DateFormat.MMMEd(loc).format(now),
                              style: const TextStyle(
                                  color: Colors.white70, fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  // Next alarm panel
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 350),
                    child: Container(
                      key: ValueKey(a?.timeText ?? 'none'),
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                            color: Colors.white.withValues(alpha: 0.08)),
                      ),
                      child: a == null
                          ? Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(l.noAlarmSet,
                                          style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 17,
                                              fontWeight: FontWeight.w800)),
                                      const SizedBox(height: 2),
                                      Text(l.noAlarmSub,
                                          style: const TextStyle(
                                              color: Colors.white70,
                                              fontSize: 12)),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 10),
                                FilledButton.icon(
                                  onPressed: onAdd,
                                  icon: const Icon(Icons.add_rounded),
                                  label: Text(l.createAlarm),
                                ),
                              ],
                            )
                          : Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: a.category.color
                                        .withValues(alpha: 0.3),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Icon(a.category.icon,
                                      size: 20, color: Colors.white),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.end,
                                        children: [
                                          Text(a.timeText,
                                              style: const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 30,
                                                  fontWeight: FontWeight.w800,
                                                  letterSpacing: -0.8,
                                                  height: 1)),
                                          const SizedBox(width: 6),
                                          Text(a.period,
                                              style: const TextStyle(
                                                  color: AppColors.orange,
                                                  fontSize: 15,
                                                  fontWeight:
                                                      FontWeight.w700)),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                          '${a.missionText}  •  ${a.repeatText}',
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                              color: Colors.white70,
                                              fontSize: 12)),
                                    ],
                                  ),
                                ),
                              ],
                            ),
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

/// Analog clock: tick marks, hour/minute hands aur orange second hand.
class _ClockPainter extends CustomPainter {
  final DateTime time;
  _ClockPainter(this.time);

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final radius = size.width / 2;

    // Face
    canvas.drawCircle(
      c,
      radius,
      Paint()..color = Colors.white.withValues(alpha: 0.08),
    );
    canvas.drawCircle(
      c,
      radius - 1,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = Colors.white.withValues(alpha: 0.18),
    );

    // Ticks
    for (var i = 0; i < 12; i++) {
      final angle = i * math.pi / 6;
      final major = i % 3 == 0;
      final outer = radius - 8;
      final inner = outer - (major ? 10 : 5);
      canvas.drawLine(
        c + Offset(math.sin(angle), -math.cos(angle)) * inner,
        c + Offset(math.sin(angle), -math.cos(angle)) * outer,
        Paint()
          ..strokeCap = StrokeCap.round
          ..strokeWidth = major ? 3 : 1.5
          ..color = Colors.white.withValues(alpha: major ? 0.9 : 0.4),
      );
    }

    final sec = time.second + time.millisecond / 1000;
    final min = time.minute + sec / 60;
    final hour = (time.hour % 12) + min / 60;

    void hand(double angle, double length, double width, Color color) {
      canvas.drawLine(
        c,
        c + Offset(math.sin(angle), -math.cos(angle)) * length,
        Paint()
          ..strokeCap = StrokeCap.round
          ..strokeWidth = width
          ..color = color,
      );
    }

    hand(hour * math.pi / 6, radius * 0.48, 5, Colors.white);
    hand(min * math.pi / 30, radius * 0.7, 3.5, Colors.white);
    hand(sec * math.pi / 30, radius * 0.78, 2, AppColors.orange);

    canvas.drawCircle(c, 5, Paint()..color = AppColors.orange);
    canvas.drawCircle(c, 2, Paint()..color = AppColors.navy);
  }

  @override
  bool shouldRepaint(_ClockPainter old) => old.time != time;
}

// ───────────────────────── Activity rings (fitness-app style) ─────────────────────────

class _ActivityRingsCard extends StatelessWidget {
  final int questsDone;
  final int questsTotal;
  final int prayersDone;
  final RewardStats stats;
  final VoidCallback onTap;

  const _ActivityRingsCard({
    required this.questsDone,
    required this.questsTotal,
    required this.prayersDone,
    required this.stats,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final quests = questsTotal == 0 ? 0.0 : questsDone / questsTotal;
    final prayers = (prayersDone / 5).clamp(0.0, 1.0);
    final level = stats.levelProgress.clamp(0.0, 1.0);

    const cQuest = AppColors.orange;
    const cPrayer = AppColors.gold;
    const cLevel = Color(0xFF34C3A0);

    Widget legend(Color c, String title, String value) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(color: c, shape: BoxShape.circle),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: _muted(context), fontSize: 12)),
                    Text(value,
                        style: TextStyle(
                            color: c,
                            fontSize: 16,
                            fontWeight: FontWeight.w800)),
                  ],
                ),
              ),
            ],
          ),
        );

    return _Tap(
      onTap: onTap,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: _reduceMotion(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 1400),
                curve: Curves.easeOutCubic,
                builder: (_, t, __) => SizedBox.square(
                  dimension: 124,
                  child: CustomPaint(
                    painter: _RingsPainter(
                      values: [quests * t, prayers * t, level * t],
                      colors: const [cQuest, cPrayer, cLevel],
                      track: _track(context),
                    ),
                    child: Center(
                      child: Text(
                        '${(quests * 100 * t).round()}%',
                        style: const TextStyle(
                            fontSize: 17, fontWeight: FontWeight.w900),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  children: [
                    legend(cQuest, l.todaysQuests, '$questsDone / $questsTotal'),
                    legend(cPrayer, l.questPrayAll(prayersDone), '$prayersDone / 5'),
                    legend(cLevel, l.levelN(stats.level),
                        '${(level * 100).round()}%'),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 3 concentric rings, bahar se andar: quests, prayers, level.
class _RingsPainter extends CustomPainter {
  final List<double> values;
  final List<Color> colors;
  final Color track;
  _RingsPainter(
      {required this.values, required this.colors, required this.track});

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    const stroke = 12.0;
    const gap = 5.0;

    for (var i = 0; i < values.length; i++) {
      final radius = size.width / 2 - stroke / 2 - i * (stroke + gap);
      final rect = Rect.fromCircle(center: c, radius: radius);

      canvas.drawCircle(
        c,
        radius,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..color = track,
      );

      final v = values[i].clamp(0.0, 1.0);
      if (v <= 0) continue;
      canvas.drawArc(
        rect,
        -math.pi / 2,
        2 * math.pi * v,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = stroke
          ..color = colors[i],
      );
    }
  }

  @override
  bool shouldRepaint(_RingsPainter old) =>
      old.values.toString() != values.toString() || old.track != track;
}

// ───────────────────────── Premium banner ─────────────────────────

class _PremiumBanner extends StatelessWidget {
  final VoidCallback onTap;
  const _PremiumBanner({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return _Tap(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: const LinearGradient(
            colors: [AppColors.gold, AppColors.orange],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.orange.withValues(alpha: 0.3),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            const Icon(Icons.workspace_premium_rounded,
                color: Colors.white, size: 34),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.goPremium,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.w800)),
                  Text(l.premiumBannerSub,
                      style: const TextStyle(
                          color: Colors.white70, fontSize: 12)),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(l.tryIt,
                  style: const TextStyle(
                      color: AppColors.orange, fontWeight: FontWeight.w800)),
            ),
          ],
        ),
      ),
    );
  }
}

// ───────────────────────── Section header / stats / level ─────────────────────────

class _SectionHeader extends StatelessWidget {
  final String title;
  final int done;
  final int total;
  const _SectionHeader(
      {required this.title, required this.done, required this.total});

  @override
  Widget build(BuildContext context) {
    final value = total == 0 ? 0.0 : done / total;
    return Column(
      children: [
        Row(
          children: [
            Text(title,
                style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    letterSpacing: context.ls(-0.2))),
            const Spacer(),
            Text('$done / $total',
                style: const TextStyle(
                    color: AppColors.orange, fontWeight: FontWeight.w800)),
          ],
        ),
        const SizedBox(height: 10),
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: value),
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeOut,
          builder: (_, v, __) => LinearProgressIndicator(
            value: v,
            minHeight: 8,
            borderRadius: BorderRadius.circular(8),
            color: AppColors.orange,
            backgroundColor: _track(context),
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatefulWidget {
  final IconData icon;
  final int value;
  final String label;
  final Color color;
  final bool pulse;
  final String Function(int)? format;

  const _StatCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
    this.pulse = false,
    this.format,
  });

  @override
  State<_StatCard> createState() => _StatCardState();
}

class _StatCardState extends State<_StatCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.pulse && !_reduceMotion(context)) {
      if (!_c.isAnimating) _c.repeat(reverse: true);
    } else {
      _c.stop();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final icon = Icon(widget.icon, color: widget.color, size: 23);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: widget.color.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(13),
              ),
              child: widget.pulse
                  ? AnimatedBuilder(
                      animation: _c,
                      builder: (_, child) => Transform.scale(
                        scale:
                            1 + 0.16 * Curves.easeInOut.transform(_c.value),
                        child: child,
                      ),
                      child: icon,
                    )
                  : icon,
            ),
            const SizedBox(height: 14),
            _CountUp(
              widget.value,
              format: widget.format,
              style: const TextStyle(
                  fontSize: 28, fontWeight: FontWeight.w800, letterSpacing: -0.5),
            ),
            Text(widget.label, style: TextStyle(color: _muted(context))),
          ],
        ),
      ),
    );
  }
}

class _LevelBar extends StatelessWidget {
  final RewardStats stats;
  final VoidCallback onTap;
  const _LevelBar({required this.stats, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return _Tap(
      onTap: onTap,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                      colors: [AppColors.orange, AppColors.gold]),
                ),
                child: Text('${stats.level}',
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 19)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.levelN(stats.level),
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 15)),
                    const SizedBox(height: 7),
                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: stats.levelProgress),
                      duration: _reduceMotion(context)
                          ? Duration.zero
                          : const Duration(milliseconds: 1000),
                      curve: Curves.easeOutCubic,
                      builder: (_, v, __) => LinearProgressIndicator(
                        value: v,
                        minHeight: 7,
                        borderRadius: BorderRadius.circular(8),
                        color: AppColors.orange,
                        backgroundColor: _track(context),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(l.xpToNextLevel(fmtNum(stats.xpToNext)),
                        style: TextStyle(fontSize: 12, color: _muted(context))),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: _muted(context)),
            ],
          ),
        ),
      ),
    );
  }
}

// ───────────────────────── Quest tile ─────────────────────────

class _QuestTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool done;
  final String? trailing; // null = "Done", '' = chevron
  final VoidCallback onTap;

  const _QuestTile({
    required this.icon,
    required this.title,
    required this.done,
    required this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final muted = _muted(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          transitionBuilder: (c, a) => ScaleTransition(
            scale: CurvedAnimation(parent: a, curve: Curves.elasticOut),
            child: c,
          ),
          child: Icon(
            done ? Icons.check_circle_rounded : icon,
            key: ValueKey(done),
            color: done ? AppColors.orange : muted,
          ),
        ),
        title: AnimatedDefaultTextStyle(
          duration: const Duration(milliseconds: 250),
          style: TextStyle(
            color: done ? muted : Theme.of(context).colorScheme.onSurface,
            decoration: done ? TextDecoration.lineThrough : null,
            decorationColor: muted,
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
          child: Text(title),
        ),
        trailing: trailing == null
            ? Text(context.l10n.done,
                style: TextStyle(color: muted, fontWeight: FontWeight.w700))
            : trailing!.isEmpty
                ? const Icon(Icons.chevron_right_rounded)
                : Text(trailing!,
                    style: TextStyle(
                        color: done ? muted : AppColors.gold,
                        fontWeight: FontWeight.w700)),
      ),
    );
  }
}