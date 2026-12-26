import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:new_words/entities/explanations_response.dart';
import 'package:new_words/entities/word_explanation.dart';
import 'package:new_words/features/add_word/widgets/add_word_fab.dart';
import 'package:new_words/features/word_detail/presentation/word_detail_screen.dart';
import 'package:new_words/features/word_detail/widgets/tts_markdown_builder.dart';
import 'package:new_words/features/word_lookup/widgets/word_lookup_sheet.dart';
import 'package:new_words/generated/app_localizations.dart';
import 'package:new_words/providers/vocabulary_provider.dart';
import 'package:new_words/services/tts_service.dart';
import 'package:new_words/services/vocabulary_service_v2.dart';
import 'package:new_words/theme/new_words_theme.dart';
import 'package:provider/provider.dart';

const _confirmation = 'This is now your preferred explanation';
const _card = Key('word_detail_card');
const _navigator = Key('word_detail_version_navigator');

const _mobile = TargetPlatformVariant({
  TargetPlatform.android,
  TargetPlatform.iOS,
});

class _FakeVocabularyService extends Fake implements VocabularyServiceV2 {
  _FakeVocabularyService(this.explanations);

  final List<WordExplanation> explanations;
  final List<int> saved = [];
  Completer<void>? saveGate;
  Object? saveFailure;

  @override
  Future<ExplanationsResponse> getExplanationsForWord(
    int wordCollectionId,
    String learningLanguage,
    String explanationLanguage,
  ) async => ExplanationsResponse(
    explanations: explanations,
    userDefaultExplanationId: 1,
  );

  @override
  Future<void> switchDefaultExplanation(
    int wordCollectionId,
    int explanationId,
  ) async {
    saved.add(explanationId);
    await saveGate?.future;
    final failure = saveFailure;
    if (failure != null) throw failure;
  }
}

class _RecordingTtsService extends TtsService {
  final List<String> spoken = [];

  @override
  bool get isSupported => true;

  @override
  Future<void> init({String? language}) async {}

  @override
  Future<List<String>> getLanguages() async => const [];

  @override
  Future<TtsVoiceAvailability> checkVoiceAvailability(
    String languageCode,
  ) async => TtsVoiceAvailability.available;

  @override
  Future<void> speak(String text, {String? language}) async => spoken.add(text);

  @override
  Future<void> stop() async {}
}

/// Long enough to scroll on every size used here.
WordExplanation _explanation(int id) => WordExplanation(
  id: id,
  wordCollectionId: 7,
  wordText: 'calm',
  learningLanguage: 'en',
  explanationLanguage: 'zh',
  markdownExplanation: [
    '第$id个解释',
    '- **The sea is calm.** 海面平静',
    for (var line = 0; line < 40; line++) '这是用来滚动页面的一段说明文字',
  ].join('\n\n'),
  createdAt: 1700000000,
  updatedAt: 1700000000,
);

