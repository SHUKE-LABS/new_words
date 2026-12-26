// Renders the store listing scenes from the real app widgets with made-up data.
// `run.sh` runs this as three widget tests; see listings/screenshots/README.md.

// Widget test code, kept outside test/ so that a plain `flutter test` skips it.
// ignore_for_file: invalid_use_of_visible_for_testing_member

import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:new_words/apis/stories_api_v2.dart';
import 'package:new_words/apis/vocabulary_api_v2.dart';
import 'package:new_words/common/constants/setting_keys.dart';
import 'package:new_words/entities/add_word_request.dart';
import 'package:new_words/entities/lookup_word_response.dart';
import 'package:new_words/entities/page_data.dart';
import 'package:new_words/entities/review.dart';
import 'package:new_words/entities/story.dart';
import 'package:new_words/entities/user_settings.dart';
import 'package:new_words/entities/word_explanation.dart';
import 'package:new_words/features/add_word/widgets/add_word_fab.dart';
import 'package:new_words/features/main_menu/presentation/main_menu_screen.dart';
import 'package:new_words/features/practice/models/listening_item.dart';
import 'package:new_words/features/practice/presentation/listening_view.dart';
import 'package:new_words/features/practice/presentation/speaking_view.dart';
import 'package:new_words/features/review/presentation/due_review_card.dart';
import 'package:new_words/features/stories/presentation/story_detail_screen.dart';
import 'package:new_words/generated/app_localizations.dart';
import 'package:new_words/providers/locale_provider.dart';
import 'package:new_words/providers/memories_provider.dart';
import 'package:new_words/providers/stories_provider.dart';
import 'package:new_words/providers/vocabulary_provider.dart';
import 'package:new_words/services/memories_service_v2.dart';
import 'package:new_words/services/mic_permission_service.dart';
import 'package:new_words/services/stories_service_v2.dart';
import 'package:new_words/services/stt_service.dart';
import 'package:new_words/services/tts_service.dart';
import 'package:new_words/services/vocabulary_service_v2.dart';
import 'package:new_words/theme/new_words_theme.dart';
import 'package:new_words/user_session.dart';
import 'package:new_words/utils/platform_info.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../../test/mocks/mock_app_logger.dart';

const _here = 'tool/listings';

/// The app's fonts have no Chinese and no phonetic letters. A device falls back
/// to its system fonts for them; a headless test needs the fallback by name.
const _fallbackFonts = ['Listing CJK', 'Listing Latin'];

final _now = DateTime.utc(2026, 12, 28, 9);

Map<String, dynamic> _json(String path) =>
    jsonDecode(File('$_here/$path').readAsStringSync()) as Map<String, dynamic>;

/// Declares one test per scene and language, each writing one raw capture.
void captureScenes(String profile) {
  final outDir = Platform.environment['LISTING_OUT']!;
  final captions = _json('captions.json');
  final settings = (_json('profiles.json')['profiles'] as Map)[profile] as Map;

  setUpAll(() async {
    dotenv.testLoad(fileInput: 'API_BASE_URL=https://listing.example.com\n');
    await _loadFonts('$outDir/fonts');
  });

  for (final language in captions.keys) {
    final fixture = _Fixture(_json('fixtures/$language.json'));
    for (final scene in (captions[language] as Map).keys) {
      testWidgets('$profile $language $scene', (tester) async {
        final stage = _Stage(tester, Locale(language), fixture, settings);
        await stage.play(scene as String);
        await stage.save('$outDir/raw/$profile-$language-$scene.png');
        await stage.close();
      });
    }
  }
}

Future<void> _loadFonts(String fallbackDir) async {
  Future<ByteData> file(String path) async =>
      ByteData.sublistView(await File(path).readAsBytes());

  final families = {
    'Nunito': [
      for (final weight in ['Regular', 'Bold', 'ExtraBold'])
        rootBundle.load('assets/fonts/Nunito-$weight.ttf'),
    ],
    'Baloo 2': [rootBundle.load('assets/fonts/Baloo2-ExtraBold.ttf')],
    'Space Mono': [
      for (final weight in ['Regular', 'Bold'])
        rootBundle.load('assets/fonts/SpaceMono-$weight.ttf'),
    ],
    'MaterialIcons': [rootBundle.load('fonts/MaterialIcons-Regular.otf')],
    for (final (index, name) in ['cjk', 'latin'].indexed)
      _fallbackFonts[index]: [
        for (final weight in ['regular', 'bold'])
          file('$fallbackDir/$name-$weight'),
      ],
  };
  for (final family in families.entries) {
    final loader = FontLoader(family.key);
    family.value.forEach(loader.addFont);
    await loader.load();
  }
}

