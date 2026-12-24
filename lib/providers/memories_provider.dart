import 'package:intl/intl.dart';
import 'package:new_words/app_config.dart';
import 'package:new_words/entities/review.dart';
import 'package:new_words/entities/word_explanation.dart';
import 'package:new_words/services/memories_service_v2.dart';
import 'package:new_words/utils/timezone_helper.dart';
import 'package:new_words/providers/provider_base.dart';

typedef _LoadStamp = ({DateTime at, String timezone});

class MemoriesProvider extends AuthAwareProvider {
  final MemoriesServiceV2 _memoriesService;
  final DateTime Function() _clock;

  MemoriesProvider(this._memoriesService, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  // Spaced repetition words
  List<WordExplanation> _memoryWords = [];
  List<WordExplanation> get memoryWords => _memoryWords;

  // Words for specific date
  List<WordExplanation> _dateWords = [];
  List<WordExplanation> get dateWords => _dateWords;

  /// Today's review queue. Null until a load succeeds and after one fails, so
  /// it also tells whether the server supports reviews: all review UI needs it.
  DueReview? _dueReview;
  DueReview? get dueReview => _dueReview;
  int _dueReviewRequest = 0;

  // Changes when the data is cleared, so a browsing load that a logout
  // overtook can tell that its result belongs to the previous session.
  int _session = 0;

  // Whether each list was asked for, and when and for which timezone its latest
  // load started. The latter is null again once that load has failed.
  bool _hasRequestedMemories = false;
  _LoadStamp? _memoriesLoad;
  bool _hasRequestedDueReview = false;
  _LoadStamp? _dueReviewLoad;

  // Loading states
  bool _isLoadingMemories = false;
  bool get isLoadingMemories => _isLoadingMemories;

  bool _isLoadingDate = false;
  bool get isLoadingDate => _isLoadingDate;

  // Error states
  String? _memoriesError;
  String? get memoriesError => _memoriesError;

  String? _dateError;
  String? get dateError => _dateError;

  // Selected date for date-specific queries
  DateTime? _selectedDate;
  DateTime? get selectedDate => _selectedDate;

  /// Load spaced repetition words
  Future<void> loadSpacedRepetitionWords() async {
    if (_isLoadingMemories) return;

    final session = _session;
    _hasRequestedMemories = true;
    _memoriesLoad = _stamp();
    final result = await executeWithErrorHandling<List<WordExplanation>>(
      operation: () => _memoriesService.getSpacedRepetitionWords(),
      setLoading: (loading) {
        if (session == _session) _isLoadingMemories = loading;
      },
      setError: (error) {
        if (session == _session) _memoriesError = error;
      },
      operationName: 'load memories',
    );
    if (session != _session) return;

    if (result != null) {
      _memoryWords = result;
    } else {
      _memoriesLoad = null;
    }
  }

  /// Load today's review queue. A failure only hides the review UI: older
  /// servers have no such endpoint, and browsing does not depend on it.
  Future<void> loadDueReview() async {
    final request = ++_dueReviewRequest;
    _hasRequestedDueReview = true;
    _dueReviewLoad = _stamp();
    DueReview? result;
    try {
      result = await _memoriesService.getDueReviews();
    } catch (_) {
      result = null; // Already logged by the service.
    }
    // A newer load, or a logout, has replaced this one.
    if (request != _dueReviewRequest) return;

    _dueReview = result;
    if (result == null) _dueReviewLoad = null;
    notifyListeners();
  }

  /// Reload the lists that were loaded on an earlier date or for another
  /// timezone, or failed to load. A list no screen has asked for yet stays
  /// unloaded.
  Future<void> reloadStale() async {
    await Future.wait([
      if (_hasRequestedMemories && !_isCurrent(_memoriesLoad))
        loadSpacedRepetitionWords(),
      if (_hasRequestedDueReview && !_isCurrent(_dueReviewLoad))
        loadDueReview(),
    ]);
  }

  _LoadStamp _stamp() => (at: _clock(), timezone: AppConfig.timezone);

  /// The timezone is compared as well as the date: a load can share today's
  /// date in the new timezone although it was made for another day in the old.
  bool _isCurrent(_LoadStamp? load) {
    final timezone = AppConfig.timezone;
    if (load == null || load.timezone != timezone) return false;
    String dateKey(DateTime dateTime) =>
        TimezoneHelper.formatDateTime(dateTime, timezone, 'yyyy-MM-dd');
    return dateKey(load.at) == dateKey(_clock());
  }

  /// Grade a word and update the copies held here. Throws when the grade was
  /// not saved.
  Future<WordReviewState> gradeReview(
    WordExplanation word,
    ReviewGrade grade,
  ) async {
    final state = await _memoriesService.gradeReview(word.id, grade);
    WordExplanation update(WordExplanation held) =>
        held.id == state.wordExplanationId
            ? held.withReviewState(state)
            : held;
    _memoryWords = _memoryWords.map(update).toList();
    _dateWords = _dateWords.map(update).toList();
    notifyListeners();
    return state;
  }

  /// Load words for a specific date
  Future<void> loadWordsForDate(DateTime date) async {
    if (_isLoadingDate) return;

    final session = _session;
    _selectedDate = date;

    final result = await executeWithErrorHandling<List<WordExplanation>>(
      operation: () => _memoriesService.getWordsFromDate(date),
      setLoading: (loading) {
        if (session == _session) _isLoadingDate = loading;
      },
      setError: (error) {
        if (session == _session) _dateError = error;
      },
      operationName: 'load words for date',
    );
    if (session != _session) return;

    if (result != null) {
      _dateWords = result;
    }
  }

  /// Extract date from a word's createdAt timestamp and load words for that date
  Future<void> loadWordsForWordDate(WordExplanation word) async {
    // Wait for the configured-zone database so the query key and card date
    // cannot diverge when the device timezone differs from AppConfig.timezone.
    await TimezoneHelper.initialize();
    await loadWordsForDate(TimezoneHelper.dateOnlyFromKey(word.createdDate));
  }

  /// Refresh memories
  Future<void> refreshMemories() async {
    _memoryWords = [];
    await loadSpacedRepetitionWords();
  }

  /// Clear date-specific data
  void clearDateData() {
    _dateWords = [];
    _selectedDate = null;
    _dateError = null;
    notifyListeners();
  }

  /// Clear all data
  @override
  void clearAllData() {
    _session++;
    _memoryWords = [];
    _dateWords = [];
    _dueReview = null;
    _dueReviewRequest++;
    _hasRequestedMemories = false;
    _memoriesLoad = null;
    _hasRequestedDueReview = false;
    _dueReviewLoad = null;
    _selectedDate = null;
    _memoriesError = null;
    _dateError = null;
    _isLoadingMemories = false;
    _isLoadingDate = false;
    // Force immediate UI update
    notifyListeners();
  }

  /// Load initial data when user logs in
  @override
  Future<void> onLogin() async {
    // Don't load data here - let the MemoriesScreen load it when mounted
    // This implements lazy loading for better performance
  }

  /// Get spaced repetition text for a word
  String getSpacedRepetitionText(WordExplanation word) {
    return TimezoneHelper.getSpacedRepetitionText(
      word.createdAt,
      timezone: AppConfig.timezone,
      now: _clock(),
    );
  }

  /// Get formatted date string for selected date
  String get selectedDateString {
    if (_selectedDate == null) return '';
    return DateFormat('EEEE, MMM d, yyyy').format(_selectedDate!);
  }

  /// Check if there are any memory words available
  bool get hasMemoryWords => _memoryWords.isNotEmpty;

  /// Check if there are any words for the selected date
  bool get hasDateWords => _dateWords.isNotEmpty;

  /// Get total count of memory words
  int get memoryWordsCount => _memoryWords.length;

  /// Get total count of date words
  int get dateWordsCount => _dateWords.length;
}
