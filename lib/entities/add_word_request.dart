import 'package:new_words/common/constants/api_constants.dart';

class AddWordRequest {
  final String wordText;
  final String learningLanguage;
  final String explanationLanguage;

  /// IANA timezone that decides which calendar day a new word is due on. The
  /// server falls back to UTC without it. Lookups leave it out.
  final String? localTimezone;

  AddWordRequest({
    required this.wordText,
    required this.learningLanguage,
    required this.explanationLanguage,
    this.localTimezone,
  });

  Map<String, dynamic> toJson() {
    return {
      'wordText': wordText,
      'learningLanguage': learningLanguage,
      'explanationLanguage': explanationLanguage,
      if (localTimezone != null)
        ApiConstants.requestFieldLocalTimezone: localTimezone,
    };
  }
}
