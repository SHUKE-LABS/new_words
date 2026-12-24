import 'dart:ui' as ui;

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mockito/mockito.dart';
import 'package:new_words/apis/account_api_v2.dart';
import 'package:new_words/apis/settings_api_v2.dart';
import 'package:new_words/apis/user_settings_api_v2.dart';
import 'package:new_words/common/constants/routes.dart';
import 'package:new_words/entities/language.dart';
import 'package:new_words/entities/subscription_status.dart';
import 'package:new_words/entities/subscription_tier.dart';
import 'package:new_words/features/settings/presentation/settings_screen.dart';
import 'package:new_words/generated/app_localizations.dart';
import 'package:new_words/providers/auth_provider.dart';
import 'package:new_words/providers/locale_provider.dart';
import 'package:new_words/providers/subscription_provider.dart';
import 'package:new_words/providers/theme_mode_provider.dart';
import 'package:new_words/services/account_service_v2.dart';
import 'package:new_words/services/settings_service_v2.dart';
import 'package:new_words/services/tts_service.dart';
import 'package:new_words/services/user_settings_service_v2.dart';
import 'package:new_words/utils/app_logger_interface.dart';
import 'package:new_words/utils/token_utils.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../mocks/mock_app_logger.dart';
import '../../providers/subscription_provider_test.mocks.dart';

class _ImmediateSettingsService extends SettingsServiceV2 {
  _ImmediateSettingsService()
    : super(settingsApi: SettingsApiV2(Dio()), logger: MockAppLogger());

  @override
  Future<List<Language>> getSupportedLanguages() async => [];
}

class _UnsupportedTtsService extends TtsService {
  @override
  bool get isSupported => false;
}

void main() {
  late MockSubscriptionService mockStore;
  late MockEntitlementService mockEntitlement;

  setUpAll(() {
    dotenv.testLoad(fileInput: 'API_BASE_URL=https://test.example.com\n');
  });

  setUp(() async {
    await GetIt.I.reset();
    SharedPreferences.setMockInitialValues({});
    GetIt.I.registerLazySingleton<AppLoggerInterface>(() => MockAppLogger());
    GetIt.I.registerSingleton<SettingsServiceV2>(_ImmediateSettingsService());
    GetIt.I.registerSingleton<TtsService>(_UnsupportedTtsService());
    GetIt.I.registerSingleton<AccountServiceV2>(
      AccountServiceV2(
        accountApi: AccountApiV2(Dio()),
        userSettingsService: UserSettingsServiceV2(
          userSettingsApi: UserSettingsApiV2(Dio()),
        ),
        tokenUtils: TokenUtils(),
        logger: MockAppLogger(),
      ),
    );

    mockStore = MockSubscriptionService();
    mockEntitlement = MockEntitlementService();
    when(mockStore.purchaseStream).thenAnswer((_) => const Stream.empty());
    when(mockStore.dispose()).thenReturn(null);
  });

  tearDown(() async {
    await GetIt.I.reset();
  });

  Future<LocaleProvider> pumpSettings(
    WidgetTester tester, {
    LocaleProvider? localeProvider,
  }) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final provider = localeProvider ?? LocaleProvider();
    final subscription = SubscriptionProvider(
      subscriptionService: mockStore,
      entitlementService: mockEntitlement,
    );

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AuthProvider()),
          ChangeNotifierProvider.value(value: provider),
          ChangeNotifierProvider(create: (_) => ThemeModeProvider()),
          ChangeNotifierProvider.value(value: subscription),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routes: {
            Routes.subscriptionPaywall:
                (_) => const Scaffold(body: Text('subscription destination')),
          },
          home: const SettingsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return provider;
  }

  testWidgets('Settings exposes a route to the subscription paywall', (
    tester,
  ) async {
    await pumpSettings(tester);

    expect(find.text('Premium subscription'), findsOneWidget);
    await tester.tap(find.text('Premium subscription'));
    await tester.pumpAndSettle();
    expect(find.text('subscription destination'), findsOneWidget);
  });

  testWidgets('Settings shows the returned monthly and yearly premium period', (
    tester,
  ) async {
    await pumpSettings(tester);
    final subscription = Provider.of<SubscriptionProvider>(
      tester.element(find.byType(SettingsScreen)),
      listen: false,
    );

    when(mockEntitlement.getStatus()).thenAnswer(
      (_) async => const EntitlementStatus.premium(
        savedWordCount: 0,
        wordCap: 0,
        premiumPeriod: SubscriptionTier.monthly,
      ),
    );
    await subscription.loadSubscriptionStatus();
    await tester.pump();
    expect(find.text('Premium · Monthly'), findsOneWidget);

    when(mockEntitlement.getStatus()).thenAnswer(
      (_) async => const EntitlementStatus.premium(
        savedWordCount: 0,
        wordCap: 0,
        premiumPeriod: SubscriptionTier.yearly,
      ),
    );
    await subscription.loadSubscriptionStatus();
    await tester.pump();
    expect(find.text('Premium · Monthly'), findsNothing);
    expect(find.text('Premium · Yearly'), findsOneWidget);
  });

  testWidgets('UI language radio tracks the current locale and closes on tap', (
    tester,
  ) async {
    final semanticsHandle = tester.ensureSemantics();
    try {
      final localeProvider = await pumpSettings(tester);

      await tester.tap(find.text('App Language'));
      await tester.pumpAndSettle();

      final englishRadio = find.byWidgetPredicate(
        (widget) => widget is Radio<String> && widget.value == 'en',
      );
      final chineseRadio = find.byWidgetPredicate(
        (widget) => widget is Radio<String> && widget.value == 'zh',
      );

      expect(englishRadio, findsOneWidget);
      expect(chineseRadio, findsOneWidget);
      expect(
        tester.getSemantics(englishRadio).flagsCollection.isChecked ==
            ui.CheckedState.isTrue,
        isTrue,
      );
      expect(
        tester.getSemantics(chineseRadio).flagsCollection.isChecked ==
            ui.CheckedState.isTrue,
        isFalse,
      );

      await tester.tap(chineseRadio);
      await tester.pumpAndSettle();

      expect(localeProvider.currentLanguageCode, 'zh');
      expect(localeProvider.isAutoDetectMode, isFalse);
      expect(find.byType(AlertDialog), findsNothing);

      await tester.tap(find.text('App Language'));
      await tester.pumpAndSettle();
      final autoRadio = find.byWidgetPredicate(
        (widget) => widget is Radio<String> && widget.value == 'auto',
      );
      await tester.tap(autoRadio);
      await tester.pumpAndSettle();

      expect(localeProvider.isAutoDetectMode, isTrue);
      expect(find.byType(AlertDialog), findsNothing);
    } finally {
      semanticsHandle.dispose();
    }
  });

  testWidgets('UI language radio supports auto-detect mode', (tester) async {
    final semanticsHandle = tester.ensureSemantics();
    try {
      final localeProvider = LocaleProvider();
      await tester.runAsync(localeProvider.enableAutoDetect);
      await pumpSettings(tester, localeProvider: localeProvider);

      await tester.tap(find.text('App Language'));
      await tester.pumpAndSettle();

      final autoRadio = find.byWidgetPredicate(
        (widget) => widget is Radio<String> && widget.value == 'auto',
      );
      expect(
        tester.getSemantics(autoRadio).flagsCollection.isChecked ==
            ui.CheckedState.isTrue,
        isTrue,
      );
    } finally {
      semanticsHandle.dispose();
    }
  });
}
