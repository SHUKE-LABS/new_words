import 'dart:async';
import 'dart:typed_data';

import 'package:dart_jsonwebtoken/dart_jsonwebtoken.dart';
import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:new_words/apis/account_api_v2.dart';
import 'package:new_words/apis/user_settings_api_v2.dart';
import 'package:new_words/common/constants/constants.dart';
import 'package:new_words/dio_client.dart';
import 'package:new_words/providers/auth_provider.dart';
import 'package:new_words/services/account_service_v2.dart';
import 'package:new_words/services/session_expiry_notifier.dart';
import 'package:new_words/services/user_settings_service_v2.dart';
import 'package:new_words/user_session.dart';
import 'package:new_words/utils/app_logger_interface.dart';
import 'package:new_words/utils/token_utils.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../mocks/mock_app_logger.dart';

typedef _Respond = ResponseBody Function(RequestOptions options);

/// Replaces the network below the real interceptor chain.
class _StubAdapter implements HttpClientAdapter {
  _StubAdapter(this._respond);

  final _Respond _respond;
  final List<String> requestedPaths = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requestedPaths.add(options.path);
    return _respond(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _status(int code) => ResponseBody.fromString(
  '{}',
  code,
  headers: {
    Headers.contentTypeHeader: [Headers.jsonContentType],
  },
);

Never _offline(RequestOptions options) =>
    throw DioException.connectionError(
      requestOptions: options,
      reason: 'offline',
    );

String _tokenExpiringIn(Duration duration) => JWT({
  'http://schemas.xmlsoap.org/ws/2005/05/identity/claims/nameidentifier': '123',
}).sign(SecretKey('test-secret'), expiresIn: duration);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AuthProvider startup with a stored token', () {
    late SessionExpiryNotifier notifier;

    setUp(() async {
      dotenv.testLoad(fileInput: 'API_BASE_URL=https://test.example.com');
      httpLogGateOverride = false;
      DioClient.resetForTest();
      await GetIt.I.reset();

      final logger = MockAppLogger();
      notifier = SessionExpiryNotifier(logger: logger);
      GetIt.I.registerSingleton<AppLoggerInterface>(logger);
      GetIt.I.registerSingleton<SessionExpiryNotifier>(notifier);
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

    tearDown(() async {
      httpLogGateOverride = null;
      DioClient.resetForTest();
      await GetIt.I.reset();
      UserSession()
        ..id = null
        ..email = null
        ..token = null
        ..nativeLanguage = null
        ..currentLearningLanguage = null
        ..languageSetupCompleted = null
        ..userSettings = null;
    });

    _StubAdapter stubNetwork(_Respond respond) {
      final adapter = _StubAdapter(respond);
      DioClient.getInstance().httpClientAdapter = adapter;
      return adapter;
    }

    /// Starts the provider and waits for [done], which defaults to the end of
    /// `initAuth` (the constructor starts it without exposing its future).
    Future<AuthProvider> start(
      String token, {
      bool Function(AuthProvider provider)? done,
    }) async {
      SharedPreferences.setMockInitialValues({
        StorageKeys.accessToken: token,
        StorageKeys.baseUrl: 'https://test.example.com',
      });

      final provider = AuthProvider();
      final isDone = done ?? (AuthProvider p) => p.isInitialized;
      final completer = Completer<void>();
      void check() {
        if (!completer.isCompleted && isDone(provider)) completer.complete();
      }

      provider.addListener(check);
      check();
      await completer.future.timeout(const Duration(seconds: 10));
      provider.removeListener(check);
      return provider;
    }

    Future<String?> storedToken() async =>
        (await SharedPreferences.getInstance()).getString(
          StorageKeys.accessToken,
        );

    final failures = <String, _Respond>{
      'offline': _offline,
      'timeout':
          (options) =>
              throw DioException.receiveTimeout(
                timeout: const Duration(seconds: 60),
                requestOptions: options,
              ),
      '503': (_) => _status(503),
    };

    failures.forEach((name, respond) {
      test('stays signed in when the settings request fails: $name', () async {
        final token = _tokenExpiringIn(const Duration(days: 1));
        final adapter = stubNetwork(respond);

        final provider = await start(token);

        expect(adapter.requestedPaths, [endsWith('/settings/getAll')]);
        expect(provider.isAuthenticated, isTrue);
        expect(provider.error, isNull);
        expect(await storedToken(), token);
        expect(UserSession().token, token);
      });
    });

    test('stays signed in when a near-expiry token cannot be refreshed '
        'offline', () async {
      final token = _tokenExpiringIn(const Duration(minutes: 2));
      final adapter = stubNetwork(_offline);

      final provider = await start(token);

      expect(adapter.requestedPaths, [
        endsWith(ApiConstants.accountRefreshToken),
      ]);
      expect(provider.isAuthenticated, isTrue);
      expect(provider.error, isNull);
      expect(await storedToken(), token);
      expect(UserSession().token, token);
    });

    test('signs out when the settings request returns 401', () async {
      stubNetwork((_) => _status(401));

      // The interceptor does not wait for the sign-out it starts, so wait for
      // both it and initAuth.
      final provider = await start(
        _tokenExpiringIn(const Duration(days: 1)),
        done: (p) => p.isInitialized && !p.isAuthenticated,
      );
      await pumpEventQueue();

      expect(notifier.isHandling, isFalse);
      expect(provider.isAuthenticated, isFalse);
      expect(await storedToken(), isNull);
      expect(UserSession().token, isNull);
    });
  });
}
