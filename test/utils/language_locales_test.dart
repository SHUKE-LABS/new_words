import 'package:flutter_test/flutter_test.dart';
import 'package:new_words/services/tts_service.dart';
import 'package:new_words/utils/language_locales.dart';

/// The learning languages the API offers: a pinned snapshot of
/// `SupportedLanguages` in NewWords.Api `appsettings.json`. The app has no
/// runtime copy, so a language added there has to be added here too.
const _offeredCodes = [
  'en',
  'zh-CN',
  'zh-TW',
  'hi',
  'es',
  'fr',
  'ar',
  'bn',
  'ru',
  'pt',
  'ur',
  'id',
  'de',
  'ja',
  'ko',
  'tr',
  'ta',
  'vi',
  'tl',
  'fa',
  'it',
  'th',
  'pl',
  'nl',
  'sv',
];

void main() {
  // Constructing `TtsService` installs the plugin's channel handler.
  TestWidgetsFlutterBinding.ensureInitialized();

  test('every offered language has a locale of its own', () {
    final tts = TtsService();
    expect(_offeredCodes.toSet(), hasLength(25));

    for (final code in _offeredCodes) {
      expect(LanguageLocales.localeFor(code), isNotNull, reason: code);
      expect(
        tts.resolveLocale(code).startsWith('en-'),
        code == 'en',
        reason: '$code must be read by a voice of its own language',
      );
    }
  });

  test('case and separator do not matter, and known regions are kept', () {
    expect(LanguageLocales.localeFor('zh-CN'), 'zh-CN');
    expect(LanguageLocales.localeFor('ZH_tw'), 'zh-TW');
    expect(LanguageLocales.localeFor('en_gb'), 'en-GB');
    expect(LanguageLocales.localeFor('fr-CA'), 'fr-FR');
  });

  test('Tagalog resolves under either of its codes', () {
    expect(LanguageLocales.localeFor('tl'), 'fil-PH');
    expect(LanguageLocales.localeFor('fil'), 'fil-PH');
  });

  test('an unknown language stays unknown', () {
    expect(LanguageLocales.localeFor('xx'), isNull);
    expect(LanguageLocales.localeFor('xx-YY'), isNull);
    expect(LanguageLocales.localeFor(''), isNull);
  });
}
