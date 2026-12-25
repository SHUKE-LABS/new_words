import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:new_words/apis/stories_api_v2.dart';
import 'package:new_words/entities/page_data.dart';
import 'package:new_words/entities/story.dart';
import 'package:new_words/features/stories/presentation/stories_screen.dart';
import 'package:new_words/features/stories/presentation/widgets/story_card.dart';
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
    this.favoriteStories = const [],
    this.generatedStories = const [],
  }) : super(storiesApi: StoriesApiV2(Dio()), logger: MockAppLogger());

  List<Story> myStories;
  List<Story> storySquare;
  List<Story> favoriteStories;
  List<Story> generatedStories;
  bool failNextMyStories = false;
  final List<Completer<PageData<Story>>?> deferredMyStories = [];
  final List<Completer<PageData<Story>>?> deferredStorySquare = [];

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
    final call = myStoriesCalls++;
    if (failNextMyStories) {
      failNextMyStories = false;
      throw Exception('offline');
    }
    if (call < deferredMyStories.length && deferredMyStories[call] != null) {
      return deferredMyStories[call]!.future;
    }
    return page(myStories, pageNumber, pageSize);
  }

  @override
  Future<PageData<Story>> getStorySquare(int pageNumber, int pageSize) async {
    final call = storySquareCalls++;
    if (call < deferredStorySquare.length &&
        deferredStorySquare[call] != null) {
      return deferredStorySquare[call]!.future;
    }
    return page(storySquare, pageNumber, pageSize);
  }

  @override
  Future<PageData<Story>> getMyFavoriteStories(
    int pageNumber,
    int pageSize,
  ) async {
    favoriteStoriesCalls++;
    return PageData<Story>(
      dataList: favoriteStories
          .skip((pageNumber - 1) * pageSize)
          .take(pageSize)
          .toList(),
      totalCount: favoriteStories.length,
      pageIndex: pageNumber,
      pageSize: pageSize,
    );
  }

  @override
  Future<void> toggleFavorite(int storyId) async {
    favoriteStories = [
      story(storyId).copyWith(isFavorited: true),
      ...favoriteStories,
    ];
  }

  @override
  Future<List<Story>> generateStories({List<String>? customWords}) async {
    generateStoriesCalls++;
    myStories = [...generatedStories.reversed, ...myStories];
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

Widget app(StoriesProvider provider, {String? learningLanguage}) {
  return ChangeNotifierProvider.value(
    value: provider,
    child: MaterialApp(
      theme: newWordsTheme(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: StoriesScreen(learningLanguage: learningLanguage),
    ),
  );
}

List<int> ids(List<Story> stories) => stories.map((s) => s.id).toList();

Future<void> swipeToNextTab(WidgetTester tester) async {
  await tester.drag(find.byType(TabBarView), const Offset(-600, 0));
  await tester.pumpAndSettle();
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

  testWidgets('keeps My Stories selected when Discover is also empty', (
    tester,
  ) async {
    final service = _ScreenStoriesService();
    final provider = StoriesProvider(service);

    await tester.pumpWidget(app(provider));
    await tester.pumpAndSettle();

    expect(service.myStoriesCalls, 1);
    expect(service.storySquareCalls, 1);
    expect(tester.widget<TabBar>(find.byType(TabBar)).controller!.index, 0);
    expect(
      find.text('No stories yet. Tap + to generate your first story!'),
      findsOneWidget,
    );
  });

  testWidgets('reloads Discover after the learning language changes', (
    tester,
  ) async {
    final service = _ScreenStoriesService(storySquare: [story(2)]);
    final provider = StoriesProvider(service);

    await tester.pumpWidget(app(provider, learningLanguage: 'en'));
    await tester.pumpAndSettle();
    expect(tester.widget<TabBar>(find.byType(TabBar)).controller!.index, 1);

    service.storySquare = [story(3)];
    await tester.pumpWidget(app(provider, learningLanguage: 'ja'));
    await tester.pumpAndSettle();

    expect(service.myStoriesCalls, 2);
    expect(service.storySquareCalls, 2);
    expect(provider.storySquare.single.id, 3);
    expect(tester.widget<TabBar>(find.byType(TabBar)).controller!.index, 1);
  });

  testWidgets(
    'keeps Discover loading while My Stories reloads after a language change',
    (tester) async {
      final myReload = Completer<PageData<Story>>();
      final discoverReload = Completer<PageData<Story>>();
      final service = _ScreenStoriesService(storySquare: [story(2)])
        ..deferredMyStories.addAll([null, myReload])
        ..deferredStorySquare.addAll([null, discoverReload]);
      final provider = StoriesProvider(service);

      await tester.pumpWidget(app(provider, learningLanguage: 'en'));
      await tester.pumpAndSettle();
      expect(tester.widget<TabBar>(find.byType(TabBar)).controller!.index, 1);

      await tester.pumpWidget(app(provider, learningLanguage: 'ja'));
      await tester.pump();

      expect(service.myStoriesCalls, 2);
      expect(service.storySquareCalls, 2);
      expect(find.byType(CircularProgressIndicator), findsWidgets);
      expect(find.text('No stories to discover yet.'), findsNothing);

      discoverReload.complete(service.page([story(3)], 1, 20));
      await tester.pump();
      expect(provider.storySquare.single.id, 3);

      myReload.complete(service.page(const [], 1, 20));
      await tester.pumpAndSettle();
      expect(provider.storySquare.single.id, 3);
    },
  );

  testWidgets(
    'does not let a pre-change My Stories response replace the new result',
    (tester) async {
      final service = _ScreenStoriesService(myStories: [story(2)])
        ..deferredMyStories.add(Completer<PageData<Story>>());
      final provider = StoriesProvider(service);

      await tester.pumpWidget(app(provider, learningLanguage: 'en'));
      await tester.pump();
      expect(service.myStoriesCalls, 1);

      service.myStories = [story(3)];
      await tester.pumpWidget(app(provider, learningLanguage: 'ja'));
      await tester.pumpAndSettle();
      expect(service.myStoriesCalls, 2);
      expect(provider.myStories.single.id, 3);

      service.deferredMyStories.first!.complete(
        service.page([story(2)], 1, 20),
      );
      await tester.pumpAndSettle();

      expect(provider.myStories.single.id, 3);
    },
  );

  test('a stale request cannot clear a newer request loading state', () async {
    final service = _ScreenStoriesService(myStories: [story(3)])
      ..deferredMyStories.addAll([
        Completer<PageData<Story>>(),
        Completer<PageData<Story>>(),
      ]);
    final provider = StoriesProvider(service);

    final staleRequest = provider.fetchMyStories();
    expect(provider.isLoadingMyStories, isTrue);

    provider.invalidateStoryData();
    final currentRequest = provider.fetchMyStories();
    expect(provider.isLoadingMyStories, isTrue);

    service.deferredMyStories[0]!.complete(service.page([story(2)], 1, 20));
    await staleRequest;
    expect(provider.isLoadingMyStories, isTrue);

    service.deferredMyStories[1]!.complete(service.page([story(3)], 1, 20));
    await currentRequest;
    expect(provider.isLoadingMyStories, isFalse);
    expect(provider.myStories.single.id, 3);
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

  testWidgets('swiping to a tab loads it once and shows its stories', (
    tester,
  ) async {
    final service = _ScreenStoriesService(
      myStories: [story(1)],
      storySquare: [story(2)],
      favoriteStories: [story(3)],
    );
    final provider = StoriesProvider(service);
    Finder card(int id) =>
        find.byWidgetPredicate((w) => w is StoryCard && w.story.id == id);

    await tester.pumpWidget(app(provider));
    await tester.pumpAndSettle();
    expect(card(1), findsOneWidget);

    await swipeToNextTab(tester);
    expect(card(2), findsOneWidget);
    expect(service.storySquareCalls, 1);
    expect(service.favoriteStoriesCalls, 0);

    await swipeToNextTab(tester);
    expect(card(3), findsOneWidget);
    expect(service.myStoriesCalls, 1);
    expect(service.storySquareCalls, 1);
    expect(service.favoriteStoriesCalls, 1);
  });

  testWidgets('tapping the current tab again retries an empty list', (
    tester,
  ) async {
    final service = _ScreenStoriesService(myStories: [story(1)]);
    final provider = StoriesProvider(service);

    await tester.pumpWidget(app(provider));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.favorite));
    await tester.pumpAndSettle();
    expect(service.favoriteStoriesCalls, 1);

    service.favoriteStories = [story(3)];
    await tester.tap(find.byIcon(Icons.favorite));
    await tester.pumpAndSettle();
    expect(service.favoriteStoriesCalls, 2);
    expect(ids(provider.favoriteStories), [3]);
  });

  testWidgets('a favorite added before Favorites was opened hides no others', (
    tester,
  ) async {
    final service = _ScreenStoriesService(
      myStories: [story(1)],
      storySquare: [story(2)],
      favoriteStories: [for (var id = 101; id <= 125; id++) story(id)],
    );
    final provider = StoriesProvider(service);

    await tester.pumpWidget(app(provider));
    await tester.pumpAndSettle();
    await swipeToNextTab(tester);

    await provider.toggleFavorite(provider.storySquare.single);
    await tester.pumpAndSettle();
    expect(ids(provider.favoriteStories), [2]);
    expect(service.favoriteStoriesCalls, 0);

    await swipeToNextTab(tester);
    expect(service.favoriteStoriesCalls, 1);
    expect(ids(provider.favoriteStories), [
      2,
      for (var id = 101; id <= 119; id++) id,
    ]);
    expect(provider.canLoadMoreFavorites, isTrue);
  });

  testWidgets('a favorite added to a loaded list shows without a request', (
    tester,
  ) async {
    final service = _ScreenStoriesService(
      myStories: [story(1)],
      storySquare: [story(2)],
      favoriteStories: [story(3)],
    );
    final provider = StoriesProvider(service);

    await tester.pumpWidget(app(provider));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.favorite));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.explore));
    await tester.pumpAndSettle();
    expect(service.favoriteStoriesCalls, 1);

    await provider.toggleFavorite(provider.storySquare.single);
    expect(ids(provider.favoriteStories), [2, 3]);

    await swipeToNextTab(tester);
    expect(ids(provider.favoriteStories), [2, 3]);
    expect(provider.canLoadMoreFavorites, isFalse);
    expect(service.favoriteStoriesCalls, 1);
  });

  for (final (tab, square) in [
    ('My Stories', <Story>[]),
    ('Discover', [story(2)]),
  ]) {
    testWidgets(
      'generating on $tab after My Stories failed loads the older stories',
      (tester) async {
        final service = _ScreenStoriesService(
          myStories: [story(1)],
          storySquare: square,
          generatedStories: [story(3)],
        )..failNextMyStories = true;
        final provider = StoriesProvider(service);

        await tester.pumpWidget(app(provider));
        await tester.pumpAndSettle();
        expect(provider.myStoriesError, isNotNull);
        expect(
          tester.widget<TabBar>(find.byType(TabBar)).controller!.index,
          square.isEmpty ? 0 : 1,
        );

        await tester.tap(find.byIcon(Icons.add));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Generate'));
        await tester.pumpAndSettle();

        expect(tester.widget<TabBar>(find.byType(TabBar)).controller!.index, 0);
        expect(service.myStoriesCalls, 2);
        expect(ids(provider.myStories), [3, 1]);
        expect(provider.canLoadMoreMyStories, isFalse);
      },
    );
  }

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
