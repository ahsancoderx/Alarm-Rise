import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

import '../../core/constants/app_colors.dart';
import 'premium_providers.dart';
import 'premium_widgets.dart';

void openPremium(BuildContext context) {
  Navigator.of(context).push(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) => const PremiumScreen(),
    ),
  );
}

/// Kisi bhi premium feature se pehle:
/// `if (!requirePremium(context, ref)) return;`
bool requirePremium(BuildContext context, WidgetRef ref) {
  if (ref.read(isPremiumProvider)) return true;
  openPremium(context);
  return false;
}

const _features = [
  (
    Icons.insights_rounded,
    'Advanced dashboard',
    'Insights, activity map, every section and Month view'
  ),
  (
    Icons.cloud_done_rounded,
    'Cloud backup',
    'Your progress is saved safely to your account'
  ),
  (
    Icons.extension_rounded,
    'Premium missions',
    'Gym, Item Hunt and Sky Photo alarm missions'
  ),
  (
    Icons.fitness_center_rounded,
    'Quick workouts',
    'Guided workouts with rep counting'
  ),
];

class PremiumScreen extends ConsumerStatefulWidget {
  const PremiumScreen({super.key});

  @override
  ConsumerState<PremiumScreen> createState() => _PremiumScreenState();
}

class _PremiumScreenState extends ConsumerState<PremiumScreen> {
  String _selectedId = premiumYearlyId;

  Widget _planCard(ProductDetails p, ProductDetails? monthly) {
    final String title;
    final String sub;
    var suffix = '';
    String? badge;

    switch (p.id) {
      case premiumMonthlyId:
        title = 'Monthly';
        sub = '7 days free, then ${p.price}/month';
        suffix = '/month';
        badge = '7 DAYS FREE';
        break;
      case premiumYearlyId:
        title = 'Yearly';
        sub = '${p.currencySymbol}${(p.rawPrice / 12).toStringAsFixed(2)} '
            'per month, billed yearly';
        suffix = '/year';
        badge = 'BEST VALUE';
        if (monthly != null && monthly.rawPrice > 0) {
          final save =
              ((1 - p.rawPrice / (monthly.rawPrice * 12)) * 100).round();
          if (save > 0) badge = 'SAVE $save%';
        }
        break;
      default:
        title = 'Lifetime';
        sub = 'Pay once. Yours forever.';
        badge = 'PAY ONCE';
    }

    return _PlanCard(
      title: title,
      sub: sub,
      price: p.price,
      suffix: suffix,
      badge: badge,
      selected: p.id == _selectedId,
      onTap: () {
        HapticFeedback.selectionClick();
        setState(() => _selectedId = p.id);
      },
    );
  }

  String _cta(String? id) {
    switch (id) {
      case premiumMonthlyId:
        return 'Start 7-day free trial';
      case premiumLifetimeId:
        return 'Get lifetime access';
      default:
        return 'Continue';
    }
  }

  String _legal(ProductDetails? p) {
    switch (p?.id) {
      case premiumMonthlyId:
        return 'Free for 7 days, then ${p!.price}/month. '
            'Cancel anytime in your store account.';
      case premiumLifetimeId:
        return 'One-time payment. No subscription, no renewals.';
      default:
        return 'Renews automatically. Cancel anytime in your store account.';
    }
  }

