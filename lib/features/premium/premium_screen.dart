import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

import '../../core/constants/app_colors.dart';
// l10n helper file ka path apne project ke mutabiq rakhein.
import '../../core/utils/l10n_ext.dart';
import 'premium_providers.dart';
import 'premium_widgets.dart';

// ───────────────────────── Theme (orange + white) ─────────────────────────
const _orangeLight = Color(0xFFFFA24C);
const _orangeDeep = Color(0xFFFF5E1A);
const _cream = Color(0xFFFFF7F0);
const _peach = Color(0xFFFFE6D0);
const _ink = Color(0xFF2B2118);
const _muted = Color(0xFF8A7B6E);

const _orangeGradient = LinearGradient(
  colors: [_orangeLight, _orangeDeep],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);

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

List<(IconData, String, String)> _features(AppL10n l10n) => [
      (
        Icons.insights_rounded,
        l10n.premiumFeatDashboardTitle,
        l10n.premiumFeatDashboardSub,
      ),
      (
        Icons.cloud_done_rounded,
        l10n.premiumFeatCloudTitle,
        l10n.premiumFeatCloudSub,
      ),
      (
        Icons.extension_rounded,
        l10n.premiumFeatMissionsTitle,
        l10n.premiumFeatMissionsSub,
      ),
      (
        Icons.fitness_center_rounded,
        l10n.premiumFeatWorkoutsTitle,
        l10n.premiumFeatWorkoutsSub,
      ),
    ];

/// Provider ke message codes ko translate karta hai. Store ka apna error
/// text code nahi hota, wo jyun ka tyun dikhta hai.
String _msgText(AppL10n l10n, String key) => switch (key) {
      premiumMsgFailed => l10n.premiumMsgFailed,
      premiumMsgUnlocked => l10n.premiumMsgUnlocked,
      premiumMsgStartFailed => l10n.premiumMsgStartFailed,
      premiumMsgRestorePending => l10n.premiumMsgRestorePending,
      premiumMsgRestoreFailed => l10n.premiumMsgRestoreFailed,
      _ => key,
    };

class PremiumScreen extends ConsumerStatefulWidget {
  const PremiumScreen({super.key});

  @override
  ConsumerState<PremiumScreen> createState() => _PremiumScreenState();
}

class _PremiumScreenState extends ConsumerState<PremiumScreen> {
  String _selectedId = premiumYearlyId;

