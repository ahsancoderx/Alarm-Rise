import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/l10n_ext.dart';
import '../../../core/utils/rewards_logic.dart';
import '../logic/dashboard_logic.dart';

const _green = Color(0xFF16A34A);
const _red = Color(0xFFDC2626);

/// Pehli baar nazar aane par fade, scale aur neeche se upar slide.
class Reveal extends StatefulWidget {
  final Widget child;
  final int index; // delay = index * 70ms
  const Reveal({super.key, required this.child, this.index = 0});

  @override
  State<Reveal> createState() => _RevealState();
}

class _RevealState extends State<Reveal> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 560),
  );
  late final Animation<double> _a =
      CurvedAnimation(parent: _c, curve: Curves.easeOutCubic);

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration(milliseconds: 70 * widget.index), () {
      if (mounted) _c.forward();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _a,
      child: SlideTransition(
        position: Tween<Offset>(begin: const Offset(0, 0.10), end: Offset.zero)
            .animate(_a),
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.96, end: 1).animate(_a),
          child: widget.child,
        ),
      ),
    );
  }
}

/// Halka halka dhadakta (pulse) hua widget - icons ke liye.
class Pulse extends StatefulWidget {
  final Widget child;
  final double amount;
  final Duration duration;
  const Pulse({
    super.key,
    required this.child,
    this.amount = 0.1,
    this.duration = const Duration(milliseconds: 1300),
  });

  @override
  State<Pulse> createState() => _PulseState();
}

class _PulseState extends State<Pulse> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: widget.duration)
        ..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: Tween<double>(begin: 1, end: 1 + widget.amount).animate(
        CurvedAnimation(parent: _c, curve: Curves.easeInOut),
      ),
      child: widget.child,
    );
  }
}

/// Hero card ke peeche tairte hue halke gole.
class FloatingOrbs extends StatefulWidget {
  const FloatingOrbs({super.key});

  @override
  State<FloatingOrbs> createState() => _FloatingOrbsState();
}

class _FloatingOrbsState extends State<FloatingOrbs>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 7),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Widget _orb(double size, Color color) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(shape: BoxShape.circle, color: color),
      );

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final t = Curves.easeInOut.transform(_c.value);
          return Stack(
            children: [
              Align(
                alignment: AlignmentDirectional(1.15 - 0.35 * t, -1.2 + 0.45 * t),
                child: _orb(150, AppColors.orange.withValues(alpha: 0.14)),
              ),
              Align(
                alignment:
                    AlignmentDirectional(-1.2 + 0.45 * t, 1.3 - 0.35 * t),
                child: _orb(120, AppColors.gold.withValues(alpha: 0.10)),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// 0 se value tak ginti (value badle to naye number tak chalti hai).
class CountUp extends StatelessWidget {
  final int value;
  final TextStyle style;
  final String suffix;
  const CountUp(
      {super.key, required this.value, required this.style, this.suffix = ''});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: value.toDouble()),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeOutCubic,
      builder: (context, v, child) =>
          Text('${fmtNum(v.round())}$suffix', style: style),
    );
  }
}

/// Gradient wali animated ring (halki glow ke sath).
class ProgressRing extends StatelessWidget {
  final double progress;
  final double size;
  final double stroke;
  final List<Color> colors;
  final Color track;
  final Widget? child;
  final bool glow;