  @override
  Widget build(BuildContext context) {
    final st = ref.watch(purchaseProvider);
    final premium = ref.watch(isPremiumProvider);
    final planId = ref.watch(premiumPlanProvider);

    ref.listen<PurchaseState>(purchaseProvider, (prev, next) {
      if (next.message != null && next.message != prev?.message) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(next.message!)));
      }
    });

    final byId = {for (final p in st.products) p.id: p};
    final ordered = [
      for (final id in premiumPlanOrder)
        if (byId[id] != null) byId[id]!
    ];
    final monthly = byId[premiumMonthlyId];
    final selected =
        byId[_selectedId] ?? (ordered.isEmpty ? null : ordered.first);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0B1230), AppColors.navy, Color(0xFF1B2B66)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Stack(
          children: [
            const Positioned.fill(child: _Sparkles()),
            SafeArea(
              child: Column(
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: IconButton(
                      icon:
                          const Icon(Icons.close_rounded, color: Colors.white),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
                      child: Column(
                        children: [
                          const _CrownHeader(),
                          const SizedBox(height: 18),
                          _FadeIn(
                            index: 1,
                            child: ShaderMask(
                              shaderCallback: (r) => const LinearGradient(
                                colors: [
                                  Color(0xFFFFE9A8),
                                  AppColors.gold,
                                  AppColors.orange,
                                ],
                              ).createShader(r),
                              child: const Text('RiseQuest Premium',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 30,
                                      fontWeight: FontWeight.w800)),
                            ),
                          ),
                          const SizedBox(height: 6),
                          const _FadeIn(
                            index: 2,
                            child: Text('Wake up better. Level up every day.',
                                style: TextStyle(color: Colors.white70)),
                          ),
                          const SizedBox(height: 26),
                          for (var i = 0; i < _features.length; i++)
                            _FadeIn(
                              index: 3 + i,
                              child: _FeatureRow(
                                icon: _features[i].$1,
                                title: _features[i].$2,
                                sub: _features[i].$3,
                              ),
                            ),
                          const SizedBox(height: 12),
                          if (premium)
                            _ActiveBox(plan: planId)
                          else if (st.loading)
                            const Padding(
                              padding: EdgeInsets.all(24),
                              child: CircularProgressIndicator(
                                  color: AppColors.gold),
                            )
                          else if (ordered.isEmpty)
                            _Unavailable(
                              onRetry: () =>
                                  ref.read(purchaseProvider.notifier).load(),
                            )
                          else
                            for (var i = 0; i < ordered.length; i++)
                              _FadeIn(
                                index: 7 + i,
                                child: _planCard(ordered[i], monthly),
                              ),
                        ],
                      ),
                    ),
                  ),
                  if (!premium)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
                      child: Column(
                        children: [
                          _GoldButton(
                            label: _cta(selected?.id),
                            busy: st.busy,
                            onTap: (st.busy || selected == null)
                                ? null
                                : () => ref
                                    .read(purchaseProvider.notifier)
                                    .buy(selected),
                          ),
                          TextButton(
                            onPressed: st.busy
                                ? null
                                : () => ref
                                    .read(purchaseProvider.notifier)
                                    .restore(),
                            child: const Text('Restore purchases',
                                style: TextStyle(color: Colors.white70)),
                          ),
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 250),
                            child: Text(
                              _legal(selected),
                              key: ValueKey(selected?.id),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                  color: Colors.white38, fontSize: 11),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------- Pieces ----------------

class _FadeIn extends StatefulWidget {
  final int index;
  final Widget child;
  const _FadeIn({required this.index, required this.child});

  @override
  State<_FadeIn> createState() => _FadeInState();
}

class _FadeInState extends State<_FadeIn> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 520));
  late final Animation<double> _a =
      CurvedAnimation(parent: _c, curve: Curves.easeOutCubic);

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration(milliseconds: 90 * widget.index), () {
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
        position: Tween<Offset>(begin: const Offset(0, 0.12), end: Offset.zero)
            .animate(_a),
        child: widget.child,
      ),
    );
  }
}

class _CrownHeader extends StatefulWidget {
  const _CrownHeader();

  @override
  State<_CrownHeader> createState() => _CrownHeaderState();
}

