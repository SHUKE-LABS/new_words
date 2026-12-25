import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mockito/mockito.dart';
import 'package:new_words/apis/account_api_v2.dart';
import 'package:new_words/apis/settings_api_v2.dart';
import 'package:new_words/apis/user_settings_api_v2.dart';
import 'package:new_words/common/constants/constants.dart';
import 'package:new_words/common/foundation/service_exceptions.dart';
import 'package:new_words/common/navigation/app_navigator.dart';
import 'package:new_words/dio_client.dart';
import 'package:new_words/entities/language.dart';
import 'package:new_words/entities/user.dart';
import 'package:new_words/features/auth/presentation/language_setup_screen.dart';
import 'package:new_words/features/auth/presentation/login_screen.dart';
import 'package:new_words/features/auth/presentation/register_page.dart';
import 'package:new_words/features/settings/presentation/delete_account_screen.dart';
import 'package:new_words/generated/app_localizations.dart';
import 'package:new_words/main.dart';
import 'package:new_words/providers/auth_provider.dart';
import 'package:new_words/services/account_service_v2.dart';
import 'package:new_words/services/apple_auth_service.dart';
import 'package:new_words/services/google_auth_service.dart';
import 'package:new_words/services/settings_service_v2.dart';
import 'package:new_words/services/user_settings_service_v2.dart';
import 'package:new_words/theme/new_words_theme.dart';
import 'package:new_words/user_session.dart';
import 'package:new_words/utils/app_logger_interface.dart';
import 'package:new_words/utils/token_utils.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/stub_network.dart';
import '../../mocks/mock_app_logger.dart';
import 'session_expiry_navigation_test.mocks.dart';

class _FakeSettingsService extends SettingsServiceV2 {
  _FakeSettingsService()
    : super(settingsApi: SettingsApiV2(Dio()), logger: MockAppLogger());

  @override
  Future<List<Language>> getSupportedLanguages() async => const [
    Language(code: 'en', name: 'English'),
    Language(code: 'es', name: 'Spanish'),
  ];
}

class _FakeGoogleAuthService extends GoogleAuthService {
  @override
  bool get isAvailable => true;

  @override
  Future<String?> signInWithButton() async => 'google-id-token';

  @override
  Future<void> signOut() async {}
}

class _FakeAppleAuthService extends AppleAuthService {
  @override
  bool get isAvailable => defaultTargetPlatform == TargetPlatform.iOS;

  @override
  Future<AppleAuthCredential?> signInWithButton() async =>
      const AppleAuthCredential(
        identityToken: 'apple-id-token',
        authorizationCode: 'apple-authorization-code',
      );
}

