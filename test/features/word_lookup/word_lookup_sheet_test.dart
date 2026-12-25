import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:mockito/mockito.dart';
import 'package:new_words/apis/vocabulary_api_v2.dart';
import 'package:new_words/common/constants/api_constants.dart';
import 'package:new_words/common/constants/setting_keys.dart';
import 'package:new_words/common/foundation/foundation.dart';
import 'package:new_words/entities/add_word_request.dart';
import 'package:new_words/entities/lookup_word_response.dart';
import 'package:new_words/entities/page_data.dart';
import 'package:new_words/entities/user_settings.dart';
import 'package:new_words/entities/word_explanation.dart';
import 'package:new_words/features/word_lookup/widgets/word_lookup_sheet.dart';
import 'package:new_words/generated/app_localizations.dart';
import 'package:new_words/providers/vocabulary_provider.dart';
import 'package:new_words/services/tts_service.dart';
import 'package:new_words/services/vocabulary_service_v2.dart';
import 'package:new_words/theme/new_words_theme.dart';
import 'package:new_words/user_session.dart';

import '../../apis/vocabulary_api_v2_test.mocks.dart';
import '../../helpers/text_span_finder.dart';

class _LookupService extends VocabularyServiceV2 {
  _LookupService({required this.result}) : super(VocabularyApiV2(Dio()));

  LookupWordResponse result;
  Completer<LookupWordResponse>? lookupGate;
  Object? lookupFailure;
  int lookupCount = 0;
  int addCount = 0;

  @override
  Future<LookupWordResponse> lookupWord(AddWordRequest request) async {
    lookupCount++;
    final failure = lookupFailure;
    if (failure != null) throw failure;
    final gate = lookupGate;
    if (gate != null) return gate.future;
    return result;
  }

  @override
  Future<Map<String, dynamic>> addWordRaw(AddWordRequest request) async {
    addCount++;
    return result.explanation.toJson()..['status'] = 0;
  }

  @override
  Future<PageData<WordExplanation>> listWords(
    int pageNumber,
    int pageSize,
  ) async {
    return PageData<WordExplanation>(
      dataList: const [],
      totalCount: 0,
      pageIndex: pageNumber,
      pageSize: pageSize,
    );
  }
}

class _LookupTtsService extends TtsService {
  _LookupTtsService({this.supported = true});

  final bool supported;
  final List<String> spoken = [];

  @override
  bool get isSupported => supported;

  @override
  Future<void> init({String? language}) async {}

  @override
  Future<List<String>> getLanguages() async => const [];

  @override
  Future<void> speak(String text, {String? language}) async {
    spoken.add(text);
  }
}

