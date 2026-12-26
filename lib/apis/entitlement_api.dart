import 'package:new_words/common/constants/api_constants.dart';
import 'package:new_words/common/foundation/foundation.dart';
import 'package:new_words/entities/subscription_status.dart';

/// Typed API for backend entitlement status and store verification.
class EntitlementApi extends BaseApi {
  EntitlementApi([super.customDio]);

  Future<ApiResponseV2<EntitlementStatus>> getStatus() {
    return get<EntitlementStatus>(
      ApiConstants.entitlementStatus,
      fromJson: (json) => EntitlementStatus.fromJson(
        Map<String, dynamic>.from(json as Map),
      ),
    );
  }

  Future<ApiResponseV2<EntitlementStatus>> verifyApple(
    String transactionId,
  ) {
    validateStringField(transactionId, 'transactionId', minLength: 1);

    return post<EntitlementStatus>(
      ApiConstants.entitlementVerifyApple,
      data: {'transactionId': transactionId},
      fromJson: (json) => EntitlementStatus.fromJson(
        Map<String, dynamic>.from(json as Map),
      ),
    );
  }

  Future<ApiResponseV2<EntitlementStatus>> verifyGoogle(
    String purchaseToken,
  ) {
    validateStringField(purchaseToken, 'purchaseToken', minLength: 1);

    return post<EntitlementStatus>(
      ApiConstants.entitlementVerifyGoogle,
      data: {'purchaseToken': purchaseToken},
      fromJson: (json) => EntitlementStatus.fromJson(
        Map<String, dynamic>.from(json as Map),
      ),
    );
  }
}
