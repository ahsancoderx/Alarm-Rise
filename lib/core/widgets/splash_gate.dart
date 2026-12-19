import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../router/app_router.dart';

/// App ke upar animated splash dikhata hai, phir fade hota hai.
/// Alarm bajne par (/ring) splash foran hat jata hai, taake alarm ruke nahi.
class SplashGate extends StatefulWidget {
  final Widget child;
  const SplashGate({super.key, required this.child});

  @override
  State<SplashGate> createState() => _SplashGateState();
}

class _SplashGateState extends State<SplashGate> with TickerProviderStateMixin {
  static bool _shown = false; // sirf app start par ek baar

  late bool _show;
  late final AnimationController _intro; // logo / text entrance
  late final AnimationController _loop; // rays + ripples (repeat)

  bool get _onRing =>
      appRouter.routeInformationProvider.value.uri.path.startsWith('/ring');

  void _routeChanged() {
    if (_show && _onRing && mounted) _hide();
  }

  void _hide() {
    setState(() => _show = false);
    _loop.stop();
  }

  @override
  void initState() {
    super.initState();
    _show = !_shown && !_onRing;
    _shown = true;

    _intro = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1800));
    _loop = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 2400));

    if (_show) {
      appRouter.routeInformationProvider.addListener(_routeChanged);
      _loop.repeat();
      // Animation aur timer pehle frame ke BAAD shuru hon, taake debug mode
      // ki slow loading mein splash jaldi gayab na ho jaye.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !_show) return;
        _intro.forward();
        Future.delayed(const Duration(milliseconds: 3200), () {
          if (mounted && _show) _hide();
        });
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_show) {
      precacheImage(const AssetImage('assets/images/logo.png'), context,
          onError: (_, _) {});
    }
  }

  @override
  void dispose() {
    appRouter.routeInformationProvider.removeListener(_routeChanged);
    _intro.dispose();
    _loop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        widget.child,
        Positioned.fill(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 500),
            child: _show
                ? _SplashView(
                    key: const ValueKey('splash'),
                    intro: _intro,
                    loop: _loop,
                  )
                : const SizedBox.shrink(key: ValueKey('none')),
          ),
        ),
      ],
    );
  }
}

class _SplashView extends StatelessWidget {
  final AnimationController intro;
  final AnimationController loop;
  const _SplashView({super.key, required this.intro, required this.loop});

  // Logo wala orange (white background ke upar)
  static const _orange = Color(0xFFFF7A1A);
  static const _tagline = Color(0xFF6B7280);

  @override
  Widget build(BuildContext context) {
    final logoScale = CurvedAnimation(
      parent: intro,
      curve: const Interval(0.0, 0.5, curve: Curves.elasticOut),
    );
    final logoFade = CurvedAnimation(
      parent: intro,
      curve: const Interval(0.0, 0.25, curve: Curves.easeOut),
    );
    // Alarm-ring wiggle after the logo pops in
    final ring = CurvedAnimation(
      parent: intro,
      curve: const Interval(0.45, 0.85, curve: Curves.linear),
    );
    final titleFade = CurvedAnimation(
      parent: intro,
      curve: const Interval(0.5, 0.8, curve: Curves.easeOut),
    );
    final tagFade = CurvedAnimation(
      parent: intro,
      curve: const Interval(0.65, 1.0, curve: Curves.easeOut),
    );
    final titleSlide = Tween(begin: const Offset(0, 0.5), end: Offset.zero)
        .animate(titleFade);
    final tagSlide =
        Tween(begin: const Offset(0, 0.8), end: Offset.zero).animate(tagFade);

    return Material(
      child: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(color: Colors.white),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo + sun rays + ripples
            SizedBox(
              width: 320,
              height: 320,
              child: Stack(
                alignment: Alignment.center,
                clipBehavior: Clip.none,
                children: [
                  AnimatedBuilder(
                    animation: Listenable.merge([intro, loop]),
                    builder: (_, _) => Opacity(
                      opacity: logoFade.value,
                      child: CustomPaint(
                        size: const Size(320, 320),
                        painter: _BurstPainter(loop.value),
                      ),
                    ),
                  ),
                  AnimatedBuilder(
                    animation: Listenable.merge([intro, loop]),
                    builder: (_, _) {
                      final t = ring.value;
                      // dying sine wiggle = alarm bell shake
                      final angle =
                          math.sin(t * math.pi * 8) * 0.12 * (1 - t);
                      final glow =
                          0.25 + 0.2 * math.sin(loop.value * math.pi * 2);
                      return Opacity(
                        opacity: logoFade.value,
                        child: Transform.rotate(
                          angle: angle,
                          child: Transform.scale(
                            scale: 0.4 + 0.6 * logoScale.value,
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(34),
                                boxShadow: [
                                  BoxShadow(
                                    color: _orange.withValues(alpha: glow * 0.5),
                                    blurRadius: 40,
                                    spreadRadius: 4,
                                  ),
                                  BoxShadow(
                                    color:
                                        Colors.black.withValues(alpha: 0.14),
                                    blurRadius: 24,
                                    offset: const Offset(0, 12),
                                  ),
                                ],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(34),
                                // slight zoom hides the logo's white canvas corners
                                child: Transform.scale(
                                  scale: 1.08,
                                  child: Image.asset(
                                    'assets/images/logo.png',
                                    width: 160,
                                    height: 160,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, _, _) => Container(
                                      width: 160,
                                      height: 160,
                                      color: Colors.white,
                                      child: const Icon(Icons.alarm,
                                          size: 90, color: _orange),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            FadeTransition(
              opacity: titleFade,
              child: SlideTransition(
                position: titleSlide,
                child: const Text('DaySpark',
                    style: TextStyle(
                        color: _orange,
                        fontSize: 36,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5)),
              ),
            ),
            const SizedBox(height: 8),
            FadeTransition(
              opacity: tagFade,
              child: SlideTransition(
                position: tagSlide,
                child: const Text('Wake up. Level up.',
                    style: TextStyle(
                        color: _tagline,
                        fontSize: 15,
                        letterSpacing: 1.2)),
              ),
            ),
            const SizedBox(height: 48),
            FadeTransition(
              opacity: tagFade,
              child: SizedBox(
                width: 140,
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: const Duration(milliseconds: 2600),
                  curve: Curves.easeInOut,
                  builder: (_, v, _) => ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: v,
                      minHeight: 5,
                      color: _orange,
                      backgroundColor: Color(0x33FF7A1A),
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

/// Slowly rotating sun rays + expanding "alarm sound" ripples.
class _BurstPainter extends CustomPainter {
  final double t; // 0..1 repeating
  _BurstPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);

    // Ripples (3 rings, staggered)
    for (var i = 0; i < 3; i++) {
      final p = (t + i / 3) % 1.0;
      final radius = 90 + 90 * p;
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = const Color(0xFFFF7A1A).withValues(alpha: 0.35 * (1 - p));
      canvas.drawCircle(c, radius, paint);
    }

    // Rays: 12 rays, rotating 30deg per loop => seamless
    const count = 12;
    final rot = t * (2 * math.pi / count);
    final rayPaint = Paint()
      ..color = const Color(0xFFFF7A1A).withValues(alpha: 0.6)
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < count; i++) {
      final a = rot + i * 2 * math.pi / count;
      final dir = Offset(math.cos(a), math.sin(a));
      canvas.drawLine(c + dir * 112, c + dir * 134, rayPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _BurstPainter old) => old.t != t;
}