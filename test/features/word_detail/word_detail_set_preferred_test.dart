import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:new_words/common/foundation/service_exceptions.dart';
import 'package:new_words/entities/explanations_response.dart';
import 'package:new_words/entities/word_explanation.dart';
import 'package:new_words/features/word_detail/presentation/word_detail_screen.dart';
import 'package:new_words/generated/app_localizations.dart';
import 'package:new_words/providers/vocabulary_provider.dart';
import 'package:new_words/services/tts_service.dart';
import 'package:new_words/services/vocabulary_service_v2.dart';
import 'package:provider/provider.dart';

class _FailingSwitchService extends Fake implements VocabularyServiceV2 {
  @override
  Future<ExplanationsResponse> getExplanationsForWord(
    int wordCollectionId,
    String learningLanguage,
    String explanationLanguage,
  ) async => ExplanationsResponse(
    explanations: [_explanation(1), _explanation(2)],
    userDefaultExplanationId: 1,
  );

  @override
  Future<void> switchDefaultExplanation(
    int wordCollectionId,
    int explanationId,
  ) async => throw const NetworkException(
    'Connection error.',
    kind: NetworkFailureKind.noConnection,
  );
}

class _SilentTtsService extends TtsService {
  @override
  bool get isSupported => false;

  @override
  Future<void> init({String? language}) async {}

  @override
  Future<List<String>> getLanguages() async => const [];

  @override
  Future<void> stop() async {}
}

WordExplanation _explanation(int id) => WordExplanation(
  id: id,
  wordCollectionId: 7,
  wordText: 'calm',
  learningLanguage: 'en',
  explanationLanguage: 'zh',
  markdownExplanation: 'explanation $id',
  createdAt: 1700000000,
  updatedAt: 1700000000,
);

void main() {
  setUpAll(() {
    dotenv.testLoad(fileInput: 'API_BASE_URL=https://test.example.com\n');
  });

  setUp(() async {
    await GetIt.I.reset();
    GetIt.I.registerSingleton<TtsService>(_SilentTtsService());
  });

  tearDown(() async => GetIt.I.reset());

  testWidgets('a failed "set as preferred" shows only the error message', (
    tester,
  ) async {
    await tester.pumpWidget(
      ChangeNotifierProvider<VocabularyProvider>(
        create: (_) => VocabularyProvider(_FailingSwitchService()),
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: WordDetailScreen(wordExplanation: _explanation(1)),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byIcon(Icons.chevron_right));
    await tester.tap(find.byIcon(Icons.chevron_right));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Set as Preferred'));
    await tester.tap(find.text('Set as Preferred'));
    await tester.pumpAndSettle();

    Finder inSnackBar(String text) => find.descendant(
      of: find.byType(SnackBar),
      matching: find.textContaining(text),
    );
    expect(inSnackBar('Please check your internet connection.'), findsOneWidget);
    expect(inSnackBar('NetworkException'), findsNothing);
    expect(inSnackBar('Status:'), findsNothing);
  });
}
