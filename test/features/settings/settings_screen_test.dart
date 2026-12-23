import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:new_words/apis/account_api_v2.dart';
import 'package:new_words/apis/settings_api_v2.dart';
import 'package:new_words/apis/user_settings_api_v2.dart';
import 'package:new_words/common/constants/constants.dart';
import 'package:new_words/common/foundation/service_exceptions.dart';
import 'package:new_words/entities/language.dart';
import 'package:new_words/entities/user.dart';
import 'package:new_words/features/settings/presentation/delete_account_screen.dart';
import 'package:new_words/features/settings/presentation/settings_screen.dart';
import 'package:new_words/features/settings/presentation/language_selection_dialog.dart';
import 'package:new_words/generated/app_localizations.dart';
import 'package:new_words/providers/auth_provider.dart';
import 'package:new_words/providers/locale_provider.dart';
import 'package:new_words/providers/theme_mode_provider.dart';
import 'package:new_words/services/account_service_v2.dart';
import 'package:new_words/services/apple_auth_service.dart';
import 'package:new_words/services/google_auth_service.dart';
import 'package:new_words/services/settings_service_v2.dart';
import 'package:new_words/services/tts_service.dart';
import 'package:new_words/services/user_settings_service_v2.dart';
import 'package:new_words/theme/new_words_theme.dart';
import 'package:new_words/user_session.dart';
import 'package:new_words/utils/app_logger_interface.dart';
import 'package:new_words/utils/token_utils.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../mocks/mock_app_logger.dart';

class _ImmediateSettingsService extends SettingsServiceV2 {
  _ImmediateSettingsService()
    : super(settingsApi: SettingsApiV2(Dio()), logger: MockAppLogger());

  @override
  Future<List<Language>> getSupportedLanguages() async => const [];
}

class _UnsupportedTtsService extends TtsService {
  @override
  bool get isSupported => false;
}

class _FakeAccountService extends AccountServiceV2 {
  _FakeAccountService({this.deleteError, this.deleteCompleter})
    : super(
        accountApi: AccountApiV2(Dio()),
        userSettingsService: UserSettingsServiceV2(
          userSettingsApi: UserSettingsApiV2(Dio()),
        ),
        tokenUtils: TokenUtils(),
        logger: MockAppLogger(),
      );

  Object? deleteError;
  Completer<void>? deleteCompleter;
  int deleteCalls = 0;
  String? lastDeleteIdToken;
  int logoutCalls = 0;
  User? profile;
  Object? profileError;
  int profileCalls = 0;
  int sendVerificationEmailCalls = 0;
  Object? sendVerificationEmailError;

  @override
  Future<void> deleteAccount({String? idToken}) async {
    deleteCalls++;
    lastDeleteIdToken = idToken;
    final error = deleteError;
    if (error != null) throw error;
    await deleteCompleter?.future;
  }

  @override
  Future<User> getMyProfile() async {
    profileCalls++;
    final error = profileError;
    if (error != null) throw error;
    return profile ??
        User(email: 'user@example.com', createdAt: 0, emailVerified: true);
  }

  @override
  Future<void> sendVerificationEmail() async {
    sendVerificationEmailCalls++;
    final error = sendVerificationEmailError;
    if (error != null) throw error;
  }

  @override
  Future<void> logout() async {
    logoutCalls++;
  }

  @override
  Future<void> updateUserLanguages(
    String nativeLanguage,
    String learningLanguage,
  ) async {
    UserSession().nativeLanguage = nativeLanguage;
    UserSession().currentLearningLanguage = learningLanguage;
  }

  @override
  Future<bool> isValidToken() async => true;

  @override
  Future<void> setUserSession({String? tokenFromInit}) async {}
}

class _FakeGoogleAuthService extends GoogleAuthService {
  _FakeGoogleAuthService(this.idToken);

  final String? idToken;
  int signInCalls = 0;

  @override
  bool get isAvailable => true;

  @override
  Future<String?> signInWithButton() async {
    signInCalls++;
    return idToken;
  }