void main() {
  late _RecordingTtsService tts;

  setUpAll(() {
    dotenv.testLoad(fileInput: 'API_BASE_URL=https://test.example.com\n');
  });

  setUp(() async {
    await GetIt.I.reset();
    tts = _RecordingTtsService();
    GetIt.I.registerSingleton<TtsService>(tts);
  });

  tearDown(() async => GetIt.I.reset());

  /// Opens the word page over a home route, with [count] explanations of which
  /// the first is preferred.
  Future<_FakeVocabularyService> open(
    WidgetTester tester, {
    int count = 3,
    WordReview? review,
    Size size = const Size(360, 640),
    double bottomInset = 0,
  }) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = size
      ..padding = FakeViewPadding(bottom: bottomInset)
      ..viewPadding = FakeViewPadding(bottom: bottomInset);
    addTearDown(tester.view.reset);

    final service = _FakeVocabularyService([
      for (var id = 1; id <= count; id++) _explanation(id),
    ]);
    await tester.pumpWidget(
      ChangeNotifierProvider<VocabularyProvider>(
        create: (_) => VocabularyProvider(service),
        child: MaterialApp(
          theme: newWordsTheme(),
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(body: Text('home')),
        ),
      ),
    );
    tester
        .state<NavigatorState>(find.byType(Navigator))
        .push(
          MaterialPageRoute<void>(
            builder: (_) => WordDetailScreen(
              wordExplanation: _explanation(1),
              review: review,
            ),
          ),
        );
    await tester.pumpAndSettle();
    return service;
  }

  /// Swipes from a point on the selectable text of the explanation.
  Future<void> swipe(WidgetTester tester, double dx) async {
    await tester.flingFrom(const Offset(180, 400), Offset(dx, 0), 1000);
    await tester.pumpAndSettle();
  }

  /// Screen position of [word] in the selectable text.
  Offset centreOf(WidgetTester tester, String word) {
    for (final state in tester.stateList<EditableTextState>(
      find.byType(EditableText),
    )) {
      final editable = state.renderEditable;
      final start = editable.plainText.indexOf(word);
      if (start < 0) continue;
      final box = editable
          .getBoxesForSelection(
            TextSelection(baseOffset: start, extentOffset: start + word.length),
          )
          .first;
      return editable.localToGlobal(box.toRect().center);
    }
    throw StateError('"$word" is not on the page');
  }

  double scrollOffset(WidgetTester tester) => tester
      .state<ScrollableState>(
        find
            .descendant(
              of: find.byType(SingleChildScrollView),
              matching: find.byType(Scrollable),
            )
            .first,
      )
      .position
      .pixels;

  Future<void> scrollToEnd(WidgetTester tester) async {
    final position = tester
        .state<ScrollableState>(
          find
              .descendant(
                of: find.byType(SingleChildScrollView),
                matching: find.byType(Scrollable),
              )
              .first,
        )
        .position;
    position.jumpTo(position.maxScrollExtent);
    await tester.pumpAndSettle();
  }

  void expectShown(int id, {required int of}) {
    expect(find.textContaining('第$id个解释', findRichText: true), findsOneWidget);
    expect(find.text('$id/$of'), findsOneWidget);
  }

  final solidHeart = find.byIcon(Icons.favorite);
  final outlineHeart = find.byIcon(Icons.favorite_border);

  group('preferred heart', () {
    testWidgets('is solid only on the preferred explanation', (tester) async {
      await open(tester);
      final colors = tester
          .element(find.byType(WordDetailScreen))
          .newWordsPalette;

      expect(
        find.descendant(of: find.byType(AppBar), matching: solidHeart),
        findsOneWidget,
      );
      expect(tester.widget<Icon>(solidHeart).color, colors.danger);
      expect(outlineHeart, findsNothing);

      await swipe(tester, -150);
      expect(solidHeart, findsNothing);
      expect(tester.widget<Icon>(outlineHeart).color, colors.muted);
    });

    testWidgets('is absent with one explanation', (tester) async {
      await open(tester, count: 1);

      expect(solidHeart, findsNothing);
      expect(outlineHeart, findsNothing);
    });

    testWidgets('saves the choice, turns solid and confirms', (tester) async {
      final service = await open(tester);
      await swipe(tester, -150);

      await tester.tap(outlineHeart);
      await tester.pumpAndSettle();

      expect(service.saved, [2]);
      expect(solidHeart, findsOneWidget);
      expect(find.text(_confirmation), findsOneWidget);
    });

    testWidgets('stays outline and reports a failed request', (tester) async {
      final service = await open(tester);
      service.saveFailure = StateError('unavailable');
      await swipe(tester, -150);

      await tester.tap(outlineHeart);
      await tester.pumpAndSettle();

      expect(outlineHeart, findsOneWidget);
      expect(find.textContaining('Failed to update default'), findsOneWidget);
      expect(find.text(_confirmation), findsNothing);

      // The failure must not leave the button blocked.
      service.saveFailure = null;
      await tester.tap(outlineHeart);
      await tester.pumpAndSettle();
      expect(service.saved, [2, 2]);
      expect(solidHeart, findsOneWidget);
    });

    testWidgets('confirms without a request when already solid', (
      tester,
    ) async {
      final service = await open(tester);

      await tester.tap(solidHeart);
      await tester.pumpAndSettle();

      expect(service.saved, isEmpty);
      expect(solidHeart, findsOneWidget);
      expect(find.text(_confirmation), findsOneWidget);
    });

    testWidgets('marks the tapped explanation when a swipe follows the tap', (
      tester,
    ) async {
      final service = await open(tester);
      service.saveGate = Completer<void>();
      await swipe(tester, -150);
      await tester.tap(outlineHeart);
      await tester.tap(outlineHeart);
      await tester.pump();
      await swipe(tester, -150);
      expectShown(3, of: 3);

      service.saveGate!.complete();
      await tester.pumpAndSettle();
      expect(service.saved, [2]);
      expect(outlineHeart, findsOneWidget);

      await swipe(tester, 150);
      expectShown(2, of: 3);
      expect(solidHeart, findsOneWidget);
    });
  });

  group('swipe', () {
    testWidgets('left loops forward through the explanations', (tester) async {
      await open(tester);

      for (final id in [2, 3, 1]) {
        await swipe(tester, -150);
        expectShown(id, of: 3);
      }
    }, variant: _mobile);

    testWidgets('right loops back through the explanations', (tester) async {
      await open(tester);

      for (final id in [3, 2, 1]) {
        await swipe(tester, 150);
        expectShown(id, of: 3);
      }
    }, variant: _mobile);

    testWidgets('shows the new explanation from its top', (tester) async {
      await open(tester);
      await tester.dragFrom(const Offset(180, 400), const Offset(0, -300));
      await tester.pumpAndSettle();
      expect(scrollOffset(tester), greaterThan(0));
      expectShown(1, of: 3);

      await swipe(tester, -150);

      expect(scrollOffset(tester), 0);
      expectShown(2, of: 3);
    }, variant: _mobile);

    testWidgets('does nothing with one explanation', (tester) async {
      await open(tester, count: 1);

      await swipe(tester, -150);

      expect(find.textContaining('第1个解释', findRichText: true), findsOneWidget);
      expect(find.byKey(_navigator), findsNothing);
    });

    testWidgets('does nothing in a review, which has no heart either', (
      tester,
    ) async {
      await open(
        tester,
        review: WordReview(position: 1, total: 2, onGrade: (_) async => true),
      );
      await tester.tap(find.text('Show explanation'));
      await tester.pumpAndSettle();

      await swipe(tester, -150);

      expect(find.textContaining('第1个解释', findRichText: true), findsOneWidget);
      expect(find.byKey(_navigator), findsNothing);
      expect(solidHeart, findsNothing);
      expect(outlineHeart, findsNothing);
    });

    testWidgets('from the left edge on iOS goes back', (tester) async {
      await open(tester);

      // Inside both the back gesture's strip and the card.
      final cardLeft = tester.getTopLeft(find.byKey(_card)).dx;
      await tester.flingFrom(Offset(cardLeft + 2, 400), const Offset(250, 0), 1000);
      await tester.pumpAndSettle();

      expect(find.byType(WordDetailScreen), findsNothing);
      expect(find.text('home'), findsOneWidget);
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
  });

  testWidgets('taps still reach the words and speakers under the swipe area', (
    tester,
  ) async {
    await open(tester);

    await tester.tap(
      find
          .descendant(
            of: find.byType(TtsMarkdownWidget),
            matching: find.byIcon(Icons.volume_up),
          )
          .first,
    );
    await tester.pumpAndSettle();
    expect(tts.spoken, ['The sea is calm.']);

    await tester.tapAt(centreOf(tester, 'sea'));
    await tester.pumpAndSettle();
    expect(find.byType(WordLookupSheet), findsOneWidget);
  }, variant: _mobile);

  for (final size in const [Size(360, 640), Size(320, 568)]) {
    for (final count in [1, 3]) {
      testWidgets(
        'nothing is covered at ${size.width}x${size.height} with $count',
        (tester) async {
          await open(tester, size: size, count: count, bottomInset: 34);

          final actions = find.descendant(
            of: find.byType(AppBar),
            matching: find.byType(IconButton),
          );
          // Back, practice, report and refresh, plus the heart.
          expect(actions, findsNWidgets(count > 1 ? 5 : 4));
          for (final action in actions.evaluate()) {
            final rect = tester.getRect(find.byWidget(action.widget));
            expect(rect.left, greaterThanOrEqualTo(0));
            expect(rect.right, lessThanOrEqualTo(size.width));
          }

          await scrollToEnd(tester);
          final fabTop = tester.getRect(find.byType(AddWordFab)).top;
          expect(tester.getRect(find.byKey(_card)).bottom, lessThan(fabTop));
          if (count > 1) {
            expect(
              tester.getRect(find.byKey(_navigator)).bottom,
              lessThan(fabTop),
            );
          }
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
}
