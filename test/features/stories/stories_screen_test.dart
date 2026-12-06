import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:new_words/apis/stories_api_v2.dart';
import 'package:new_words/entities/page_data.dart';
import 'package:new_words/entities/story.dart';
import 'package:new_words/features/stories/presentation/stories_screen.dart';
import 'package:new_words/generated/app_localizations.dart';
import 'package:new_words/providers/stories_provider.dart';
import 'package:new_words/services/stories_service_v2.dart';
import 'package:new_words/theme/new_words_theme.dart';
import 'package:provider/provider.dart';

import '../../mocks/mock_app_logger.dart';

class _ScreenStoriesService extends StoriesServiceV2 {
  _ScreenStoriesService({
    this.myStories = const [],
    this.storySquare = const [],
    this.generatedStories = const [],
  }) : super(storiesApi: StoriesApiV2(Dio()), logger: MockAppLogger());

  List<Story> myStories;
  List<Story> storySquare;
  List<Story> generatedStories;

  int myStoriesCalls = 0;
  int storySquareCalls = 0;
  int favoriteStoriesCalls = 0;
  int generateStoriesCalls = 0;

  PageData<Story> page(List<Story> stories, int pageNumber, int pageSize) =>
      PageData<Story>(
        dataList: stories,
        totalCount: stories.length,
        pageIndex: pageNumber,
        pageSize: pageSize,
      );

  @override
  Future<PageData<Story>> getMyStories(int pageNumber, int pageSize) async {
    myStoriesCalls++;
    return page(myStories, pageNumber, pageSize);
  }

  @override
  Future<PageData<Story>> getStorySquare(int pageNumber, int pageSize) async {
    storySquareCalls++;
    return page(storySquare, pageNumber, pageSize);
  }

  @override
  Future<PageData<Story>> getMyFavoriteStories(
    int pageNumber,
    int pageSize,
  ) async {
    favoriteStoriesCalls++;
    return page(const [], pageNumber, pageSize);
  }

  @override
  Future<List<Story>> generateStories({List<String>? customWords}) async {
    generateStoriesCalls++;
    return generatedStories;
  }
}

Story story(int id) => Story(
  id: id,
  userId: 1,
  content: 'A story for screen coverage.',
  storyWords: 'screen,test',
  learningLanguage: 'en',
  firstReadAt: 1700000000,
  favoriteCount: 0,
  createdAt: 1700000000,
);

Widget app(StoriesProvider provider) {
  return ChangeNotifierProvider.value(
    value: provider,
    child: MaterialApp(
      theme: newWordsTheme(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const StoriesScreen(),
    ),
  );
}

void main() {
  setUpAll(() {
    dotenv.testLoad(fileInput: 'API_BASE_URL=https://test.example.com\n');
  });

  testWidgets('keeps tab keys and auto-switches empty My Stories to Discover', (
    tester,
  ) async {
    final service = _ScreenStoriesService(storySquare: [story(2)]);
    final provider = StoriesProvider(service);

    await tester.pumpWidget(app(provider));
    await tester.pumpAndSettle();

    expect(service.myStoriesCalls, 1);
    expect(service.storySquareCalls, 1);
    expect(tester.widget<TabBar>(find.byType(TabBar)).controller!.index, 1);
  });

  testWidgets(
    'keeps the AppBar toolbar full height at narrow and wide widths',
    (tester) async {
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final service = _ScreenStoriesService(myStories: [story(1)]);
      final provider = StoriesProvider(service);

      for (final width in [320.0, 800.0]) {
        await tester.binding.setSurfaceSize(Size(width, 800));
        await tester.pumpWidget(app(provider));
        await tester.pumpAndSettle();

        final toolbarHeight =
            tester.getRect(find.byType(NavigationToolbar)).height;
        final tabStripHeight =
            tester.getRect(find.byType(PreferredSize)).height;
        final appBarHeight = tester.getRect(find.byType(AppBar)).height;

        expect(toolbarHeight, 56);
        expect(tester.getRect(find.byIcon(Icons.add)).size, const Size(24, 24));
        expect(appBarHeight, toolbarHeight + tabStripHeight);
        expect(tester.takeException(), isNull);
      }
    },
  );

  testWidgets('switching tabs lazily fetches each empty list', (tester) async {
    final service = _ScreenStoriesService(myStories: [story(1)]);
    final provider = StoriesProvider(service);

    await tester.pumpWidget(app(provider));
    await tester.pumpAndSettle();

    expect(find.byKey(const PageStorageKey('my_stories')), findsOneWidget);
    expect(service.storySquareCalls, 0);
    expect(service.favoriteStoriesCalls, 0);

    await tester.tap(find.byIcon(Icons.explore));
    await tester.pumpAndSettle();
    expect(find.byKey(const PageStorageKey('story_square')), findsOneWidget);
    expect(service.storySquareCalls, 1);

    await tester.tap(find.byIcon(Icons.favorite));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const PageStorageKey('favorite_stories')),
      findsOneWidget,
    );
    expect(service.favoriteStoriesCalls, 1);
  });

  testWidgets('successful generation from another tab returns to My Stories', (
    tester,
  ) async {
    final service = _ScreenStoriesService(
      myStories: [story(1)],
      storySquare: [story(2)],
      generatedStories: [story(3)],
    );
    final provider = StoriesProvider(service);

    await tester.pumpWidget(app(provider));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.explore));
    await tester.pumpAndSettle();
    expect(tester.widget<TabBar>(find.byType(TabBar)).controller!.index, 1);

    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    expect(find.text('Generate Stories'), findsOneWidget);

    await tester.tap(find.text('Generate'));
    await tester.pumpAndSettle();

    expect(service.generateStoriesCalls, 1);
    expect(tester.widget<TabBar>(find.byType(TabBar)).controller!.index, 0);
    expect(find.text('1 story generated successfully!'), findsOneWidget);
  });
}
