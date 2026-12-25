import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mockito/mockito.dart';
import 'package:new_words/apis/vocabulary_api_v2.dart';
import 'package:new_words/common/constants/api_constants.dart';
import 'package:new_words/common/constants/setting_keys.dart';
import 'package:new_words/common/foundation/foundation.dart';
import 'package:new_words/common/widgets/common_input_dialog.dart';
import 'package:new_words/entities/page_data.dart';
import 'package:new_words/entities/user_settings.dart';
import 'package:new_words/features/add_word/presentation/add_word_dialog.dart';
import 'package:new_words/features/word_detail/presentation/word_detail_screen.dart';
import 'package:new_words/generated/app_localizations.dart';
import 'package:new_words/entities/word_explanation.dart';
import 'package:new_words/providers/vocabulary_provider.dart';
import 'package:new_words/services/tts_service.dart';
import 'package:new_words/services/vocabulary_service_v2.dart';
import 'package:new_words/user_session.dart';
import 'package:provider/provider.dart';

import '../../apis/vocabulary_api_v2_test.mocks.dart';
import '../../mocks/mock_app_logger.dart';
import '../../providers/vocabulary_provider_test.mocks.dart';

class _FakeTtsService extends TtsService {
  _FakeTtsService() : super(logger: MockAppLogger());

  @override
  bool get isSupported => false;

  @override
  Future<void> init({String? language}) async {}

  @override
  Future<List<String>> getLanguages() async => const [];

  @override
  Future<void> stop() async {}
}

