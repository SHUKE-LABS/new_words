import 'package:new_words/app_config.dart';
import 'package:new_words/entities/review.dart';
import 'package:new_words/entities/speech_range.dart';
import 'package:new_words/utils/timezone_helper.dart';

export 'speech_range.dart';

class WordExplanation {
  final int id;
  final int wordCollectionId;
  final String wordText;
  final String learningLanguage;
  final String explanationLanguage;
  final String markdownExplanation;
  final List<SpeechRange>? speechRanges;
  final String? pronunciation;
  final String? definitions;
  final String? examples;
  final int createdAt; // Unix timestamp
  final int updatedAt; // Unix timestamp for last interaction
  final String? providerModelName;

  // The user's review state for this word. Null when the server does not send
  // it: older servers, and responses not tied to a word in the user's list.
  final int? reviewLevel; // Familiarity, 0 to 5
  final int? seenCount; // Number of grades given
  final int? nextDueDate; // User-local yyyyMMdd
  final int? lastGradedDate; // User-local yyyyMMdd

  WordExplanation({
    required this.id,
    required this.wordCollectionId,
    required this.wordText,
    required this.learningLanguage,
    required this.explanationLanguage,
    required this.markdownExplanation,
    List<SpeechRange>? speechRanges,
    this.pronunciation,
    this.definitions,
    this.examples,
    required this.createdAt,
    required this.updatedAt,
    this.providerModelName,
    this.reviewLevel,
    this.seenCount,
    this.nextDueDate,
    this.lastGradedDate,
  }) : speechRanges = SpeechRange.sanitize(markdownExplanation, speechRanges);

  factory WordExplanation.fromJson(Map<String, dynamic> json) {
    final markdownExplanation = json['markdownExplanation'] as String? ?? '';
    return WordExplanation(
      id: json['id'] as int? ?? 0,
      wordCollectionId: json['wordCollectionId'] as int? ?? 0,
      wordText: json['wordText'] as String? ?? '',
      learningLanguage: json['learningLanguage'] as String? ?? '',
      explanationLanguage: json['explanationLanguage'] as String? ?? '',
      markdownExplanation: markdownExplanation,
      speechRanges: SpeechRange.fromJsonValue(json['speechRanges']),
      pronunciation: json['pronunciation'] as String?,
      definitions: json['definitions'] as String?,
      examples: json['examples'] as String?,
      createdAt: json['createdAt'] as int? ?? 0,
      updatedAt: json['updatedAt'] as int? ?? json['createdAt'] as int? ?? 0,
      providerModelName: json['providerModelName'] as String?,
      reviewLevel: json['reviewLevel'] as int?,
      seenCount: json['seenCount'] as int?,
      nextDueDate: json['nextDueDate'] as int?,
      lastGradedDate: json['lastGradedDate'] as int?,
    );
  }

  /// This word with the review state a grade returned.
  WordExplanation withReviewState(WordReviewState state) {
    return WordExplanation(
      id: id,
      wordCollectionId: wordCollectionId,
      wordText: wordText,
      learningLanguage: learningLanguage,
      explanationLanguage: explanationLanguage,
      markdownExplanation: markdownExplanation,
      speechRanges: speechRanges,
      pronunciation: pronunciation,
      definitions: definitions,
      examples: examples,
      createdAt: createdAt,
      updatedAt: updatedAt,
      providerModelName: providerModelName,
      reviewLevel: state.reviewLevel,
      seenCount: state.seenCount,
      nextDueDate: state.nextDueDate,
      lastGradedDate: state.lastGradedDate,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'wordCollectionId': wordCollectionId,
      'wordText': wordText,
      'learningLanguage': learningLanguage,
      'explanationLanguage': explanationLanguage,
      'markdownExplanation': markdownExplanation,
      'speechRanges': speechRanges?.map((range) => range.toJson()).toList(),
      'pronunciation': pronunciation,
      'definitions': definitions,
      'examples': examples,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'providerModelName': providerModelName,
      'reviewLevel': reviewLevel,
      'seenCount': seenCount,
      'nextDueDate': nextDueDate,
      'lastGradedDate': lastGradedDate,
    };
  }

  /// Helper method to get user-friendly date when the word was learned
  DateTime get learnedDate =>
      DateTime.fromMillisecondsSinceEpoch(createdAt * 1000);

  /// Calendar date key for this word in the configured application timezone.
  String get createdDate => TimezoneHelper.dateKeyFromUnixTimestamp(
    createdAt,
    timezone: AppConfig.timezone,
  );

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is WordExplanation &&
        other.id == id &&
        other.wordCollectionId == wordCollectionId &&
        other.wordText == wordText &&
        other.learningLanguage == learningLanguage &&
        other.explanationLanguage == explanationLanguage &&
        other.markdownExplanation == markdownExplanation &&
        _speechRangesEqual(other.speechRanges, speechRanges) &&
        other.pronunciation == pronunciation &&
        other.definitions == definitions &&
        other.examples == examples &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt &&
        other.providerModelName == providerModelName &&
        other.reviewLevel == reviewLevel &&
        other.seenCount == seenCount &&
        other.nextDueDate == nextDueDate &&
        other.lastGradedDate == lastGradedDate;
  }

  @override
  int get hashCode => Object.hash(
    id,
    wordCollectionId,
    wordText,
    learningLanguage,
    explanationLanguage,
    markdownExplanation,
    speechRanges == null ? null : Object.hashAll(speechRanges!),
    pronunciation,
    definitions,
    examples,
    createdAt,
    updatedAt,
    providerModelName,
    reviewLevel,
    seenCount,
    nextDueDate,
    lastGradedDate,
  );

  static bool _speechRangesEqual(
    List<SpeechRange>? left,
    List<SpeechRange>? right,
  ) {
    if (identical(left, right)) return true;
    if (left == null || right == null || left.length != right.length) {
      return false;
    }
    for (var index = 0; index < left.length; index++) {
      if (left[index] != right[index]) return false;
    }
    return true;
  }
}
