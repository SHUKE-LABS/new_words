/// A half-open range in the UTF-16 code units of clean Markdown.
class SpeechRange {
  final int start;
  final int end;

  const SpeechRange({required this.start, required this.end});

  Map<String, dynamic> toJson() => {'start': start, 'end': end};

  /// Parses the additive wire field's shape.
  ///
  /// `null` means that the field was absent or null and therefore preserves
  /// legacy heuristic behavior. Any other malformed value is explicit but
  /// fail-closed: it becomes an empty list and cannot enable a guess.
  static List<SpeechRange>? fromJsonValue(Object? value) {
    if (value == null) return null;
    if (value is! List) return const <SpeechRange>[];

    final ranges = <SpeechRange>[];
    for (final item in value) {
      if (item is! Map) return const <SpeechRange>[];
      final start = item['start'];
      final end = item['end'];
      if (start is! int || end is! int) {
        return const <SpeechRange>[];
      }
      ranges.add(SpeechRange(start: start, end: end));
    }

    return ranges;
  }

  /// Validates ranges supplied by code as well as ranges decoded from JSON.
  ///
  /// Returning an empty list for invalid non-null input deliberately keeps the
  /// explanation displayable while disabling all inline speech for it.
  static List<SpeechRange>? sanitize(
    String markdown,
    List<SpeechRange>? ranges,
  ) {
    if (ranges == null) return null;
    if (!_isValid(markdown, ranges)) return const <SpeechRange>[];
    return List<SpeechRange>.unmodifiable(ranges);
  }

  static bool _isValid(String markdown, List<SpeechRange> ranges) {
    var previousStart = -1;
    var previousEnd = -1;

    for (final range in ranges) {
      if (range.start < 0 ||
          range.end <= range.start ||
          range.end > markdown.length ||
          range.start < previousStart ||
          range.start < previousEnd ||
          !_isCodeUnitBoundary(markdown, range.start) ||
          !_isCodeUnitBoundary(markdown, range.end)) {
        return false;
      }
      previousStart = range.start;
      previousEnd = range.end;
    }
    return true;
  }

  static bool _isCodeUnitBoundary(String text, int offset) {
    if (offset <= 0 || offset >= text.length) return true;
    final before = text.codeUnitAt(offset - 1);
    final after = text.codeUnitAt(offset);
    return !(before >= 0xD800 &&
        before <= 0xDBFF &&
        after >= 0xDC00 &&
        after <= 0xDFFF);
  }

  @override
  bool operator ==(Object other) {
    return other is SpeechRange && other.start == start && other.end == end;
  }

  @override
  int get hashCode => Object.hash(start, end);
}
