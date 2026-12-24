import 'dart:async';

import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_storekit/in_app_purchase_storekit.dart';

import '../entities/purchase_result.dart';
import '../entities/subscription_tier.dart';
import '../utils/app_logger.dart';
import '../utils/app_logger_interface.dart';
import '../utils/platform_info.dart';

/// The kind of store-side failure that can be shown without exposing raw
/// platform errors to the UI.
enum SubscriptionStoreErrorKind {
  unsupportedPlatform,
  unavailable,
  purchaseFailed,
}

class SubscriptionStoreException implements Exception {
  final SubscriptionStoreErrorKind kind;
  final String message;

  const SubscriptionStoreException(this.kind, this.message);

  @override
  String toString() => message;
}

typedef AppleEntitlementReader = Future<List<PurchaseDetails>> Function();

/// Store adapter for the two recurring products.
///
/// This class deliberately does not verify or grant entitlements. It only
/// reports platform transactions to [SubscriptionProvider], which submits the
/// Apple transaction ID to the backend before changing app state.
class SubscriptionService {
  static const String _tag = 'SubscriptionService';
  static const Set<String> productIds = {'premium_monthly', 'premium_yearly'};

  final InAppPurchase _inAppPurchase;
  final AppLoggerInterface _logger;
  final PlatformInfo _platform;
  final AppleEntitlementReader? _currentEntitlementsReader;
  final Duration _restoreSettleDelay;

  StreamSubscription<List<PurchaseDetails>>? _subscription;
  final StreamController<PurchaseResult> _purchaseController =
      StreamController<PurchaseResult>.broadcast();
  List<PurchaseDetails>? _activeEntitlementRead;
  Future<List<PurchaseDetails>>? _entitlementRead;
  Future<void>? _initializeInFlight;
  bool _initialized = false;

  SubscriptionService({
    InAppPurchase? inAppPurchase,
    AppLoggerInterface? logger,
    PlatformInfo platform = PlatformInfo.current,
    AppleEntitlementReader? currentEntitlementsReader,
    Duration restoreSettleDelay = const Duration(milliseconds: 50),
  }) : _inAppPurchase = inAppPurchase ?? InAppPurchase.instance,
       _logger = logger ?? AppLogger.instance,
       _platform = platform,
       _currentEntitlementsReader = currentEntitlementsReader,
       _restoreSettleDelay = restoreSettleDelay;

  bool get isApplePlatform => isAppleSubscriptionPlatform(_platform);
  Stream<PurchaseResult> get purchaseStream => _purchaseController.stream;

  /// Attaches the StoreKit listener. A failed run can be retried; overlapping
  /// calls share one run so purchases are never delivered twice.
  Future<void> initialize() {
    if (_initialized || !isApplePlatform) return Future.value();
    return _initializeInFlight ??= _initialize().whenComplete(
      () => _initializeInFlight = null,
    );
  }

  Future<void> _initialize() async {
    _logger.d('$_tag: Initializing Apple subscription service');
    try {
      // StoreKit 2 is the default for the locked plugin version. Calling the
      // explicit selector documents and pins the silent currentEntitlements
      // path used by refreshes, while remaining harmless on test doubles.
      // ignore: deprecated_member_use
      await InAppPurchaseStoreKitPlatform.enableStoreKit2();

      if (!await _inAppPurchase.isAvailable()) {
        throw const SubscriptionStoreException(
          SubscriptionStoreErrorKind.unavailable,
          'In-app subscriptions are not available on this device.',
        );
      }

      _subscription = _inAppPurchase.purchaseStream.listen(
        _onPurchaseUpdated,
        onDone: () => _logger.d('$_tag: Purchase stream done'),
        onError: (error) => _logger.e('$_tag: Purchase stream error: $error'),
      );
      _initialized = true;
      _logger.i('$_tag: Apple subscription service initialized');
    } catch (e) {
      _logger.e('$_tag: Failed to initialize subscription service: $e');
      if (e is SubscriptionStoreException) rethrow;
      throw SubscriptionStoreException(
        SubscriptionStoreErrorKind.unavailable,
        'Could not initialize in-app subscriptions.',
      );
    }
  }