  Widget _planCard(AppL10n l10n, ProductDetails p, ProductDetails? monthly) {
    final String title;
    final String sub;
    var suffix = '';
    String? badge;

    switch (p.id) {
      case premiumMonthlyId:
        title = l10n.premiumPlanMonthly;
        sub = l10n.premiumMonthlySub(p.price);
        suffix = l10n.premiumSuffixMonth;
        badge = l10n.premiumBadgeFreeDays;
        break;
      case premiumYearlyId:
        title = l10n.premiumPlanYearly;
        sub = l10n.premiumYearlySub(
          '${p.currencySymbol}${(p.rawPrice / 12).toStringAsFixed(2)}',
        );
        suffix = l10n.premiumSuffixYear;
        badge = l10n.premiumBadgeBestValue;
        if (monthly != null && monthly.rawPrice > 0) {
          final save =
              ((1 - p.rawPrice / (monthly.rawPrice * 12)) * 100).round();
          if (save > 0) badge = l10n.premiumBadgeSave(save);
        }
        break;
      default:
        title = l10n.premiumPlanLifetime;
        sub = l10n.premiumLifetimeSub;
        badge = l10n.premiumBadgePayOnce;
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

  String _cta(AppL10n l10n, String? id) {
    switch (id) {
      case premiumMonthlyId:
        return l10n.premiumCtaTrial;
      case premiumLifetimeId:
        return l10n.premiumCtaLifetime;
      default:
        return l10n.premiumCtaContinue;
    }
  }

  String _legal(AppL10n l10n, ProductDetails? p) {
    switch (p?.id) {
      case premiumMonthlyId:
        return l10n.premiumLegalMonthly(p!.price);
      case premiumLifetimeId:
        return l10n.premiumLegalLifetime;
      default:
        return l10n.premiumLegalRenew;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final st = ref.watch(purchaseProvider);
    final premium = ref.watch(isPremiumProvider);
    final planId = ref.watch(premiumPlanProvider);
    final features = _features(l10n);

    ref.listen<PurchaseState>(purchaseProvider, (prev, next) {
      if (next.message != null && next.message != prev?.message) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
              SnackBar(content: Text(_msgText(l10n, next.message!))));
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

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.white, _cream, _peach],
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
                        icon: const Icon(Icons.close_rounded, color: _ink),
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
                                shaderCallback: (r) =>
                                    _orangeGradient.createShader(r),
                                child: Text(l10n.premiumTitle,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 30,
                                        fontWeight: FontWeight.w800)),
                              ),
                            ),
                            const SizedBox(height: 6),
                            _FadeIn(
                              index: 2,
                              child: Text(l10n.premiumTagline,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(color: _muted)),
                            ),
                            const SizedBox(height: 26),
                            for (var i = 0; i < features.length; i++)
                              _FadeIn(
                                index: 3 + i,
                                child: _FeatureRow(
                                  icon: features[i].$1,
                                  title: features[i].$2,
                                  sub: features[i].$3,
                                ),
                              ),
                            const SizedBox(height: 12),
                            if (premium)
                              _ActiveBox(plan: planId)
                            else if (st.loading)
                              const Padding(
                                padding: EdgeInsets.all(24),
                                child: CircularProgressIndicator(
                                    color: AppColors.orange),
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
                                  child: _planCard(l10n, ordered[i], monthly),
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
                            _PrimaryButton(
                              label: _cta(l10n, selected?.id),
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
                              child: Text(l10n.premiumRestore,
                                  style: const TextStyle(color: _muted)),
                            ),
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 250),
                              child: Text(
                                _legal(l10n, selected),
                                key: ValueKey(selected?.id),
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                    color: _muted, fontSize: 11),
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
                gradient: _orangeGradient,
                boxShadow: [
                  BoxShadow(
                    color: _orangeDeep.withValues(alpha: 0.25 + 0.25 * t),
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
              color: _orangeLight.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(13),
              border: Border.all(color: _orangeLight.withValues(alpha: 0.4)),
            ),
            child: Icon(icon, color: _orangeDeep, size: 21),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        color: _ink,
                        fontSize: 15,
                        fontWeight: FontWeight.w700)),
                Text(sub,
                    style: const TextStyle(color: _muted, fontSize: 12)),
              ],
            ),
          ),
          const Icon(Icons.check_circle_rounded,
              color: AppColors.orange, size: 20),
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
            color: selected ? Colors.white : Colors.white.withValues(alpha: 0.7),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: selected ? AppColors.orange : AppColors.border,
              width: selected ? 2 : 1,
            ),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: _orangeDeep.withValues(alpha: 0.22),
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
                  color: selected ? AppColors.orange : _muted,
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
                                color: _ink,
                                fontSize: 16,
                                fontWeight: FontWeight.w800)),
                        if (badge != null)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              gradient: _orangeGradient,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(badge!,
                                style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white)),
                          ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(sub,
                        style: const TextStyle(color: _muted, fontSize: 12)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(price,
                      style: const TextStyle(
                          color: _ink,
                          fontSize: 17,
                          fontWeight: FontWeight.w800)),
                  if (suffix.isNotEmpty)
                    Text(suffix,
                        style: const TextStyle(color: _muted, fontSize: 11)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PrimaryButton extends StatefulWidget {
  final String label;
  final bool busy;
  final VoidCallback? onTap;
  const _PrimaryButton(
      {required this.label, required this.busy, required this.onTap});

  @override
  State<_PrimaryButton> createState() => _PrimaryButtonState();
}

class _PrimaryButtonState extends State<_PrimaryButton>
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
              gradient: _orangeGradient,
              boxShadow: [
                BoxShadow(
                  color: _orangeDeep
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

  String _name(AppL10n l10n) {
    switch (plan) {
      case premiumMonthlyId:
        return l10n.premiumActiveMonthly;
      case premiumYearlyId:
        return l10n.premiumActiveYearly;
      case premiumLifetimeId:
        return l10n.premiumActiveLifetime;
      default:
        return l10n.premiumActiveDefault;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.85, end: 1),
      duration: const Duration(milliseconds: 600),
      curve: Curves.elasticOut,
      builder: (_, s, child) => Transform.scale(scale: s, child: child),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppColors.orange, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: _orangeDeep.withValues(alpha: 0.18),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            const Icon(Icons.verified_rounded,
                color: AppColors.orange, size: 34),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.premiumActiveTitle,
                      style: const TextStyle(
                          color: _ink,
                          fontWeight: FontWeight.w800,
                          fontSize: 16)),
                  Text(l10n.premiumActiveBody(_name(l10n)),
                      style: const TextStyle(color: _muted, fontSize: 13)),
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
    final l10n = context.l10n;

    return Column(
      children: [
        const Icon(Icons.storefront_rounded, color: _muted, size: 40),
        const SizedBox(height: 8),
        Text(
          l10n.premiumUnavailable,
          textAlign: TextAlign.center,
          style: const TextStyle(color: _muted),
        ),
        TextButton(
          onPressed: onRetry,
          child: Text(l10n.premiumRetry,
              style: const TextStyle(color: _orangeDeep)),
        ),
      ],
    );
  }
}

// ---------------- Chamakti dhool (orange sparkles) ----------------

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
          ..color = _orangeLight.withValues(alpha: 0.10 + 0.35 * tw)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.5),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SparklePainter old) => old.t != t;
}