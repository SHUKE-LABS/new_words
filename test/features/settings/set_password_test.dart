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
import 'package:new_words/common/navigation/app_navigator.dart';
import 'package:new_words/dio_client.dart';
import 'package:new_words/entities/language.dart';
import 'package:new_words/features/settings/presentation/set_password_screen.dart';
import 'package:new_words/features/settings/presentation/settings_screen.dart';
import 'package:new_words/generated/app_localizations.dart';
import 'package:new_words/main.dart';
import 'package:new_words/providers/auth_provider.dart';
import 'package:new_words/providers/locale_provider.dart';
import 'package:new_words/providers/theme_mode_provider.dart';
import 'package:new_words/services/account_service_v2.dart';
import 'package:new_words/services/apple_auth_service.dart';
import 'package:new_words/services/google_auth_service.dart';
import 'package:new_words/services/session_expiry_notifier.dart';
import 'package:new_words/services/settings_service_v2.dart';
import 'package:new_words/services/tts_service.dart';
import 'package:new_words/services/user_settings_service_v2.dart';
import 'package:new_words/theme/new_words_theme.dart';
import 'package:new_words/user_session.dart';
import 'package:new_words/utils/app_logger_interface.dart';
import 'package:new_words/utils/token_utils.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import '../../helpers/stub_network.dart';
import '../../mocks/mock_app_logger.dart';

class _FakeSettingsService extends SettingsServiceV2 {
  _FakeSettingsService()
    : super(settingsApi: SettingsApiV2(Dio()), logger: MockAppLogger());

  @override
  Future<List<Language>> getSupportedLanguages() async => const [];
}

class _UnsupportedTtsService extends TtsService {
  @override
  bool get isSupported => false;
}

class _FakeGoogleAuthService extends GoogleAuthService {
  bool available = true;
  Future<String?> Function() onSignIn = () async => 'google-id-token';

  @override
  bool get isAvailable => available;

  @override
  Future<String?> signInWithButton() => onSignIn();
}

class _FakeAppleAuthService extends AppleAuthService {
  bool available = false;

  @override
  bool get isAvailable => available;

  @override
  Future<AppleAuthCredential?> signInWithButton() async =>
      const AppleAuthCredential(
        identityToken: 'apple-id-token',
        authorizationCode: 'apple-code',
      );
}

