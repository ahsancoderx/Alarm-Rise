import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/rewards_logic.dart';
// l10n helper file ka path apne project ke mutabiq rakhein.
import '../../../core/utils/l10n_ext.dart';
import '../providers/rewards_providers.dart';

// ───────────────────────── Theme (orange, light + dark) ─────────────────────────
const _orangeLight = Color(0xFFFFA24C);
const _orangeDeep = Color(0xFFFF5E1A);

const _orangeGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [_orangeLight, _orangeDeep],
);

/// Theme-aware palette. Dark ho to dark colors, light ho to light colors.
/// Brightness `Theme.of(context)` se aati hai (MaterialApp ke themeMode ke mutabiq).
class _P {
  final bool dark;
  const _P._(this.dark);

  static _P of(BuildContext c) =>
      _P._(Theme.of(c).brightness == Brightness.dark);

  Color get bg => dark ? const Color(0xFF14100C) : const Color(0xFFFFF7F0);
  Color get surface => dark ? const Color(0xFF211A14) : Colors.white;
  Color get ink => dark ? const Color(0xFFF5EDE4) : const Color(0xFF2B2118);
  Color get muted => dark ? const Color(0xFFB8A99A) : AppColors.textSecondary;
  Color get border => dark ? const Color(0xFF3A2F26) : AppColors.border;
  Color get shadow => dark ? Colors.black : Colors.black;
  double get shadowAlpha => dark ? 0.35 : 0.05;
}

TextStyle _titleStyle(BuildContext c) => TextStyle(
      color: _P.of(c).ink,
      fontSize: 18,
      fontWeight: FontWeight.w800,
    );

bool _reduceMotion(BuildContext c) => MediaQuery.of(c).disableAnimations;

BoxDecoration _card(BuildContext c, {bool lit = false}) {
  final p = _P.of(c);
  return BoxDecoration(
    color: p.surface,
    borderRadius: BorderRadius.circular(20),
    border: Border.all(
      color: lit ? AppColors.orange.withValues(alpha: 0.55) : p.border,
      width: lit ? 1.5 : 1,
    ),
    boxShadow: [
      BoxShadow(
        color: (lit ? AppColors.orange : p.shadow)
            .withValues(alpha: lit ? (p.dark ? 0.30 : 0.22) : p.shadowAlpha),
        blurRadius: lit ? 14 : 8,
        offset: const Offset(0, 4),
      ),
    ],
  );
}

// ───────────────────────── Animation helpers ─────────────────────────

/// Staggered "pop" entrance (game style).
class _Pop extends StatelessWidget {
  final int order;
  final Widget child;
  const _Pop(this.order, {required this.child});

  @override
  Widget build(BuildContext context) {
    final total = 450 + order * 80;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration:
          _reduceMotion(context) ? Duration.zero : Duration(milliseconds: total),
      curve: Interval(order * 80 / total, 1, curve: Curves.easeOutBack),
      builder: (_, t, c) => Opacity(
        opacity: t.clamp(0.0, 1.0),
        child: Transform.scale(scale: 0.7 + 0.3 * t, child: c),
      ),
      child: child,
    );
  }
}

/// Slide up + fade for list rows.
class _SlideIn extends StatelessWidget {
  final int order;
  final Widget child;
  const _SlideIn(this.order, {required this.child});

  @override
  Widget build(BuildContext context) {
    final total = 400 + order * 70;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration:
          _reduceMotion(context) ? Duration.zero : Duration(milliseconds: total),
      curve: Interval(order * 70 / total, 1, curve: Curves.easeOutCubic),
      builder: (_, t, c) => Opacity(
        opacity: t.clamp(0.0, 1.0),
        child: Transform.translate(offset: Offset(0, 24 * (1 - t)), child: c),
      ),
      child: child,
    );
  }
}

/// Gentle repeating pulse (used for the streak flame).
class _Pulse extends StatefulWidget {
  final Widget child;
  const _Pulse({required this.child});

  @override
  State<_Pulse> createState() => _PulseState();
}

class _PulseState extends State<_Pulse> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_reduceMotion(context)) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _c,
        builder: (_, child) => Transform.scale(
          scale: 1 + 0.14 * Curves.easeInOut.transform(_c.value),
          child: child,
        ),
        child: widget.child,
      );
}

// ───────────────────────── Screen ─────────────────────────

class RewardsScreen extends ConsumerWidget {
  const RewardsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final p = _P.of(context);
    final stats = ref.watch(statsProvider);
    final events = ref.watch(xpEventsProvider).value ?? const [];
    final unlocked = achievements.where((a) => a.check(stats)).length;
    final total = achievements.length;

