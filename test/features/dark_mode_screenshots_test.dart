@Tags(['screenshots'])
library;

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mockito/mockito.dart';
import 'package:new_words/apis/account_api_v2.dart';
import 'package:new_words/apis/settings_api_v2.dart';
import 'package:new_words/apis/stories_api_v2.dart';
import 'package:new_words/apis/user_settings_api_v2.dart';
import 'package:new_words/entities/language.dart';
import 'package:new_words/entities/page_data.dart';
import 'package:new_words/entities/story.dart';
import 'package:new_words/entities/word_explanation.dart';
import 'package:new_words/features/new_words_list/presentation/new_words_list_screen.dart';
import 'package:new_words/features/settings/presentation/settings_screen.dart';
import 'package:new_words/features/stories/presentation/story_detail_screen.dart';
import 'package:new_words/features/word_detail/presentation/word_detail_screen.dart';
import 'package:new_words/generated/app_localizations.dart';
import 'package:new_words/providers/auth_provider.dart';
import 'package:new_words/providers/locale_provider.dart';
import 'package:new_words/providers/stories_provider.dart';
import 'package:new_words/providers/theme_mode_provider.dart';
import 'package:new_words/providers/vocabulary_provider.dart';
import 'package:new_words/services/settings_service_v2.dart';
import 'package:new_words/services/account_service_v2.dart';
import 'package:new_words/services/stories_service_v2.dart';
import 'package:new_words/services/tts_service.dart';
import 'package:new_words/services/user_settings_service_v2.dart';
import 'package:new_words/theme/new_words_theme.dart';
import 'package:new_words/user_session.dart';
import 'package:new_words/utils/app_logger_interface.dart';
import 'package:new_words/utils/platform_info.dart';
import 'package:new_words/utils/token_utils.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../mocks/mock_app_logger.dart';
import '../providers/vocabulary_provider_test.mocks.dart';

class _ScreenshotSettingsService extends SettingsServiceV2 {
  _ScreenshotSettingsService()
    : super(settingsApi: SettingsApiV2(Dio()), logger: MockAppLogger());

  @override
  Future<List<Language>> getSupportedLanguages() async => const [];
}

class _ScreenshotTtsService extends TtsService {
  @override
  bool get isSupported => false;
}

