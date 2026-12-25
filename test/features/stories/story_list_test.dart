import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:new_words/common/foundation/service_exceptions.dart';
import 'package:new_words/entities/story.dart';
import 'package:new_words/features/stories/presentation/widgets/story_list.dart';
import 'package:new_words/generated/app_localizations.dart';

void main() {
  Widget wrap(StoryList list) {
    return MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: list),
    );
  }

  Story story(int id) => Story(
    id: id,
    userId: 1,
    content: 'A story with enough content to render a card.',
    storyWords: 'learn,practice,remember',
    learningLanguage: 'en',
    favoriteCount: 0,
    createdAt: 1700000000,
  );

  testWidgets('empty state keeps the tab message', (tester) async {
    await tester.pumpWidget(
      wrap(
        StoryList(
          stories: const [],
          isLoading: false,
          canLoadMore: false,
          onRefresh: () async {},
          onLoadMore: () {},
          onClearError: () {},
          emptyMessage: 'No stories to discover yet.',
        ),
      ),
    );

    expect(find.text('No stories to discover yet.'), findsOneWidget);
  });

  testWidgets('error retry clears before refreshing', (tester) async {
    var clearCount = 0;
    var refreshCount = 0;

    await tester.pumpWidget(
      wrap(
        StoryList(
          stories: const [],
          isLoading: false,
          error: const ApiBusinessException('backend unavailable'),
          canLoadMore: false,
          onRefresh: () async => refreshCount++,
          onLoadMore: () {},
          onClearError: () => clearCount++,
          emptyMessage: 'No stories yet.',
        ),
      ),
    );

    expect(find.text('Error loading stories'), findsOneWidget);
    expect(find.text('backend unavailable'), findsOneWidget);
    await tester.tap(find.text('Retry'));

    expect(clearCount, 1);
    expect(refreshCount, 1);
  });

  testWidgets('pull to refresh invokes the refresh callback', (tester) async {
    var refreshCount = 0;

    await tester.pumpWidget(
      wrap(
        StoryList(
          stories: List<Story>.generate(8, story),
          isLoading: false,
          canLoadMore: false,
          onRefresh: () async => refreshCount++,
          onLoadMore: () {},
          onClearError: () {},
          emptyMessage: 'No stories yet.',
        ),
      ),
    );

    final refreshFuture =
        tester
            .state<RefreshIndicatorState>(find.byType(RefreshIndicator))
            .show();
    await tester.pump();
    await tester.pumpAndSettle();
    await refreshFuture;

    expect(refreshCount, 1);
  });

  testWidgets('scrolling within 200 pixels of the end loads more', (
    tester,
  ) async {
    var loadMoreCount = 0;

    await tester.pumpWidget(
      wrap(
        StoryList(
          stories: List<Story>.generate(30, story),
          isLoading: false,
          canLoadMore: true,
          onRefresh: () async {},
          onLoadMore: () => loadMoreCount++,
          onClearError: () {},
          emptyMessage: 'No stories yet.',
        ),
      ),
    );

    await tester.scrollUntilVisible(
      find.byType(CircularProgressIndicator),
      500,
      scrollable: find.byType(Scrollable),
    );
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(loadMoreCount, 1);
  });

  testWidgets('shows a trailing spinner while loading more stories', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(
        StoryList(
          stories: List<Story>.generate(30, story),
          isLoading: true,
          canLoadMore: false,
          onRefresh: () async {},
          onLoadMore: () {},
          onClearError: () {},
          emptyMessage: 'No stories yet.',
        ),
      ),
    );

    await tester.scrollUntilVisible(
      find.byType(CircularProgressIndicator),
      500,
      scrollable: find.byType(Scrollable),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}
