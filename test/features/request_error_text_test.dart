import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:new_words/apis/account_api_v2.dart';
import 'package:new_words/apis/stories_api_v2.dart';
import 'package:new_words/apis/user_settings_api_v2.dart';
import 'package:new_words/apis/vocabulary_api_v2.dart';
import 'package:new_words/common/constants/api_constants.dart';
import 'package:new_words/entities/story.dart';
import 'package:new_words/entities/word_explanation.dart';
import 'package:new_words/features/add_word/presentation/add_word_dialog.dart';
import 'package:new_words/features/auth/presentation/login_screen.dart';
import 'package:new_words/features/memories/presentation/memories_screen.dart';
import 'package:new_words/features/new_words_list/presentation/new_words_list_screen.dart';
import 'package:new_words/features/review/presentation/due_review_card.dart';
import 'package:new_words/features/stories/presentation/stories_screen.dart';
import 'package:new_words/features/stories/presentation/story_detail_screen.dart';
import 'package:new_words/features/stories/presentation/widgets/generate_stories_dialog.dart';
import 'package:new_words/features/word_lookup/widgets/word_lookup_sheet.dart';
import 'package:new_words/generated/app_localizations.dart';
import 'package:new_words/providers/auth_provider.dart';
import 'package:new_words/providers/memories_provider.dart';
import 'package:new_words/providers/stories_provider.dart';
import 'package:new_words/providers/vocabulary_provider.dart';
import 'package:new_words/services/account_service_v2.dart';
import 'package:new_words/services/memories_service_v2.dart';
import 'package:new_words/services/stories_service_v2.dart';
import 'package:new_words/services/tts_service.dart';
import 'package:new_words/services/user_settings_service_v2.dart';
import 'package:new_words/services/vocabulary_service_v2.dart';
import 'package:new_words/theme/new_words_theme.dart';
import 'package:new_words/user_session.dart';
import 'package:new_words/utils/token_utils.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../mocks/mock_app_logger.dart';

