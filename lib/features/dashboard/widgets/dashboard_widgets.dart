import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/l10n_ext.dart';
import '../../../core/utils/rewards_logic.dart';
import '../logic/dashboard_logic.dart';

const _green = Color(0xFF16A34A);
const _red = Color(0xFFDC2626);

/// Pehli baar nazar aane par fade aur neeche se upar slide.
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
    duration: const Duration(milliseconds: 520),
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
        position: Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero)
            .animate(_a),
        child: widget.child,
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

/// Gradient wali animated ring.
class ProgressRing extends StatelessWidget {
  final double progress;
  final double size;
  final double stroke;
  final List<Color> colors;
  final Color track;
  final Widget? child;

  const ProgressRing({
    super.key,
    required this.progress,
    required this.size,
    this.stroke = 10,
    this.colors = const [AppColors.orange, AppColors.gold],
    this.track = AppColors.border,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: progress.clamp(0.0, 1.0)),
      duration: const Duration(milliseconds: 1100),
      curve: Curves.easeOutCubic,
      builder: (context, v, _) => SizedBox(
        width: size,
        height: size,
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
    return Container(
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
    );
  }
}

/// Section ka card (icon, title, content).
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
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(icon, size: 19, color: color),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(title,
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w700)),
                ),
                ?trailing,
              ],
            ),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }
}

/// Label, animated bar aur value.
class LabeledBar extends StatelessWidget {
  final String label;
  final double value; // 0 se 1
  final String trailing;
  final Color color;
  final IconData? icon;

  const LabeledBar({
    super.key,
    required this.label,
    required this.value,
    required this.trailing,
    this.color = AppColors.orange,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18, color: color),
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
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: value.clamp(0.0, 1.0)),
              duration: const Duration(milliseconds: 800),
              curve: Curves.easeOutCubic,
              builder: (context, v, _) => Stack(
                children: [
                  Container(height: 8, color: AppColors.border),
                  FractionallySizedBox(
                    widthFactor: v,
                    child: Container(height: 8, color: color),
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
      height: 46,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Stack(
        children: [
          AnimatedAlign(
            // Directional: Arabic (RTL) mein highlight sahi side par rahe
            alignment: AlignmentDirectional(idx - 1.0, 0),
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOutCubic,
            child: FractionallySizedBox(
              widthFactor: 1 / 3,
              heightFactor: 1,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.orange,
                  borderRadius: BorderRadius.circular(12),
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
      height: 46,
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
              duration: const Duration(milliseconds: 280),
              curve: Curves.easeOutCubic,
              padding: EdgeInsets.symmetric(horizontal: sel ? 16 : 13),
              decoration: BoxDecoration(
                color: sel ? it.color : AppColors.card,
                borderRadius: BorderRadius.circular(23),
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
                        scale: sel ? 1.1 : 1,
                        duration: const Duration(milliseconds: 280),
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
                    duration: const Duration(milliseconds: 280),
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

/// Din ba din XP ke bars (neeche se uthte hain, tap par select).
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
      height: 180,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < points.length; i++)
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onSelect(i),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: month ? 1.5 : 6),
                  child: Column(
                    children: [
                      Expanded(
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: TweenAnimationBuilder<double>(
                            tween: Tween<double>(
                                begin: 0, end: points[i].xp / maxXp),
                            duration: Duration(milliseconds: 500 + i * 20),
                            curve: Curves.easeOutCubic,
                            builder: (context, v, _) => FractionallySizedBox(
                              heightFactor: math.max(v, 0.025),
                              widthFactor: 1,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: points[i].xp == 0
                                      ? AppColors.border
                                      : (selected == null || selected == i)
                                          ? AppColors.orange
                                          : AppColors.orange
                                              .withValues(alpha: 0.35),
                                  borderRadius:
                                      BorderRadius.circular(month ? 3 : 8),
                                ),
                              ),
                            ),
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
        onTap: future ? null : () => onTap(p),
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
              borderRadius: BorderRadius.circular(10),
              border: isToday
                  ? Border.all(color: AppColors.navy, width: 1.6)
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