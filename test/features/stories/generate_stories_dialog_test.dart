import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:new_words/apis/stories_api_v2.dart';
import 'package:new_words/common/foundation/service_exceptions.dart';
import 'package:new_words/entities/story.dart';
import 'package:new_words/features/stories/presentation/widgets/generate_stories_dialog.dart';
import 'package:new_words/generated/app_localizations.dart';
import 'package:new_words/providers/stories_provider.dart';
import 'package:new_words/services/stories_service_v2.dart';
import 'package:new_words/theme/new_words_theme.dart';
import 'package:provider/provider.dart';

import '../../mocks/mock_app_logger.dart';

class _DialogStoriesService extends StoriesServiceV2 {
  _DialogStoriesService({this.result = const [], this.error})
    : super(storiesApi: StoriesApiV2(Dio()), logger: MockAppLogger());

  final List<Story> result;
  final Object? error;
  Completer<List<Story>>? generationGate;
  int generateCalls = 0;

  @override
  Future<List<Story>> generateStories({List<String>? customWords}) async {
    generateCalls++;
    final gate = generationGate;
    if (gate != null) return gate.future;
    if (error != null) throw error!;
    return result;
  }
}

Story generatedStory() => Story(
  id: 1,
  userId: 1,
  content: 'A generated story.',
  storyWords: 'generated,story',
  learningLanguage: 'en',
  favoriteCount: 0,
  createdAt: 1700000000,
);

Widget dialogApp(
  StoriesProvider provider, {
  Locale locale = const Locale('en'),
}) {
  return MaterialApp(
    theme: newWordsTheme(),
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: ChangeNotifierProvider.value(
        value: provider,
        child: const GenerateStoriesDialog(),
      ),
    ),
  );
}

Finder customWordsRadio() => find.byWidgetPredicate(
  (widget) => widget is Radio<bool> && widget.value == true,
);

Future<void> selectCustomWords(WidgetTester tester) async {
  await tester.tap(customWordsRadio());
  await tester.pump();
}

void useTallTestView(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 1000);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}

void main() {
  setUpAll(() {
    dotenv.testLoad(fileInput: 'API_BASE_URL=https://test.example.com\n');
  });

  testWidgets('story source radio reveals and hides custom words', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final provider = StoriesProvider(
      StoriesServiceV2(
        storiesApi: StoriesApiV2(Dio()),
        logger: MockAppLogger(),
      ),
    );

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: provider,
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: GenerateStoriesDialog()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Use Recent Vocabulary'), findsOneWidget);
    expect(find.text('Words (comma-separated)'), findsNothing);

    final customWordsRadio = find.byWidgetPredicate(
      (widget) => widget is Radio<bool> && widget.value == true,
    );
    await tester.tap(customWordsRadio);
    await tester.pump();

    expect(find.text('Words (comma-separated)'), findsOneWidget);

    final recentWordsRadio = find.byWidgetPredicate(
      (widget) => widget is Radio<bool> && widget.value == false,
    );
    await tester.tap(recentWordsRadio);
    await tester.pump();

    expect(find.text('Words (comma-separated)'), findsNothing);
  });

  testWidgets(
    'empty custom input shows warning without requesting generation',
    (tester) async {
      useTallTestView(tester);
      for (final input in ['', ' , ,']) {
        final service = _DialogStoriesService();
        final provider = StoriesProvider(service);
        await tester.pumpWidget(dialogApp(provider));
        await tester.pumpAndSettle();
        await selectCustomWords(tester);
        await tester.enterText(find.byType(TextField), input);
        await tester.tap(find.text('Generate'));
        await tester.pump();

        expect(find.text('Please enter at least one word'), findsOneWidget);
        expect(service.generateCalls, 0);
      }
    },
  );

  testWidgets('generating state disables actions and custom input', (
    tester,
  ) async {
    useTallTestView(tester);
    final service = _DialogStoriesService(result: [generatedStory()]);
    service.generationGate = Completer<List<Story>>();
    final provider = StoriesProvider(service);

    await tester.pumpWidget(dialogApp(provider));
    await tester.pumpAndSettle();
    await selectCustomWords(tester);
    await tester.enterText(find.byType(TextField), 'one, two');
    await tester.tap(find.text('Generate'));
    await tester.pump();

    expect(service.generateCalls, 1);
    expect(
      tester
          .widget<TextButton>(find.widgetWithText(TextButton, 'Cancel'))
          .onPressed,
      isNull,
    );
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
    expect(find.text('Generating...'), findsOneWidget);
    expect(tester.widget<TextField>(find.byType(TextField)).enabled, isFalse);

    service.generationGate!.complete([generatedStory()]);
    await tester.pumpAndSettle();
  });

  testWidgets('provider failure keeps inline error and shows snackbar', (
    tester,
  ) async {
    useTallTestView(tester);
    final service = _DialogStoriesService(
      error: const ServerException('backend unavailable', statusCode: 500),
    );
    final provider = StoriesProvider(service);

    await tester.pumpWidget(dialogApp(provider));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Generate'));
    await tester.pumpAndSettle();

    expect(find.text('The server has a problem. Please try again later.'), findsOneWidget);
    expect(
      find.text(
        'Failed to generate stories: '
        'The server has a problem. Please try again later.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('localizes the generation dialog in Chinese', (tester) async {
    useTallTestView(tester);
    final provider = StoriesProvider(_DialogStoriesService());

    await tester.pumpWidget(dialogApp(provider, locale: const Locale('zh')));
    await tester.pumpAndSettle();

    expect(find.text('生成故事'), findsOneWidget);
    expect(find.text('使用最近的词汇'), findsOneWidget);
    expect(find.text('自定义单词'), findsOneWidget);
    for (final english in [
      'Generate Stories',
      'Create learning stories using vocabulary words in your learning language.',
      'Use Recent Vocabulary',
      'Generate stories from your recently added words',
      'Custom Words',
      'Specify your own words for the story',
      'Cancel',
      'Generate',
    ]) {
      expect(find.text(english), findsNothing);
    }

    await tester.tap(find.text('自定义单词'));
    await tester.pumpAndSettle();
    expect(find.text('单词（逗号分隔）'), findsOneWidget);
    expect(find.text('Words (comma-separated)'), findsNothing);
  });
}