/// Answers the paths in [replies]; every other request finds no connection.
class _OfflineAdapter implements HttpClientAdapter {
  final Map<String, Map<String, dynamic>> replies = {};

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final reply = replies[options.path];
    if (reply == null) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'Failed host lookup',
      );
    }
    return ResponseBody.fromString(
      jsonEncode(reply),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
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

const _noConnection = '无法连接网络，请检查网络连接。';

final _word = WordExplanation(
  id: 7,
  wordCollectionId: 3,
  wordText: 'calm',
  learningLanguage: 'en',
  explanationLanguage: 'zh',
  markdownExplanation: '平静的',
  createdAt: 1700000000,
  updatedAt: 1700000000,
);

final _story = Story(
  id: 1,
  userId: 1,
  content: 'A calm story.',
  storyWords: 'calm',
  learningLanguage: 'en',
  favoriteCount: 0,
  firstReadAt: 1700000000,
  createdAt: 1700000000,
);

/// Runs the real screens, providers, services and API classes in Chinese over
/// a transport without a connection.
void main() {
  late _OfflineAdapter adapter;

  setUpAll(() {
    // The regenerate button only exists outside production.
    dotenv.testLoad(fileInput: 'API_BASE_URL=https://api.dev.shukebeta.com\n');
  });

  setUp(() async {
    await GetIt.I.reset();
    SharedPreferences.setMockInitialValues({});
    UserSession().currentLearningLanguage = 'en';
    UserSession().nativeLanguage = 'zh';

    final logger = MockAppLogger();
    adapter = _OfflineAdapter();
    final dio = Dio(BaseOptions(baseUrl: 'https://test.example.com'))
      ..httpClientAdapter = adapter;
    final vocabularyApi = VocabularyApiV2(dio);
    GetIt.I
      ..registerSingleton<TtsService>(_SilentTtsService())
      ..registerSingleton(VocabularyServiceV2(vocabularyApi))
      ..registerSingleton(
        MemoriesServiceV2(vocabularyApi: vocabularyApi, logger: logger),
      )
      ..registerSingleton(
        StoriesServiceV2(storiesApi: StoriesApiV2(dio), logger: logger),
      )
      ..registerSingleton(
        AccountServiceV2(
          accountApi: AccountApiV2(dio),
          userSettingsService: UserSettingsServiceV2(
            userSettingsApi: UserSettingsApiV2(dio),
            logger: logger,
          ),
          tokenUtils: TokenUtils(),
          logger: logger,
        ),
      );
  });

  tearDown(() async {
    UserSession().currentLearningLanguage = null;
    UserSession().nativeLanguage = null;
    await GetIt.I.reset();
  });

  void replyTo(String path, Object data) =>
      adapter.replies[path] = {'successful': true, 'data': data};

  Future<void> pump(WidgetTester tester, Widget home) async {
    tester.view.physicalSize = const Size(900, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(
            create: (_) => VocabularyProvider(GetIt.I<VocabularyServiceV2>()),
          ),
          ChangeNotifierProvider(
            create: (_) => MemoriesProvider(GetIt.I<MemoriesServiceV2>()),
          ),
          ChangeNotifierProvider(
            create: (_) => StoriesProvider(GetIt.I<StoriesServiceV2>()),
          ),
          ChangeNotifierProvider(create: (_) => AuthProvider()),
        ],
        child: MaterialApp(
          theme: newWordsTheme(),
          locale: const Locale('zh'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: home,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  void expectNoConnectionText({Finder? within}) {
    final text = find.textContaining(_noConnection);
    expect(
      within == null ? text : find.descendant(of: within, matching: text),
      findsWidgets,
    );
    expect(find.textContaining('Connection error'), findsNothing);
  }

  Future<void> submitLogin(WidgetTester tester) async {
    await pump(tester, const LoginScreen());
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'person@example.com');
    await tester.enterText(fields.at(1), 'secret');
    await tester.tap(find.widgetWithText(ElevatedButton, '登录'));
    await tester.pumpAndSettle();
  }

  testWidgets('word list', (tester) async {
    await pump(tester, const NewWordsListScreen());

    expectNoConnectionText();
  });

  testWidgets('stories tab', (tester) async {
    await pump(tester, const StoriesScreen());

    expectNoConnectionText();
  });

  testWidgets('add dialog', (tester) async {
    await pump(
      tester,
      Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () => AddWordDialog.show(context),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'calm');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expectNoConnectionText();
  });

  Future<void> pumpLookupSheet(WidgetTester tester) => pump(
    tester,
    Scaffold(
      body: Builder(
        builder: (context) => WordLookupSheet(
          word: 'calm',
          vocabularyProvider: context.read<VocabularyProvider>(),
        ),
      ),
    ),
  );

  testWidgets('lookup sheet, when looking up', (tester) async {
    await pumpLookupSheet(tester);

    expectNoConnectionText();
  });

  testWidgets('lookup sheet, when adding', (tester) async {
    replyTo(ApiConstants.vocabularyLookup, {
      'explanation': _word.toJson(),
      'inMyList': false,
    });
    await pumpLookupSheet(tester);
    expect(find.textContaining(_noConnection), findsNothing);

    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();

    expectNoConnectionText();
  });

  testWidgets('generate dialog', (tester) async {
    await pump(tester, const Scaffold(body: GenerateStoriesDialog()));
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();

    expectNoConnectionText(within: find.byType(GenerateStoriesDialog));
    expectNoConnectionText(within: find.byType(SnackBar));
  });

  testWidgets('regenerating a story', (tester) async {
    await pump(tester, StoryDetailScreen(story: _story));
    await tester.tap(find.byIcon(Icons.refresh));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(ElevatedButton),
      ),
    );
    await tester.pumpAndSettle();

    expectNoConnectionText(within: find.byType(SnackBar));
  });

  testWidgets('grading a review', (tester) async {
    replyTo(ApiConstants.vocabularyReviewDue, {
      'dueTodayCount': 1,
      'items': [_word.toJson()],
    });
    replyTo(ApiConstants.vocabularyMemories, <Object>[]);
    await pump(tester, const MemoriesScreen());
    await tester.tap(find.byType(DueReviewCard));
    await tester.pumpAndSettle();

    final l10n = lookupAppLocalizations(const Locale('zh'));
    await tester.tap(find.text(l10n.reviewShowExplanation));
    await tester.pumpAndSettle();
    expect(find.textContaining(_noConnection), findsNothing);
    await tester.tap(find.text(l10n.reviewGradeGotIt));
    await tester.pumpAndSettle();

    expectNoConnectionText(within: find.byType(SnackBar));
  });

  testWidgets('login', (tester) async {
    await submitLogin(tester);

    expectNoConnectionText(within: find.byType(SnackBar));
  });

  testWidgets('login shows the server text for an unlisted code', (
    tester,
  ) async {
    adapter.replies[ApiConstants.authLogin] = {
      'successful': false,
      'message': 'Wrong email or password',
      'errorCode': 40001,
    };
    await submitLogin(tester);

    expect(find.text('Wrong email or password'), findsOneWidget);
  });
}
