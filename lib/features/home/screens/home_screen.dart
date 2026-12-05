import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/services/alarm_scheduler.dart';
import '../../../core/utils/rewards_logic.dart';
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

const _weekdays = [
  'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'
];
const _months = [
  'January', 'February', 'March', 'April', 'May', 'June', 'July', 'August',
  'September', 'October', 'November', 'December'
];

String _greeting(int hour) {
  if (hour < 5) return 'Good night';
  if (hour < 12) return 'Good morning';
  if (hour < 17) return 'Good afternoon';
  if (hour < 21) return 'Good evening';
  return 'Good night';
}

String _countdown(Duration d) {
  final days = d.inDays;
  final hours = d.inHours % 24;
  final minutes = d.inMinutes % 60;
  if (days > 0) return 'in ${days}d ${hours}h';
  if (hours > 0) return 'in ${hours}h ${minutes}m';
  if (minutes > 0) return 'in ${minutes}m';
  return 'in less than a minute';
}

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Purchase listener shuru rakhta hai (pending purchases pakarne ke liye)
    ref.read(purchaseProvider);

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

    final date =
        '${_weekdays[now.weekday - 1]}, ${now.day} ${_months[now.month - 1]}';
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
              greeting: _greeting(now.hour),
              name: (firstName == null || firstName.isEmpty) ? null : firstName,
              photoUrl: user?.photoURL,
              date: date,
              premium: premium,
              onAvatar: () => context.go('/profile'), // route alag ho to badal dein
            )),
            const SizedBox(height: 22),
            r(_HeroAlarmCard(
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
            r(const NextPrayerCard()),
            const SizedBox(height: 14),
            r(Row(
              children: [
                Expanded(
                  child: _StatCard(
                    icon: Icons.local_fire_department_rounded,
                    value: '${stats.streak}',
                    label: 'Day streak',
                    color: AppColors.orange,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatCard(
                    icon: Icons.bolt_rounded,
                    value: fmtNum(stats.totalXp),
                    label: 'Total XP',
                    color: AppColors.gold,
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
              title: "Today's quests",
              done: questsDone,
              total: questsTotal,
            )),
            const SizedBox(height: 14),
            _QuestTile(
              icon: Icons.alarm_rounded,
              title: 'Complete your alarm mission',
              done: stats.alarmToday,
              trailing: stats.alarmToday ? null : '',
              onTap: () => context.go('/alarms'),
            ),
            _QuestTile(
              icon: Icons.mosque_rounded,
              title: 'Pray all 5 prayers  ($prayersDone/5)',
              done: prayersDone >= 5,
              trailing: prayersDone >= 5 ? null : '',
              onTap: () => context.go('/routine'),
            ),
            for (final v in habits)
              _QuestTile(
                icon: habitIcon(v.habit.icon),
                title: v.habit.name,
                done: v.doneOn(today),
                trailing: '+${v.habit.xp} XP',
                onTap: () => ref
                    .read(rewardsServiceProvider)
                    .toggleHabit(v.habit, today, !v.doneOn(today)),
              ),
            if (habits.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 4),
                child: Text(
                  'Add habits in the Routine tab.',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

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
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(date.toUpperCase(),
                  style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                      letterSpacing: 1.3,
                      fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text(
                name == null ? greeting : '$greeting, $name',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.4),
              ),
            ],
          ),
        ),
        if (premium)
          Container(
            margin: const EdgeInsets.only(right: 10),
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
              style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 11,
                  letterSpacing: 0.8,
                  fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class _HeroAlarmCard extends StatelessWidget {
  final Alarm? alarm;
  final Duration? remaining;
  final VoidCallback onAdd;

  const _HeroAlarmCard({
    required this.alarm,
    required this.remaining,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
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
            const Positioned(
                right: -50, top: -50, child: _Glow(AppColors.orange, 200, 0.35)),
            const Positioned(
                left: -50, bottom: -80, child: _Glow(AppColors.gold, 170, 0.18)),
            Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const _Pill(icon: Icons.alarm_rounded, text: 'NEXT ALARM'),
                      const Spacer(),
                      if (a != null && remaining != null)
                        _Pill(
                            icon: Icons.schedule_rounded,
                            text: _countdown(remaining!)),
                    ],
                  ),
                  const SizedBox(height: 20),
                  if (a == null) ...[
                    const Text('No alarm set',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.w800)),
                    const SizedBox(height: 4),
                    const Text('Create a mission alarm and rise with purpose.',
                        style: TextStyle(color: Colors.white70)),
                    const SizedBox(height: 18),
                    FilledButton.icon(
                      onPressed: onAdd,
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Create alarm'),
                    ),
                  ] else ...[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(a.timeText,
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 66,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -1.5,
                                height: 1)),
                        const SizedBox(width: 8),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 9),
                          child: Text(a.period,
                              style: const TextStyle(
                                  color: AppColors.orange,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w700)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(7),
                          decoration: BoxDecoration(
                            color: a.category.color.withValues(alpha: 0.3),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(a.category.icon,
                              size: 16, color: Colors.white),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text('${a.missionText}  •  ${a.repeatText}',
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: Colors.white70)),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PremiumBanner extends StatelessWidget {
  final VoidCallback onTap;
  const _PremiumBanner({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Ink(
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
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Go Premium',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w800)),
                    Text('Tones, missions and insights',
                        style: TextStyle(color: Colors.white70, fontSize: 12)),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text('Try',
                    style: TextStyle(
                        color: AppColors.orange, fontWeight: FontWeight.w800)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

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
                style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.2)),
            const Spacer(),
            Text('$done / $total',
                style: const TextStyle(
                    color: AppColors.orange, fontWeight: FontWeight.w800)),
          ],
        ),
        const SizedBox(height: 10),
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: value),
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeOut,
          builder: (_, v, _) => LinearProgressIndicator(
            value: v,
            minHeight: 8,
            borderRadius: BorderRadius.circular(8),
            color: AppColors.orange,
            backgroundColor: AppColors.border,
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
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
                color: color.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(icon, color: color, size: 23),
            ),
            const SizedBox(height: 14),
            Text(value,
                style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5)),
            Text(label, style: const TextStyle(color: AppColors.textSecondary)),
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
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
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
                    Text('Level ${stats.level}',
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 15)),
                    const SizedBox(height: 7),
                    LinearProgressIndicator(
                      value: stats.levelProgress,
                      minHeight: 7,
                      borderRadius: BorderRadius.circular(8),
                      color: AppColors.orange,
                      backgroundColor: AppColors.border,
                    ),
                    const SizedBox(height: 5),
                    Text('${fmtNum(stats.xpToNext)} XP to next level',
                        style: const TextStyle(
                            fontSize: 12, color: AppColors.textSecondary)),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded,
                  color: AppColors.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}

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
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: Icon(
            done ? Icons.check_circle_rounded : icon,
            key: ValueKey(done),
            color: done ? AppColors.orange : AppColors.textSecondary,
          ),
        ),
        title: Text(
          title,
          style: TextStyle(
            color: done ? AppColors.textSecondary : null,
            decoration: done ? TextDecoration.lineThrough : null,
            fontWeight: FontWeight.w600,
          ),
        ),
        trailing: trailing == null
            ? const Text('Done',
                style: TextStyle(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w700))
            : trailing!.isEmpty
                ? const Icon(Icons.chevron_right_rounded)
                : Text(trailing!,
                    style: TextStyle(
                        color: done ? AppColors.textSecondary : AppColors.gold,
                        fontWeight: FontWeight.w700)),
      ),
    );
  }
}