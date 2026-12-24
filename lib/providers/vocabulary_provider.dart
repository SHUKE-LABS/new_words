import 'package:new_words/app_config.dart';
import 'package:new_words/entities/add_word_request.dart';
import 'package:new_words/entities/review.dart';
import 'package:new_words/entities/word_explanation.dart';
import 'package:new_words/entities/explanations_response.dart';
import 'package:new_words/entities/lookup_word_response.dart';
import 'package:new_words/common/foundation/foundation.dart';
import 'package:new_words/services/vocabulary_service_v2.dart';
import 'package:new_words/user_session.dart'; // To get language preferences
import 'package:new_words/providers/load_more.dart';
import 'package:new_words/providers/provider_base.dart';

typedef _ExplanationsKey = ({
  int wordCollectionId,
  String learningLanguage,
  String explanationLanguage,
});

class VocabularyProvider extends AuthAwareProvider {
  final VocabularyServiceV2 _vocabularyService;

  /// Maximum number of pending polls after the initial add request, so at most
  /// [maxAddWordRetries] + 1 service calls are made for a single word.
  final int maxAddWordRetries;

  /// Delay before the first retry; doubles each round up to [maxRetryDelay].
  final Duration initialRetryDelay;

  /// Upper bound for the exponential backoff delay.
  final Duration maxRetryDelay;

  bool _isDisposed = false;

