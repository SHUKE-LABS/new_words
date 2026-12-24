import 'package:new_words/apis/vocabulary_api_v2.dart';
import 'package:new_words/app_config.dart';
import 'package:new_words/common/foundation/foundation.dart';
import 'package:new_words/entities/review.dart';
import 'package:new_words/entities/word_explanation.dart';
import 'package:new_words/utils/app_logger.dart';
import 'package:new_words/utils/app_logger_interface.dart';
import 'package:new_words/utils/timezone_helper.dart';

/// Modern memories service implementation using BaseService foundation
///
/// This class replaces the old MemoriesService with standardized error handling,
/// logging patterns, and centralized exception management.
class MemoriesServiceV2 extends BaseService {
  final VocabularyApiV2 _vocabularyApi;
  final AppLoggerInterface _logger;

  MemoriesServiceV2({
    required VocabularyApiV2 vocabularyApi,
    AppLoggerInterface? logger,
  }) : _vocabularyApi = vocabularyApi,
       _logger = logger ?? AppLogger.instance;

  /// Get words for spaced repetition review
  Future<List<WordExplanation>> getSpacedRepetitionWords() async {
    _logger.d('MemoriesServiceV2: getSpacedRepetitionWords');
    logOperation('getSpacedRepetitionWords');

    try {
      final timezone = AppConfig.timezone;
      final response = await _vocabularyApi.getMemories(timezone);
      return await processResponse(response);
    } catch (e) {
      final error = ServiceExceptionFactory.fromException(e);
      _logger.e('MemoriesServiceV2: getSpacedRepetitionWords failed: $e');
      logError('getSpacedRepetitionWords', error);
      throw error;
    }
  }

  /// Get words learned on a specific date
  Future<List<WordExplanation>> getWordsFromDate(DateTime date) async {
    _logger.d('MemoriesServiceV2: getWordsFromDate');
    logOperation(
      'getWordsFromDate',
      parameters: {'date': date.toIso8601String()},
    );

    try {
      final timezone = AppConfig.timezone;
      final dateString = TimezoneHelper.formatDateForApi(date);

      final response = await _vocabularyApi.getMemoriesOnDate(
        timezone,
        dateString,
      );
      return await processResponse(response);
    } catch (e) {
      final error = ServiceExceptionFactory.fromException(e);
      _logger.e('MemoriesServiceV2: getWordsFromDate failed: $e');
      logError('getWordsFromDate', error);
      throw error;
    }
  }

  /// Get today's review queue
  Future<DueReview> getDueReviews() async {
    _logger.d('MemoriesServiceV2: getDueReviews');
    logOperation('getDueReviews');

    try {
      final response = await _vocabularyApi.getDueReviews(AppConfig.timezone);
      return await processResponse(response);
    } catch (e) {
      final error = ServiceExceptionFactory.fromException(e);
      _logger.e('MemoriesServiceV2: getDueReviews failed: $e');
      logError('getDueReviews', error);
      throw error;
    }
  }

  /// Grade a word and return its new review state
  Future<WordReviewState> gradeReview(
    int wordExplanationId,
    ReviewGrade grade,
  ) async {
    _logger.d('MemoriesServiceV2: gradeReview');
    logOperation(
      'gradeReview',
      parameters: {
        'wordExplanationId': wordExplanationId,
        'grade': grade.apiValue,
      },
    );

    try {
      final response = await _vocabularyApi.gradeReview(
        wordExplanationId,
        grade,
        AppConfig.timezone,
      );
      return await processResponse(response);
    } catch (e) {
      final error = ServiceExceptionFactory.fromException(e);
      _logger.e('MemoriesServiceV2: gradeReview failed: $e');
      logError('gradeReview', error);
      throw error;
    }
  }
}
