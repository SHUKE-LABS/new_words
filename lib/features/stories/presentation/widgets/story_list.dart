import 'package:flutter/material.dart';
import 'package:new_words/entities/story.dart';
import 'package:new_words/features/stories/presentation/widgets/story_card.dart';
import 'package:new_words/common/widgets/state_message.dart';
import 'package:new_words/generated/app_localizations.dart';
import 'package:new_words/services/legal_link_launcher.dart';
import 'package:new_words/utils/error_text.dart';

class StoryList extends StatefulWidget {
  final List<Story> stories;
  final bool isLoading;
  final Object? error;
  final bool canLoadMore;
  final Future<void> Function() onRefresh;
  final VoidCallback onLoadMore;
  final VoidCallback onClearError;
  final String emptyMessage;
  final LegalLinkLauncher? reportLauncher;

  const StoryList({
    super.key,
    required this.stories,
    required this.isLoading,
    this.error,
    required this.canLoadMore,
    required this.onRefresh,
    required this.onLoadMore,
    required this.onClearError,
    required this.emptyMessage,
    this.reportLauncher,
  });

  @override
  State<StoryList> createState() => _StoryListState();
}

class _StoryListState extends State<StoryList> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      if (widget.canLoadMore && !widget.isLoading) {
        widget.onLoadMore();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    // Show error state
    if (widget.error != null && widget.stories.isEmpty) {
      return StateMessage(
        title: localizations.errorLoadingStories,
        subtitle: errorText(localizations, widget.error),
        variant: StateMessageVariant.error,
        action: ElevatedButton(
          onPressed: () {
            widget.onClearError();
            widget.onRefresh();
          },
          child: Text(localizations.retryButton),
        ),
      );
    }

    // Show empty state
    if (widget.stories.isEmpty && !widget.isLoading) {
      return StateMessage(title: widget.emptyMessage);
    }

    // Show loading state for initial load
    if (widget.stories.isEmpty && widget.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    // Show stories list
    return RefreshIndicator(
      onRefresh: widget.onRefresh,
      child: ListView.builder(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        itemCount:
            widget.stories.length +
            (widget.canLoadMore || widget.isLoading ? 1 : 0),
        itemBuilder: (context, index) {
          // Show loading indicator at the end
          if (index >= widget.stories.length) {
            return const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            );
          }

          final story = widget.stories[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: StoryCard(
              story: story,
              reportLauncher: widget.reportLauncher,
            ),
          );
        },
      ),
    );
  }
}
