import 'package:new_words/entities/word_explanation.dart';

/// The two grades a learner can give a word, with the value the API expects.
enum ReviewGrade {
  again('again'),
  gotIt('got_it');

  const ReviewGrade(this.apiValue);

  final String apiValue;
}

/// Today's review queue, longest overdue first, already limited to the daily cap.
class DueReview {
  const DueReview({required this.dueTodayCount, required this.items});

  factory DueReview.fromJson(Map<String, dynamic> json) {
    return DueReview(
      dueTodayCount: json['dueTodayCount'] as int? ?? 0,
      items: (json['items'] as List<dynamic>? ?? const [])
          .map((item) => WordExplanation.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  final int dueTodayCount;
  final List<WordExplanation> items;
}

/// A word's review state after a grade. Dates are user-local, yyyyMMdd.
class WordReviewState {
  const WordReviewState({
    required this.wordExplanationId,
    required this.reviewLevel,
    required this.seenCount,
    required this.nextDueDate,
    this.lastGradedDate,
  });

  factory WordReviewState.fromJson(Map<String, dynamic> json) {
    return WordReviewState(
      wordExplanationId: json['wordExplanationId'] as int,
      reviewLevel: json['reviewLevel'] as int,
      seenCount: json['seenCount'] as int,
      nextDueDate: json['nextDueDate'] as int,
      lastGradedDate: json['lastGradedDate'] as int?,
    );
  }

  final int wordExplanationId;
  final int reviewLevel;
  final int seenCount;
  final int nextDueDate;
  final int? lastGradedDate;
}
