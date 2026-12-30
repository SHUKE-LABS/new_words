import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:new_words/common/foundation/foundation.dart';
import 'package:new_words/entities/page_data.dart';
import 'package:new_words/entities/word_explanation.dart';
import 'package:new_words/features/new_words_list/presentation/new_words_list_screen.dart';
import 'package:new_words/generated/app_localizations.dart';
import 'package:new_words/providers/vocabulary_provider.dart';
import 'package:provider/provider.dart';

import '../../providers/vocabulary_provider_test.mocks.dart';

void main() {
  late MockVocabularyServiceV2 service;

  setUpAll(() {
    dotenv.testLoad(fileInput: 'API_BASE_URL=https://test.example.com\n');
  });

  setUp(() => service = MockVocabularyServiceV2());

  PageData<WordExplanation> emptyPage() => PageData(
    dataList: <WordExplanation>[],
    totalCount: 0,
    pageIndex: 1,
    pageSize: 20,
  );

  Widget wrap(VocabularyProvider provider) {
    return ChangeNotifierProvider.value(
      value: provider,
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const NewWordsListScreen(),
      ),
    );
  }

  testWidgets('pulling down on the empty page reloads the list', (
    tester,
  ) async {
    when(service.listWords(any, any)).thenAnswer((_) async => emptyPage());

    await tester.pumpWidget(wrap(VocabularyProvider(service)));
    await tester.pumpAndSettle();
    verify(service.listWords(any, any)).called(1);

    await tester.fling(
      find.text('No words added yet'),
      const Offset(0, 300),
      1000,
    );
    await tester.pumpAndSettle();

    verify(service.listWords(any, any)).called(1);
    expect(find.text('No words added yet'), findsOneWidget);
  });

  testWidgets('error state keeps its retry action', (tester) async {
    when(
      service.listWords(any, any),
    ).thenThrow(const ApiBusinessException('backend unavailable'));

    await tester.pumpWidget(wrap(VocabularyProvider(service)));
    await tester.pumpAndSettle();

    expect(find.text('Error:'), findsOneWidget);
    expect(find.textContaining('backend unavailable'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    verify(service.listWords(any, any)).called(2);
  });
}
