import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:new_words/apis/account_api_v2.dart';
import 'package:new_words/services/account_service_v2.dart';
import 'package:new_words/services/user_settings_service_v2.dart';
import 'package:new_words/utils/token_utils.dart';
import 'package:new_words/common/foundation/foundation.dart';
import '../mocks/mock_app_logger.dart';
import 'package:new_words/common/constants/constants.dart';
import 'package:new_words/entities/user.dart';
import 'package:new_words/user_session.dart';

@GenerateMocks([AccountApiV2, UserSettingsServiceV2, TokenUtils])
import 'account_service_v2_test.mocks.dart';

void main() {
  group('AccountServiceV2', () {
    late AccountServiceV2 service;
    late MockAccountApiV2 mockApi;
    late MockUserSettingsServiceV2 mockUserSettingsService;
    late MockTokenUtils mockTokenUtils;
    late MockAppLogger mockLogger;
    late DateTime now;

    setUpAll(() async {
      // Initialize dotenv for tests with mock values
      dotenv.testLoad(
        fileInput: '''
API_BASE_URL=https://test.example.com
''',
      );
    });

    setUp(() {
      mockApi = MockAccountApiV2();
      mockUserSettingsService = MockUserSettingsServiceV2();
      mockTokenUtils = MockTokenUtils();
      mockLogger = MockAppLogger();
      now = DateTime(2026, 1, 1);
      service = AccountServiceV2(
        accountApi: mockApi,
        userSettingsService: mockUserSettingsService,
        tokenUtils: mockTokenUtils,
        logger: mockLogger,
        clock: () => now,
      );

      // Setup SharedPreferences mock
      SharedPreferences.setMockInitialValues({});
    });

    tearDown(() {
      // Clear UserSession after each test
      UserSession().id = null;
      UserSession().email = null;
      UserSession().token = null;
      UserSession().nativeLanguage = null;
      UserSession().currentLearningLanguage = null;
      UserSession().languageSetupCompleted = null;
      UserSession().userSettings = null;
    });

    group('login', () {
      test('successfully logs in user', () async {
        final email = 'test@example.com';
        final password = 'Test123!';
        final responseData = {
          'token': 'mock-jwt-token',
          'userId': 1,
          'email': email,
          'nativeLanguage': 'en',
          'currentLearningLanguage': 'zh',
          'languageSetupCompleted': true,
        };

        final apiResponse = ApiResponseV2<Map<String, dynamic>>.success(
          responseData,
          statusCode: 200,
        );

        when(
          mockApi.login(email, password),
        ).thenAnswer((_) async => apiResponse);
        when(mockUserSettingsService.getAll()).thenAnswer((_) async => []);

        await service.login(email, password);

        // Verify API was called
        verify(mockApi.login(email, password)).called(1);

        // Verify UserSession was populated
        expect(UserSession().id, equals(1));
        expect(UserSession().email, equals(email));
        expect(UserSession().token, equals('mock-jwt-token'));
        expect(UserSession().nativeLanguage, equals('en'));
        expect(UserSession().currentLearningLanguage, equals('zh'));
        expect(UserSession().languageSetupCompleted, isTrue);

        // Verify SharedPreferences was updated
        final prefs = await SharedPreferences.getInstance();
        expect(
          prefs.getString(StorageKeys.accessToken),
          equals('mock-jwt-token'),
        );
        expect(prefs.getString(StorageKeys.userEmail), equals(email));
      });

      test('throws exception for API error', () async {
        final apiResponse = ApiResponseV2<Map<String, dynamic>>.error(
          'Invalid credentials',
          statusCode: 401,
          errorCode: 1001,
        );

        when(mockApi.login(any, any)).thenAnswer((_) async => apiResponse);

        expect(
          () => service.login('test@example.com', 'wrongpass'),
          throwsA(isA<AuthenticationException>()),
        );

        verifyNever(mockUserSettingsService.getAll());
      });

      test('handles missing token in response', () async {
        final responseData = {
          'userId': 1,
          'email': 'test@example.com',
          // Missing token
        };

        final apiResponse = ApiResponseV2<Map<String, dynamic>>.success(
          responseData,
          statusCode: 200,
        );

        when(mockApi.login(any, any)).thenAnswer((_) async => apiResponse);

        expect(
          () => service.login('test@example.com', 'password'),
          throwsA(isA<DataException>()),
        );
      });

      test('legacy login clears a previous account completion state', () async {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool(StorageKeys.userLanguageSetupCompleted, false);

        final apiResponse = ApiResponseV2<Map<String, dynamic>>.success({
          'token': 'legacy-session-token',
          'userId': 3,
          'email': 'legacy@example.com',
          'nativeLanguage': 'en',
          'currentLearningLanguage': 'en',
        }, statusCode: 200);
        when(
          mockApi.login('legacy@example.com', 'Legacy123!'),
        ).thenAnswer((_) async => apiResponse);
        when(mockUserSettingsService.getAll()).thenAnswer((_) async => []);

        await service.login('legacy@example.com', 'Legacy123!');

        expect(UserSession().languageSetupCompleted, isNull);
        expect(prefs.getBool(StorageKeys.userLanguageSetupCompleted), isNull);
      });
    });

    group('register', () {
      test('successfully registers user', () async {
        final email = 'newuser@example.com';
        final password = 'NewUser123!';
        final nativeLanguage = 'en';
        final learningLanguage = 'zh';
        final responseData = {
          'token': 'mock-jwt-token',
          'userId': 2,
          'email': email,
          'nativeLanguage': nativeLanguage,
          'currentLearningLanguage': learningLanguage,
          'languageSetupCompleted': true,
        };

        final apiResponse = ApiResponseV2<Map<String, dynamic>>.success(
          responseData,
          statusCode: 200,
        );

        when(
          mockApi.register(email, password, nativeLanguage, learningLanguage),
        ).thenAnswer((_) async => apiResponse);
        when(mockUserSettingsService.getAll()).thenAnswer((_) async => []);

        await service.register(
          email,
          password,
          nativeLanguage,
          learningLanguage,
        );

        verify(
          mockApi.register(email, password, nativeLanguage, learningLanguage),
        ).called(1);

        expect(UserSession().id, equals(2));
        expect(UserSession().email, equals(email));
        expect(UserSession().nativeLanguage, equals(nativeLanguage));
        expect(UserSession().currentLearningLanguage, equals(learningLanguage));
        expect(UserSession().languageSetupCompleted, isTrue);
      });

      test('throws exception for registration error', () async {
        final apiResponse = ApiResponseV2<Map<String, dynamic>>.error(
          'Email already exists',
          statusCode: 400,
          errorCode: 1002,
        );

        when(
          mockApi.register(any, any, any, any),
        ).thenAnswer((_) async => apiResponse);

        expect(
          () =>
              service.register('existing@example.com', 'password', 'en', 'zh'),
          throwsA(isA<ApiBusinessException>()),
        );
      });
    });

    group('googleLogin', () {
      test('stores the regular NewWords session after Google login', () async {
        final apiResponse = ApiResponseV2<Map<String, dynamic>>.success({
          'token': 'google-session-token',
          'userId': 9,
          'email': 'google@example.com',
          'nativeLanguage': 'en',
          'currentLearningLanguage': 'zh',
          'languageSetupCompleted': false,
        }, statusCode: 200);

        when(
          mockApi.googleLogin(
            'google-id-token',
            nativeLanguage: 'en',
            learningLanguage: 'zh',
          ),
        ).thenAnswer((_) async => apiResponse);
        when(mockUserSettingsService.getAll()).thenAnswer((_) async => []);

        await service.googleLogin(
          'google-id-token',
          nativeLanguage: 'en',
          learningLanguage: 'zh',
        );

        verify(
          mockApi.googleLogin(
            'google-id-token',
            nativeLanguage: 'en',
            learningLanguage: 'zh',
          ),
        ).called(1);
        expect(UserSession().token, 'google-session-token');
        expect(UserSession().email, 'google@example.com');
        expect(UserSession().languageSetupCompleted, isFalse);
      });

      test(
        'preserves the server business message for an invalid token',
        () async {
          const message = 'Invalid or expired sign-in ID token';
          when(mockApi.googleLogin('google-id-token')).thenAnswer(
            (_) async => ApiResponseV2<Map<String, dynamic>>.error(
              message,
              statusCode: 200,
            ),
          );

          await expectLater(
            service.googleLogin('google-id-token'),
            throwsA(
              isA<ApiBusinessException>().having(
                (error) => error.message,
                'message',
                message,
              ),
            ),
          );
        },
      );
    });

    group('appleLogin', () {
      test('stores the regular NewWords session after Apple login', () async {
        final apiResponse = ApiResponseV2<Map<String, dynamic>>.success({
          'token': 'apple-session-token',
          'userId': 10,
          'email': 'apple@example.com',
          'nativeLanguage': 'en',
          'currentLearningLanguage': 'zh',
          'languageSetupCompleted': false,
        }, statusCode: 200);

        when(
          mockApi.appleLogin('apple-id-token', 'apple-authorization-code'),
        ).thenAnswer((_) async => apiResponse);
        when(mockUserSettingsService.getAll()).thenAnswer((_) async => []);

        await service.appleLogin('apple-id-token', 'apple-authorization-code');

        verify(
          mockApi.appleLogin('apple-id-token', 'apple-authorization-code'),
        ).called(1);
        expect(UserSession().token, 'apple-session-token');
        expect(UserSession().email, 'apple@example.com');
        expect(UserSession().languageSetupCompleted, isFalse);
      });

      test(
        'preserves the server business message for an invalid token',
        () async {
          const message = 'Invalid or expired sign-in ID token';
          when(
            mockApi.appleLogin('apple-id-token', 'apple-authorization-code'),
          ).thenAnswer(
            (_) async => ApiResponseV2<Map<String, dynamic>>.error(
              message,
              statusCode: 200,
            ),
          );

          await expectLater(
            service.appleLogin('apple-id-token', 'apple-authorization-code'),
            throwsA(
              isA<ApiBusinessException>().having(
                (error) => error.message,
                'message',
                message,
              ),
            ),
          );
        },
      );
    });

    group('logout', () {
      test('successfully logs out user', () async {
        // Setup initial session
        UserSession().id = 1;
        UserSession().email = 'test@example.com';
        UserSession().token = 'some-token';
        UserSession().languageSetupCompleted = true;

        await service.logout();

        // Verify session was cleared
        expect(UserSession().id, isNull);
        expect(UserSession().email, isNull);
        expect(UserSession().token, isNull);
        expect(UserSession().languageSetupCompleted, isNull);

        // Verify SharedPreferences was cleared
        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getString(StorageKeys.accessToken), isNull);
        expect(prefs.getString(StorageKeys.userEmail), isNull);
      });
    });

    group('getMyProfile', () {
      test('successfully gets user information', () async {
        final user = User(
          email: 'user@example.com',
          gravatar: 'gravatar-url',
          createdAt: 1704067200,
          nativeLanguage: 'en',
          currentLearningLanguage: 'zh',
          languageSetupCompleted: true,
        );

        final apiResponse = ApiResponseV2<User>.success(user, statusCode: 200);

        when(mockApi.getMyProfile()).thenAnswer((_) async => apiResponse);

        final result = await service.getMyProfile();

        expect(result.email, equals('user@example.com'));
        expect(result.nativeLanguage, equals('en'));
        expect(result.languageSetupCompleted, isTrue);
        verify(mockApi.getMyProfile()).called(1);
      });

      test('throws exception for API error', () async {
        final apiResponse = ApiResponseV2<User>.error(
          'Unauthorized',
          statusCode: 401,
        );

        when(mockApi.getMyProfile()).thenAnswer((_) async => apiResponse);

        expect(
          () => service.getMyProfile(),
          throwsA(isA<AuthenticationException>()),
        );
      });
    });

    group('sendVerificationEmail', () {
      test('sends the link through the account API', () async {
        when(mockApi.sendVerificationEmail()).thenAnswer(
          (_) async => ApiResponseV2<void>.success(null, statusCode: 200),
        );

        await service.sendVerificationEmail();

        verify(mockApi.sendVerificationEmail()).called(1);
      });

      test('preserves a verification error message', () async {
        const message = 'Verification mail provider unavailable';
        when(mockApi.sendVerificationEmail()).thenAnswer(
          (_) async => ApiResponseV2<void>.error(message, statusCode: 200),
        );

        await expectLater(
          service.sendVerificationEmail(),
          throwsA(
            isA<ApiBusinessException>().having(
              (error) => error.message,
              'message',
              message,
            ),
          ),
        );
      });
    });

    group('signOutEverywhere', () {
      test('calls the account API', () async {
        when(mockApi.signOutEverywhere()).thenAnswer(
          (_) async => ApiResponseV2<void>.success(null, statusCode: 200),
        );

        await service.signOutEverywhere();

        verify(mockApi.signOutEverywhere()).called(1);
      });

      test('throws when the API reports a failure', () async {
        when(mockApi.signOutEverywhere()).thenAnswer(
          (_) async => ApiResponseV2<void>.error('nope', statusCode: 200),
        );

        await expectLater(
          service.signOutEverywhere(),
          throwsA(isA<ApiBusinessException>()),
        );
      });
    });

    group('requestPasswordReset', () {
      test('asks the account API for the mail', () async {
        when(mockApi.requestPasswordReset(any)).thenAnswer(
          (_) async => ApiResponseV2<void>.success(null, statusCode: 200),
        );

        await service.requestPasswordReset('test@example.com');

        verify(mockApi.requestPasswordReset('test@example.com')).called(1);
      });

      test('throws when the API reports a failure', () async {
        when(mockApi.requestPasswordReset(any)).thenAnswer(
          (_) async => ApiResponseV2<void>.error('nope', statusCode: 200),
        );

        await expectLater(
          service.requestPasswordReset('test@example.com'),
          throwsA(isA<ApiBusinessException>()),
        );
      });
    });

    group('changePassword', () {
      test('successfully changes password', () async {
        final apiResponse = ApiResponseV2<void>.success(null, statusCode: 200);

        when(
          mockApi.changePassword(any, any),
        ).thenAnswer((_) async => apiResponse);

        await service.changePassword('currentPass123!', 'newPass123!');

        verify(
          mockApi.changePassword('currentPass123!', 'newPass123!'),
        ).called(1);
      });

      test('throws exception for invalid current password', () async {
        final apiResponse = ApiResponseV2<void>.error(
          'Current password is incorrect',
          statusCode: 400,
          errorCode: 1003,
        );

        when(
          mockApi.changePassword(any, any),
        ).thenAnswer((_) async => apiResponse);

        expect(
          () => service.changePassword('wrongPass', 'newPass123!'),
          throwsA(isA<ApiBusinessException>()),
        );
      });
    });

    group('updateUserLanguages', () {
      test('successfully updates languages', () async {
        final apiResponse = ApiResponseV2<void>.success(null, statusCode: 200);

        when(
          mockApi.updateLanguages(any, any),
        ).thenAnswer((_) async => apiResponse);

        await service.updateUserLanguages('en', 'fr');

        verify(mockApi.updateLanguages('en', 'fr')).called(1);

        // Verify UserSession was updated
        expect(UserSession().nativeLanguage, equals('en'));
        expect(UserSession().currentLearningLanguage, equals('fr'));

        // Verify SharedPreferences was updated
        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getString(StorageKeys.userNativeLanguage), equals('en'));
        expect(prefs.getString(StorageKeys.userLearningLanguage), equals('fr'));
        expect(UserSession().languageSetupCompleted, isTrue);
        expect(prefs.getBool(StorageKeys.userLanguageSetupCompleted), isTrue);
      });

      test('same-language update marks setup complete', () async {
        when(mockApi.updateLanguages(any, any)).thenAnswer(
          (_) async => ApiResponseV2<void>.success(null, statusCode: 200),
        );

        await service.updateUserLanguages('en', 'en');

        verify(mockApi.updateLanguages('en', 'en')).called(1);
        expect(UserSession().nativeLanguage, 'en');
        expect(UserSession().currentLearningLanguage, 'en');
        expect(UserSession().languageSetupCompleted, isTrue);
      });

      test('throws exception for API error', () async {
        final apiResponse = ApiResponseV2<void>.error(
          'Invalid language code',
          statusCode: 400,
        );

        when(
          mockApi.updateLanguages(any, any),
        ).thenAnswer((_) async => apiResponse);
        UserSession().languageSetupCompleted = false;
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool(StorageKeys.userLanguageSetupCompleted, false);

        expect(
          () => service.updateUserLanguages('invalid', 'fr'),
          throwsA(isA<ApiBusinessException>()),
        );

        // Verify UserSession was not updated on error
        expect(UserSession().nativeLanguage, isNull);
        expect(UserSession().currentLearningLanguage, isNull);
        expect(UserSession().languageSetupCompleted, isFalse);
        expect(prefs.getBool(StorageKeys.userLanguageSetupCompleted), isFalse);
      });
    });

    group('deleteAccount', () {
      test('passes the deletion password to the API', () async {
        UserSession().token = 'session-token';
        when(mockApi.deleteAccount(password: 'correct-password')).thenAnswer(
          (_) async => ApiResponseV2<void>.success(null, statusCode: 200),
        );

        await service.deleteAccount(password: 'correct-password');

        verify(mockApi.deleteAccount(password: 'correct-password')).called(1);
        expect(UserSession().token, isNull);
      });
    });

    group('token management', () {
      test('getToken returns stored token', () async {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(StorageKeys.accessToken, 'stored-token');

        when(
          mockTokenUtils.getTokenRemainingTime('stored-token'),
        ).thenAnswer((_) async => const Duration(days: 91));

        final token = await service.getToken();

        expect(token, equals('stored-token'));
      });

      test('getToken refreshes token when close to expiry', () async {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(StorageKeys.accessToken, 'old-token');

        when(mockTokenUtils.getTokenRemainingTime('old-token')).thenAnswer(
          (_) async => const Duration(minutes: 3),
        ); // Less than 5 minutes

        final refreshResponse = ApiResponseV2<Map<String, dynamic>>.success({
          'token': 'new-token',
        }, statusCode: 200);

        // Stubbed on the exact stored token: an implementation that forwards a
        // different or empty token gets no stub and fails instead of passing.
        when(
          mockApi.refreshToken('old-token'),
        ).thenAnswer((_) async => refreshResponse);

        final token = await service.getToken();

        expect(token, equals('new-token'));
        verify(mockApi.refreshToken('old-token')).called(1);
      });

      test('getToken shares one refresh with concurrent callers', () async {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(StorageKeys.accessToken, 'old-token');

        when(
          mockTokenUtils.getTokenRemainingTime('old-token'),
        ).thenAnswer((_) async => const Duration(minutes: 3));

        final refreshGate = Completer<ApiResponseV2<Map<String, dynamic>>>();
        final refreshStarted = Completer<void>();
        when(mockApi.refreshToken('old-token')).thenAnswer((_) {
          if (!refreshStarted.isCompleted) {
            refreshStarted.complete();
          }
          return refreshGate.future;
        });

        final callers = [
          service.getToken(),
          service.getToken(),
          service.getToken(),
        ];
        await refreshStarted.future;
        verify(mockApi.refreshToken('old-token')).called(1);

        refreshGate.complete(
          ApiResponseV2<Map<String, dynamic>>.success({
            'token': 'new-token',
          }, statusCode: 200),
        );

        expect(
          await Future.wait(callers),
          equals(['new-token', 'new-token', 'new-token']),
        );
      });

      test(
        'a failed shared refresh reaches every waiter and allows a retry',
        () async {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString(StorageKeys.accessToken, 'old-token');

          when(
            mockTokenUtils.getTokenRemainingTime('old-token'),
          ).thenAnswer((_) async => const Duration(minutes: 3));

          final refreshGate = Completer<ApiResponseV2<Map<String, dynamic>>>();
          final refreshStarted = Completer<void>();
          final retryResponse = ApiResponseV2<Map<String, dynamic>>.success({
            'token': 'retry-token',
          }, statusCode: 200);
          when(mockApi.refreshToken('old-token')).thenAnswer((_) {
            if (!refreshGate.isCompleted) {
              if (!refreshStarted.isCompleted) {
                refreshStarted.complete();
              }
              return refreshGate.future;
            }
            return Future.value(retryResponse);
          });

          final firstCall = service.getToken();
          final secondCall = service.getToken();
          await refreshStarted.future;
          verify(mockApi.refreshToken('old-token')).called(1);

          refreshGate.complete(
            ApiResponseV2<Map<String, dynamic>>.error(
              'Refresh rejected',
              statusCode: 401,
            ),
          );

          await expectLater(firstCall, throwsA(isA<AuthenticationException>()));
          await expectLater(
            secondCall,
            throwsA(isA<AuthenticationException>()),
          );

          expect(await service.getToken(), equals('retry-token'));
          verify(mockApi.refreshToken('old-token')).called(1);
        },
      );

      test('getToken does not refresh a token far from expiry', () async {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(StorageKeys.accessToken, 'fresh-token');

        when(
          mockTokenUtils.getTokenRemainingTime('fresh-token'),
        ).thenAnswer((_) async => const Duration(days: 91));

        final token = await service.getToken();

        expect(token, equals('fresh-token'));
        verifyNever(mockApi.refreshToken(any));
      });

      test(
        'getToken throws instead of returning the stale token when the refresh '
        'API fails',
        () async {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString(StorageKeys.accessToken, 'old-token');

          when(
            mockTokenUtils.getTokenRemainingTime('old-token'),
          ).thenAnswer((_) async => const Duration(minutes: 3));

          when(mockApi.refreshToken('old-token')).thenAnswer(
            (_) async => ApiResponseV2<Map<String, dynamic>>.error(
              'Refresh rejected',
              statusCode: 401,
            ),
          );

          // Throwing is the assertion: a returned value here would mean the
          // stale 'old-token' leaked out as a successful result.
          await expectLater(
            service.getToken(),
            throwsA(
              isA<AuthenticationException>().having(
                (e) => e.cause,
                'cause',
                isA<ServiceException>(),
              ),
            ),
          );

          // The stored token is left alone so a later attempt can retry.
          expect(prefs.getString(StorageKeys.accessToken), equals('old-token'));
        },
      );

      test(
        'getToken preserves a transport failure as the AuthenticationException '
        'cause',
        () async {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString(StorageKeys.accessToken, 'old-token');

          when(
            mockTokenUtils.getTokenRemainingTime('old-token'),
          ).thenAnswer((_) async => const Duration(minutes: 3));

          const transportFailure = NetworkException('connection refused');
          when(mockApi.refreshToken('old-token')).thenThrow(transportFailure);

          await expectLater(
            service.getToken(),
            throwsA(
              isA<AuthenticationException>().having(
                (e) => e.cause,
                'cause',
                same(transportFailure),
              ),
            ),
          );
        },
      );

      test(
        'getToken throws when the refresh response carries no new token',
        () async {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString(StorageKeys.accessToken, 'old-token');

          when(
            mockTokenUtils.getTokenRemainingTime('old-token'),
          ).thenAnswer((_) async => const Duration(minutes: 3));

          when(mockApi.refreshToken('old-token')).thenAnswer(
            (_) async => ApiResponseV2<Map<String, dynamic>>.success(
              <String, dynamic>{},
              statusCode: 200,
            ),
          );

          await expectLater(
            service.getToken(),
            throwsA(
              isA<AuthenticationException>().having(
                (e) => e.cause,
                'cause',
                isA<DataException>(),
              ),
            ),
          );

          expect(prefs.getString(StorageKeys.accessToken), equals('old-token'));
        },
      );

      group('background renewal', () {
        late SharedPreferences prefs;

        ApiResponseV2<Map<String, dynamic>> answer(String token) =>
            ApiResponseV2<Map<String, dynamic>>.success({
              'token': token,
            }, statusCode: 200);

        setUp(() async {
          prefs = await SharedPreferences.getInstance();
          await prefs.setString(StorageKeys.accessToken, 'old-token');
          UserSession().token = 'old-token';
          when(
            mockTokenUtils.getTokenRemainingTime('old-token'),
          ).thenAnswer((_) async => const Duration(days: 89));
        });

        test('concurrent requests start one and do not wait', () async {
          final renewal = Completer<ApiResponseV2<Map<String, dynamic>>>();
          when(
            mockApi.refreshToken('old-token'),
          ).thenAnswer((_) => renewal.future);

          final tokens = await Future.wait([
            service.getToken(),
            service.getToken(),
            service.getToken(),
          ]);

          expect(tokens, everyElement('old-token'));
          verify(mockApi.refreshToken('old-token')).called(1);

          renewal.complete(answer('new-token'));
          await pumpEventQueue();
          expect(prefs.getString(StorageKeys.accessToken), 'new-token');
          expect(UserSession().token, 'new-token');
        });

        test('a request in the last 5 minutes joins it', () async {
          final renewal = Completer<ApiResponseV2<Map<String, dynamic>>>();
          when(
            mockApi.refreshToken('old-token'),
          ).thenAnswer((_) => renewal.future);
          await service.getToken();
          when(
            mockTokenUtils.getTokenRemainingTime('old-token'),
          ).thenAnswer((_) async => const Duration(minutes: 3));

          final waiting = service.getToken();
          await pumpEventQueue();
          renewal.complete(answer('new-token'));

          expect(await waiting, 'new-token');
          verify(mockApi.refreshToken('old-token')).called(1);
        });

        test('is tried again an hour after a failure, not before', () async {
          when(
            mockApi.refreshToken('old-token'),
          ).thenAnswer((_) async => throw const NetworkException('offline'));

          expect(await service.getToken(), 'old-token');
          await pumpEventQueue();
          now = now.add(const Duration(minutes: 59));
          expect(await service.getToken(), 'old-token');
          await pumpEventQueue();
          verify(mockApi.refreshToken('old-token')).called(1);

          now = now.add(const Duration(minutes: 1));
          expect(await service.getToken(), 'old-token');
          await pumpEventQueue();
          verify(mockApi.refreshToken('old-token')).called(1);
          expect(prefs.getString(StorageKeys.accessToken), 'old-token');
        });

        test('is discarded when it ends after a sign-out', () async {
          final renewal = Completer<ApiResponseV2<Map<String, dynamic>>>();
          when(
            mockApi.refreshToken('old-token'),
          ).thenAnswer((_) => renewal.future);
          await service.getToken();

          await service.logout();
          renewal.complete(answer('new-token'));
          await pumpEventQueue();

          expect(prefs.getString(StorageKeys.accessToken), isNull);
          expect(UserSession().token, isNull);
          expect(UserSession().id, isNull);
        });

        test('is discarded when it ends after an account switch', () async {
          final renewal = Completer<ApiResponseV2<Map<String, dynamic>>>();
          when(
            mockApi.refreshToken('old-token'),
          ).thenAnswer((_) => renewal.future);
          when(mockApi.login(any, any)).thenAnswer(
            (_) async => ApiResponseV2<Map<String, dynamic>>.success({
              'token': 'other-token',
              'userId': 456,
              'email': 'other@example.com',
            }, statusCode: 200),
          );
          when(mockUserSettingsService.getAll()).thenAnswer((_) async => []);
          await service.getToken();

          await service.logout();
          await service.login('other@example.com', 'Test123!');
          renewal.complete(answer('new-token'));
          await pumpEventQueue();

          expect(prefs.getString(StorageKeys.accessToken), 'other-token');
          expect(UserSession().token, 'other-token');
          expect(UserSession().id, 456);
        });
      });

      test('hasValidToken returns true for valid token', () {
        UserSession().token = 'valid-token';

        when(
          mockTokenUtils.getTokenRemainingTimeSync('valid-token'),
        ).thenReturn(const Duration(hours: 1));

        final isValid = service.hasValidToken();

        expect(isValid, isTrue);
      });

      test('hasValidToken returns false for expired token', () {
        UserSession().token = 'expired-token';

        when(
          mockTokenUtils.getTokenRemainingTimeSync('expired-token'),
        ).thenReturn(const Duration(seconds: -1));

        final isValid = service.hasValidToken();

        expect(isValid, isFalse);
      });

      test('hasValidToken returns false for null token', () {
        UserSession().token = null;

        final isValid = service.hasValidToken();

        expect(isValid, isFalse);
      });
    });

    group('session management', () {
      test('setUserSession populates from token', () async {
        final token = 'mock-jwt-token';
        final payload = {
          'http://schemas.xmlsoap.org/ws/2005/05/identity/claims/nameidentifier':
              '123',
          'http://schemas.xmlsoap.org/ws/2005/05/identity/claims/emailaddress':
              'user@example.com',
        };

        when(
          mockTokenUtils.decodeToken(token),
        ).thenAnswer((_) async => payload);
        when(mockUserSettingsService.getAll()).thenAnswer((_) async => []);
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool(StorageKeys.userLanguageSetupCompleted, false);

        await service.setUserSession(tokenFromInit: token);

        expect(UserSession().id, equals(123));
        expect(UserSession().email, equals('user@example.com'));
        expect(UserSession().token, equals(token));
        expect(UserSession().languageSetupCompleted, isFalse);
        verify(mockUserSettingsService.getAll()).called(1);
      });

      final settingsFailures = <String, Exception>{
        'network': const NetworkException('offline'),
        'timeout': TimeoutException('timed out'),
        '5xx': const ServerException('unavailable', statusCode: 503),
        'failed token refresh': const AuthenticationException(
          'Your session is unavailable. Please sign in again.',
        ),
      };

      settingsFailures.forEach((name, failure) {
        test('setUserSession keeps session on settings failure: $name', () async {
          const token = 'mock-jwt-token';
          SharedPreferences.setMockInitialValues({
            StorageKeys.accessToken: token,
            StorageKeys.userEmail: 'user@example.com',
            StorageKeys.userNativeLanguage: 'en',
            StorageKeys.userLearningLanguage: 'zh',
          });
          when(mockTokenUtils.decodeToken(token)).thenAnswer(
            (_) async => {
              'http://schemas.xmlsoap.org/ws/2005/05/identity/claims/nameidentifier':
                  '123',
            },
          );
          when(
            mockUserSettingsService.getAll(),
          ).thenAnswer((_) async => throw failure);

          await service.setUserSession(tokenFromInit: token);

          final prefs = await SharedPreferences.getInstance();
          expect(prefs.getString(StorageKeys.accessToken), token);
          expect(prefs.getString(StorageKeys.userEmail), 'user@example.com');
          expect(prefs.getString(StorageKeys.userNativeLanguage), 'en');
          expect(prefs.getString(StorageKeys.userLearningLanguage), 'zh');
          expect(UserSession().id, 123);
          expect(UserSession().token, token);
          expect(UserSession().nativeLanguage, 'en');
          expect(UserSession().currentLearningLanguage, 'zh');
          expect(UserSession().userSettings, isNull);
        });
      });

      test('setUserSession clears session for null token', () async {
        SharedPreferences.setMockInitialValues({
          StorageKeys.userEmail: 'test@example.com',
        });
        UserSession().id = 1;
        UserSession().email = 'test@example.com';

        await service.setUserSession(tokenFromInit: null);

        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getString(StorageKeys.userEmail), isNull);
        expect(UserSession().id, isNull);
        expect(UserSession().email, isNull);
        expect(UserSession().token, isNull);
      });

      test('setUserSession clears session on token decode error', () async {
        const token = 'invalid-token';
        SharedPreferences.setMockInitialValues({
          StorageKeys.accessToken: token,
        });
        UserSession().token = token;

        when(
          mockTokenUtils.decodeToken(token),
        ).thenThrow(Exception('Invalid token'));

        await expectLater(
          service.setUserSession(tokenFromInit: token),
          throwsA(isA<Exception>()),
        );

        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getString(StorageKeys.accessToken), isNull);
        expect(UserSession().token, isNull);
      });
    });

    group('environment validation', () {
      test('isValidToken validates token properly', () async {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(StorageKeys.baseUrl, 'https://test.example.com');
        await prefs.setString(StorageKeys.accessToken, 'valid-token');

        when(
          mockTokenUtils.getTokenRemainingTime('valid-token'),
        ).thenAnswer((_) async => const Duration(hours: 1));

        final isValid = await service.isValidToken();

        expect(isValid, isTrue);
      });
    });

    group('error handling', () {
      test('login handles user settings load failure gracefully', () async {
        final responseData = {
          'token': 'mock-jwt-token',
          'userId': 1,
          'email': 'test@example.com',
        };

        final apiResponse = ApiResponseV2<Map<String, dynamic>>.success(
          responseData,
          statusCode: 200,
        );

        when(mockApi.login(any, any)).thenAnswer((_) async => apiResponse);
        when(
          mockUserSettingsService.getAll(),
        ).thenThrow(Exception('Settings service error'));

        // Should not throw - should handle gracefully
        await service.login('test@example.com', 'password');
        expect(UserSession().userSettings, isNull);
      });

      test('operations create enhanced error messages', () async {
        when(mockApi.login(any, any)).thenThrow(Exception('Network error'));

        try {
          await service.login('test@example.com', 'password');
          fail('Should have thrown exception');
        } catch (e) {
          expect(e, isA<ServiceException>());
        }
      });
    });
  });
}
