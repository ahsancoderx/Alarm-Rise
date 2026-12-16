import 'dart:ui' show ImageFilter;
import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
// l10n helper file ka path apne project ke mutabiq rakhein.
import '../../core/utils/l10n_ext.dart';

const _orangeLight = Color(0xFFFFA24C);
const _orangeDeep = Color(0xFFFF5E1A);
const _ink = Color(0xFF2B2118);

/// Upar se guzarti hui chamak.
class Shimmer extends StatefulWidget {
  final Widget child;
  final Duration period;
  const Shimmer(
      {super.key,
      required this.child,
      this.period = const Duration(milliseconds: 2400)});

  @override
  State<Shimmer> createState() => _ShimmerState();
}

class _ShimmerState extends State<Shimmer> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: widget.period)..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      child: widget.child,
      builder: (_, child) => ShaderMask(
        blendMode: BlendMode.srcATop,
        shaderCallback: (r) => LinearGradient(
          begin: Alignment(-1.6 + 3 * _c.value, -0.3),
          end: Alignment(-0.6 + 3 * _c.value, 0.3),
          colors: [
            Colors.white.withValues(alpha: 0),
            Colors.white.withValues(alpha: 0.6),
            Colors.white.withValues(alpha: 0),
          ],
          stops: const [0, 0.5, 1],
        ).createShader(r),
        child: child,
      ),
    );
  }
}

/// Chhota "PRO" tag.
class PremiumBadge extends StatelessWidget {
  final bool small;
  const PremiumBadge({super.key, this.small = false});

  @override
  Widget build(BuildContext context) {
    return Shimmer(
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: small ? 5 : 7, vertical: 2),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          gradient: const LinearGradient(
            colors: [_orangeLight, _orangeDeep],
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.workspace_premium_rounded,
                size: small ? 10 : 12, color: Colors.white),
            const SizedBox(width: 3),
            Text('PRO',
                style: TextStyle(
                    fontSize: small ? 9 : 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                    color: Colors.white)),
          ],
        ),
      ),
    );
  }
}

/// Free user ko content blur dikhata hai, upar Unlock card.
class PremiumGate extends StatelessWidget {
  final bool locked;
  final Widget child;
  final String title;
  final String subtitle;
  final VoidCallback onUnlock;

  const PremiumGate({
    super.key,
    required this.locked,
    required this.child,
    required this.title,
    required this.subtitle,
    required this.onUnlock,
  });

  @override
  Widget build(BuildContext context) {
    if (!locked) return child;
    final bg = Theme.of(context).scaffoldBackgroundColor;

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 230),
        child: Stack(
          children: [
            ImageFiltered(
              imageFilter: ImageFilter.blur(
                  sigmaX: 7, sigmaY: 7, tileMode: TileMode.decal),
              child: IgnorePointer(child: child),
            ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      bg.withValues(alpha: 0.35),
                      bg.withValues(alpha: 0.8),
                    ],
                  ),
                ),
                child: Center(
                  child: _GateCard(
                      title: title, subtitle: subtitle, onUnlock: onUnlock),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GateCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback onUnlock;
  const _GateCard(
      {required this.title, required this.subtitle, required this.onUnlock});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOutCubic,
      builder: (_, v, child) => Opacity(
        opacity: v,
        child: Transform.translate(offset: Offset(0, 14 * (1 - v)), child: child),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0.5, end: 1),
              duration: const Duration(milliseconds: 900),
              curve: Curves.elasticOut,
              builder: (_, s, child) => Transform.scale(scale: s, child: child),
              child: Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [_orangeLight, _orangeDeep],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                        color: _orangeDeep.withValues(alpha: 0.4),
                        blurRadius: 18),
                  ],
                ),
                child: const Shimmer(
                  child: Icon(Icons.workspace_premium_rounded,
                      color: Colors.white, size: 28),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 16, fontWeight: FontWeight.w800, color: _ink)),
            const SizedBox(height: 4),
            Text(subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 13, color: AppColors.textSecondary)),
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: onUnlock,
              icon: const Icon(Icons.lock_open_rounded, size: 18),
              label: Text(l10n.premiumUnlockButton,
                  style: const TextStyle(fontWeight: FontWeight.w800)),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.orange,
                foregroundColor: Colors.white,
                shape: const StadiumBorder(),
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}