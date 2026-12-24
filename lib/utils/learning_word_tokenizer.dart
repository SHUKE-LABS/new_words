import 'package:new_words/utils/markdown_parser.dart';

/// One tappable word in learning-language text.
class LearningWordToken {
  final String text;
  final int start;
  final int end;

  const LearningWordToken({
    required this.text,
    required this.start,
    required this.end,
  });
}

/// Tokenizes words that can safely be sent to the tap-to-explain endpoint.
class LearningWordTokenizer {
  LearningWordTokenizer._();

  // Chinese, Japanese and Thai do not use spaces between words. Linking a whole
  // clause would send the wrong lookup and consume the user's lookup quota.
  static const Set<String> _nonSpaceLanguagePrefixes = {'zh', 'ja', 'th'};

  /// A letter, then letters, combining marks (the vowel signs of Hindi, Bengali
  /// or Tamil) and the zero-width joiners Persian and Indic spelling use.
  static const String _wordPart = r'\p{L}[\p{L}\p{M}\u200C\u200D]*';

  static final RegExp wordPattern = RegExp(
    "$_wordPart(?:['’\\-]$_wordPart)*",
    unicode: true,
  );

  static bool supportsWordLinks(String languageCode) {
    final prefix = languageCode.toLowerCase().split(RegExp(r'[-_]')).first;
    return prefix.length >= 2 && !_nonSpaceLanguagePrefixes.contains(prefix);
  }

  static List<LearningWordToken> tokenize(String text) {
    return wordPattern
        .allMatches(text)
        .map(
          (match) => LearningWordToken(
            text: match.group(0)!,
            start: match.start,
            end: match.end,
          ),
        )
        .toList(growable: false);
  }

  /// Adds lookup links to learning-language runs in a Markdown line.
  ///
  /// Existing Markdown links are left untouched so callers can continue to
  /// handle them with the normal link callback.
  static String annotateMarkdownLine(
    String line,
    String learningLanguage, {
    bool allowNonProseForLookup = false,
  }) {
    if (!supportsWordLinks(learningLanguage)) return line;

    final runs = MarkdownParser.extractLearningLanguageRuns(
      line,
      learningLanguage,
      allowNonProseForLookup: allowNonProseForLookup,
    );
    var annotated = line;
    for (final run in runs.reversed) {
      final sourceRun = line.substring(run.start, run.end);
      final annotatedRun = _annotateRun(sourceRun);
      annotated =
          '${annotated.substring(0, run.start)}$annotatedRun'
          '${annotated.substring(run.end)}';
    }
    return annotated;
  }

  /// Annotates one source run while preserving Markdown punctuation and links.
  static String annotateRun(String sourceRun, String learningLanguage) {
    if (!supportsWordLinks(learningLanguage)) return sourceRun;
    return _annotateRun(sourceRun);
  }

  static String _annotateRun(String sourceRun) {
    final existingLinkRanges = RegExp(r'!?\[[^\]]+\]\([^)]*\)')
        .allMatches(sourceRun)
        .map((match) => (match.start, match.end))
        .toList(growable: false);

    var annotated = sourceRun;
    for (final token in tokenize(sourceRun).reversed) {
      final isInsideExistingLink = existingLinkRanges.any(
        (range) => token.start >= range.$1 && token.end <= range.$2,
      );
      if (isInsideExistingLink) continue;

      final encoded = Uri.encodeComponent(token.text);
      final link = '[${token.text}](lookup:$encoded)';
      annotated =
          '${annotated.substring(0, token.start)}$link'
          '${annotated.substring(token.end)}';
    }
    return annotated;
  }
}
