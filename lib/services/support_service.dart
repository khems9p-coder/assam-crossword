import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

/// Whether the support options can be shown.
enum SupportStatus { loading, ready, unavailable }

/// What happened to a support payment, for the screen to show.
enum SupportEvent { thanks, pending, failed }

/// Optional, one-time support payments through Google Play.
///
/// Supporting unlocks nothing: the whole app stays free for everyone.
/// Google Play's Payments policy requires its own billing system for
/// payments made inside the app, so no other payment method is used.
class SupportService extends ChangeNotifier {
  SupportService._();

  static final SupportService instance = SupportService._();

  /// The product IDs created in Play Console (Monetize > Products).
  static const List<String> productIds = [
    'support_19',
    'support_49',
    'support_99',
  ];

  SupportStatus status = SupportStatus.loading;
  List<ProductDetails> products = [];

  final StreamController<SupportEvent> _events =
      StreamController<SupportEvent>.broadcast();

  /// Thanks, pending or failed, as payments come back from Google Play.
  Stream<SupportEvent> get events => _events.stream;

  StreamSubscription<List<PurchaseDetails>>? _subscription;

  /// Google Play payments exist only in the Android app. Tests turn
  /// this off, because Google Play is not running there.
  static bool enabled =
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  bool get _supported => enabled;

  /// Called once from main(). Listens for payments for the whole time the
  /// app is open, so every payment is confirmed with Google Play even if
  /// the player has left the Support screen.
  void start() {
    if (!_supported || _subscription != null) {
      return;
    }
    try {
      _subscription = InAppPurchase.instance.purchaseStream.listen(
        _onPurchases,
        onError: (Object _) {},
      );
    } catch (_) {
      // Google Play billing is not available on this device.
    }
  }

  /// Loads the support amounts and prices from Google Play.
  Future<void> load() async {
    if (!_supported) {
      _set(SupportStatus.unavailable);
      return;
    }
    start();
    try {
      final InAppPurchase store = InAppPurchase.instance;
      final bool ready = await store
          .isAvailable()
          .timeout(const Duration(seconds: 10), onTimeout: () => false);
      if (!ready) {
        _set(SupportStatus.unavailable);
        return;
      }
      final ProductDetailsResponse response =
          await store
              .queryProductDetails(productIds.toSet())
              .timeout(const Duration(seconds: 15));
      products = response.productDetails.toList()
        ..sort((a, b) => a.rawPrice.compareTo(b.rawPrice));
      _set(products.isEmpty ? SupportStatus.unavailable : SupportStatus.ready);
    } catch (_) {
      _set(SupportStatus.unavailable);
    }
  }

  /// Opens Google Play's payment screen for one support amount.
  Future<void> buy(ProductDetails product) async {
    try {
      await InAppPurchase.instance.buyConsumable(
        purchaseParam: PurchaseParam(productDetails: product),
      );
    } catch (_) {
      _events.add(SupportEvent.failed);
    }
  }

  Future<void> _onPurchases(List<PurchaseDetails> purchases) async {
    for (final PurchaseDetails purchase in purchases) {
      switch (purchase.status) {
        case PurchaseStatus.pending:
          _events.add(SupportEvent.pending);
        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          _events.add(SupportEvent.thanks);
        case PurchaseStatus.error:
          _events.add(SupportEvent.failed);
        case PurchaseStatus.canceled:
          break;
      }
      // Confirms the payment with Google Play. Unconfirmed payments are
      // refunded automatically after a few days.
      if (purchase.pendingCompletePurchase) {
        try {
          await InAppPurchase.instance.completePurchase(purchase);
        } catch (_) {
          // Tried again the next time the app opens.
        }
      }
    }
  }

  void _set(SupportStatus value) {
    status = value;
    notifyListeners();
  }
}
