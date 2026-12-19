import 'package:dio/dio.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get_it/get_it.dart';
import 'package:new_words/apis/stories_api_v2.dart';
import 'package:new_words/apis/vocabulary_api_v2.dart';
import 'package:new_words/entities/add_word_request.dart';
import 'package:new_words/entities/explanations_response.dart';
import 'package:new_words/entities/lookup_word_response.dart';
import 'package:new_words/entities/page_data.dart';
import 'package:new_words/entities/story.dart';
import 'package:new_words/entities/word_explanation.dart';
import 'package:new_words/features/stories/presentation/story_detail_screen.dart';
import 'package:new_words/features/word_detail/presentation/word_detail_screen.dart';
import 'package:new_words/generated/app_localizations.dart';
import 'package:new_words/providers/stories_provider.dart';
import 'package:new_words/providers/vocabulary_provider.dart';
import 'package:new_words/services/stories_service_v2.dart';
import 'package:new_words/services/tts_service.dart';
import 'package:new_words/services/vocabulary_service_v2.dart';
import 'package:new_words/theme/new_words_theme.dart';
import 'package:new_words/user_session.dart';
import 'package:new_words/utils/platform_info.dart';
import 'package:provider/provider.dart';

import '../../mocks/mock_app_logger.dart';

class _LookupService extends VocabularyServiceV2 {
  _LookupService(this.lookup) : super(VocabularyApiV2(Dio()));

  final LookupWordResponse lookup;

  @override
  Future<LookupWordResponse> lookupWord(AddWordRequest request) async => lookup;

  @override
  Future<ExplanationsResponse> getExplanationsForWord(
    int wordCollectionId,
    String learningLanguage,
    String explanationLanguage,
  ) async {
    return ExplanationsResponse(
      explanations: [lookup.explanation],
      userDefaultExplanationId: lookup.explanation.id,
    );
  }
}

class _StoriesService extends StoriesServiceV2 {
  _StoriesService()
    : super(storiesApi: StoriesApiV2(Dio()), logger: MockAppLogger());

  @override
  Future<PageData<Story>> getMyStories(int pageNumber, int pageSize) async {
    return PageData<Story>(
      dataList: const [],
      totalCount: 0,
      pageIndex: pageNumber,
      pageSize: pageSize,
    );
  }
}

class _ScreenshotTtsService extends TtsService {
  @override
  bool get isSupported => true;

  @override
  Future<void> init({String? language}) async {}

  @override
  Future<List<String>> getLanguages() async => const ['en-US'];

  @override
  Future<bool> isLanguageAvailable(String languageCode) async => true;

  @override
  Future<void> setSpeechRateMultiplier(double multiplier) async {}

  @override
  Future<void> speak(String text, {String? language}) async {}
}

void main() {
  late WordExplanation explanation;
  late _ScreenshotTtsService tts;

  setUpAll(() async {
    dotenv.testLoad(
      fileInput: 'API_BASE_URL=https://test.example.com\nPAGE_SIZE=20',
    );
    final nunito =
        FontLoader('Nunito')
          ..addFont(rootBundle.load('assets/fonts/Nunito-Regular.ttf'))
          ..addFont(rootBundle.load('assets/fonts/Nunito-Bold.ttf'))
          ..addFont(rootBundle.load('assets/fonts/Nunito-ExtraBold.ttf'));
    await nunito.load();
  });

  setUp(() async {
    await GetIt.I.reset();
    tts = _ScreenshotTtsService();
    GetIt.I.registerSingleton<TtsService>(tts);
    UserSession().currentLearningLanguage = 'en';
    UserSession().nativeLanguage = 'zh';
    explanation = WordExplanation(
      id: 7,
      wordCollectionId: 0,
      wordText: 'calm',
      learningLanguage: 'en',
      explanationLanguage: 'zh',
      markdownExplanation:
          '- **calm** — 平静的\n'
          '  Calm water reflects light. — 平静的水面反射光线。',
      createdAt: 1700000000,
      updatedAt: 1700000000,
      providerModelName: 'fixture-model',
    );
  });

  tearDown(() async {
    UserSession().currentLearningLanguage = null;
    UserSession().nativeLanguage = null;
    await GetIt.I.reset();
  });

  Widget materialApp(Widget home) {
    return MaterialApp(
      theme: newWordsTheme(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: home,
    );
  }

  TapGestureRecognizer? recognizerForText(InlineSpan span, String target) {
    if (span is! TextSpan) return null;
    if (span.text == target && span.recognizer is TapGestureRecognizer) {
      return span.recognizer! as TapGestureRecognizer;
    }
    for (final child in span.children ?? const <InlineSpan>[]) {
      final recognizer = recognizerForText(child, target);
      if (recognizer != null) return recognizer;
    }
    return null;
  }

  Future<void> openWordDetailLookup(WidgetTester tester) async {
    final selectable = tester.widget<SelectableText>(
      find.byType(SelectableText).first,
    );
    recognizerForText(selectable.textSpan!, 'calm')!.onTap!();
    await tester.pumpAndSettle();
  }

  Future<void> openStoryLookup(WidgetTester tester) async {
    final text = tester.widget<Text>(
      find
          .descendant(
            of: find.byType(SelectionArea),
            matching: find.byType(Text),
          )
          .first,
    );
    recognizerForText(text.textSpan!, 'calm')!.onTap!();
    await tester.pumpAndSettle();
  }

  testWidgets('word-detail loaded lookup sheet screenshot', (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final vocabularyProvider = VocabularyProvider(
      _LookupService(
        LookupWordResponse(explanation: explanation, inMyList: false),
      ),
    );
    await tester.pumpWidget(
      ChangeNotifierProvider<VocabularyProvider>.value(
        value: vocabularyProvider,
        child: materialApp(WordDetailScreen(wordExplanation: explanation)),
      ),
    );
    await tester.pumpAndSettle();
    await openWordDetailLookup(tester);

    expect(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/word_detail_lookup_sheet.png'),
    );
  });

  testWidgets('story loaded lookup sheet screenshot', (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final story = Story(
      id: 1,
      userId: 1,
      content: 'She waited beside the calm river.',
      storyWords: 'calm',
      learningLanguage: 'en',
      firstReadAt: 1700000000,
      favoriteCount: 0,
      createdAt: 1700000000,
    );
    final vocabularyProvider = VocabularyProvider(
      _LookupService(
        LookupWordResponse(explanation: explanation, inMyList: false),
      ),
    );
    final storiesProvider = StoriesProvider(_StoriesService());
    await tester.pumpWidget(
      ChangeNotifierProvider<StoriesProvider>.value(
        value: storiesProvider,
        child: ChangeNotifierProvider<VocabularyProvider>.value(
          value: vocabularyProvider,
          child: materialApp(
            StoryDetailScreen(
              story: story,
              ttsService: tts,
              platform: PlatformInfo.linux,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await openStoryLookup(tester);

    expect(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/story_lookup_sheet.png'),
    );
  });
}
