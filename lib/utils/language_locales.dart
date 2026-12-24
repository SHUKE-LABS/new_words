/// Learning-language code to platform locale, shared by speech synthesis and
/// speech recognition.
///
/// Codes may be bare (`ru`) or regional (`zh-CN`), in any case and with either
/// separator.
///
/// The lookup is deliberately **nullable and fallback-free**: an unknown code
/// must stay unknown so a caller can refuse it. `TtsService` applies its own
/// legacy `en-US` fallback at its call site; recognition treats null as an
/// unsupported language rather than silently listening for English.
class LanguageLocales {
  LanguageLocales._();

  static const Map<String, String> _localeMap = {
    'en': 'en-US',
    'zh': 'zh-CN',
    'es': 'es-ES',
    'fr': 'fr-FR',
    'de': 'de-DE',
    'ja': 'ja-JP',
    'ko': 'ko-KR',
    'it': 'it-IT',
    'pt': 'pt-BR',
    'ru': 'ru-RU',
    'ar': 'ar-SA',
    'hi': 'hi-IN',
    'th': 'th-TH',
    'vi': 'vi-VN',
    'id': 'id-ID',
    'ms': 'ms-MY',
    'tr': 'tr-TR',
    'pl': 'pl-PL',
    'nl': 'nl-NL',
    'sv': 'sv-SE',
    'no': 'nb-NO',
    'da': 'da-DK',
    'fi': 'fi-FI',
    'bn': 'bn-IN',
    'ur': 'ur-PK',
    'ta': 'ta-IN',
    'tl': 'fil-PH',
    'fa': 'fa-IR',
  };

  /// Regional forms kept as they are, keyed by [normalize]d code. Any other
  /// region resolves to its base language's locale.
  static const Map<String, String> _regionalLocaleMap = {
    'en-gb': 'en-GB',
    'zh-tw': 'zh-TW',
  };

  /// The platform locale for [languageCode], or null when it is not mapped.
  static String? localeFor(String languageCode) =>
      _regionalLocaleMap[normalize(languageCode)] ??
      _localeMap[languageOf(languageCode)];

  /// One spelling for locales, so two of them can be compared.
  ///
  /// Platforms are inconsistent about the separator — Android's
  /// `toLanguageTag` yields `en-US` while other sources use `en_US` — and about
  /// case, so both are normalized away.
  static String normalize(String locale) =>
      locale.trim().toLowerCase().replaceAll('_', '-');

  /// The base language of [locale], for language-level comparison.
  ///
  /// Tagalog has two codes: the API offers `tl`, while platforms list `fil`.
  static String languageOf(String locale) {
    final language = normalize(locale).split('-').first;
    return language == 'fil' ? 'tl' : language;
  }
}