/// The app theme, with the fallback fonts on every text style it defines.
ThemeData _theme() {
  final theme = newWordsLightTheme();
  TextStyle? text(TextStyle? style) =>
      style?.copyWith(fontFamilyFallback: _fallbackFonts);
  ButtonStyle? button(ButtonStyle? style) => style?.copyWith(
    textStyle: WidgetStateProperty.resolveWith(
      (states) => text(style.textStyle?.resolve(states)),
    ),
  );
  final input = theme.inputDecorationTheme;

  return theme.copyWith(
    textTheme: theme.textTheme.apply(fontFamilyFallback: _fallbackFonts),
    primaryTextTheme: theme.primaryTextTheme.apply(
      fontFamilyFallback: _fallbackFonts,
    ),
    appBarTheme: theme.appBarTheme.copyWith(
      titleTextStyle: text(theme.appBarTheme.titleTextStyle),
    ),
    dialogTheme: theme.dialogTheme.copyWith(
      titleTextStyle: text(theme.dialogTheme.titleTextStyle),
      contentTextStyle: text(theme.dialogTheme.contentTextStyle),
    ),
    inputDecorationTheme: input.copyWith(
      labelStyle: text(input.labelStyle),
      hintStyle: text(input.hintStyle),
      errorStyle: text(input.errorStyle),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: button(theme.elevatedButtonTheme.style),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: button(theme.filledButtonTheme.style),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: button(theme.outlinedButtonTheme.style),
    ),
    textButtonTheme: TextButtonThemeData(
      style: button(theme.textButtonTheme.style),
    ),
  );
}

/// One language's data, in the shape the server sends it.
class _Fixture {
  _Fixture(this._data);

  final Map<String, dynamic> _data;

  String get nativeLanguage => _data['nativeLanguage'] as String;
  String get learningLanguage => _data['learningLanguage'] as String;
  String get newWord => _data['newWord'] as String;
  String get lookupWord => _data['lookupWord'] as String;
  String get listenAnswer => _data['listenAnswer'] as String;
  Map<String, dynamic> get speak => _data['speak'] as Map<String, dynamic>;

  String get openedWord => (_data['wordList'] as List).first[0] as String;

  /// The list words have short explanations, so that a card shows the meaning
  /// and an example instead of headings.
  List<WordExplanation> get wordList => [
    for (final (index, [word as String, at as String, markdown as String])
        in (_data['wordList'] as List).cast<List>().indexed)
      _word(index, word, at, markdown, const []),
  ];

  List<Story> get stories => [
    for (final (index, story) in (_data['stories'] as List).indexed)
      Story(
        id: index + 1,
        userId: 1,
        content: story['content'] as String,
        storyWords: (story['words'] as List).join(','),
        learningLanguage: learningLanguage,
        firstReadAt: story['read'] == true
            ? _seconds(story['createdAt'] as String)
            : null,
        favoriteCount: 0,
        createdAt: _seconds(story['createdAt'] as String),
      ),
  ];

  List<String> get gradedWords =>
      ((_data['review'] as Map)['before'] as List).cast<String>();

  /// Today's queue: the graded words, the shown word, then words that no
  /// screenshot reaches.
  List<WordExplanation> get reviewQueue {
    final review = _data['review'] as Map;
    final words = [
      ...gradedWords,
      review['word'] as String,
      ...(_data['explanations'] as Map).keys.cast<String>(),
    ];
    return [
      for (var index = 0; index < (review['total'] as int); index++)
        explanation(words[index % words.length], '2026-12-20T10:00', id: index),
    ];
  }

  static int _seconds(String at) =>
      DateTime.parse('${at}Z').millisecondsSinceEpoch ~/ 1000;