  @override
  Future<void> signOut() async {}
}

class _FakeAppleAuthService extends AppleAuthService {
  _FakeAppleAuthService(this.credential, {this.error});

  final AppleAuthCredential? credential;
  final Object? error;
  int signInCalls = 0;

  @override
  bool get isAvailable => true;

  @override
  Future<AppleAuthCredential?> signInWithButton() async {
    signInCalls++;
    if (error != null) throw error!;
    return credential;
  }
}

void main() {
  setUpAll(() {
    dotenv.testLoad(fileInput: 'API_BASE_URL=https://test.example.com\n');
  });

  setUp(() async {
    await GetIt.I.reset();
    SharedPreferences.setMockInitialValues({});
    GetIt.I.registerLazySingleton<AppLoggerInterface>(() => MockAppLogger());
    GetIt.I.registerSingleton<SettingsServiceV2>(_ImmediateSettingsService());
    GetIt.I.registerSingleton<TtsService>(_UnsupportedTtsService());
  });

  tearDown(() async {
    await GetIt.I.reset();
    UserSession().nativeLanguage = null;
    UserSession().currentLearningLanguage = null;
    UserSession().languageSetupCompleted = null;
  });

  Future<void> pumpSettings(
    WidgetTester tester,
    _FakeAccountService accountService, {
    bool authenticated = false,
  }) async {
    GetIt.I.registerSingleton<AccountServiceV2>(accountService);
    SharedPreferences.setMockInitialValues(
      authenticated ? {StorageKeys.accessToken: 'test-token'} : {},
    );
    tester.view.physicalSize = const Size(900, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AuthProvider()),
          ChangeNotifierProvider(create: (_) => LocaleProvider()),
          ChangeNotifierProvider(create: (_) => ThemeModeProvider()),
        ],
        child: Consumer<ThemeModeProvider>(
          builder: (context, themeModeProvider, child) => MaterialApp(
            theme: newWordsLightTheme(),
            darkTheme: newWordsDarkTheme(),
            themeMode: themeModeProvider.themeMode,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            routes: {
              Routes.subscriptionPaywall: (_) =>
                  const Scaffold(body: Text('subscription destination')),
              '/privacy-policy': (_) =>
                  const Scaffold(body: Text('privacy destination')),
            },
            home: const SettingsScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> pumpDeleteAccount(
    WidgetTester tester,
    _FakeAccountService accountService, {
    required bool authenticated,
  }) async {
    GetIt.I.registerSingleton<AccountServiceV2>(accountService);
    SharedPreferences.setMockInitialValues(
      authenticated ? {StorageKeys.accessToken: 'test-token'} : {},
    );
    tester.view.physicalSize = const Size(900, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AuthProvider(),
        child: MaterialApp(
          theme: newWordsTheme(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routes: {
            '/login': (_) => const Scaffold(body: Text('login destination')),
          },
          home: const DeleteAccountScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> confirmSettingsDeletion(WidgetTester tester) async {
    await tester.tap(find.text('Delete Account').first);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Delete Account'));
  }

  testWidgets('Settings keeps the required row order and destinations', (
    tester,
  ) async {
    await pumpSettings(tester, _FakeAccountService());

    final titles = tester
        .widgetList<ListTile>(find.byType(ListTile))
        .map((tile) => (tile.title as Text).data)
        .whereType<String>()
        .toList();
    expect(titles, [
      'App Language',
      'Theme',
      'Native Language',
      'Learning Language',
      'Read-aloud Voice',
      'Premium subscription',
      'Logout',
      'Delete Account',
      'Privacy Policy',
    ]);
    expect(find.textContaining('Version:'), findsOneWidget);
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.system,
    );

    await tester.tap(find.text('Premium subscription'));
    await tester.pumpAndSettle();
    expect(find.text('subscription destination'), findsOneWidget);
    Navigator.of(tester.element(find.text('subscription destination'))).pop();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Privacy Policy'));
    await tester.pumpAndSettle();
    expect(find.text('privacy destination'), findsOneWidget);
  });

  testWidgets('Dark theme selection updates MaterialApp and palette', (
    tester,
  ) async {
    await pumpSettings(tester, _FakeAccountService());

    await tester.tap(find.widgetWithText(ListTile, 'Theme'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, 'Dark'));
    await tester.pumpAndSettle();

    final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(materialApp.themeMode, ThemeMode.dark);
    final settingsContext = tester.element(find.byType(SettingsScreen));
    expect(Theme.of(settingsContext).brightness, Brightness.dark);
    expect(settingsContext.newWordsPalette, same(NewWordsColors.dark));
  });

  testWidgets('Settings accepts and reopens identical languages', (
    tester,
  ) async {
    UserSession()
      ..nativeLanguage = 'en'
      ..currentLearningLanguage = 'en';
    await pumpSettings(tester, _FakeAccountService());

    await tester.tap(find.widgetWithText(ListTile, 'Native Language'));
    await tester.pumpAndSettle();

    expect(find.byType(LanguageSelectionDialog), findsOneWidget);
    final dropdowns = find.byType(DropdownButtonFormField<String>);
    for (final dropdown in [dropdowns.at(0), dropdowns.at(1)]) {
      await tester.tap(dropdown);
      await tester.pumpAndSettle();
      await tester.tap(find.text('English').last);
      await tester.pump();
    }
    await tester.tap(find.widgetWithText(ElevatedButton, 'Save'));
    await tester.pumpAndSettle();

    expect(UserSession().nativeLanguage, 'en');
    expect(UserSession().currentLearningLanguage, 'en');

    await tester.tap(find.widgetWithText(ListTile, 'Native Language'));
    await tester.pumpAndSettle();
    final reopened = find.byType(DropdownButtonFormField<String>);
    expect(
      tester
          .widget<DropdownButtonFormField<String>>(reopened.at(0))
          .initialValue,
      'en',
    );
    expect(
      tester
          .widget<DropdownButtonFormField<String>>(reopened.at(1))
          .initialValue,
      'en',
    );
    expect(find.textContaining('must be different'), findsNothing);
  });

  test('theme mode defaults to system with no saved preference', () async {
    final provider = ThemeModeProvider();

    await provider.initializeThemeMode();

    expect(provider.themeMode, ThemeMode.system);
  });

  test('theme mode is restored after provider reinitialization', () async {
    final firstProvider = ThemeModeProvider();
    await firstProvider.setThemeMode(ThemeMode.dark);

    final secondProvider = ThemeModeProvider();
    await secondProvider.initializeThemeMode();

    expect(secondProvider.themeMode, ThemeMode.dark);
  });

  test('unknown saved theme mode falls back to system', () async {
    SharedPreferences.setMockInitialValues({StorageKeys.themeMode: 'sepia'});
    final provider = ThemeModeProvider();

    await provider.initializeThemeMode();

    expect(provider.themeMode, ThemeMode.system);
  });

  testWidgets('Logout remains a direct action without a confirmation dialog', (
    tester,
  ) async {
    final accountService = _FakeAccountService();
    await pumpSettings(tester, accountService);

    await tester.tap(find.text('Logout'));
    await tester.pumpAndSettle();

    expect(accountService.logoutCalls, 1);
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('shows the verification row only for an unverified profile', (
    tester,
  ) async {
    final accountService = _FakeAccountService()
      ..profile = User(
        email: 'user@example.com',
        createdAt: 0,
        emailVerified: false,
      );
    await pumpSettings(tester, accountService, authenticated: true);

    expect(accountService.profileCalls, 1);
    expect(find.text('Verify email'), findsOneWidget);
    expect(
      find.text('Send a verification link to your email address.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Verify email'));
    await tester.pumpAndSettle();

    expect(accountService.sendVerificationEmailCalls, 1);
    expect(find.text('Verification email sent.'), findsOneWidget);
  });

  testWidgets('hides verification for a verified profile', (tester) async {
    final accountService = _FakeAccountService()
      ..profile = User(email: 'user@example.com', createdAt: 0);
    await pumpSettings(tester, accountService, authenticated: true);

    expect(find.text('Verify email'), findsNothing);
  });

  testWidgets('preserves the verification server error message', (
    tester,
  ) async {
    final accountService = _FakeAccountService()
      ..profile = User(
        email: 'user@example.com',
        createdAt: 0,
        emailVerified: false,
      )
      ..sendVerificationEmailError = const ApiBusinessException(
        'Mail provider unavailable',
      );
    await pumpSettings(tester, accountService, authenticated: true);
    await tester.tap(find.text('Verify email'));
    await tester.pumpAndSettle();

    expect(
      find.text('Could not send verification email. Mail provider unavailable'),
      findsOneWidget,
    );
  });

  testWidgets('Settings deletion shows warning, blocks, and succeeds', (
    tester,
  ) async {
    final accountService = _FakeAccountService(
      deleteCompleter: Completer<void>(),
    );
    await pumpSettings(tester, accountService);

    await tester.tap(find.text('Delete Account').first);
    await tester.pumpAndSettle();
    expect(find.text('The following data will be deleted:'), findsOneWidget);
    expect(
      find.text('• Account information (email, password)'),
      findsOneWidget,
    );
    expect(find.text('• User settings and preferences'), findsOneWidget);
    expect(find.text('• Your vocabulary words and progress'), findsOneWidget);
    expect(find.text('• Your stories and favorites'), findsOneWidget);
    expect(find.text('• Learning progress and statistics'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(accountService.deleteCalls, 0);

    await confirmSettingsDeletion(tester);
    await tester.pump();
    expect(find.text('Deleting account...'), findsOneWidget);
    expect(accountService.deleteCalls, 1);

    accountService.deleteCompleter!.complete();
    await tester.pumpAndSettle();

    expect(accountService.logoutCalls, 1);
    expect(find.text('Account deleted successfully'), findsOneWidget);
  });

  testWidgets('Settings deletion reports service failures', (tester) async {
    final accountService = _FakeAccountService(
      deleteError: StateError('network failure'),
    );
    await pumpSettings(tester, accountService);

    await confirmSettingsDeletion(tester);
    await tester.pumpAndSettle();

    expect(
      find.text('Account deletion failed: Bad state: network failure'),
      findsOneWidget,
    );
    expect(accountService.logoutCalls, 0);
  });

  testWidgets('Settings deletion forwards a Google re-authentication token', (
    tester,
  ) async {
    final googleAuthService = _FakeGoogleAuthService('google-id-token');
    GetIt.I.registerSingleton<GoogleAuthService>(googleAuthService);
    final accountService = _FakeAccountService();
    await pumpSettings(tester, accountService, authenticated: true);

    await tester.tap(find.text('Delete Account').first);
    await tester.pumpAndSettle();
    await tester.tap(
      find.widgetWithText(OutlinedButton, 'Sign in with Google again'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Delete Account'));
    await tester.pumpAndSettle();

    expect(googleAuthService.signInCalls, 1);
    expect(accountService.lastDeleteIdToken, 'google-id-token');
  });

  testWidgets('Settings deletion forwards only the Apple identity token', (
    tester,
  ) async {
    final appleAuthService = _FakeAppleAuthService(
      const AppleAuthCredential(
        identityToken: 'apple-id-token',
        authorizationCode: 'apple-authorization-code',
      ),
    );
    GetIt.I.registerSingleton<AppleAuthService>(appleAuthService);
    final accountService = _FakeAccountService();
    await pumpSettings(tester, accountService, authenticated: true);

    await tester.tap(find.text('Delete Account').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign in with Apple again'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Delete Account'));
    await tester.pumpAndSettle();

    expect(appleAuthService.signInCalls, 1);
    expect(accountService.lastDeleteIdToken, 'apple-id-token');
  });

  testWidgets('Settings Apple cancellation does not forward a token', (
    tester,
  ) async {
    final appleAuthService = _FakeAppleAuthService(null);
    GetIt.I.registerSingleton<AppleAuthService>(appleAuthService);
    final accountService = _FakeAccountService();
    await pumpSettings(tester, accountService, authenticated: true);

    await tester.tap(find.text('Delete Account').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign in with Apple again'));
    await tester.pumpAndSettle();

    expect(find.text('Apple sign-in was canceled.'), findsOneWidget);
    expect(accountService.deleteCalls, 0);

    await tester.tap(find.widgetWithText(ElevatedButton, 'Delete Account'));
    await tester.pumpAndSettle();

    expect(accountService.deleteCalls, 1);
    expect(accountService.lastDeleteIdToken, isNull);
  });

  testWidgets('Settings Apple failure does not forward a token', (
    tester,
  ) async {
    final appleAuthService = _FakeAppleAuthService(
      null,
      error: StateError('Apple unavailable'),
    );
    GetIt.I.registerSingleton<AppleAuthService>(appleAuthService);
    final accountService = _FakeAccountService();
    await pumpSettings(tester, accountService, authenticated: true);

    await tester.tap(find.text('Delete Account').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign in with Apple again'));
    await tester.pumpAndSettle();

    expect(find.text('Apple sign-in failed.'), findsOneWidget);
    expect(accountService.deleteCalls, 0);

    await tester.tap(find.widgetWithText(ElevatedButton, 'Delete Account'));
    await tester.pumpAndSettle();

    expect(accountService.deleteCalls, 1);
    expect(accountService.lastDeleteIdToken, isNull);
  });

  testWidgets('Delete page requires authentication before showing the gate', (
    tester,
  ) async {
    await pumpDeleteAccount(
      tester,
      _FakeAccountService(),
      authenticated: false,
    );

    expect(find.text('Login Required'), findsOneWidget);
    await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
    await tester.pumpAndSettle();
    expect(find.text('login destination'), findsOneWidget);
  });

  testWidgets('Delete page accepts exact text and completes successfully', (
    tester,
  ) async {
    final accountService = _FakeAccountService();
    await pumpDeleteAccount(tester, accountService, authenticated: true);

    final gateButton = find.widgetWithText(
      ElevatedButton,
      'Type "I AGREE" to enable deletion',
    );
    expect(tester.widget<ElevatedButton>(gateButton).onPressed, isNull);

    await tester.enterText(find.byType(TextField), 'I AGREE ');
    await tester.pump();
    expect(tester.widget<ElevatedButton>(gateButton).onPressed, isNull);

    await tester.enterText(find.byType(TextField), 'I AGREE');
    await tester.pump();
    final deleteButton = find.widgetWithText(
      ElevatedButton,
      'DELETE ACCOUNT PERMANENTLY',
    );
    expect(tester.widget<ElevatedButton>(deleteButton).onPressed, isNotNull);
    expect(find.byIcon(Icons.check_circle), findsOneWidget);

    await tester.tap(deleteButton);
    await tester.pumpAndSettle();
    expect(find.text('DELETE PERMANENTLY'), findsOneWidget);

    await tester.tap(find.widgetWithText(ElevatedButton, 'DELETE PERMANENTLY'));
    await tester.pumpAndSettle();

    expect(accountService.deleteCalls, 1);
    expect(accountService.logoutCalls, 1);
    expect(find.text('login destination'), findsOneWidget);
  });

  testWidgets('Delete page reports a failed deletion without navigating', (
    tester,
  ) async {
    final accountService = _FakeAccountService(
      deleteError: StateError('server failure'),
    );
    await pumpDeleteAccount(tester, accountService, authenticated: true);

    await tester.enterText(find.byType(TextField), 'I AGREE');
    await tester.pump();
    await tester.tap(
      find.widgetWithText(ElevatedButton, 'DELETE ACCOUNT PERMANENTLY'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ElevatedButton, 'DELETE PERMANENTLY'));
    await tester.pumpAndSettle();

    expect(
      find.text('Account deletion failed: Bad state: server failure'),
      findsOneWidget,
    );
    expect(find.text('login destination'), findsNothing);
    expect(accountService.logoutCalls, 0);
  });

  testWidgets('Delete page forwards a Google re-authentication token', (
    tester,
  ) async {
    final googleAuthService = _FakeGoogleAuthService('google-id-token');
    GetIt.I.registerSingleton<GoogleAuthService>(googleAuthService);
    final accountService = _FakeAccountService();
    await pumpDeleteAccount(tester, accountService, authenticated: true);

    await tester.enterText(find.byType(TextField), 'I AGREE');
    await tester.pump();
    await tester.tap(
      find.widgetWithText(ElevatedButton, 'DELETE ACCOUNT PERMANENTLY'),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.widgetWithText(OutlinedButton, 'Sign in with Google again'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ElevatedButton, 'DELETE PERMANENTLY'));
    await tester.pumpAndSettle();

    expect(googleAuthService.signInCalls, 1);
    expect(accountService.lastDeleteIdToken, 'google-id-token');
  });

  testWidgets('Delete page forwards only the Apple identity token', (
    tester,
  ) async {
    final appleAuthService = _FakeAppleAuthService(
      const AppleAuthCredential(
        identityToken: 'apple-id-token',
        authorizationCode: 'apple-authorization-code',
      ),
    );
    GetIt.I.registerSingleton<AppleAuthService>(appleAuthService);
    final accountService = _FakeAccountService();
    await pumpDeleteAccount(tester, accountService, authenticated: true);

    await tester.enterText(find.byType(TextField), 'I AGREE');
    await tester.pump();
    await tester.tap(
      find.widgetWithText(ElevatedButton, 'DELETE ACCOUNT PERMANENTLY'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign in with Apple again'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ElevatedButton, 'DELETE PERMANENTLY'));
    await tester.pumpAndSettle();

    expect(appleAuthService.signInCalls, 1);
    expect(accountService.lastDeleteIdToken, 'apple-id-token');
  });

  testWidgets('Delete page Apple cancellation does not forward a token', (
    tester,
  ) async {
    final appleAuthService = _FakeAppleAuthService(null);
    GetIt.I.registerSingleton<AppleAuthService>(appleAuthService);
    final accountService = _FakeAccountService();
    await pumpDeleteAccount(tester, accountService, authenticated: true);

    await tester.enterText(find.byType(TextField), 'I AGREE');
    await tester.pump();
    await tester.tap(
      find.widgetWithText(ElevatedButton, 'DELETE ACCOUNT PERMANENTLY'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign in with Apple again'));
    await tester.pumpAndSettle();

    expect(find.text('Apple sign-in was canceled.'), findsOneWidget);
    expect(accountService.deleteCalls, 0);

    await tester.tap(find.widgetWithText(ElevatedButton, 'DELETE PERMANENTLY'));
    await tester.pumpAndSettle();

    expect(accountService.deleteCalls, 1);
    expect(accountService.lastDeleteIdToken, isNull);
  });

  testWidgets('Delete page Apple failure does not forward a token', (
    tester,
  ) async {
    final appleAuthService = _FakeAppleAuthService(
      null,
      error: StateError('Apple unavailable'),
    );
    GetIt.I.registerSingleton<AppleAuthService>(appleAuthService);
    final accountService = _FakeAccountService();
    await pumpDeleteAccount(tester, accountService, authenticated: true);

    await tester.enterText(find.byType(TextField), 'I AGREE');
    await tester.pump();
    await tester.tap(
      find.widgetWithText(ElevatedButton, 'DELETE ACCOUNT PERMANENTLY'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign in with Apple again'));
    await tester.pumpAndSettle();

    expect(find.text('Apple sign-in failed.'), findsOneWidget);
    expect(accountService.deleteCalls, 0);

    await tester.tap(find.widgetWithText(ElevatedButton, 'DELETE PERMANENTLY'));
    await tester.pumpAndSettle();

    expect(accountService.deleteCalls, 1);
    expect(accountService.lastDeleteIdToken, isNull);
  });
}
