import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mockito/mockito.dart';
import 'package:new_words/common/constants/storage_keys.dart';
import 'package:new_words/common/navigation/app_navigator.dart';
import 'package:new_words/entities/language.dart';
import 'package:new_words/entities/review.dart';
import 'package:new_words/entities/word_explanation.dart';
import 'package:new_words/features/auth/presentation/login_screen.dart';
import 'package:new_words/features/memories/presentation/memories_screen.dart';
import 'package:new_words/features/review/presentation/due_review_card.dart';
import 'package:new_words/main.dart';
import 'package:new_words/providers/auth_provider.dart';
import 'package:new_words/providers/locale_provider.dart';
import 'package:new_words/providers/memories_provider.dart';
import 'package:new_words/providers/subscription_provider.dart';
import 'package:new_words/providers/theme_mode_provider.dart';
import 'package:new_words/providers/vocabulary_provider.dart';
import 'package:new_words/services/account_service_v2.dart';
import 'package:new_words/services/settings_service_v2.dart';
import 'package:new_words/services/tts_service.dart';
import 'package:new_words/app_config.dart';
import 'package:new_words/user_session.dart';
import 'package:new_words/utils/timezone_helper.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/device_timezone.dart';
import '../../providers/memories_provider_test.mocks.dart';
import '../../providers/vocabulary_provider_test.mocks.dart';
import '../auth/session_expiry_navigation_test.mocks.dart';

class _FakeSettingsService extends Fake implements SettingsServiceV2 {
  @override
  Future<List<Language>> getSupportedLanguages() async => const [];
}

class _FakeSubscriptionProvider extends ChangeNotifier
    with Fake
    implements SubscriptionProvider {
  @override
  Future<void> refreshEntitlements({bool userInitiated = false}) async {}
}

