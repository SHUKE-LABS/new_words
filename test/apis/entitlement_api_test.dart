import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:new_words/apis/entitlement_api.dart';
import 'package:new_words/common/foundation/foundation.dart';

import 'entitlement_api_test.mocks.dart';

@GenerateMocks([Dio])
void main() {
  late MockDio mockDio;
  late EntitlementApi api;

  setUpAll(() {
    dotenv.testLoad(fileInput: 'API_BASE_URL=https://test.example.com\n');
  });

  setUp(() {
    mockDio = MockDio();
    api = EntitlementApi(mockDio);
  });

  test('GET status parses the backend entitlement payload', () async {
    when(
      mockDio.get(
        '/Entitlement/Status',
        queryParameters: anyNamed('queryParameters'),
        options: anyNamed('options'),
      ),
    ).thenAnswer(
      (_) async => Response<Map<String, dynamic>>(
        data: {
          'successful': true,
          'data': {
            'plan': 'free',
            'premiumExpiresAt': null,
            'savedWordCount': 9,
            'wordCap': 500,
          },
        },
        statusCode: 200,
        requestOptions: RequestOptions(path: '/Entitlement/Status'),
      ),
    );

    final response = await api.getStatus();

    expect(response.isSuccess, isTrue);
    expect(response.data!.savedWordCount, 9);
    expect(response.data!.wordCap, 500);
    verify(
      mockDio.get(
        '/Entitlement/Status',
        queryParameters: anyNamed('queryParameters'),
        options: anyNamed('options'),
      ),
    ).called(1);
  });

  test(
    'VerifyApple posts the transaction ID and parses the response',
    () async {
      when(
        mockDio.post(
          '/Entitlement/VerifyApple',
          data: {'transactionId': '100000123'},
          queryParameters: anyNamed('queryParameters'),
          options: anyNamed('options'),
        ),
      ).thenAnswer(
        (_) async => Response<Map<String, dynamic>>(
          data: {
            'successful': true,
            'data': {
              'plan': 'premium',
              'premiumExpiresAt': 1_704_153_600,
              'savedWordCount': 9,
              'wordCap': 500,
            },
          },
          statusCode: 200,
          requestOptions: RequestOptions(path: '/Entitlement/VerifyApple'),
        ),
      );

      final response = await api.verifyApple('100000123');

      expect(response.data!.isPremium, isTrue);
      verify(
        mockDio.post(
          '/Entitlement/VerifyApple',
          data: {'transactionId': '100000123'},
          queryParameters: anyNamed('queryParameters'),
          options: anyNamed('options'),
        ),
      ).called(1);
    },
  );

  test(
    'VerifyGoogle posts the purchase token and parses the response',
    () async {
      when(
        mockDio.post(
          '/Entitlement/VerifyGoogle',
          data: {'purchaseToken': 'play-token'},
          queryParameters: anyNamed('queryParameters'),
          options: anyNamed('options'),
        ),
      ).thenAnswer(
        (_) async => Response<Map<String, dynamic>>(
          data: {
            'successful': true,
            'data': {
              'plan': 'premium',
              'premiumExpiresAt': 1_704_153_600,
              'savedWordCount': 9,
              'wordCap': 500,
            },
          },
          statusCode: 200,
          requestOptions: RequestOptions(path: '/Entitlement/VerifyGoogle'),
        ),
      );

      final response = await api.verifyGoogle('play-token');

      expect(response.data!.isPremium, isTrue);
      verify(
        mockDio.post(
          '/Entitlement/VerifyGoogle',
          data: {'purchaseToken': 'play-token'},
          queryParameters: anyNamed('queryParameters'),
          options: anyNamed('options'),
        ),
      ).called(1);
    },
  );

  test('VerifyApple rejects a blank transaction ID before network access', () {
    expect(() => api.verifyApple('  '), throwsA(isA<DataException>()));
    verifyNever(
      mockDio.post(
        any,
        data: anyNamed('data'),
        queryParameters: anyNamed('queryParameters'),
        options: anyNamed('options'),
      ),
    );
  });
}
