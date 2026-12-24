import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:new_words/common/constants/setting_keys.dart';
import 'package:new_words/common/foundation/foundation.dart';
import 'package:new_words/entities/add_word_request.dart';
import 'package:new_words/entities/lookup_word_response.dart';
import 'package:new_words/entities/user_settings.dart';
import 'package:new_words/entities/word_explanation.dart';
import 'package:new_words/providers/vocabulary_provider.dart';
import 'package:new_words/user_session.dart';

import 'vocabulary_provider_test.mocks.dart';

void main() {
  late MockVocabularyServiceV2 service;
  late VocabularyProvider provider;

  setUpAll(() {
    dotenv.testLoad(mergeWith: {'PAGE_SIZE': '20'});
  });

  setUp(() {
    service = MockVocabularyServiceV2();
    provider = VocabularyProvider(service);
    UserSession().currentLearningLanguage = 'en';
    UserSession().nativeLanguage = 'zh';
    UserSession().userSettings = [
      UserSettings(
        id: 1,
        userId: 1,
        settingName: SettingKeys.timezone,
        settingValue: 'America/New_York',
      ),
    ];
  });

  tearDown(() {
    UserSession().currentLearningLanguage = null;
    UserSession().nativeLanguage = null;
    UserSession().userSettings = null;
  });

  test('builds a lookup request from the current language settings', () async {
    final explanation = WordExplanation(
      id: 7,
      wordCollectionId: 3,
      wordText: 'calm',
      learningLanguage: 'en',
      explanationLanguage: 'zh',
      markdownExplanation: '平静的',
      createdAt: 1700000000,
      updatedAt: 1700000000,
    );
    final expected = LookupWordResponse(
      explanation: explanation,
      inMyList: true,
    );
    when(service.lookupWord(any)).thenAnswer((_) async => expected);

    final result = await provider.lookupWord('calm');

    expect(result, same(expected));
    final request = verify(service.lookupWord(captureAny)).captured.single;
    expect((request as AddWordRequest).toJson(), {
      'wordText': 'calm',
      'learningLanguage': 'en',
      'explanationLanguage': 'zh',
    });
  });

  test('fails clearly when the learning language is missing', () async {
    UserSession().currentLearningLanguage = null;

    expect(
      () => provider.lookupWord('calm'),
      throwsA(isA<ApiBusinessException>()),
    );
    verifyNever(service.lookupWord(any));
  });
}
