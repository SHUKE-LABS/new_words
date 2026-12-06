import 'dart:async';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:new_words/entities/page_data.dart';
import 'package:new_words/entities/word_explanation.dart';
import 'package:new_words/features/new_words_list/presentation/new_words_list_screen.dart';
import 'package:new_words/features/new_words_list/presentation/widgets/word_list_item.dart';
import 'package:new_words/generated/app_localizations.dart';
import 'package:new_words/providers/vocabulary_provider.dart';
import 'package:new_words/theme/new_words_theme.dart';
import 'package:provider/provider.dart';

import '../../providers/vocabulary_provider_test.mocks.dart';

void main() {
  final word = WordExplanation(
    id: 1,
    wordCollectionId: 1,
    wordText: 'hedgehog',
    learningLanguage: 'en',
    explanationLanguage: 'zh',
    markdownExplanation: 'A small spiny mammal.',
    createdAt: 1717407660,
    updatedAt: 1717407660,
  );

  setUpAll(() {
    dotenv.testLoad(mergeWith: {'PAGE_SIZE': '20'});
  });

  VocabularyProvider providerFor(MockVocabularyServiceV2 service) {
    when(service.listWords(any, any)).thenAnswer(
      (_) async => PageData<WordExplanation>(
        dataList: [word],
        totalCount: 1,
        pageIndex: 1,
        pageSize: 20,
      ),
    );
    return VocabularyProvider(service);
  }

  Widget wrap(
    VocabularyProvider provider, {
    Locale locale = const Locale('en'),
  }) {
    return ChangeNotifierProvider<VocabularyProvider>.value(
      value: provider,
      child: MaterialApp(
        theme: newWordsTheme(),
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const NewWordsListScreen(),
      ),
    );
  }

  Future<void> swipeAndConfirm(
    WidgetTester tester, {
    required String button,
  }) async {
    await tester.drag(find.byType(Dismissible), const Offset(-500, 0));
    await tester.pumpAndSettle();
    expect(find.text('Delete Word'), findsOneWidget);
    await tester.tap(find.text(button));
    await tester.pumpAndSettle();
  }

  testWidgets(
    'confirmed delete calls VocabularyProvider, shows one success snackbar and removes row',
    (tester) async {
      final service = MockVocabularyServiceV2();
      final provider = providerFor(service);
      addTearDown(provider.dispose);
      final deleteCompleter = Completer<void>();
      when(service.deleteWord(1)).thenAnswer((_) => deleteCompleter.future);

      await tester.pumpWidget(wrap(provider));
      await tester.pumpAndSettle();
      await swipeAndConfirm(tester, button: 'Delete');

      verify(service.deleteWord(1)).called(1);
      expect(find.byType(WordListItem), findsOneWidget);
      expect(tester.getSize(find.byType(WordListItem)).height, greaterThan(0));
      expect(find.text('Word deleted successfully'), findsNothing);
      expect(find.text('Failed to delete word'), findsNothing);

      deleteCompleter.complete();
      await tester.pumpAndSettle();

      expect(find.byType(WordListItem), findsNothing);
      expect(find.text('Word deleted successfully'), findsOneWidget);
      expect(find.text('Failed to delete word'), findsNothing);
    },
  );

  testWidgets(
    'failed delete calls VocabularyProvider, keeps row and shows only failure snackbar',
    (tester) async {
      final service = MockVocabularyServiceV2();
      final provider = providerFor(service);
      addTearDown(provider.dispose);
      when(service.deleteWord(1)).thenThrow(Exception('offline'));

      await tester.pumpWidget(wrap(provider));
      await tester.pumpAndSettle();
      await swipeAndConfirm(tester, button: 'Delete');

      verify(service.deleteWord(1)).called(1);
      expect(find.byType(WordListItem), findsOneWidget);
      expect(find.text('hedgehog').hitTestable(), findsOneWidget);
      expect(find.text('Failed to delete word'), findsOneWidget);
      expect(find.text('Word deleted successfully'), findsNothing);
    },
  );

  testWidgets(
    'cancel keeps row and never calls VocabularyProvider.deleteWord',
    (tester) async {
      final service = MockVocabularyServiceV2();
      final provider = providerFor(service);
      addTearDown(provider.dispose);

      await tester.pumpWidget(wrap(provider));
      await tester.pumpAndSettle();
      await swipeAndConfirm(tester, button: 'Cancel');

      verifyNever(service.deleteWord(any));
      expect(find.byType(WordListItem), findsOneWidget);
    },
  );

  testWidgets('localizes the word-delete dialog in Chinese', (tester) async {
    final service = MockVocabularyServiceV2();
    final provider = providerFor(service);
    addTearDown(provider.dispose);

    await tester.pumpWidget(wrap(provider, locale: const Locale('zh')));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(Dismissible), const Offset(-500, 0));
    await tester.pumpAndSettle();

    expect(find.text('删除单词'), findsOneWidget);
    expect(find.text('确定要删除这个单词吗？'), findsOneWidget);
    expect(find.text('取消'), findsOneWidget);
    expect(find.text('Delete Word'), findsNothing);
    expect(
      find.text('Are you sure you want to delete this word?'),
      findsNothing,
    );
  });
}
