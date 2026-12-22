import 'package:new_words/app_config.dart';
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
        other.providerModelName == providerModelName;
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
