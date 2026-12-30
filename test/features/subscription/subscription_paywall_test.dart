import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:mockito/mockito.dart';
import 'package:new_words/common/foundation/service_exceptions.dart';
import 'package:new_words/entities/subscription_status.dart';
import 'package:new_words/entities/subscription_tier.dart';
import 'package:new_words/features/subscription/presentation/subscription_paywall_screen.dart';
import 'package:new_words/generated/app_localizations.dart';
import 'package:new_words/providers/subscription_provider.dart';
import 'package:new_words/services/subscription_service.dart';
import 'package:new_words/theme/new_words_theme.dart';
import 'package:new_words/utils/platform_info.dart';
import 'package:provider/provider.dart';

import '../../providers/subscription_provider_test.mocks.dart';
import '../legal/recording_legal_link_launcher.dart';

ProductDetails _product(String id, String price) => ProductDetails(
  id: id,
  title: id,
  description: id,
  price: price,
  rawPrice: 1,
  currencyCode: 'USD',
);

void main() {
  late MockSubscriptionService mockStore;
  late MockEntitlementService mockEntitlement;

  setUp(() {
    mockStore = MockSubscriptionService();
    mockEntitlement = MockEntitlementService();
    when(mockStore.purchaseStream).thenAnswer((_) => const Stream.empty());
    when(mockStore.initialize()).thenAnswer((_) async {});
    when(mockStore.dispose()).thenReturn(null);
    when(mockStore.getAvailableProducts()).thenAnswer((_) async => []);
  });

  SubscriptionProvider provider({PlatformInfo platform = PlatformInfo.ios}) {
    return SubscriptionProvider(
      subscriptionService: mockStore,
      entitlementService: mockEntitlement,
      platform: platform,
    );
  }

  Widget wrap(Widget child, {Locale? locale}) => MaterialApp(
    locale: locale,
    theme: newWordsTheme(),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: child,
  );

  testWidgets('renders returned cap using grandfathered wording', (
    tester,
  ) async {
    final subscription = provider();
    when(mockEntitlement.getStatus()).thenAnswer(
      (_) async =>
          const EntitlementStatus.free(savedWordCount: 501, wordCap: 500),
    );
    await subscription.loadSubscriptionStatus();

    await tester.pumpWidget(
      wrap(
        ChangeNotifierProvider.value(
          value: subscription,
          child: const SubscriptionPaywallScreen(platform: PlatformInfo.ios),
        ),
      ),
    );

    expect(find.text('501 words · upgrade for unlimited'), findsOneWidget);
    expect(find.text('501/500 words'), findsNothing);
  });

  testWidgets('renders the premium plan and expiry date', (tester) async {
    final subscription = provider();
    when(mockEntitlement.getStatus()).thenAnswer(
      (_) async => EntitlementStatus.premium(
        savedWordCount: 0,
        wordCap: 0,
        premiumPeriod: null,
        premiumExpiresAt: DateTime.utc(2025, 1, 2),
      ),
    );
    when(mockStore.getAvailableProducts()).thenAnswer(
      (_) async => [
        _product(SubscriptionTier.monthly.productId, '\$4.99'),
        _product(SubscriptionTier.yearly.productId, '\$39.99'),
      ],
    );
    await subscription.loadSubscriptionStatus();
    await subscription.initialize();

    await tester.pumpWidget(
      wrap(
        ChangeNotifierProvider.value(
          value: subscription,
          child: const SubscriptionPaywallScreen(platform: PlatformInfo.ios),
        ),
      ),
    );

    expect(find.text('Premium'), findsOneWidget);
    expect(find.text('Unlimited vocabulary'), findsOneWidget);
    expect(find.textContaining('Expires on'), findsOneWidget);
    expect(find.text('Current plan'), findsNothing);
    expect(find.text('Subscribe'), findsNWidgets(2));
  });

  testWidgets('renders the yearly premium period', (tester) async {
    final subscription = provider();
    when(mockEntitlement.getStatus()).thenAnswer(
      (_) async => const EntitlementStatus.premium(
        savedWordCount: 0,
        wordCap: 0,
        premiumPeriod: SubscriptionTier.yearly,
      ),
    );
    await subscription.loadSubscriptionStatus();

    await tester.pumpWidget(
      wrap(
        ChangeNotifierProvider.value(
          value: subscription,
          child: const SubscriptionPaywallScreen(platform: PlatformInfo.ios),
        ),
      ),
    );

    expect(find.text('Premium · Yearly'), findsOneWidget);
  });

  testWidgets('renders the backend cap for a free user below the cap', (
    tester,
  ) async {
    final subscription = provider();
    when(mockEntitlement.getStatus()).thenAnswer(
      (_) async =>
          const EntitlementStatus.free(savedWordCount: 42, wordCap: 100),
    );
    await subscription.loadSubscriptionStatus();

    await tester.pumpWidget(
      wrap(
        ChangeNotifierProvider.value(
          value: subscription,
          child: const SubscriptionPaywallScreen(platform: PlatformInfo.ios),
        ),
      ),
    );

    expect(find.text('42/100 words'), findsOneWidget);
    expect(find.text('42/500 words'), findsNothing);
  });

  testWidgets('uses store prices for only monthly and yearly products', (
    tester,
  ) async {
    final subscription = provider();
    when(mockStore.getAvailableProducts()).thenAnswer(
      (_) async => [
        _product(SubscriptionTier.monthly.productId, '\$4.99'),
        _product(SubscriptionTier.yearly.productId, '\$39.99'),
      ],
    );
    await subscription.initialize();

    await tester.pumpWidget(
      wrap(
        ChangeNotifierProvider.value(
          value: subscription,
          child: const SubscriptionPaywallScreen(platform: PlatformInfo.ios),
        ),
      ),
    );

    expect(find.textContaining('\$4.99'), findsOneWidget);
    expect(find.textContaining('\$39.99'), findsOneWidget);
    expect(find.textContaining('lifetime'), findsNothing);
    expect(find.text('Subscribe'), findsNWidgets(2));
    expect(find.text('Already subscribed? Restore purchases'), findsOneWidget);
  });

  group('plan buttons', () {
    Future<void> openPaywall(
      WidgetTester tester,
      EntitlementStatus status, {
      Locale? locale,
    }) async {
      when(mockEntitlement.getStatus()).thenAnswer((_) async => status);
      when(mockStore.getAvailableProducts()).thenAnswer(
        (_) async => [
          _product(SubscriptionTier.monthly.productId, '\$4.99'),
          _product(SubscriptionTier.yearly.productId, '\$39.99'),
        ],
      );
      final subscription = provider();
      await subscription.loadSubscriptionStatus();
      await subscription.initialize();
      await tester.pumpWidget(
        wrap(
          ChangeNotifierProvider.value(
            value: subscription,
            child: const SubscriptionPaywallScreen(platform: PlatformInfo.ios),
          ),
          locale: locale,
        ),
      );
      await tester.pumpAndSettle();
    }

    EntitlementStatus premium(SubscriptionTier? period) =>
        EntitlementStatus.premium(
          savedWordCount: 0,
          wordCap: 0,
          premiumPeriod: period,
        );

    Finder inCard(SubscriptionTier tier, String text) => find.descendant(
      of: find.widgetWithText(Card, tier.productId),
      matching: find.text(text),
    );

    for (final (active, other) in [
      (SubscriptionTier.monthly, SubscriptionTier.yearly),
      (SubscriptionTier.yearly, SubscriptionTier.monthly),
    ]) {
      testWidgets('offers a switch to ${other.name} from ${active.name}', (
        tester,
      ) async {
        when(mockStore.purchaseSubscription(any)).thenAnswer((_) async {});
        await openPaywall(tester, premium(active));

        expect(inCard(active, 'Current plan'), findsOneWidget);
        expect(inCard(other, 'Switch plan'), findsOneWidget);
        expect(find.text('Current plan'), findsOneWidget);
        expect(find.byType(FilledButton), findsOneWidget);
        expect(find.text('Subscribe'), findsNothing);

        await tester.tap(find.widgetWithText(FilledButton, 'Switch plan'));
        await tester.pump();
        verify(mockStore.purchaseSubscription(other)).called(1);
      });

      for (final language in ['de', 'fr']) {
        testWidgets('fits 320 px in $language with ${active.name} active', (
          tester,
        ) async {
          await tester.binding.setSurfaceSize(const Size(320, 1000));
          addTearDown(() => tester.binding.setSurfaceSize(null));
          final locale = Locale(language);
          final localizations = await AppLocalizations.delegate.load(locale);
          await openPaywall(tester, premium(active), locale: locale);

          expect(tester.takeException(), isNull);
          expect(
            inCard(active, localizations.subscriptionCurrentPlan),
            findsOneWidget,
          );
          expect(inCard(other, localizations.switchPlanButton), findsOneWidget);
        });
      }
    }

    for (final (name, status) in [
      (
        'a free account',
        const EntitlementStatus.free(savedWordCount: 0, wordCap: 500),
      ),
      ('Premium of unknown period', premium(null)),
    ]) {
      testWidgets('says Subscribe on both plans for $name', (tester) async {
        await openPaywall(tester, status);

        expect(
          find.widgetWithText(FilledButton, 'Subscribe'),
          findsNWidgets(2),
        );
        expect(find.text('Switch plan'), findsNothing);
        expect(find.text('Current plan'), findsNothing);
      });
    }
  });

  testWidgets('disables Subscribe while a purchase is in flight', (
    tester,
  ) async {
    final purchaseCompleter = Completer<void>();
    when(mockStore.getAvailableProducts()).thenAnswer(
      (_) async => [
        _product(SubscriptionTier.monthly.productId, '\$4.99'),
        _product(SubscriptionTier.yearly.productId, '\$39.99'),
      ],
    );
    when(
      mockStore.purchaseSubscription(any),
    ).thenAnswer((_) => purchaseCompleter.future);
    final subscription = provider();
    final purchase = subscription.purchaseSubscription(
      SubscriptionTier.monthly,
    );

    await tester.pumpWidget(
      wrap(
        ChangeNotifierProvider.value(
          value: subscription,
          child: const SubscriptionPaywallScreen(platform: PlatformInfo.ios),
        ),
      ),
    );
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(
      tester
          .widgetList<FilledButton>(find.byType(FilledButton))
          .map((button) => button.onPressed),
      everyElement(isNull),
    );

    purchaseCompleter.complete();
    await purchase;
  });

  testWidgets('disables Restore while products are loading', (tester) async {
    final productsCompleter = Completer<List<ProductDetails>>();
    when(
      mockStore.getAvailableProducts(),
    ).thenAnswer((_) => productsCompleter.future);
    final subscription = provider();
    final initialization = subscription.initialize();

    await tester.pumpWidget(
      wrap(
        ChangeNotifierProvider.value(
          value: subscription,
          child: const SubscriptionPaywallScreen(platform: PlatformInfo.ios),
        ),
      ),
    );
    await tester.pump();

    final restore = find.widgetWithText(
      TextButton,
      'Already subscribed? Restore purchases',
    );
    expect(tester.widget<TextButton>(restore).onPressed, isNull);

    productsCompleter.complete([]);
    await initialization;
  });

  testWidgets('restores purchases from the footer for a free account', (
    tester,
  ) async {
    final subscription = provider();
    const status = EntitlementStatus.free(savedWordCount: 0, wordCap: 500);
    when(mockEntitlement.getStatus()).thenAnswer((_) async => status);
    when(mockStore.currentAppleEntitlements()).thenAnswer((_) async => []);
    when(mockStore.getAvailableProducts()).thenAnswer(
      (_) async => [_product(SubscriptionTier.monthly.productId, '\$4.99')],
    );
    await subscription.loadSubscriptionStatus();
    await subscription.initialize();

    await tester.pumpWidget(
      wrap(
        ChangeNotifierProvider.value(
          value: subscription,
          child: const SubscriptionPaywallScreen(platform: PlatformInfo.ios),
        ),
      ),
    );

    final restore = find.widgetWithText(
      TextButton,
      'Already subscribed? Restore purchases',
    );
    expect(restore, findsOneWidget);
    expect(tester.widget<TextButton>(restore).onPressed, isNotNull);
    expect(
      tester.getTopLeft(restore).dy,
      greaterThan(tester.getBottomRight(find.text('premium_monthly')).dy),
    );
    clearInteractions(mockEntitlement);

    await tester.tap(restore);
    await tester.pumpAndSettle();

    verify(mockEntitlement.getStatus()).called(1);
  });

  testWidgets('restores purchases from the footer for a premium account', (
    tester,
  ) async {
    final subscription = provider();
    const status = EntitlementStatus.premium(
      savedWordCount: 0,
      wordCap: 0,
      premiumPeriod: SubscriptionTier.monthly,
    );
    when(mockEntitlement.getStatus()).thenAnswer((_) async => status);
    when(mockStore.currentAppleEntitlements()).thenAnswer((_) async => []);
    await subscription.loadSubscriptionStatus();
    await subscription.initialize();

    await tester.pumpWidget(
      wrap(
        ChangeNotifierProvider.value(
          value: subscription,
          child: const SubscriptionPaywallScreen(platform: PlatformInfo.ios),
        ),
      ),
    );

    final restore = find.widgetWithText(
      TextButton,
      'Already subscribed? Restore purchases',
    );
    expect(restore, findsOneWidget);
    clearInteractions(mockEntitlement);

    await tester.tap(restore);
    await tester.pumpAndSettle();

    verify(mockEntitlement.getStatus()).called(1);
  });

  testWidgets('shows unavailable products when no Apple products load', (
    tester,
  ) async {
    final subscription = provider();
    await subscription.initialize();

    await tester.pumpWidget(
      wrap(
        ChangeNotifierProvider.value(
          value: subscription,
          child: const SubscriptionPaywallScreen(platform: PlatformInfo.ios),
        ),
      ),
    );

    expect(
      find.text('Subscription prices are temporarily unavailable.'),
      findsOneWidget,
    );
  });

  group('product query on open', () {
    const unavailable = 'Subscription prices are temporarily unavailable.';
    const genericError = 'An unexpected error occurred.';
    final plans = [
      _product(SubscriptionTier.monthly.productId, '\$4.99'),
      _product(SubscriptionTier.yearly.productId, '\$39.99'),
    ];

    void failQueries() => when(mockStore.getAvailableProducts()).thenAnswer(
      (_) async => throw const SubscriptionStoreException(
        SubscriptionStoreErrorKind.unavailable,
        'offline',
      ),
    );

    Future<void> openPaywall(
      WidgetTester tester,
      SubscriptionProvider subscription,
    ) => tester.pumpWidget(
      wrap(
        ChangeNotifierProvider.value(
          value: subscription,
          child: const SubscriptionPaywallScreen(platform: PlatformInfo.ios),
        ),
      ),
    );

    testWidgets('recovers from an earlier failed query', (tester) async {
      failQueries();
      final subscription = provider();
      await subscription.initialize();
      expect(subscription.availableProducts, isEmpty);

      final query = Completer<List<ProductDetails>>();
      when(mockStore.getAvailableProducts()).thenAnswer((_) => query.future);
      await openPaywall(tester, subscription);
      await tester.pump();

      expect(find.text('Loading...'), findsOneWidget);
      expect(find.text(unavailable), findsNothing);

      query.complete(plans);
      await tester.pumpAndSettle();

      expect(find.textContaining('\$4.99'), findsOneWidget);
      expect(find.textContaining('\$39.99'), findsOneWidget);
      expect(find.text('Subscribe'), findsNWidgets(2));
      expect(find.text(genericError), findsNothing);
    });

    testWidgets('reports a query that fails again', (tester) async {
      failQueries();
      final subscription = provider();
      await subscription.initialize();
      clearInteractions(mockStore);

      await openPaywall(tester, subscription);
      await tester.pumpAndSettle();

      verify(mockStore.getAvailableProducts()).called(1);
      expect(find.text(unavailable), findsOneWidget);
      expect(find.text(genericError), findsOneWidget);
    });

    testWidgets('keeps loaded plans when the query fails', (tester) async {
      when(mockStore.getAvailableProducts()).thenAnswer((_) async => plans);
      when(mockStore.purchaseSubscription(any)).thenAnswer((_) async {});
      final subscription = provider();
      await subscription.initialize();
      clearInteractions(mockStore);

      failQueries();
      await openPaywall(tester, subscription);
      await tester.pumpAndSettle();

      verify(mockStore.getAvailableProducts()).called(1);
      expect(find.text(genericError), findsNothing);
      expect(find.text('Subscribe'), findsNWidgets(2));
      await tester.tap(find.text('Subscribe').first);
      await tester.pump();
      verify(
        mockStore.purchaseSubscription(SubscriptionTier.monthly),
      ).called(1);
    });
  });

  testWidgets('renders the mapped purchase error in the danger colour', (
    tester,
  ) async {
    when(mockStore.purchaseSubscription(any)).thenThrow(
      const SubscriptionStoreException(
        SubscriptionStoreErrorKind.purchaseFailed,
        'raw store error',
      ),
    );
    final subscription = provider();
    await subscription.purchaseSubscription(SubscriptionTier.monthly);

    await tester.pumpWidget(
      wrap(
        ChangeNotifierProvider.value(
          value: subscription,
          child: const SubscriptionPaywallScreen(platform: PlatformInfo.ios),
        ),
      ),
    );

    final error = find.text('The purchase could not be completed.');
    expect(error, findsOneWidget);
    expect(
      tester.widget<Text>(error).style?.color,
      NewWordsColors.light.danger,
    );
  });

  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets(
      'localizes generic subscription errors for ${locale.languageCode}',
      (tester) async {
        const reference = 'trace-123';
        when(mockEntitlement.getStatus()).thenThrow(
          const ApiBusinessException(
            'An unexpected error occurred. (ref: trace-123)',
          ),
        );
        final subscription = provider();
        await subscription.loadSubscriptionStatus();
        final localizations = await AppLocalizations.delegate.load(locale);

        await tester.pumpWidget(
          wrap(
            ChangeNotifierProvider.value(
              value: subscription,
              child: const SubscriptionPaywallScreen(
                platform: PlatformInfo.ios,
              ),
            ),
            locale: locale,
          ),
        );

        expect(
          find.text(
            '${localizations.subscriptionGenericError} (ref: $reference)',
          ),
          findsOneWidget,
        );
        expect(
          find.text('An unexpected error occurred. (ref: $reference)'),
          locale.languageCode == 'en' ? findsOneWidget : findsNothing,
        );
      },
    );
  }

  testWidgets('hides purchase controls on unsupported platforms', (
    tester,
  ) async {
    final subscription = provider(platform: PlatformInfo.linux);

    await tester.pumpWidget(
      wrap(
        ChangeNotifierProvider.value(
          value: subscription,
          child: const SubscriptionPaywallScreen(platform: PlatformInfo.linux),
        ),
      ),
    );

    expect(
      find.text('Subscriptions are not available on this platform yet.'),
      findsOneWidget,
    );
    expect(find.text('Already subscribed? Restore purchases'), findsNothing);
    expect(find.text('Subscribe'), findsNothing);
  });

  group('phone app card', () {
    late final sentence = find.text(
      'Premium is bought in the phone app. It then works on the web too, '
      'with the same account.',
    );
    late final playBadge = find.bySemanticsLabel('Google Play');
    late final code = find.bySemanticsLabel(
      'QR code for the New Words download page',
    );

    Future<void> openPaywall(WidgetTester tester, PlatformInfo platform) async {
      dotenv.testLoad(
        fileInput: 'GOOGLE_PLAY_URL=https://play.example/newwords\n',
      );
      addTearDown(dotenv.clean);
      // Tall enough that the list builds its last row.
      tester.view.physicalSize = const Size(900, 1400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        wrap(
          ChangeNotifierProvider.value(
            value: provider(platform: platform),
            child: SubscriptionPaywallScreen(platform: platform),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets(
      'on the web leads to the app and shows no store terms',
      (tester) async {
        await openPaywall(tester, PlatformInfo.web);

        expect(sentence, findsOneWidget);
        expect(playBadge, findsOneWidget);
        expect(find.bySemanticsLabel('App Store'), findsNothing);
        final onDesktop = defaultTargetPlatform == TargetPlatform.windows;
        expect(code, onDesktop ? findsOneWidget : findsNothing);

        expect(find.textContaining('not available'), findsNothing);
        expect(find.textContaining('Apple ID'), findsNothing);
        expect(find.text('Terms of Use'), findsNothing);
        expect(find.text('Privacy Policy'), findsOneWidget);
      },
      variant: const TargetPlatformVariant({
        TargetPlatform.windows,
        TargetPlatform.android,
        TargetPlatform.iOS,
      }),
    );

    for (final (name, platform, store) in [
      ('Android', PlatformInfo.android, 'Google Play account'),
      ('iOS', PlatformInfo.ios, 'Apple ID'),
    ]) {
      testWidgets('is absent in the $name app, which keeps its store terms', (
        tester,
      ) async {
        await openPaywall(tester, platform);

        expect(sentence, findsNothing);
        expect(playBadge, findsNothing);
        expect(code, findsNothing);
        expect(find.textContaining(store), findsWidgets);
        expect(find.text('Terms of Use'), findsOneWidget);
        expect(find.text('Privacy Policy'), findsOneWidget);
      });
    }
  });

  group('Google Play', () {
    final plans = [
      _product(SubscriptionTier.monthly.productId, r'$4.99'),
      _product(SubscriptionTier.yearly.productId, r'$39.99'),
    ];
    late RecordingLegalLinkLauncher launcher;

    Future<void> openPaywall(WidgetTester tester) async {
      launcher = RecordingLegalLinkLauncher();
      await tester.pumpWidget(
        wrap(
          ChangeNotifierProvider.value(
            value: provider(platform: PlatformInfo.android),
            child: SubscriptionPaywallScreen(
              platform: PlatformInfo.android,
              legalLinkLauncher: launcher,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('sells both plans with Play wording', (tester) async {
      when(mockStore.getAvailableProducts()).thenAnswer((_) async => plans);
      await openPaywall(tester);

      expect(find.textContaining(r'$4.99'), findsOneWidget);
      expect(find.textContaining(r'$39.99'), findsOneWidget);
      expect(find.text('Subscribe'), findsNWidgets(2));
      expect(
        find.text('Already subscribed? Restore purchases'),
        findsOneWidget,
      );
      expect(find.textContaining('Google Play account'), findsOneWidget);
      expect(find.textContaining('Apple'), findsNothing);
      expect(find.text('Retry'), findsNothing);

      await tester.tap(find.text('Terms of Use'));
      await tester.pump();
      expect(launcher.opened.single.host, 'play.google.com');
    });

    testWidgets('offers a retry when products cannot load', (tester) async {
      when(mockStore.getAvailableProducts()).thenAnswer(
        (_) async => throw const SubscriptionStoreException(
          SubscriptionStoreErrorKind.unavailable,
          'offline',
        ),
      );
      await openPaywall(tester);

      expect(
        find.text('Subscription prices are temporarily unavailable.'),
        findsOneWidget,
      );
      expect(find.text('An unexpected error occurred.'), findsOneWidget);

      when(mockStore.getAvailableProducts()).thenAnswer((_) async => plans);
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(find.text('Subscribe'), findsNWidgets(2));
      expect(find.text('Retry'), findsNothing);
      expect(find.text('An unexpected error occurred.'), findsNothing);
    });
  });

  testWidgets('opens the Apple EULA and the privacy policy page', (
    tester,
  ) async {
    final subscription = provider();
    final launcher = RecordingLegalLinkLauncher();

    await tester.pumpWidget(
      wrap(
        ChangeNotifierProvider.value(
          value: subscription,
          child: SubscriptionPaywallScreen(
            platform: PlatformInfo.ios,
            legalLinkLauncher: launcher,
          ),
        ),
      ),
    );

    await tester.tap(find.text('Terms of Use'));
    await tester.pump();
    expect(
      launcher.opened.single,
      Uri.parse(
        'https://www.apple.com/legal/internet-services/itunes/dev/stdeula/',
      ),
    );

    await tester.tap(find.text('Privacy Policy'));
    await tester.pumpAndSettle();
    expect(
      launcher.opened.last,
      Uri.parse('https://shukelabs.com/newwords/privacy/'),
    );
  });

  testWidgets('shows a snackbar when the Apple EULA cannot be opened', (
    tester,
  ) async {
    final subscription = provider();

    await tester.pumpWidget(
      wrap(
        ChangeNotifierProvider.value(
          value: subscription,
          child: SubscriptionPaywallScreen(
            platform: PlatformInfo.ios,
            legalLinkLauncher: RecordingLegalLinkLauncher(succeeds: false),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Terms of Use'));
    await tester.pump();
    expect(find.text('Could not open the link.'), findsOneWidget);
  });
}
