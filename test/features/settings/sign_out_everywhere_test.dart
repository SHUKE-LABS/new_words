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
import 'package:new_words/common/navigation/app_navigator.dart';
import 'package:new_words/dio_client.dart';
import 'package:new_words/entities/language.dart';
import 'package:new_words/features/auth/presentation/login_screen.dart';
import 'package:new_words/features/settings/presentation/settings_screen.dart';
import 'package:new_words/generated/app_localizations.dart';
import 'package:new_words/main.dart';
import 'package:new_words/providers/auth_provider.dart';
import 'package:new_words/providers/locale_provider.dart';
import 'package:new_words/providers/theme_mode_provider.dart';
import 'package:new_words/services/account_service_v2.dart';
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

/// Runs the real wrapper, provider, account service and interceptors; only the
/// network below them is replaced.
void main() {
  const rowTitle = 'Sign out on all devices';
  const failureText = 'Could not sign out on all devices.';

  late String firstToken;
  late String secondToken;
  late StubAdapter network;

  /// Answers the endpoint under test. Set by each test.
  late FutureOr<ResponseBody> Function(RequestOptions options) answer;

  setUpAll(() {
    dotenv.testLoad(fileInput: 'API_BASE_URL=https://test.example.com\n');
  });

  setUp(() async {
    await GetIt.I.reset();
    DioClient.resetForTest();
    firstToken = tokenExpiringIn(const Duration(days: 170));
    secondToken = tokenExpiringIn(const Duration(days: 175));
    SharedPreferences.setMockInitialValues({
      StorageKeys.accessToken: firstToken,
    });

    network = stubNetwork(
      (options) => switch (options.path) {
        ApiConstants.accountSignOutEverywhere => answer(options),
        ApiConstants.authLogin => apiSuccess({
          'token': secondToken,
          'userId': 123,
          'email': 'user@example.com',
        }),
        ApiConstants.userMyProfile => apiSuccess({
          'email': 'user@example.com',
          'createdAt': 0,
          'emailVerified': true,
        }),
        _ => apiSuccess(const <Object>[]),
      },
    );

    GetIt.I.registerSingleton<AppLoggerInterface>(MockAppLogger());
    GetIt.I.registerSingleton<SessionExpiryNotifier>(SessionExpiryNotifier());
    GetIt.I.registerSingleton<SettingsServiceV2>(_FakeSettingsService());
    GetIt.I.registerSingleton<TtsService>(_UnsupportedTtsService());
    GetIt.I.registerSingleton<AccountServiceV2>(
      AccountServiceV2(
        accountApi: AccountApiV2(),
        userSettingsService: UserSettingsServiceV2(
          userSettingsApi: UserSettingsApiV2(),
        ),
        tokenUtils: TokenUtils(),
        logger: MockAppLogger(),
      ),
    );
  });

  tearDown(() async {
    UserSession()
      ..id = null
      ..email = null
      ..token = null
      ..languageSetupCompleted = null;
    DioClient.resetForTest();
    await GetIt.I.reset();
  });

  int requestCount() => network.requestedPaths
      .where((path) => path == ApiConstants.accountSignOutEverywhere)
      .length;

  Future<String?> storedToken() async => (await SharedPreferences.getInstance())
      .getString(StorageKeys.accessToken);

  Future<AuthProvider> pumpApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(900, 1400);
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

  Future<void> openConfirmation(WidgetTester tester) async {
    await tester.tap(find.widgetWithText(ListTile, rowTitle));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.textContaining('including this one'), findsOneWidget);
  }

  Future<void> confirm(WidgetTester tester) async {
    await openConfirmation(tester);
    await tester.tap(find.widgetWithText(ElevatedButton, 'Logout'));
    await tester.pumpAndSettle();
  }

  Future<void> expectSignedOut(AuthProvider auth) async {
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(SettingsScreen), findsNothing);
    expect(find.byType(SnackBar), findsNothing);
    expect(auth.isAuthenticated, isFalse);
    expect(UserSession().token, isNull);
    expect(await storedToken(), isNull);
  }

  testWidgets('cancelling the confirmation makes no request', (tester) async {
    answer = (_) => fail('no request expected');
    final auth = await pumpApp(tester);

    await openConfirmation(tester);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);

    // Dismissing it by a tap outside counts as cancelling too.
    await openConfirmation(tester);
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);

    expect(requestCount(), 0);
    expect(auth.token, firstToken);
    expect(find.byType(SettingsScreen), findsOneWidget);
  });

  testWidgets('confirming calls the endpoint once and ends the session', (
    tester,
  ) async {
    final response = Completer<ResponseBody>();
    late RequestOptions request;
    answer = (options) {
      request = options;
      return response.future;
    };
    final auth = await pumpApp(tester);

    await confirm(tester);

    // A second tap while the request runs must not send another one.
    final row = find.widgetWithText(ListTile, rowTitle);
    expect(tester.widget<ListTile>(row).onTap, isNull);
    await tester.tap(row);
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);

    response.complete(jsonResponse({'successful': true}));
    await tester.pumpAndSettle();

    expect(requestCount(), 1);
    expect(request.method, 'POST');
    expect(request.headers['Authorization'], 'Bearer $firstToken');
    await expectSignedOut(auth);
  });

  testWidgets('success also closes a page opened in the meantime', (
    tester,
  ) async {
    final response = Completer<ResponseBody>();
    answer = (_) => response.future;
    final auth = await pumpApp(tester);

    await confirm(tester);
    unawaited(
      AppNavigator.key.currentState!.push(
        MaterialPageRoute<void>(
          builder: (_) => const Scaffold(body: Text('pushed')),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('pushed'), findsOneWidget);

    response.complete(jsonResponse({'successful': true}));
    await tester.pumpAndSettle();

    expect(find.text('pushed'), findsNothing);
    await expectSignedOut(auth);
  });

  final failures =
      <String, (FutureOr<ResponseBody> Function(RequestOptions), String)>{
        'a network error': (
          (options) => throw DioException.connectionError(
            requestOptions: options,
            reason: 'offline',
          ),
          'connection',
        ),
        'a server error': (
          (_) => jsonResponse({'successful': false}, status: 500),
          'server',
        ),
      };
  for (final MapEntry(key: name, value: (respond, reason))
      in failures.entries) {
    testWidgets('$name keeps the user signed in and shows a message', (
      tester,
    ) async {
      answer = respond;
      final auth = await pumpApp(tester);

      await confirm(tester);

      expect(requestCount(), 1);
      expect(find.byType(SettingsScreen), findsOneWidget);
      final message = tester.widget<Text>(
        find.descendant(of: find.byType(SnackBar), matching: find.byType(Text)),
      );
      expect(message.data, startsWith(failureText));
      expect(message.data!.toLowerCase(), contains(reason));
      expect(auth.token, firstToken);
      expect(await storedToken(), firstToken);

      // The row works again for another try.
      expect(
        tester.widget<ListTile>(find.widgetWithText(ListTile, rowTitle)).onTap,
        isNotNull,
      );
    });
  }

  testWidgets('a 401 ends in the sign-in screen, not in an error', (
    tester,
  ) async {
    answer = (_) => jsonResponse({'successful': false}, status: 401);
    final auth = await pumpApp(tester);

    await confirm(tester);

    expect(requestCount(), 1);
    await expectSignedOut(auth);
  });

  for (final (name, status) in [('success', 200), ('401', 401)]) {
    testWidgets('a late $name leaves a newer session alone', (tester) async {
      final response = Completer<ResponseBody>();
      answer = (_) => response.future;
      final auth = await pumpApp(tester);

      await confirm(tester);
      await auth.logout();
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);
      final login = auth.login('user@example.com', 'password');
      await tester.pumpAndSettle();
      expect(await login, isTrue);
      expect(auth.token, secondToken);

      response.complete(
        jsonResponse({'successful': status == 200}, status: status),
      );
      await tester.pumpAndSettle();

      expect(auth.token, secondToken);
      expect(await storedToken(), secondToken);
      expect(find.byType(SettingsScreen), findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);
    });
  }

  test('the texts are translated for every supported locale', () {
    final english = lookupAppLocalizations(const Locale('en'));
    for (final locale in AppLocalizations.supportedLocales) {
      if (locale.languageCode == 'en') continue;
      final l10n = lookupAppLocalizations(locale);
      expect(l10n.signOutEverywhere, isNot(english.signOutEverywhere));
      expect(
        l10n.signOutEverywhereMessage,
        isNot(english.signOutEverywhereMessage),
      );
      expect(
        l10n.signOutEverywhereFailed,
        isNot(english.signOutEverywhereFailed),
      );
    }
  });
}
