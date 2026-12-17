import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/l10n_ext.dart';

/// Phone ko left-right hilao. Har direction change = 1 swing.
class ShakeMission extends StatefulWidget {
  final int swings;
  final VoidCallback onSolved;

  const ShakeMission({super.key, required this.swings, required this.onSolved});

  @override
  State<ShakeMission> createState() => _ShakeMissionState();
}

class _ShakeMissionState extends State<ShakeMission>
    with SingleTickerProviderStateMixin {
  /// Kam karo to aasaan, zyada karo to mushkil.
  static const _threshold = 7.0;
  static const _minGap = Duration(milliseconds: 120);

  late final AnimationController _hint = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 650),
  )..repeat(reverse: true);

  StreamSubscription<AccelerometerEvent>? _sub;
  Timer? _sensorCheck;
  DateTime _last = DateTime(0);
  double? _gravityX; // gravity ko alag karne ke liye
  int _count = 0;
  int _direction = 0; // -1 left, 1 right
  bool _noSensor = false;
  bool _done = false;

  int get _goal => widget.swings < 1 ? 30 : widget.swings;

  @override
  void initState() {
    super.initState();
    // Raw accelerometer: taqreeban har phone mein hota hai
    _sub = accelerometerEventStream(
      samplingPeriod: SensorInterval.gameInterval,
    ).listen(
      _onMotion,
      onError: (Object e) {
        debugPrint('SHAKE sensor error: $e');
        _fallback();
      },
      cancelOnError: true,
    );
    // Sensor se kuch na aaye to user alarm mein phans na jaye
    _sensorCheck = Timer(const Duration(seconds: 6), _fallback);
  }

  @override
  void dispose() {
    _sub?.cancel();
    _sensorCheck?.cancel();
    _hint.dispose();
    super.dispose();
  }

  void _fallback() {
    if (mounted) setState(() => _noSensor = true);
  }

  void _onMotion(AccelerometerEvent e) {
    _sensorCheck?.cancel();
    if (_done) return;
    if (_noSensor) setState(() => _noSensor = false);

    final g = _gravityX = (_gravityX ?? e.x) * 0.9 + e.x * 0.1;
    final x = e.x - g; // sirf left-right harkat
    if (x.abs() < _threshold) return;

    final dir = x > 0 ? 1 : -1;
    final now = DateTime.now();
    if (dir == _direction || now.difference(_last) < _minGap) return;
    _direction = dir;
    _last = now;

    HapticFeedback.mediumImpact();
    setState(() => _count++);
    if (_count >= _goal) _finish();
  }

  Future<void> _finish() async {
    setState(() => _done = true);
    _hint.stop();
    HapticFeedback.heavyImpact();
    await Future.delayed(const Duration(milliseconds: 900));
    if (mounted) widget.onSolved();
  }

  Widget _arrow(IconData icon, bool lit) => AnimatedScale(
        scale: lit ? 1.35 : 1,
        duration: const Duration(milliseconds: 150),
        child: Icon(icon,
            size: 44, color: lit ? AppColors.orange : AppColors.border),
      );

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;

    return Column(
      children: [
        const SizedBox(height: 16),
        Text(
          l.shakeInstruction,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        Text(l.shakeHold,
            style: const TextStyle(color: AppColors.textSecondary)),
        const SizedBox(height: 28),
        TweenAnimationBuilder<double>(
          tween: Tween(end: (_count / _goal).clamp(0.0, 1.0)),
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          builder: (_, v, child) => SizedBox.square(
            dimension: 220,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CircularProgressIndicator(
                  value: v,
                  strokeWidth: 16,
                  strokeCap: StrokeCap.round,
                  color: _done ? AppColors.gold : AppColors.orange,
                  backgroundColor: AppColors.border,
                ),
                child!,
              ],
            ),
          ),
          child: Center(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 160),
              transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
              child: _done
                  ? const Icon(Icons.check_circle_rounded,
                      key: ValueKey('done'), size: 110, color: AppColors.gold)
                  : Column(
                      key: ValueKey(_count),
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('$_count',
                            style: const TextStyle(
                                fontSize: 64,
                                fontWeight: FontWeight.w900,
                                height: 1)),
                        Text('/ $_goal',
                            textDirection: TextDirection.ltr,
                            style: const TextStyle(
                                fontSize: 18,
                                color: AppColors.textSecondary)),
                      ],
                    ),
            ),
          ),
        ),
        const SizedBox(height: 28),
        // Left/right Arabic mein bhi ulta na ho
        Directionality(
          textDirection: TextDirection.ltr,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _arrow(Icons.keyboard_double_arrow_left_rounded,
                  _direction == -1),
              AnimatedBuilder(
                animation: _hint,
                builder: (_, child) {
                  final t = Curves.easeInOut.transform(_hint.value) * 2 - 1;
                  return Transform.translate(
                    offset: Offset(28 * t, 0),
                    child: Transform.rotate(
                        angle: t * math.pi / 10, child: child),
                  );
                },
                child: const Icon(Icons.smartphone_rounded,
                    size: 80, color: AppColors.orange),
              ),
              _arrow(Icons.keyboard_double_arrow_right_rounded,
                  _direction == 1),
            ],
          ),
        ),
        if (_noSensor && !_done) ...[
          const SizedBox(height: 24),
          Text(l.shakeNoSensor, textAlign: TextAlign.center),
          const SizedBox(height: 8),
          FilledButton(onPressed: widget.onSolved, child: Text(l.dismiss)),
        ],
      ],
    );
  }
}