/// Resumes the real [MyApp] with the Memories screen open.
void main() {
  late MockMemoriesServiceV2 service;
  late DateTime now;
  late String deviceTimezone;

  setUpAll(() {
    dotenv.testLoad(fileInput: 'API_BASE_URL=https://test.example.com\n');
  });

  setUp(() async {
    service = MockMemoriesServiceV2();
    when(service.getSpacedRepetitionWords()).thenAnswer((_) async => []);
    now = DateTime.utc(2026, 12, 25);
    deviceTimezone = 'Pacific/Auckland';
    mockDeviceTimezone(() async => deviceTimezone);
    // Loaded here because a widget test's fake clock cannot wait for the asset.
    await TimezoneHelper.refreshDeviceTimezone();

    final account = MockAccountServiceV2();
    when(account.isValidToken()).thenAnswer((_) async => true);
    when(
      account.setUserSession(tokenFromInit: anyNamed('tokenFromInit')),
    ).thenAnswer((_) async {});
    await GetIt.I.reset();
    GetIt.I.registerSingleton<AccountServiceV2>(account);
    GetIt.I.registerSingleton<SettingsServiceV2>(_FakeSettingsService());
    GetIt.I.registerSingleton<TtsService>(TtsService());
  });

  tearDown(() async {
    UserSession().languageSetupCompleted = null;
    TimezoneHelper.resetForTesting();
    await GetIt.I.reset();
  });

  WordExplanation word(int id) => WordExplanation(
    id: id,
    wordCollectionId: id,
    wordText: 'word-$id',
    learningLanguage: 'en',
    explanationLanguage: 'zh',
    markdownExplanation: 'meaning-$id',
    createdAt: 1700000000,
    updatedAt: 1700000000,
  );

  void stubDue(List<int> ids) {
    when(service.getDueReviews()).thenAnswer(
      (_) async => DueReview(
        dueTodayCount: ids.length,
        items: [for (final id in ids) word(id)],
      ),
    );
  }

  Future<void> pumpApp(WidgetTester tester, {required bool signedIn}) async {
    SharedPreferences.setMockInitialValues({
      if (signedIn) StorageKeys.accessToken: 'stored-token',
    });
    // Language setup stands in for the main menu, which needs many more
    // providers.
    UserSession().languageSetupCompleted = false;
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => LocaleProvider()),
          ChangeNotifierProvider(create: (_) => ThemeModeProvider()),
          ChangeNotifierProvider(create: (_) => AuthProvider()),
          ChangeNotifierProvider<SubscriptionProvider>(
            create: (_) => _FakeSubscriptionProvider(),
          ),
          ChangeNotifierProvider(
            create: (_) => MemoriesProvider(service, clock: () => now),
          ),
          ChangeNotifierProvider(
            create: (_) => VocabularyProvider(MockVocabularyServiceV2()),
          ),
        ],
        child: const MyApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), signedIn ? findsNothing : findsOneWidget);
    AppNavigator.key.currentState!.push(
      MaterialPageRoute<void>(builder: (_) => const MemoriesScreen()),
    );
    await tester.pumpAndSettle();
    clearInteractions(service);
  }

  Future<void> resume(WidgetTester tester) async {
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pumpAndSettle();
  }

  testWidgets('shows the queue of the new date', (tester) async {
    stubDue([1]);
    await pumpApp(tester, signedIn: true);
    expect(find.text('1 word due today'), findsOneWidget);

    stubDue([1, 2]);
    await resume(tester);
    expect(find.text('1 word due today'), findsOneWidget);

    now = now.add(const Duration(days: 1));
    await resume(tester);
    expect(find.text('2 words due today'), findsOneWidget);
    verify(service.getDueReviews()).called(1);
    verify(service.getSpacedRepetitionWords()).called(1);
  });

  testWidgets('asks for the new zone after a move', (tester) async {
    final zones = <String>[];
    when(service.getDueReviews()).thenAnswer((_) async {
      zones.add(AppConfig.timezone);
      return DueReview(dueTodayCount: 1, items: [word(1)]);
    });
    await pumpApp(tester, signedIn: true);

    deviceTimezone = 'Europe/Berlin';
    await resume(tester);

    expect(zones, ['Pacific/Auckland', 'Europe/Berlin']);
    verify(service.getSpacedRepetitionWords()).called(1);
  });

  testWidgets('reads the new zone while signed out', (tester) async {
    stubDue([1]);
    await pumpApp(tester, signedIn: false);

    deviceTimezone = 'Europe/Berlin';
    await resume(tester);

    expect(AppConfig.timezone, 'Europe/Berlin');
    verifyZeroInteractions(service);
  });

  testWidgets('hides the card when the new date fails, then recovers', (
    tester,
  ) async {
    stubDue([1]);
    await pumpApp(tester, signedIn: true);

    now = now.add(const Duration(days: 1));
    when(service.getDueReviews()).thenThrow('offline');
    await resume(tester);
    expect(find.byType(DueReviewCard), findsNothing);

    stubDue([1, 2]);
    await resume(tester);
    expect(find.text('2 words due today'), findsOneWidget);
  });

  testWidgets('changes nothing while signed out', (tester) async {
    stubDue([1]);
    await pumpApp(tester, signedIn: false);

    stubDue([1, 2]);
    now = now.add(const Duration(days: 1));
    await resume(tester);

    expect(find.text('1 word due today'), findsOneWidget);
    verifyZeroInteractions(service);
  });

  testWidgets('an open review keeps its word and position', (tester) async {
    stubDue([1, 2]);
    await pumpApp(tester, signedIn: true);
    when(service.gradeReview(1, ReviewGrade.gotIt)).thenAnswer(
      (_) async => const WordReviewState(
        wordExplanationId: 1,
        reviewLevel: 1,
        seenCount: 1,
        nextDueDate: 20261228,
        lastGradedDate: 20261225,
      ),
    );
    await tester.tap(find.byType(DueReviewCard));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Show explanation'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Got it'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Show explanation'));
    await tester.pumpAndSettle();

    stubDue([3]);
    now = now.add(const Duration(days: 1));
    await resume(tester);

    verify(service.getDueReviews()).called(1);
    expect(find.text('Review · 2 of 2'), findsOneWidget);
    expect(
      find.textContaining('meaning-2', findRichText: true),
      findsOneWidget,
    );
  });
}