    return Scaffold(
      backgroundColor: p.bg,
      appBar: AppBar(
        foregroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        backgroundColor: Colors.transparent,
        flexibleSpace: Container(
          decoration: const BoxDecoration(gradient: _orangeGradient),
        ),
        title: Text(
          l10n.rewardsTitle,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.insights_rounded),
            tooltip: l10n.rewardsDashboard,
            onPressed: () => context.push('/dashboard'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          _Pop(0, child: _LevelCard(stats: stats)),
          const SizedBox(height: 28),
          Row(
            children: [
              Expanded(
                child: Text(l10n.rewardsAchievements,
                    style: _titleStyle(context)),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.orange.withValues(alpha: p.dark ? 0.2 : 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '$unlocked / $total',
                  style: TextStyle(
                    color: p.dark ? _orangeLight : _orangeDeep,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: total == 0 ? 0 : unlocked / total),
            duration: _reduceMotion(context)
                ? Duration.zero
                : const Duration(milliseconds: 1200),
            curve: Curves.easeOutCubic,
            builder: (_, v, __) => ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: v,
                minHeight: 8,
                color: AppColors.orange,
                backgroundColor: p.border,
              ),
            ),
          ),
          const SizedBox(height: 14),
          GridView.builder(
            padding: EdgeInsets.zero,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: total,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              mainAxisExtent: 128,
            ),
            itemBuilder: (_, i) => _Pop(
              1 + (i < 9 ? i : 9),
              child: _Badge(
                a: achievements[i],
                unlocked: achievements[i].check(stats),
              ),
            ),
          ),
          const SizedBox(height: 28),
          Text(l10n.rewardsRecentActivity, style: _titleStyle(context)),
          const SizedBox(height: 14),
          if (events.isEmpty)
            Text(
              l10n.rewardsEmpty,
              style: TextStyle(color: p.muted),
            )
          else
            for (final entry in events.take(12).toList().asMap().entries)
              _SlideIn(
                entry.key < 8 ? entry.key : 8,
                child: _ActivityTile(e: entry.value),
              ),
        ],
      ),
    );
  }
}

// ───────────────────────── Level card ─────────────────────────

