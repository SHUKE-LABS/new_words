import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:new_words/common/foundation/service_exceptions.dart';
import 'package:new_words/entities/word_explanation.dart';
import 'package:new_words/features/memories/presentation/memories_screen.dart';
import 'package:new_words/generated/app_localizations.dart';
import 'package:new_words/providers/memories_provider.dart';
import 'package:provider/provider.dart';

import '../../providers/memories_provider_test.mocks.dart';

void main() {
  late MockMemoriesServiceV2 service;

  setUp(() => service = MockMemoriesServiceV2());

  Widget wrap(MemoriesProvider provider) {
    return ChangeNotifierProvider.value(
      value: provider,
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const MemoriesScreen(),
      ),
    );
  }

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
    expect(find.text('New explanation'), findsOneWidget);

    await tester.tap(find.text('New explanation'));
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
}
