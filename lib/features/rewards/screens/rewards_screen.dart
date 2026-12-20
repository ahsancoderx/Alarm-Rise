import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/rewards_logic.dart';
// l10n helper file ka path apne project ke mutabiq rakhein.
import '../../../core/utils/l10n_ext.dart';
import '../../../data/database/app_database.dart';
import '../providers/rewards_providers.dart';

// ───────────────────────── Theme (orange accents) ─────────────────────────
const _orangeLight = Color(0xFFFFA24C);
const _orangeDeep = Color(0xFFFF5E1A);

const _orangeGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [_orangeLight, _orangeDeep],
);

/// Theme-aware palette (Routine screen ke colors se match).
/// Light = cool white, Dark = navy black. Instances cached hain,
/// is liye har build par naya object nahi banta.
class _P {
  final bool dark;
  final Color bg, surface, ink, muted, border;
  final double shadowAlpha;

  const _P._({
    required this.dark,
    required this.bg,
    required this.surface,
    required this.ink,
    required this.muted,
    required this.border,
    required this.shadowAlpha,
  });

  static final _light = _P._(
    dark: false,
    bg: const Color(0xFFF5F7FB), // pure white chahiye to Colors.white
    surface: Colors.white,
    ink: const Color(0xFF0B1020),
    muted: AppColors.textSecondary,
    border: AppColors.border,
    shadowAlpha: 0.05,
  );

  static const _dark = _P._(
    dark: true,
    bg: Color(0xFF0A0E1A), // pure black chahiye to Colors.black
    surface: Color(0xFF141A27),
    ink: Color(0xFFF5F7FB),
    muted: Color(0xFF9AA3B5),
    border: Color(0xFF232A3A),
    shadowAlpha: 0.30,
  );

  static _P of(BuildContext c) =>
      Theme.of(c).brightness == Brightness.dark ? _dark : _light;

  double get tint => dark ? 0.20 : 0.12;
}

TextStyle _titleStyle(_P p) => TextStyle(
      color: p.ink,
      fontSize: 18,
      fontWeight: FontWeight.w800,
    );

bool _reduceMotion(BuildContext c) => MediaQuery.of(c).disableAnimations;

BoxDecoration _card(_P p, {bool lit = false}) => BoxDecoration(
      color: p.surface,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(
        color: lit ? AppColors.orange.withValues(alpha: 0.55) : p.border,
        width: lit ? 1.5 : 1,
      ),
      boxShadow: [
        BoxShadow(
          color: (lit ? AppColors.orange : Colors.black)
              .withValues(alpha: lit ? (p.dark ? 0.12 : 0.22) : p.shadowAlpha),
          blurRadius: lit ? 14 : 8,
          offset: const Offset(0, 4),
        ),
      ],
    );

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
    final events = ref.watch(xpEventsProvider).value ?? const <XpEventRow>[];

    // Har achievement ka check sirf ek baar.
    final flags = [for (final a in achievements) a.check(stats)];
    final total = achievements.length;
    final unlocked = flags.where((f) => f).length;
    final recent = events.take(12).toList();

    return Scaffold(
      backgroundColor: p.bg,
      appBar: AppBar(
        foregroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.white),
        actionsIconTheme: const IconThemeData(color: Colors.white),
        systemOverlayStyle: SystemUiOverlayStyle.light,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        backgroundColor: Colors.transparent,
        flexibleSpace: const SizedBox.expand(
          child: DecoratedBox(
            decoration: BoxDecoration(gradient: _orangeGradient),
          ),
        ),
        title: Text(
          l10n.rewardsTitle,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w800,
          ),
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
          _Pop(0, child: _LevelCard(stats: stats, p: p)),
          const SizedBox(height: 28),
          Row(
            children: [
              Expanded(
                child: Text(l10n.rewardsAchievements, style: _titleStyle(p)),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.orange.withValues(alpha: p.tint),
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
              child: _Badge(a: achievements[i], unlocked: flags[i], p: p),
            ),
          ),
          const SizedBox(height: 28),
          Text(l10n.rewardsRecentActivity, style: _titleStyle(p)),
          const SizedBox(height: 14),
          if (recent.isEmpty)
            Text(l10n.rewardsEmpty, style: TextStyle(color: p.muted))
          else
            for (var i = 0; i < recent.length; i++)
              _SlideIn(
                i < 8 ? i : 8,
                child: _ActivityTile(e: recent[i], p: p),
              ),
        ],
      ),
    );
  }
}

// ───────────────────────── Level card ─────────────────────────

class _LevelCard extends StatelessWidget {
  final RewardStats stats;
  final _P p;
  const _LevelCard({required this.stats, required this.p});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return RepaintBoundary(
      child: TweenAnimationBuilder<double>(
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
                color:
                    AppColors.orange.withValues(alpha: p.dark ? 0.25 : 0.35),
                blurRadius: 22,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Stack(
            children: [
              // soft decorative circles
              const Positioned(top: -40, right: -30, child: _Bubble(130, 0.12)),
              const Positioned(
                  bottom: -50, left: -40, child: _Bubble(150, 0.10)),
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
                              shaderCallback: _orangeGradient.createShader,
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
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  final double size;
  final double alpha;
  const _Bubble(this.size, this.alpha);

  @override
  Widget build(BuildContext context) => Container(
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
  final _P p;
  const _Badge({required this.a, required this.unlocked, required this.p});

  Widget _medal(double size) => Container(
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

  void _open(BuildContext context) {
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
              _Pop(0, child: _medal(96)),
              const SizedBox(height: 16),
              Text(
                achievementTitle(sheetCtx.l10n, a.id, a.title),
                textAlign: TextAlign.center,
                style: _titleStyle(p),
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
  Widget build(BuildContext context) => Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => _open(context),
          child: Ink(
            padding: const EdgeInsets.all(8),
            decoration: _card(p, lit: unlocked),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _medal(52),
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

// ───────────────────────── Activity tile ─────────────────────────

class _ActivityTile extends StatelessWidget {
  final XpEventRow e;
  final _P p;
  const _ActivityTile({required this.e, required this.p});

  /// DB mein titles English mein save hain, is liye dikhate waqt translate.
  String _title(AppL10n l10n) {
    final saved = e.title;
    switch (e.kind) {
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

    final key = e.refKey;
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
    final icon = switch (e.kind) {
      'alarm' => Icons.alarm_rounded,
      'workout' => Icons.fitness_center_rounded,
      _ => Icons.check_circle_rounded,
    };

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: _card(p),
      child: Material(
        type: MaterialType.transparency,
        child: ListTile(
          leading: Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppColors.orange.withValues(alpha: p.tint),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppColors.orange),
          ),
          title: Text(
            _title(l10n),
            style: TextStyle(color: p.ink, fontWeight: FontWeight.w700),
          ),
          subtitle: Text(e.day, style: TextStyle(color: p.muted)),
          trailing: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              gradient: _orangeGradient,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              l10n.rewardsXpGain(e.xp),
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