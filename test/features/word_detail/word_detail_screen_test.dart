import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:get_it/get_it.dart';
import 'package:new_words/apis/vocabulary_api_v2.dart';
import 'package:new_words/common/widgets/hedgehog.dart';
import 'package:new_words/entities/explanations_response.dart';
import 'package:new_words/entities/word_explanation.dart';
import 'package:new_words/features/add_word/widgets/add_word_fab.dart';
import 'package:new_words/features/word_detail/presentation/word_detail_screen.dart';
import 'package:new_words/generated/app_localizations.dart';
import 'package:new_words/providers/vocabulary_provider.dart';
import 'package:new_words/services/tts_service.dart';
import 'package:new_words/services/vocabulary_service_v2.dart';
import 'package:new_words/theme/new_words_theme.dart';
import 'package:new_words/utils/platform_info.dart';
import 'package:provider/provider.dart';

import '../../helpers/text_span_finder.dart';

class _FakeVocabularyService extends VocabularyServiceV2 {
  _FakeVocabularyService({required this.response})
    : super(VocabularyApiV2(Dio()));

  ExplanationsResponse response;
  Completer<void>? explanationGate;
  Object? switchFailure;
  int? switchedExplanationId;

  @override
  Future<ExplanationsResponse> getExplanationsForWord(
    int wordCollectionId,
    String learningLanguage,
    String explanationLanguage,
  ) async {
    final gate = explanationGate;
    if (gate != null) await gate.future;
    return response;
  }

  @override
  Future<void> switchDefaultExplanation(
    int wordCollectionId,
    int explanationId,
  ) async {
    final failure = switchFailure;
    if (failure != null) throw failure;
    switchedExplanationId = explanationId;
  }
}

class _RecordingTtsService extends TtsService {
  _RecordingTtsService({super.platform = PlatformInfo.current});

  bool supported = true;
  final List<String> spoken = [];
  int stopCount = 0;
  int availabilityChecks = 0;
  int installerCalls = 0;
  TtsVoiceAvailability availability = TtsVoiceAvailability.available;
  bool installerOpened = true;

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

  @override
  Future<TtsVoiceAvailability> checkVoiceAvailability(
    String languageCode,
  ) async {
    availabilityChecks++;
    return availability;
  }

  @override
  Future<bool> launchTtsDataInstaller() async {
    installerCalls++;
    return installerOpened;
  }

  @override
  Future<void> stop() async {
    stopCount++;
  }
}