  Future<List<ProductDetails>> getAvailableProducts() async {
    if (!isApplePlatform) return [];
    await initialize();

    try {
      final response = await _inAppPurchase.queryProductDetails(productIds);
      if (response.error != null) {
        throw SubscriptionStoreException(
          SubscriptionStoreErrorKind.unavailable,
          response.error!.message,
        );
      }

      return response.productDetails
          .where((product) => productIds.contains(product.id))
          .toList(growable: false);
    } on SubscriptionStoreException {
      rethrow;
    } catch (e) {
      _logger.e('$_tag: Failed to get products: $e');
      throw const SubscriptionStoreException(
        SubscriptionStoreErrorKind.unavailable,
        'Could not load subscription products.',
      );
    }
  }

  Future<void> purchaseSubscription(SubscriptionTier tier) async {
    if (!isApplePlatform) {
      throw const SubscriptionStoreException(
        SubscriptionStoreErrorKind.unsupportedPlatform,
        'Subscriptions are not available on this platform yet.',
      );
    }
    if (tier == SubscriptionTier.free) {
      throw const SubscriptionStoreException(
        SubscriptionStoreErrorKind.purchaseFailed,
        'The free plan cannot be purchased.',
      );
    }

    final products = await getAvailableProducts();
    ProductDetails? product;
    for (final candidate in products) {
      if (candidate.id == tier.productId) {
        product = candidate;
        break;
      }
    }
    if (product == null) {
      throw const SubscriptionStoreException(
        SubscriptionStoreErrorKind.purchaseFailed,
        'The selected subscription is not available.',
      );
    }

    try {
      final initiated = await _inAppPurchase.buyNonConsumable(
        purchaseParam: PurchaseParam(productDetails: product),
      );
      if (!initiated) {
        throw const SubscriptionStoreException(
          SubscriptionStoreErrorKind.purchaseFailed,
          'Could not start the subscription purchase.',
        );
      }
    } on SubscriptionStoreException {
      rethrow;
    } catch (e) {
      _logger.e('$_tag: Failed to start purchase: $e');
      throw const SubscriptionStoreException(
        SubscriptionStoreErrorKind.purchaseFailed,
        'Could not start the subscription purchase.',
      );
    }
  }

  /// Triggers the StoreKit 2 current-entitlements read.
  ///
  /// Calls are serialized. A foreground resume arriving while a visible
  /// Restore is running awaits the same future, so restored transactions stay
  /// with that read while visible purchase results continue through the normal
  /// purchase path.
  Future<List<PurchaseDetails>> currentAppleEntitlements() {
    if (!isApplePlatform) return Future.value(const []);
    final active = _entitlementRead;
    if (active != null) return active;

    final future = _readCurrentAppleEntitlements();
    _entitlementRead = future;
    return future.whenComplete(() {
      if (identical(_entitlementRead, future)) {
        _entitlementRead = null;
      }
    });
  }

  /// Compatibility wrapper for callers that only need to trigger a restore.
  Future<void> restorePurchases() async {
    await currentAppleEntitlements();
  }

  /// The old API name now means a backend-independent current-store read.
  Future<List<PurchaseDetails>> getPastPurchases() {
    return currentAppleEntitlements();
  }

  Future<List<PurchaseDetails>> _readCurrentAppleEntitlements() async {
    final reader = _currentEntitlementsReader;
    if (reader != null) return reader();

    await initialize();
    _activeEntitlementRead = [];
    try {
      // In StoreKit 2 this is backed by Transaction.currentEntitlements and
      // does not invoke the StoreKit 1 Apple-ID restore prompt.
      await _inAppPurchase.restorePurchases();
      if (_restoreSettleDelay > Duration.zero) {
        await Future<void>.delayed(_restoreSettleDelay);
      } else {
        await Future<void>.delayed(Duration.zero);
      }
      return List<PurchaseDetails>.unmodifiable(_activeEntitlementRead!);
    } finally {
      _activeEntitlementRead = null;
    }
  }

