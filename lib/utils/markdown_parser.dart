import 'dart:core';

class MarkdownLanguageRun {
  final String text;
  final int start;
  final int end;

  const MarkdownLanguageRun({
    required this.text,
    required this.start,
    required this.end,
  });
}

class MarkdownParser {
  static bool isLanguageText(String text, String languageCode) {
    final totalChars = text.replaceAll(RegExp(r'\s'), '').length;
    if (totalChars < 10) return false;

    final langPrefix = languageCode.toLowerCase().substring(0, 2);
    return _matchesLanguageRatio(text, langPrefix, totalChars);
  }

  static List<MarkdownLanguageRun> extractLearningLanguageRuns(
    String line,
    String learningLanguage,
  ) {
    final projection = _projectPlainText(line);
    final ranges = _findRunRanges(projection.text, learningLanguage);

    return ranges
        .map((range) {
          final text = projection.text.substring(range.start, range.end).trim();
          final start = projection.sourceStarts[range.start];
          var end = projection.sourceEnds[range.end - 1];

          while (end < line.length) {
            if (line.startsWith('**', end)) {
              end += 2;
            } else if (line[end] == '*' || line[end] == '_') {
              end++;
            } else {
              break;
            }
          }

          return MarkdownLanguageRun(text: text, start: start, end: end);
        })
        .toList(growable: false);
  }

  static String extractLearningLanguageSentence(
    String line,
    String learningLanguage,
  ) {
    final runs = extractLearningLanguageRuns(line, learningLanguage);
    return runs.isEmpty ? '' : runs.first.text;
  }

  static List<_TextRange> _findRunRanges(String text, String learningLanguage) {
    var bodyStart = _contentStart(text);
    final label = RegExp(
      r'(?:例|Example|Sample)[:：]\s*',
      caseSensitive: false,
    ).matchAsPrefix(text, bodyStart);
    if (label != null) bodyStart = label.end;

    final body = _trimRange(text, bodyStart, text.length);
    if (body == null) return const [];

    final ranges = <_TextRange>[];
    final colon = RegExp(
      r'[:：]',
    ).firstMatch(text.substring(body.start, body.end));

    if (colon != null) {
      final colonIndex = body.start + colon.start;
      final term = _trimRange(text, body.start, colonIndex);
      if (term != null &&
          _isLanguageRun(
            text.substring(term.start, term.end),
            learningLanguage,
            wholeTerm: true,
          )) {
        ranges.add(term);
      }

      final remainder = _learningPrefixRange(
        text,
        colonIndex + 1,
        body.end,
        learningLanguage,
      );
      if (remainder != null &&
          _isLanguageRun(
            text.substring(remainder.start, remainder.end),
            learningLanguage,
            wholeTerm: false,
          )) {
        ranges.add(remainder);
      }
    } else {
      final candidate = _learningPrefixRange(
        text,
        body.start,
        body.end,
        learningLanguage,
      );
      if (candidate != null &&
          _isLanguageRun(
            text.substring(candidate.start, candidate.end),
            learningLanguage,
            wholeTerm: false,
          )) {
        ranges.add(candidate);
      }
    }

    return ranges;
  }

  static int _contentStart(String text) {
    final listPrefix = RegExp(
      r'^\s*(?:[-*+]\s+|\d+[.)]\s+)',
    ).matchAsPrefix(text);
    return listPrefix?.end ?? 0;
  }

  static _TextRange? _learningPrefixRange(
    String text,
    int start,
    int end,
    String learningLanguage,
  ) {
    var range = _trimRange(text, start, end);
    if (range == null) return null;

    final value = text.substring(range.start, range.end);
    final boundaries = <int>[];

    final parenthesized = RegExp(r'\s*[（(][^()（）]*[)）]\s*$').firstMatch(value);
    if (parenthesized != null) boundaries.add(parenthesized.start);

    final dash = RegExp(r'\s*(?:——+|—|–)\s*|\s+-\s+').firstMatch(value);
    if (dash != null) boundaries.add(dash.start);

    final langPrefix = learningLanguage.toLowerCase().substring(0, 2);
    if (['en', 'es', 'fr', 'de', 'it', 'pt'].contains(langPrefix)) {
      final cjk = RegExp(
        r'[\u4e00-\u9fff\u3040-\u309F\u30A0-\u30FF\uAC00-\uD7AF]',
      ).firstMatch(value);
      if (cjk != null &&
          RegExp(r'[a-zA-Z]').hasMatch(value.substring(0, cjk.start))) {
        boundaries.add(cjk.start);
      }
    }

    if (boundaries.isNotEmpty) {
      final boundary = boundaries.reduce((a, b) => a < b ? a : b);
      range = _trimRange(text, range.start, range.start + boundary);
    }
    return range;
  }

