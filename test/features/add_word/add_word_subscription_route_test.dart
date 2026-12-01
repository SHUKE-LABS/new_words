import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:new_words/common/constants/routes.dart';
import 'package:new_words/common/foundation/foundation.dart';
import 'package:new_words/common/widgets/common_input_dialog.dart';
import 'package:new_words/features/add_word/presentation/add_word_dialog.dart';
import 'package:new_words/features/word_detail/presentation/word_detail_screen.dart';
import 'package:new_words/generated/app_localizations.dart';
import 'package:new_words/providers/vocabulary_provider.dart';
import 'package:new_words/user_session.dart';
import 'package:provider/provider.dart';

import '../../providers/vocabulary_provider_test.mocks.dart';

void main() {
  late MockVocabularyServiceV2 mockService;

  setUpAll(() {
    dotenv.testLoad(fileInput: 'API_BASE_URL=https://test.example.com\n');
  });

  setUp(() {
    mockService = MockVocabularyServiceV2();
    UserSession().currentLearningLanguage = 'en';
    UserSession().nativeLanguage = 'zh';
  });

  tearDown(() {
    UserSession().currentLearningLanguage = null;
    UserSession().nativeLanguage = null;
  });

  testWidgets('42901 opens the paywall without retrying or changing words', (
    tester,
  ) async {
    when(mockService.addWordRaw(any)).thenThrow(
      const ApiBusinessException(
        'Free word cap reached',
        backendErrorCode: 42901,
      ),
    );
    final provider = VocabularyProvider(mockService);

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: provider,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routes: {
            Routes.subscriptionPaywall:
                (_) => const Scaffold(body: Text('subscription paywall')),
          },
          home: Builder(
            builder:
                (context) => Scaffold(
                  body: ElevatedButton(
                    onPressed: () => AddWordDialog.show(context),
                    child: const Text('open add dialog'),
                  ),
                ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open add dialog'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'hello');
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();

    expect(find.text('subscription paywall'), findsOneWidget);
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pumpAndSettle();
    expect(find.byType(CommonInputDialog), findsNothing);
    expect(find.byType(WordDetailScreen), findsNothing);
    verify(mockService.addWordRaw(any)).called(1);
    expect(provider.words, isEmpty);
  });
}
