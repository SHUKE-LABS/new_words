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
import 'package:new_words/features/settings/presentation/settings_screen.dart';
import 'package:new_words/generated/app_localizations.dart';
import 'package:new_words/providers/auth_provider.dart';
import 'package:new_words/providers/locale_provider.dart';
import 'package:new_words/providers/subscription_provider.dart';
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

  testWidgets('Settings exposes a route to the subscription paywall', (
    tester,
  ) async {
    final subscription = SubscriptionProvider(
      subscriptionService: mockStore,
      entitlementService: mockEntitlement,
    );

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AuthProvider()),
          ChangeNotifierProvider(create: (_) => LocaleProvider()),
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

    expect(find.text('Premium subscription'), findsOneWidget);
    await tester.tap(find.text('Premium subscription'));
    await tester.pumpAndSettle();
    expect(find.text('subscription destination'), findsOneWidget);
  });
}