void main() {
  late WordExplanation explanation;

  setUpAll(() {
    dotenv.testLoad(mergeWith: {'PAGE_SIZE': '20'});
  });

  setUp(() {
    UserSession().currentLearningLanguage = 'en';
    UserSession().nativeLanguage = 'zh';
    UserSession().userSettings = [
      UserSettings(
        id: 1,
        userId: 1,
        settingName: SettingKeys.timezone,
        settingValue: 'America/New_York',
      ),
    ];
    explanation = WordExplanation(
      id: 7,
      wordCollectionId: 3,
      wordText: 'calm',
      learningLanguage: 'en',
      explanationLanguage: 'zh',
      markdownExplanation: '- **A calm river.** — 一条平静的河',
      createdAt: 1700000000,
      updatedAt: 1700000000,
    );
  });

  tearDown(() {
    UserSession().currentLearningLanguage = null;
    UserSession().nativeLanguage = null;
    UserSession().userSettings = null;
  });

  Widget wrap({
    required VocabularyProvider provider,
    required TtsService tts,
    ThemeData? theme,
  }) {
    return MaterialApp(
      theme: theme ?? newWordsTheme(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: WordLookupSheet(
          word: 'calm',
          vocabularyProvider: provider,
          ttsService: tts,
        ),
      ),
    );
  }

  testWidgets('shows loading, then explanation and TTS controls', (
    tester,
  ) async {
    final service = _LookupService(
      result: LookupWordResponse(explanation: explanation, inMyList: false),
    );
    final gate = Completer<LookupWordResponse>();
    service.lookupGate = gate;
    final provider = VocabularyProvider(service);
    final tts = _LookupTtsService();

    await tester.pumpWidget(wrap(provider: provider, tts: tts));
    await tester.pump();
    expect(find.byKey(const Key('word_lookup_loading')), findsOneWidget);

    gate.complete(service.result);
    await tester.pumpAndSettle();

    expect(
      find.textContaining('A calm river.', findRichText: true),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.volume_up), findsOneWidget);
    expect(find.text('Add to my words'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.volume_up));
    await tester.pump();
    expect(tts.spoken, ['A calm river.']);
  });

  testWidgets('uses the palette accent for links in both themes', (
    tester,
  ) async {
    final styledExplanation = WordExplanation(
      id: explanation.id,
      wordCollectionId: explanation.wordCollectionId,
      wordText: explanation.wordText,
      learningLanguage: explanation.learningLanguage,
      explanationLanguage: explanation.explanationLanguage,
      markdownExplanation:
          '# [heading](lookup:heading)\n\n'
          '**[bold](lookup:bold)** means calm.',
      createdAt: explanation.createdAt,
      updatedAt: explanation.updatedAt,
    );

    for (final theme in [newWordsLightTheme(), newWordsDarkTheme()]) {
      final service = _LookupService(
        result: LookupWordResponse(
          explanation: styledExplanation,
          inMyList: false,
        ),
      );
      final provider = VocabularyProvider(service);

      await tester.pumpWidget(
        wrap(provider: provider, tts: _LookupTtsService(), theme: theme),
      );
      await tester.pumpAndSettle();

      final markdown = tester.widget<MarkdownBody>(find.byType(MarkdownBody));
      final linkStyle = markdown.styleSheet!.a!;
      final colors =
          Theme.of(
            tester.element(find.byType(WordLookupSheet)),
          ).newWordsPalette;

      expect(linkStyle.color, colors.accent);
      expect(linkStyle.fontSize, isNull);
      expect(linkStyle.fontWeight, isNull);
      expect(linkStyle.decoration, TextDecoration.none);

      TextSpan? findSpan(String text) {
        for (final selectable in tester.widgetList<SelectableText>(
          find.byType(SelectableText),
        )) {
          final textSpan = selectable.textSpan;
          if (textSpan == null) continue;
          final span = findTextSpan(textSpan, text);
          if (span != null) return span;
        }
        return null;
      }

      final headingSpan = findSpan('heading');
      final boldSpan = findSpan('bold');
      final h1Style = markdown.styleSheet!.h1!;

      expect(headingSpan, isNotNull);
      expect(headingSpan!.recognizer, isA<TapGestureRecognizer>());
      expect(headingSpan.style?.fontSize, h1Style.fontSize);
      expect(headingSpan.style?.fontWeight, h1Style.fontWeight);
      expect(headingSpan.style?.color, colors.accent);

      expect(boldSpan, isNotNull);
      expect(boldSpan!.recognizer, isA<TapGestureRecognizer>());
      expect(boldSpan.style?.fontWeight, FontWeight.w800);
      expect(boldSpan.style?.color, colors.accent);
    }
  });

  testWidgets('adds a loaded word and changes the action to Added', (
    tester,
  ) async {
    final service = _LookupService(
      result: LookupWordResponse(explanation: explanation, inMyList: false),
    );
    final provider = VocabularyProvider(service);

    await tester.pumpWidget(wrap(provider: provider, tts: _LookupTtsService()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add to my words'));
    await tester.pumpAndSettle();

    expect(service.addCount, 1);
    expect(find.text('Added'), findsOneWidget);
    expect(find.text('Add to my words'), findsNothing);
  });

  testWidgets('posts the configured timezone only when adding', (tester) async {
    final dio = MockDio();
    when(
      dio.post(any, data: anyNamed('data'), options: anyNamed('options')),
    ).thenAnswer(
      (invocation) async => Response(
        requestOptions: RequestOptions(path: '/test'),
        statusCode: 200,
        data: {
          'successful': true,
          'data':
              invocation.positionalArguments.single ==
                      ApiConstants.vocabularyLookup
              ? {'explanation': explanation.toJson(), 'inMyList': false}
              : {...explanation.toJson(), 'status': 0},
        },
      ),
    );
    when(
      dio.get(
        any,
        queryParameters: anyNamed('queryParameters'),
        options: anyNamed('options'),
      ),
    ).thenAnswer(
      (_) async => Response(
        requestOptions: RequestOptions(path: '/test'),
        statusCode: 200,
        data: {
          'successful': true,
          'data': {'dataList': <dynamic>[], 'totalCount': 0},
        },
      ),
    );
    final provider = VocabularyProvider(
      VocabularyServiceV2(VocabularyApiV2(dio)),
    );

    await tester.pumpWidget(wrap(provider: provider, tts: _LookupTtsService()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add to my words'));
    await tester.pumpAndSettle();

    verify(
      dio.post(
        ApiConstants.vocabularyLookup,
        data: {
          'wordText': 'calm',
          'learningLanguage': 'en',
          'explanationLanguage': 'zh',
        },
        options: anyNamed('options'),
      ),
    ).called(1);
    verify(
      dio.post(
        ApiConstants.vocabularyAdd,
        data: {
          'wordText': 'calm',
          'learningLanguage': 'en',
          'explanationLanguage': 'zh',
          'localTimezone': 'America/New_York',
        },
        options: anyNamed('options'),
      ),
    ).called(1);
    expect(find.text('Added'), findsOneWidget);
  });

  testWidgets('renders an already-owned lookup as Added', (tester) async {
    final service = _LookupService(
      result: LookupWordResponse(explanation: explanation, inMyList: true),
    );
    final provider = VocabularyProvider(service);

    await tester.pumpWidget(
      wrap(provider: provider, tts: _LookupTtsService(supported: false)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Added'), findsOneWidget);
    expect(find.text('Add to my words'), findsNothing);
    final button = tester.widget<FilledButton>(
      find.ancestor(
        of: find.text('Added'),
        matching: find.byType(FilledButton),
      ),
    );
    expect(button.onPressed, isNull);
  });

  testWidgets('replaces the server message of a known lookup error', (tester) async {
    final service = _LookupService(
        result: LookupWordResponse(explanation: explanation, inMyList: false),
      )
      ..lookupFailure = const ApiBusinessException(
        'Lookup limit reached. Try again later.',
        backendErrorCode: 42903,
      );
    final provider = VocabularyProvider(service);

    await tester.pumpWidget(wrap(provider: provider, tts: _LookupTtsService()));
    await tester.pumpAndSettle();

    expect(
      find.text('Too many requests. Please try again later.'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('word_lookup_error')), findsOneWidget);
    expect(find.text('Add to my words'), findsNothing);
  });
}
