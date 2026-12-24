import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mockito/mockito.dart';
import 'package:new_words/common/foundation/service_exceptions.dart';
import 'package:new_words/entities/review.dart';
import 'package:new_words/entities/word_explanation.dart';
import 'package:new_words/features/word_detail/presentation/word_detail_screen.dart';
import 'package:new_words/features/memories/presentation/daily_words_screen.dart';
import 'package:new_words/features/memories/presentation/memories_screen.dart';
import 'package:new_words/features/review/presentation/due_review_card.dart';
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
    await GetIt.I.reset();
    GetIt.I.registerSingleton<TtsService>(TtsService());
  });

  tearDown(() async => GetIt.I.reset());

  Widget wrap(MemoriesProvider provider, {Locale locale = const Locale('en')}) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: provider),
        ChangeNotifierProvider(
          create: (_) => VocabularyProvider(vocabularyService),
        ),
      ],
      child: MaterialApp(
        theme: newWordsTheme(),
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const MemoriesScreen(),
      ),
    );
  }

  WordExplanation word({
    String text = 'hedgehog',
    String markdown = 'A small animal.',
    int id = 1,
  }) {
    return WordExplanation(
      id: id,
      wordCollectionId: 1,
      wordText: text,
      learningLanguage: 'en',
      explanationLanguage: 'zh',
      markdownExplanation: markdown,
      createdAt: 1700000000,
      updatedAt: 1700000000,
    );
  }

  testWidgets('shows a spinner while memories are loading', (tester) async {
    final pending = Completer<List<WordExplanation>>();
    when(service.getSpacedRepetitionWords()).thenAnswer((_) => pending.future);

    await tester.pumpWidget(wrap(MemoriesProvider(service)));
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    pending.complete(<WordExplanation>[]);
    await tester.pumpAndSettle();
    expect(find.text('No memories yet'), findsOneWidget);
  });

  testWidgets('loads memories only once across dependency changes', (
    tester,
  ) async {
    when(
      service.getSpacedRepetitionWords(),
    ).thenAnswer((_) async => <WordExplanation>[]);
    final provider = MemoriesProvider(service);

    await tester.pumpWidget(wrap(provider, locale: const Locale('en')));
    await tester.pumpAndSettle();

    await tester.pumpWidget(wrap(provider, locale: const Locale('zh')));
    await tester.pumpAndSettle();
    await tester.pumpWidget(wrap(provider, locale: const Locale('ja')));
    await tester.pumpAndSettle();

    verify(service.getSpacedRepetitionWords()).called(1);
  });

  testWidgets('empty state keeps its copy and refresh action', (tester) async {
    when(
      service.getSpacedRepetitionWords(),
    ).thenAnswer((_) async => <WordExplanation>[]);

    await tester.pumpWidget(wrap(MemoriesProvider(service)));
    await tester.pumpAndSettle();

    expect(find.text('No memories yet'), findsOneWidget);
    expect(
      find.text(
        'Start learning words to see your spaced repetition memories here!',
      ),
      findsOneWidget,
    );
    expect(find.text('Refresh'), findsOneWidget);

    await tester.tap(find.text('Refresh'));
    await tester.pumpAndSettle();

    verify(service.getSpacedRepetitionWords()).called(2);
  });

  testWidgets('error state keeps its retry action', (tester) async {
    when(
      service.getSpacedRepetitionWords(),
    ).thenThrow(const ApiBusinessException('backend unavailable'));

    await tester.pumpWidget(wrap(MemoriesProvider(service)));
    await tester.pumpAndSettle();

    expect(find.text('Failed to load memories'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    verify(service.getSpacedRepetitionWords()).called(2);
  });

  testWidgets('renders the themed card and routes both card tap targets', (
    tester,
  ) async {
    final markdown = List.filled(151, 'a').join();
    final memory = word(markdown: markdown);
    when(
      service.getSpacedRepetitionWords(),
    ).thenAnswer((_) async => <WordExplanation>[memory]);
    when(
      service.getWordsFromDate(any),
    ).thenAnswer((_) async => <WordExplanation>[]);
    final provider = MemoriesProvider(service);
    final preview = '${markdown.substring(0, 150)}...';
    final title =
        '${provider.getSpacedRepetitionText(memory)} - ${memory.wordText}';

    await tester.pumpWidget(wrap(provider));
    await tester.pumpAndSettle();

    expect(find.text(title), findsOneWidget);
    expect(find.text(preview), findsOneWidget);
    expect(find.byTooltip('Report'), findsOneWidget);

    await tester.tap(find.text(title));
    await tester.pumpAndSettle();
    expect(find.byType(DailyWordsScreen), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text(preview));
    await tester.pumpAndSettle();
    expect(find.byType(WordDetailScreen), findsOneWidget);
  });

  testWidgets('pull to refresh reloads memories', (tester) async {
    final memory = word();
    when(
      service.getSpacedRepetitionWords(),
    ).thenAnswer((_) async => <WordExplanation>[memory]);
    final provider = MemoriesProvider(service);

    await tester.pumpWidget(wrap(provider));
    await tester.pumpAndSettle();

    await tester.drag(find.byType(ListView), const Offset(0, 300));
    await tester.pumpAndSettle();

    verify(service.getSpacedRepetitionWords()).called(2);
  });

  group('due card', () {
    void stubDue(int count) {
      when(service.getDueReviews()).thenAnswer(
        (_) async => DueReview(
          dueTodayCount: count,
          items: [for (var id = 1; id <= count; id++) word(id: id)],
        ),
      );
    }

    testWidgets('shows while memories load, when empty and when failed', (
      tester,
    ) async {
      stubDue(2);
      final pending = Completer<List<WordExplanation>>();
      when(
        service.getSpacedRepetitionWords(),
      ).thenAnswer((_) => pending.future);

      await tester.pumpWidget(wrap(MemoriesProvider(service)));
      await tester.pump();
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('2 words due today'), findsOneWidget);

      pending.complete([]);
      await tester.pumpAndSettle();
      expect(find.text('No memories yet'), findsOneWidget);
      expect(find.text('2 words due today'), findsOneWidget);

      when(
        service.getSpacedRepetitionWords(),
      ).thenThrow(const ApiBusinessException('backend unavailable'));
      stubDue(1);
      await tester.tap(find.text('Refresh'));
      await tester.pumpAndSettle();
      expect(find.text('Failed to load memories'), findsOneWidget);
      expect(find.text('1 word due today'), findsOneWidget);
    });

    testWidgets('leaves the empty state usable on a short screen', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(640, 300);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      stubDue(1);
      when(service.getSpacedRepetitionWords()).thenAnswer((_) async => []);

      await tester.pumpWidget(wrap(MemoriesProvider(service)));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      await tester.ensureVisible(find.text('Refresh'));
    });

    testWidgets('is hidden without the endpoint and when nothing is due', (
      tester,
    ) async {
      final memory = word();
      when(
        service.getSpacedRepetitionWords(),
      ).thenAnswer((_) async => [memory]);
      when(
        service.getDueReviews(),
      ).thenThrow(const ApiBusinessException('Client error (404)'));
      final provider = MemoriesProvider(service);

      await tester.pumpWidget(wrap(provider));
      await tester.pumpAndSettle();
      expect(find.byType(DueReviewCard), findsNothing);
      expect(find.text(memory.markdownExplanation), findsOneWidget);

      // Pull to refresh also reloads the queue.
      stubDue(0);
      await tester.drag(find.byType(ListView), const Offset(0, 300));
      await tester.pumpAndSettle();
      expect(provider.dueReview, isNotNull);
      expect(find.byType(DueReviewCard), findsNothing);
      expect(find.text(memory.markdownExplanation), findsOneWidget);
    });

    testWidgets('retry recovers a failed first load', (tester) async {
      when(
        service.getSpacedRepetitionWords(),
      ).thenThrow(const ApiBusinessException('offline'));
      when(
        service.getDueReviews(),
      ).thenThrow(const ApiBusinessException('offline'));
      await tester.pumpWidget(wrap(MemoriesProvider(service)));
      await tester.pumpAndSettle();
      expect(find.byType(DueReviewCard), findsNothing);

      when(service.getSpacedRepetitionWords()).thenAnswer((_) async => []);
      stubDue(1);
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      expect(find.text('1 word due today'), findsOneWidget);
    });
  });
}