class _LevelCard extends StatelessWidget {
  final RewardStats stats;
  const _LevelCard({required this.stats});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = _P.of(context);

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: _reduceMotion(context)
          ? Duration.zero
          : const Duration(milliseconds: 1600),
      curve: Curves.easeOutCubic,
      builder: (_, t, __) => Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          gradient: _orangeGradient,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: AppColors.orange.withValues(alpha: p.dark ? 0.25 : 0.35),
              blurRadius: 22,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Stack(
          children: [
            // soft decorative circles
            Positioned(
              top: -40,
              right: -30,
              child: _bubble(130, 0.12),
            ),
            Positioned(
              bottom: -50,
              left: -40,
              child: _bubble(150, 0.10),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  SizedBox.square(
                    dimension: 136,
                    child: Stack(
                      fit: StackFit.expand,
                      alignment: Alignment.center,
                      children: [
                        CircularProgressIndicator(
                          value: 1,
                          strokeWidth: 9,
                          color: Colors.white.withValues(alpha: 0.25),
                        ),
                        CircularProgressIndicator(
                          value: stats.levelProgress * t,
                          strokeWidth: 9,
                          strokeCap: StrokeCap.round,
                          color: Colors.white,
                          backgroundColor: Colors.transparent,
                        ),
                        Container(
                          margin: const EdgeInsets.all(17),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: p.surface,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black
                                    .withValues(alpha: p.dark ? 0.35 : 0.15),
                                blurRadius: 10,
                              ),
                            ],
                          ),
                          child: ShaderMask(
                            shaderCallback: (r) =>
                                _orangeGradient.createShader(r),
                            child: Text(
                              '${stats.level}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 44,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    l10n.rewardsLevel(stats.level),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    l10n.rewardsTotalXp(fmtNum((stats.totalXp * t).round())),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    l10n.rewardsXpToNext(
                        fmtNum(stats.xpToNext), stats.level + 1),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.9),
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      _Mini(
                        Icons.local_fire_department_rounded,
                        '${(stats.streak * t).round()}',
                        l10n.rewardsStreak,
                        pulse: true,
                      ),
                      const SizedBox(width: 10),
                      _Mini(
                        Icons.military_tech_rounded,
                        '${(stats.bestStreak * t).round()}',
                        l10n.rewardsBest,
                      ),
                      const SizedBox(width: 10),
                      _Mini(
                        Icons.monetization_on_rounded,
                        fmtNum((stats.coins * t).round()),
                        l10n.rewardsCoins,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bubble(double size, double alpha) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withValues(alpha: alpha),
        ),
      );
}

class _Mini extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final bool pulse;
  const _Mini(this.icon, this.value, this.label, {this.pulse = false});

  @override
  Widget build(BuildContext context) {
    final iconWidget = Icon(icon, color: Colors.white, size: 28);
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
        ),
        child: Column(
          children: [
            pulse ? _Pulse(child: iconWidget) : iconWidget,
            const SizedBox(height: 2),
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w900,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.9),
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ───────────────────────── Achievement badge ─────────────────────────

/// Medal tile. Tap to read the full achievement.
class _Badge extends StatelessWidget {
  final Achievement a;
  final bool unlocked;
  const _Badge({required this.a, required this.unlocked});

  Widget _medal(BuildContext context, double size) {
    final p = _P.of(context);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: unlocked ? _orangeGradient : null,
        color: unlocked ? null : p.border,
        boxShadow: [
          if (unlocked)
            BoxShadow(
              color: AppColors.orange.withValues(alpha: 0.45),
              blurRadius: size * 0.3,
              offset: const Offset(0, 4),
            ),
        ],
      ),
      child: Icon(
        unlocked ? a.icon : Icons.lock_rounded,
        size: size * 0.5,
        color: unlocked ? Colors.white : p.muted,
      ),
    );
  }

  void _open(BuildContext context) {
    final p = _P.of(context);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: p.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetCtx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _Pop(0, child: _medal(sheetCtx, 96)),
              const SizedBox(height: 16),
              Text(
                achievementTitle(sheetCtx.l10n, a.id, a.title),
                textAlign: TextAlign.center,
                style: _titleStyle(sheetCtx),
              ),
              const SizedBox(height: 8),
              Text(
                achievementDesc(sheetCtx.l10n, a.id, a.description),
                textAlign: TextAlign.center,
                style: TextStyle(color: p.muted),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = _P.of(context);
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => _open(context),
        child: Ink(
          padding: const EdgeInsets.all(8),
          decoration: _card(context, lit: unlocked),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _medal(context, 52),
              const SizedBox(height: 8),
              Text(
                achievementTitle(context.l10n, a.id, a.title),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: unlocked ? p.ink : p.muted,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ───────────────────────── Activity tile ─────────────────────────

class _ActivityTile extends StatelessWidget {
  final dynamic e;
  const _ActivityTile({required this.e});

  /// DB mein titles English mein save hain, is liye dikhate waqt translate.
  String _title(AppL10n l10n) {
    final saved = e.title as String;
    switch (e.kind as String) {
      case 'alarm':
        return localizedCategoryByEnglishTitle(l10n, saved);
      case 'workout':
        // Saved format: "Squats ×10"
        final cut = saved.lastIndexOf(' ×');
        if (cut < 0) return saved;
        final name = saved.substring(0, cut);
        return '${localizedExerciseByEnglishTitle(l10n, name)}'
            '${saved.substring(cut)}';
      case 'habit':
        for (final icon in const ['water', 'quran', 'run', 'sleep']) {
          final translated = localizedHabitName(l10n, icon, saved);
          if (translated != saved) return translated;
        }
        return saved;
    }
    if (e.kind != 'prayer') return saved;

    final key = e.refKey as String;
    if (key.startsWith('prayer-bonus:')) return l10n.rewardsAllPrayers;

    return switch (key.split(':').last) {
      'fajr' => l10n.rewardsFajr,
      'dhuhr' || 'zuhr' => l10n.rewardsDhuhr,
      'asr' => l10n.rewardsAsr,
      'maghrib' => l10n.rewardsMaghrib,
      'isha' => l10n.rewardsIsha,
      _ => saved,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = _P.of(context);
    final icon = switch (e.kind as String) {
      'alarm' => Icons.alarm_rounded,
      'workout' => Icons.fitness_center_rounded,
      _ => Icons.check_circle_rounded,
    };

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: _card(context),
      child: Material(
        type: MaterialType.transparency,
        child: ListTile(
          leading: Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppColors.orange.withValues(alpha: p.dark ? 0.2 : 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppColors.orange),
          ),
          title: Text(
            _title(l10n),
            style: TextStyle(color: p.ink, fontWeight: FontWeight.w700),
          ),
          subtitle: Text(
            e.day as String,
            style: TextStyle(color: p.muted),
          ),
          trailing: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              gradient: _orangeGradient,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              l10n.rewardsXpGain(e.xp as int),
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 13,
              ),
            ),
          ),
        ),
      ),
    );
  }
}