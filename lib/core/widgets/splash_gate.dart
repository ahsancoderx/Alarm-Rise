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
  late final AnimationController _intro;
  late final AnimationController _pulse;

  bool get _onRing =>
      appRouter.routeInformationProvider.value.uri.path.startsWith('/ring');

  void _routeChanged() {
    if (_show && _onRing && mounted) _hide();
  }

  void _hide() {
    setState(() => _show = false);
    _pulse.stop();
  }

  @override
  void initState() {
    super.initState();
    _show = !_shown && !_onRing;
    _shown = true;

    _intro = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1500));
    _pulse = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1400));

    if (_show) {
      appRouter.routeInformationProvider.addListener(_routeChanged);
      _intro.forward();
      _pulse.repeat(reverse: true);
      Future.delayed(const Duration(milliseconds: 2600), () {
        if (mounted && _show) _hide();
      });
    }
  }

  @override
  void dispose() {
    appRouter.routeInformationProvider.removeListener(_routeChanged);
    _intro.dispose();
    _pulse.dispose();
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
                    pulse: _pulse,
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
  final AnimationController pulse;
  const _SplashView({super.key, required this.intro, required this.pulse});

  static const _top = Color(0xFFFF7A1A); // native splash wala same color
  static const _bottom = Color(0xFFF59E0B);

  @override
  Widget build(BuildContext context) {
    final logoScale = CurvedAnimation(
      parent: intro,
      curve: const Interval(0.0, 0.6, curve: Curves.elasticOut),
    );
    final logoFade = CurvedAnimation(
      parent: intro,
      curve: const Interval(0.0, 0.3, curve: Curves.easeOut),
    );
    final textFade = CurvedAnimation(
      parent: intro,
      curve: const Interval(0.5, 0.9, curve: Curves.easeOut),
    );
    final textSlide =
        Tween(begin: const Offset(0, 0.4), end: Offset.zero).animate(textFade);

    return Material(
      child: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [_top, _bottom],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedBuilder(
              animation: Listenable.merge([intro, pulse]),
              builder: (_, _) {
                final glow = 0.25 + 0.25 * pulse.value;
                return Opacity(
                  opacity: logoFade.value,
                  child: Transform.scale(
                    scale: 0.5 + 0.5 * logoScale.value,
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(36),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.white.withValues(alpha: glow),
                            blurRadius: 40 + 30 * pulse.value,
                            spreadRadius: 2 + 6 * pulse.value,
                          ),
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.2),
                            blurRadius: 24,
                            offset: const Offset(0, 12),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(36),
                        child: Image.asset(
                          'assets/images/logo.png',
                          width: 150,
                          height: 150,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 32),
            FadeTransition(
              opacity: textFade,
              child: SlideTransition(
                position: textSlide,
                child: const Column(
                  children: [
                    Text('RiseQuest',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 34,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.5)),
                    SizedBox(height: 6),
                    Text('Wake up. Level up.',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            letterSpacing: 1)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 48),
            FadeTransition(
              opacity: textFade,
              child: SizedBox(
                width: 140,
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: const Duration(milliseconds: 2300),
                  curve: Curves.easeInOut,
                  builder: (_, v, _) => ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: v,
                      minHeight: 5,
                      color: Colors.white,
                      backgroundColor: Colors.white30,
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