void main() {
  setUpAll(() {
    dotenv.testLoad(fileInput: 'API_BASE_URL=https://test.example.com\n');
  });

  late _RecordingTtsService tts;

  setUp(() async {
    await GetIt.I.reset();
    tts = _RecordingTtsService();
    GetIt.I.registerSingleton<TtsService>(tts);
  });

  tearDown(() async => GetIt.I.reset());

  WordExplanation explanation({
    required int id,
    required String word,
    required String markdown,
    String? model,
    String learningLanguage = 'en',
  }) {
    return WordExplanation(
      id: id,
      wordCollectionId: 7,
      wordText: word,
      learningLanguage: learningLanguage,
      explanationLanguage: 'zh',
      markdownExplanation: markdown,
      createdAt: 1700000000,
      updatedAt: 1700000000,
      providerModelName: model,
    );
  }

  Widget wrap({
    required WordExplanation initial,
    required _FakeVocabularyService service,
    ThemeData? theme,
    PlatformInfo platform = PlatformInfo.current,
  }) {
    return ChangeNotifierProvider<VocabularyProvider>(
      create: (_) => VocabularyProvider(service),
      child: MaterialApp(
        theme: theme ?? newWordsTheme(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: WordDetailScreen(wordExplanation: initial, platform: platform),
      ),
    );
  }

  Future<void> pumpDetail(
    WidgetTester tester, {
    required WordExplanation initial,
    required _FakeVocabularyService service,
    ThemeData? theme,
    PlatformInfo platform = PlatformInfo.current,
  }) async {
    await tester.pumpWidget(
      wrap(
        initial: initial,
        service: service,
        theme: theme,
        platform: platform,
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
    'shows the passed explanation immediately, then selects default',
    (tester) async {
      final initial = explanation(
        id: 1,
        word: 'calm',
        markdown: 'initial explanation body',
      );
      final preferred = explanation(
        id: 2,
        word: 'calm',
        markdown: 'preferred explanation body',
      );
      final service = _FakeVocabularyService(
        response: ExplanationsResponse(
          explanations: [initial, preferred],
          userDefaultExplanationId: preferred.id,
        ),
      )..explanationGate = Completer<void>();

      await tester.pumpWidget(wrap(initial: initial, service: service));
      await tester.pump();

      expect(
        find.textContaining('initial explanation body', findRichText: true),
        findsOneWidget,
      );
      expect(find.byTooltip('Report'), findsOneWidget);
      expect(
        find.textContaining('preferred explanation body', findRichText: true),
        findsNothing,
      );

      service.explanationGate!.complete();
      await tester.pumpAndSettle();

      expect(
        find.textContaining('preferred explanation body', findRichText: true),
        findsOneWidget,
      );
      expect(find.text('2/2'), findsOneWidget);
    },
  );

  testWidgets('hides version and preferred controls for a single explanation', (
    tester,
  ) async {
    final only = explanation(
      id: 1,
      word: 'single',
      markdown: 'one explanation',
    );
    final service = _FakeVocabularyService(
      response: ExplanationsResponse(
        explanations: [only],
        userDefaultExplanationId: only.id,
      ),
    );

    await pumpDetail(tester, initial: only, service: service);

    expect(find.text('1/1'), findsNothing);
    expect(find.text('Preferred'), findsNothing);
    expect(find.text('Set as Preferred'), findsNothing);
  });

  testWidgets(
    'wraps version navigation and switches the preferred explanation',
    (tester) async {
      final first = explanation(
        id: 1,
        word: 'river',
        markdown: 'first explanation',
      );
      final second = explanation(
        id: 2,
        word: 'river',
        markdown: 'second explanation',
      );
      final service = _FakeVocabularyService(
        response: ExplanationsResponse(
          explanations: [first, second],
          userDefaultExplanationId: first.id,
        ),
      );

      await pumpDetail(tester, initial: first, service: service);
      expect(find.text('1/2'), findsOneWidget);
      expect(find.text('Preferred'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.chevron_left));
      await tester.pump();
      expect(find.text('2/2'), findsOneWidget);
      expect(
        find.textContaining('second explanation', findRichText: true),
        findsOneWidget,
      );
      expect(find.text('Set as Preferred'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.chevron_right));
      await tester.pump();
      expect(find.text('1/2'), findsOneWidget);
      expect(
        find.textContaining('first explanation', findRichText: true),
        findsOneWidget,
      );

      await tester.tap(find.byIcon(Icons.chevron_left));
      await tester.pump();
      await tester.tap(find.text('Set as Preferred'));
      await tester.pumpAndSettle();
      expect(service.switchedExplanationId, second.id);
      expect(find.text('Default explanation updated'), findsOneWidget);
    },
  );

  testWidgets('reports a preferred explanation update failure', (tester) async {
    final first = explanation(
      id: 1,
      word: 'bright',
      markdown: 'first explanation',
    );
    final second = explanation(
      id: 2,
      word: 'bright',
      markdown: 'second explanation',
    );
    final service = _FakeVocabularyService(
      response: ExplanationsResponse(
        explanations: [first, second],
        userDefaultExplanationId: first.id,
      ),
    )..switchFailure = StateError('switch unavailable');

    await pumpDetail(tester, initial: first, service: service);
    await tester.tap(find.byIcon(Icons.chevron_right));
    await tester.pump();
    await tester.tap(find.text('Set as Preferred'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Failed to update default'), findsOneWidget);
  });

  testWidgets('keeps word and sentence TTS inside the selectable card', (
    tester,
  ) async {
    final word = explanation(
      id: 1,
      word: 'calm',
      markdown: 'A definition.\n- **The river is calm today.** — 平静',
    );
    final service = _FakeVocabularyService(
      response: ExplanationsResponse(
        explanations: [word],
        userDefaultExplanationId: word.id,
      ),
    );

    await pumpDetail(tester, initial: word, service: service);

    expect(find.byKey(const Key('word_detail_card')), findsOneWidget);
    expect(find.byType(Hedgehog), findsOneWidget);
    expect(find.byTooltip('Pronounce word'), findsOneWidget);
    expect(find.byType(SelectableText), findsWidgets);
    expect(find.byIcon(Icons.volume_up), findsNWidgets(3));

    await tester.tap(find.byTooltip('Pronounce word'));
    await tester.tap(find.byIcon(Icons.volume_up).at(1));
    await tester.pump();
    await tester.tap(find.byIcon(Icons.volume_up).last);
    await tester.pump();

    expect(tts.spoken, contains('calm'));
    expect(tts.spoken, contains('The river is calm today.'));
    expect(tts.spoken, contains('A definition.'));
    expect(tts.availabilityChecks, 3);
  });

  testWidgets('shows retry guidance when the voice query fails', (
    tester,
  ) async {
    tts.availability = TtsVoiceAvailability.queryFailed;
    final word = explanation(
      id: 1,
      word: 'quiet',
      markdown: 'quiet explanation',
    );
    final service = _FakeVocabularyService(
      response: ExplanationsResponse(
        explanations: [word],
        userDefaultExplanationId: word.id,
      ),
    );

    await pumpDetail(tester, initial: word, service: service);
    await tester.tap(find.byTooltip('Pronounce word'));
    await tester.pump();

    expect(
      find.text("We couldn't check installed voices. Try again."),
      findsOneWidget,
    );
    expect(tts.spoken, isEmpty);
  });

  testWidgets('offers cancel without launching when a voice is missing', (
    tester,
  ) async {
    tts.availability = TtsVoiceAvailability.missing;
    final word = explanation(
      id: 1,
      word: 'quiet',
      markdown: 'quiet explanation',
    );
    final service = _FakeVocabularyService(
      response: ExplanationsResponse(
        explanations: [word],
        userDefaultExplanationId: word.id,
      ),
    );

    await pumpDetail(
      tester,
      initial: word,
      service: service,
      platform: PlatformInfo.android,
    );
    await tester.tap(find.byTooltip('Pronounce word'));
    await tester.pumpAndSettle();
    expect(find.text('Voice not installed'), findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);
    expect(find.textContaining('English'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(tts.installerCalls, 0);
    expect(tts.spoken, isEmpty);
  });

  testWidgets('names a regional learning language in missing voice guidance', (
    tester,
  ) async {
    tts.availability = TtsVoiceAvailability.missing;
    final word = explanation(
      id: 1,
      word: 'quiet',
      markdown: 'quiet explanation',
      learningLanguage: 'zh-TW',
    );
    final service = _FakeVocabularyService(
      response: ExplanationsResponse(
        explanations: [word],
        userDefaultExplanationId: word.id,
      ),
    );

    await pumpDetail(
      tester,
      initial: word,
      service: service,
      platform: PlatformInfo.android,
    );
    await tester.tap(find.byTooltip('Pronounce word'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Chinese (Traditional)'), findsOneWidget);
    expect(find.textContaining('Chinese (Simplified)'), findsNothing);
  });

  testWidgets(
    'rechecks after Android recovery and speaks only when available',
    (tester) async {
      tts.availability = TtsVoiceAvailability.missing;
      final word = explanation(
        id: 1,
        word: 'quiet',
        markdown: 'quiet explanation',
      );
      final service = _FakeVocabularyService(
        response: ExplanationsResponse(
          explanations: [word],
          userDefaultExplanationId: word.id,
        ),
      );

      await pumpDetail(
        tester,
        initial: word,
        service: service,
        platform: PlatformInfo.android,
      );
      await tester.tap(find.byTooltip('Pronounce word'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Install voice'));
      await tester.pumpAndSettle();

      expect(tts.installerCalls, 1);
      expect(tts.spoken, isEmpty);

      await tester.tap(find.byTooltip('Pronounce word'));
      await tester.pumpAndSettle();
      expect(find.text('Voice not installed'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      tts.availability = TtsVoiceAvailability.available;
      await tester.tap(find.byTooltip('Pronounce word'));
      await tester.pumpAndSettle();

      expect(tts.availabilityChecks, 3);
      expect(tts.spoken, ['quiet']);
    },
  );

  testWidgets('shows Android manual guidance when the installer fails', (
    tester,
  ) async {
    tts.availability = TtsVoiceAvailability.missing;
    tts.installerOpened = false;
    final word = explanation(
      id: 1,
      word: 'quiet',
      markdown: 'quiet explanation',
    );
    final service = _FakeVocabularyService(
      response: ExplanationsResponse(
        explanations: [word],
        userDefaultExplanationId: word.id,
      ),
    );

    await pumpDetail(
      tester,
      initial: word,
      service: service,
      platform: PlatformInfo.android,
    );
    await tester.tap(find.byTooltip('Pronounce word'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Install voice'));
    await tester.pump();

    expect(
      find.textContaining('voice installer could not be opened'),
      findsOneWidget,
    );
    expect(tts.spoken, isEmpty);
  });

  testWidgets('gives iOS Settings guidance without opening it', (tester) async {
    tts.availability = TtsVoiceAvailability.missing;
    final word = explanation(
      id: 1,
      word: 'quiet',
      markdown: 'quiet explanation',
    );
    final service = _FakeVocabularyService(
      response: ExplanationsResponse(
        explanations: [word],
        userDefaultExplanationId: word.id,
      ),
    );

    await pumpDetail(
      tester,
      initial: word,
      service: service,
      platform: PlatformInfo.ios,
    );
    await tester.tap(find.byTooltip('Pronounce word'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Settings > Accessibility'), findsOneWidget);
    expect(tts.installerCalls, 0);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(tts.spoken, isEmpty);
  });

  testWidgets('uses the palette accent for links in both themes', (
    tester,
  ) async {
    for (final theme in [newWordsLightTheme(), newWordsDarkTheme()]) {
      final word = explanation(
        id: 1,
        word: 'calm',
        markdown: '# heading\n\n**bold** means calm.',
      );
      final service = _FakeVocabularyService(
        response: ExplanationsResponse(
          explanations: [word],
          userDefaultExplanationId: word.id,
        ),
      );

      await pumpDetail(tester, initial: word, service: service, theme: theme);

      final markdown = tester.widget<MarkdownBody>(find.byType(MarkdownBody));
      final linkStyle = markdown.styleSheet!.a!;
      final colors = Theme.of(
        tester.element(find.byType(WordDetailScreen)),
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
      final headingStyle = markdown.styleSheet!.h1!;

      expect(headingSpan, isNotNull);
      expect(headingSpan!.recognizer, isA<TapGestureRecognizer>());
      expect(headingSpan.style?.fontSize, headingStyle.fontSize);
      expect(headingSpan.style?.fontWeight, headingStyle.fontWeight);
      expect(headingSpan.style?.color, colors.accent);

      expect(boldSpan, isNotNull);
      expect(boldSpan!.recognizer, isA<TapGestureRecognizer>());
      expect(boldSpan.style?.fontWeight, FontWeight.w800);
      expect(boldSpan.style?.color, colors.accent);
    }
  });

  testWidgets('uses selectable fallback markdown when TTS is unavailable', (
    tester,
  ) async {
    tts.supported = false;
    final word = explanation(
      id: 1,
      word: 'quiet',
      markdown: 'fallback explanation',
    );
    final service = _FakeVocabularyService(
      response: ExplanationsResponse(
        explanations: [word],
        userDefaultExplanationId: word.id,
      ),
    );

    await pumpDetail(tester, initial: word, service: service);

    expect(find.byTooltip('Pronounce word'), findsNothing);
    expect(find.byIcon(Icons.volume_up), findsNothing);
    expect(find.text('fallback explanation'), findsOneWidget);
    expect(find.byType(SelectableText), findsWidgets);
  });

  testWidgets(
    'renders the generated-by footer and preserves the replacing FAB',
    (tester) async {
      final word = explanation(
        id: 1,
        word: 'model',
        markdown: 'model explanation',
        model: 'test-model',
      );
      final service = _FakeVocabularyService(
        response: ExplanationsResponse(
          explanations: [word],
          userDefaultExplanationId: word.id,
        ),
      );

      await pumpDetail(tester, initial: word, service: service);

      expect(find.text('Generated by: test-model'), findsOneWidget);
      final fab = tester.widget<AddWordFab>(find.byType(AddWordFab));
      expect(fab.replacePage, isTrue);
    },
  );

  testWidgets('stops TTS when the detail screen is disposed', (tester) async {
    final word = explanation(id: 1, word: 'stop', markdown: 'stop explanation');
    final service = _FakeVocabularyService(
      response: ExplanationsResponse(
        explanations: [word],
        userDefaultExplanationId: word.id,
      ),
    );

    await pumpDetail(tester, initial: word, service: service);
    expect(tts.stopCount, 0);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();

    expect(tts.stopCount, 1);
  });

  testWidgets('ellipsizes a long word with the supported speaker at 320px', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final word = explanation(
      id: 1,
      word: 'supercalifragilisticexpialidociousword',
      markdown: 'long word explanation',
    );
    final service = _FakeVocabularyService(
      response: ExplanationsResponse(
        explanations: [word],
        userDefaultExplanationId: word.id,
      ),
    );

    await pumpDetail(tester, initial: word, service: service);

    final wordText = tester.widget<Text>(
      find.byKey(const Key('word_detail_card_word')),
    );
    expect(wordText.maxLines, 1);
    expect(wordText.overflow, TextOverflow.ellipsis);
    expect(find.byTooltip('Pronounce word'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