/// Signing in must leave `AuthWrapper`'s screen visible, whatever was pushed
/// above it. These tests use the real wrapper, pages and navigator key.
void main() {
  late MockAccountServiceV2 accountService;

  void clearSession() {
    UserSession().token = null;
    UserSession().languageSetupCompleted = null;
  }

  /// What the real service does on success: fill the session.
  Future<void> startSession({bool? languageSetupCompleted}) async {
    UserSession().token = 'session-token';
    UserSession().languageSetupCompleted = languageSetupCompleted;
  }

  setUp(() async {
    await GetIt.I.reset();
    clearSession();
    SharedPreferences.setMockInitialValues({});
    accountService = MockAccountServiceV2();
    when(accountService.isValidToken()).thenAnswer((_) async => true);
    when(
      accountService.setUserSession(tokenFromInit: anyNamed('tokenFromInit')),
    ).thenAnswer((_) async {});
    when(accountService.getToken()).thenAnswer((_) async => null);
    when(accountService.logout()).thenAnswer((_) async => clearSession());
    when(
      accountService.login(any, any),
    ).thenAnswer((_) async => startSession());
    GetIt.I.registerSingleton<AccountServiceV2>(accountService);
    GetIt.I.registerSingleton<SettingsServiceV2>(_FakeSettingsService());
    GetIt.I.registerSingleton<GoogleAuthService>(_FakeGoogleAuthService());
    GetIt.I.registerSingleton<AppleAuthService>(_FakeAppleAuthService());
  });

  tearDown(() async {
    debugDefaultTargetPlatformOverride = null;
    clearSession();
    await GetIt.I.reset();
  });

  Future<void> pumpApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(900, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AuthProvider(),
        child: MaterialApp(
          navigatorKey: AppNavigator.key,
          theme: newWordsTheme(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: AuthWrapper(
            authenticatedBuilder: (_) =>
                const Scaffold(body: Text('authenticated-shell')),
          ),
          routes: {
            Routes.login: (_) => const LoginScreen(),
            Routes.register: (_) => const RegisterPage(),
            Routes.deleteAccount: (_) => const DeleteAccountScreen(),
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> openRegister(WidgetTester tester) async {
    await tester.tap(find.text("Don't have an account? Register"));
    await tester.pumpAndSettle();
    expect(find.byType(RegisterPage), findsOneWidget);
  }

  Future<void> fillRegistration(WidgetTester tester) async {
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'person@example.com');
    await tester.enterText(fields.at(1), 'secret');
    await tester.enterText(fields.at(2), 'secret');

    final dropdowns = find.byType(DropdownButtonFormField<String>);
    for (final (index, language) in ['English', 'Spanish'].indexed) {
      await tester.tap(dropdowns.at(index));
      await tester.pumpAndSettle();
      await tester.tap(find.text(language).last);
      await tester.pumpAndSettle();
    }
  }

  Future<void> submitLogin(WidgetTester tester) async {
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'person@example.com');
    await tester.enterText(fields.at(1), 'secret');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
    await tester.pumpAndSettle();
  }

  /// Offstage widgets count too: a covered page is still a page left behind.
  void expectNoAuthPagesLeft() {
    expect(find.byType(RegisterPage, skipOffstage: false), findsNothing);
    expect(find.byType(LoginScreen, skipOffstage: false), findsNothing);
    expect(AppNavigator.key.currentState!.canPop(), isFalse);
  }

  void expectSignedIn() {
    expect(find.text('authenticated-shell'), findsOneWidget);
    expectNoAuthPagesLeft();
  }

  testWidgets('email sign-up shows the authenticated screen and message', (
    tester,
  ) async {
    when(
      accountService.register(any, any, any, any),
    ).thenAnswer((_) async => startSession(languageSetupCompleted: true));
    await pumpApp(tester);
    await openRegister(tester);
    await fillRegistration(tester);

    await tester.tap(find.widgetWithText(ElevatedButton, 'Register'));
    await tester.pumpAndSettle();

    expectSignedIn();
    expect(find.textContaining('Registration successful'), findsOneWidget);
  });

  for (final languageSetupCompleted in [true, false]) {
    void expectDestination() {
      if (languageSetupCompleted) {
        expectSignedIn();
      } else {
        expect(find.byType(LanguageSetupScreen), findsOneWidget);
        expect(find.text('authenticated-shell'), findsNothing);
        expectNoAuthPagesLeft();
      }
    }

    testWidgets('Google on Register leaves Register '
        '(languageSetupCompleted: $languageSetupCompleted)', (tester) async {
      when(
        accountService.googleLogin(
          any,
          nativeLanguage: anyNamed('nativeLanguage'),
          learningLanguage: anyNamed('learningLanguage'),
        ),
      ).thenAnswer(
        (_) => startSession(languageSetupCompleted: languageSetupCompleted),
      );
      await pumpApp(tester);
      await openRegister(tester);
      await fillRegistration(tester);

      await tester.tap(find.text('Continue with Google'));
      await tester.pumpAndSettle();

      expectDestination();
    });

    testWidgets('Apple on Register leaves Register '
        '(languageSetupCompleted: $languageSetupCompleted)', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      try {
        when(accountService.appleLogin(any, any)).thenAnswer(
          (_) => startSession(languageSetupCompleted: languageSetupCompleted),
        );
        await pumpApp(tester);
        await openRegister(tester);

        await tester.tap(find.text('Sign in with Apple'));
        await tester.pumpAndSettle();

        expectDestination();
      } finally {
        // The binding checks this before tearDown runs.
        debugDefaultTargetPlatformOverride = null;
      }
    });
  }

  testWidgets('Register returns to the Login below it, and sign-in works', (
    tester,
  ) async {
    await pumpApp(tester);
    await openRegister(tester);

    await tester.tap(find.text('Already have an account? Login'));
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen, skipOffstage: false), findsOneWidget);
    expect(AppNavigator.key.currentState!.canPop(), isFalse);

    await submitLogin(tester);
    expectSignedIn();
  });

  testWidgets('sign-in works from a Login page pushed above the root', (
    tester,
  ) async {
    await pumpApp(tester);
    AppNavigator.key.currentState!.pushNamed(Routes.login);
    await tester.pumpAndSettle();

    await submitLogin(tester);
    expectSignedIn();
  });

  testWidgets('a failed sign-up keeps Register, the email and the error', (
    tester,
  ) async {
    when(
      accountService.register(any, any, any, any),
    ).thenThrow(const ApiBusinessException('Email already in use'));
    await pumpApp(tester);
    await openRegister(tester);
    await fillRegistration(tester);

    await tester.tap(find.widgetWithText(ElevatedButton, 'Register'));
    await tester.pumpAndSettle();

    expect(find.byType(RegisterPage), findsOneWidget);
    expect(find.text('person@example.com'), findsOneWidget);
    expect(find.text('Email already in use'), findsOneWidget);
  });

  testWidgets('a failed Google sign-in keeps Register, the email and error', (
    tester,
  ) async {
    when(
      accountService.googleLogin(
        any,
        nativeLanguage: anyNamed('nativeLanguage'),
        learningLanguage: anyNamed('learningLanguage'),
      ),
    ).thenThrow(const ApiBusinessException('Invalid ID token'));
    await pumpApp(tester);
    await openRegister(tester);
    await fillRegistration(tester);

    await tester.tap(find.text('Continue with Google'));
    await tester.pumpAndSettle();

    expect(find.byType(RegisterPage), findsOneWidget);
    expect(find.text('person@example.com'), findsOneWidget);
    expect(find.text('Invalid ID token'), findsOneWidget);
  });

  testWidgets('a failed sign-in keeps a pushed Login, the email and error', (
    tester,
  ) async {
    when(
      accountService.login(any, any),
    ).thenThrow(const ApiBusinessException('Wrong password'));
    await pumpApp(tester);
    AppNavigator.key.currentState!.pushNamed(Routes.login);
    await tester.pumpAndSettle();

    await submitLogin(tester);

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(AppNavigator.key.currentState!.canPop(), isTrue);
    expect(find.text('person@example.com'), findsOneWidget);
    expect(find.text('Wrong password'), findsOneWidget);
  });

  testWidgets('Login shows after account deletion, and sign-in works', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      StorageKeys.accessToken: 'stored-token',
    });
    when(accountService.getMyProfile()).thenAnswer(
      (_) async =>
          User(email: 'person@example.com', createdAt: 0, hasPassword: false),
    );
    when(
      accountService.deleteAccount(password: anyNamed('password')),
    ).thenAnswer((_) async {});
    await pumpApp(tester);
    AppNavigator.key.currentState!.pushNamed(Routes.deleteAccount);
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ElevatedButton, 'Delete Account'));
    await tester.pumpAndSettle();
    expect(find.byType(DeleteAccountScreen), findsNothing);
    expect(find.byType(LoginScreen, skipOffstage: false), findsOneWidget);

    await submitLogin(tester);
    expectSignedIn();
  });

  testWidgets('"login required" leads to a Login where sign-in works', (
    tester,
  ) async {
    await pumpApp(tester);
    AppNavigator.key.currentState!.pushNamed(Routes.deleteAccount);
    await tester.pumpAndSettle();
    expect(find.text('Login Required'), findsOneWidget);

    await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
    await tester.pumpAndSettle();
    expect(find.byType(DeleteAccountScreen), findsNothing);
    expect(find.byType(LoginScreen, skipOffstage: false), findsOneWidget);

    await submitLogin(tester);
    expectSignedIn();
  });

  group('with a settings request that never completes', () {
    late StubAdapter network;

    // The real service, so that the settings request is really sent.
    setUp(() {
      dotenv.testLoad(fileInput: 'API_BASE_URL=https://test.example.com');
      httpLogGateOverride = false;
      DioClient.resetForTest();
      network = stubNetwork((options) {
        if (options.path.endsWith('/settings/getAll')) {
          return Completer<ResponseBody>().future;
        }
        return apiSuccess({
          'token': tokenExpiringIn(const Duration(days: 180)),
          'userId': 123,
          'email': 'person@example.com',
          'languageSetupCompleted': true,
        });
      });

      final logger = MockAppLogger();
      GetIt.I.unregister<AccountServiceV2>();
      GetIt.I.registerSingleton<AppLoggerInterface>(logger);
      GetIt.I.registerSingleton<AccountServiceV2>(
        AccountServiceV2(
          accountApi: AccountApiV2(),
          userSettingsService: UserSettingsServiceV2(
            userSettingsApi: UserSettingsApiV2(),
            logger: logger,
          ),
          tokenUtils: TokenUtils(),
          logger: logger,
        ),
      );
    });

    tearDown(() {
      httpLogGateOverride = null;
      DioClient.resetForTest();
      UserSession()
        ..id = null
        ..email = null;
    });

    /// [authPath] is the sign-in request, if the test makes one.
    void expectSignedInWhileSettingsHang({String? authPath}) {
      expect(network.requestedPaths, [
        if (authPath != null) endsWith(authPath),
        endsWith('/settings/getAll'),
      ]);
      expectSignedIn();
    }

    testWidgets('a stored token opens the signed-in screen', (tester) async {
      SharedPreferences.setMockInitialValues({
        StorageKeys.accessToken: tokenExpiringIn(const Duration(days: 180)),
      });

      await pumpApp(tester);

      expectSignedInWhileSettingsHang();
    });

    testWidgets('password sign-in completes', (tester) async {
      await pumpApp(tester);

      await submitLogin(tester);

      expectSignedInWhileSettingsHang(authPath: ApiConstants.authLogin);
    });

    testWidgets('sign-up completes', (tester) async {
      await pumpApp(tester);
      await openRegister(tester);
      await fillRegistration(tester);

      await tester.tap(find.widgetWithText(ElevatedButton, 'Register'));
      await tester.pumpAndSettle();

      expectSignedInWhileSettingsHang(authPath: ApiConstants.authRegister);
    });

    testWidgets('Google sign-in completes', (tester) async {
      await pumpApp(tester);

      await tester.tap(find.text('Continue with Google'));
      await tester.pumpAndSettle();

      expectSignedInWhileSettingsHang(authPath: ApiConstants.authGoogleLogin);
    });

    testWidgets('Apple sign-in completes', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      try {
        await pumpApp(tester);

        await tester.tap(find.text('Sign in with Apple'));
        await tester.pumpAndSettle();

        expectSignedInWhileSettingsHang(authPath: ApiConstants.authAppleLogin);
      } finally {
        // The binding checks this before tearDown runs.
        debugDefaultTargetPlatformOverride = null;
      }
    });
  });
}
