import 'package:flutter/foundation.dart';
import 'package:new_words/app_config.dart';
import 'package:new_words/entities/story.dart';
import 'package:new_words/common/foundation/service_exceptions.dart';
import 'package:new_words/services/stories_service_v2.dart';
import 'package:new_words/providers/load_more.dart';
import 'package:new_words/providers/provider_base.dart';

class StoriesProvider extends AuthAwareProvider {
  final StoriesServiceV2 _storiesService;

  StoriesProvider(this._storiesService);

  // My Stories state
  List<Story> _myStories = [];
  List<Story> get myStories => _myStories;
  bool _isLoadingMyStories = false;
  bool get isLoadingMyStories => _isLoadingMyStories;
  String? _myStoriesError;
  String? get myStoriesError => _myStoriesError;
  int _myStoriesTotalCount = 0;
  final int _pageSize = AppConfig.pageSize;

  // Story Square state
  List<Story> _storySquare = [];
  List<Story> get storySquare => _storySquare;
  bool _isLoadingStorySquare = false;
  bool get isLoadingStorySquare => _isLoadingStorySquare;
  String? _storySquareError;
  String? get storySquareError => _storySquareError;
  int _storySquareCurrentPage = 1;
  int _storySquareTotalCount = 0;

  // Favorite Stories state
  List<Story> _favoriteStories = [];
  List<Story> get favoriteStories => _favoriteStories;
  bool _isLoadingFavorites = false;
  bool get isLoadingFavorites => _isLoadingFavorites;
  String? _favoritesError;
  String? get favoritesError => _favoritesError;
  int _favoritesTotalCount = 0;

  // Story Generation state
  bool _isGenerating = false;
  bool get isGenerating => _isGenerating;
  String? _generateError;
  String? get generateError => _generateError;
  int? _generatingDataGeneration;

  // Each story-list request captures this generation. Invalidating the story
  // data lets a newer language-scoped request replace the old one without
  // allowing the old response (or its finally block) to touch current state.
  int _storyDataGeneration = 0;
  int get storyDataGeneration => _storyDataGeneration;

  // Whether page 1 has loaded since the list was last cleared. A story can be
  // inserted into a list that never loaded, so a non-empty list proves nothing.
  bool _myStoriesLoaded = false;
  bool _storySquareLoaded = false;
  bool _favoritesLoaded = false;

  /// Whether a view that is about to show the list must fetch page 1 first.
  bool get needsMyStories =>
      !_isLoadingMyStories && (!_myStoriesLoaded || _myStories.isEmpty);
  bool get needsStorySquare =>
      !_isLoadingStorySquare && (!_storySquareLoaded || _storySquare.isEmpty);
  bool get needsFavorites =>
      !_isLoadingFavorites && (!_favoritesLoaded || _favoriteStories.isEmpty);

  // Pagination helpers
  bool get canLoadMoreMyStories => _myStories.length < _myStoriesTotalCount;
  bool get canLoadMoreStorySquare =>
      _storySquare.length < _storySquareTotalCount;
  bool get canLoadMoreFavorites =>
      _favoriteStories.length < _favoritesTotalCount;

  /// Invalidate language-scoped story lists without cancelling story
  /// generation. An in-flight generation keeps its busy state until it
  /// completes, but its result is discarded if it belongs to the old data
  /// generation.
  int invalidateStoryData() {
    _storyDataGeneration++;
    _clearStoryData();
    _generateError = null;
    notifyListeners();
    return _storyDataGeneration;
  }

