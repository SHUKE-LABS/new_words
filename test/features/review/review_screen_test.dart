import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mockito/mockito.dart';
import 'package:new_words/common/foundation/service_exceptions.dart';
import 'package:new_words/entities/explanations_response.dart';
import 'package:new_words/entities/review.dart';
import 'package:new_words/entities/word_explanation.dart';
import 'package:new_words/features/memories/presentation/memories_screen.dart';
import 'package:new_words/features/review/presentation/due_review_card.dart';
import 'package:new_words/features/review/presentation/review_screen.dart';
import 'package:new_words/features/word_detail/presentation/word_detail_screen.dart';
import 'package:new_words/generated/app_localizations.dart';
import 'package:new_words/providers/memories_provider.dart';
import 'package:new_words/providers/vocabulary_provider.dart';
import 'package:new_words/services/tts_service.dart';
import 'package:new_words/theme/new_words_theme.dart';
import 'package:provider/provider.dart';

import '../../providers/memories_provider_test.mocks.dart';
import '../../providers/vocabulary_provider_test.mocks.dart';

void main() {
  late MockMemoriesServiceV2 service;
  late MockVocabularyServiceV2 vocabularyService;

  setUpAll(() {
    dotenv.testLoad(fileInput: 'API_BASE_URL=https://test.example.com\n');
  });

  setUp(() async {
    service = MockMemoriesServiceV2();
    vocabularyService = MockVocabularyServiceV2();
    when(service.getSpacedRepetitionWords()).thenAnswer((_) async => []);
    await GetIt.I.reset();
    GetIt.I.registerSingleton<TtsService>(TtsService());
  });

  tearDown(() async => GetIt.I.reset());

  WordExplanation word(int id) => WordExplanation(
    id: id,
    wordCollectionId: id,
    wordText: 'word-$id',
    learningLanguage: 'en',
    explanationLanguage: 'zh',
    markdownExplanation: 'meaning-$id',
    createdAt: 1700000000,
    updatedAt: 1700000000,
    reviewLevel: 1,
    seenCount: 2,
  );

  void stubDue(List<WordExplanation> items) {
    when(service.getDueReviews()).thenAnswer(
      (_) async => DueReview(dueTodayCount: items.length, items: items),
    );
  }

  WordReviewState graded(int id) => WordReviewState(
    wordExplanationId: id,
    reviewLevel: 2,
    seenCount: 3,
    nextDueDate: 20270101,
    lastGradedDate: 20261225,
  );

  Finder explanation(int id) =>
      find.textContaining('meaning-$id', findRichText: true);

  /// Shows the Memories tab with [due] as today's queue.
  Future<void> pumpMemories(
    WidgetTester tester,
    List<WordExplanation> due,
  ) async {
    stubDue(due);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => MemoriesProvider(service)),
          ChangeNotifierProvider(
            create: (_) => VocabularyProvider(vocabularyService),
          ),
        ],
        child: MaterialApp(
          theme: newWordsTheme(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const MemoriesScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Opens a queue of [count] words from the Memories tab.
  Future<void> openQueue(WidgetTester tester, int count) async {
    await pumpMemories(tester, [for (var id = 1; id <= count; id++) word(id)]);
    await tester.tap(find.byType(DueReviewCard));
    await tester.pumpAndSettle();
  }

  Future<void> reveal(WidgetTester tester) async {
    await tester.tap(find.text('Show explanation'));
    await tester.pumpAndSettle();
  }

  void expectHidden(int id) {
    expect(find.text('word-$id'), findsOneWidget);
    expect(explanation(id), findsNothing);
    expect(find.text('Again'), findsNothing);
    expect(find.text('Got it'), findsNothing);
    expect(find.byTooltip('Report'), findsNothing);
  }

  testWidgets('hides the explanation and the grades until asked', (
    tester,
  ) async {
    await openQueue(tester, 2);

    expect(find.text('Review · 1 of 2'), findsOneWidget);
    expectHidden(1);

    await reveal(tester);

    expect(explanation(1), findsOneWidget);
    expect(find.text('Again'), findsOneWidget);
    expect(find.text('Got it'), findsOneWidget);
    expect(find.text('Show explanation'), findsNothing);
    // The review state is for cards opened outside a review.
    expect(find.textContaining('Seen'), findsNothing);
    verifyNever(vocabularyService.getExplanationsForWord(any, any, any));
  });

  testWidgets('each grade is sent and moves on, then the queue closes', (
    tester,
  ) async {
    await openQueue(tester, 2);
    when(
      service.gradeReview(1, ReviewGrade.again),
    ).thenAnswer((_) async => graded(1));
    when(
      service.gradeReview(2, ReviewGrade.gotIt),
    ).thenAnswer((_) async => graded(2));

    await reveal(tester);
    await tester.tap(find.text('Again'));
    await tester.pumpAndSettle();
    verify(service.gradeReview(1, ReviewGrade.again)).called(1);
    expect(find.text('Review · 2 of 2'), findsOneWidget);
    expectHidden(2);

    stubDue([]);
    await reveal(tester);
    await tester.tap(find.text('Got it'));
    await tester.pumpAndSettle();
    verify(service.gradeReview(2, ReviewGrade.gotIt)).called(1);
    expect(find.byType(ReviewScreen), findsNothing);
    expect(find.byType(DueReviewCard), findsNothing);
    expect(find.text('Review complete'), findsOneWidget);
  });

  testWidgets('a grade that was not saved stays on the word', (tester) async {
    await openQueue(tester, 2);
    when(
      service.gradeReview(any, any),
    ).thenThrow(const ApiBusinessException('not saved'));

    await reveal(tester);
    await tester.tap(find.text('Got it'));
    await tester.pumpAndSettle();
    expect(find.text('not saved'), findsOneWidget);
    expect(find.text('Review · 1 of 2'), findsOneWidget);
    expect(explanation(1), findsOneWidget);

    when(
      service.gradeReview(1, ReviewGrade.gotIt),
    ).thenAnswer((_) async => graded(1));
    await tester.tap(find.text('Got it'));
    await tester.pumpAndSettle();
    expect(find.text('Review · 2 of 2'), findsOneWidget);
  });

  testWidgets('takes one grade while a save is running', (tester) async {
    await openQueue(tester, 1);
    final pending = Completer<WordReviewState>();
    when(service.gradeReview(any, any)).thenAnswer((_) => pending.future);

    await reveal(tester);
    await tester.tap(find.text('Got it'));
    await tester.pump();
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
    expect(
      tester.widget<OutlinedButton>(find.byType(OutlinedButton)).onPressed,
      isNull,
    );

    pending.complete(graded(1));
    await tester.pumpAndSettle();
    verify(service.gradeReview(any, any)).called(1);
    expect(find.byType(MemoriesScreen), findsOneWidget);
  });

  testWidgets('leaving early reloads the count, and again after a late save', (
    tester,
  ) async {
    await openQueue(tester, 2);
    final pending = Completer<WordReviewState>();
    when(service.gradeReview(any, any)).thenAnswer((_) => pending.future);
    await reveal(tester);
    await tester.tap(find.text('Got it'));
    await tester.pump();

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('2 words due today'), findsOneWidget);
    verify(service.getDueReviews()).called(2); // Opening, then leaving.

    stubDue([word(2)]);
    pending.complete(graded(1));
    await tester.pumpAndSettle();
    expect(find.text('1 word due today'), findsOneWidget);
  });

  group('set as preferred', () {
    /// Opens word 1 from the Memories list and prefers its explanation 2.
    Future<void> preferSecondExplanation(WidgetTester tester) async {
      final second = WordExplanation(
        id: 2,
        wordCollectionId: 1,
        wordText: 'word-1',
        learningLanguage: 'en',
        explanationLanguage: 'zh',
        markdownExplanation: 'meaning-2',
        createdAt: 1700000000,
        updatedAt: 1700000000,
      );
      when(
        service.getSpacedRepetitionWords(),
      ).thenAnswer((_) async => [word(1)]);
      when(vocabularyService.getExplanationsForWord(any, any, any)).thenAnswer(
        (_) async => ExplanationsResponse(
          explanations: [word(1), second],
          userDefaultExplanationId: 1,
        ),
      );
      await pumpMemories(tester, [word(1)]);
      stubDue([second]);

      await tester.tap(explanation(1));
      await tester.pumpAndSettle();
      final next = find.descendant(
        of: find.byType(WordDetailScreen),
        matching: find.byIcon(Icons.chevron_right),
      );
      await tester.ensureVisible(next);
      await tester.tap(next);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Set as Preferred'));
      await tester.tap(find.text('Set as Preferred'));
      await tester.pumpAndSettle();
    }

    testWidgets('grades a queued word under its new explanation', (
      tester,
    ) async {
      when(
        vocabularyService.switchDefaultExplanation(any, any),
      ).thenAnswer((_) async {});
      when(service.gradeReview(any, any)).thenAnswer((_) async => graded(2));

      await preferSecondExplanation(tester);
      verify(service.getDueReviews()).called(2); // Opening, then switching.

      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.byType(DueReviewCard));
      await tester.pumpAndSettle();
      await reveal(tester);
      await tester.tap(find.text('Got it'));
      await tester.pumpAndSettle();

      verify(service.gradeReview(2, ReviewGrade.gotIt)).called(1);
      verifyNever(service.gradeReview(1, any));
    });

    testWidgets('a failed switch does not reload the queue', (tester) async {
      when(
        vocabularyService.switchDefaultExplanation(any, any),
      ).thenThrow(const ApiBusinessException('not switched'));

      await preferSecondExplanation(tester);

      expect(find.textContaining('not switched'), findsOneWidget);
      verify(service.getDueReviews()).called(1);
    });
  });
}