/// Runs the real wrapper, provider, account service and interceptors; only the
/// network and the native sign-ins are replaced.
void main() {
  const email = 'user@example.com';
  const password = 'Secret-Pass-1';

  late String token;
  late bool hasPassword;
  late StubAdapter network;
  late MockAppLogger logger;
  late _FakeGoogleAuthService google;
  late _FakeAppleAuthService apple;
  late List<Object?> sentBodies;

  /// Holds back the profile until it completes, when set.
  Completer<void>? profileGate;

  /// Answers the endpoint under test.
  late FutureOr<ResponseBody> Function() answer;

  ResponseBody refusal(int errorCode, String message) => jsonResponse({
    'successful': false,
    'errorCode': errorCode,
    'message': message,
  });

  setUpAll(() {
    dotenv.testLoad(fileInput: 'API_BASE_URL=https://test.example.com\n');
  });

  setUp(() async {
    await GetIt.I.reset();
    httpLogGateOverride = true;
    DioClient.resetForTest();
    token = tokenExpiringIn(const Duration(days: 170));
    SharedPreferences.setMockInitialValues({StorageKeys.accessToken: token});

    hasPassword = false;
    profileGate = null;
    sentBodies = [];
    answer = () => apiSuccess(null);
    logger = MockAppLogger();
    google = _FakeGoogleAuthService();
    apple = _FakeAppleAuthService();
    GetIt.I.registerSingleton<AppLoggerInterface>(logger);

    network = stubNetwork((options) async {
      switch (options.path) {
        case ApiConstants.accountSetPassword:
          sentBodies.add(options.data);
          return answer();
        case ApiConstants.userMyProfile:
          await profileGate?.future;
          return apiSuccess({
            'email': email,
            'createdAt': 0,
            'emailVerified': true,
            'hasPassword': hasPassword,
          });
        default:
          return apiSuccess(const <Object>[]);
      }
    });

    GetIt.I.registerSingleton<SessionExpiryNotifier>(SessionExpiryNotifier());
    GetIt.I.registerSingleton<SettingsServiceV2>(_FakeSettingsService());
    GetIt.I.registerSingleton<TtsService>(_UnsupportedTtsService());
    GetIt.I.registerSingleton<GoogleAuthService>(google);
    GetIt.I.registerSingleton<AppleAuthService>(apple);
    GetIt.I.registerSingleton<AccountServiceV2>(
      AccountServiceV2(
        accountApi: AccountApiV2(),
        userSettingsService: UserSettingsServiceV2(
          userSettingsApi: UserSettingsApiV2(),
        ),
        tokenUtils: TokenUtils(),
        logger: logger,
      ),
    );
  });

  tearDown(() async {
    UserSession()
      ..id = null
      ..email = null
      ..token = null
      ..languageSetupCompleted = null;
    httpLogGateOverride = null;
    DioClient.resetForTest();
    await GetIt.I.reset();
  });

  final row = find.widgetWithText(ListTile, 'Set password');
  final googleButton = find.widgetWithText(
    OutlinedButton,
    'Continue with Google',
  );

  Future<AuthProvider> pumpApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(900, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final auth = AuthProvider();
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: auth),
          ChangeNotifierProvider(create: (_) => LocaleProvider()),
          ChangeNotifierProvider(create: (_) => ThemeModeProvider()),
        ],
        child: MaterialApp(
          navigatorKey: AppNavigator.key,
          theme: newWordsLightTheme(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: AuthWrapper(
            authenticatedBuilder: (_) => const SettingsScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(auth.isAuthenticated, isTrue);
    return auth;
  }

  Future<void> submitEntries(
    WidgetTester tester, {
    String first = password,
    String second = password,
  }) async {
    await tester.enterText(find.byType(TextFormField).at(0), first);
    await tester.enterText(find.byType(TextFormField).at(1), second);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
  }

  Future<AuthProvider> openPage(WidgetTester tester) async {
    final auth = await pumpApp(tester);
    await tester.tap(row);
    await tester.pumpAndSettle();
    expect(find.byType(SetPasswordScreen), findsOneWidget);
    return auth;
  }

  void expectPageKeepsInput(WidgetTester tester) {
    expect(find.byType(SetPasswordScreen), findsOneWidget);
    for (final field in tester.widgetList<TextFormField>(
      find.byType(TextFormField),
    )) {
      expect(field.controller!.text, password);
    }
    expect(googleButton, findsOneWidget);
  }

  testWidgets('an account with a password sees no entry', (tester) async {
    hasPassword = true;
    await pumpApp(tester);

    expect(find.text(email), findsOneWidget);
    expect(find.widgetWithText(ListTile, 'Delete Account'), findsOneWidget);
    expect(row, findsNothing);
  });

  testWidgets('the entry waits for the loaded profile', (tester) async {
    profileGate = Completer<void>();
    await pumpApp(tester);
    expect(network.requestedPaths, contains(ApiConstants.userMyProfile));
    expect(find.widgetWithText(ListTile, 'Delete Account'), findsOneWidget);
    expect(row, findsNothing);

    profileGate!.complete();
    await tester.pumpAndSettle();
    expect(row, findsOneWidget);
  });

  testWidgets('entries that break the sign-up rules never reach the sign-in', (
    tester,
  ) async {
    await openPage(tester);
    expect(find.textContaining(email), findsOneWidget);

    for (final (first, second, message) in [
      ('', '', 'Please enter your password'),
      ('12345', '12345', 'Password must be at least 6 characters'),
      (password, '', 'Please confirm your password'),
      (password, 'other', 'Passwords do not match'),
    ]) {
      await submitEntries(tester, first: first, second: second);
      expect(find.text(message), findsOneWidget);
      expect(googleButton, findsNothing);
    }

    await submitEntries(tester);
    expect(googleButton, findsOneWidget);

    // An edit after the check asks for a new check.
    await tester.enterText(find.byType(TextFormField).at(0), 'changed');
    await tester.pumpAndSettle();
    expect(googleButton, findsNothing);
    expect(sentBodies, isEmpty);
  });

  testWidgets('nothing is sent while the sign-in is open, and cancelling it '
      'keeps the input', (tester) async {
    final signIn = Completer<String?>();
    google.onSignIn = () => signIn.future;
    await openPage(tester);
    await submitEntries(tester);

    await tester.tap(googleButton);
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(sentBodies, isEmpty);

    signIn.complete(null);
    await tester.pumpAndSettle();
    expect(sentBodies, isEmpty);
    expect(find.byType(SnackBar), findsNothing);
    expectPageKeepsInput(tester);
  });

  testWidgets('a failed sign-in shows a message and sends nothing', (
    tester,
  ) async {
    google.onSignIn = () async => throw StateError('no picker');
    await openPage(tester);
    await submitEntries(tester);

    await tester.tap(googleButton);
    await tester.pumpAndSettle();
    expect(find.text('Google sign-in failed.'), findsOneWidget);
    expect(sentBodies, isEmpty);
    expectPageKeepsInput(tester);
  });

  testWidgets('leaving during the sign-in sends nothing', (tester) async {
    final signIn = Completer<String?>();
    google.onSignIn = () => signIn.future;
    await openPage(tester);
    await submitEntries(tester);
    await tester.tap(googleButton);
    await tester.pump();

    await tester.pageBack();
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    signIn.complete('google-id-token');
    await tester.pumpAndSettle();

    expect(sentBodies, isEmpty);
    expect(row, findsOneWidget);
  });

  testWidgets('a refusal allows a retry; success removes the entry, keeps the '
      'session, and logs no secret', (tester) async {
    final printed = <String?>[];
    final originalDebugPrint = debugPrint;
    debugPrint = (message, {wrapWidth}) => printed.add(message);
    addTearDown(() => debugPrint = originalDebugPrint);

    final auth = await openPage(tester);
    await submitEntries(tester);

    answer = () => refusal(
      ApiConstants.identityNotConfirmedErrorCode,
      'server text for logs',
    );
    await tester.tap(googleButton);
    await tester.pumpAndSettle();
    expect(find.textContaining('does not match this account'), findsOneWidget);
    expectPageKeepsInput(tester);

    answer = () => jsonResponse(null, status: 500);
    await tester.tap(googleButton);
    await tester.pumpAndSettle();
    expect(find.byType(SnackBar), findsOneWidget);
    expectPageKeepsInput(tester);

    answer = () => apiSuccess(null);
    await tester.tap(googleButton);
    await tester.pumpAndSettle();
    debugPrint = originalDebugPrint;

    expect(sentBodies, hasLength(3));
    expect(sentBodies.last, {
      'newPassword': password,
      'provider': 'google',
      'idToken': 'google-id-token',
    });
    expect(find.byType(SetPasswordScreen), findsNothing);
    expect(find.text('Password set.'), findsOneWidget);
    expect(row, findsNothing);

    // The profile was not read again, and the session is the same.
    expect(
      network.requestedPaths.where((p) => p == ApiConstants.userMyProfile),
      hasLength(1),
    );
    expect(auth.token, token);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(StorageKeys.accessToken), token);

    final lines = [
      ...logger.debugLogs,
      ...logger.infoLogs,
      ...logger.errorLogs,
      ...printed.nonNulls,
    ];
    expect(
      lines.where((line) => line.contains(ApiConstants.accountSetPassword)),
      isNotEmpty,
      reason: 'the log gate must be open for this check to mean anything',
    );
    for (final line in lines) {
      expect(line, isNot(contains(password)));
      expect(line, isNot(contains('google-id-token')));
    }
  });

  testWidgets('the entry goes away when the person left during the request', (
    tester,
  ) async {
    final response = Completer<ResponseBody>();
    answer = () => response.future;
    await openPage(tester);
    await submitEntries(tester);
    await tester.tap(googleButton);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 100));
    expect(sentBodies, hasLength(1));

    await tester.pageBack();
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(row, findsOneWidget);

    response.complete(apiSuccess(null));
    await tester.pumpAndSettle();
    expect(row, findsNothing);
  });

  testWidgets(
    'a password set elsewhere closes the page and removes the entry',
    (tester) async {
      answer = () =>
          refusal(ApiConstants.passwordAlreadySetErrorCode, 'server text');
      await openPage(tester);
      await submitEntries(tester);
      await tester.tap(googleButton);
      await tester.pumpAndSettle();

      expect(find.byType(SetPasswordScreen), findsNothing);
      expect(find.text('This account already has a password.'), findsOneWidget);
      expect(row, findsNothing);
    },
  );

  testWidgets('Apple sign-in confirms too', (tester) async {
    google.available = false;
    apple.available = true;
    await openPage(tester);
    await submitEntries(tester);
    expect(googleButton, findsNothing);

    await tester.tap(find.byType(SignInWithAppleButton));
    await tester.pumpAndSettle();
    expect(sentBodies.single, {
      'newPassword': password,
      'provider': 'apple',
      'idToken': 'apple-id-token',
    });
    expect(row, findsNothing);
  });

  testWidgets('says so when this platform offers no sign-in', (tester) async {
    google.available = false;
    await openPage(tester);

    expect(
      find.textContaining('sign-in is not available here'),
      findsOneWidget,
    );
    expect(find.byType(TextFormField), findsNothing);
  });
}
