import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:new_words/entities/story.dart';
import 'package:new_words/providers/stories_provider.dart';
import 'package:new_words/features/stories/presentation/widgets/story_list.dart';
import 'package:new_words/features/stories/presentation/widgets/generate_stories_dialog.dart';
import 'package:new_words/generated/app_localizations.dart';
import 'package:new_words/theme/new_words_theme.dart';
import 'package:new_words/services/legal_link_launcher.dart';

class StoriesScreen extends StatefulWidget {
  const StoriesScreen({super.key, this.reportLauncher, this.learningLanguage});

  final LegalLinkLauncher? reportLauncher;
  final String? learningLanguage;

  @override
  State<StoriesScreen> createState() => _StoriesScreenState();
}

class _StoriesScreenState extends State<StoriesScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late int _currentTab;
  bool _hasAutoSwitched = false;
  bool _hasLoadedData = false;
  bool _initialLoadScheduled = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _currentTab = _tabController.index;
    _tabController.addListener(_onTabControllerChanged);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_hasLoadedData) return;

    // Lazy loading: Load data only when this page is first accessed
    _hasLoadedData = true;
    _initialLoadScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _initialLoadScheduled = false;
      _loadInitialDataAndCheckAutoSwitch();
    });
  }

  @override
  void didUpdateWidget(covariant StoriesScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.learningLanguage == widget.learningLanguage ||
        _initialLoadScheduled) {
      return;
    }

    final requestedLanguage = widget.learningLanguage;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || widget.learningLanguage != requestedLanguage) return;
      _reloadForLearningLanguageChange();
    });
  }

  Future<void> _loadInitialDataAndCheckAutoSwitch({
    int? expectedGeneration,
  }) async {
    final provider = Provider.of<StoriesProvider>(context, listen: false);
    final generation = expectedGeneration ?? provider.storyDataGeneration;
    await provider.fetchMyStories();
    if (!mounted || provider.storyDataGeneration != generation) return;
    await _checkAndAutoSwitchToDiscover(generation);
  }

  Future<void> _reloadForLearningLanguageChange() async {
    _hasAutoSwitched = false;
    final provider = Provider.of<StoriesProvider>(context, listen: false);
    final generation = provider.invalidateStoryData();
    Future<void>? visibleTabReload;

    // Start the list that is already visible before waiting for My Stories.
    // Otherwise an empty Discover list renders its empty state during the
    // language-scoped reload instead of showing a loading state.
    switch (_tabController.index) {
      case 1:
        if (provider.needsStorySquare) {
          visibleTabReload = provider.fetchStorySquare();
        }
        break;
      case 2:
        if (provider.needsFavorites) {
          visibleTabReload = provider.fetchFavoriteStories();
        }
        break;
    }

    await _loadInitialDataAndCheckAutoSwitch(expectedGeneration: generation);
    if (!mounted || provider.storyDataGeneration != generation) return;

    if (visibleTabReload != null) await visibleTabReload;
  }

  Future<void> _checkAndAutoSwitchToDiscover(int generation) async {
    if (_hasAutoSwitched) return; // Only auto-switch once

    final provider = Provider.of<StoriesProvider>(context, listen: false);

    // If My Stories is empty and we're on the My Stories tab, switch to Discover
    if (provider.storyDataGeneration != generation ||
        provider.myStories.isNotEmpty ||
        provider.isLoadingMyStories ||
        _tabController.index != 0) {
      return;
    }

    if (provider.needsStorySquare) {
      await provider.fetchStorySquare();
    }
    if (!mounted ||
        provider.storyDataGeneration != generation ||
        _hasAutoSwitched ||
        provider.myStories.isNotEmpty ||
        provider.isLoadingMyStories ||
        provider.isLoadingStorySquare ||
        provider.storySquare.isEmpty ||
        _tabController.index != 0) {
      return;
    }

    _hasAutoSwitched = true;
    _tabController.animateTo(1);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // Swipes, taps and animateTo all end up here. An animated change notifies
  // twice, at its start and at its end.
  void _onTabControllerChanged() {
    if (_tabController.index == _currentTab) return;
    _currentTab = _tabController.index;
    _loadTabIfNeeded(_currentTab);
  }

  void _loadTabIfNeeded(int index) {
    final provider = Provider.of<StoriesProvider>(context, listen: false);

    switch (index) {
      case 0: // My Stories
        if (provider.needsMyStories) {
          final generation = provider.storyDataGeneration;
          provider.fetchMyStories().then((_) {
            // Check for auto-switch after manual refresh
            if (mounted &&
                provider.storyDataGeneration == generation &&
                !_hasAutoSwitched) {
              _checkAndAutoSwitchToDiscover(generation);
            }
          });
        }
        break;
      case 1: // Story Square
        if (provider.needsStorySquare) {
          provider.fetchStorySquare();
        }
        break;
      case 2: // Favorites
        if (provider.needsFavorites) {
          provider.fetchFavoriteStories();
        }
        break;
    }
  }

  void _showGenerateDialog() async {
    final result = await showDialog<List<Story>>(
      context: context,
      builder: (context) => const GenerateStoriesDialog(),
    );

    if (!mounted || result == null || result.isEmpty) return;

    // Show the new stories in "My Stories", with the older ones behind them
    if (_tabController.index != 0) {
      _tabController.animateTo(0);
    } else {
      _loadTabIfNeeded(0);
    }
  }

  PreferredSizeWidget _buildStoryTabs(
    BuildContext context,
    AppLocalizations localizations,
  ) {
    final theme = Theme.of(context);
    final colors = context.newWordsPalette;
    final radii = context.newWordsRadii;
    const tabPadding = EdgeInsets.fromLTRB(12, 4, 12, 8);
    final tabBar = TabBar(
      controller: _tabController,
      // The controller does not notify when the current tab is tapped; that tap
      // retries an empty list.
      onTap: _loadTabIfNeeded,
      indicator: BoxDecoration(
        color: colors.accentSoft,
        borderRadius: radii.pill,
      ),
      indicatorSize: TabBarIndicatorSize.tab,
      indicatorPadding: const EdgeInsets.all(4),
      dividerColor: Colors.transparent,
      labelColor: colors.accent,
      unselectedLabelColor: colors.muted,
      labelStyle: theme.textTheme.labelLarge,
      unselectedLabelStyle: theme.textTheme.labelLarge,
      overlayColor: WidgetStatePropertyAll(
        colors.accentSoft.withValues(alpha: 0.5),
      ),
      tabs: [
        Tab(text: localizations.myStoriesTab, icon: const Icon(Icons.book)),
        Tab(text: localizations.discoverTab, icon: const Icon(Icons.explore)),
        Tab(text: localizations.favoritesTab, icon: const Icon(Icons.favorite)),
      ],
    );

    return PreferredSize(
      preferredSize: Size.fromHeight(
        tabBar.preferredSize.height + tabPadding.vertical,
      ),
      child: Padding(
        padding: tabPadding,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: colors.tagBackground,
            borderRadius: radii.pill,
          ),
          child: tabBar,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.storiesTitle),
        bottom: _buildStoryTabs(context, AppLocalizations.of(context)!),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _showGenerateDialog,
            tooltip: AppLocalizations.of(context)!.generateStoriesTooltip,
          ),
        ],
      ),
      body: Consumer<StoriesProvider>(
        builder:
            (context, provider, child) => TabBarView(
              controller: _tabController,
              children: [
                // My Stories Tab
                StoryList(
                  key: const PageStorageKey('my_stories'),
                  stories: provider.myStories,
                  isLoading: provider.isLoadingMyStories,
                  error: provider.myStoriesError,
                  canLoadMore: provider.canLoadMoreMyStories,
                  onRefresh:
                      () =>
                          Provider.of<StoriesProvider>(
                            context,
                            listen: false,
                          ).refreshMyStories(),
                  onLoadMore:
                      () => Provider.of<StoriesProvider>(
                        context,
                        listen: false,
                      ).fetchMyStories(loadMore: true),
                  onClearError:
                      () =>
                          Provider.of<StoriesProvider>(
                            context,
                            listen: false,
                          ).clearMyStoriesError(),
                  emptyMessage: AppLocalizations.of(context)!.noStoriesYet,
                  reportLauncher: widget.reportLauncher,
                ),
                // Story Square Tab
                StoryList(
                  key: const PageStorageKey('story_square'),
                  stories: provider.storySquare,
                  isLoading: provider.isLoadingStorySquare,
                  error: provider.storySquareError,
                  canLoadMore: provider.canLoadMoreStorySquare,
                  onRefresh:
                      () =>
                          Provider.of<StoriesProvider>(
                            context,
                            listen: false,
                          ).refreshStorySquare(),
                  onLoadMore:
                      () => Provider.of<StoriesProvider>(
                        context,
                        listen: false,
                      ).fetchStorySquare(loadMore: true),
                  onClearError:
                      () =>
                          Provider.of<StoriesProvider>(
                            context,
                            listen: false,
                          ).clearStorySquareError(),
                  emptyMessage: AppLocalizations.of(context)!.noDiscoverStories,
                  reportLauncher: widget.reportLauncher,
                ),
                // Favorites Tab
                StoryList(
                  key: const PageStorageKey('favorite_stories'),
                  stories: provider.favoriteStories,
                  isLoading: provider.isLoadingFavorites,
                  error: provider.favoritesError,
                  canLoadMore: provider.canLoadMoreFavorites,
                  onRefresh:
                      () =>
                          Provider.of<StoriesProvider>(
                            context,
                            listen: false,
                          ).refreshFavoriteStories(),
                  onLoadMore:
                      () => Provider.of<StoriesProvider>(
                        context,
                        listen: false,
                      ).fetchFavoriteStories(loadMore: true),
                  onClearError:
                      () =>
                          Provider.of<StoriesProvider>(
                            context,
                            listen: false,
                          ).clearFavoritesError(),
                  emptyMessage: AppLocalizations.of(context)!.noFavoriteStories,
                  reportLauncher: widget.reportLauncher,
                ),
              ],
            ),
      ),
    );
  }
}