  Future<void> _onPurchaseUpdated(
    List<PurchaseDetails> purchaseDetailsList,
  ) async {
    final entitlementRead = _activeEntitlementRead;
    for (final purchaseDetails in purchaseDetailsList) {
      if (purchaseDetails.status == PurchaseStatus.restored) {
        if (entitlementRead != null) {
          entitlementRead.add(purchaseDetails);
        } else {
          _logger.d(
            '$_tag: Ignoring StoreKit restored update outside an active '
            'entitlement read for ${purchaseDetails.productID}',
          );
        }
        continue;
      }
      _logger.d(
        '$_tag: Purchase update - ${purchaseDetails.status} '
        'for ${purchaseDetails.productID}',
      );
      final tier = subscriptionTierForProductId(purchaseDetails.productID);

      if (purchaseDetails.status == PurchaseStatus.purchased) {
        if (tier == null) {
          _purchaseController.add(
            PurchaseResult.failure(
              errorMessage: 'Unsupported subscription product.',
            ),
          );
          await _completePurchase(purchaseDetails);
          continue;
        }
        // The provider verifies this transaction before completing it.
        _purchaseController.add(
          PurchaseResult.success(purchaseDetails: purchaseDetails, tier: tier),
        );
      } else if (purchaseDetails.status == PurchaseStatus.error) {
        _purchaseController.add(
          PurchaseResult.failure(
            errorMessage: purchaseDetails.error?.message ?? 'Purchase failed.',
          ),
        );
        await _completePurchase(purchaseDetails);
      } else if (purchaseDetails.status == PurchaseStatus.canceled) {
        _purchaseController.add(PurchaseResult.cancelled());
        await _completePurchase(purchaseDetails);
      } else if (purchaseDetails.status == PurchaseStatus.pending) {
        _logger.i('$_tag: Purchase pending for ${purchaseDetails.productID}');
      }
    }
  }

  /// Completes a platform transaction after verification has reached a
  /// definitive outcome. Transient backend errors intentionally do not call
  /// this method so StoreKit can redeliver the transaction later.
  Future<void> completePurchase(PurchaseDetails purchaseDetails) {
    return _completePurchase(purchaseDetails);
  }

  Future<void> _completePurchase(PurchaseDetails purchaseDetails) async {
    if (!purchaseDetails.pendingCompletePurchase) return;
    try {
      await _inAppPurchase.completePurchase(purchaseDetails);
      _logger.d('$_tag: Completed purchase for ${purchaseDetails.productID}');
    } catch (e) {
      _logger.e(
        '$_tag: Failed to complete purchase for '
        '${purchaseDetails.productID}: $e',
      );
    }
  }

  /// Selects one latest active Apple entitlement for backend verification.
  static PurchaseDetails? latestAppleEntitlement(
    Iterable<PurchaseDetails> purchases,
  ) {
    final latest = latestAppleTransaction(purchases);
    if (latest == null ||
        latest.purchaseID == null ||
        latest.purchaseID!.trim().isEmpty) {
      return null;
    }
    return latest;
  }

  /// Selects one latest active recurring Apple transaction, including an
  /// invalid transaction with a missing ID so the provider can surface that
  /// definitive verification failure instead of silently ignoring it.
  static PurchaseDetails? latestAppleTransaction(
    Iterable<PurchaseDetails> purchases,
  ) {
    final eligible = purchases.where((purchase) {
      return subscriptionTierForProductId(purchase.productID) != null &&
          (purchase.status == PurchaseStatus.purchased ||
              purchase.status == PurchaseStatus.restored);
    }).toList();
    if (eligible.isEmpty) return null;

    eligible.sort((left, right) {
      final leftDate = _transactionDateInMilliseconds(left.transactionDate);
      final rightDate = _transactionDateInMilliseconds(right.transactionDate);
      final dateOrder = rightDate.compareTo(leftDate);
      if (dateOrder != 0) return dateOrder;
      return _compareTransactionIds(left.purchaseID, right.purchaseID);
    });
    return eligible.first;
  }

  static int _transactionDateInMilliseconds(String? transactionDate) {
    final value = transactionDate?.trim() ?? '';
    if (value.isEmpty) return 0;

    return int.tryParse(value) ??
        DateTime.tryParse(value)?.millisecondsSinceEpoch ??
        0;
  }

  static int _compareTransactionIds(String? left, String? right) {
    final leftId = left?.trim() ?? '';
    final rightId = right?.trim() ?? '';
    final leftNumericId = int.tryParse(leftId);
    final rightNumericId = int.tryParse(rightId);

    if (leftNumericId != null && rightNumericId != null) {
      final numericOrder = rightNumericId.compareTo(leftNumericId);
      if (numericOrder != 0) return numericOrder;
    }
    return rightId.compareTo(leftId);
  }

  void dispose() {
    _subscription?.cancel();
    _subscription = null;
    _initialized = false;
    _purchaseController.close();
  }
}
