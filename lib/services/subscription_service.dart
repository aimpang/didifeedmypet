import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

import 'package:did_i_feed_my_pet/services/storage_service.dart';

/// Manages Premium entitlement using the native stores via `in_app_purchase`.
///
/// This is intentionally backend-free: we treat any active purchase of a known
/// product id as Premium on-device.
class SubscriptionService extends ChangeNotifier {
  // Product IDs (configure in Play Console). You can override at build time.
  static const String _monthlyId = String.fromEnvironment('PREMIUM_MONTHLY_PRODUCT_ID', defaultValue: 'premium_monthly');
  static const String _yearlyId = String.fromEnvironment('PREMIUM_YEARLY_PRODUCT_ID', defaultValue: 'premium_yearly');
  static const String _lifetimeId = String.fromEnvironment('PREMIUM_LIFETIME_PRODUCT_ID', defaultValue: 'premium_lifetime');

  final StorageService storageService;
  final InAppPurchase _iap = InAppPurchase.instance;

  bool _isInitialized = false;
  bool _isAvailable = false;
  String? _statusMessage;
  List<ProductDetails> _products = const [];

  StreamSubscription<List<PurchaseDetails>>? _purchaseSub;

  SubscriptionService(this.storageService);

  bool get isInitialized => _isInitialized;
  bool get isAvailable => _isAvailable;
  String? get statusMessage => _statusMessage;
  List<ProductDetails> get products => _products;

  ProductDetails? get monthlyProduct => _products.firstWhereOrNull((p) => p.id == _monthlyId);
  ProductDetails? get yearlyProduct => _products.firstWhereOrNull((p) => p.id == _yearlyId);
  ProductDetails? get lifetimeProduct => _products.firstWhereOrNull((p) => p.id == _lifetimeId);
  bool get hasProducts => monthlyProduct != null || yearlyProduct != null || lifetimeProduct != null;

  Set<String> get _knownProductIds => {_monthlyId, _yearlyId, _lifetimeId}.where((e) => e.trim().isNotEmpty).toSet();

  Future<void> init() async {
    if (_isInitialized) return;

    try {
      if (kIsWeb) {
        _statusMessage = 'Subscriptions are not available on web preview. Test on a real Android device.';
        _isInitialized = true;
        _isAvailable = false;
        notifyListeners();
        return;
      }

      _isAvailable = await _iap.isAvailable();
      if (!_isAvailable) {
        _statusMessage = 'In-app purchases are not available on this device.';
        _isInitialized = true;
        notifyListeners();
        return;
      }

      _purchaseSub = _iap.purchaseStream.listen(
        _handlePurchaseUpdates,
        onError: (e) => debugPrint('IAP purchaseStream error: $e'),
      );

      await _queryProducts();
      await refreshPurchases();

      _isInitialized = true;
      notifyListeners();
    } catch (e) {
      debugPrint('Failed to initialize IAP: $e');
      _statusMessage = 'Failed to initialize subscriptions: $e';
      _isInitialized = true;
      _isAvailable = false;
      notifyListeners();
    }
  }

  Future<void> _queryProducts() async {
    final ids = _knownProductIds;
    if (ids.isEmpty) {
      _statusMessage = 'No product IDs configured.';
      _products = const [];
      return;
    }

    try {
      final response = await _iap.queryProductDetails(ids);
      _products = response.productDetails.toList()
        ..sort((a, b) {
          final order = <String, int>{_monthlyId: 0, _yearlyId: 1, _lifetimeId: 2};
          return (order[a.id] ?? 99).compareTo(order[b.id] ?? 99);
        });

      if (response.notFoundIDs.isNotEmpty) {
        _statusMessage = 'Some products were not found: ${response.notFoundIDs.join(', ')}';
        debugPrint(_statusMessage);
      } else {
        _statusMessage = null;
      }
    } catch (e) {
      debugPrint('queryProductDetails failed: $e');
      _statusMessage = 'Failed to load subscription options.';
      _products = const [];
    }
  }

  Future<void> refreshPurchases() async {
    if (kIsWeb || !_isAvailable) return;
    try {
      // Triggers the store to resend purchase updates; also useful on first boot.
      await _iap.restorePurchases();
    } catch (e) {
      debugPrint('restorePurchases (refresh) failed: $e');
    }
  }

  Future<bool> purchaseProduct(ProductDetails product) async {
    if (kIsWeb || !_isAvailable) return false;

    try {
      final param = PurchaseParam(productDetails: product);
      // Subscriptions and non-consumables both use buyNonConsumable in the plugin.
      return await _iap.buyNonConsumable(purchaseParam: param);
    } catch (e) {
      debugPrint('Purchase start failed: $e');
      rethrow;
    }
  }

  Future<bool> restorePurchases() async {
    if (kIsWeb || !_isAvailable) return storageService.isPremium;
    try {
      await _iap.restorePurchases();
      // Premium state will be updated via the purchase stream.
      return storageService.isPremium;
    } catch (e) {
      debugPrint('Restore purchases failed: $e');
      return false;
    }
  }

  Future<void> _handlePurchaseUpdates(List<PurchaseDetails> purchases) async {
    bool shouldBePremium = storageService.isPremium;

    for (final purchase in purchases) {
      if (!_knownProductIds.contains(purchase.productID)) continue;

      if (purchase.status == PurchaseStatus.purchased || purchase.status == PurchaseStatus.restored) {
        shouldBePremium = true;
      }

      if (purchase.pendingCompletePurchase) {
        try {
          await _iap.completePurchase(purchase);
        } catch (e) {
          debugPrint('completePurchase failed: $e');
        }
      }
    }

    if (shouldBePremium != storageService.isPremium) {
      await storageService.setPremium(shouldBePremium);
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _purchaseSub?.cancel();
    super.dispose();
  }
}

extension _FirstWhereOrNull<T> on Iterable<T> {
  T? firstWhereOrNull(bool Function(T) test) {
    for (final e in this) {
      if (test(e)) return e;
    }
    return null;
  }
}