  static bool _isLanguageRun(
    String text,
    String learningLanguage, {
    required bool wholeTerm,
  }) {
    final value = text.trim();
    if (value.isEmpty || _looksLikePhonetic(value)) return false;

    final totalChars = value.replaceAll(RegExp(r'\s'), '').length;
    if (totalChars == 0) return false;

    final langPrefix = learningLanguage.toLowerCase().substring(0, 2);
    if (!_matchesLanguageRatio(value, langPrefix, totalChars)) return false;

    // Whole terms intentionally have no ten-character floor. Fragments still
    // need at least one non-space language character, which the ratio check
    // above enforces.
    return wholeTerm || totalChars >= 1;
  }

  static bool _looksLikePhonetic(String text) {
    return RegExp(r'^\s*/[^/]+/\s*$').hasMatch(text);
  }

  static bool _matchesLanguageRatio(
    String text,
    String langPrefix,
    int totalChars,
  ) {
    switch (langPrefix) {
      case 'en':
        final latinChars = RegExp(r'[a-zA-Z]').allMatches(text).length;
        return latinChars > totalChars * 0.7;

      case 'zh':
        final cjkChars = RegExp(r'[\u4e00-\u9fff]').allMatches(text).length;
        return cjkChars > totalChars * 0.5;

      case 'ja':
        final japaneseChars =
            RegExp(
              r'[\u3040-\u309F\u30A0-\u30FF\u4e00-\u9fff]',
            ).allMatches(text).length;
        return japaneseChars > totalChars * 0.5;

      case 'ko':
        final hangulChars = RegExp(r'[\uAC00-\uD7AF]').allMatches(text).length;
        return hangulChars > totalChars * 0.5;

      case 'es':
      case 'fr':
      case 'de':
      case 'it':
      case 'pt':
      case 'ru':
        final latinChars =
            RegExp(
              r'[a-zA-Zàáâäãåāăąçćčďđèéêëēėęěğǵḧîïíīįìłḿñńǹňôöòóœøōõőṕŕřßśšşșťțûüùúūǘůűųẃẍÿýžźż]',
            ).allMatches(text).length;
        return latinChars > totalChars * 0.6;

      default:
        return text.length > 15;
    }
  }

  static _TextRange? _trimRange(String text, int start, int end) {
    while (start < end && text[start].trim().isEmpty) {
      start++;
    }
    while (end > start && text[end - 1].trim().isEmpty) {
      end--;
    }
    return start == end ? null : _TextRange(start, end);
  }

  static _PlainTextProjection _projectPlainText(String source) {
    final buffer = StringBuffer();
    final sourceStarts = <int>[];
    final sourceEnds = <int>[];
    var index = 0;

    while (index < source.length) {
      if (source.startsWith('**', index) || source.startsWith('__', index)) {
        index += 2;
        continue;
      }
      if (source[index] == '*' || source[index] == '_') {
        index++;
        continue;
      }

      final codeUnit = source.codeUnitAt(index);
      final width =
          codeUnit >= 0xD800 &&
                  codeUnit <= 0xDBFF &&
                  index + 1 < source.length &&
                  source.codeUnitAt(index + 1) >= 0xDC00 &&
                  source.codeUnitAt(index + 1) <= 0xDFFF
              ? 2
              : 1;
      buffer.write(source.substring(index, index + width));
      for (var unit = 0; unit < width; unit++) {
        sourceStarts.add(index);
        sourceEnds.add(index + width);
      }
      index += width;
    }

    return _PlainTextProjection(
      text: buffer.toString(),
      sourceStarts: sourceStarts,
      sourceEnds: sourceEnds,
    );
  }
}

class _TextRange {
  final int start;
  final int end;

  const _TextRange(this.start, this.end);
}

class _PlainTextProjection {
  final String text;
  final List<int> sourceStarts;
  final List<int> sourceEnds;

  const _PlainTextProjection({
    required this.text,
    required this.sourceStarts,
    required this.sourceEnds,
  });
}
