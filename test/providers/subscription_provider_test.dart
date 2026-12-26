import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:new_words/common/foundation/service_exceptions.dart';
import 'package:new_words/entities/purchase_result.dart';
import 'package:new_words/entities/subscription_status.dart';
import 'package:new_words/entities/subscription_tier.dart';
import 'package:new_words/providers/subscription_provider.dart';
import 'package:new_words/services/entitlement_service.dart';
import 'package:new_words/services/subscription_service.dart';
import 'package:new_words/utils/platform_info.dart';

import '../mocks/google_play_fixtures.dart';

@GenerateMocks([SubscriptionService, EntitlementService])
import 'subscription_provider_test.mocks.dart';

PurchaseDetails _purchase({
  String? id = 'transaction-1',
  String productId = 'premium_monthly',
  PurchaseStatus status = PurchaseStatus.purchased,
}) {
  final purchase = PurchaseDetails(
    purchaseID: id,
    productID: productId,
    verificationData: PurchaseVerificationData(
      localVerificationData: 'local',
      serverVerificationData: 'server',
      source: 'test',
    ),
    transactionDate: '1704067200000',
    status: status,
  );
  purchase.pendingCompletePurchase = true;
  return purchase;
}

ProductDetails _product(String id) => ProductDetails(
  id: id,
  title: id,
  description: id,
  price: '\$4.99',
  rawPrice: 4.99,
  currencyCode: 'USD',
);

const _storeUnavailable = SubscriptionStoreException(
  SubscriptionStoreErrorKind.unavailable,
  'store unavailable',
);

