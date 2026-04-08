import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import 'package:did_i_feed_my_pet/services/storage_service.dart';

/// Manages Premium entitlement using RevenueCat.
///
/// Backend-free: Premium is treated as active when the configured RevenueCat
/// entitlement is active on-device.
class SubscriptionService extends ChangeNotifier {
  static const String _androidPublicSdkKey = String.fromEnvironment(
    'REVENUECAT_ANDROID_PUBLIC_SDK_KEY',
    // Provided by user (override via --dart-define in real builds).
    defaultValue: 'goog_MnMqRWhQVZzxaHvWdOecUCHgclX',
  );

  static const String _entitlementId = String.fromEnvironment(
    'REVENUECAT_ENTITLEMENT_ID',
    defaultValue: 'premium',
  );

  final StorageService storageService;

  bool _isInitialized = false;
  bool _isAvailable = false;
  String? _statusMessage;
  List<Package> _packages = const [];

  bool _didRegisterCustomerInfoListener = false;

  SubscriptionService(this.storageService);

  bool get isInitialized => _isInitialized;
  bool get isAvailable => _isAvailable;
  String? get statusMessage => _statusMessage;

  List<Package> get packages => _packages;
  bool get hasPackages => _packages.isNotEmpty;

  Package? get monthlyPackage => _packages.firstWhereOrNull((p) => p.packageType == PackageType.monthly);
  Package? get yearlyPackage => _packages.firstWhereOrNull((p) => p.packageType == PackageType.annual);
  Package? get lifetimePackage => _packages.firstWhereOrNull((p) => p.packageType == PackageType.lifetime);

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

      if (defaultTargetPlatform != TargetPlatform.android) {
        _statusMessage = 'Subscriptions are only configured for Android right now.';
        _isInitialized = true;
        _isAvailable = false;
        notifyListeners();
        return;
      }

      if (_androidPublicSdkKey.trim().isEmpty) {
        _statusMessage = 'RevenueCat Android public SDK key is missing.';
        _isInitialized = true;
        _isAvailable = false;
        notifyListeners();
        return;
      }

      if (kDebugMode) {
        await Purchases.setLogLevel(LogLevel.debug);
      }

      await Purchases.configure(PurchasesConfiguration(_androidPublicSdkKey));
      _isAvailable = true;

      // Keep Premium in sync when purchases change.
      if (!_didRegisterCustomerInfoListener) {
        Purchases.addCustomerInfoUpdateListener((info) => _handleCustomerInfo(info));
        _didRegisterCustomerInfoListener = true;
      }

      await _loadOfferings();
      await refreshPurchases();

      _isInitialized = true;
      notifyListeners();
    } catch (e) {
      debugPrint('Failed to initialize RevenueCat: $e');
      _statusMessage = 'Failed to initialize subscriptions: $e';
      _isInitialized = true;
      _isAvailable = false;
      notifyListeners();
    }
  }

  Future<void> _loadOfferings() async {
    try {
      final offerings = await Purchases.getOfferings();
      final current = offerings.current;

      if (current == null) {
        _packages = const [];
        _statusMessage = 'No active RevenueCat offering found.';
        return;
      }

      final packages = current.availablePackages.toList();
      packages.sort((a, b) => _packageOrder(a.packageType).compareTo(_packageOrder(b.packageType)));
      _packages = packages;
      _statusMessage = null;
    } catch (e) {
      debugPrint('RevenueCat getOfferings failed: $e');
      _packages = const [];
      _statusMessage = 'Failed to load subscription options.';
    }
  }

  Future<void> refreshPurchases() async {
    if (kIsWeb || !_isAvailable) return;
    try {
      final info = await Purchases.getCustomerInfo();
      await _handleCustomerInfo(info);
    } catch (e) {
      debugPrint('RevenueCat getCustomerInfo failed: $e');
    }
  }

  Future<bool> purchasePackage(Package package) async {
    if (kIsWeb || !_isAvailable) return false;

    try {
      final result = await Purchases.purchasePackage(package);
      await _handleCustomerInfo(result.customerInfo);
      return true;
    } on PlatformException catch (e) {
      debugPrint('RevenueCat purchase PlatformException: ${e.code} ${e.message}');
      rethrow;
    } catch (e) {
      debugPrint('RevenueCat purchase failed: $e');
      rethrow;
    }
  }

  Future<bool> restorePurchases() async {
    if (kIsWeb || !_isAvailable) return storageService.isPremium;
    try {
      final info = await Purchases.restorePurchases();
      await _handleCustomerInfo(info);
      return storageService.isPremium;
    } catch (e) {
      debugPrint('RevenueCat restorePurchases failed: $e');
      return false;
    }
  }

  Future<void> _handleCustomerInfo(CustomerInfo info) async {
    final entitlement = info.entitlements.active[_entitlementId];
    final shouldBePremium = entitlement != null;

    if (shouldBePremium != storageService.isPremium) {
      await storageService.setPremium(shouldBePremium);
    }

    notifyListeners();
  }

  int _packageOrder(PackageType type) {
    switch (type) {
      case PackageType.monthly:
        return 0;
      case PackageType.annual:
        return 1;
      case PackageType.lifetime:
        return 2;
      default:
        return 99;
    }
  }

  @override
  void dispose() {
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