  /// Writes the Markdown the server renders for a structured explanation
  /// (`LanguageService.RenderStructuredExplanation` in NewWords.Api).
  WordExplanation explanation(String word, String at, {int id = 0}) {
    final data = (_data['explanations'] as Map)[word] as Map<String, dynamic>;
    final headings = _data['headings'] as Map<String, dynamic>;
    final markdown = StringBuffer();
    final ranges = <SpeechRange>[];
    void spoken(String text) {
      final start = markdown.length;
      markdown.write(text);
      ranges.add(SpeechRange(start: start, end: markdown.length));
    }

    void heading(String key) => markdown.write('\n## ${headings[key]}\n');

    markdown.write('**');
    spoken(word);
    markdown.write('**\n\n/${data['ipa']}/\n');

    heading('meanings');
    final meanings = [
      for (final [title, text] in data['meanings'] as List)
        '### $title\n$text\n',
    ];
    markdown.write(meanings.join('\n'));

    heading('examples');
    for (final (index, [sentence, translation])
        in (data['examples'] as List).cast<List>().indexed) {
      markdown.write('${index > 0 ? '\n' : ''}${index + 1}. ');
      spoken(sentence as String);
      markdown.write('  \n   $translation\n');
    }

    final related = (data['related'] as List? ?? const []).cast<List>();
    if (related.isNotEmpty) heading('related');
    for (final (index, [term, note, example]) in related.indexed) {
      markdown.write('${index > 0 ? '\n' : ''}- **');
      spoken(term as String);
      markdown.write('** $note  \n  ');
      spoken(example as String);
      markdown.write('\n');
    }

    if (data['culture'] case final String culture) {
      heading('culture');
      markdown.write(culture);
    }

    return _word(id, word, at, markdown.toString().trimRight(), ranges);
  }

  WordExplanation _word(
    int id,
    String word,
    String at,
    String markdown,
    List<SpeechRange> ranges,
  ) => WordExplanation(
    id: id,
    wordCollectionId: 0,
    wordText: word,
    learningLanguage: learningLanguage,
    explanationLanguage: nativeLanguage,
    markdownExplanation: markdown,
    speechRanges: ranges,
    createdAt: _seconds(at),
    updatedAt: _seconds(at),
  );
}

/// The app on one device in one language, and the taps that lead to a scene.
class _Stage {
  _Stage(this.tester, this.locale, this.fixture, Map profile)
    : _size = Size(
        (profile['width'] as int).toDouble(),
        ((profile['height'] as int) - (profile['bandHeight'] as int))
            .toDouble(),
      ),
      _pixelRatio = (profile['pixelRatio'] as num).toDouble(),
      _isIOS = profile['platform'] == 'iOS';

  final WidgetTester tester;
  final Locale locale;
  final _Fixture fixture;
  final Size _size;
  final double _pixelRatio;
  final bool _isIOS;

  final _screen = GlobalKey();
  final _navigator = GlobalKey<NavigatorState>();
  final _tts = _FakeTts();
  final _stt = _FakeStt();

  AppLocalizations get _l10n => lookupAppLocalizations(locale);

  Future<void> play(String scene) async {
    await _open(scene);
    switch (scene) {
      case 'add-word':
        await _tap(find.byType(AddWordFab));
        await tester.enterText(find.byType(TextFormField), fixture.newWord);
      case 'word-list':
        break;
      case 'explanation':
        await _tap(find.text(fixture.openedWord).first);
      case 'story':
        await _openStory();
        // The sheet covers the lower half, so bring the story text up.
        await tester.ensureVisible(find.byType(SelectionArea));
        _tapWordInStory(fixture.lookupWord);
      case 'stories':
        await _tap(find.text(_l10n.storiesTab));
      case 'listen':
        await _openStory();
        await _listen();
      case 'review':
        await _review();
      case 'speak':
        await _openStory();
        await _speak();
      default:
        fail('captions.json has an unknown scene: $scene');
    }
    await _settle();
  }

