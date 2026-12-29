import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:new_words/apis/account_api_v2.dart';
import 'package:new_words/apis/settings_api_v2.dart';
import 'package:new_words/apis/user_settings_api_v2.dart';
import 'package:new_words/common/constants/constants.dart';
import 'package:new_words/common/foundation/service_exceptions.dart';
import 'package:new_words/common/navigation/app_navigator.dart';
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
import 'package:new_words/services/legal_link_launcher.dart';
import 'package:new_words/services/settings_service_v2.dart';
import 'package:new_words/services/tts_service.dart';
import 'package:new_words/services/user_settings_service_v2.dart';
import 'package:new_words/theme/new_words_theme.dart';
import 'package:new_words/user_session.dart';
import 'package:new_words/utils/app_logger_interface.dart';
import 'package:new_words/utils/platform_info.dart';
import 'package:new_words/utils/token_utils.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../mocks/mock_app_logger.dart';
import '../legal/recording_legal_link_launcher.dart';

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
  _FakeAccountService({
    this.deleteError,
    this.deleteCompleter,
    this.profile,
    this.profileError,
  }) : super(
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
  String? lastDeletePassword;
  int logoutCalls = 0;
  User? profile;
  Object? profileError;
  int profileCalls = 0;
  final List<Completer<User>> deferredProfiles = [];
  int sendVerificationEmailCalls = 0;
  Object? sendVerificationEmailError;
  String? loginToken;

  @override
  Future<void> deleteAccount({String? password}) async {
    deleteCalls++;
    lastDeletePassword = password;
    final error = deleteError;
    if (error != null) throw error;
    await deleteCompleter?.future;
  }

  @override
  Future<User> getMyProfile() async {
    profileCalls++;
    if (deferredProfiles.isNotEmpty) {
      return deferredProfiles.removeAt(0).future;
    }
    final error = profileError;
    if (error != null) throw error;
    return profile ??
        User(email: 'user@example.com', createdAt: 0, emailVerified: true);
  }

  @override
  Future<void> login(String email, String password) async {
    UserSession().token = loginToken ?? email;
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

  Future<AuthProvider> pumpSettings(
    WidgetTester tester,
    _FakeAccountService accountService, {
    bool authenticated = false,
    LegalLinkLauncher? legalLinkLauncher,
    PlatformInfo platform = PlatformInfo.android,
  }) async {
    GetIt.I.registerSingleton<AccountServiceV2>(accountService);
    SharedPreferences.setMockInitialValues(
      authenticated ? {StorageKeys.accessToken: 'test-token'} : {},
    );
    final authProvider = AuthProvider();
    tester.view.physicalSize = const Size(900, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: authProvider),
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
            },
            home: SettingsScreen(
              platform: platform,
              legalLinkLauncher:
                  legalLinkLauncher ?? RecordingLegalLinkLauncher(),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return authProvider;
  }

  Future<void> pumpDeleteAccount(
    WidgetTester tester,
    _FakeAccountService accountService, {
    required bool authenticated,
    Locale? locale,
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
          locale: locale,
          theme: newWordsTheme(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          navigatorKey: AppNavigator.key,
          routes: {Routes.deleteAccount: (_) => const DeleteAccountScreen()},
          // Stands in for AuthWrapper, which shows Login once signed out.
          home: const Scaffold(body: Text('root destination')),
        ),
      ),
    );
    AppNavigator.key.currentState!.pushNamed(Routes.deleteAccount);
    await tester.pumpAndSettle();
  }

  group('Get the app', () {
    late final row = find.widgetWithText(ListTile, 'Get the app');
    late final playBadge = find.bySemanticsLabel('Google Play');
    late final code = find.bySemanticsLabel(
      'QR code for the New Words download page',
    );

    void configurePlayStore() {
      dotenv.testLoad(
        fileInput:
            'API_BASE_URL=https://test.example.com\n'
            'GOOGLE_PLAY_URL=https://play.example/newwords\n',
      );
      addTearDown(
        () => dotenv.testLoad(
          fileInput: 'API_BASE_URL=https://test.example.com\n',
        ),
      );
    }

    testWidgets(
      'on the web opens a sheet with the badge, and the code on desktop',
      (tester) async {
        configurePlayStore();
        final launcher = RecordingLegalLinkLauncher();
        await pumpSettings(
          tester,
          _FakeAccountService(),
          legalLinkLauncher: launcher,
          platform: PlatformInfo.web,
        );
        expect(playBadge, findsNothing);

        await tester.tap(row);
        await tester.pumpAndSettle();

        expect(playBadge, findsOneWidget);
        expect(find.bySemanticsLabel('App Store'), findsNothing);
        final onDesktop = defaultTargetPlatform == TargetPlatform.windows;
        expect(code, onDesktop ? findsOneWidget : findsNothing);

        await tester.tap(playBadge);
        await tester.pump();
        expect(launcher.opened, [Uri.parse('https://play.example/newwords')]);
      },
      variant: const TargetPlatformVariant({
        TargetPlatform.windows,
        TargetPlatform.android,
        TargetPlatform.iOS,
      }),
    );

    testWidgets('is absent on the web without a store address', (tester) async {
      await pumpSettings(
        tester,
        _FakeAccountService(),
        platform: PlatformInfo.web,
      );

      expect(row, findsNothing);
    });

    for (final (name, platform) in [
      ('Android', PlatformInfo.android),
      ('iOS', PlatformInfo.ios),
    ]) {
      testWidgets('is absent in the $name app', (tester) async {
        configurePlayStore();
        await pumpSettings(tester, _FakeAccountService(), platform: platform);

        expect(find.text('Premium subscription'), findsOneWidget);
        expect(row, findsNothing);
      });
    }
  });

  testWidgets('Settings keeps the required row order and destinations', (
    tester,
  ) async {
    final launcher = RecordingLegalLinkLauncher();
    await pumpSettings(
      tester,
      _FakeAccountService(),
      legalLinkLauncher: launcher,
    );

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
      'Privacy Policy',
      'Delete Account',
    ]);
    final privacyTile = find.widgetWithText(ListTile, 'Privacy Policy');
    final versionLabel = find.textContaining('Version:');
    final deleteTile = find.widgetWithText(ListTile, 'Delete Account');
    expect(versionLabel, findsOneWidget);
    expect(
      tester.getTopLeft(privacyTile).dy,
      lessThan(tester.getTopLeft(versionLabel).dy),
    );
    expect(
      tester.getTopLeft(versionLabel).dy,
      lessThan(tester.getTopLeft(deleteTile).dy),
    );

    final logoutTile = tester.widget<ListTile>(
      find.widgetWithText(ListTile, 'Logout'),
    );
    final logoutTitle = logoutTile.title as Text;
    final logoutIcon = logoutTile.leading as Icon;
    final colors = tester.element(find.byType(SettingsScreen)).newWordsPalette;
    expect(logoutTitle.style?.color, isNot(equals(colors.danger)));
    expect(logoutIcon.color, isNot(equals(colors.danger)));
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
    expect(launcher.opened, [
      Uri.parse('https://shukelabs.com/newwords/privacy/'),
    ]);
  });

  testWidgets('shows the signed-in email in the first card without overflow', (
    tester,
  ) async {
    const email =
        'very-long-private-relay-address-for-account-1234567890@privaterelay.appleid.com';
    final accountService = _FakeAccountService()
      ..profile = User(email: email, createdAt: 0);
    await pumpSettings(tester, accountService, authenticated: true);

    tester.view.physicalSize = const Size(320, 900);
    await tester.pumpAndSettle();

    final titles = tester
        .widgetList<ListTile>(find.byType(ListTile))
        .map((tile) => (tile.title as Text).data)
        .whereType<String>()
        .toList();
    expect(titles.first, 'Signed-in account');
    expect(find.text(email), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('hides the account card for an empty profile', (tester) async {
    final emptyProfileService = _FakeAccountService()
      ..profile = User(email: '', createdAt: 0);
    await pumpSettings(tester, emptyProfileService, authenticated: true);

    expect(find.text('Signed-in account'), findsNothing);
    expect(find.text('App Language'), findsOneWidget);
  });

  testWidgets('hides the account card when the profile fails to load', (
    tester,
  ) async {
    final failedProfileService = _FakeAccountService()
      ..profileError = StateError('profile unavailable');
    await pumpSettings(tester, failedProfileService, authenticated: true);

    expect(find.text('Signed-in account'), findsNothing);
    expect(find.text('App Language'), findsOneWidget);
  });

  testWidgets('reloads the account profile and rejects stale responses', (
    tester,
  ) async {
    final accountService = _FakeAccountService()
      ..profile = User(email: 'first@example.com', createdAt: 0);
    final authProvider = await pumpSettings(
      tester,
      accountService,
      authenticated: true,
    );
    expect(find.text('first@example.com'), findsOneWidget);

    final staleProfile = Completer<User>();
    accountService.deferredProfiles.add(staleProfile);
    accountService.loginToken = 'token-second';
    accountService.profile = User(email: 'second@example.com', createdAt: 0);
    await authProvider.logout();
    await authProvider.login('second@example.com', 'password');
    await tester.pump();

    accountService.loginToken = 'token-third';
    accountService.profile = User(email: 'third@example.com', createdAt: 0);
    await authProvider.logout();
    await authProvider.login('third@example.com', 'password');
    await tester.pumpAndSettle();

    expect(find.text('third@example.com'), findsOneWidget);
    staleProfile.complete(User(email: 'stale@example.com', createdAt: 0));
    await tester.pumpAndSettle();

    expect(find.text('third@example.com'), findsOneWidget);
    expect(find.text('stale@example.com'), findsNothing);
    expect(accountService.profileCalls, 3);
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

  testWidgets('Settings deletion shows consequences, blocks, and succeeds', (
    tester,
  ) async {
    final accountService = _FakeAccountService(
      deleteCompleter: Completer<void>(),
    );
    await pumpSettings(tester, accountService, authenticated: true);

    await tester.tap(find.widgetWithText(ListTile, 'Delete Account'));
    await tester.pumpAndSettle();
    expect(find.text('Account to delete: user@example.com'), findsOneWidget);
    expect(find.text('The following data will be deleted:'), findsOneWidget);
    expect(
      find.text('• Account information (email, password)'),
      findsOneWidget,
    );
    expect(find.text('• User settings and preferences'), findsOneWidget);
    expect(find.text('• Your vocabulary words and progress'), findsOneWidget);
    expect(find.text('• Your favorites'), findsOneWidget);
    expect(find.text('• Your stories and favorites'), findsNothing);
    expect(find.text('• Learning progress and statistics'), findsOneWidget);
    expect(
      find.text(
        'Deleting your account does not cancel an App Store or Google Play subscription. Cancel it in the store.',
      ),
      findsOneWidget,
    );
    expect(find.textContaining('I AGREE'), findsNothing);
    expect(find.textContaining('Sign in with Google'), findsNothing);
    expect(find.textContaining('Sign in with Apple'), findsNothing);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(accountService.deleteCalls, 0);

    await tester.tap(find.widgetWithText(ListTile, 'Delete Account'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Delete Account'));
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
      deleteError: const ApiBusinessException('Wrong password'),
      profile: User(email: 'user@example.com', createdAt: 0, hasPassword: true),
    );
    await pumpSettings(tester, accountService, authenticated: true);

    await tester.tap(find.widgetWithText(ListTile, 'Delete Account'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'wrong-password');
    await tester.pump();
    expect(
      tester
          .widget<ElevatedButton>(
            find.widgetWithText(ElevatedButton, 'Delete Account'),
          )
          .onPressed,
      isNotNull,
    );
    await tester.tap(find.widgetWithText(ElevatedButton, 'Delete Account'));
    await tester.pumpAndSettle();

    expect(accountService.deleteCalls, 1);
    expect(
      find.text('Account deletion failed: Wrong password'),
      findsOneWidget,
    );
    expect(accountService.logoutCalls, 0);
  });

  testWidgets('Settings deletion requires and forwards a password', (
    tester,
  ) async {
    final accountService = _FakeAccountService(
      profile: User(email: 'user@example.com', createdAt: 0, hasPassword: true),
      deleteCompleter: Completer<void>(),
    );
    await pumpSettings(tester, accountService, authenticated: true);

    await tester.tap(find.widgetWithText(ListTile, 'Delete Account'));
    await tester.pumpAndSettle();

    final deleteButton = find.widgetWithText(ElevatedButton, 'Delete Account');
    expect(tester.widget<ElevatedButton>(deleteButton).onPressed, isNull);
    await tester.enterText(find.byType(TextField), 'Correct123!');
    await tester.pump();
    expect(tester.widget<ElevatedButton>(deleteButton).onPressed, isNotNull);

    await tester.tap(deleteButton);
    await tester.pump();
    expect(accountService.lastDeletePassword, 'Correct123!');
    expect(tester.widget<TextField>(find.byType(TextField)).enabled, isFalse);
    expect(
      tester
          .widgetList<ElevatedButton>(find.byType(ElevatedButton))
          .single
          .onPressed,
      isNull,
    );

    accountService.deleteCompleter!.complete();
    await tester.pumpAndSettle();
    expect(accountService.logoutCalls, 1);
  });

  testWidgets('Deletion profile failure offers retry and blocks Delete', (
    tester,
  ) async {
    final accountService = _FakeAccountService(
      profileError: StateError('profile unavailable'),
    );
    await pumpSettings(tester, accountService, authenticated: true);

    await tester.tap(find.widgetWithText(ListTile, 'Delete Account'));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('Could not load your account details'),
      findsOneWidget,
    );
    expect(find.widgetWithText(OutlinedButton, 'Retry'), findsOneWidget);
    final deleteButton = find.widgetWithText(ElevatedButton, 'Delete Account');
    expect(tester.widget<ElevatedButton>(deleteButton).onPressed, isNull);

    accountService.profileError = null;
    await tester.tap(find.widgetWithText(OutlinedButton, 'Retry'));
    await tester.pumpAndSettle();
    expect(tester.widget<ElevatedButton>(deleteButton).onPressed, isNotNull);
  });

  testWidgets('Delete page requires authentication before showing the form', (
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
    expect(find.text('root destination'), findsOneWidget);
  });

  testWidgets('Delete page confirms a passwordless account once', (
    tester,
  ) async {
    final accountService = _FakeAccountService(
      profile: User(
        email: 'user@example.com',
        createdAt: 0,
        hasPassword: false,
      ),
    );
    await pumpDeleteAccount(tester, accountService, authenticated: true);

    expect(find.byType(TextField), findsNothing);
    expect(find.textContaining('I AGREE'), findsNothing);
    expect(find.textContaining('Sign in with Google'), findsNothing);
    expect(find.textContaining('Sign in with Apple'), findsNothing);
    expect(
      find.text(
        'Deleting your account does not cancel an App Store or Google Play subscription. Cancel it in the store.',
      ),
      findsOneWidget,
    );
    final deleteButton = find.widgetWithText(ElevatedButton, 'Delete Account');
    expect(tester.widget<ElevatedButton>(deleteButton).onPressed, isNotNull);

    await tester.tap(deleteButton);
    await tester.pumpAndSettle();
    expect(accountService.deleteCalls, 1);
    expect(accountService.lastDeletePassword, isNull);
    expect(accountService.logoutCalls, 1);
    expect(find.text('root destination'), findsOneWidget);
  });

  testWidgets('Delete page reports a wrong password without navigating', (
    tester,
  ) async {
    final accountService = _FakeAccountService(
      deleteError: const ApiBusinessException('Wrong password'),
      profile: User(email: 'user@example.com', createdAt: 0, hasPassword: true),
    );
    await pumpDeleteAccount(tester, accountService, authenticated: true);

    final deleteButton = find.widgetWithText(ElevatedButton, 'Delete Account');
    expect(tester.widget<ElevatedButton>(deleteButton).onPressed, isNull);
    await tester.enterText(find.byType(TextField), 'wrong-password');
    await tester.pump();
    expect(tester.widget<ElevatedButton>(deleteButton).onPressed, isNotNull);
    await tester.tap(deleteButton);
    await tester.pumpAndSettle();

    expect(
      find.text('Account deletion failed: Wrong password'),
      findsOneWidget,
    );
    expect(find.text('root destination'), findsNothing);
    expect(accountService.logoutCalls, 0);
  });

  const deletionTexts = {
    'en': (
      warning:
          'This action cannot be undone. Your account, word list, progress, favorites and settings will be permanently deleted. AI-written stories and explanations stay, with nothing that links them to you.',
      favorites: 'Your favorites',
    ),
    'zh': (
      warning: '此操作无法撤销。您的账户、单词列表、学习进度、收藏和设置将被永久删除。AI 撰写的故事和解释会保留，但不再与您有任何关联。',
      favorites: '您的收藏',
    ),
    'de': (
      warning:
          'Diese Aktion kann nicht rückgängig gemacht werden. Ihr Konto, Ihre Wortliste, Ihr Fortschritt, Ihre Favoriten und Ihre Einstellungen werden dauerhaft gelöscht. Von der KI verfasste Geschichten und Erklärungen bleiben erhalten, ohne jede Verbindung zu Ihnen.',
      favorites: 'Ihre Favoriten',
    ),
    'es': (
      warning:
          'Esta acción no se puede deshacer. Tu cuenta, lista de palabras, progreso, favoritos y configuración se eliminarán permanentemente. Las historias y explicaciones escritas por IA se conservan, sin nada que las vincule contigo.',
      favorites: 'Tus favoritos',
    ),
    'fr': (
      warning:
          'Cette action ne peut pas être annulée. Votre compte, votre liste de mots, vos progrès, vos favoris et vos paramètres seront supprimés définitivement. Les histoires et explications rédigées par l\'IA sont conservées, sans aucun lien avec vous.',
      favorites: 'Vos favoris',
    ),
    'ja': (
      warning:
          'この操作は元に戻すことができません。アカウント、単語リスト、学習進捗、お気に入り、設定は永久に削除されます。AIが作成したストーリーと説明は、あなたとの関連付けが一切ない状態で残ります。',
      favorites: 'お気に入り',
    ),
    'ko': (
      warning:
          '이 작업은 취소할 수 없습니다. 계정, 단어 목록, 학습 진도, 즐겨찾기, 설정이 영구적으로 삭제됩니다. AI가 작성한 스토리와 설명은 사용자와 연결되는 정보 없이 남습니다.',
      favorites: '즐겨찾기',
    ),
  };

  test('deletion texts are checked for every supported locale', () {
    expect(
      deletionTexts.keys.toSet(),
      AppLocalizations.supportedLocales.map((l) => l.languageCode).toSet(),
    );
  });

  for (final MapEntry(key: languageCode, value: texts)
      in deletionTexts.entries) {
    testWidgets('Delete page says stories stay unlinked ($languageCode)', (
      tester,
    ) async {
      await pumpDeleteAccount(
        tester,
        _FakeAccountService(),
        authenticated: true,
        locale: Locale(languageCode),
      );

      expect(find.text(texts.warning), findsOneWidget);
      expect(find.text('• ${texts.favorites}'), findsOneWidget);
    });
  }
}