  // Fetch My Stories
  Future<void> fetchMyStories({bool loadMore = false}) async {
    if (_isLoadingMyStories) return;
    if (loadMore && !canLoadMoreMyStories) return;

    final requestGeneration = _storyDataGeneration;

    _isLoadingMyStories = true;
    _myStoriesError = null;
    if (!loadMore) {
      _myStories = [];
      _myStoriesLoaded = false;
    }
    notifyListeners();

    try {
      if (loadMore) {
        final next = await fetchNextItems(
          fetchPage: (page) => _storiesService.getMyStories(page, _pageSize),
          loaded: () => _myStories,
          idOf: (story) => story.id,
          pageSize: _pageSize,
        );
        if (requestGeneration != _storyDataGeneration) return;
        _myStories.addAll(next.items);
        _myStoriesTotalCount = next.totalCount;
      } else {
        final pageData = await _storiesService.getMyStories(1, _pageSize);
        if (requestGeneration != _storyDataGeneration) return;
        _myStories = pageData.dataList;
        _myStoriesTotalCount = pageData.totalCount;
        _myStoriesLoaded = true;
      }
    } on ServiceException catch (e) {
      if (requestGeneration == _storyDataGeneration) {
        _myStoriesError = e.message;
      }
    } catch (e) {
      if (requestGeneration == _storyDataGeneration) {
        _myStoriesError = e.toString();
      }
    } finally {
      if (requestGeneration == _storyDataGeneration) {
        _isLoadingMyStories = false;
        notifyListeners();
      }
    }
  }

  // Fetch Story Square
  Future<void> fetchStorySquare({bool loadMore = false}) async {
    if (_isLoadingStorySquare) return;
    if (loadMore && !canLoadMoreStorySquare) return;

    final requestGeneration = _storyDataGeneration;

    _isLoadingStorySquare = true;
    _storySquareError = null;
    if (!loadMore) {
      _storySquareCurrentPage = 1;
      _storySquare = [];
      _storySquareLoaded = false;
    }
    notifyListeners();

    try {
      final pageData = await _storiesService.getStorySquare(
        _storySquareCurrentPage,
        _pageSize,
      );
      if (requestGeneration != _storyDataGeneration) return;
      if (loadMore) {
        _storySquare.addAll(pageData.dataList);
      } else {
        _storySquare = pageData.dataList;
        _storySquareLoaded = true;
      }
      _storySquareTotalCount = pageData.totalCount;
      if (pageData.dataList.isNotEmpty) {
        _storySquareCurrentPage++;
      }
    } on ServiceException catch (e) {
      if (requestGeneration == _storyDataGeneration) {
        _storySquareError = e.message;
      }
    } catch (e) {
      if (requestGeneration == _storyDataGeneration) {
        _storySquareError = e.toString();
      }
    } finally {
      if (requestGeneration == _storyDataGeneration) {
        _isLoadingStorySquare = false;
        notifyListeners();
      }
    }
  }

  // Fetch Favorite Stories
  Future<void> fetchFavoriteStories({bool loadMore = false}) async {
    if (_isLoadingFavorites) return;
    if (loadMore && !canLoadMoreFavorites) return;

    final requestGeneration = _storyDataGeneration;

    _isLoadingFavorites = true;
    _favoritesError = null;
    if (!loadMore) {
      _favoriteStories = [];
      _favoritesLoaded = false;
    }
    notifyListeners();

    try {
      if (loadMore) {
        final next = await fetchNextItems(
          fetchPage: (page) =>
              _storiesService.getMyFavoriteStories(page, _pageSize),
          loaded: () => _favoriteStories,
          idOf: (story) => story.id,
          pageSize: _pageSize,
        );
        if (requestGeneration != _storyDataGeneration) return;
        _favoriteStories.addAll(next.items);
        _favoritesTotalCount = next.totalCount;
      } else {
        final pageData = await _storiesService.getMyFavoriteStories(
          1,
          _pageSize,
        );
        if (requestGeneration != _storyDataGeneration) return;
        _favoriteStories = pageData.dataList;
        _favoritesTotalCount = pageData.totalCount;
        _favoritesLoaded = true;
      }
    } on ServiceException catch (e) {
      if (requestGeneration == _storyDataGeneration) {
        _favoritesError = e.message;
      }
    } catch (e) {
      if (requestGeneration == _storyDataGeneration) {
        _favoritesError = e.toString();
      }
    } finally {
      if (requestGeneration == _storyDataGeneration) {
        _isLoadingFavorites = false;
        notifyListeners();
      }
    }
  }