  Future<void> _open(String scene) async {
    debugDefaultTargetPlatformOverride = _isIOS
        ? TargetPlatform.iOS
        : TargetPlatform.android;
    debugDisableShadows = false;
    EditableText.debugDeterministicCursor = true;
    tester.view
      ..physicalSize = _size
      ..devicePixelRatio = _pixelRatio;

    SharedPreferences.setMockInitialValues({});
    await GetIt.I.reset();
    GetIt.I.registerSingleton<TtsService>(_tts);
    UserSession()
      ..nativeLanguage = fixture.nativeLanguage
      ..currentLearningLanguage = fixture.learningLanguage
      ..userSettings = [
        UserSettings(
          id: 1,
          userId: 1,
          settingName: SettingKeys.timezone,
          settingValue: 'UTC',
        ),
      ];

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(
            create: (_) => VocabularyProvider(
              _FakeVocabulary(
                fixture,
                scene == 'explanation'
                    ? [
                        fixture.explanation(
                          fixture.openedWord,
                          '2026-12-27T21:40',
                        ),
                      ]
                    : fixture.wordList,
              ),
            ),
          ),
          ChangeNotifierProvider(
            create: (_) => StoriesProvider(_FakeStories(fixture)),
          ),
          ChangeNotifierProvider(
            create: (_) => MemoriesProvider(
              _FakeMemories(scene == 'review' ? fixture.reviewQueue : const []),
              clock: () => _now,
            ),
          ),
        ],
        child: RepaintBoundary(
          key: _screen,
          child: MaterialApp(
            navigatorKey: _navigator,
            debugShowCheckedModeBanner: false,
            theme: _theme(),
            locale: locale,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: LocaleProvider.supportedLocales,
            home: const MainMenuScreen(),
          ),
        ),
      ),
    );
    await _settle();
  }

  /// Lets animations end, and real file reads (the mascot) finish.
  Future<void> _settle() async {
    for (var round = 0; round < 4; round++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(seconds: 1));
    }
  }

  Future<void> _tap(Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pump();
    await tester.tap(finder);
    await _settle();
  }

  /// Puts the last button of a page just above the lower edge.
  Future<void> _scrollToEnd(Finder button) =>
      Scrollable.ensureVisible(tester.element(button), alignment: 0.96);

  Future<void> _openStory() async {
    _navigator.currentState!.push(
      MaterialPageRoute<void>(
        builder: (_) => StoryDetailScreen(
          story: fixture.stories.first,
          ttsService: _tts,
          sttService: _stt,
          permissions: _GrantedMic(_stt),
          platform: PlatformInfo.android,
        ),
      ),
    );
    await _settle();
  }

  void _tapWordInStory(String word) {
    TapGestureRecognizer? recognizer;
    for (final text in tester.widgetList<RichText>(
      find.descendant(
        of: find.byType(SelectionArea),
        matching: find.byType(RichText),
      ),
    )) {
      text.text.visitChildren((span) {
        if (span is TextSpan && span.text == word) {
          recognizer = span.recognizer as TapGestureRecognizer?;
        }
        return recognizer == null;
      });
    }
    recognizer!.onTap!();
  }

  /// Answers every sentence up to the wanted one, as a learner would.
  Future<void> _listen() async {
    await _tap(find.text(_l10n.practiceModeListen));
    final items = tester
        .widget<ListeningView>(find.byType(ListeningView))
        .items;
    for (final item in items) {
      await tester.enterText(find.byType(TextField), item.reference);
      await _tap(find.text(_l10n.listeningCheck));
      if (item.isCloze && item.reference == fixture.listenAnswer) {
        return _scrollToEnd(find.text(_l10n.listeningNext));
      }
      await _tap(find.text(_l10n.listeningNext));
    }
    fail('no sentence asks for "${fixture.listenAnswer}"');
  }

  Future<void> _speak() async {
    await _tap(find.text(_l10n.practiceModeSpeak));
    final items = tester.widget<SpeakingView>(find.byType(SpeakingView)).items;
    for (final ListeningItem item in items) {
      await _tap(find.text(_l10n.speakingRecord));
      final wanted = item.sentence.contains(fixture.speak['sentenceWith']);
      _stt.hear(wanted ? fixture.speak['heard'] as String : item.sentence);
      await _settle();
      if (wanted) return _scrollToEnd(find.text(_l10n.speakingNext));
      await _tap(find.text(_l10n.speakingNext));
    }
    fail('no sentence contains "${fixture.speak['sentenceWith']}"');
  }

  Future<void> _review() async {
    await _tap(find.text(_l10n.memoriesTab));
    await _tap(find.byType(DueReviewCard));
    for (var graded = 0; graded < fixture.gradedWords.length; graded++) {
      await _tap(find.text(_l10n.reviewShowExplanation));
      await _tap(find.text(_l10n.reviewGradeGotIt));
    }
    await _tap(find.text(_l10n.reviewShowExplanation));
  }

  Future<void> save(String path) async {
    final boundary =
        _screen.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    await tester.runAsync(() async {
      // toImage rounds the size up, so float noise would add a pixel row.
      final image = await boundary.toImage(pixelRatio: _pixelRatio - 1e-9);
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      final file = File(path);
      await file.parent.create(recursive: true);
      await file.writeAsBytes(png!.buffer.asUint8List());
    });
  }

  Future<void> close() async {
    await tester.pumpWidget(const SizedBox());
    await _settle();
    tester.view.reset();
    EditableText.debugDeterministicCursor = false;
    debugDisableShadows = true;
    debugDefaultTargetPlatformOverride = null;
  }
}

