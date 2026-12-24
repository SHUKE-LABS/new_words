/// Normalization shared by every listening comparison.
///
/// Both sides of a comparison go through the same pipeline, so a difference
/// that survives is a real difference in what the user heard — not casing,
/// spacing or punctuation.
class TextNormalizer {
  TextNormalizer._();

  /// Characters stripped before comparison: Unicode punctuation and symbols in
  /// any script, plus the zero-width joiners U+200C and U+200D, which change how
  /// a word is drawn but not what is heard.
  ///
  /// The ideographic zero (二〇二五) and the iteration mark (人々) are a number
  /// and a letter to Unicode, so they stay.
  static final RegExp _ignored = RegExp(
    r'[\p{P}\p{S}\u200C\u200D]',
    unicode: true,
  );

  static final RegExp _whitespace = RegExp(r'\s+');

  /// Trim, lowercase, drop punctuation and collapse whitespace.
  ///
  /// Punctuation is deleted rather than turned into a space, so a difference
  /// that is punctuation alone never changes the unit count: `hello,world` and
  /// `helloworld` normalize alike, and so do `one - two` and `one two`, because
  /// the whitespace collapse below runs afterwards. The cost is that a dash
  /// used as a word separator with no spaces around it (`words—more`) joins its
  /// neighbours into one token; a punctuation-only difference passing is worth
  /// more than that case.
  static String normalize(String text) {
    final stripped = text.toLowerCase().replaceAll(_ignored, '');
    return stripped.replaceAll(_whitespace, ' ').trim();
  }

  /// The normalized text split on whitespace; empty for empty input.
  static List<String> tokens(String text) {
    final normalized = normalize(text);
    if (normalized.isEmpty) return const [];
    return normalized.split(' ');
  }

  /// The normalized text as characters, with spaces dropped.
  ///
  /// CJK and Thai sentences carry no word boundaries, so the comparison unit is
  /// the character and the spaces an IME may leave behind are noise. Split on
  /// runes, not code units, so a character outside the BMP counts as one unit
  /// instead of two halves of a surrogate pair.
  static List<String> characters(String text) =>
      normalize(
        text,
      ).replaceAll(' ', '').runes.map(String.fromCharCode).toList();
}
