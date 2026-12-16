import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:new_words/entities/page_data.dart';
import 'package:new_words/entities/word_explanation.dart';
import 'package:new_words/features/new_words_list/presentation/new_words_list_screen.dart';
import 'package:new_words/features/new_words_list/presentation/widgets/word_list_greeting.dart';
import 'package:new_words/features/new_words_list/presentation/widgets/word_list.dart';
import 'package:new_words/features/word_detail/presentation/word_detail_screen.dart';
import 'package:new_words/generated/app_localizations.dart';
import 'package:new_words/providers/memories_provider.dart';
import 'package:new_words/providers/vocabulary_provider.dart';
import 'package:new_words/services/tts_service.dart';
import 'package:new_words/theme/new_words_theme.dart';
import 'package:new_words/user_session.dart';
import 'package:provider/provider.dart';

import '../../providers/memories_provider_test.mocks.dart';
import '../../providers/vocabulary_provider_test.mocks.dart';
import 'word_list_test.mocks.dart';

@GenerateMocks([VocabularyProvider])
void main() {
  late MockVocabularyProvider vocabulary;
  late MockMemoriesServiceV2 memoriesService;

  setUpAll(() {
    dotenv.testLoad(mergeWith: {'PAGE_SIZE': '20'});
  });

  setUp(() async {
    vocabulary = MockVocabularyProvider();
    memoriesService = MockMemoriesServiceV2();
    await GetIt.I.reset();
    GetIt.I.registerSingleton<TtsService>(TtsService());
  });

  tearDown(() async => GetIt.I.reset());

  WordExplanation word({
    required int id,
    required DateTime updatedAt,
    String text = 'word',
    String markdown = 'Preview',
  }) {
    final timestamp = updatedAt.millisecondsSinceEpoch ~/ 1000;
    return WordExplanation(
      id: id,
      wordCollectionId: id,
      wordText: text,
      learningLanguage: 'en',
      explanationLanguage: 'zh',
      markdownExplanation: markdown,
      createdAt: timestamp,
      updatedAt: timestamp,
    );
  }

  void stubVocabulary({
    required List<WordExplanation> words,
    bool isLoading = false,
    bool canLoadMore = false,
  }) {
    when(vocabulary.words).thenReturn(words);
    when(vocabulary.isLoadingList).thenReturn(isLoading);
    when(vocabulary.listError).thenReturn(null);
    when(vocabulary.canLoadMore).thenReturn(canLoadMore);
    when(vocabulary.isRefreshing).thenReturn(false);
    when(vocabulary.shouldScrollToTop).thenReturn(false);
    when(vocabulary.fetchWords()).thenAnswer((_) async {});
    when(vocabulary.fetchWords(loadMore: true)).thenAnswer((_) async {});
  }

  Widget wrap({
    required List<WordExplanation> words,
    bool isLoading = false,
    bool canLoadMore = false,
    MemoriesProvider? memories,
    VoidCallback? onOpenMemories,
  }) {
    stubVocabulary(
      words: words,
      isLoading: isLoading,
      canLoadMore: canLoadMore,
    );

    Widget app = MaterialApp(
      theme: newWordsTheme(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: NewWordsListScreen(onOpenMemories: onOpenMemories),
    );

    if (memories != null) {
      app = ChangeNotifierProvider<MemoriesProvider>.value(
        value: memories,
        child: app,
      );
    }

    return ChangeNotifierProvider<VocabularyProvider>.value(
      value: vocabulary,
      child: app,
    );
  }

  testWidgets('loads the list once only when empty and idle', (tester) async {
    stubVocabulary(words: const []);

    await tester.pumpWidget(wrap(words: const []));
    await tester.pumpAndSettle();

    verify(vocabulary.fetchWords()).called(1);
  });

  testWidgets('does not load the list while the first request is active', (
    tester,
  ) async {
    stubVocabulary(words: const [], isLoading: true);

    await tester.pumpWidget(wrap(words: const [], isLoading: true));
    await tester.pump();

    verifyNever(vocabulary.fetchWords());
  });

  testWidgets(
    'renders the greeting, date headers, time, preview and paginates with header offset',
    (tester) async {
      final longPreview = 'a' * 81;
      final words = [
        word(
          id: 1,
          updatedAt: DateTime(2024, 6, 3, 9, 41),
          text: 'first',
          markdown: longPreview,
        ),
        word(id: 2, updatedAt: DateTime(2024, 6, 3, 8, 15), text: 'second'),
        ...List.generate(
          28,
          (index) => word(
            id: index + 3,
            updatedAt: DateTime(2024, 6, 2, 7, 0),
            text: 'word-$index',
          ),
        ),
      ];
      when(
        memoriesService.getSpacedRepetitionWords(),
      ).thenAnswer((_) async => [words.first]);
      final memories = MemoriesProvider(memoriesService);

      await tester.pumpWidget(
        wrap(words: words, canLoadMore: true, memories: memories),
      );
      await tester.pumpAndSettle();

      expect(find.byType(WordListGreeting), findsOneWidget);
      expect(find.text('1 word due today'), findsOneWidget);
      expect(find.text('2024-06-03'), findsOneWidget);
      expect(find.text('2024-06-02'), findsOneWidget);
      expect(find.text('9:41'), findsOneWidget);
      final previews = tester.widgetList<MarkdownBody>(
        find.byType(MarkdownBody),
      );
      expect(previews.first.data, '${longPreview.substring(0, 80)}...');
      expect(find.byTooltip('Report'), findsWidgets);

      await tester.drag(find.byType(ListView), const Offset(0, -5000));
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      verify(vocabulary.fetchWords(loadMore: true)).called(1);
    },
  );

  testWidgets('pull-to-refresh calls fetchWords without pagination', (
    tester,
  ) async {
    final words = [
      word(id: 1, updatedAt: DateTime(2024, 6, 3, 9, 41)),
      ...List.generate(
        10,
        (index) => word(id: index + 2, updatedAt: DateTime(2024, 6, 2, 7, 0)),
      ),
    ];

    await tester.pumpWidget(wrap(words: words));
    await tester.pumpAndSettle();

    await tester.drag(find.byType(ListView), const Offset(0, 400));
    await tester.pumpAndSettle();

    verify(vocabulary.fetchWords()).called(1);
    verifyNever(vocabulary.fetchWords(loadMore: true));
  });

  testWidgets('tapping a card forwards the word to its navigation callback', (
    tester,
  ) async {
    final tapped = <int>[];
    final listWord = word(id: 7, updatedAt: DateTime(2024, 6, 3));
    final controller = ScrollController();

    await tester.pumpWidget(
      MaterialApp(
        theme: newWordsTheme(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: WordList(
            words: [listWord],
            onItemTap: (value) => tapped.add(value.id),
            onDelete: (_) async => true,
            onRefresh: () async {},
            scrollController: controller,
          ),
        ),
      ),
    );
    addTearDown(controller.dispose);
    await tester.pumpAndSettle();

    await tester.tap(find.text('word'));
    expect(tapped, [7]);
  });

  testWidgets('tapping a card navigates to that word detail screen', (
    tester,
  ) async {
    final listWord = word(id: 7, updatedAt: DateTime(2024, 6, 3));

    await tester.pumpWidget(wrap(words: [listWord]));
    await tester.pumpAndSettle();

    await tester.tap(find.text('word'));
    await tester.pumpAndSettle();

    final detail = tester.widget<WordDetailScreen>(
      find.byType(WordDetailScreen),
    );
    expect(detail.wordExplanation.id, listWord.id);
    expect(detail.wordExplanation.wordText, listWord.wordText);
  });

  testWidgets('re-adding an existing word scrolls to the top and resets flag', (
    tester,
  ) async {
    final service = MockVocabularyServiceV2();
    final existingWords = List.generate(
      20,
      (index) => word(
        id: index + 1,
        updatedAt: DateTime(2024, 6, 3).subtract(Duration(hours: index)),
        text: 'word-$index',
      ),
    );
    when(service.listWords(any, any)).thenAnswer(
      (_) async => PageData<WordExplanation>(
        dataList: existingWords,
        totalCount: existingWords.length,
        pageIndex: 1,
        pageSize: existingWords.length,
      ),
    );
    final provider = VocabularyProvider(service);
    UserSession().currentLearningLanguage = 'en';
    UserSession().nativeLanguage = 'zh';
    addTearDown(() {
      UserSession().currentLearningLanguage = null;
      UserSession().nativeLanguage = null;
      provider.dispose();
    });

    await tester.pumpWidget(
      ChangeNotifierProvider<VocabularyProvider>.value(
        value: provider,
        child: MaterialApp(
          theme: newWordsTheme(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const NewWordsListScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, -2000));
    await tester.pump();

    final refreshed = existingWords.first.toJson()..['status'] = 0;
    when(service.addWordRaw(any)).thenAnswer((_) async => refreshed);
    await provider.addNewWord(existingWords.first.wordText);
    await tester.pump();
    await tester.pump();

    final scrollable = tester.state<ScrollableState>(find.byType(Scrollable));
    expect(scrollable.position.pixels, 0);
    expect(provider.shouldScrollToTop, isFalse);
  });

  testWidgets('greeting opens the Memories tab callback', (tester) async {
    var openedMemories = false;
    final dueWord = word(id: 1, updatedAt: DateTime(2024, 6, 3));
    when(
      memoriesService.getSpacedRepetitionWords(),
    ).thenAnswer((_) async => [dueWord]);

    await tester.pumpWidget(
      wrap(
        words: [dueWord],
        memories: MemoriesProvider(memoriesService),
        onOpenMemories: () => openedMemories = true,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('1 word due today'));
    expect(openedMemories, isTrue);
  });

  testWidgets('zero due words do not retrigger the memories load', (
    tester,
  ) async {
    when(
      memoriesService.getSpacedRepetitionWords(),
    ).thenAnswer((_) async => <WordExplanation>[]);
    final memories = MemoriesProvider(memoriesService);
    final listWord = word(id: 1, updatedAt: DateTime(2024, 6, 3));

    await tester.pumpWidget(wrap(words: [listWord], memories: memories));
    await tester.pumpAndSettle();
    await tester.pump();

    verify(memoriesService.getSpacedRepetitionWords()).called(1);
    expect(find.byType(WordListGreeting), findsNothing);
  });

  testWidgets('greeting stays hidden while memories are loading or errored', (
    tester,
  ) async {
    final completer = Completer<List<WordExplanation>>();
    when(
      memoriesService.getSpacedRepetitionWords(),
    ).thenAnswer((_) => completer.future);
    final memories = MemoriesProvider(memoriesService);
    final listWord = word(id: 1, updatedAt: DateTime(2024, 6, 3));

    await tester.pumpWidget(wrap(words: [listWord], memories: memories));
    await tester.pump();
    expect(find.byType(WordListGreeting), findsNothing);

    completer.complete([listWord]);
    await tester.pumpAndSettle();
    expect(find.byType(WordListGreeting), findsOneWidget);

    when(
      memoriesService.getSpacedRepetitionWords(),
    ).thenThrow(Exception('offline'));
    await memories.refreshMemories();
    await tester.pumpAndSettle();
    expect(find.byType(WordListGreeting), findsNothing);
  });
}
