import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:new_words/common/foundation/foundation.dart';
import 'package:new_words/entities/add_word_request.dart';
import 'package:new_words/entities/lookup_word_response.dart';
import 'package:new_words/entities/word_explanation.dart';
import 'package:new_words/services/vocabulary_service_v2.dart';

import 'vocabulary_service_v2_test.mocks.dart';

void main() {
  late MockVocabularyApiV2 api;
  late VocabularyServiceV2 service;

  WordExplanation explanation() {
    return WordExplanation(
      id: 7,
      wordCollectionId: 3,
      wordText: 'calm',
      learningLanguage: 'en',
      explanationLanguage: 'zh',
      markdownExplanation: '平静的',
      createdAt: 1700000000,
      updatedAt: 1700000000,
    );
  }

  setUp(() {
    api = MockVocabularyApiV2();
    service = VocabularyServiceV2(api);
  });

  test('returns the lookup response from the API', () async {
    final request = AddWordRequest(
      wordText: 'calm',
      learningLanguage: 'en',
      explanationLanguage: 'zh',
    );
    final expected = LookupWordResponse(
      explanation: explanation(),
      inMyList: false,
    );
    when(api.lookupWord(request)).thenAnswer(
      (_) async => ApiResponseV2<LookupWordResponse>.success(expected),
    );

    final result = await service.lookupWord(request);

    expect(result, same(expected));
    verify(api.lookupWord(request)).called(1);
  });

  test('rejects letterless lookup words before calling the API', () async {
    final request = AddWordRequest(
      wordText: '123',
      learningLanguage: 'en',
      explanationLanguage: 'zh',
    );

    expect(() => service.lookupWord(request), throwsA(isA<DataException>()));
    verifyNever(api.lookupWord(any));
  });

  test('accepts typographic apostrophes emitted by the tokenizer', () async {
    final request = AddWordRequest(
      wordText: 'l’amour',
      learningLanguage: 'en',
      explanationLanguage: 'zh',
    );
    final expected = LookupWordResponse(
      explanation: explanation(),
      inMyList: false,
    );
    when(api.lookupWord(request)).thenAnswer(
      (_) async => ApiResponseV2<LookupWordResponse>.success(expected),
    );

    final result = await service.lookupWord(request);

    expect(result, same(expected));
    verify(api.lookupWord(request)).called(1);
  });

  test('converts lookup API failures to business exceptions', () async {
    final request = AddWordRequest(
      wordText: 'calm',
      learningLanguage: 'en',
      explanationLanguage: 'zh',
    );
    when(api.lookupWord(request)).thenAnswer(
      (_) async => ApiResponseV2<LookupWordResponse>.error(
        'Lookup limit reached.',
        statusCode: 429,
        errorCode: 42903,
      ),
    );

    expect(
      () => service.lookupWord(request),
      throwsA(
        isA<ApiBusinessException>().having(
          (error) => error.message,
          'message',
          'Lookup limit reached.',
        ),
      ),
    );
  });
}