  VocabularyProvider(
    this._vocabularyService, {
    this.maxAddWordRetries = 30,
    this.initialRetryDelay = const Duration(seconds: 1),
    this.maxRetryDelay = const Duration(seconds: 10),
  });

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }

  List<WordExplanation> _words = [];

  bool _shouldScrollToTop = false;
  bool get shouldScrollToTop => _shouldScrollToTop;

  void resetScrollFlag() {
    _shouldScrollToTop = false;
  }

  List<WordExplanation> get words => _words;

  bool _isLoadingList = false;
  bool get isLoadingList => _isLoadingList;

  bool _isLoadingAdd = false;
  bool get isLoadingAdd => _isLoadingAdd;

  bool _isRefreshing = false;
  bool get isRefreshing => _isRefreshing;

  String? _listError;
  String? get listError => _listError;

  String? _addError;
  String? get addError => _addError;

  int? _addErrorCode;
  int? get addErrorCode => _addErrorCode;

  int _totalWords = 0;
  final int _pageSize = AppConfig.pageSize; // Get page size from AppConfig

  bool get canLoadMore => _words.length < _totalWords;

  Future<void> fetchWords({bool loadMore = false}) async {
    if (_isLoadingList) return;
    if (loadMore && !canLoadMore) return;

    _isLoadingList = true;
    _listError = null;
    if (!loadMore) {
      _words = [];
    }
    notifyListeners();

    try {
      if (loadMore) {
        final next = await fetchNextItems(
          fetchPage: (page) => _vocabularyService.listWords(page, _pageSize),
          loaded: () => _words,
          idOf: (word) => word.id,
          pageSize: _pageSize,
        );
        _words.addAll(next.items);
        _totalWords = next.totalCount;
      } else {
        final pageData = await _vocabularyService.listWords(1, _pageSize);
        _words = pageData.dataList;
        _totalWords = pageData.totalCount;
      }
    } on ServiceException catch (e) {
      _listError = e.message;
    } catch (e) {
      _listError = e.toString();
    } finally {
      _isLoadingList = false;
      notifyListeners();
    }
  }

  Future<void> refreshWords() async {
    _words = [];
    await fetchWords();
  }

  Future<WordExplanation?> addNewWord(String wordText) async {
    if (_isLoadingAdd) return null;

    _isLoadingAdd = true;
    _addError = null;
    _addErrorCode = null;
    notifyListeners();

    final session = UserSession();
    final learningLanguage = session.currentLearningLanguage;
    final nativeLanguage = session.nativeLanguage;

    if (learningLanguage == null || learningLanguage.isEmpty) {
      _addError = "Learning language not set.";
      _isLoadingAdd = false;
      notifyListeners();
      return null;
    }
    if (nativeLanguage == null || nativeLanguage.isEmpty) {
      _addError = "Native language not set.";
      _isLoadingAdd = false;
      notifyListeners();
      return null;
    }

    final request = AddWordRequest(
      wordText: wordText,
      learningLanguage: learningLanguage,
      explanationLanguage: nativeLanguage,
      localTimezone: AppConfig.timezone,
    );
    try {
      final newWord = await _addWordWithAutomaticRetry(request);

      // The provider may have been disposed while the retry loop was polling;
      // touching state or notifying listeners after that point throws.
      if (_isDisposed) return null;

      if (_words.isNotEmpty) {
        // Check if this WordExplanation already exists in the list (by ID)
        final existingIndex = _words.indexWhere((w) => w.id == newWord.id);

        if (existingIndex != -1) {
          // WordExplanation exists - remove from old position and re-insert at beginning
          _words.removeAt(existingIndex);
          _words.insert(0, newWord);

          // Set flag to trigger scroll to top
          _shouldScrollToTop = true;
        } else {
          // New WordExplanation - add to beginning and increment total
          _words.insert(0, newWord);
          _totalWords++;
        }
      }
      _isLoadingAdd = false;
      notifyListeners();
      if (_words.isEmpty) {
        await fetchWords(loadMore: false);
      }
      return newWord;
    } on ServiceException catch (e) {
      _addError = e.message;
      _addErrorCode = e.errorCode;
    } catch (e) {
      _addError = e.toString();
      _addErrorCode = null;
    } finally {
      _isLoadingAdd = false;
      if (!_isDisposed) notifyListeners();
    }
    return null;
  }

  /// Looks up a word explanation without adding it to the user's list.
  Future<LookupWordResponse> lookupWord(String wordText) async {
    final session = UserSession();
    final learningLanguage = session.currentLearningLanguage;
    final nativeLanguage = session.nativeLanguage;

    if (learningLanguage == null || learningLanguage.isEmpty) {
      throw const ApiBusinessException('Learning language not set.');
    }
    if (nativeLanguage == null || nativeLanguage.isEmpty) {
      throw const ApiBusinessException('Native language not set.');
    }

    final request = AddWordRequest(
      wordText: wordText,
      learningLanguage: learningLanguage,
      explanationLanguage: nativeLanguage,
    );
    return _vocabularyService.lookupWord(request);
  }

  /// Polls the backend until the explanation is ready.
  ///
  /// The backend answers `status == 1` while the explanation job is still
  /// running. Retries are bounded by [maxAddWordRetries] and spaced by an
  /// exponential backoff starting at [initialRetryDelay] and capped at
  /// [maxRetryDelay]. Disposal cancels the loop.
  Future<WordExplanation> _addWordWithAutomaticRetry(
    AddWordRequest request,
  ) async {
    var delay = initialRetryDelay;

    for (var attempt = 0; attempt <= maxAddWordRetries; attempt++) {
      if (_isDisposed) {
        throw const ApiBusinessException('Add word cancelled.');
      }

      final payload = await _vocabularyService.addWordRaw(request);

      if (_isDisposed) {
        throw const ApiBusinessException('Add word cancelled.');
      }

      if (payload['status'] != 1) {
        return WordExplanation.fromJson(payload);
      }

      if (attempt == maxAddWordRetries) {
        break;
      }

      await Future.delayed(delay);
      final nextDelayMs = delay.inMilliseconds * 2;
      delay =
          nextDelayMs >= maxRetryDelay.inMilliseconds
              ? maxRetryDelay
              : Duration(milliseconds: nextDelayMs);
    }

    throw const ApiBusinessException(
      'Explanation is taking longer than expected. Please try again.',
    );
  }

  Future<bool> deleteWord(int wordId) async {
    try {
      await _vocabularyService.deleteWord(wordId);
      // Remove the word from the list
      _words.removeWhere((word) => word.id == wordId);
      _totalWords--; // Decrement total words
      notifyListeners();
      return true;
    } catch (e) {
      return false;
    }
  }

  // Cache for explanations. The same word has a separate set of explanations
  // for each language pair, so the pair is part of the key.
  final Map<_ExplanationsKey, ExplanationsResponse> _explanationsCache = {};

  static _ExplanationsKey _keyFor(WordExplanation word) => (
    wordCollectionId: word.wordCollectionId,
    learningLanguage: word.learningLanguage,
    explanationLanguage: word.explanationLanguage,
  );

  Future<RefreshResult> refreshExplanation(WordExplanation explanation) async {
    if (_isRefreshing) return RefreshResult.error('Already refreshing');

    _isRefreshing = true;
    notifyListeners();

    try {
      final result = await _vocabularyService.refreshExplanation(explanation);

      if (!result.wasUpdated) {
        // No refresh was needed - use backend message
        _isRefreshing = false;
        notifyListeners();
        return RefreshResult.noUpdate(
          result.message ?? 'No update needed',
          errorCode: result.errorCode,
        );
      }

      // Invalidate cache to force reload
      _explanationsCache.remove(_keyFor(explanation));

      // Note: We don't update _words list here because:
      // 1. Refresh creates a NEW explanation with a NEW id
      // 2. User's default explanation remains unchanged (still the old id)
      // 3. The detail screen will reload and show all explanations including the new one

      _isRefreshing = false;
      notifyListeners();
      return RefreshResult.success(result.explanation!);
    } on ServiceException catch (e) {
      _isRefreshing = false;
      notifyListeners();
      return RefreshResult.error(e.message);
    } catch (e) {
      _isRefreshing = false;
      notifyListeners();
      return RefreshResult.error(
        'Failed to refresh explanation: ${e.toString()}',
      );
    }
  }

  Future<ExplanationsResponse> loadExplanationsForWord(
    WordExplanation word,
  ) async {
    final cached = _explanationsCache[_keyFor(word)];
    if (cached != null) {
      return cached;
    }

    try {
      final response = await _vocabularyService.getExplanationsForWord(
        word.wordCollectionId,
        word.learningLanguage,
        word.explanationLanguage,
      );

      _explanationsCache[_keyFor(word)] = response;
      notifyListeners();

      return response;
    } catch (e) {
      rethrow;
    }
  }

  Future<void> switchExplanation(
    int wordCollectionId,
    int newExplanationId,
  ) async {
    try {
      await _vocabularyService.switchDefaultExplanation(
        wordCollectionId,
        newExplanationId,
      );

      for (final MapEntry(:key, value: response)
          in _explanationsCache.entries) {
        for (final explanation in response.explanations) {
          if (explanation.id != newExplanationId) continue;
          response.userDefaultExplanationId = newExplanationId;
          _replaceListEntry(key, explanation);
        }
      }

      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  /// Puts [explanation] in the list entry of the word identified by [key].
  ///
  /// The server knows the learner's word by its preferred explanation, so the
  /// entry needs that ID for deleting and re-adding to find the word. The
  /// timestamps stay: they record when the learner used the word, and the list
  /// groups by them. The review state stays too: it belongs to the word, and
  /// [explanation] does not carry it.
  void _replaceListEntry(_ExplanationsKey key, WordExplanation explanation) {
    final index = _words.indexWhere((word) => _keyFor(word) == key);
    if (index == -1) return;

    final entry = _words[index];
    _words[index] = WordExplanation(
      id: explanation.id,
      wordCollectionId: explanation.wordCollectionId,
      wordText: explanation.wordText,
      learningLanguage: explanation.learningLanguage,
      explanationLanguage: explanation.explanationLanguage,
      markdownExplanation: explanation.markdownExplanation,
      speechRanges: explanation.speechRanges,
      pronunciation: explanation.pronunciation,
      definitions: explanation.definitions,
      examples: explanation.examples,
      createdAt: entry.createdAt,
      updatedAt: entry.updatedAt,
      providerModelName: explanation.providerModelName,
      reviewLevel: entry.reviewLevel,
      seenCount: entry.seenCount,
      nextDueDate: entry.nextDueDate,
      lastGradedDate: entry.lastGradedDate,
    );
  }

  /// Update the list entry of a word that was just graded.
  void applyReviewState(WordReviewState state) {
    final index = _words.indexWhere(
      (word) => word.id == state.wordExplanationId,
    );
    if (index == -1) return;

    _words[index] = _words[index].withReviewState(state);
    notifyListeners();
  }

  /// Clear all cached data when user logs out
  @override
  void clearAllData() {
    _words = [];
    _explanationsCache.clear();
    _isLoadingList = false;
    _isLoadingAdd = false;
    _isRefreshing = false;
    _listError = null;
    _addError = null;
    _addErrorCode = null;
    _totalWords = 0;
    // Force immediate UI update
    notifyListeners();
  }

  /// Load initial data when user logs in
  @override
  Future<void> onLogin() async {
    await fetchWords();
  }
}

// Result class for refresh operations
class RefreshResult {
  final bool isSuccess;
  final bool wasUpdated;
  final String message;
  final WordExplanation? updatedExplanation;

  /// Backend business error code that explains why nothing was updated.
  final int? errorCode;

  RefreshResult._(
    this.isSuccess,
    this.wasUpdated,
    this.message,
    this.updatedExplanation, {
    this.errorCode,
  });

  factory RefreshResult.success(WordExplanation explanation) {
    return RefreshResult._(
      true,
      true,
      'Explanation refreshed successfully',
      explanation,
    );
  }

  factory RefreshResult.noUpdate(String message, {int? errorCode}) {
    return RefreshResult._(true, false, message, null, errorCode: errorCode);
  }

  factory RefreshResult.error(String message) {
    return RefreshResult._(false, false, message, null);
  }
}