  // Generate Stories
  Future<List<Story>?> generateStories({List<String>? customWords}) async {
    if (_isGenerating) return null;

    final requestGeneration = _storyDataGeneration;
    _isGenerating = true;
    _generatingDataGeneration = requestGeneration;
    _generateError = null;
    notifyListeners();

    try {
      final newStories = await _storiesService.generateStories(
        customWords: customWords,
      );

      if (requestGeneration != _storyDataGeneration) return null;

      _insertGenerated(newStories);

      return newStories;
    } on ServiceException catch (e) {
      if (requestGeneration == _storyDataGeneration) {
        _generateError = e.message;
      }
    } catch (e) {
      if (requestGeneration == _storyDataGeneration) {
        _generateError = e.toString();
      }
    } finally {
      if (_generatingDataGeneration == requestGeneration) {
        _isGenerating = false;
        _generatingDataGeneration = null;
        notifyListeners();
      }
    }
    return null;
  }

  // Regenerate stories with the same word list as an existing story
  Future<List<Story>?> regenerateStoriesFromExisting(
    Story existingStory,
  ) async {
    if (_isGenerating) return null;

    final requestGeneration = _storyDataGeneration;
    _isGenerating = true;
    _generatingDataGeneration = requestGeneration;
    _generateError = null;
    notifyListeners();

    try {
      final newStories = await _storiesService.generateStories(
        customWords: existingStory.vocabularyWords,
      );

      if (requestGeneration != _storyDataGeneration) return null;

      _insertGenerated(newStories);

      return newStories;
    } on ServiceException catch (e) {
      if (requestGeneration == _storyDataGeneration) {
        _generateError = e.message;
      }
    } catch (e) {
      if (requestGeneration == _storyDataGeneration) {
        _generateError = e.toString();
      }
    } finally {
      if (_generatingDataGeneration == requestGeneration) {
        _isGenerating = false;
        _generatingDataGeneration = null;
        notifyListeners();
      }
    }
    return null;
  }

  // A My Stories load that ran during the generation can already have returned
  // some of the new stories.
  void _insertGenerated(List<Story> newStories) {
    final listedIds = _myStories.map((s) => s.id).toSet();
    final unlisted = newStories.where((s) => !listedIds.contains(s.id));
    // My Stories lists the newest first; the server returns new stories
    // oldest first.
    final added = unlisted.toList().reversed;
    _myStories = [...added, ..._myStories];
    _myStoriesTotalCount += added.length;
  }

  // Mark story as read if needed
  Future<void> markAsReadIfNeeded(Story story) async {
    if (story.firstReadAt != null) return; // Already read

    debugPrint('Marking story ${story.id} as read...');

    // Update local state immediately for better UX (optimistic update)
    final readTimestamp =
        DateTime.now().millisecondsSinceEpoch ~/ Duration.millisecondsPerSecond;
    final updatedStory = story.copyWith(firstReadAt: readTimestamp);

    // Update in all relevant lists first
    _updateStoryInLists(story.id, updatedStory);
    notifyListeners();

    // Then call service to mark as read on backend
    try {
      await _storiesService.markAsReadIfNeeded(story);
      debugPrint('Successfully marked story ${story.id} as read');
    } catch (e) {
      debugPrint('Failed to mark story as read: $e');
      // On error, revert the optimistic update
      _updateStoryInLists(story.id, story);
      notifyListeners();
    }
  }

  // Toggle favorite status
  Future<void> toggleFavorite(Story story) async {
    try {
      await _storiesService.toggleFavorite(story.id);

      // Update local state
      final updatedStory = story.copyWith(
        isFavorited: !story.isFavorited,
        favoriteCount:
            story.isFavorited
                ? story.favoriteCount - 1
                : story.favoriteCount + 1,
      );

      // Update in all relevant lists
      _updateStoryInLists(story.id, updatedStory);

      // Update favorites list based on new favorite status
      if (story.isFavorited) {
        // Unfavoriting: remove from favorites list (create new list instance)
        _favoriteStories =
            _favoriteStories.where((s) => s.id != story.id).toList();
        _favoritesTotalCount--;
      } else if (!_favoriteStories.any((s) => s.id == story.id)) {
        // Favoriting: add to favorites list (create new list instance), unless
        // a load that ran during the request already returned the story
        _favoriteStories = [updatedStory, ..._favoriteStories];
        _favoritesTotalCount++;
      }

      notifyListeners();
    } on ServiceException catch (e) {
      // Handle error - could show snackbar or toast
      debugPrint('Failed to toggle favorite: $e');
    }
  }