void main() {
  late MockVocabularyServiceV2 mockService;

  setUpAll(() {
    dotenv.testLoad(fileInput: 'API_BASE_URL=https://test.example.com\n');
  });

  setUp(() {
    mockService = MockVocabularyServiceV2();
    UserSession().currentLearningLanguage = 'en';
    UserSession().nativeLanguage = 'zh';
    UserSession().userSettings = [
      UserSettings(
        id: 1,
        userId: 1,
        settingName: SettingKeys.timezone,
        settingValue: 'America/New_York',
      ),
    ];
    GetIt.I.registerSingleton<TtsService>(_FakeTtsService());

    when(mockService.listWords(any, any)).thenAnswer(
      (_) async => PageData(
        dataList: <WordExplanation>[],
        totalCount: 0,
        pageIndex: 1,
        pageSize: 20,
      ),
    );
  });

  tearDown(() async {
    UserSession().currentLearningLanguage = null;
    UserSession().nativeLanguage = null;
    UserSession().userSettings = null;
    await GetIt.I.reset();
  });

  Widget wrap(VocabularyProvider provider) {
    return ChangeNotifierProvider.value(
      value: provider,
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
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
    );
  }

  Map<String, dynamic> readyPayload() => {
    'status': 0,
    'id': 1,
    'wordCollectionId': 0,
    'wordText': '抵消',
    'learningLanguage': 'en',
    'explanationLanguage': 'zh',
    'markdownExplanation': 'to offset',
    'createdAt': 1700000000,
    'updatedAt': 1700000000,
  };

  MockDio dioAnsweringAddWith(Map<String, dynamic> payload) {
    final dio = MockDio();
    when(
      dio.post(any, data: anyNamed('data'), options: anyNamed('options')),
    ).thenAnswer(
      (_) async => Response(
        requestOptions: RequestOptions(path: '/test'),
        statusCode: 200,
        data: {'successful': true, 'data': payload},
      ),
    );
    when(
      dio.get(
        any,
        queryParameters: anyNamed('queryParameters'),
        options: anyNamed('options'),
      ),
    ).thenAnswer(
      (_) async => Response(
        requestOptions: RequestOptions(path: '/test'),
        statusCode: 200,
        data: {
          'successful': true,
          'data': {'dataList': <dynamic>[], 'totalCount': 0},
        },
      ),
    );
    return dio;
  }

  testWidgets(
    'ignores a second field submission and opens detail after the first completes',
    (tester) async {
      final pending = Completer<Map<String, dynamic>>();
      when(mockService.addWordRaw(any)).thenAnswer((_) => pending.future);
      final provider = VocabularyProvider(mockService);

      await tester.pumpWidget(wrap(provider));
      await tester.tap(find.text('open add dialog'));
      await tester.pumpAndSettle();
      final textField = find.byType(TextFormField);
      await tester.enterText(textField, '抵消');

      await tester.showKeyboard(textField);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();

      expect(find.byType(CommonInputDialog), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(
        tester
            .widgetList<TextButton>(find.byType(TextButton))
            .every((button) => button.onPressed == null),
        isTrue,
      );

      pending.complete(readyPayload());
      await tester.pumpAndSettle();

      verify(mockService.addWordRaw(any)).called(1);
      expect(find.byType(WordDetailScreen), findsOneWidget);
    },
  );

  testWidgets('posts the configured timezone with the new word', (
    tester,
  ) async {
    final dio = dioAnsweringAddWith(readyPayload());
    final provider = VocabularyProvider(
      VocabularyServiceV2(VocabularyApiV2(dio)),
    );

    await tester.pumpWidget(wrap(provider));
    await tester.tap(find.text('open add dialog'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '抵消');
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();

    verify(
      dio.post(
        ApiConstants.vocabularyAdd,
        data: {
          'wordText': '抵消',
          'learningLanguage': 'en',
          'explanationLanguage': 'zh',
          'localTimezone': 'America/New_York',
        },
        options: anyNamed('options'),
      ),
    ).called(1);
  });

  testWidgets('adds a word written with combining marks', (tester) async {
    const word = 'नमस्ते';
    final dio = dioAnsweringAddWith({...readyPayload(), 'wordText': word});
    final provider = VocabularyProvider(
      VocabularyServiceV2(VocabularyApiV2(dio)),
    );

    await tester.pumpWidget(wrap(provider));
    await tester.tap(find.text('open add dialog'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), word);
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();

    final posted =
        verify(
              dio.post(
                ApiConstants.vocabularyAdd,
                data: captureAnyNamed('data'),
                options: anyNamed('options'),
              ),
            ).captured.single
            as Map<String, dynamic>;
    expect(posted['wordText'], word);
    expect(find.byType(CommonInputDialog), findsNothing);
    expect(
      tester
          .widget<WordDetailScreen>(find.byType(WordDetailScreen))
          .wordExplanation
          .wordText,
      word,
    );
  });

  testWidgets('does not dismiss while the add request is pending', (
    tester,
  ) async {
    final pending = Completer<Map<String, dynamic>>();
    when(mockService.addWordRaw(any)).thenAnswer((_) => pending.future);
    final provider = VocabularyProvider(mockService);

    await tester.pumpWidget(wrap(provider));
    await tester.tap(find.text('open add dialog'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '抵消');
    await tester.showKeyboard(find.byType(TextFormField));
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();

    await tester.tapAt(const Offset(1, 1));
    await tester.pump();

    expect(find.byType(CommonInputDialog), findsOneWidget);
    pending.complete(readyPayload());
    await tester.pumpAndSettle();
  });

  testWidgets('keeps the dialog open and shows a provider error inside it', (
    tester,
  ) async {
    when(
      mockService.addWordRaw(any),
    ).thenThrow(const ApiBusinessException('transport failed'));
    final provider = VocabularyProvider(mockService);

    await tester.pumpWidget(wrap(provider));
    await tester.tap(find.text('open add dialog'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '抵消');
    expect(find.text('Add'), findsOneWidget);
    expect(find.text('Confirm'), findsNothing);
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();

    expect(find.byType(CommonInputDialog), findsOneWidget);
    expect(find.text("Couldn't add word: transport failed"), findsOneWidget);
    expect(
      tester.widget<TextFormField>(find.byType(TextFormField)).controller!.text,
      '抵消',
    );
    expect(
      tester
          .widget<TextButton>(find.widgetWithText(TextButton, 'Add'))
          .onPressed,
      isNotNull,
    );
  });

  testWidgets('keeps the dialog open with a generic null-result message', (
    tester,
  ) async {
    final pending = Completer<Map<String, dynamic>>();
    when(mockService.addWordRaw(any)).thenAnswer((_) => pending.future);
    final provider = VocabularyProvider(mockService);
    final firstAdd = provider.addNewWord('first');

    await tester.pumpWidget(wrap(provider));
    await tester.tap(find.text('open add dialog'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '抵消');
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();

    expect(find.byType(CommonInputDialog), findsOneWidget);
    expect(find.text("Couldn't add word:"), findsOneWidget);

    pending.complete(readyPayload());
    await firstAdd;
    await tester.pumpAndSettle();
  });

  testWidgets('validates empty, overlong, and letterless input', (
    tester,
  ) async {
    final provider = VocabularyProvider(mockService);

    await tester.pumpWidget(wrap(provider));
    await tester.tap(find.text('open add dialog'));
    await tester.pumpAndSettle();

    final textField = find.byType(TextFormField);
    await tester.tap(find.text('Add'));
    await tester.pump();
    expect(find.text('Enter a word or phrase.'), findsOneWidget);

    await tester.enterText(textField, List.filled(101, 'x').join());
    await tester.tap(find.text('Add'));
    await tester.pump();
    expect(find.text('Too long -- 100 characters max.'), findsOneWidget);

    await tester.enterText(textField, '123456');
    await tester.tap(find.text('Add'));
    await tester.pump();
    expect(find.text('Needs at least one letter.'), findsOneWidget);

    verifyNever(mockService.addWordRaw(any));
  });
}