  const ProgressRing({
    super.key,
    required this.progress,
    required this.size,
    this.stroke = 10,
    this.colors = const [AppColors.orange, AppColors.gold],
    this.track = AppColors.border,
    this.child,
    this.glow = true,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: progress.clamp(0.0, 1.0)),
      duration: const Duration(milliseconds: 1100),
      curve: Curves.easeOutCubic,
      builder: (context, v, _) => Container(
        width: size,
        height: size,
        decoration: glow
            ? BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: colors.first.withValues(alpha: 0.22 * v),
                    blurRadius: 22,
                    spreadRadius: -4,
                  ),
                ],
              )
            : null,
        child: CustomPaint(
          painter: _RingPainter(v, stroke, colors, track),
          child: Center(child: child),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double progress;
  final double stroke;
  final List<Color> colors;
  final Color track;
  _RingPainter(this.progress, this.stroke, this.colors, this.track);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromCircle(
      center: size.center(Offset.zero),
      radius: (size.shortestSide - stroke) / 2,
    );
    canvas.drawCircle(
      rect.center,
      rect.width / 2,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = track,
    );
    if (progress <= 0) return;
    final sweep = 2 * math.pi * progress;
    canvas.drawArc(
      rect,
      -math.pi / 2,
      sweep,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round
        ..shader = SweepGradient(
          startAngle: 0,
          endAngle: math.max(sweep, 0.01),
          colors: colors,
          transform: const GradientRotation(-math.pi / 2),
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) =>
      old.progress != progress || old.stroke != stroke || old.track != track;
}

/// Pichle period se farq (%).
class DeltaChip extends StatelessWidget {
  final int cur;
  final int prev;
  final bool onDark;
  const DeltaChip(
      {super.key, required this.cur, required this.prev, this.onDark = false});

  @override
  Widget build(BuildContext context) {
    if (cur == 0 && prev == 0) return const SizedBox.shrink();
    final l = context.l10n;

    String text;
    IconData icon;
    Color color;
    if (prev == 0) {
      text = l.deltaNew;
      icon = Icons.trending_up_rounded;
      color = _green;
    } else {
      final pct = ((cur - prev) / prev * 100).round();
      if (pct == 0) {
        text = l.deltaSame;
        icon = Icons.remove_rounded;
        color = AppColors.textSecondary;
      } else {
        text = '${pct.abs()}%';
        icon = pct > 0
            ? Icons.arrow_upward_rounded
            : Icons.arrow_downward_rounded;
        color = pct > 0 ? _green : _red;
      }
    }
    final fg = onDark ? Colors.white : color;
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOutBack,
      builder: (context, v, child) => Opacity(
        opacity: v.clamp(0.0, 1.0),
        child: Transform.scale(scale: v, child: child),
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: color.withValues(alpha: onDark ? 0.35 : 0.12),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 13, color: fg),
            const SizedBox(width: 3),
            Text(text,
                style: TextStyle(
                    fontSize: 11, fontWeight: FontWeight.w700, color: fg)),
          ],
        ),
      ),
    );
  }
}

/// Section ka card (icon, title, content) - upar rang ki patti ke sath.
class DashCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final Widget child;
  final Widget? trailing;

  const DashCard({
    super.key,
    required this.title,
    required this.icon,
    required this.child,
    this.color = AppColors.orange,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              height: 3,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: AlignmentDirectional.centerStart,
                  end: AlignmentDirectional.centerEnd,
                  colors: [color, color.withValues(alpha: 0)],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            color.withValues(alpha: 0.24),
                            color.withValues(alpha: 0.08),
                          ],
                        ),
                        border:
                            Border.all(color: color.withValues(alpha: 0.2)),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(icon, size: 20, color: color),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(title,
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w800)),
                    ),
                    ?trailing,
                  ],
                ),
                const SizedBox(height: 16),
                child,
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Label, animated gradient bar aur value (optional rank / icon).
class LabeledBar extends StatelessWidget {
  final String label;
  final double value; // 0 se 1
  final String trailing;
  final Color color;
  final IconData? icon;
  final int? rank;
  final int index;

  const LabeledBar({
    super.key,
    required this.label,
    required this.value,
    required this.trailing,
    this.color = AppColors.orange,
    this.icon,
    this.rank,
    this.index = 0,
  });

