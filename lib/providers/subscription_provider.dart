import 'dart:async';

import 'package:in_app_purchase/in_app_purchase.dart';

import '../common/constants/api_constants.dart';
import '../common/foundation/service_exceptions.dart';
import '../dependency_injection.dart';
import '../entities/purchase_result.dart';
import '../entities/subscription_status.dart';
import '../entities/subscription_tier.dart';
import '../services/entitlement_service.dart';
import '../services/subscription_service.dart';
import '../utils/platform_info.dart';
import 'provider_base.dart';

enum SubscriptionProviderErrorKind {
  generic,
  verificationFailed,
  platformUnavailable,
  purchaseFailed,
  cancelled,
  pending,
}

class _EntitlementRefreshResult {
  final ServiceException? error;

  const _EntitlementRefreshResult({this.error});
}

/// Provider for backend-authoritative subscription state and store operations.
class SubscriptionProvider extends AuthAwareProvider {
  final SubscriptionService _subscriptionService;
  final EntitlementService _entitlementService;
  final PlatformInfo _platform;

  StreamSubscription<PurchaseResult>? _purchaseSubscription;
  Future<_EntitlementRefreshResult>? _refreshInFlight;
  Future<void>? _productLoadInFlight;
  final Map<String, Future<EntitlementStatus>> _googleVerifications = {};
  bool _isDisposed = false;

  EntitlementStatus _subscriptionStatus = const EntitlementStatus.empty();
  List<ProductDetails> _availableProducts = [];
  bool _isLoading = false;
  String? _errorMessage;
  int? _errorCode;
  String? _errorReference;
  SubscriptionProviderErrorKind? _errorKind;
  bool _errorIsFromProductLoad = false;
  bool _isPurchasing = false;
  SubscriptionTier? _purchasingTier;

  SubscriptionProvider({
    SubscriptionService? subscriptionService,
    EntitlementService? entitlementService,
    PlatformInfo platform = PlatformInfo.current,
  }) : _subscriptionService =
           subscriptionService ?? locator<SubscriptionService>(),
       _entitlementService =
           entitlementService ?? locator<EntitlementService>(),
       _platform = platform;

  EntitlementStatus get subscriptionStatus => _subscriptionStatus;
  List<ProductDetails> get availableProducts => _availableProducts;
  bool get isLoading => _isLoading;

  /// Whether a store product query is running. Kept apart from [isLoading],
  /// which entitlement refreshes and [clearAllData] reset independently.
  bool get isLoadingProducts => _productLoadInFlight != null;

  String? get errorMessage => _errorMessage;
  int? get errorCode => _errorCode;
  String? get errorReference => _errorReference;
  SubscriptionProviderErrorKind? get errorKind => _errorKind;
  bool get isPurchasing => _isPurchasing;
  bool isPurchasingTier(SubscriptionTier tier) => _purchasingTier == tier;
  bool get isApplePlatform => isAppleSubscriptionPlatform(_platform);
  bool get _canPurchase =>
      isApplePlatform || isGooglePlaySubscriptionPlatform(_platform);

  bool get hasPremiumFeatures => _subscriptionStatus.hasPremiumFeatures;

  /// This remains an informational compatibility getter only. Add-word
  /// requests are never rejected from this cached value; the backend decides.
  bool get canAddWords => true;

  int get remainingWords {
    if (_subscriptionStatus.isPremium) return -1;
    return (_subscriptionStatus.wordCap - _subscriptionStatus.savedWordCount)
        .clamp(0, _subscriptionStatus.wordCap);
  }

  int get currentWordCount => _subscriptionStatus.savedWordCount;

  /// Attaches the purchase listener and loads products. Does nothing once the
  /// listener is attached; until then every call tries again.
  /// Backend status loading is handled separately so an unavailable store
  /// cannot hide a valid server entitlement.
  Future<void> initialize() async {
    if (_purchaseSubscription != null || _isDisposed) return;
    _setLoading(true);
    try {
      await loadAvailableProducts();
    } finally {
      _setLoading(false);
    }
  }

  /// Queries the store for products, attaching the purchase listener first if
  /// needed. Concurrent calls share one query. A failed query keeps the
  /// products already loaded and reports an error only when there are none.
  Future<void> loadAvailableProducts() {
    final active = _productLoadInFlight;
    if (active != null) return active;

    final load = _loadAvailableProducts().whenComplete(() {
      _productLoadInFlight = null;
      _notifyIfAlive();
    });
    _productLoadInFlight = load;
    _notifyIfAlive();
    return load;
  }

  Future<void> _loadAvailableProducts() async {
    if (_errorIsFromProductLoad) _setError(null);
    try {
      await _attachPurchaseListener();
      if (!_canPurchase || _isDisposed) return;
      _availableProducts = await _subscriptionService.getAvailableProducts();
    } catch (e) {
      if (_availableProducts.isNotEmpty) return;
      _setErrorFromException(e);
      _errorIsFromProductLoad = true;
    }
  }