void main() {
  group('SubscriptionProvider', () {
    late MockSubscriptionService mockStore;
    late MockEntitlementService mockEntitlement;
    late StreamController<PurchaseResult> resultStream;

    const freeStatus = EntitlementStatus.free(savedWordCount: 4, wordCap: 500);
    const premiumStatus = EntitlementStatus.premium(
      savedWordCount: 4,
      wordCap: 500,
    );

    setUp(() {
      mockStore = MockSubscriptionService();
      mockEntitlement = MockEntitlementService();
      resultStream = StreamController<PurchaseResult>.broadcast();

      when(mockStore.purchaseStream).thenAnswer((_) => resultStream.stream);
      when(mockStore.initialize()).thenAnswer((_) async {});
      when(mockStore.getAvailableProducts()).thenAnswer((_) async => []);
      when(
        mockStore.currentAppleEntitlements(),
      ).thenAnswer((_) async => <PurchaseDetails>[]);
      when(mockStore.completePurchase(any)).thenAnswer((_) async {});
      when(mockStore.dispose()).thenReturn(null);
      when(mockEntitlement.getStatus()).thenAnswer((_) async => freeStatus);
      when(
        mockEntitlement.verifyApple(any),
      ).thenAnswer((_) async => premiumStatus);
    });

    tearDown(() async {
      await resultStream.close();
    });

    Future<void> settle() => pumpEventQueue();

    Future<SubscriptionProvider> loadPremiumProvider() async {
      when(mockEntitlement.getStatus()).thenAnswer((_) async => premiumStatus);
      final provider = SubscriptionProvider(
        subscriptionService: mockStore,
        entitlementService: mockEntitlement,
        platform: PlatformInfo.ios,
      );

      await provider.refreshEntitlements();
      expect(provider.subscriptionStatus, premiumStatus);
      return provider;
    }

    test('keeps the purchasing flag until the store result arrives', () async {
      when(mockStore.purchaseSubscription(any)).thenAnswer((_) async {});
      final provider = SubscriptionProvider(
        subscriptionService: mockStore,
        entitlementService: mockEntitlement,
        platform: PlatformInfo.ios,
      );

      await provider.initialize();
      await provider.purchaseSubscription(SubscriptionTier.monthly);

      expect(provider.isPurchasing, isTrue);
      expect(provider.isPurchasingTier(SubscriptionTier.monthly), isTrue);
      resultStream.add(PurchaseResult.cancelled());
      await settle();
      expect(provider.isPurchasing, isFalse);
      expect(provider.isPurchasingTier(SubscriptionTier.monthly), isFalse);
    });

    test(
      'handles a purchased result that arrives during entitlement refresh',
      () async {
        final purchase = _purchase();
        final entitlementRead = Completer<List<PurchaseDetails>>();
        when(mockStore.purchaseSubscription(any)).thenAnswer((_) async {});
        when(
          mockStore.currentAppleEntitlements(),
        ).thenAnswer((_) => entitlementRead.future);
        final provider = SubscriptionProvider(
          subscriptionService: mockStore,
          entitlementService: mockEntitlement,
          platform: PlatformInfo.ios,
        );

        await provider.initialize();
        await provider.purchaseSubscription(SubscriptionTier.monthly);
        final refresh = provider.refreshEntitlements();
        await Future<void>.delayed(Duration.zero);
        verify(mockStore.currentAppleEntitlements()).called(1);
        resultStream.add(
          PurchaseResult.success(
            purchaseDetails: purchase,
            tier: SubscriptionTier.monthly,
          ),
        );
        entitlementRead.complete(<PurchaseDetails>[]);

        await refresh;
        await settle();

        verify(mockEntitlement.verifyApple('transaction-1')).called(1);
        verify(mockStore.completePurchase(purchase)).called(1);
        expect(provider.isPurchasing, isFalse);
        expect(provider.isPurchasingTier(SubscriptionTier.monthly), isFalse);
      },
    );

    for (final result in [
      PurchaseResult.cancelled(),
      PurchaseResult.failure(errorMessage: 'Purchase failed.'),
    ]) {
      test(
        'clears the purchasing state for ${result.errorMessage} during refresh',
        () async {
          final entitlementRead = Completer<List<PurchaseDetails>>();
          when(mockStore.purchaseSubscription(any)).thenAnswer((_) async {});
          when(
            mockStore.currentAppleEntitlements(),
          ).thenAnswer((_) => entitlementRead.future);
          final provider = SubscriptionProvider(
            subscriptionService: mockStore,
            entitlementService: mockEntitlement,
            platform: PlatformInfo.ios,
          );

          await provider.initialize();
          await provider.purchaseSubscription(SubscriptionTier.monthly);
          final refresh = provider.refreshEntitlements();
          await Future<void>.delayed(Duration.zero);
          verify(mockStore.currentAppleEntitlements()).called(1);
          resultStream.add(result);
          entitlementRead.complete(<PurchaseDetails>[]);

          await refresh;
          await settle();

          expect(provider.isPurchasing, isFalse);
          expect(provider.isPurchasingTier(SubscriptionTier.monthly), isFalse);
        },
      );
    }

    test(
      'does not unlock until the backend verifies the transaction',
      () async {
        final purchase = _purchase();
        when(mockStore.purchaseSubscription(any)).thenAnswer((_) async {});
        final provider = SubscriptionProvider(
          subscriptionService: mockStore,
          entitlementService: mockEntitlement,
          platform: PlatformInfo.ios,
        );

        await provider.initialize();
        await provider.purchaseSubscription(SubscriptionTier.monthly);
        resultStream.add(
          PurchaseResult.success(
            purchaseDetails: purchase,
            tier: SubscriptionTier.monthly,
          ),
        );
        await settle();

        verify(mockEntitlement.verifyApple('transaction-1')).called(1);
        verify(mockStore.completePurchase(purchase)).called(1);
        expect(provider.subscriptionStatus, premiumStatus);
        expect(provider.hasPremiumFeatures, isTrue);
        expect(provider.isPurchasing, isFalse);
      },
    );

    test(
      'does not unlock after a definitive Apple verification failure',
      () async {
        final purchase = _purchase();
        when(mockStore.purchaseSubscription(any)).thenAnswer((_) async {});
        when(mockEntitlement.verifyApple(any)).thenThrow(
          const ApiBusinessException(
            'invalid transaction',
            backendErrorCode: 42902,
          ),
        );
        final provider = SubscriptionProvider(
          subscriptionService: mockStore,
          entitlementService: mockEntitlement,
          platform: PlatformInfo.ios,
        );

        await provider.initialize();
        await provider.purchaseSubscription(SubscriptionTier.monthly);
        resultStream.add(
          PurchaseResult.success(
            purchaseDetails: purchase,
            tier: SubscriptionTier.monthly,
          ),
        );
        await settle();

        verify(mockStore.completePurchase(purchase)).called(1);
        expect(provider.hasPremiumFeatures, isFalse);
        expect(
          provider.errorKind,
          SubscriptionProviderErrorKind.verificationFailed,
        );
      },
    );

    test(
      'restores a valid current entitlement through backend verification',
      () async {
        final purchase = _purchase(id: '100');
        when(
          mockStore.currentAppleEntitlements(),
        ).thenAnswer((_) async => [purchase]);
        when(
          mockEntitlement.verifyApple('100'),
        ).thenAnswer((_) async => premiumStatus);
        when(
          mockEntitlement.getStatus(),
        ).thenAnswer((_) async => premiumStatus);
        final provider = SubscriptionProvider(
          subscriptionService: mockStore,
          entitlementService: mockEntitlement,
          platform: PlatformInfo.ios,
        );

        await provider.restorePurchases();

        verify(mockEntitlement.verifyApple('100')).called(1);
        verify(mockStore.completePurchase(purchase)).called(1);
        expect(provider.subscriptionStatus, premiumStatus);
        expect(provider.hasPremiumFeatures, isTrue);
      },
    );

    test(
      'leaves a transaction unfinished after a transient verification error',
      () async {
        final purchase = _purchase();
        when(mockStore.purchaseSubscription(any)).thenAnswer((_) async {});
        when(
          mockEntitlement.verifyApple(any),
        ).thenThrow(const NetworkException('offline'));
        final provider = SubscriptionProvider(
          subscriptionService: mockStore,
          entitlementService: mockEntitlement,
          platform: PlatformInfo.ios,
        );

        await provider.initialize();
        await provider.purchaseSubscription(SubscriptionTier.monthly);
        resultStream.add(
          PurchaseResult.success(
            purchaseDetails: purchase,
            tier: SubscriptionTier.monthly,
          ),
        );
        await settle();

        verifyNever(mockStore.completePurchase(any));
        expect(provider.hasPremiumFeatures, isFalse);
      },
    );

    test('reports and completes a restored transaction with no ID', () async {
      final purchase = _purchase(id: null);
      when(
        mockStore.currentAppleEntitlements(),
      ).thenAnswer((_) async => [purchase]);
      final provider = SubscriptionProvider(
        subscriptionService: mockStore,
        entitlementService: mockEntitlement,
        platform: PlatformInfo.ios,
      );

      await provider.restorePurchases();

      verifyNever(mockEntitlement.verifyApple(any));
      verify(mockStore.completePurchase(purchase)).called(1);
      expect(provider.hasPremiumFeatures, isFalse);
      expect(
        provider.errorKind,
        SubscriptionProviderErrorKind.verificationFailed,
      );
    });

    test('serializes foreground refreshes and uses backend status', () async {
      final gate = Completer<List<PurchaseDetails>>();
      when(mockStore.currentAppleEntitlements()).thenAnswer((_) => gate.future);
      final provider = SubscriptionProvider(
        subscriptionService: mockStore,
        entitlementService: mockEntitlement,
        platform: PlatformInfo.ios,
      );

      final first = provider.refreshEntitlements();
      final second = provider.refreshEntitlements(userInitiated: true);
      gate.complete(<PurchaseDetails>[]);
      await Future.wait([first, second]);

      verify(mockStore.currentAppleEntitlements()).called(1);
      verify(mockEntitlement.getStatus()).called(1);
      expect(provider.subscriptionStatus, freeStatus);
    });

    test(
      'retains premium status when the current entitlement read fails',
      () async {
        final provider = await loadPremiumProvider();
        when(
          mockStore.currentAppleEntitlements(),
        ).thenThrow(const NetworkException('offline'));

        await provider.refreshEntitlements();

        expect(provider.subscriptionStatus, premiumStatus);
        expect(provider.hasPremiumFeatures, isTrue);
      },
    );

    test(
      'retains premium status when Apple verification fails during refresh',
      () async {
        final provider = await loadPremiumProvider();
        final purchase = _purchase(id: 'transaction-2');
        when(
          mockStore.currentAppleEntitlements(),
        ).thenAnswer((_) async => [purchase]);
        when(
          mockEntitlement.verifyApple('transaction-2'),
        ).thenThrow(const NetworkException('offline'));

        await provider.refreshEntitlements();

        expect(provider.subscriptionStatus, premiumStatus);
        expect(provider.hasPremiumFeatures, isTrue);
      },
    );

    test(
      'retains premium status when the backend status refresh fails',
      () async {
        final provider = await loadPremiumProvider();
        when(
          mockEntitlement.getStatus(),
        ).thenThrow(const NetworkException('offline'));

        await provider.refreshEntitlements();

        expect(provider.subscriptionStatus, premiumStatus);
        expect(provider.hasPremiumFeatures, isTrue);
      },
    );

    test(
      'never exposes purchase controls on an unsupported platform',
      () async {
        final provider = SubscriptionProvider(
          subscriptionService: mockStore,
          entitlementService: mockEntitlement,
          platform: PlatformInfo.linux,
        );

        await provider.initialize();
        await provider.purchaseSubscription(SubscriptionTier.monthly);

        verifyNever(mockStore.purchaseSubscription(any));
        expect(
          provider.errorKind,
          SubscriptionProviderErrorKind.platformUnavailable,
        );
      },
    );

    group('Google Play', () {
      late SubscriptionProvider provider;
      final purchase = playPurchase(status: PurchaseStatus.purchased);

      setUp(() {
        when(mockStore.purchaseSubscription(any)).thenAnswer((_) async {});
        when(mockStore.getPastPurchases()).thenAnswer((_) async => []);
        when(
          mockEntitlement.verifyGoogle(any),
        ).thenAnswer((_) async => premiumStatus);
        provider = SubscriptionProvider(
          subscriptionService: mockStore,
          entitlementService: mockEntitlement,
          platform: PlatformInfo.android,
        );
      });

      Future<void> buy([PurchaseResult? result]) async {
        await provider.purchaseSubscription(SubscriptionTier.monthly);
        resultStream.add(
          result ??
              PurchaseResult.success(
                purchaseDetails: purchase,
                tier: SubscriptionTier.monthly,
              ),
        );
        await settle();
      }

      test('loads the Play products', () async {
        final products = [_product('premium_monthly')];
        when(
          mockStore.getAvailableProducts(),
        ).thenAnswer((_) async => products);

        await provider.initialize();

        expect(provider.availableProducts, products);
      });

      test('verifies the purchase token, then completes', () async {
        await buy();

        verifyInOrder([
          mockEntitlement.verifyGoogle('play-token'),
          mockStore.completePurchase(purchase),
        ]);
        verifyNever(mockEntitlement.verifyApple(any));
        expect(provider.hasPremiumFeatures, isTrue);
        expect(provider.isPurchasing, isFalse);
      });

      for (final (name, error, kind) in [
        (
          'the server rejects it',
          const ApiBusinessException('rejected', backendErrorCode: 42907),
          SubscriptionProviderErrorKind.verificationFailed,
        ),
        (
          'the network is down',
          const NetworkException('offline'),
          SubscriptionProviderErrorKind.generic,
        ),
      ]) {
        test('$name: stays unfinished and is verified next launch', () async {
          when(
            mockEntitlement.verifyGoogle(any),
          ).thenAnswer((_) async => throw error);
          await buy();

          verifyNever(mockStore.completePurchase(any));
          expect(provider.hasPremiumFeatures, isFalse);
          expect(provider.isPurchasing, isFalse);
          expect(provider.errorKind, kind);

          // A new provider is a new launch; Play still reports the purchase.
          final owned = playPurchase();
          when(mockStore.getPastPurchases()).thenAnswer((_) async => [owned]);
          when(
            mockEntitlement.getStatus(),
          ).thenAnswer((_) async => premiumStatus);
          final relaunched = SubscriptionProvider(
            subscriptionService: mockStore,
            entitlementService: mockEntitlement,
            platform: PlatformInfo.android,
          );

          // Still failing: the retry does not finish it either.
          await relaunched.onLogin();
          verifyNever(mockStore.completePurchase(any));

          when(
            mockEntitlement.verifyGoogle(any),
          ).thenAnswer((_) async => premiumStatus);
          clearInteractions(mockEntitlement);
          await relaunched.onLogin();

          verify(mockEntitlement.verifyGoogle('play-token')).called(1);
          verify(mockStore.completePurchase(owned)).called(1);
          expect(relaunched.hasPremiumFeatures, isTrue);
        });
      }

      test('a purchase and a resume refresh share one verification', () async {
        final verification = Completer<EntitlementStatus>();
        when(
          mockStore.getPastPurchases(),
        ).thenAnswer((_) async => [playPurchase()]);
        when(
          mockEntitlement.verifyGoogle(any),
        ).thenAnswer((_) => verification.future);
        await buy();
        final refresh = provider.refreshEntitlements();
        await settle();
        verification.complete(premiumStatus);
        await refresh;

        verify(mockEntitlement.verifyGoogle('play-token')).called(1);

        // The next refresh asks the server again.
        await provider.refreshEntitlements();
        verify(mockEntitlement.verifyGoogle('play-token')).called(1);
      });

      test('a pending payment frees the buttons until it clears', () async {
        await buy(PurchaseResult.pending());

        expect(provider.isPurchasing, isFalse);
        expect(provider.errorKind, SubscriptionProviderErrorKind.pending);
        verifyNever(mockEntitlement.verifyGoogle(any));

        when(
          mockStore.getPastPurchases(),
        ).thenAnswer((_) async => [playPurchase()]);
        await provider.refreshEntitlements();
        expect(provider.errorKind, isNull);
      });

      test('restore reports a rejected purchase', () async {
        when(
          mockStore.getPastPurchases(),
        ).thenAnswer((_) async => [playPurchase()]);
        when(mockEntitlement.verifyGoogle(any)).thenAnswer(
          (_) async => throw const ApiBusinessException(
            'rejected',
            backendErrorCode: 42907,
          ),
        );

        await provider.restorePurchases();

        verifyNever(mockStore.completePurchase(any));
        expect(
          provider.errorKind,
          SubscriptionProviderErrorKind.verificationFailed,
        );
      });
    });

    test('maps generic service errors and keeps their reference', () async {
      const message = 'An unexpected error occurred. (ref: trace-123)';
      when(
        mockEntitlement.getStatus(),
      ).thenThrow(const ApiBusinessException(message));
      final provider = SubscriptionProvider(
        subscriptionService: mockStore,
        entitlementService: mockEntitlement,
        platform: PlatformInfo.ios,
      );

      await provider.loadSubscriptionStatus();

      expect(provider.errorKind, SubscriptionProviderErrorKind.generic);
      expect(provider.errorMessage, message);
      expect(provider.errorReference, 'trace-123');
    });

    SubscriptionProvider iosProvider() => SubscriptionProvider(
      subscriptionService: mockStore,
      entitlementService: mockEntitlement,
      platform: PlatformInfo.ios,
    );

    test('keeps store products across language setup and re-login', () async {
      final product = _product('premium_monthly');
      when(mockStore.getAvailableProducts()).thenAnswer((_) async => [product]);
      final provider = iosProvider();

      // AppStateProvider sends this pair on every authenticated notification.
      provider.clearAllData();
      await provider.onAuthStateChanged(true);
      expect(provider.availableProducts, [product]);

      provider.clearAllData();
      await provider.onAuthStateChanged(true);
      expect(provider.availableProducts, [product]);

      provider.clearAllData();
      await provider.onAuthStateChanged(false);
      provider.clearAllData();
      await provider.onAuthStateChanged(true);
      expect(provider.availableProducts, [product]);
    });

    test('retries a failed store initialization and its listener', () async {
      var attempts = 0;
      when(mockStore.initialize()).thenAnswer((_) async {
        if (++attempts == 1) throw _storeUnavailable;
      });
      when(mockStore.purchaseSubscription(any)).thenAnswer((_) async {});
      final provider = iosProvider();

      await provider.initialize();
      expect(resultStream.hasListener, isFalse);
      expect(provider.errorKind, SubscriptionProviderErrorKind.generic);

      await provider.initialize();
      expect(resultStream.hasListener, isTrue);
      expect(provider.errorKind, isNull);

      await provider.purchaseSubscription(SubscriptionTier.monthly);
      expect(provider.isPurchasing, isTrue);
      resultStream.add(PurchaseResult.cancelled());
      await settle();
      expect(provider.isPurchasing, isFalse);
    });

    test('concurrent initialize calls attach one listener', () async {
      final storeReady = Completer<void>();
      when(mockStore.initialize()).thenAnswer((_) => storeReady.future);
      final provider = iosProvider();

      final calls = [provider.initialize(), provider.initialize()];
      storeReady.complete();
      await Future.wait(calls);

      verify(mockStore.purchaseStream).called(1);
      verify(mockStore.getAvailableProducts()).called(1);
    });

    test('does not start a purchase without a listener', () async {
      when(
        mockStore.initialize(),
      ).thenAnswer((_) async => throw _storeUnavailable);
      final provider = iosProvider();

      await provider.purchaseSubscription(SubscriptionTier.monthly);

      verifyNever(mockStore.purchaseSubscription(any));
      expect(provider.isPurchasing, isFalse);
      expect(provider.errorKind, SubscriptionProviderErrorKind.generic);
    });

    test('a product query leaves a purchase error in place', () async {
      when(mockStore.purchaseSubscription(any)).thenThrow(
        const SubscriptionStoreException(
          SubscriptionStoreErrorKind.purchaseFailed,
          'purchase failed',
        ),
      );
      final provider = iosProvider();
      await provider.purchaseSubscription(SubscriptionTier.monthly);

      await provider.loadAvailableProducts();

      expect(provider.errorKind, SubscriptionProviderErrorKind.purchaseFailed);
    });

    test('clearAllData resets errors and purchasing state', () async {
      when(mockStore.purchaseSubscription(any)).thenAnswer((_) async {});
      when(
        mockEntitlement.getStatus(),
      ).thenThrow(const ApiBusinessException('failed'));
      final provider = iosProvider();
      await provider.purchaseSubscription(SubscriptionTier.monthly);
      await provider.loadSubscriptionStatus();
      expect(provider.isPurchasing, isTrue);
      expect(provider.errorMessage, isNotNull);

      provider.clearAllData();

      expect(provider.isPurchasing, isFalse);
      expect(provider.errorMessage, isNull);
      expect(provider.errorKind, isNull);
    });

    test('clearAllData removes the last backend entitlement', () async {
      final provider = SubscriptionProvider(
        subscriptionService: mockStore,
        entitlementService: mockEntitlement,
        platform: PlatformInfo.ios,
      );

      await provider.initialize();
      provider.clearAllData();

      expect(provider.hasPremiumFeatures, isFalse);
      expect(provider.subscriptionStatus.savedWordCount, 0);
      expect(provider.isPurchasingTier(SubscriptionTier.monthly), isFalse);
    });
  });
}
