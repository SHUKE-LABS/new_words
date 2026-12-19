import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:new_words/apis/vocabulary_api_v2.dart';
import 'package:new_words/common/constants/constants.dart';
import 'package:new_words/common/foundation/foundation.dart';
import 'package:new_words/entities/add_word_request.dart';

import 'vocabulary_api_v2_test.mocks.dart';

void main() {
  late MockDio dio;
  late VocabularyApiV2 api;

  setUp(() {
    dio = MockDio();
    api = VocabularyApiV2(dio);
  });

  test('posts a lookup request and parses explanation ownership', () async {
    final request = AddWordRequest(
      wordText: 'calm',
      learningLanguage: 'en',
      explanationLanguage: 'zh',
    );
    when(
      dio.post(any, data: anyNamed('data'), options: anyNamed('options')),
    ).thenAnswer(
      (_) async => Response(
        requestOptions: RequestOptions(path: '/test'),
        statusCode: 200,
        data: {
          'successful': true,
          'data': {
            'explanation': {
              'id': 7,
              'wordCollectionId': 3,
              'wordText': 'calm',
              'learningLanguage': 'en',
              'explanationLanguage': 'zh',
              'markdownExplanation': '平静的',
              'createdAt': 1700000000,
              'updatedAt': 1700000000,
            },
            'inMyList': true,
          },
        },
      ),
    );

    final response = await api.lookupWord(request);

    expect(response.isSuccess, isTrue);
    expect(response.data!.explanation.wordText, 'calm');
    expect(response.data!.inMyList, isTrue);
    verify(
      dio.post(
        ApiConstants.vocabularyLookup,
        data: request.toJson(),
        options: anyNamed('options'),
      ),
    ).called(1);
  });

  test('returns the lookup rate-limit response as an API error', () async {
    final request = AddWordRequest(
      wordText: 'calm',
      learningLanguage: 'en',
      explanationLanguage: 'zh',
    );
    when(
      dio.post(any, data: anyNamed('data'), options: anyNamed('options')),
    ).thenAnswer(
      (_) async => Response(
        requestOptions: RequestOptions(path: '/test'),
        statusCode: 200,
        data: {
          'successful': false,
          'message': 'Lookup limit reached.',
          'errorCode': 42903,
        },
      ),
    );

    final response = await api.lookupWord(request);

    expect(response.isError, isTrue);
    expect(response.errorMessage, 'Lookup limit reached.');
    expect(response.errorCode, 42903);
  });

  test('validates lookup input before making a request', () async {
    final request = AddWordRequest(
      wordText: '',
      learningLanguage: 'en',
      explanationLanguage: 'zh',
    );

    expect(() => api.lookupWord(request), throwsA(isA<DataException>()));
    verifyNever(
      dio.post(any, data: anyNamed('data'), options: anyNamed('options')),
    );
  });
}
