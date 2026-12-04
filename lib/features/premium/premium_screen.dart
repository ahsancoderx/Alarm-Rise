import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

import '../../core/constants/app_colors.dart';
import 'premium_providers.dart';

/// Kisi bhi premium feature se pehle ye lagayein:
/// `if (!requirePremium(context, ref)) return;`
bool requirePremium(BuildContext context, WidgetRef ref) {
  if (ref.read(isPremiumProvider)) return true;
  Navigator.of(context).push(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) => const PremiumScreen(),
    ),
  );
  return false;
}

const _features = [
  (Icons.music_note_rounded, 'All alarm tones'),
  (Icons.extension_rounded, 'Every mission type, unlimited alarms'),
  (Icons.insights_rounded, 'Advanced dashboard and insights'),
  (Icons.cloud_sync_rounded, 'Cloud backup and sync'),
  (Icons.block_rounded, 'No ads'),
];

class PremiumScreen extends ConsumerStatefulWidget {
  const PremiumScreen({super.key});

  @override
  ConsumerState<PremiumScreen> createState() => _PremiumScreenState();
}

class _PremiumScreenState extends ConsumerState<PremiumScreen> {
  String? _selectedId;

  @override
  Widget build(BuildContext context) {
    final st = ref.watch(purchaseProvider);
    final premium = ref.watch(isPremiumProvider);

    ref.listen<PurchaseState>(purchaseProvider, (prev, next) {
      if (next.message != null && next.message != prev?.message) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(next.message!)));
      }
    });

    final products = st.products;
    ProductDetails? selected;
    if (products.isNotEmpty) {
      selected = products.firstWhere(
        (p) => p.id == (_selectedId ?? premiumYearlyId),
        orElse: () => products.last,
      );
    }

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.navy, Color(0xFF1B2B66)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  icon: const Icon(Icons.close_rounded, color: Colors.white),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
                  child: Column(
                    children: [
                      TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0.6, end: 1),
                        duration: const Duration(milliseconds: 700),
                        curve: Curves.elasticOut,
                        builder: (_, v, child) =>
                            Transform.scale(scale: v, child: child),
                        child: Container(
                          width: 92,
                          height: 92,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: const LinearGradient(
                              colors: [AppColors.gold, AppColors.orange],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.gold.withValues(alpha: 0.4),
                                blurRadius: 30,
                              ),
                            ],
                          ),
                          child: const Icon(Icons.workspace_premium_rounded,
                              color: Colors.white, size: 50),
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Text('RiseQuest Premium',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 28,
                              fontWeight: FontWeight.w800)),
                      const SizedBox(height: 6),
                      const Text('Wake up better, every single day.',
                          style: TextStyle(color: Colors.white70)),
                      const SizedBox(height: 26),
                      for (final f in _features)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: Row(
                            children: [
                              Container(
                                width: 38,
                                height: 38,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child:
                                    Icon(f.$1, color: AppColors.gold, size: 20),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Text(f.$2,
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600)),
                              ),
                              const Icon(Icons.check_rounded,
                                  color: AppColors.gold, size: 20),
                            ],
                          ),
                        ),
                      const SizedBox(height: 14),
                      if (premium)
                        const _ActiveBox()
                      else if (st.loading)
                        const Padding(
                          padding: EdgeInsets.all(24),
                          child: CircularProgressIndicator(color: Colors.white),
                        )
                      else if (products.isEmpty)
                        _Unavailable(
                          onRetry: () =>
                              ref.read(purchaseProvider.notifier).load(),
                        )
                      else
                        for (final p in products)
                          _PlanCard(
                            title: p.id == premiumYearlyId ? 'Yearly' : 'Monthly',
                            price: p.price,
                            sub: p.id == premiumYearlyId
                                ? 'Billed yearly'
                                : 'Billed monthly',
                            badge: p.id == premiumYearlyId ? 'BEST VALUE' : null,
                            selected: p.id == selected?.id,
                            onTap: () => setState(() => _selectedId = p.id),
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
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: FilledButton(
                          onPressed: (st.busy || selected == null)
                              ? null
                              : () => ref
                                  .read(purchaseProvider.notifier)
                                  .buy(selected!),
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.orange,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18)),
                          ),
                          child: st.busy
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2.5, color: Colors.white),
                                )
                              : const Text('Continue',
                                  style: TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w800)),
                        ),
                      ),
                      TextButton(
                        onPressed: st.busy
                            ? null
                            : () => ref.read(purchaseProvider.notifier).restore(),
                        child: const Text('Restore purchases',
                            style: TextStyle(color: Colors.white70)),
                      ),
                      const Text(
                        'Renews automatically. Cancel anytime in your store account.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white38, fontSize: 11),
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

class _PlanCard extends StatelessWidget {
  final String title;
  final String price;
  final String sub;
  final String? badge;
  final bool selected;
  final VoidCallback onTap;

  const _PlanCard({
    required this.title,
    required this.price,
    required this.sub,
    required this.selected,
    required this.onTap,
    this.badge,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: selected ? 0.14 : 0.06),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? AppColors.gold : Colors.white24,
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              selected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_unchecked_rounded,
              color: selected ? AppColors.gold : Colors.white54,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(title,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w800)),
                      if (badge != null) ...[
                        const SizedBox(width: 8),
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
                    ],
                  ),
                  Text(sub,
                      style: const TextStyle(
                          color: Colors.white60, fontSize: 12)),
                ],
              ),
            ),
            Text(price,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w800)),
          ],
        ),
      ),
    );
  }
}

class _ActiveBox extends StatelessWidget {
  const _ActiveBox();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.gold),
      ),
      child: const Row(
        children: [
          Icon(Icons.verified_rounded, color: AppColors.gold, size: 32),
          SizedBox(width: 14),
          Expanded(
            child: Text('Premium is active. Thank you for supporting RiseQuest!',
                style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 15)),
          ),
        ],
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