import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:new_words/features/stories/presentation/widgets/story_list.dart';

void main() {
  Widget wrap(StoryList list) {
    return MaterialApp(home: Scaffold(body: list));
  }

  testWidgets('empty state keeps the tab message', (tester) async {
    await tester.pumpWidget(
      wrap(
        StoryList(
          stories: const [],
          isLoading: false,
          canLoadMore: false,
          onRefresh: () {},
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
          error: 'backend unavailable',
          canLoadMore: false,
          onRefresh: () => refreshCount++,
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
}