  Future<void> _attachPurchaseListener() async {
    if (_purchaseSubscription != null) return;
    await _subscriptionService.initialize();
    if (_isDisposed) return;
    // Checked again after the await so concurrent callers attach only one.
    _purchaseSubscription ??= _subscriptionService.purchaseStream.listen(
      (result) => unawaited(_onPurchaseResult(result)),
    );
  }

  /// Fetches `/Entitlement/Status` without consulting local store state.
  Future<void> loadSubscriptionStatus() async {
    try {
      _applyBackendStatus(await _entitlementService.getStatus());
      _setError(null);
    } catch (e) {
      _setErrorFromException(e);
    }
    _notifyIfAlive();
  }

  /// Called by [AppStateProvider] after login and by [MyApp] on resume.
  Future<void> refreshEntitlements({bool userInitiated = false}) async {
    await initialize();
    if (_isDisposed) return;

    final active = _refreshInFlight;
    final future = active ?? _runEntitlementRefresh();
    if (active == null) {
      _refreshInFlight = future;
      future.whenComplete(() {
        if (identical(_refreshInFlight, future)) {
          _refreshInFlight = null;
        }
      });
    }

    final result = await future;
    if (userInitiated && result.error != null) {
      _setErrorFromException(result.error!);
    }
  }

  Future<_EntitlementRefreshResult> _runEntitlementRefresh() async {
    _setLoading(true);
    ServiceException? refreshError;
    EntitlementStatus? verifiedStatus;
    PurchaseDetails? latestPurchase;

    try {
      if (_canPurchase) {
        try {
          final purchases = isApplePlatform
              ? await _subscriptionService.currentAppleEntitlements()
              : await _subscriptionService.getPastPurchases();
          latestPurchase = SubscriptionService.latestAppleTransaction(
            purchases,
          );
          final purchase = latestPurchase;
          if (purchase != null) {
            final proof = _proofOf(purchase);
            if (proof == null) {
              throw ApiBusinessException(
                'The store purchase did not include a transaction ID.',
                backendErrorCode: isApplePlatform
                    ? ApiConstants.appleVerificationFailedErrorCode
                    : ApiConstants.googleVerificationFailedErrorCode,
              );
            }
            verifiedStatus = await _verify(proof);
            _applyBackendStatus(verifiedStatus);
            // Verification succeeded, so it is safe to finish the transaction.
            await _subscriptionService.completePurchase(purchase);
            // An earlier "pending" or failed attempt is now resolved.
            if (!isApplePlatform) _setError(null);
          }
        } catch (e) {
          refreshError = _asServiceException(e);
          if (latestPurchase != null &&
              _isDefinitiveVerificationFailure(refreshError)) {
            await _subscriptionService.completePurchase(latestPurchase);
          }
        }
      }

      // Always refresh the backend status. If this call fails, the last
      // successful backend response remains in state.
      try {
        _applyBackendStatus(await _entitlementService.getStatus());
      } catch (e) {
        refreshError ??= _asServiceException(e);
      }
    } finally {
      _setLoading(false);
    }

    return _EntitlementRefreshResult(error: refreshError);
  }

  Future<void> purchaseSubscription(SubscriptionTier tier) async {
    if (_isPurchasing) return;
    if (!_canPurchase) {
      _setError(
        'Subscriptions are not available on this platform yet.',
        kind: SubscriptionProviderErrorKind.platformUnavailable,
      );
      return;
    }

    _setPurchasing(true, tier: tier);
    try {
      // Without the listener no result would ever clear the purchasing flag.
      await _attachPurchaseListener();
      await _subscriptionService.purchaseSubscription(tier);
      // Keep the flag set until the purchase stream delivers a result.
    } catch (e) {
      _setErrorFromException(e);
      _setPurchasing(false);
    }
  }

  Future<void> restorePurchases() async {
    if (!_canPurchase) {
      _setError(
        'Subscriptions are not available on this platform yet.',
        kind: SubscriptionProviderErrorKind.platformUnavailable,
      );
      return;
    }
    await refreshEntitlements(userInitiated: true);
  }

  ProductDetails? getProductDetails(SubscriptionTier tier) {
    for (final product in _availableProducts) {
      if (product.id == tier.productId) return product;
    }
    return null;
  }

  Future<void> _onPurchaseResult(PurchaseResult result) async {
    if (_isDisposed) return;
    if (!result.success) {
      _setError(
        result.errorMessage,
        kind: result.isPending
            ? SubscriptionProviderErrorKind.pending
            : result.errorMessage == 'Purchase cancelled by user'
            ? SubscriptionProviderErrorKind.cancelled
            : SubscriptionProviderErrorKind.purchaseFailed,
      );
      _setPurchasing(false);
      return;
    }

    final purchase = result.purchaseDetails;
    final proof = purchase == null ? null : _proofOf(purchase);
    if (purchase == null || result.tier == null || proof == null) {
      if (purchase != null && isApplePlatform) {
        await _subscriptionService.completePurchase(purchase);
      }
      _setError(
        'This purchase could not be verified.',
        kind: SubscriptionProviderErrorKind.verificationFailed,
      );
      _setPurchasing(false);
      return;
    }

    try {
      final status = await _verify(proof);
      _applyBackendStatus(status);
      await _subscriptionService.completePurchase(purchase);
      _setError(null);
    } catch (e) {
      final error = _asServiceException(e);
      if (_isDefinitiveVerificationFailure(error)) {
        await _subscriptionService.completePurchase(purchase);
      }
      _setErrorFromException(error);
    } finally {
      _setPurchasing(false);
    }
  }

