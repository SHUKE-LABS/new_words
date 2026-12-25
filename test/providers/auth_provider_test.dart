import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mockito/mockito.dart';
import 'package:new_words/apis/account_api_v2.dart';
import 'package:new_words/apis/user_settings_api_v2.dart';
import 'package:new_words/common/constants/constants.dart';
import 'package:new_words/dio_client.dart';
import 'package:new_words/entities/page_data.dart';
import 'package:new_words/entities/story.dart';
import 'package:new_words/entities/word_explanation.dart';
import 'package:new_words/providers/app_state_provider.dart';
import 'package:new_words/providers/auth_provider.dart';
import 'package:new_words/providers/locale_provider.dart';
import 'package:new_words/providers/memories_provider.dart';
import 'package:new_words/providers/stories_provider.dart';
import 'package:new_words/providers/subscription_provider.dart';
import 'package:new_words/providers/vocabulary_provider.dart';
import 'package:new_words/services/account_service_v2.dart';
import 'package:new_words/services/session_expiry_notifier.dart';
import 'package:new_words/services/stories_service_v2.dart';
import 'package:new_words/services/user_settings_service_v2.dart';
import 'package:new_words/user_session.dart';
import 'package:new_words/utils/app_logger_interface.dart';
import 'package:new_words/utils/token_utils.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/stub_network.dart';
import '../mocks/mock_app_logger.dart';
import 'memories_provider_test.mocks.dart';
import 'subscription_provider_test.mocks.dart';
import 'vocabulary_provider_test.mocks.dart';

Never _offline(RequestOptions options) =>
    throw DioException.connectionError(
      requestOptions: options,
      reason: 'offline',
    );

const _settingsPath = '/settings/getAll';

List<Map<String, Object>> _dailyGoal(int userId, String value) => [
  {
    'id': 1,
    'userId': userId,
    'settingName': 'dailyGoal',
    'settingValue': value,
  },
];

class _UnusedStoriesService extends Fake implements StoriesServiceV2 {}

class _OneStoryService extends Fake implements StoriesServiceV2 {
  int loads = 0;

  @override
  Future<PageData<Story>> getMyStories(int pageNumber, int pageSize) async {
    loads++;
    return PageData<Story>(
      dataList: [
        Story.fromJson({'id': 1}),
      ],
      totalCount: 1,
      pageIndex: 1,
      pageSize: pageSize,
    );
  }
}

/// Signing in must not reach the store or the entitlement API here.
class _IdleSubscriptionProvider extends SubscriptionProvider {
  _IdleSubscriptionProvider()
    : super(
        subscriptionService: MockSubscriptionService(),
        entitlementService: MockEntitlementService(),
      );