  // Helper method to update a story in all lists
  void _updateStoryInLists(int storyId, Story updatedStory) {
    bool hasChanges = false;

    // Helper function to check if story actually changed
    bool hasStoryChanged(Story existing, Story updated) {
      return existing.firstReadAt != updated.firstReadAt ||
          existing.isFavorited != updated.isFavorited ||
          existing.favoriteCount != updated.favoriteCount;
    }

    // Update in My Stories - always create new list to ensure context.select detects change
    final myStoriesIndex = _myStories.indexWhere((s) => s.id == storyId);
    if (myStoriesIndex != -1) {
      final existingStory = _myStories[myStoriesIndex];
      if (hasStoryChanged(existingStory, updatedStory)) {
        _myStories = List.from(_myStories)..[myStoriesIndex] = updatedStory;
        hasChanges = true;
      }
    }

    // Update in Story Square - always create new list to ensure context.select detects change
    final storySquareIndex = _storySquare.indexWhere((s) => s.id == storyId);
    if (storySquareIndex != -1) {
      final existingStory = _storySquare[storySquareIndex];
      if (hasStoryChanged(existingStory, updatedStory)) {
        _storySquare = List.from(_storySquare)
          ..[storySquareIndex] = updatedStory;
        hasChanges = true;
      }
    }

    // Update in Favorites - always create new list to ensure context.select detects change
    final favoritesIndex = _favoriteStories.indexWhere((s) => s.id == storyId);
    if (favoritesIndex != -1) {
      final existingStory = _favoriteStories[favoritesIndex];
      if (hasStoryChanged(existingStory, updatedStory)) {
        _favoriteStories = List.from(_favoriteStories)
          ..[favoritesIndex] = updatedStory;
        hasChanges = true;
      }
    }

    // Only notify listeners if there were actual changes
    if (hasChanges) {
      debugPrint('Story $storyId updated in lists - notifying listeners');
    }
  }

  // Refresh methods
  Future<void> refreshMyStories() => fetchMyStories();

  Future<void> refreshStorySquare() => fetchStorySquare();

  Future<void> refreshFavoriteStories() => fetchFavoriteStories();

  // Clear error methods
  void clearMyStoriesError() {
    _myStoriesError = null;
    notifyListeners();
  }

  void clearStorySquareError() {
    _storySquareError = null;
    notifyListeners();
  }

  void clearFavoritesError() {
    _favoritesError = null;
    notifyListeners();
  }

  void clearGenerateError() {
    _generateError = null;
    notifyListeners();
  }

  /// Clear all cached data when user logs out
  @override
  void clearAllData() {
    _storyDataGeneration++;
    _clearStoryData();

    // Clear Story Generation state
    _isGenerating = false;
    _generatingDataGeneration = null;
    _generateError = null;

    // Force immediate UI update
    notifyListeners();
  }

  void _clearStoryData() {
    // Clear My Stories state
    _myStories = [];
    _myStoriesLoaded = false;
    _isLoadingMyStories = false;
    _myStoriesError = null;
    _myStoriesTotalCount = 0;

    // Clear Story Square state
    _storySquare = [];
    _storySquareLoaded = false;
    _isLoadingStorySquare = false;
    _storySquareError = null;
    _storySquareCurrentPage = 1;
    _storySquareTotalCount = 0;

    // Clear Favorite Stories state
    _favoriteStories = [];
    _favoritesLoaded = false;
    _isLoadingFavorites = false;
    _favoritesError = null;
    _favoritesTotalCount = 0;
  }

  /// Load initial data when user logs in
  @override
  Future<void> onLogin() async {
    // Don't load data here - let the StoriesScreen load it when mounted
    // This implements lazy loading for better performance
  }
}
