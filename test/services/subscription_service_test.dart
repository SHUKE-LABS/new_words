import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/billing_client_wrappers.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:new_words/entities/purchase_result.dart';
import 'package:new_words/entities/subscription_tier.dart';
import 'package:new_words/services/subscription_service.dart';
import 'package:new_words/utils/platform_info.dart';

import '../mocks/google_play_fixtures.dart';
import '../mocks/mock_app_logger.dart';

@GenerateMocks([InAppPurchase])
import 'subscription_service_test.mocks.dart';

ProductDetails _product(String id) => ProductDetails(
  id: id,
  title: id,
  description: id,
  price: '\$1.99',
  rawPrice: 1.99,
  currencyCode: 'USD',
);

PurchaseDetails _purchase({
  required PurchaseStatus status,
  required bool pendingCompletePurchase,
  String productID = 'premium_monthly',
  String? purchaseID = 'purchase-1',
  String transactionDate = '1704067200000',
  IAPError? error,
}) {
  final details = PurchaseDetails(
    purchaseID: purchaseID,
    productID: productID,
    verificationData: PurchaseVerificationData(
      localVerificationData: 'local',
      serverVerificationData: 'server',
      source: 'test',
    ),
    transactionDate: transactionDate,
    status: status,
  );
  details.pendingCompletePurchase = pendingCompletePurchase;
  details.error = error;
  return details;
}

