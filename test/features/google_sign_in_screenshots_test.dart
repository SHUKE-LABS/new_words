@Tags(['screenshots'])
library;

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mockito/mockito.dart';
import 'package:new_words/apis/settings_api_v2.dart';
import 'package:new_words/common/constants/constants.dart';
import 'package:new_words/entities/language.dart';
import 'package:new_words/entities/user.dart';
import 'package:new_words/features/auth/presentation/login_screen.dart';
import 'package:new_words/features/settings/presentation/settings_screen.dart';
import 'package:new_words/generated/app_localizations.dart';
import 'package:new_words/providers/auth_provider.dart';
import 'package:new_words/providers/locale_provider.dart';
import 'package:new_words/providers/theme_mode_provider.dart';
import 'package:new_words/services/account_service_v2.dart';
import 'package:new_words/services/apple_auth_service.dart';
import 'package:new_words/services/google_auth_service.dart';
import 'package:new_words/services/settings_service_v2.dart';
import 'package:new_words/services/tts_service.dart';
import 'package:new_words/theme/new_words_theme.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../mocks/mock_app_logger.dart';
import 'auth/session_expiry_navigation_test.mocks.dart';

class _ScreenshotSettingsService extends SettingsServiceV2 {
  _ScreenshotSettingsService()
    : super(settingsApi: SettingsApiV2(Dio()), logger: MockAppLogger());

  @override
  Future<List<Language>> getSupportedLanguages() async => const [];
}

class _ScreenshotTtsService extends TtsService {
  @override
  bool get isSupported => false;
}

class _ScreenshotGoogleAuthService extends GoogleAuthService {
  @override
  bool get isAvailable => true;
}

class _ScreenshotAppleAuthService extends AppleAuthService {
  @override
  bool get isAvailable => true;
}

void main() {
  late MockAccountServiceV2 accountService;

  setUpAll(() async {
    dotenv.testLoad(
      fileInput: 'API_BASE_URL=https://test.example.com\nVERSION=test\n',
    );
    for (final loader in [
      FontLoader('Nunito')
        ..addFont(rootBundle.load('assets/fonts/Nunito-Regular.ttf'))
        ..addFont(rootBundle.load('assets/fonts/Nunito-Bold.ttf'))
        ..addFont(rootBundle.load('assets/fonts/Nunito-ExtraBold.ttf')),
      FontLoader('.SF Pro Text')
        ..addFont(rootBundle.load('assets/fonts/Nunito-Regular.ttf'))
        ..addFont(rootBundle.load('assets/fonts/Nunito-Bold.ttf')),
      FontLoader('Baloo 2')
        ..addFont(rootBundle.load('assets/fonts/Baloo2-ExtraBold.ttf')),
      FontLoader('Space Mono')
        ..addFont(rootBundle.load('assets/fonts/SpaceMono-Regular.ttf'))
        ..addFont(rootBundle.load('assets/fonts/SpaceMono-Bold.ttf')),
      FontLoader('MaterialIcons')
        ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf')),
    ]) {
      await loader.load();
    }
  });

  setUp(() async {
    await GetIt.I.reset();
    accountService = MockAccountServiceV2();
    when(accountService.isValidToken()).thenAnswer((_) async => false);
    when(
      accountService.setUserSession(tokenFromInit: anyNamed('tokenFromInit')),
    ).thenAnswer((_) async {});
    GetIt.I.registerSingleton<AccountServiceV2>(accountService);
    GetIt.I.registerSingleton<SettingsServiceV2>(_ScreenshotSettingsService());
    GetIt.I.registerSingleton<TtsService>(_ScreenshotTtsService());
    GetIt.I.registerSingleton<GoogleAuthService>(
      _ScreenshotGoogleAuthService(),
    );
    SharedPreferences.setMockInitialValues({});
  });

  tearDown(() async {
    await GetIt.I.reset();
  });

  Widget app(Widget home) {
    return MaterialApp(
      theme: newWordsLightTheme(),
      darkTheme: newWordsDarkTheme(),
      themeMode: ThemeMode.light,
      debugShowCheckedModeBanner: false,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: home,
    );
  }

  Future<void> capture(
    WidgetTester tester,
    String name,
    Widget home, {
    String directory = 'google-sign-in',
  }) async {
    await tester.binding.setSurfaceSize(const Size(800, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AuthProvider()),
          ChangeNotifierProvider(create: (_) => LocaleProvider()),
          ChangeNotifierProvider(create: (_) => ThemeModeProvider()),
        ],
        child: app(home),
      ),
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('../../docs/assets/$directory/$name.png'),
    );
  }

  testWidgets('captures the Linux login screen with Google entry', (
    tester,
  ) async {
    await capture(tester, 'login', const LoginScreen());
  });

  testWidgets('captures the Linux unverified Settings row', (tester) async {
    SharedPreferences.setMockInitialValues({StorageKeys.accessToken: 'token'});
    when(accountService.isValidToken()).thenAnswer((_) async => true);
    when(accountService.getMyProfile()).thenAnswer(
      (_) async => User(
        email: 'learner@example.com',
        createdAt: 0,
        emailVerified: false,
      ),
    );

    await capture(tester, 'settings-unverified', const SettingsScreen());
  });

  testWidgets('captures the login screen with Google and Apple entries', (
    tester,
  ) async {
    GetIt.I.registerSingleton<AppleAuthService>(_ScreenshotAppleAuthService());
    await capture(
      tester,
      'login',
      const LoginScreen(),
      directory: 'apple-sign-in',
    );
  });
}
