import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mockito/mockito.dart';
import 'package:new_words/common/foundation/service_exceptions.dart';
import 'package:new_words/entities/word_explanation.dart';
import 'package:new_words/features/memories/presentation/daily_words_screen.dart';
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
    await GetIt.I.reset();
    GetIt.I.registerSingleton<TtsService>(TtsService());
  });

  tearDown(() async => GetIt.I.reset());

  final referenceWord = WordExplanation(
    id: 1,
    wordCollectionId: 1,
    wordText: 'hedgehog',
    learningLanguage: 'en',
    explanationLanguage: 'zh',
    markdownExplanation: 'a small animal',
    createdAt: 1700000000,
    updatedAt: 1700000000,
  );

  Widget wrap(MemoriesProvider provider) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: provider),
        ChangeNotifierProvider(
          create: (_) => VocabularyProvider(vocabularyService),
        ),
      ],
      child: MaterialApp(
        theme: newWordsTheme(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: DailyWordsScreen(referenceWord: referenceWord),
      ),
    );
  }

  WordExplanation word({
    String text = 'river',
    String markdown = 'A flowing body of water.',
    int id = 2,
    String? providerModelName,
  }) {
    return WordExplanation(
      id: id,
      wordCollectionId: 1,
      wordText: text,
      learningLanguage: 'en',
      explanationLanguage: 'zh',
      markdownExplanation: markdown,
      createdAt: referenceWord.createdAt,
      updatedAt: referenceWord.updatedAt,
      providerModelName: providerModelName,
    );
  }

  testWidgets('shows a spinner while daily words are loading', (tester) async {
    final pending = Completer<List<WordExplanation>>();
    when(service.getWordsFromDate(any)).thenAnswer((_) => pending.future);

    await tester.pumpWidget(wrap(MemoriesProvider(service)));
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    pending.complete(<WordExplanation>[]);
    await tester.pumpAndSettle();
    expect(find.text('No words found'), findsOneWidget);
  });

  testWidgets('empty state keeps its copy and refresh action', (tester) async {
    when(
      service.getWordsFromDate(any),
    ).thenAnswer((_) async => <WordExplanation>[]);

    await tester.pumpWidget(wrap(MemoriesProvider(service)));
    await tester.pumpAndSettle();

    expect(find.text('No words found'), findsOneWidget);
    expect(find.text('No words were learned on this date.'), findsOneWidget);
    expect(find.text('Refresh'), findsOneWidget);

    await tester.tap(find.text('Refresh'));
    await tester.pumpAndSettle();

    verify(service.getWordsFromDate(any)).called(2);
  });

  testWidgets('error state keeps its retry action', (tester) async {
    when(
      service.getWordsFromDate(any),
    ).thenThrow(const ApiBusinessException('backend unavailable'));

    await tester.pumpWidget(wrap(MemoriesProvider(service)));
    await tester.pumpAndSettle();

    expect(find.text('Failed to load words'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    verify(service.getWordsFromDate(any)).called(2);
  });

  testWidgets('loads the reference date and renders the daily words card', (
    tester,
  ) async {
    final markdown = List.filled(201, 'b').join();
    final words = <WordExplanation>[
      word(markdown: markdown, providerModelName: 'test-model'),
      word(text: 'stone', id: 3),
    ];
    when(service.getWordsFromDate(any)).thenAnswer((_) async => words);
    final provider = MemoriesProvider(service);
    final preview = '${markdown.substring(0, 200)}...';

    await tester.pumpWidget(wrap(provider));
    await tester.pumpAndSettle();

    verify(service.getWordsFromDate(referenceWord.learnedDate)).called(1);
    expect(find.text(provider.selectedDateString), findsOneWidget);
    expect(find.text('2 words learned'), findsOneWidget);
    expect(find.text(preview), findsOneWidget);
    expect(find.text('Generated by: test-model'), findsOneWidget);
    expect(find.byTooltip('Report'), findsWidgets);
    expect(find.text('river'), findsOneWidget);
    expect(find.text('stone'), findsOneWidget);
  });

  testWidgets('daily word rows navigate to word detail', (tester) async {
    final dailyWord = word();
    when(
      service.getWordsFromDate(any),
    ).thenAnswer((_) async => <WordExplanation>[dailyWord]);

    await tester.pumpWidget(wrap(MemoriesProvider(service)));
    await tester.pumpAndSettle();
    await tester.tap(find.text(dailyWord.wordText));
    await tester.pumpAndSettle();

    expect(find.byType(WordDetailScreen), findsOneWidget);
  });

  testWidgets('pull to refresh reloads daily words', (tester) async {
    when(
      service.getWordsFromDate(any),
    ).thenAnswer((_) async => <WordExplanation>[word()]);

    await tester.pumpWidget(wrap(MemoriesProvider(service)));
    await tester.pumpAndSettle();

    await tester.drag(find.byType(ListView), const Offset(0, 300));
    await tester.pumpAndSettle();

    verify(service.getWordsFromDate(any)).called(2);
  });
}