void main() {
  group('SubscriptionService', () {
    late MockInAppPurchase mockIap;
    late MockAppLogger mockLogger;
    late StreamController<List<PurchaseDetails>> platformStream;
    late SubscriptionService service;

    setUp(() {
      mockIap = MockInAppPurchase();
      mockLogger = MockAppLogger();
      platformStream = StreamController<List<PurchaseDetails>>.broadcast();

      when(mockIap.isAvailable()).thenAnswer((_) async => true);
      when(mockIap.purchaseStream).thenAnswer((_) => platformStream.stream);
      when(mockIap.completePurchase(any)).thenAnswer((_) async {});

      service = SubscriptionService(
        inAppPurchase: mockIap,
        logger: mockLogger,
        platform: PlatformInfo.ios,
        restoreSettleDelay: Duration.zero,
      );
    });

    tearDown(() async {
      await platformStream.close();
    });

    /// Drains the event queue so the async purchase-stream handler, and the
    /// completePurchase future it awaits, both run to completion.
    Future<void> settle() => pumpEventQueue();

    test('overlapping initialize calls attach one store listener', () async {
      await Future.wait([service.initialize(), service.initialize()]);

      verify(mockIap.purchaseStream).called(1);
    });

    test('initialize can be retried after a failure', () async {
      when(mockIap.isAvailable()).thenAnswer((_) async => false);
      await expectLater(
        service.initialize(),
        throwsA(isA<SubscriptionStoreException>()),
      );

      when(mockIap.isAvailable()).thenAnswer((_) async => true);
      await service.initialize();

      verify(mockIap.purchaseStream).called(1);
    });

    group('purchaseSubscription', () {
      // Subscriptions and one-time products deliberately share one code path:
      // in_app_purchase treats subscriptions as non-consumable products.
      for (final tier in [SubscriptionTier.monthly, SubscriptionTier.yearly]) {
        test(
          '${tier.name} initiates via buyNonConsumable exactly once',
          () async {
            when(mockIap.queryProductDetails(any)).thenAnswer(
              (_) async => ProductDetailsResponse(
                productDetails: [_product(tier.productId)],
                notFoundIDs: const [],
              ),
            );
            when(
              mockIap.buyNonConsumable(
                purchaseParam: anyNamed('purchaseParam'),
              ),
            ).thenAnswer((_) async => true);

            await service.purchaseSubscription(tier);

            final captured = verify(
              mockIap.buyNonConsumable(
                purchaseParam: captureAnyNamed('purchaseParam'),
              ),
            ).captured;
            expect(captured, hasLength(1));
            expect(
              (captured.single as PurchaseParam).productDetails.id,
              tier.productId,
            );
            verifyNever(
              mockIap.buyConsumable(purchaseParam: anyNamed('purchaseParam')),
            );
          },
        );
      }

      test(
        'a false result from buyNonConsumable surfaces as a failure result',
        () async {
          when(mockIap.queryProductDetails(any)).thenAnswer(
            (_) async => ProductDetailsResponse(
              productDetails: [_product('premium_monthly')],
              notFoundIDs: const [],
            ),
          );
          when(
            mockIap.buyNonConsumable(purchaseParam: anyNamed('purchaseParam')),
          ).thenAnswer((_) async => false);

          final results = <PurchaseResult>[];
          service.purchaseStream.listen(results.add);

          await expectLater(
            service.purchaseSubscription(SubscriptionTier.monthly),
            throwsA(isA<Exception>()),
          );
          await settle();

          expect(results, isEmpty);
        },
      );

      test('the free tier never reaches the store', () async {
        await expectLater(
          service.purchaseSubscription(SubscriptionTier.free),
          throwsA(isA<Exception>()),
        );

        verifyNever(mockIap.queryProductDetails(any));
        verifyNever(
          mockIap.buyNonConsumable(purchaseParam: anyNamed('purchaseParam')),
        );
      });
    });

    group('purchase result delivery', () {
      for (final status in [PurchaseStatus.purchased]) {
        test('${status.name} is emitted without acknowledging it', () async {
          await service.initialize();
          final details = _purchase(
            status: status,
            pendingCompletePurchase: true,
          );
          final emitted = <PurchaseResult>[];
          service.purchaseStream.listen(emitted.add);

          platformStream.add([details]);
          await settle();

          expect(emitted, hasLength(1));
          expect(emitted.single.success, isTrue);
          verifyNever(mockIap.completePurchase(any));
        });
      }

      for (final status in [PurchaseStatus.error, PurchaseStatus.canceled]) {
        test('${status.name} is completed when flagged by the store', () async {
          await service.initialize();
          final details = _purchase(
            status: status,
            pendingCompletePurchase: true,
            error: status == PurchaseStatus.error
                ? IAPError(source: 'test', code: 'e', message: 'boom')
                : null,
          );

          platformStream.add([details]);
          await settle();

          verify(mockIap.completePurchase(details)).called(1);
        });

        test(
          '${status.name} is not completed when not flagged by the store',
          () async {
            await service.initialize();
            final details = _purchase(
              status: status,
              pendingCompletePurchase: false,
              error: status == PurchaseStatus.error
                  ? IAPError(source: 'test', code: 'e', message: 'boom')
                  : null,
            );

            platformStream.add([details]);
            await settle();

            verifyNever(mockIap.completePurchase(any));
          },
        );
      }

      test('a pending update is never completed', () async {
        await service.initialize();

        platformStream.add([
          _purchase(
            status: PurchaseStatus.pending,
            pendingCompletePurchase: false,
          ),
        ]);
        await settle();

        verifyNever(mockIap.completePurchase(any));
      });

      test(
        'a completePurchase failure is logged and the stream stays live',
        () async {
          await service.initialize();
          when(mockIap.completePurchase(any)).thenAnswer((_) async {
            throw Exception('acknowledgement rejected');
          });

          final failing = _purchase(
            status: PurchaseStatus.purchased,
            pendingCompletePurchase: true,
          );
          await service.completePurchase(failing);

          expect(
            mockLogger.errorLogs,
            contains(
              allOf(
                contains('Failed to complete purchase'),
                contains('premium_monthly'),
              ),
            ),
          );

          // The listener must still be attached: an uncaught error would have
          // cancelled the subscription and silently killed all later updates.
          final later = _purchase(
            status: PurchaseStatus.restored,
            pendingCompletePurchase: true,
            productID: 'premium_yearly',
          );
          await service.completePurchase(later);

          verify(mockIap.completePurchase(later)).called(1);
        },
      );

      test(
        'the provider can acknowledge a verified purchase explicitly',
        () async {
          await service.initialize();
          final details = _purchase(
            status: PurchaseStatus.purchased,
            pendingCompletePurchase: true,
          );

          await service.completePurchase(details);

          verify(mockIap.completePurchase(details)).called(1);
        },
      );
    });

    group('current Apple entitlements', () {
      test(
        'collects StoreKit current entitlements without completing them',
        () async {
          final entitlement = _purchase(
            status: PurchaseStatus.restored,
            pendingCompletePurchase: true,
            productID: 'premium_yearly',
          );
          when(mockIap.restorePurchases()).thenAnswer((_) async {
            platformStream.add([entitlement]);
          });

          final entitlements = await service.currentAppleEntitlements();

          expect(entitlements, hasLength(1));
          expect(entitlements.single, same(entitlement));
          verify(mockIap.restorePurchases()).called(1);
          verifyNever(mockIap.completePurchase(any));
        },
      );

      for (final status in [
        PurchaseStatus.purchased,
        PurchaseStatus.error,
        PurchaseStatus.canceled,
      ]) {
        test(
          'routes ${status.name} updates while an entitlement read is active',
          () async {
            final restored = _purchase(
              status: PurchaseStatus.restored,
              pendingCompletePurchase: true,
              productID: 'premium_yearly',
            );
            final result = _purchase(
              status: status,
              pendingCompletePurchase: true,
              error: status == PurchaseStatus.error
                  ? IAPError(source: 'test', code: 'e', message: 'boom')
                  : null,
            );
            final emitted = <PurchaseResult>[];
            service.purchaseStream.listen(emitted.add);
            when(mockIap.restorePurchases()).thenAnswer((_) async {
              platformStream.add([restored]);
              platformStream.add([result]);
            });

            final entitlements = await service.currentAppleEntitlements();
            await settle();

            expect(entitlements, contains(same(restored)));
            expect(emitted, hasLength(1));
            expect(emitted.single.success, status == PurchaseStatus.purchased);
            if (status == PurchaseStatus.purchased) {
              expect(emitted.single.purchaseDetails, same(result));
              verifyNever(mockIap.completePurchase(any));
            } else {
              verify(mockIap.completePurchase(result)).called(1);
            }
          },
        );
      }

      test(
        'drops a restored update that arrives after the entitlement read',
        () async {
          final emitted = <PurchaseResult>[];
          service.purchaseStream.listen(emitted.add);
          when(mockIap.restorePurchases()).thenAnswer((_) async {});

          await service.currentAppleEntitlements();
          platformStream.add([
            _purchase(
              status: PurchaseStatus.restored,
              pendingCompletePurchase: true,
            ),
          ]);
          await settle();

          expect(emitted, isEmpty);
          verifyNever(mockIap.completePurchase(any));
        },
      );

      test('shares one in-flight current-entitlement read', () async {
        final restoreGate = Completer<void>();
        when(mockIap.restorePurchases()).thenAnswer((_) async {
          await restoreGate.future;
          platformStream.add([
            _purchase(
              status: PurchaseStatus.restored,
              pendingCompletePurchase: true,
            ),
          ]);
        });

        final first = service.currentAppleEntitlements();
        final second = service.currentAppleEntitlements();
        await Future<void>.delayed(Duration.zero);
        verify(mockIap.restorePurchases()).called(1);

        restoreGate.complete();
        final results = await Future.wait([first, second]);

        expect(results[0], hasLength(1));
        expect(results[1], same(results[0]));
      });
    });

    group('latest entitlement selection', () {
      test('selects the newest valid recurring Apple transaction', () {
        final older = _purchase(
          status: PurchaseStatus.restored,
          pendingCompletePurchase: true,
          productID: 'premium_monthly',
          transactionDate: '1704067200000',
        );
        final newest = _purchase(
          status: PurchaseStatus.purchased,
          pendingCompletePurchase: true,
          productID: 'premium_yearly',
          transactionDate: '1704153600000',
        );

        final selected = SubscriptionService.latestAppleEntitlement([
          older,
          newest,
          _purchase(
            status: PurchaseStatus.pending,
            pendingCompletePurchase: false,
          ),
          _purchase(
            status: PurchaseStatus.purchased,
            pendingCompletePurchase: false,
            productID: 'lifetime',
          ),
        ]);

        expect(selected, same(newest));
      });

      test('parses StoreKit 2 transaction date strings', () {
        final older = _purchase(
          status: PurchaseStatus.restored,
          pendingCompletePurchase: true,
          purchaseID: '100',
          transactionDate: '2024-01-01 00:00:00',
        );
        final newest = _purchase(
          status: PurchaseStatus.purchased,
          pendingCompletePurchase: true,
          purchaseID: '99',
          transactionDate: '2024-01-02 00:00:00',
        );

        expect(
          SubscriptionService.latestAppleTransaction([older, newest]),
          same(newest),
        );
      });

      test('compares numeric transaction IDs when dates tie', () {
        final lower = _purchase(
          status: PurchaseStatus.restored,
          pendingCompletePurchase: true,
          purchaseID: '99',
          transactionDate: '2024-01-01 00:00:00',
        );
        final higher = _purchase(
          status: PurchaseStatus.purchased,
          pendingCompletePurchase: true,
          purchaseID: '100',
          transactionDate: '2024-01-01 00:00:00',
        );

        expect(
          SubscriptionService.latestAppleTransaction([lower, higher]),
          same(higher),
        );
      });

      test('ignores a transaction without an ID', () {
        final purchase = _purchase(
          status: PurchaseStatus.purchased,
          pendingCompletePurchase: true,
          purchaseID: null,
        );

        expect(SubscriptionService.latestAppleEntitlement([purchase]), isNull);
      });
    });

    group('Google Play', () {
      setUp(() {
        service = SubscriptionService(
          inAppPurchase: mockIap,
          logger: mockLogger,
          platform: PlatformInfo.android,
          restoreSettleDelay: Duration.zero,
        );
      });

      void stubProducts(List<ProductDetails> products) {
        when(mockIap.queryProductDetails(any)).thenAnswer(
          (_) async => ProductDetailsResponse(
            productDetails: products,
            notFoundIDs: const [],
          ),
        );
      }

      void stubOwned(List<PurchaseDetails> purchases) {
        when(mockIap.restorePurchases()).thenAnswer((_) async {
          platformStream.add(purchases);
        });
      }

      Future<GooglePlayPurchaseParam> buy(SubscriptionTier tier) async {
        when(
          mockIap.buyNonConsumable(purchaseParam: anyNamed('purchaseParam')),
        ).thenAnswer((_) async => true);
        await service.purchaseSubscription(tier);
        return verify(
              mockIap.buyNonConsumable(
                purchaseParam: captureAnyNamed('purchaseParam'),
              ),
            ).captured.single
            as GooglePlayPurchaseParam;
      }

      final plans = [
        ...playProducts('premium_monthly', price: r'$4.99', offerPrice: r'$1'),
        ...playProducts('premium_yearly', price: r'$39.99'),
      ];

      test('sells the regular base plan of each product', () async {
        stubProducts(plans);

        final products = await service.getAvailableProducts();

        expect(products.map((p) => p.id), [
          'premium_monthly',
          'premium_yearly',
        ]);
        expect(products.map((p) => p.price), [r'$4.99', r'$39.99']);
      });

      test('an empty Play response is a failed load', () async {
        stubProducts([]);

        await expectLater(
          service.getAvailableProducts(),
          throwsA(
            isA<SubscriptionStoreException>().having(
              (e) => e.kind,
              'kind',
              SubscriptionStoreErrorKind.unavailable,
            ),
          ),
        );
      });

      test('buys the base plan when nothing is owned', () async {
        stubProducts(plans);
        stubOwned([]);

        final param = await buy(SubscriptionTier.monthly);

        expect(
          (param.productDetails as GooglePlayProductDetails).offerToken,
          'base-token',
        );
        expect(param.changeSubscriptionParam, isNull);
      });

      test('a plan change replaces the owned subscription', () async {
        final monthly = playPurchase();
        stubProducts(plans);
        stubOwned([monthly]);

        final param = await buy(SubscriptionTier.yearly);

        expect(param.productDetails.id, 'premium_yearly');
        expect(param.changeSubscriptionParam!.oldPurchaseDetails, monthly);
      });

      test('does not buy when owned purchases cannot be read', () async {
        stubProducts(plans);
        when(mockIap.restorePurchases()).thenThrow(Exception('billing down'));

        await expectLater(
          service.purchaseSubscription(SubscriptionTier.yearly),
          throwsA(isA<SubscriptionStoreException>()),
        );
        verifyNever(
          mockIap.buyNonConsumable(purchaseParam: anyNamed('purchaseParam')),
        );
      });

      test('reads owned purchases except one awaiting payment', () async {
        final paid = playPurchase();
        stubOwned([
          paid,
          playPurchase(
            productId: 'premium_yearly',
            state: PurchaseStateWrapper.pending,
          ),
        ]);

        expect(await service.getPastPurchases(), [paid]);
      });

      test('reports a pending payment', () async {
        final emitted = <PurchaseResult>[];
        service.purchaseStream.listen(emitted.add);
        await service.initialize();

        platformStream.add([
          playPurchase(
            status: PurchaseStatus.pending,
            state: PurchaseStateWrapper.pending,
          ),
        ]);
        await settle();

        expect(emitted.single.isPending, isTrue);
        verifyNever(mockIap.completePurchase(any));
      });

      for (final (status, productId) in [
        (PurchaseStatus.purchased, 'premium_monthly'),
        (PurchaseStatus.purchased, 'unknown_product'),
        (PurchaseStatus.error, 'premium_monthly'),
        (PurchaseStatus.canceled, 'premium_monthly'),
      ]) {
        test('never completes ${status.name} $productId by itself', () async {
          await service.initialize();

          platformStream.add([
            playPurchase(productId: productId, status: status),
          ]);
          await settle();

          verifyNever(mockIap.completePurchase(any));
        });
      }
    });

    group('dispose', () {
      test('does not throw before initialize has run', () {
        expect(service.dispose, returnsNormally);
      });

      test('does not throw after initialize failed', () async {
        when(mockIap.isAvailable()).thenAnswer((_) async => false);

        await expectLater(service.initialize(), throwsA(isA<Exception>()));
        expect(service.dispose, returnsNormally);
      });

      test(
        'cancels the platform subscription after a successful initialize',
        () async {
          await service.initialize();
          service.dispose();

          platformStream.add([
            _purchase(
              status: PurchaseStatus.purchased,
              pendingCompletePurchase: true,
            ),
          ]);
          await settle();

          verifyNever(mockIap.completePurchase(any));
        },
      );
    });
  });
}