  @override
  Future<void> onLogin() async {}
}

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

    /// Starts the provider and waits for [done], which defaults to the end of
    /// `initAuth` (the constructor starts it without exposing its future).
    Future<AuthProvider> start(
      String token, {
      bool Function(AuthProvider provider)? done,
      Map<String, Object> prefs = const {},
    }) async {
      SharedPreferences.setMockInitialValues({
        StorageKeys.accessToken: token,
        StorageKeys.baseUrl: 'https://test.example.com',
        ...prefs,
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

    final failures = <String, StubResponder>{
      'offline': _offline,
      'timeout':
          (options) =>
              throw DioException.receiveTimeout(
                timeout: const Duration(seconds: 60),
                requestOptions: options,
              ),
      '503': (_) => jsonResponse({}, status: 503),
    };

    failures.forEach((name, respond) {
      test('stays signed in when the settings request fails: $name', () async {
        final token = tokenExpiringIn(const Duration(days: 180));
        final adapter = stubNetwork(respond);

        final provider = await start(token);
        await pumpEventQueue();

        expect(adapter.requestedPaths, [endsWith(_settingsPath)]);
        expect(provider.isAuthenticated, isTrue);
        expect(provider.error, isNull);
        expect(await storedToken(), token);
        expect(UserSession().token, token);
      });
    });

    test('stays signed in when a near-expiry token cannot be refreshed '
        'offline', () async {
      final token = tokenExpiringIn(const Duration(minutes: 2));
      final adapter = stubNetwork(_offline);

      final provider = await start(token);
      await pumpEventQueue();

      expect(adapter.requestedPaths, [
        endsWith(ApiConstants.accountRefreshToken),
      ]);
      expect(provider.isAuthenticated, isTrue);
      expect(provider.error, isNull);
      expect(await storedToken(), token);
      expect(UserSession().token, token);
    });

    test('starts while the settings request hangs', () async {
      final token = tokenExpiringIn(const Duration(days: 180));
      final adapter = stubNetwork((_) => Completer<ResponseBody>().future);

      final provider = await start(token);
      await pumpEventQueue();

      expect(adapter.requestedPaths, [endsWith(_settingsPath)]);
      expect(provider.isAuthenticated, isTrue);
      expect(provider.isLoading, isFalse);
      expect(UserSession().token, token);
      expect(UserSession().userSettings, isNull);
    });

    test('late settings reach the session and reload nothing', () async {
      final settings = Completer<ResponseBody>();
      stubNetwork((_) => settings.future);
      final vocabularyService = MockVocabularyServiceV2();
      when(vocabularyService.listWords(any, any)).thenAnswer(
        (_) async => PageData<WordExplanation>(
          dataList: [],
          totalCount: 0,
          pageIndex: 1,
          pageSize: 20,
        ),
      );

      final provider = await start(tokenExpiringIn(const Duration(days: 180)));
      final appState = AppStateProvider(
        authProvider: provider,
        vocabularyProvider: VocabularyProvider(vocabularyService),
        storiesProvider: StoriesProvider(_UnusedStoriesService()),
        memoriesProvider: MemoriesProvider(MockMemoriesServiceV2()),
        subscriptionProvider: _IdleSubscriptionProvider(),
        localeProvider: LocaleProvider(),
      );
      addTearDown(appState.dispose);
      // Longer than the delay of AuthAwareProvider before it loads.
      const loadDelay = Duration(milliseconds: 200);
      await Future<void>.delayed(loadDelay);
      verify(vocabularyService.listWords(1, any)).called(1);
      var notifications = 0;
      provider.addListener(() => notifications++);

      settings.complete(apiSuccess(_dailyGoal(123, '15')));
      await Future<void>.delayed(loadDelay);

      expect(UserSession().settings('dailyGoal'), '15');
      expect(notifications, 0);
      verifyNever(vocabularyService.listWords(any, any));
    });

    test('ignores settings that arrive after a sign-out', () async {
      final settings = Completer<ResponseBody>();
      final adapter = stubNetwork((_) => settings.future);
      final provider = await start(tokenExpiringIn(const Duration(days: 180)));
      await pumpEventQueue();
      expect(adapter.requestedPaths, [endsWith(_settingsPath)]);

      await provider.logout();
      settings.complete(apiSuccess(_dailyGoal(123, '15')));
      await pumpEventQueue();

      expect(provider.isAuthenticated, isFalse);
      expect(UserSession().userSettings, isNull);
    });

    test('ignores settings of the previous user', () async {
      final settings = [Completer<ResponseBody>(), Completer<ResponseBody>()];
      var settingsRequests = 0;
      stubNetwork((options) {
        if (options.path.endsWith(ApiConstants.authLogin)) {
          return apiSuccess({
            'token': tokenExpiringIn(const Duration(days: 180), userId: 456),
            'userId': 456,
            'email': 'other@example.com',
          });
        }
        return settings[settingsRequests++].future;
      });
      final provider = await start(tokenExpiringIn(const Duration(days: 180)));
      await pumpEventQueue();
      await provider.logout();
      expect(await provider.login('other@example.com', 'Test123!'), isTrue);
      await pumpEventQueue();
      expect(settingsRequests, 2);

      settings[0].complete(apiSuccess(_dailyGoal(123, '15')));
      await pumpEventQueue();
      expect(UserSession().userSettings, isNull);

      settings[1].complete(apiSuccess(_dailyGoal(456, '30')));
      await pumpEventQueue();
      expect(UserSession().settings('dailyGoal'), '30');
    });

    test('confirms a pending language setup while the token is '
        'refreshed', () async {
      final newToken = tokenExpiringIn(const Duration(days: 180));
      stubNetwork((options) {
        if (options.path.endsWith(ApiConstants.accountRefreshToken)) {
          return apiSuccess({'token': newToken});
        }
        if (options.path.endsWith(ApiConstants.userMyProfile)) {
          return apiSuccess({
            'userId': 123,
            'email': 'user@example.com',
            'languageSetupCompleted': true,
          });
        }
        return apiSuccess(_dailyGoal(123, '15'));
      });

      final provider = await start(
        tokenExpiringIn(const Duration(minutes: 2)),
        prefs: {StorageKeys.userLanguageSetupCompleted: false},
      );
      await pumpEventQueue();

      expect(UserSession().token, newToken);
      expect(UserSession().settings('dailyGoal'), '15');
      expect(provider.needsLanguageSetup, isFalse);
    });

    group('background renewal', () {
      const lifetimeLeft = Duration(days: 89);

      /// Answers a renewal with [renew] and everything else with success.
      /// [bearers] collects the header of every request but the renewals.
      StubAdapter network(StubResponder renew, {List<Object?>? bearers}) =>
          stubNetwork((options) {
            if (options.path.endsWith(ApiConstants.accountRefreshToken)) {
              return renew(options);
            }
            bearers?.add(options.headers['Authorization']);
            return apiSuccess(_dailyGoal(123, '15'));
          });

      int renewals(StubAdapter adapter) =>
          adapter.requestedPaths
              .where((p) => p.endsWith(ApiConstants.accountRefreshToken))
              .length;

      test('requests keep the old token until the new one arrives', () async {
        final oldToken = tokenExpiringIn(lifetimeLeft);
        final newToken = tokenExpiringIn(const Duration(days: 180));
        final renewal = Completer<ResponseBody>();
        final bearers = <Object?>[];
        final adapter = network((_) => renewal.future, bearers: bearers);

        final provider = await start(oldToken);
        await DioClient.getInstance().get('/first');

        expect(bearers, everyElement('Bearer $oldToken'));
        expect(renewals(adapter), 1);
        expect(await storedToken(), oldToken);

        renewal.complete(apiSuccess({'token': newToken}));
        await pumpEventQueue();
        bearers.clear();
        await DioClient.getInstance().get('/second');

        expect(bearers, ['Bearer $newToken']);
        expect(renewals(adapter), 1);
        expect(await storedToken(), newToken);
        expect(UserSession().token, newToken);
        expect(provider.isAuthenticated, isTrue);
      });

      final failedRenewals = <String, StubResponder>{
        'offline': _offline,
        '404': (_) => jsonResponse({}, status: 404),
        '401': (_) => jsonResponse({}, status: 401),
        'no token': (_) => apiSuccess(<String, Object>{}),
      };

      failedRenewals.forEach((name, renew) {
        test('a failed renewal changes nothing: $name', () async {
          final token = tokenExpiringIn(lifetimeLeft);
          final adapter = network(renew);

          final provider = await start(token);
          final response = await DioClient.getInstance().get('/first');
          await pumpEventQueue();
          await DioClient.getInstance().get('/second');

          expect(response.statusCode, 200);
          expect(renewals(adapter), 1);
          expect(provider.isAuthenticated, isTrue);
          expect(await storedToken(), token);
          expect(UserSession().token, token);
        });
      });

      test('keeps the word, story and memory lists', () async {
        final word = WordExplanation.fromJson({'id': 1, 'wordText': 'apple'});
        final vocabularyService = MockVocabularyServiceV2();
        when(vocabularyService.listWords(any, any)).thenAnswer(
          (_) async => PageData<WordExplanation>(
            dataList: [word],
            totalCount: 1,
            pageIndex: 1,
            pageSize: 20,
          ),
        );
        final memoriesService = MockMemoriesServiceV2();
        when(
          memoriesService.getSpacedRepetitionWords(),
        ).thenAnswer((_) async => [word]);
        final storiesService = _OneStoryService();
        final newToken = tokenExpiringIn(const Duration(days: 180));
        final renewal = Completer<ResponseBody>();
        network((_) => renewal.future);

        final provider = await start(tokenExpiringIn(lifetimeLeft));
        final vocabulary = VocabularyProvider(vocabularyService);
        final stories = StoriesProvider(storiesService);
        final memories = MemoriesProvider(memoriesService);
        final appState = AppStateProvider(
          authProvider: provider,
          vocabularyProvider: vocabulary,
          storiesProvider: stories,
          memoriesProvider: memories,
          subscriptionProvider: _IdleSubscriptionProvider(),
          localeProvider: LocaleProvider(),
        );
        addTearDown(appState.dispose);
        // Longer than the delay of AuthAwareProvider before it loads.
        const loadDelay = Duration(milliseconds: 200);
        await Future<void>.delayed(loadDelay);
        await stories.fetchMyStories();
        await memories.loadSpacedRepetitionWords();

        renewal.complete(apiSuccess({'token': newToken}));
        await Future<void>.delayed(loadDelay);

        expect(await storedToken(), newToken);
        expect(vocabulary.words, hasLength(1));
        expect(stories.myStories, hasLength(1));
        expect(memories.memoryWords, hasLength(1));
        verify(vocabularyService.listWords(any, any)).called(1);
        verify(memoriesService.getSpacedRepetitionWords()).called(1);
        expect(storiesService.loads, 1);
      });

      test('does not stop a language-setup check under way', () async {
        final newToken = tokenExpiringIn(const Duration(days: 180));
        final profile = Completer<ResponseBody>();
        final adapter = stubNetwork((options) {
          if (options.path.endsWith(ApiConstants.accountRefreshToken)) {
            return apiSuccess({'token': newToken});
          }
          if (options.path.endsWith(ApiConstants.userMyProfile)) {
            return profile.future;
          }
          return apiSuccess(_dailyGoal(123, '15'));
        });

        final provider = await start(
          tokenExpiringIn(lifetimeLeft),
          prefs: {StorageKeys.userLanguageSetupCompleted: false},
        );
        await pumpEventQueue();
        expect(
          adapter.requestedPaths,
          contains(endsWith(ApiConstants.userMyProfile)),
        );
        expect(UserSession().token, newToken);
        expect(provider.needsLanguageSetup, isTrue);

        profile.complete(
          apiSuccess({
            'userId': 123,
            'email': 'user@example.com',
            'languageSetupCompleted': true,
          }),
        );
        await pumpEventQueue();

        expect(provider.needsLanguageSetup, isFalse);
      });

      test('a 401 on a normal request afterwards signs out', () async {
        final newToken = tokenExpiringIn(const Duration(days: 180));
        stubNetwork((options) {
          if (options.path.endsWith(ApiConstants.accountRefreshToken)) {
            return apiSuccess({'token': newToken});
          }
          if (options.path == '/ended') return jsonResponse({}, status: 401);
          return apiSuccess(_dailyGoal(123, '15'));
        });
        final provider = await start(tokenExpiringIn(lifetimeLeft));
        await pumpEventQueue();
        expect(await storedToken(), newToken);
        expect(provider.isAuthenticated, isTrue);

        await expectLater(
          DioClient.getInstance().get('/ended'),
          throwsA(isA<DioException>()),
        );
        await pumpEventQueue();

        expect(provider.isAuthenticated, isFalse);
        expect(await storedToken(), isNull);
        expect(UserSession().token, isNull);
      });
    });

    test('signs out when the settings request returns 401', () async {
      stubNetwork((_) => jsonResponse({}, status: 401));

      // The interceptor does not wait for the sign-out it starts, so wait for
      // both it and initAuth.
      final provider = await start(
        tokenExpiringIn(const Duration(days: 180)),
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
