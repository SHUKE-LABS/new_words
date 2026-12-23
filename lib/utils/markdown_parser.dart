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
  /// Returns the visible text represented by a Markdown fragment.
  ///
  /// This is also used for exact speech ranges so inline emphasis never leaks
  /// Markdown control characters into TTS.
  static String plainText(String markdown) => _projectPlainText(markdown).text;

  static bool isLanguageText(String text, String languageCode) {
    final totalChars = text.replaceAll(RegExp(r'\s'), '').length;
    if (totalChars < 10) return false;

    final langPrefix = _languagePrefix(languageCode);
    if (langPrefix == null) return false;
    return _matchesLanguageRatio(text, langPrefix, totalChars);
  }

  /// Whether [text] contains only recognized writing-system content outside
  /// the script used by [languageCode]. Unknown letters and mixed target
  /// content remain eligible because script inference would be ambiguous.
  static bool isKnownScriptMismatch(String text, String languageCode) {
    final targetScript = _scriptForLanguage(_languagePrefix(languageCode));
    if (targetScript == null) return false;

    final recognizedScripts = <_LanguageScript>{};
    for (final rune in text.runes) {
      final character = String.fromCharCode(rune);
      if (!_letterPattern.hasMatch(character)) continue;

      var recognized = false;
      for (final script in _LanguageScript.values) {
        if (_isScriptCharacter(character, script)) {
          recognized = true;
          recognizedScripts.add(script);
        }
      }
      if (!recognized) return false;
    }

    if (recognizedScripts.isEmpty) return false;
    return !recognizedScripts.contains(targetScript);
  }

  static List<MarkdownLanguageRun> extractLearningLanguageRuns(
    String line,
    String learningLanguage, {
    String explanationLanguage = '',
    bool allowUnmarkedSharedScript = false,
    bool isCodeLine = false,
    bool allowNonProseForLookup = false,
  }) {
    final projection = _projectPlainText(line);
    final ranges = _findRunRanges(
      projection,
      learningLanguage,
      explanationLanguage,
      allowUnmarkedSharedScript,
      isCodeLine,
      allowNonProseForLookup,
    );

    return ranges
        .map((range) {
          final trimmed = _trimRange(projection.text, range.start, range.end);
          if (trimmed == null) return null;

          final text = projection.text.substring(trimmed.start, trimmed.end);
          final start = projection.sourceStarts[trimmed.start];
          var end = projection.sourceEnds[trimmed.end - 1];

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
        .whereType<MarkdownLanguageRun>()
        .toList(growable: false);
  }

  static String extractLearningLanguageSentence(
    String line,
    String learningLanguage, {
    String explanationLanguage = '',
    bool allowUnmarkedSharedScript = false,
    bool isCodeLine = false,
    bool allowNonProseForLookup = false,
  }) {
    final runs = extractLearningLanguageRuns(
      line,
      learningLanguage,
      explanationLanguage: explanationLanguage,
      allowUnmarkedSharedScript: allowUnmarkedSharedScript,
      isCodeLine: isCodeLine,
      allowNonProseForLookup: allowNonProseForLookup,
    );
    return runs.isEmpty ? '' : runs.first.text;
  }

  static List<_TextRange> _findRunRanges(
    _PlainTextProjection projection,
    String learningLanguage,
    String explanationLanguage,
    bool allowUnmarkedSharedScript,
    bool isCodeLine,
    bool allowNonProseForLookup,
  ) {
    final text = projection.text;
    final learningPrefix = _languagePrefix(learningLanguage);
    final learningScript = _scriptForLanguage(learningPrefix);
    if (learningPrefix == null || learningScript == null || isCodeLine) {
      return const [];
    }

    if (!allowNonProseForLookup && _isNonProseLine(text)) return const [];

    final isListContext = allowUnmarkedSharedScript || _hasListPrefix(text);
    if (isListContext) {
      if (projection.phonetics.isEmpty) {
        return _findListOrContinuationRunRanges(text, learningLanguage);
      }
      final ranges = <_TextRange>[];
      var start = 0;
      void addSection(int end) {
        final section = text.substring(start, end);
        for (final run in _findListOrContinuationRunRanges(
          section,
          learningLanguage,
        )) {
          ranges.add(_TextRange(start + run.start, start + run.end));
        }
      }

      for (final match in projection.phonetics) {
        addSection(match.start);
        start = match.end;
      }
      addSection(text.length);
      return ranges;
    }

    final explanationScript = _scriptForLanguage(
      _languagePrefix(explanationLanguage),
    );
    final explicitRanges = _findExplicitRunRanges(projection, learningLanguage);
    final sharedScript =
        explanationScript == learningScript ||
        (learningScript == _LanguageScript.japanese &&
            explanationScript == _LanguageScript.cjk) ||
        (learningScript == _LanguageScript.cjk &&
            explanationScript == _LanguageScript.japanese);
    if (sharedScript) return explicitRanges;
    final inferredRanges = _findScriptRunRanges(
      projection,
      learningScript,
      learningLanguage,
    );

    return _mergeRunRanges(explicitRanges, inferredRanges);
  }

  static List<_TextRange> _findListOrContinuationRunRanges(
    String text,
    String learningLanguage,
  ) {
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

    if (colon != null && _hasListPrefix(text)) {
      final colonIndex = body.start + colon.start;
      final term = _trimRange(text, body.start, colonIndex);
      if (term != null &&
          _isLanguageRun(
            text.substring(term.start, term.end),
            learningLanguage,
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
          )) {
        ranges.add(candidate);
      }
    }

    return ranges;
  }

  static List<_TextRange> _findExplicitRunRanges(
    _PlainTextProjection projection,
    String learningLanguage,
  ) {
    return projection.strongRanges
        .where(
          (range) =>
              !_overlapsExcluded(projection, range) &&
              _isLanguageRun(
                projection.text.substring(range.start, range.end),
                learningLanguage,
              ),
        )
        .toList(growable: false);
  }

  static List<_TextRange> _findScriptRunRanges(
    _PlainTextProjection projection,
    _LanguageScript script,
    String learningLanguage,
  ) {
    final text = projection.text;
    final ranges = <_TextRange>[];
    var index = 0;

    while (index < text.length) {
      if (projection.excluded[index] ||
          !_isScriptCharacter(text[index], script)) {
        index++;
        continue;
      }

      final start = index;
      var end = index + 1;
      while (end < text.length) {
        if (projection.excluded[end]) break;
        if (_isScriptCharacter(text[end], script)) {
          end++;
          continue;
        }
        if (_isRunJoiner(text[end]) &&
            _hasScriptCharacterAhead(projection, end + 1, script)) {
          end++;
          continue;
        }
        break;
      }

      final sentenceEnd = _sentenceEndingAt(text, end, script);
      if (sentenceEnd > end &&
          _isLanguageRun(
            text.substring(start, sentenceEnd),
            learningLanguage,
          )) {
        end = sentenceEnd;
      }

      final range = _trimRange(text, start, end);
      if (range != null &&
          !_overlapsExcluded(projection, range) &&
          _isLanguageRun(
            text.substring(range.start, range.end),
            learningLanguage,
          )) {
        ranges.add(range);
      }
      index = end > start ? end : start + 1;
    }

    return ranges;
  }

  static bool _hasScriptCharacterAhead(
    _PlainTextProjection projection,
    int start,
    _LanguageScript script,
  ) {
    final text = projection.text;
    var index = start;
    while (index < text.length &&
        !projection.excluded[index] &&
        _isRunJoiner(text[index])) {
      index++;
    }
    return index < text.length &&
        !projection.excluded[index] &&
        _isScriptCharacter(text[index], script);
  }

  static int _sentenceEndingAt(String text, int start, _LanguageScript script) {
    var end = start;
    while (end < text.length && _isSentenceEnding(text[end])) {
      end++;
    }
    if (end == start) return start;
    if (text.substring(end).trim().isEmpty) return end;

    var next = end;
    while (next < text.length && text[next].trim().isEmpty) {
      next++;
    }
    if (next == text.length ||
        RegExp(r'[—–-]').hasMatch(text[next]) ||
        !_isScriptCharacter(text[next], script)) {
      return end;
    }
    return start;
  }

  static bool _isRunJoiner(String character) {
    return character.trim().isEmpty ||
        RegExp(r'''[.,!?;:'"’‘\-–—()[\]{}…。，、！？：；]''').hasMatch(character);
  }

  static bool _isSentenceEnding(String character) {
    return RegExp(r'[.!?。！？]').hasMatch(character);
  }

  static bool _isNonProseLine(String text) {
    final trimmed = text.trimLeft();
    return trimmed.startsWith('#') ||
        trimmed.startsWith('```') ||
        trimmed.startsWith('~~~') ||
        _looksLikePhonetic(trimmed) ||
        RegExp(
          r'^(?:\s*(?:[-*+]\s+|\d+[.)]\s+))?(?:https?://|www\.)',
          caseSensitive: false,
        ).hasMatch(text);
  }

  static List<_TextRange> _mergeRunRanges(
    List<_TextRange> explicitRanges,
    List<_TextRange> inferredRanges,
  ) {
    final ranges = <_TextRange>[...explicitRanges];
    for (final inferred in inferredRanges) {
      if (ranges.any(
        (existing) =>
            inferred.start < existing.end && existing.start < inferred.end,
      )) {
        continue;
      }
      ranges.add(inferred);
    }
    ranges.sort((a, b) {
      final byStart = a.start.compareTo(b.start);
      return byStart == 0 ? a.end.compareTo(b.end) : byStart;
    });
    return ranges;
  }

  static int _contentStart(String text) {
    final listPrefix = RegExp(
      r'^\s*(?:[-*+]\s+|\d+[.)]\s+)',
    ).matchAsPrefix(text);
    return listPrefix?.end ?? 0;
  }

  static bool _hasListPrefix(String text) {
    return _contentStart(text) > 0;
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

    final dash = RegExp(r'——+|\s+[—–]\s+|\s+-\s+').firstMatch(value);
    if (dash != null) boundaries.add(dash.start);

    final langPrefix = _languagePrefix(learningLanguage);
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

  static bool _isLanguageRun(String text, String learningLanguage) {
    final value = text.trim();
    if (value.isEmpty || _looksLikePhonetic(value)) return false;

    final totalChars = value.replaceAll(RegExp(r'\s'), '').length;
    if (totalChars == 0) return false;

    final langPrefix = _languagePrefix(learningLanguage);
    if (langPrefix == null) return false;
    // Runs intentionally have no ten-character floor. The ratio check above
    // still requires at least one non-space language character.
    return _matchesLanguageRatio(value, langPrefix, totalChars);
  }

  static bool _looksLikePhonetic(String text) {
    return RegExp(r'^\s*/[^/]+/\s*$').hasMatch(text);
  }

  static bool _matchesLanguageRatio(
    String text,
    String langPrefix,
    int totalChars,
  ) {
    final script = _scriptForLanguage(langPrefix);
    if (script == null) return false;

    switch (script) {
      case _LanguageScript.latin:
        final latinChars = _latinPattern.allMatches(text).length;
        final minimumRatio = langPrefix == 'en' ? 0.7 : 0.6;
        return latinChars > totalChars * minimumRatio;

      case _LanguageScript.cyrillic:
        final cyrillicChars = _cyrillicPattern.allMatches(text).length;
        return cyrillicChars > totalChars * 0.6;

      case _LanguageScript.cjk:
        final cjkChars = _cjkPattern.allMatches(text).length;
        return cjkChars > totalChars * 0.5;

      case _LanguageScript.japanese:
        final japaneseChars = _japanesePattern.allMatches(text).length;
        return japaneseChars > totalChars * 0.5;

      case _LanguageScript.hangul:
        final hangulChars = _hangulPattern.allMatches(text).length;
        return hangulChars > totalChars * 0.5;

      case _LanguageScript.arabic:
        final arabicChars = _arabicPattern.allMatches(text).length;
        return arabicChars > totalChars * 0.5;

      case _LanguageScript.hebrew:
        final hebrewChars = _hebrewPattern.allMatches(text).length;
        return hebrewChars > totalChars * 0.5;

      case _LanguageScript.greek:
        final greekChars = _greekPattern.allMatches(text).length;
        return greekChars > totalChars * 0.5;

      case _LanguageScript.devanagari:
        final devanagariChars = _devanagariPattern.allMatches(text).length;
        return devanagariChars > totalChars * 0.5;

      case _LanguageScript.thai:
        final thaiChars = _thaiPattern.allMatches(text).length;
        return thaiChars > totalChars * 0.5;
    }
  }

  static String? _languagePrefix(String languageCode) {
    final normalized = languageCode.trim().toLowerCase();
    if (normalized.length < 2) return null;
    return RegExp(r'^[a-z]{2}').firstMatch(normalized)?.group(0);
  }

  static _LanguageScript? _scriptForLanguage(String? languagePrefix) {
    switch (languagePrefix) {
      case 'en':
      case 'es':
      case 'fr':
      case 'de':
      case 'it':
      case 'pt':
      case 'nl':
      case 'sv':
      case 'no':
      case 'da':
      case 'fi':
      case 'is':
      case 'pl':
      case 'cs':
      case 'sk':
      case 'sl':
      case 'ro':
      case 'hu':
      case 'tr':
      case 'vi':
      case 'id':
      case 'ms':
        return _LanguageScript.latin;
      case 'ru':
      case 'uk':
      case 'be':
      case 'bg':
      case 'mk':
      case 'sr':
        return _LanguageScript.cyrillic;
      case 'zh':
        return _LanguageScript.cjk;
      case 'ja':
        return _LanguageScript.japanese;
      case 'ko':
        return _LanguageScript.hangul;
      case 'ar':
      case 'fa':
      case 'ur':
        return _LanguageScript.arabic;
      case 'he':
        return _LanguageScript.hebrew;
      case 'el':
        return _LanguageScript.greek;
      case 'hi':
      case 'mr':
      case 'ne':
        return _LanguageScript.devanagari;
      case 'th':
        return _LanguageScript.thai;
      default:
        return null;
    }
  }

  static bool _isScriptCharacter(String character, _LanguageScript script) {
    final pattern = switch (script) {
      _LanguageScript.latin => _latinPattern,
      _LanguageScript.cyrillic => _cyrillicPattern,
      _LanguageScript.cjk => _cjkPattern,
      _LanguageScript.japanese => _japanesePattern,
      _LanguageScript.hangul => _hangulPattern,
      _LanguageScript.arabic => _arabicPattern,
      _LanguageScript.hebrew => _hebrewPattern,
      _LanguageScript.greek => _greekPattern,
      _LanguageScript.devanagari => _devanagariPattern,
      _LanguageScript.thai => _thaiPattern,
    };
    return pattern.hasMatch(character);
  }

  static bool _overlapsExcluded(
    _PlainTextProjection projection,
    _TextRange range,
  ) {
    for (var index = range.start; index < range.end; index++) {
      if (projection.excluded[index]) return true;
    }
    return false;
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
    final excluded = <bool>[];
    final strongRanges = <_TextRange>[];
    int? strongStart;
    var inCode = false;
    var inUrl = false;
    var index = 0;

    while (index < source.length) {
      if (!inCode &&
          (source.startsWith('**', index) || source.startsWith('__', index))) {
        if (strongStart == null) {
          strongStart = buffer.length;
        } else if (strongStart < buffer.length) {
          strongRanges.add(_TextRange(strongStart, buffer.length));
          strongStart = null;
        }
        index += 2;
        continue;
      }
      if (source[index] == '`') {
        inCode = !inCode;
        index++;
        continue;
      }
      if (!inCode && _urlPrefixPattern.matchAsPrefix(source, index) != null) {
        inUrl = true;
      }
      if (inUrl && source[index].trim().isEmpty) inUrl = false;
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
        excluded.add(inCode || inUrl);
      }
      index += width;
    }

    final text = buffer.toString();
    final phonetics = _phoneticPattern
        .allMatches(text)
        .where(
          (match) => !excluded.sublist(match.start, match.end).contains(true),
        )
        .toList();
    for (final match in phonetics) {
      excluded.fillRange(match.start, match.end, true);
    }
    return _PlainTextProjection(
      text: text,
      phonetics: phonetics,
      sourceStarts: sourceStarts,
      sourceEnds: sourceEnds,
      excluded: excluded,
      strongRanges: strongRanges,
    );
  }
}

enum _LanguageScript {
  latin,
  cyrillic,
  cjk,
  japanese,
  hangul,
  arabic,
  hebrew,
  greek,
  devanagari,
  thai,
}

final _latinPattern = RegExp(r'[A-Za-zÀ-ÖØ-öø-ÿĀ-žƀ-ɏḀ-ỿ]');
final _letterPattern = RegExp(r'\p{L}', unicode: true);
final _phoneticPattern = RegExp(
  r"/(?!\s)[a-zA-Z\u00C0-\u02FF\u0300-\u036F\u1D00-\u1D7F\u1E00-\u1EFF.'’ ‿-]+/(?![a-zA-Z0-9/])",
);
final _urlPrefixPattern = RegExp(r'(?:https?://|www\.)', caseSensitive: false);
final _cyrillicPattern = RegExp(r'[\u0400-\u052F]');
final _cjkPattern = RegExp(r'[\u3400-\u4DBF\u4E00-\u9FFF]');
final _japanesePattern = RegExp(r'[\u3040-\u30FF\u3400-\u4DBF\u4E00-\u9FFF]');
final _hangulPattern = RegExp(r'[\uAC00-\uD7AF]');
final _arabicPattern = RegExp(r'[\u0600-\u06FF\u0750-\u077F]');
final _hebrewPattern = RegExp(r'[\u0590-\u05FF]');
final _greekPattern = RegExp(r'[\u0370-\u03FF]');
final _devanagariPattern = RegExp(r'[\u0900-\u097F]');
final _thaiPattern = RegExp(r'[\u0E00-\u0E7F]');

class _TextRange {
  final int start;
  final int end;

  const _TextRange(this.start, this.end);
}

class _PlainTextProjection {
  final String text;
  final List<RegExpMatch> phonetics;
  final List<int> sourceStarts;
  final List<int> sourceEnds;
  final List<bool> excluded;
  final List<_TextRange> strongRanges;

  const _PlainTextProjection({
    required this.text,
    required this.phonetics,
    required this.sourceStarts,
    required this.sourceEnds,
    required this.excluded,
    required this.strongRanges,
  });
}
