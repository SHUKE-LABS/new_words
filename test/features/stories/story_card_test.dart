import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:new_words/apis/stories_api_v2.dart';
import 'package:new_words/dependency_injection.dart';
import 'package:new_words/entities/story.dart';
import 'package:new_words/features/stories/presentation/story_detail_screen.dart';
import 'package:new_words/features/stories/presentation/widgets/story_card.dart';
import 'package:new_words/generated/app_localizations.dart';
import 'package:new_words/providers/stories_provider.dart';
import 'package:new_words/services/stories_service_v2.dart';
import 'package:new_words/services/tts_service.dart';
import 'package:new_words/theme/new_words_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';

import '../../mocks/mock_app_logger.dart';

class _CardStoriesService extends StoriesServiceV2 {
  _CardStoriesService()
    : super(storiesApi: StoriesApiV2(Dio()), logger: MockAppLogger());

  @override
  Future<void> markAsReadIfNeeded(Story story) async {}
}

class _QuietTtsService extends TtsService {
  @override
  bool get isSupported => true;

  @override
  Future<List<String>> getLanguages() async => ['en'];

  @override
  Future<bool> isLanguageAvailable(String languageCode) async => true;

  @override
  Future<void> setSpeechRateMultiplier(double multiplier) async {}
}

Story story({
  int? firstReadAt = 1700000000,
  int favoriteCount = 0,
  bool isFavorited = false,
  String storyWords = 'alpha,beta,gamma,delta,epsilon,zeta',
}) => Story(
  id: 1,
  userId: 1,
  content: 'First sentence. Second sentence. Third sentence. Fourth sentence.',
  storyWords: storyWords,
  learningLanguage: 'en',
  firstReadAt: firstReadAt,
  favoriteCount: favoriteCount,
  createdAt: 1700000000,
  isFavorited: isFavorited,
);

Widget app(
  Widget child, {
  StoriesProvider? provider,
  Locale locale = const Locale('en'),
}) {
  final home = Scaffold(body: child);
  final materialApp = MaterialApp(
    theme: newWordsTheme(),
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: home,
  );
  return provider == null
      ? materialApp
      : ChangeNotifierProvider.value(value: provider, child: materialApp);
}

void main() {
  setUpAll(() {
    dotenv.testLoad(fileInput: 'API_BASE_URL=https://test.example.com\n');
  });

  setUp(() async {
    await locator.reset();
    SharedPreferences.setMockInitialValues({});
  });

  tearDown(() async {
    await locator.reset();
  });

  testWidgets('card shows status, preview, vocabulary and favorite metadata', (
    tester,
  ) async {
    await tester.pumpWidget(app(StoryCard(story: story(firstReadAt: null))));

    expect(find.text('Unread'), findsOneWidget);
    expect(
      find.text(
        'First sentence. Second sentence. Third sentence. Fourth sentence.',
      ),
      findsOneWidget,
    );
    expect(find.text('alpha'), findsOneWidget);
    expect(find.text('epsilon'), findsOneWidget);
    expect(find.text('zeta'), findsNothing);
    expect(find.text('+1 more words'), findsOneWidget);
    expect(find.byTooltip('Report'), findsOneWidget);
    expect(
      find.text(
        DateFormat('MMM d, yyyy').format(
          DateTime.fromMillisecondsSinceEpoch(1700000000 * 1000),
        ),
      ),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.favorite), findsNothing);
    expect(find.byIcon(Icons.favorite_outline), findsNothing);
  });

  testWidgets('card shows the date in the interface language', (tester) async {
    await tester.pumpWidget(
      app(StoryCard(story: story()), locale: const Locale('zh')),
    );

    expect(find.textContaining(RegExp(r'^2023年11月1[45]日$')), findsOneWidget);
  });

  testWidgets('favorited card shows filled heart and count', (tester) async {
    await tester.pumpWidget(
      app(StoryCard(story: story(favoriteCount: 3, isFavorited: true))),
    );

    expect(find.text('Read'), findsOneWidget);
    expect(find.byIcon(Icons.favorite), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
  });

  testWidgets('card shows outline heart and count for public favorites', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(StoryCard(story: story(favoriteCount: 2, isFavorited: false))),
    );

    expect(find.byIcon(Icons.favorite_outline), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.byIcon(Icons.favorite), findsNothing);
  });

  testWidgets('tapping a card opens StoryDetailScreen', (tester) async {
    locator.registerSingleton<TtsService>(_QuietTtsService());
    final provider = StoriesProvider(_CardStoriesService());

    await tester.pumpWidget(app(StoryCard(story: story()), provider: provider));
    await tester.tap(find.byType(InkWell).first);
    await tester.pumpAndSettle();

    expect(find.byType(StoryDetailScreen), findsOneWidget);
  });

  testWidgets('localizes card status and overflow in Chinese', (tester) async {
    await tester.pumpWidget(
      app(
        StoryCard(story: story(firstReadAt: null)),
        locale: const Locale('zh'),
      ),
    );

    expect(find.text('未读'), findsOneWidget);
    expect(find.text('+1 个单词'), findsOneWidget);
    expect(find.text('Unread'), findsNothing);
    expect(find.text('+1 more words'), findsNothing);
  });
}
