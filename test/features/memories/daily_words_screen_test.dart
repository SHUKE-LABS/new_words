import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:new_words/common/foundation/service_exceptions.dart';
import 'package:new_words/entities/word_explanation.dart';
import 'package:new_words/features/memories/presentation/daily_words_screen.dart';
import 'package:new_words/providers/memories_provider.dart';
import 'package:provider/provider.dart';

import '../../providers/memories_provider_test.mocks.dart';

void main() {
  late MockMemoriesServiceV2 service;

  setUp(() => service = MockMemoriesServiceV2());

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
    return ChangeNotifierProvider.value(
      value: provider,
      child: MaterialApp(home: DailyWordsScreen(referenceWord: referenceWord)),
    );
  }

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
}
