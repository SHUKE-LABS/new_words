import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:new_words/apis/vocabulary_api_v2.dart';
import 'package:new_words/common/foundation/api_response_v2.dart';
import 'package:new_words/entities/explanations_response.dart';
import 'package:new_words/entities/word_explanation.dart';
import 'package:new_words/features/word_detail/presentation/word_detail_screen.dart';
import 'package:new_words/generated/app_localizations.dart';
import 'package:new_words/providers/vocabulary_provider.dart';
import 'package:new_words/services/tts_service.dart';
import 'package:new_words/services/vocabulary_service_v2.dart';
import 'package:provider/provider.dart';

/// Fakes only the API, so the error code has to travel through the real
/// service and provider to reach the page.
class _FakeVocabularyApi extends VocabularyApiV2 {
  _FakeVocabularyApi({required this.errorCode, required this.message})
    : super(Dio());

  final int errorCode;
  final String message;

  @override
  Future<ApiResponseV2<WordExplanation>> refreshExplanation(
    int explanationId,
  ) async =>
      ApiResponseV2.error(message, statusCode: 200, errorCode: errorCode);

  @override
  Future<ApiResponseV2<ExplanationsResponse>> getExplanationsForWord(
    int wordCollectionId,
    String learningLanguage,
    String explanationLanguage,
  ) async => ApiResponseV2.success(
    ExplanationsResponse(
      explanations: [_explanation],
      userDefaultExplanationId: _explanation.id,
    ),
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

final _explanation = WordExplanation(
  id: 1,
  wordCollectionId: 7,
  wordText: 'calm',
  learningLanguage: 'en',
  explanationLanguage: 'zh',
  markdownExplanation: 'calm — 平静的',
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

  final refreshButton = find.widgetWithIcon(IconButton, Icons.shuffle);

  Future<void> tapRefresh(WidgetTester tester, _FakeVocabularyApi api) async {
    await tester.pumpWidget(
      ChangeNotifierProvider<VocabularyProvider>(
        create: (_) => VocabularyProvider(VocabularyServiceV2(api)),
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: WordDetailScreen(wordExplanation: _explanation),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.widget<IconButton>(refreshButton).onPressed, isNotNull);

    await tester.tap(refreshButton);
    await tester.pumpAndSettle();
  }

  testWidgets('disables the button when every model has explained the word', (
    tester,
  ) async {
    await tapRefresh(
      tester,
      _FakeVocabularyApi(errorCode: 40901, message: 'server text'),
    );

    expect(
      find.text('Every available model has already explained this word.'),
      findsOneWidget,
    );
    expect(find.text('server text'), findsNothing);
    expect(tester.widget<IconButton>(refreshButton).onPressed, isNull);
  });

  testWidgets('keeps the button enabled for any other business error', (
    tester,
  ) async {
    await tapRefresh(tester, _FakeVocabularyApi(errorCode: 40001, message: 'X'));

    expect(find.text('X'), findsOneWidget);
    expect(tester.widget<IconButton>(refreshButton).onPressed, isNotNull);
  });
}