  void _applyBackendStatus(EntitlementStatus status) {
    _subscriptionStatus = status;
    _notifyIfAlive();
  }

  ServiceException _asServiceException(Object error) {
    return ServiceExceptionFactory.fromException(error);
  }

  /// What the backend checks: Apple's transaction ID or Play's purchase token.
  String? _proofOf(PurchaseDetails purchase) {
    final proof = isApplePlatform
        ? purchase.purchaseID
        : purchase.verificationData.serverVerificationData;
    return proof == null || proof.trim().isEmpty ? null : proof;
  }

  /// Closing the Play purchase sheet resumes the app, so the purchase result
  /// and the resume refresh verify the same token together. They share one
  /// request.
  Future<EntitlementStatus> _verify(String proof) {
    if (isApplePlatform) return _entitlementService.verifyApple(proof);
    return _googleVerifications[proof] ??= _entitlementService
        .verifyGoogle(proof)
        .whenComplete(() {
          _googleVerifications.remove(proof);
        });
  }

  /// Whether a rejected transaction can be finished. Never true for Google:
  /// its code also covers a Play API outage and missing server configuration,
  /// so the purchase stays unfinished and is verified again. Play refunds one
  /// that is never finished.
  bool _isDefinitiveVerificationFailure(ServiceException error) {
    return error.errorCode == ApiConstants.appleVerificationFailedErrorCode;
  }

  void _setErrorFromException(Object error) {
    if (error is SubscriptionStoreException) {
      switch (error.kind) {
        case SubscriptionStoreErrorKind.unsupportedPlatform:
          _setError(
            error.message,
            kind: SubscriptionProviderErrorKind.platformUnavailable,
          );
        case SubscriptionStoreErrorKind.purchaseFailed:
          _setError(
            error.message,
            kind: SubscriptionProviderErrorKind.purchaseFailed,
          );
        case SubscriptionStoreErrorKind.unavailable:
          _setError(
            error.message,
            reference: _extractErrorReference(error.message),
            kind: SubscriptionProviderErrorKind.generic,
          );
      }
      return;
    }
    final serviceError = _asServiceException(error);
    if (serviceError.errorCode ==
            ApiConstants.appleVerificationFailedErrorCode ||
        serviceError.errorCode ==
            ApiConstants.googleVerificationFailedErrorCode) {
      _setError(
        serviceError.message,
        code: serviceError.errorCode,
        kind: SubscriptionProviderErrorKind.verificationFailed,
      );
    } else {
      _setError(
        serviceError.message,
        code: serviceError.errorCode,
        reference: _extractErrorReference(serviceError.message),
        kind: SubscriptionProviderErrorKind.generic,
      );
    }
  }

  String? _extractErrorReference(String message) {
    final match = RegExp(r'\(ref:\s*(.+?)\)\s*$').firstMatch(message);
    return match?.group(1)?.trim();
  }

  void _setError(
    String? error, {
    int? code,
    String? reference,
    SubscriptionProviderErrorKind? kind,
  }) {
    _errorMessage = error;
    _errorCode = code;
    _errorReference = reference;
    _errorKind = kind;
    _errorIsFromProductLoad = false;
    _notifyIfAlive();
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    _notifyIfAlive();
  }

  void _setPurchasing(bool purchasing, {SubscriptionTier? tier}) {
    _isPurchasing = purchasing;
    _purchasingTier = purchasing ? tier : null;
    _notifyIfAlive();
  }

  void _notifyIfAlive() {
    if (!_isDisposed) notifyListeners();
  }

  @override
  Future<void> onLogin() async {
    await initialize();
    await refreshEntitlements();
  }

  /// Clears account state. Store products belong to the storefront rather than
  /// the account, so they are kept.
  @override
  void clearAllData() {
    _subscriptionStatus = const EntitlementStatus.empty();
    _isLoading = false;
    _errorMessage = null;
    _errorCode = null;
    _errorReference = null;
    _errorKind = null;
    _errorIsFromProductLoad = false;
    _isPurchasing = false;
    _purchasingTier = null;
    _notifyIfAlive();
  }

  @override
  void dispose() {
    _isDisposed = true;
    _purchaseSubscription?.cancel();
    _purchaseSubscription = null;
    _subscriptionService.dispose();
    super.dispose();
  }
}