void main() {
  late _ScreenshotTtsService tts;

  setUpAll(() async {
    dotenv.testLoad(fileInput: 'API_BASE_URL=https://test.example.com\n');
    for (final loader in [
      FontLoader('Nunito')
        ..addFont(rootBundle.load('assets/fonts/Nunito-Regular.ttf'))
        ..addFont(rootBundle.load('assets/fonts/Nunito-Bold.ttf'))
        ..addFont(rootBundle.load('assets/fonts/Nunito-ExtraBold.ttf')),
      FontLoader('Baloo 2')
        ..addFont(rootBundle.load('assets/fonts/Baloo2-ExtraBold.ttf')),
      FontLoader('Space Mono')
        ..addFont(rootBundle.load('assets/fonts/SpaceMono-Regular.ttf'))
        ..addFont(rootBundle.load('assets/fonts/SpaceMono-Bold.ttf')),
      FontLoader('MaterialIcons')
        ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf')),
    ]) {
      await loader.load();
    }
  });

  setUp(() async {
    await GetIt.I.reset();
    SharedPreferences.setMockInitialValues({});
    tts = _ScreenshotTtsService();
    GetIt.I.registerSingleton<TtsService>(tts);
    UserSession().nativeLanguage = 'zh';
    UserSession().currentLearningLanguage = 'en';
  });

  tearDown(() async {
    UserSession().nativeLanguage = null;
    UserSession().currentLearningLanguage = null;
    await GetIt.I.reset();
  });

  Widget darkApp(Widget home) {
    return MaterialApp(
      theme: newWordsLightTheme(),
      darkTheme: newWordsDarkTheme(),
      themeMode: ThemeMode.dark,
      debugShowCheckedModeBanner: false,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: home,
    );
  }

  Future<void> capture(WidgetTester tester, String name, Widget home) async {
    await tester.binding.setSurfaceSize(const Size(800, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(darkApp(home));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('../../docs/assets/dark-mode/$name.png'),
    );
  }

  WordExplanation word({required int id, required String text}) {
    return WordExplanation(
      id: id,
      wordCollectionId: 0,
      wordText: text,
      learningLanguage: 'en',
      explanationLanguage: 'zh',
      markdownExplanation:
          '# $text\n\n**$text** means calm and steady.\n\n- A calm morning\n- A calm voice',
      createdAt: 1797724800,
      updatedAt: 1797724800,
      providerModelName: 'screenshot-fixture',
    );
  }

  testWidgets('captures dark word list', (tester) async {
    final service = MockVocabularyServiceV2();
    when(service.listWords(any, any)).thenAnswer(
      (_) async => PageData<WordExplanation>(
        dataList: [word(id: 1, text: 'calm')],
        totalCount: 1,
        pageIndex: 1,
        pageSize: 20,
      ),
    );

    await capture(
      tester,
      'dark-word-list',
      ChangeNotifierProvider(
        create: (_) => VocabularyProvider(service),
        child: const NewWordsListScreen(),
      ),
    );
  });

  testWidgets('captures dark word detail', (tester) async {
    await capture(
      tester,
      'dark-word-detail',
      ChangeNotifierProvider(
        create: (_) => VocabularyProvider(MockVocabularyServiceV2()),
        child: WordDetailScreen(wordExplanation: word(id: 2, text: 'steady')),
      ),
    );
  });

  testWidgets('captures dark story', (tester) async {
    final story = Story(
      id: 3,
      userId: 1,
      content:
          'The calm river moved slowly beneath the old bridge. A steady breeze followed.',
      storyWords: 'calm, river, steady',
      learningLanguage: 'en',
      firstReadAt: 1797724800,
      favoriteCount: 4,
      createdAt: 1797724800,
      providerModelName: 'screenshot-fixture',
    );
    final stories = StoriesProvider(
      StoriesServiceV2(
        storiesApi: StoriesApiV2(Dio()),
        logger: MockAppLogger(),
      ),
    );

    await capture(
      tester,
      'dark-story',
      ChangeNotifierProvider<StoriesProvider>.value(
        value: stories,
        child: StoryDetailScreen(
          story: story,
          ttsService: tts,
          platform: PlatformInfo.linux,
        ),
      ),
    );
  });

  testWidgets('captures dark Settings', (tester) async {
    GetIt.I.registerSingleton<AppLoggerInterface>(MockAppLogger());
    GetIt.I.registerSingleton<AccountServiceV2>(
      AccountServiceV2(
        accountApi: AccountApiV2(Dio()),
        userSettingsService: UserSettingsServiceV2(
          userSettingsApi: UserSettingsApiV2(Dio()),
        ),
        tokenUtils: TokenUtils(),
        logger: MockAppLogger(),
      ),
    );
    GetIt.I.registerSingleton<SettingsServiceV2>(_ScreenshotSettingsService());
    final themeModeProvider = ThemeModeProvider();
    await themeModeProvider.setThemeMode(ThemeMode.dark);

    await tester.binding.setSurfaceSize(const Size(800, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AuthProvider()),
          ChangeNotifierProvider(create: (_) => LocaleProvider()),
          ChangeNotifierProvider.value(value: themeModeProvider),
        ],
        child: Consumer<ThemeModeProvider>(
          builder:
              (context, mode, child) => MaterialApp(
                theme: newWordsLightTheme(),
                darkTheme: newWordsDarkTheme(),
                themeMode: mode.themeMode,
                debugShowCheckedModeBanner: false,
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                home: const SettingsScreen(),
              ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('../../docs/assets/dark-mode/dark-settings.png'),
    );
  });

  testWidgets('captures dark empty state with hedgehog', (tester) async {
    final service = MockVocabularyServiceV2();
    when(service.listWords(any, any)).thenAnswer(
      (_) async => PageData<WordExplanation>(
        dataList: const [],
        totalCount: 0,
        pageIndex: 1,
        pageSize: 20,
      ),
    );

    await capture(
      tester,
      'dark-empty-state',
      ChangeNotifierProvider(
        create: (_) => VocabularyProvider(service),
        child: const NewWordsListScreen(),
      ),
    );
  });
}