class _CrownHeaderState extends State<_CrownHeader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 2400))
    ..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.5, end: 1),
      duration: const Duration(milliseconds: 900),
      curve: Curves.elasticOut,
      builder: (_, s, child) => Transform.scale(scale: s, child: child),
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, child) {
          final t = Curves.easeInOut.transform(_c.value);
          return Transform.translate(
            offset: Offset(0, -6 * t),
            child: Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: [AppColors.gold, AppColors.orange],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.gold.withValues(alpha: 0.25 + 0.25 * t),
                    blurRadius: 24 + 22 * t,
                    spreadRadius: 2 + 4 * t,
                  ),
                ],
              ),
              child: child,
            ),
          );
        },
        child: const Shimmer(
          child: Icon(Icons.workspace_premium_rounded,
              color: Colors.white, size: 54),
        ),
      ),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String sub;
  const _FeatureRow(
      {required this.icon, required this.title, required this.sub});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(13),
              border: Border.all(color: Colors.white12),
            ),
            child: Icon(icon, color: AppColors.gold, size: 21),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w700)),
                Text(sub,
                    style:
                        const TextStyle(color: Colors.white60, fontSize: 12)),
              ],
            ),
          ),
          const Icon(Icons.check_circle_rounded,
              color: AppColors.gold, size: 20),
        ],
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  final String title;
  final String sub;
  final String price;
  final String suffix;
  final String? badge;
  final bool selected;
  final VoidCallback onTap;

  const _PlanCard({
    required this.title,
    required this.sub,
    required this.price,
    required this.suffix,
    required this.selected,
    required this.onTap,
    this.badge,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedScale(
        scale: selected ? 1.02 : 1,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutBack,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutCubic,
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: selected ? 0.14 : 0.05),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: selected ? AppColors.gold : Colors.white24,
              width: selected ? 2 : 1,
            ),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: AppColors.gold.withValues(alpha: 0.28),
                      blurRadius: 22,
                      offset: const Offset(0, 8),
                    ),
                  ]
                : const [],
          ),
          child: Row(
            children: [
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
                child: Icon(
                  selected
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked_rounded,
                  key: ValueKey(selected),
                  color: selected ? AppColors.gold : Colors.white54,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        Text(title,
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w800)),
                        if (badge != null)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: AppColors.gold,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(badge!,
                                style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.black87)),
                          ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(sub,
                        style: const TextStyle(
                            color: Colors.white60, fontSize: 12)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(price,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.w800)),
                  if (suffix.isNotEmpty)
                    Text(suffix,
                        style: const TextStyle(
                            color: Colors.white54, fontSize: 11)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GoldButton extends StatefulWidget {
  final String label;
  final bool busy;
  final VoidCallback? onTap;
  const _GoldButton(
      {required this.label, required this.busy, required this.onTap});

  @override
  State<_GoldButton> createState() => _GoldButtonState();
}

class _GoldButtonState extends State<_GoldButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1600))
    ..repeat(reverse: true);
  bool _down = false;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    return Opacity(
      opacity: enabled || widget.busy ? 1 : 0.5,
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, child) => AnimatedScale(
          scale: _down ? 0.97 : 1,
          duration: const Duration(milliseconds: 120),
          child: Container(
            height: 58,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              gradient: const LinearGradient(
                colors: [AppColors.gold, AppColors.orange],
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.gold
                      .withValues(alpha: enabled ? 0.25 + 0.2 * _c.value : 0),
                  blurRadius: 16 + 14 * _c.value,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: child,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: widget.onTap == null
                ? null
                : () {
                    HapticFeedback.mediumImpact();
                    widget.onTap!();
                  },
            onHighlightChanged: (v) => setState(() => _down = v),
            child: Center(
              child: widget.busy
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                          strokeWidth: 2.5, color: Colors.white),
                    )
                  : Shimmer(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 200),
                        child: Text(widget.label,
                            key: ValueKey(widget.label),
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 17,
                                fontWeight: FontWeight.w800)),
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ActiveBox extends StatelessWidget {
  final String? plan;
  const _ActiveBox({this.plan});

  String get _name {
    switch (plan) {
      case premiumMonthlyId:
        return 'Monthly plan';
      case premiumYearlyId:
        return 'Yearly plan';
      case premiumLifetimeId:
        return 'Lifetime access';
      default:
        return 'Premium';
    }
  }

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.85, end: 1),
      duration: const Duration(milliseconds: 600),
      curve: Curves.elasticOut,
      builder: (_, s, child) => Transform.scale(scale: s, child: child),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppColors.gold),
        ),
        child: Row(
          children: [
            const Icon(Icons.verified_rounded, color: AppColors.gold, size: 34),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Premium is active',
                      style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 16)),
                  Text('$_name. Thank you for supporting RiseQuest!',
                      style: const TextStyle(
                          color: Colors.white70, fontSize: 13)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Unavailable extends StatelessWidget {
  final VoidCallback onRetry;
  const _Unavailable({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Icon(Icons.storefront_rounded, color: Colors.white54, size: 40),
        const SizedBox(height: 8),
        const Text(
          'Plans could not be loaded. Check your internet and that the app is installed from Google Play / TestFlight.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white70),
        ),
        TextButton(onPressed: onRetry, child: const Text('Retry')),
      ],
    );
  }
}

// ---------------- Sonay jaisi chamakti dhool ----------------

class _Dot {
  final double x, y, r;
  final int speed;
  const _Dot(this.x, this.y, this.r, this.speed);
}

class _Sparkles extends StatefulWidget {
  const _Sparkles();

  @override
  State<_Sparkles> createState() => _SparklesState();
}

class _SparklesState extends State<_Sparkles>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(seconds: 16))
    ..repeat();
  late final List<_Dot> _dots = () {
    final rng = math.Random(7);
    return List.generate(
      28,
      (_) => _Dot(rng.nextDouble(), rng.nextDouble(),
          1.2 + rng.nextDouble() * 2.4, 1 + rng.nextInt(2)),
    );
  }();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _c,
          builder: (_, __) => CustomPaint(
            painter: _SparklePainter(_dots, _c.value),
            size: Size.infinite,
          ),
        ),
      ),
    );
  }
}

class _SparklePainter extends CustomPainter {
  final List<_Dot> dots;
  final double t;
  _SparklePainter(this.dots, this.t);

  @override
  void paint(Canvas canvas, Size size) {
    for (final d in dots) {
      final y = ((d.y - t * d.speed) % 1.0) * size.height;
      final x = d.x * size.width +
          math.sin(2 * math.pi * t * d.speed + d.y * 9) * 14;
      final tw = 0.5 + 0.5 * math.sin(2 * math.pi * 3 * t + d.x * 20);
      canvas.drawCircle(
        Offset(x, y),
        d.r,
        Paint()
          ..color = AppColors.gold.withValues(alpha: 0.12 + 0.45 * tw)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.5),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SparklePainter old) => old.t != t;
}