  @override
  Widget build(BuildContext context) {
    final top = rank == 1;
    return Reveal(
      index: index,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (rank != null) ...[
                  Container(
                    width: 24,
                    height: 24,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: top
                          ? AppColors.gold
                          : color.withValues(alpha: 0.14),
                    ),
                    child: Text('$rank',
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: top ? Colors.white : color)),
                  ),
                  const SizedBox(width: 8),
                ],
                if (icon != null) ...[
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Icon(icon, size: 16, color: color),
                  ),
                  const SizedBox(width: 8),
                ],
                Expanded(
                  child: Text(label,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 14, fontWeight: FontWeight.w600)),
                ),
                Text(trailing,
                    style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textSecondary)),
              ],
            ),
            const SizedBox(height: 8),
            TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: value.clamp(0.0, 1.0)),
              duration: Duration(milliseconds: 800 + index * 90),
              curve: Curves.easeOutCubic,
              builder: (context, v, _) => Container(
                height: 10,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: FractionallySizedBox(
                    widthFactor: v,
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        gradient: LinearGradient(
                          begin: AlignmentDirectional.centerStart,
                          end: AlignmentDirectional.centerEnd,
                          colors: [color.withValues(alpha: 0.7), color],
                        ),
                        boxShadow: v > 0.02
                            ? [
                                BoxShadow(
                                  color: color.withValues(alpha: 0.3),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ]
                            : null,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Chota stat tile: icon, value aur label (alarm / fitness cards ke liye).
class StatTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final Widget value;
  const StatTile({
    super.key,
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            color.withValues(alpha: 0.14),
            color.withValues(alpha: 0.04),
          ],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withValues(alpha: 0.18)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(height: 8),
          FittedBox(fit: BoxFit.scaleDown, child: value),
          const SizedBox(height: 3),
          Text(label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  fontSize: 11, color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}

/// Khali hone par dikhne wali tasveer (halka pulse).
class EmptyState extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String text;
  const EmptyState(
      {super.key, required this.icon, required this.color, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Center(
        child: Column(
          children: [
            Pulse(
              amount: 0.08,
              child: Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: color.withValues(alpha: 0.12),
                ),
                child: Icon(icon, size: 30, color: color),
              ),
            ),
            const SizedBox(height: 10),
            Text(text,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }
}

/// Chote bars ka sparkline (KPI tiles ke liye).
class MiniSpark extends StatelessWidget {
  final List<int> values;
  final Color color;
  const MiniSpark({super.key, required this.values, required this.color});

  @override
  Widget build(BuildContext context) {
    final maxV = values.fold<int>(1, (m, v) => math.max(m, v));
    return SizedBox(
      height: 28,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < values.length; i++)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 1.5),
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: values[i] / maxV),
                  duration: Duration(milliseconds: 500 + i * 45),
                  curve: Curves.easeOutCubic,
                  builder: (context, v, _) => Align(
                    alignment: Alignment.bottomCenter,
                    child: FractionallySizedBox(
                      heightFactor: math.max(v, 0.14),
                      widthFactor: 1,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: values[i] == 0
                              ? color.withValues(alpha: 0.2)
                              : color.withValues(alpha: 0.55 + 0.45 * v),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Jagne ka waqt: earliest se latest tak ki patti aur average ka nishan.
class WakeTimeline extends StatelessWidget {
  final double avg;
  final int earliest;
  final int latest;
  final String Function(num minutes) fmt;
  const WakeTimeline({
    super.key,
    required this.avg,
    required this.earliest,
    required this.latest,
    required this.fmt,
  });

  @override
  Widget build(BuildContext context) {
    var lo = math.max(0, ((earliest - 60) / 60).floor() * 60);
    var hi = math.min(1440, ((latest + 60) / 60).ceil() * 60);
    if (hi - lo < 180) hi = math.min(1440, lo + 180);
    if (hi - lo < 60) lo = math.max(0, hi - 60);
    final span = (hi - lo).toDouble();
    double f(num m) => ((m - lo) / span).clamp(0.0, 1.0);

    final fe = f(earliest);
    final fl = f(latest);
    final fa = f(avg);

    return SizedBox(
      height: 62,
      child: LayoutBuilder(
        builder: (context, box) {
          final w = box.maxWidth;
          return TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: 1),
            duration: const Duration(milliseconds: 1000),
            curve: Curves.easeOutCubic,
            builder: (context, t, _) {
              final s = (fa + (fe - fa) * t) * w;
              final e = (fa + (fl - fa) * t) * w;
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  PositionedDirectional(
                    start: 0,
                    end: 0,
                    top: 14,
                    child: Container(
                      height: 10,
                      decoration: BoxDecoration(
                        color: AppColors.border,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                  PositionedDirectional(
                    start: s,
                    top: 14,
                    child: Container(
                      width: math.max(e - s, 8),
                      height: 10,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        gradient: const LinearGradient(
                          begin: AlignmentDirectional.centerStart,
                          end: AlignmentDirectional.centerEnd,
                          colors: [AppColors.orange, AppColors.gold],
                        ),
                      ),
                    ),
                  ),
                  PositionedDirectional(
                    start: (fa * w - 9).clamp(0.0, math.max(w - 18, 0.0)),
                    top: 10,
                    child: Pulse(
                      amount: 0.12,
                      child: Container(
                        width: 18,
                        height: 18,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.orange,
                          border: Border.all(color: Colors.white, width: 3),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.orange.withValues(alpha: 0.45),
                              blurRadius: 8,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  PositionedDirectional(
                    start: 0,
                    top: 38,
                    child: Text(fmt(lo),
                        style: const TextStyle(
                            fontSize: 11, color: AppColors.textSecondary)),
                  ),
                  PositionedDirectional(
                    end: 0,
                    top: 38,
                    child: Text(fmt(hi % 1440 == 0 && hi == 1440 ? 1440 : hi),
                        style: const TextStyle(
                            fontSize: 11, color: AppColors.textSecondary)),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

/// Day / Week / Month ka sliding selector (locked period par lock icon).
class PeriodSelector extends StatelessWidget {
  final DashPeriod value;
  final ValueChanged<DashPeriod> onChanged;
  final Set<DashPeriod> locked;
  final VoidCallback? onLockedTap;
  const PeriodSelector({
    super.key,
    required this.value,
    required this.onChanged,
    this.locked = const {},
    this.onLockedTap,
  });

  String _label(AppL10n l, DashPeriod p) {
    switch (p) {
      case DashPeriod.day:
        return l.periodDay;
      case DashPeriod.week:
        return l.periodWeek;
      case DashPeriod.month:
        return l.periodMonth;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final idx = DashPeriod.values.indexOf(value);
    return Container(
      height: 48,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Stack(
        children: [
          AnimatedAlign(
            // Directional: Arabic (RTL) mein highlight sahi side par rahe
            alignment: AlignmentDirectional(idx - 1.0, 0),
            duration: const Duration(milliseconds: 320),
            curve: Curves.easeOutBack,
            child: FractionallySizedBox(
              widthFactor: 1 / 3,
              heightFactor: 1,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppColors.orange,
                      AppColors.orange.withValues(alpha: 0.85),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.orange.withValues(alpha: 0.35),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Row(
            children: [
              for (final p in DashPeriod.values)
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      if (locked.contains(p)) {
                        HapticFeedback.lightImpact();
                        onLockedTap?.call();
                        return;
                      }
                      if (p != value) HapticFeedback.selectionClick();
                      onChanged(p);
                    },
                    child: Center(
                      child: AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 200),
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          color: p == value
                              ? Colors.white
                              : AppColors.textSecondary,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(_label(l, p)),
                            if (locked.contains(p)) ...[
                              const SizedBox(width: 4),
                              const Icon(Icons.lock_rounded,
                                  size: 12, color: AppColors.gold),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Section tab ka data (label, icon, color, pro).
class TabItem {
  final String label;
  final IconData icon;
  final Color color;
  final bool pro;
  const TabItem(this.label, this.icon, this.color, {this.pro = false});
}

/// Scrollable chips: selected chip color se bharta hai aur label khulta hai.
class SectionTabs extends StatelessWidget {
  final List<TabItem> items;
  final int selected;
  final ValueChanged<int> onChanged;
  const SectionTabs({
    super.key,
    required this.items,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final it = items[i];
          final sel = i == selected;
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              if (!sel) HapticFeedback.selectionClick();
              onChanged(i);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOutCubic,
              padding: EdgeInsets.symmetric(horizontal: sel ? 16 : 13),
              decoration: BoxDecoration(
                gradient: sel
                    ? LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [it.color, it.color.withValues(alpha: 0.82)],
                      )
                    : null,
                color: sel ? null : AppColors.card,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: sel ? it.color : AppColors.border),
                boxShadow: sel
                    ? [
                        BoxShadow(
                          color: it.color.withValues(alpha: 0.35),
                          blurRadius: 14,
                          offset: const Offset(0, 6),
                        ),
                      ]
                    : const [],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      AnimatedScale(
                        scale: sel ? 1.12 : 1,
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeOutBack,
                        child: Icon(it.icon,
                            size: 20, color: sel ? Colors.white : it.color),
                      ),
                      if (it.pro)
                        PositionedDirectional(
                          end: -6,
                          top: -6,
                          child: Container(
                            padding: const EdgeInsets.all(2.5),
                            decoration: const BoxDecoration(
                              color: AppColors.gold,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.lock_rounded,
                                size: 8, color: Colors.white),
                          ),
                        ),
                    ],
                  ),
                  AnimatedSize(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeOutCubic,
                    child: sel
                        ? Padding(
                            padding:
                                const EdgeInsetsDirectional.only(start: 7),
                            child: Text(it.label,
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700)),
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Din ba din XP ke bars (grid lines, gradient, tap par value bubble).
class BarChart extends StatelessWidget {
  final List<DayPoint> points;
  final int? selected;
  final ValueChanged<int> onSelect;

  const BarChart({
    super.key,
    required this.points,
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final maxXp = points.fold<int>(1, (m, p) => math.max(m, p.xp));
    final month = points.length > 8;

    return SizedBox(
      height: 200,
      child: Stack(
        children: [
          // Peeche ki grid lines
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (var g = 0; g < 4; g++)
                    Container(
                      height: 1,
                      color: AppColors.border.withValues(alpha: 0.7),
                    ),
                ],
              ),
            ),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < points.length; i++)
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      onSelect(i);
                    },
                    child: Padding(
                      padding:
                          EdgeInsets.symmetric(horizontal: month ? 1.5 : 6),
                      child: Column(
                        children: [
                          Expanded(
                            child: LayoutBuilder(
                              builder: (context, box) =>
                                  TweenAnimationBuilder<double>(
                                tween: Tween<double>(
                                    begin: 0, end: points[i].xp / maxXp),
                                duration:
                                    Duration(milliseconds: 500 + i * 20),
                                curve: Curves.easeOutCubic,
                                builder: (context, v, _) {
                                  final full = box.maxHeight * 0.86;
                                  final h = math.max(full * v, full * 0.025);
                                  final isSel = selected == i;
                                  final dim =
                                      selected != null && selected != i;
                                  return Stack(
                                    alignment: Alignment.bottomCenter,
                                    clipBehavior: Clip.none,
                                    children: [
                                      Container(
                                        width: double.infinity,
                                        height: h,
                                        decoration: BoxDecoration(
                                          color: points[i].xp == 0
                                              ? AppColors.border
                                              : null,
                                          gradient: points[i].xp == 0
                                              ? null
                                              : LinearGradient(
                                                  begin:
                                                      Alignment.bottomCenter,
                                                  end: Alignment.topCenter,
                                                  colors: [
                                                    AppColors.orange
                                                        .withValues(
                                                            alpha: dim
                                                                ? 0.3
                                                                : 1),
                                                    AppColors.gold.withValues(
                                                        alpha:
                                                            dim ? 0.3 : 1),
                                                  ],
                                                ),
                                          borderRadius: BorderRadius.circular(
                                              month ? 3 : 8),
                                          boxShadow: isSel
                                              ? [
                                                  BoxShadow(
                                                    color: AppColors.orange
                                                        .withValues(
                                                            alpha: 0.4),
                                                    blurRadius: 10,
                                                    offset:
                                                        const Offset(0, 3),
                                                  ),
                                                ]
                                              : null,
                                        ),
                                      ),
                                      if (isSel && points[i].xp > 0)
                                        Positioned(
                                          bottom: h + 4,
                                          child: SizedBox(
                                            height: 22,
                                            child: OverflowBox(
                                              maxWidth: 70,
                                              child: Container(
                                                padding: const EdgeInsets
                                                    .symmetric(
                                                    horizontal: 7,
                                                    vertical: 3),
                                                decoration: BoxDecoration(
                                                  color: AppColors.navy,
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          8),
                                                ),
                                                child: Text(
                                                  fmtNum(points[i].xp),
                                                  maxLines: 1,
                                                  softWrap: false,
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 10,
                                                    fontWeight:
                                                        FontWeight.w800,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                    ],
                                  );
                                },
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          SizedBox(
                            height: 14,
                            child: OverflowBox(
                              maxWidth: 40,
                              child: Text(
                                _label(context, i, month),
                                maxLines: 1,
                                softWrap: false,
                                style: TextStyle(
                                  fontSize: month ? 9 : 11,
                                  fontWeight: selected == i
                                      ? FontWeight.w800
                                      : FontWeight.w500,
                                  color: selected == i
                                      ? AppColors.orange
                                      : AppColors.textSecondary,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  String _label(BuildContext context, int i, bool month) {
    final d = points[i].date;
    if (!month) return weekdayShortOf(context.l10n, d);
    return (i % 5 == 0 || i == points.length - 1) ? '${d.day}' : '';
  }
}

/// Calendar heatmap (hafta ya mahina). Cells ek ek karke pop hote hain.
class CalendarHeat extends StatelessWidget {
  final List<DayPoint> points;
  final String todayKey;
  final ValueChanged<DayPoint> onTap;

  const CalendarHeat({
    super.key,
    required this.points,
    required this.todayKey,
    required this.onTap,
  });

  int _level(int xp, int maxXp) {
    if (xp == 0) return 0;
    final r = xp / maxXp;
    if (r <= 0.25) return 1;
    if (r <= 0.5) return 2;
    if (r <= 0.75) return 3;
    return 4;
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lead = points.first.date.weekday - 1;
    final maxXp = points.fold<int>(1, (m, p) => math.max(m, p.xp));
    final rows = ((lead + points.length) / 7).ceil();
    final colors = <Color>[
      AppColors.card,
      AppColors.orange.withValues(alpha: 0.25),
      AppColors.orange.withValues(alpha: 0.5),
      AppColors.orange.withValues(alpha: 0.75),
      AppColors.orange,
    ];

    Widget cell(int index) {
      final p = points[index];
      final future = p.key.compareTo(todayKey) > 0;
      final isToday = p.key == todayKey;
      final level = _level(p.xp, maxXp);
      final dark = level >= 3;

      return GestureDetector(
        onTap: future
            ? null
            : () {
                HapticFeedback.selectionClick();
                onTap(p);
              },
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: 1),
          duration: Duration(milliseconds: 280 + index * 24),
          curve: Curves.easeOutBack,
          builder: (context, v, child) => Opacity(
            opacity: v.clamp(0.0, 1.0),
            child: Transform.scale(scale: v, child: child),
          ),
          child: Container(
            margin: const EdgeInsets.all(2.5),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: future
                  ? AppColors.card.withValues(alpha: 0.5)
                  : colors[level],
              borderRadius: BorderRadius.circular(12),
              border: isToday
                  ? Border.all(color: AppColors.navy, width: 1.8)
                  : (level == 0 && !future
                      ? Border.all(color: AppColors.border)
                      : null),
              boxShadow: level >= 3 && !future
                  ? [
                      BoxShadow(
                        color: AppColors.orange.withValues(alpha: 0.3),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ]
                  : null,
            ),
            child: Text(
              '${p.date.day}',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: future
                    ? AppColors.textSecondary.withValues(alpha: 0.5)
                    : dark
                        ? Colors.white
                        : AppColors.textPrimary,
              ),
            ),
          ),
        ),
      );
    }

    return Column(
      children: [
        Row(
          children: [
            // 2024-01-01 Monday tha: Mon se Sun ke narrow naam
            for (var i = 1; i <= 7; i++)
              Expanded(
                child: Center(
                  child: Text(weekdayNarrowOf(l, DateTime(2024, 1, i)),
                      style: const TextStyle(
                          fontSize: 11, color: AppColors.textSecondary)),
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        for (var r = 0; r < rows; r++)
          Row(
            children: [
              for (var c = 0; c < 7; c++)
                Expanded(
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: () {
                      final index = r * 7 + c - lead;
                      if (index < 0 || index >= points.length) {
                        return const SizedBox.shrink();
                      }
                      return cell(index);
                    }(),
                  ),
                ),
            ],
          ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(l.less,
                style: const TextStyle(
                    fontSize: 11, color: AppColors.textSecondary)),
            const SizedBox(width: 6),
            for (final c in colors)
              Container(
                width: 14,
                height: 14,
                margin: const EdgeInsets.symmetric(horizontal: 2),
                decoration: BoxDecoration(
                    color: c, borderRadius: BorderRadius.circular(4)),
              ),
            const SizedBox(width: 6),
            Text(l.more,
                style: const TextStyle(
                    fontSize: 11, color: AppColors.textSecondary)),
          ],
        ),
      ],
    );
  }
}