class _FakeVocabulary extends VocabularyServiceV2 {
  _FakeVocabulary(this._fixture, this._words) : super(VocabularyApiV2(Dio()));

  final _Fixture _fixture;
  final List<WordExplanation> _words;

  @override
  Future<PageData<WordExplanation>> listWords(
    int pageNumber,
    int pageSize,
  ) async => _page(_words);

  @override
  Future<LookupWordResponse> lookupWord(AddWordRequest request) async =>
      LookupWordResponse(
        explanation: _fixture.explanation(request.wordText, '2026-12-27T22:30'),
        inMyList: false,
      );
}

class _FakeStories extends StoriesServiceV2 {
  _FakeStories(this._fixture)
    : super(storiesApi: StoriesApiV2(Dio()), logger: MockAppLogger());

  final _Fixture _fixture;

  @override
  Future<PageData<Story>> getMyStories(int pageNumber, int pageSize) async =>
      _page(_fixture.stories);

  @override
  Future<void> markAsReadIfNeeded(Story story) async {}
}

class _FakeMemories extends MemoriesServiceV2 {
  _FakeMemories(this._due)
    : super(vocabularyApi: VocabularyApiV2(Dio()), logger: MockAppLogger());

  final List<WordExplanation> _due;

  @override
  Future<List<WordExplanation>> getSpacedRepetitionWords() async => const [];

  @override
  Future<DueReview> getDueReviews() async =>
      DueReview(dueTodayCount: _due.length, items: _due);

  @override
  Future<WordReviewState> gradeReview(int id, ReviewGrade grade) async =>
      WordReviewState(
        wordExplanationId: id,
        reviewLevel: 1,
        seenCount: 1,
        nextDueDate: 20261231,
      );
}

PageData<T> _page<T>(List<T> items) => PageData(
  dataList: items,
  totalCount: items.length,
  pageIndex: 1,
  pageSize: items.length,
);

class _FakeTts extends TtsService {
  @override
  bool get isSupported => true;

  @override
  Future<void> init({String? language}) async {}

  @override
  Future<List<String>> getLanguages() async => const ['en-US', 'es-ES'];

  @override
  Future<bool> isLanguageAvailable(String languageCode) async => true;

  @override
  Future<void> setSpeechRateMultiplier(double multiplier) async {}

  @override
  Future<TtsSpeakOutcome> speakAndWait(String text, {String? language}) async =>
      TtsSpeakOutcome.completed;

  @override
  Future<void> stop() async {}
}

class _FakeStt extends SttService {
  _FakeStt()
    : super(
        logger: MockAppLogger(),
        speech: SpeechToText.withMethodChannel(),
        platform: PlatformInfo.android,
      );

  SttListener? _listener;

  void hear(String text) => _listener!.onSttResult(text, isFinal: true);

  @override
  Future<SttInitResult> initialize() async => SttInitResult.ready;

  @override
  Future<bool> hasPermission() async => true;

  @override
  Future<String?> resolveLocaleId(String languageCode) async => languageCode;

  @override
  Future<SttStartResult> listen({required String localeId}) async =>
      SttStartResult.started;

  @override
  Future<void> stop() async {}

  @override
  Future<void> cancel() async {}

  @override
  void attach(SttListener listener) => _listener = listener;

  @override
  void detach(SttListener listener) => _listener = null;
}

class _GrantedMic extends MicPermissionService {
  _GrantedMic(SttService stt)
    : super(
        sttService: stt,
        logger: MockAppLogger(),
        platform: PlatformInfo.android,
      );

  @override
  Future<MicPermission> status() async => MicPermission.granted;

  @override
  Future<MicRequestOutcome> request() async => MicRequestOutcome.granted;
}
