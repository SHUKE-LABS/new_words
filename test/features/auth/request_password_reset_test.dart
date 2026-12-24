import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dart_jsonwebtoken/dart_jsonwebtoken.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:new_words/apis/account_api_v2.dart';
import 'package:new_words/apis/user_settings_api_v2.dart';
import 'package:new_words/common/constants/constants.dart';
import 'package:new_words/dio_client.dart';
import 'package:new_words/features/auth/presentation/login_screen.dart';
import 'package:new_words/features/auth/presentation/request_password_reset_screen.dart';
import 'package:new_words/generated/app_localizations.dart';
import 'package:new_words/services/account_service_v2.dart';
import 'package:new_words/services/user_settings_service_v2.dart';
import 'package:new_words/theme/new_words_theme.dart';
import 'package:new_words/utils/app_logger_interface.dart';
import 'package:new_words/utils/token_utils.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../mocks/mock_app_logger.dart';

/// Records what would go over the wire and answers from [replies] in order.
class _RecordingAdapter implements HttpClientAdapter {
  final List<RequestOptions> requests = [];
  final List<Future<ResponseBody>> replies = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    requests.add(options);
    return replies.removeAt(0);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _json(Map<String, dynamic> body, {int statusCode = 200}) =>
    ResponseBody.fromString(
      jsonEncode(body),
      statusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );

const _requestedText =
    'If this address has an account, a password reset email is on its way. '
    'The link in it works for 1 hour.';
const _failedText = 'Could not send the request. Please try again.';

/// Runs the real login page, account service, API class and Dio interceptors.
void main() {
  late _RecordingAdapter adapter;

  setUpAll(() {
    dotenv.testLoad(fileInput: 'API_BASE_URL=https://test.example.com');
  });

  setUp(() async {
    await GetIt.I.reset();
    // A valid stored token: a request that is not marked anonymous would get
    // an Authorization header from AuthInterceptor.
    SharedPreferences.setMockInitialValues({
      StorageKeys.accessToken: JWT({
        'sub': '1',
      }).sign(SecretKey('test-key'), expiresIn: const Duration(days: 1)),
    });
    final logger = MockAppLogger();
    GetIt.I.registerSingleton<AppLoggerInterface>(logger);

    adapter = _RecordingAdapter();
    DioClient.resetForTest();
    final dio = DioClient.getInstance()..httpClientAdapter = adapter;
    GetIt.I.registerSingleton<AccountServiceV2>(
      AccountServiceV2(
        accountApi: AccountApiV2(dio),
        userSettingsService: UserSettingsServiceV2(
          userSettingsApi: UserSettingsApiV2(dio),
          logger: logger,
        ),
        tokenUtils: TokenUtils(),
        logger: logger,
      ),
    );
  });

  tearDown(() async {
    DioClient.resetForTest();
    await GetIt.I.reset();
  });

  Future<void> pumpLogin(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
  }) async {
    tester.view.physicalSize = const Size(900, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: newWordsTheme(),
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const LoginScreen(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> openReset(
    WidgetTester tester, {
    String email = '',
    String password = '',
    String link = 'Forgot password?',
  }) async {
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), email);
    await tester.enterText(fields.at(1), password);
    await tester.tap(find.text(link));
    await tester.pumpAndSettle();
    expect(find.byType(RequestPasswordResetScreen), findsOneWidget);
  }

  final sendButton = find.widgetWithText(ElevatedButton, 'Send reset email');

  String textIn(WidgetTester tester, Finder field) =>
      tester.widget<TextFormField>(field).controller!.text;

  testWidgets('opens with the email typed on the login page', (tester) async {
    await pumpLogin(tester);
    await openReset(tester, email: 'person@example.com');

    expect(textIn(tester, find.byType(TextFormField)), 'person@example.com');
    expect(adapter.requests, isEmpty);
  });

  testWidgets('an empty or invalid email shows a message and sends nothing', (
    tester,
  ) async {
    await pumpLogin(tester);
    await openReset(tester);

    for (final (email, message) in [
      ('', 'Please enter your email'),
      ('   ', 'Please enter your email'),
      ('person', 'Please enter a valid email'),
      ('person@example', 'Please enter a valid email'),
    ]) {
      await tester.enterText(find.byType(TextFormField), email);
      await tester.tap(sendButton);
      await tester.pumpAndSettle();
      expect(find.text(message), findsOneWidget, reason: 'email "$email"');
    }
    expect(adapter.requests, isEmpty);
  });

  testWidgets('a double tap sends one anonymous request with the trimmed '
      'address, then shows the neutral text', (tester) async {
    final reply = Completer<ResponseBody>();
    adapter.replies.add(reply.future);
    await pumpLogin(tester);
    await openReset(tester, email: '  person@example.com ');

    await tester.tap(sendButton);
    await tester.tap(sendButton);
    await tester.pump();
    // The keyboard action is a second way to submit while one is running.
    await tester.showKeyboard(find.byType(TextFormField));
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text(_requestedText), findsNothing);

    reply.complete(_json({'successful': true}));
    await tester.pumpAndSettle();

    final request = adapter.requests.single;
    expect(request.method, 'POST');
    expect(request.uri.path, '/Account/RequestPasswordReset');
    expect(request.data, {'email': 'person@example.com'});
    expect(
      request.headers.keys.map((name) => name.toLowerCase()),
      isNot(contains('authorization')),
    );
    expect(find.text(_requestedText), findsOneWidget);
    expect(find.byType(TextFormField), findsNothing);
  });

  testWidgets('shows the neutral text in Chinese', (tester) async {
    adapter.replies.add(Future.value(_json({'successful': true})));
    await pumpLogin(tester, locale: const Locale('zh'));
    await openReset(tester, email: 'person@example.com', link: '忘记密码？');

    await tester.tap(find.widgetWithText(ElevatedButton, '发送重置邮件'));
    await tester.pumpAndSettle();

    expect(
      find.text('如果该邮箱已注册账号，密码重置邮件正在发送途中。邮件中的链接 1 小时内有效。'),
      findsOneWidget,
    );
  });

  for (final (name, failure) in [
    ('a server error', () => _json({}, statusCode: 500)),
    (
      'an unsuccessful envelope',
      () => _json({'successful': false, 'message': 'nope'}),
    ),
  ]) {
    testWidgets('$name keeps the email and can be sent again', (tester) async {
      adapter.replies.add(Future.value(failure()));
      await pumpLogin(tester);
      await openReset(tester, email: 'person@example.com');

      await tester.tap(sendButton);
      await tester.pumpAndSettle();

      expect(find.text(_failedText), findsOneWidget);
      expect(find.text(_requestedText), findsNothing);
      expect(textIn(tester, find.byType(TextFormField)), 'person@example.com');

      adapter.replies.add(Future.value(_json({'successful': true})));
      await tester.tap(sendButton);
      await tester.pumpAndSettle();

      expect(adapter.requests, hasLength(2));
      expect(adapter.requests.last.data, {'email': 'person@example.com'});
      expect(find.text(_requestedText), findsOneWidget);
      expect(find.text(_failedText), findsNothing);
    });
  }

  testWidgets('going back keeps the email and password on the login page', (
    tester,
  ) async {
    await pumpLogin(tester);
    await openReset(tester, email: 'person@example.com', password: 'secret');
    await tester.enterText(find.byType(TextFormField), 'other@example.com');

    await tester.pageBack();
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    expect(textIn(tester, fields.at(0)), 'person@example.com');
    expect(textIn(tester, fields.at(1)), 'secret');
  });
}
