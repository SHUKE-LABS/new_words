import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:new_words/apis/entitlement_api.dart';
import 'package:new_words/common/foundation/foundation.dart';
import 'package:new_words/entities/subscription_status.dart';
import 'package:new_words/services/entitlement_service.dart';

import '../mocks/mock_app_logger.dart';
import 'entitlement_service_test.mocks.dart';

@GenerateMocks([EntitlementApi])
void main() {
  late MockEntitlementApi mockApi;
  late EntitlementService service;

  const freeStatus = EntitlementStatus.free(savedWordCount: 12, wordCap: 500);
  const premiumStatus = EntitlementStatus.premium(
    savedWordCount: 12,
    wordCap: 500,
  );

  setUp(() {
    mockApi = MockEntitlementApi();
    service = EntitlementService(
      entitlementApi: mockApi,
      logger: MockAppLogger(),
    );
  });

  test('returns the backend status from GET status', () async {
    when(mockApi.getStatus()).thenAnswer(
      (_) async => ApiResponseV2.success(freeStatus, statusCode: 200),
    );

    expect(await service.getStatus(), freeStatus);
    verify(mockApi.getStatus()).called(1);
  });

  test(
    'returns the verified premium status for an Apple transaction',
    () async {
      when(mockApi.verifyApple('100000123')).thenAnswer(
        (_) async => ApiResponseV2.success(premiumStatus, statusCode: 200),
      );

      expect(await service.verifyApple('100000123'), premiumStatus);
      verify(mockApi.verifyApple('100000123')).called(1);
    },
  );

  test(
    'returns the verified premium status for a Google purchase',
    () async {
      when(mockApi.verifyGoogle('play-token')).thenAnswer(
        (_) async => ApiResponseV2.success(premiumStatus, statusCode: 200),
      );

      expect(await service.verifyGoogle('play-token'), premiumStatus);
      verify(mockApi.verifyGoogle('play-token')).called(1);
    },
  );

  test('preserves backend error codes for the provider', () async {
    when(mockApi.verifyApple('bad')).thenAnswer(
      (_) async => ApiResponseV2.error(
        'Apple transaction rejected',
        statusCode: 400,
        errorCode: 42902,
      ),
    );

    await expectLater(
      service.verifyApple('bad'),
      throwsA(
        isA<ApiBusinessException>().having(
          (error) => error.backendErrorCode,
          'backendErrorCode',
          42902,
        ),
      ),
    );
  });
}
