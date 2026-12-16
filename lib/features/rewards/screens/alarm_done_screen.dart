import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

// l10n helper file ka path apne project ke mutabiq rakhein.
import '../../../core/utils/l10n_ext.dart';
import '../services/rewards_service.dart';

// ───────────────────────── Theme (orange + white) ─────────────────────────
const _orangeLight = Color(0xFFFFA24C);
const _orangeDeep = Color(0xFFFF5E1A);
const _amber = Color(0xFFFFC27A);
const _peach = Color(0xFFFFE6D0);
const _ink = Color(0xFF2B2118);
const _muted = Color(0xFF8A7B6E);

const _orangeGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [_orangeLight, _orangeDeep],
);

const _sparkColors = [_orangeLight, _orangeDeep, _amber, Color(0xFFFFD84D)];

class AlarmDoneScreen extends StatefulWidget {
  final AwardResult? result;
  const AlarmDoneScreen({super.key, this.result});

  @override
  State<AlarmDoneScreen> createState() => _AlarmDoneScreenState();
}

class _AlarmDoneScreenState extends State<AlarmDoneScreen>
    with TickerProviderStateMixin {
  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  );
  late final AnimationController _ambient = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 40),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations) {
      _intro.value = 1;
      _ambient.stop();
    } else {
      if (!_intro.isCompleted) _intro.forward();
      if (!_ambient.isAnimating) _ambient.repeat();
    }
  }

  @override
  void dispose() {
    _intro.dispose();
    _ambient.dispose();
    super.dispose();
  }

  /// Progress of one slice of the intro timeline.
  double _seg(double from, double to, [Curve curve = Curves.easeOutCubic]) =>
      curve.transform(((_intro.value - from) / (to - from)).clamp(0.0, 1.0));

  Widget _reveal(double from, Widget child) {
    final t = _seg(from, from + 0.25);
    return Opacity(
      opacity: t,
      child: Transform.translate(offset: Offset(0, 24 * (1 - t)), child: child),
    );
  }

  Widget _orangeText(String text, double size) => ShaderMask(
        blendMode: BlendMode.srcIn,
        shaderCallback: _orangeGradient.createShader,
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: size, fontWeight: FontWeight.w900),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final r = widget.result;
    final l10n = context.l10n;

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(0, -0.45),
              radius: 1.15,
              colors: [Colors.white, _peach],
            ),
          ),
          child: SafeArea(
            child: LayoutBuilder(
              builder: (context, box) => SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: box.maxHeight),
                  child: Padding(
                    padding: const EdgeInsets.all(28),
                    child: AnimatedBuilder(
                      animation: _intro,
                      builder: (context, _) => Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Center(
                            child: SizedBox.square(
                              dimension: 240,
                              child: AnimatedBuilder(
                                animation: Listenable.merge([_intro, _ambient]),
                                builder: (context, _) => CustomPaint(
                                  painter: _MedallionPainter(
                                    pop: _seg(0, 0.35, Curves.easeOutBack),
                                    ring: _seg(0.1, 0.45),
                                    check: _seg(0.35, 0.55),
                                    burst: _seg(0.45, 1),
                                    turn: _ambient.value,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          _reveal(
                            0.3,
                            Text(
                              l10n.alarmDoneTitle,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: _ink,
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          if (r != null && r.xp > 0) ...[
                            _reveal(
                              0.45,
                              _orangeText(
                                l10n.alarmDoneXp(
                                    (r.xp * _seg(0.45, 0.85)).round()),
                                52,
                              ),
                            ),
                            const SizedBox(height: 8),
                            _reveal(0.55, _coins(l10n.alarmDoneCoins(r.coins))),
                          ] else
                            _reveal(
                              0.45,
                              _orangeText(l10n.alarmDoneGoodMorning, 28),
                            ),
                          if (r != null) ...[
                            const SizedBox(height: 24),
                            _reveal(
                                0.65, _streak(l10n.alarmDoneStreak(r.streak))),
                            if (r.leveledUp) ...[
                              const SizedBox(height: 16),
                              _reveal(
                                0.72,
                                _levelUp(l10n.alarmDoneLevelUp(r.level)),
                              ),
                            ],
                          ],
                          const SizedBox(height: 40),
                          _reveal(0.75, _button(l10n.alarmDoneContinue)),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _coins(String label) => Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.monetization_on_rounded,
              color: _orangeLight, size: 22),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: _muted,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      );

  Widget _streak(String label) => Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(40),
            color: Colors.white,
            border: Border.all(color: _orangeLight.withValues(alpha: 0.5)),
            boxShadow: [
              BoxShadow(
                color: _orangeDeep.withValues(alpha: 0.15),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.local_fire_department_rounded,
                  color: _orangeDeep),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  style: const TextStyle(
                    color: _ink,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      );

  Widget _levelUp(String label) => Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          decoration: BoxDecoration(
            gradient: _orangeGradient,
            borderRadius: BorderRadius.circular(30),
            boxShadow: [
              BoxShadow(
                color: _orangeDeep.withValues(alpha: 0.35),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.star_rounded, color: Colors.white),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
      );

  Widget _button(String label) => Container(
        height: 56,
        decoration: BoxDecoration(
          gradient: _orangeGradient,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: _orangeDeep.withValues(alpha: 0.35),
              blurRadius: 22,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: Colors.transparent,
            foregroundColor: Colors.white,
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
          ),
          onPressed: () => context.go('/home'),
          child: Text(
            label,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
        ),
      );
}

/// Sunrise rays, an orange medallion, a drawn check and a single spark burst.
class _MedallionPainter extends CustomPainter {
  final double pop, ring, check, burst, turn;

  const _MedallionPainter({
    required this.pop,
    required this.ring,
    required this.check,
    required this.burst,
    required this.turn,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    Offset polar(double angle, double radius) =>
        c + Offset(math.cos(angle), math.sin(angle)) * radius;

    // rotating sunrise rays
    final ray = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 3
      ..color = _orangeLight.withValues(alpha: 0.45 * ring);
    for (var i = 0; i < 36; i++) {
      final a = (i / 36 + turn) * math.pi * 2;
      canvas.drawLine(polar(a, 84), polar(a, i.isEven ? 112 : 98), ray);
    }

    // glow + disc
    final disc = Rect.fromCircle(center: c, radius: 66 * pop);
    canvas.drawCircle(
      c,
      66 * pop,
      Paint()
        ..color = _orangeDeep.withValues(alpha: 0.4)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 24),
    );
    canvas.drawCircle(
        c, 66 * pop, Paint()..shader = _orangeGradient.createShader(disc));

    // inner highlight ring for depth
    canvas.drawCircle(
      c,
      54 * pop,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = Colors.white.withValues(alpha: 0.35),
    );

    // outer progress ring
    canvas.drawArc(
      Rect.fromCircle(center: c, radius: 76),
      -math.pi / 2,
      math.pi * 2 * ring,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round
        ..color = _orangeLight,
    );

    // drawn check (white)
    if (check > 0) {
      final path = Path()
        ..moveTo(c.dx - 28, c.dy + 2)
        ..lineTo(c.dx - 8, c.dy + 22)
        ..lineTo(c.dx + 30, c.dy - 18);
      final metric = path.computeMetrics().first;
      canvas.drawPath(
        metric.extractPath(0, metric.length * check),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 10
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..color = Colors.white,
      );
    }

    // confetti-style spark burst (orange / amber / yellow)
    if (burst > 0 && burst < 1) {
      for (var i = 0; i < 28; i++) {
        final a = i * 2.39996; // golden angle: even, organic spread
        final distance = 70 + burst * (50 + (i % 5) * 14);
        final spark = Paint()
          ..color =
              _sparkColors[i % _sparkColors.length].withValues(alpha: 1 - burst);
        canvas.drawCircle(
            polar(a, distance), (2.5 + i % 3) * (1 - burst * 0.5), spark);
      }
    }
  }

  @override
  bool shouldRepaint(_MedallionPainter old) =>
      old.pop != pop ||
      old.ring != ring ||
      old.check != check ||
      old.burst != burst ||
      old.turn != turn;
}