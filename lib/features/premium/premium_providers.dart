import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

import '../../data/database/database_provider.dart';

const premiumMonthlyId = 'risequest_premium_monthly';
const premiumYearlyId = 'risequest_premium_yearly';
const premiumLifetimeId = 'risequest_premium_lifetime';
const premiumPlanOrder = [premiumMonthlyId, premiumYearlyId, premiumLifetimeId];
const _productIds = {premiumMonthlyId, premiumYearlyId, premiumLifetimeId};

/// PurchaseState.message mein ye codes aate hain. UI inhein l10n se translate
/// karta hai (store ka apna error text jyun ka tyun dikhta hai).
const premiumMsgFailed = 'premium.msg.failed';
const premiumMsgUnlocked = 'premium.msg.unlocked';
const premiumMsgStartFailed = 'premium.msg.startFailed';
const premiumMsgRestorePending = 'premium.msg.restorePending';
const premiumMsgRestoreFailed = 'premium.msg.restoreFailed';

/// Free users ke liye Quick Workout ke kitne uses free hain.
const int freeWorkoutLimit = 3;

final settingsMapProvider = StreamProvider<Map<String, String>>(
  (ref) => ref.watch(databaseProvider).watchSettings(),
);

final isPremiumProvider = Provider<bool>(
  (ref) => ref.watch(settingsMapProvider).value?['is_premium'] == '1',
);

final premiumPlanProvider = Provider<String?>(
  (ref) => ref.watch(settingsMapProvider).value?['premium_plan'],
);

/// Free user ne ab tak kitne Quick Workouts complete kiye.
final freeWorkoutsUsedProvider = Provider<int>((ref) {
  final String raw =
      ref.watch(settingsMapProvider).value?['free_workouts_used'] ?? '0';
  return int.tryParse(raw) ?? 0;
});

/// Free user ke kitne Quick Workouts bache hain (kam se kam 0).
final freeWorkoutsLeftProvider = Provider<int>((ref) {
  final int used = ref.watch(freeWorkoutsUsedProvider);
  final int left = freeWorkoutLimit - used;
  return left < 0 ? 0 : left;
});

class PurchaseState {
  final bool loading;
  final bool storeAvailable;
  final List<ProductDetails> products;
  final bool busy;
  final String? message;

  const PurchaseState({
    this.loading = true,
    this.storeAvailable = false,
    this.products = const [],
    this.busy = false,
    this.message,
  });

  PurchaseState copyWith({
    bool? loading,
    bool? storeAvailable,
    List<ProductDetails>? products,
    bool? busy,
    String? message,
  }) =>
      PurchaseState(
        loading: loading ?? this.loading,
        storeAvailable: storeAvailable ?? this.storeAvailable,
        products: products ?? this.products,
        busy: busy ?? this.busy,
        message: message,
      );
}

final purchaseProvider =
    NotifierProvider<PurchaseController, PurchaseState>(PurchaseController.new);

class PurchaseController extends Notifier<PurchaseState> {
  final _iap = InAppPurchase.instance;
  StreamSubscription<List<PurchaseDetails>>? _sub;

  @override
  PurchaseState build() {
    _sub = _iap.purchaseStream.listen(
      _onUpdates,
      onError: (_) =>
          state = state.copyWith(busy: false, message: premiumMsgFailed),
    );
    ref.onDispose(() => _sub?.cancel());
    Future.microtask(load);
    return const PurchaseState();
  }

  Future<void> load() async {
    state = state.copyWith(loading: true);
    try {
      final ok = await _iap.isAvailable();
      if (!ok) {
        state = state.copyWith(loading: false, storeAvailable: false);
        return;
      }
      final res = await _iap.queryProductDetails(_productIds);
      final list = res.productDetails.toList()
        ..sort((a, b) => premiumPlanOrder
            .indexOf(a.id)
            .compareTo(premiumPlanOrder.indexOf(b.id)));
      state = state.copyWith(
          loading: false, storeAvailable: true, products: list);
    } catch (_) {
      state = state.copyWith(loading: false, storeAvailable: false);
    }
  }

  Future<void> _onUpdates(List<PurchaseDetails> list) async {
    for (final p in list) {
      switch (p.status) {
        case PurchaseStatus.pending:
          state = state.copyWith(busy: true);
        case PurchaseStatus.error:
          state = state.copyWith(
              busy: false, message: p.error?.message ?? premiumMsgFailed);
        case PurchaseStatus.canceled:
          state = state.copyWith(busy: false);
        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          if (_productIds.contains(p.productID)) {
            final db = ref.read(databaseProvider);
            final current = (await db.getSettings())['premium_plan'];
            await db.setSetting('is_premium', '1');
            if (current != premiumLifetimeId) {
              await db.setSetting('premium_plan', p.productID);
            }
            state = state.copyWith(busy: false, message: premiumMsgUnlocked);
          }
      }
      if (p.pendingCompletePurchase) await _iap.completePurchase(p);
    }
  }

  Future<void> buy(ProductDetails product) async {
    state = state.copyWith(busy: true);
    try {
      // Subscriptions aur lifetime, dono isi se kharidi jati hain
      final started = await _iap.buyNonConsumable(
        purchaseParam: PurchaseParam(productDetails: product),
      );
      if (!started) state = state.copyWith(busy: false);
    } catch (_) {
      state = state.copyWith(busy: false, message: premiumMsgStartFailed);
    }
  }

  Future<void> restore() async {
    state = state.copyWith(busy: true);
    try {
      await _iap.restorePurchases();
      state = state.copyWith(busy: false, message: premiumMsgRestorePending);
    } catch (_) {
      state = state.copyWith(busy: false, message: premiumMsgRestoreFailed);
    }
  }
}